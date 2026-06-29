"""
Chunk router – ingest and retrieve raw / marked step-data chunks.

Endpoints
---------
POST /api/v1/chunks/raw/batch       – batch upload raw chunks
POST /api/v1/chunks/marked/batch    – batch upload marked chunks
GET  /api/v1/chunks/raw/{user_id}   – get raw chunks for a day
GET  /api/v1/chunks/marked/{user_id} – get marked chunks for a day
"""

from __future__ import annotations

import logging
import re
from typing import Any

from fastapi import APIRouter, Depends, HTTPException, Query, status
from motor.motor_asyncio import AsyncIOMotorDatabase

from src.auth.jwt_handler import get_current_user
from src.chunks.models import (
    BatchUploadRequest,
    BatchUploadResponse,
    MarkedBatchUploadRequest,
)
from src.chunks.service import (
    get_marked_chunks_by_date,
    get_raw_chunks_by_date,
    insert_marked_chunks_batch,
    insert_raw_chunks_batch,
    analyze_and_save_marked_chunks,
)
from src.database import get_db

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api/v1/chunks", tags=["chunks"])

_DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")


def _validate_date(date: str) -> str:
    """Ensure *date* matches YYYY-MM-DD format."""
    if not _DATE_RE.match(date):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="'date' must be in YYYY-MM-DD format.",
        )
    return date


# ── POST /raw/batch ─────────────────────────────────────────────

@router.post(
    "/raw/batch",
    response_model=BatchUploadResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Batch-upload raw 5-min chunks",
)
async def upload_raw_batch(
    body: BatchUploadRequest,
    _user_id: str = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> BatchUploadResponse:
    """Ingest one or more raw chunks.

    The authenticated user is recorded but the ``user_id`` inside each chunk
    is authoritative (allowing server-side uploads on behalf of devices).
    """
    docs = [chunk.model_dump(mode="json") for chunk in body.chunks]
    inserted, updated, errors = await insert_raw_chunks_batch(db, docs)
    
    # Run auto-analysis for each unique (user_id, date) pair in the batch
    user_date_pairs = {(doc["user_id"], doc["date"]) for doc in docs}
    for u_id, date_str in user_date_pairs:
        try:
            await analyze_and_save_marked_chunks(db, u_id, date_str)
        except Exception as e:
            logger.error(
                "Failed to run auto-analysis for user=%s date=%s: %s",
                u_id, date_str, e,
            )
            
    return BatchUploadResponse(inserted=inserted, updated=updated, errors=errors)


# ── POST /marked/batch ──────────────────────────────────────────

@router.post(
    "/marked/batch",
    response_model=BatchUploadResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Batch-upload pre-scored marked chunks",
)
async def upload_marked_batch(
    body: MarkedBatchUploadRequest,
    _user_id: str = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> BatchUploadResponse:
    """Ingest pre-scored marked chunks (e.g. from an external analyser)."""
    docs = [chunk.model_dump(mode="json") for chunk in body.chunks]
    inserted, updated, errors = await insert_marked_chunks_batch(db, docs)
    return BatchUploadResponse(inserted=inserted, updated=updated, errors=errors)


# ── GET /raw/{user_id} ──────────────────────────────────────────

@router.get(
    "/raw/{user_id}",
    summary="Get raw chunks for a day",
)
async def get_raw(
    user_id: str,
    date: str = Query(..., description="Date in YYYY-MM-DD format."),
    _caller: str = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> dict[str, Any]:
    """Return all raw chunks for *user_id* on the given *date*."""
    _validate_date(date)
    chunks = await get_raw_chunks_by_date(db, user_id, date)
    return {
        "user_id": user_id,
        "date": date,
        "count": len(chunks),
        "chunks": chunks,
    }


# ── GET /marked/{user_id} ──────────────────────────────────────

@router.get(
    "/marked/{user_id}",
    summary="Get marked chunks for a day",
)
async def get_marked(
    user_id: str,
    date: str = Query(..., description="Date in YYYY-MM-DD format."),
    _caller: str = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> dict[str, Any]:
    """Return all marked (scored) chunks for *user_id* on *date*."""
    _validate_date(date)
    chunks = await get_marked_chunks_by_date(db, user_id, date)
    return {
        "user_id": user_id,
        "date": date,
        "count": len(chunks),
        "chunks": chunks,
    }
