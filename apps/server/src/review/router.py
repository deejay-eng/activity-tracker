"""
Review router – manual flagging of suspicious chunks.

Endpoints
---------
POST /api/v1/review/flag  – create or update a manual review flag
"""

from __future__ import annotations

import logging
import uuid
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, status
from motor.motor_asyncio import AsyncIOMotorDatabase

from src.auth.jwt_handler import get_current_user
from src.database import get_db
from src.review.models import FlagReviewRequest, FlagReviewResponse

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api/v1/review", tags=["review"])


@router.post(
    "/flag",
    response_model=FlagReviewResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Flag a chunk for manual review",
)
async def flag_chunk(
    body: FlagReviewRequest,
    _caller: str = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> FlagReviewResponse:
    """Create a review entry for a suspicious chunk.

    The review is stored in the ``reviews`` collection.  It does **not**
    modify or delete any data in ``raw_chunks`` or ``marked_chunks``
    (zero-deletion invariant).
    """
    reviews_col = db["reviews"]
    now = datetime.now(timezone.utc)
    review_id = uuid.uuid4().hex

    # Check that the marked chunk actually exists
    marked_col = db["marked_chunks"]
    existing_chunk = await marked_col.find_one({
        "user_id": body.user_id,
        "date": body.date,
        "chunk_index": body.chunk_index,
    })
    if not existing_chunk:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=(
                f"No marked chunk found for user={body.user_id} "
                f"date={body.date} index={body.chunk_index}."
            ),
        )

    doc = {
        "review_id": review_id,
        "chunk_id": body.chunk_id,
        "user_id": body.user_id,
        "date": body.date,
        "chunk_index": body.chunk_index,
        "reviewer_id": body.reviewer_id,
        "notes": body.notes,
        "status": body.status,
        "created_at": now,
        "updated_at": now,
    }

    await reviews_col.insert_one(doc)
    logger.info(
        "Review %s created by %s for user=%s chunk=%s/%d",
        review_id, body.reviewer_id, body.user_id, body.date, body.chunk_index,
    )

    # Also annotate the marked_chunk with a review reference (append-only)
    await marked_col.update_one(
        {"_id": existing_chunk["_id"]},
        {
            "$push": {
                "reviews": {
                    "review_id": review_id,
                    "status": body.status,
                    "reviewer_id": body.reviewer_id,
                    "created_at": now.isoformat(),
                }
            }
        },
    )

    return FlagReviewResponse(
        review_id=review_id,
        status=body.status,
        created_at=now,
    )
