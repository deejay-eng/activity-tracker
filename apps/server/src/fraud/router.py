"""
Fraud router – trigger analysis and query results.

Endpoints
---------
POST /api/v1/fraud/analyze               – queue a fraud analysis job
GET  /api/v1/fraud/summary/{user_id}     – day-level fraud summary
GET  /api/v1/fraud/alerts/{user_id}      – high-risk chunks for a user
"""

from __future__ import annotations

import logging
import re
from typing import Any

from fastapi import APIRouter, Depends, HTTPException, Query, status
from motor.motor_asyncio import AsyncIOMotorDatabase
from pydantic import BaseModel, Field

from src.auth.jwt_handler import get_current_user
from src.chunks.service import get_flagged_chunks, get_fraud_summary
from src.database import get_db
from src.fraud.tasks import analyze_day_task

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api/v1/fraud", tags=["fraud"])

_DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")


# ── Request / Response models ──────────────────────────────────

class AnalyzeRequest(BaseModel):
    """Payload to trigger a fraud analysis job."""
    user_id: str = Field(..., min_length=1)
    date: str = Field(..., pattern=r"^\d{4}-\d{2}-\d{2}$")


class AnalyzeResponse(BaseModel):
    """Confirmation that an analysis job has been queued."""
    task_id: str
    status: str = "queued"
    user_id: str
    date: str


class AlertsResponse(BaseModel):
    """Paginated list of high-risk chunks."""
    user_id: str
    count: int
    alerts: list[dict[str, Any]]


# ── POST /analyze ──────────────────────────────────────────────

@router.post(
    "/analyze",
    response_model=AnalyzeResponse,
    status_code=status.HTTP_202_ACCEPTED,
    summary="Queue a fraud analysis job",
)
async def trigger_analysis(
    body: AnalyzeRequest,
    _caller: str = Depends(get_current_user),
) -> AnalyzeResponse:
    """Submit a Celery task to analyse all raw_chunks for the given day.

    The analysis runs asynchronously; poll ``/fraud/summary`` for results.
    """
    result = analyze_day_task.delay(body.user_id, body.date)
    logger.info("Queued analysis task %s for user=%s date=%s", result.id, body.user_id, body.date)
    return AnalyzeResponse(
        task_id=result.id,
        user_id=body.user_id,
        date=body.date,
    )


# ── GET /summary/{user_id} ─────────────────────────────────────

@router.get(
    "/summary/{user_id}",
    summary="Get fraud summary for a day",
)
async def fraud_summary(
    user_id: str,
    date: str = Query(..., description="Date in YYYY-MM-DD format."),
    _caller: str = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> dict[str, Any]:
    """Return aggregate fraud metrics for *user_id* on *date*."""
    if not _DATE_RE.match(date):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="'date' must be YYYY-MM-DD.",
        )
    return await get_fraud_summary(db, user_id, date)


# ── GET /alerts/{user_id} ──────────────────────────────────────

@router.get(
    "/alerts/{user_id}",
    response_model=AlertsResponse,
    summary="Get high-risk fraud alerts",
)
async def fraud_alerts(
    user_id: str,
    min_score: float = Query(0.5, ge=0.0, le=1.0, description="Minimum composite score."),
    limit: int = Query(50, ge=1, le=200, description="Max alerts to return."),
    _caller: str = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> AlertsResponse:
    """Return the most suspicious marked chunks for a user, sorted by score desc."""
    alerts = await get_flagged_chunks(db, user_id, min_score=min_score, limit=limit)
    return AlertsResponse(
        user_id=user_id,
        count=len(alerts),
        alerts=alerts,
    )
