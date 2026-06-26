"""
Pydantic models for the manual review / flagging workflow.
"""

from __future__ import annotations

from datetime import datetime
from typing import Literal, Optional

from pydantic import BaseModel, Field


class FlagReviewRequest(BaseModel):
    """Payload to flag a chunk for manual review."""

    chunk_id: str = Field(
        ...,
        min_length=1,
        description="The compound key or MongoDB _id of the chunk to review.",
    )
    user_id: str = Field(
        ...,
        min_length=1,
        description="User who owns the flagged chunk.",
    )
    date: str = Field(
        ...,
        pattern=r"^\d{4}-\d{2}-\d{2}$",
        description="Date of the chunk (YYYY-MM-DD).",
    )
    chunk_index: int = Field(
        ...,
        ge=0,
        le=287,
        description="Chunk index within the day.",
    )
    reviewer_id: str = Field(
        ...,
        min_length=1,
        description="ID of the human reviewer creating this flag.",
    )
    notes: str = Field(
        default="",
        max_length=2000,
        description="Free-text reviewer notes.",
    )
    status: Literal["pending", "confirmed_fraud", "false_positive", "needs_investigation"] = Field(
        default="pending",
        description="Review status.",
    )


class FlagReviewResponse(BaseModel):
    """Returned after a review flag is created or updated."""

    review_id: str = Field(..., description="Unique identifier for this review entry.")
    status: str = Field(..., description="Current review status.")
    created_at: datetime = Field(..., description="When the review was created.")


class ReviewDocument(BaseModel):
    """Shape of documents in the ``reviews`` collection."""

    review_id: str
    chunk_id: str
    user_id: str
    date: str
    chunk_index: int
    reviewer_id: str
    notes: str
    status: str
    created_at: datetime
    updated_at: Optional[datetime] = None
