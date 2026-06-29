"""
Chunk CRUD service – the single gateway to ``raw_chunks`` and
``marked_chunks`` collections.

**Core invariant**: ZERO DATA DELETION.  Every function either inserts or
upserts.  There are no ``delete_*`` helpers on purpose.
"""

from __future__ import annotations

import logging
from datetime import datetime, timezone
from typing import Any

from motor.motor_asyncio import AsyncIOMotorDatabase
from pymongo import UpdateOne
from pymongo.errors import BulkWriteError

logger = logging.getLogger(__name__)

RAW_COLLECTION = "raw_chunks"
MARKED_COLLECTION = "marked_chunks"


# ── Helpers ─────────────────────────────────────────────────────

def _upsert_filter(chunk: dict[str, Any]) -> dict[str, Any]:
    """Build the unique compound key used as the upsert filter."""
    return {
        "user_id": chunk["user_id"],
        "date": chunk["date"],
        "chunk_index": chunk["chunk_index"],
    }


# ── Raw chunks ──────────────────────────────────────────────────

async def insert_raw_chunks_batch(
    db: AsyncIOMotorDatabase,
    chunks: list[dict[str, Any]],
) -> tuple[int, int, list[str]]:
    """Upsert a batch of raw chunks.

    Returns ``(inserted, updated, errors)`` tuple.

    The upsert key is ``(user_id, date, chunk_index)`` – if a document
    with the same key exists it is **updated** (never deleted, never
    duplicated).
    """
    if not chunks:
        return 0, 0, []

    now = datetime.now(timezone.utc)
    operations: list[UpdateOne] = []
    for chunk in chunks:
        chunk.setdefault("received_at", now)
        filt = _upsert_filter(chunk)
        operations.append(
            UpdateOne(filt, {"$set": chunk}, upsert=True)
        )

    errors: list[str] = []
    inserted = 0
    updated = 0

    try:
        result = await db[RAW_COLLECTION].bulk_write(operations, ordered=False)
        inserted = result.upserted_count
        updated = result.modified_count
    except BulkWriteError as bwe:
        inserted = bwe.details.get("nUpserted", 0)
        updated = bwe.details.get("nModified", 0)
        for err in bwe.details.get("writeErrors", []):
            errors.append(f"Index {err['index']}: {err['errmsg']}")
        logger.warning("BulkWriteError on raw_chunks: %s", errors)

    logger.info(
        "raw_chunks batch: inserted=%d  updated=%d  errors=%d",
        inserted, updated, len(errors),
    )
    return inserted, updated, errors


# ── Marked chunks ──────────────────────────────────────────────

async def insert_marked_chunks_batch(
    db: AsyncIOMotorDatabase,
    chunks: list[dict[str, Any]],
) -> tuple[int, int, list[str]]:
    """Upsert a batch of marked (scored) chunks.

    Same upsert semantics as :func:`insert_raw_chunks_batch`.
    """
    if not chunks:
        return 0, 0, []

    operations: list[UpdateOne] = []
    for chunk in chunks:
        filt = _upsert_filter(chunk)
        operations.append(
            UpdateOne(filt, {"$set": chunk}, upsert=True)
        )

    errors: list[str] = []
    inserted = 0
    updated = 0

    try:
        result = await db[MARKED_COLLECTION].bulk_write(operations, ordered=False)
        inserted = result.upserted_count
        updated = result.modified_count
    except BulkWriteError as bwe:
        inserted = bwe.details.get("nUpserted", 0)
        updated = bwe.details.get("nModified", 0)
        for err in bwe.details.get("writeErrors", []):
            errors.append(f"Index {err['index']}: {err['errmsg']}")
        logger.warning("BulkWriteError on marked_chunks: %s", errors)

    logger.info(
        "marked_chunks batch: inserted=%d  updated=%d  errors=%d",
        inserted, updated, len(errors),
    )
    return inserted, updated, errors


# ── Auto-Analysis ───────────────────────────────────────────────

async def analyze_and_save_marked_chunks(
    db: AsyncIOMotorDatabase,
    user_id: str,
    date: str,
) -> None:
    """Fetch raw chunks for user and date, run fraud engine, and upsert marked chunks."""
    raw_chunks = await get_raw_chunks_by_date(db, user_id, date)
    if not raw_chunks:
        logger.info("No raw chunks found to analyze for user=%s date=%s", user_id, date)
        return

    from src.fraud.engine import compute_composite_score
    marked_chunks = compute_composite_score(raw_chunks)

    if marked_chunks:
        await insert_marked_chunks_batch(db, marked_chunks)


# ── Queries ─────────────────────────────────────────────────────

async def get_raw_chunks_by_date(
    db: AsyncIOMotorDatabase,
    user_id: str,
    date: str,
) -> list[dict[str, Any]]:
    """Fetch all raw chunks for *user_id* on *date* (YYYY-MM-DD).

    Results are sorted by ``chunk_index`` ascending.
    """
    cursor = db[RAW_COLLECTION].find(
        {"user_id": user_id, "date": date},
        {"_id": 0},
    ).sort("chunk_index", 1)
    return await cursor.to_list(length=288)


async def get_marked_chunks_by_date(
    db: AsyncIOMotorDatabase,
    user_id: str,
    date: str,
) -> list[dict[str, Any]]:
    """Fetch all marked chunks for *user_id* on *date*.

    Results are sorted by ``chunk_index`` ascending.
    """
    cursor = db[MARKED_COLLECTION].find(
        {"user_id": user_id, "date": date},
        {"_id": 0},
    ).sort("chunk_index", 1)
    return await cursor.to_list(length=288)


async def get_flagged_chunks(
    db: AsyncIOMotorDatabase,
    user_id: str,
    *,
    min_score: float = 0.5,
    limit: int = 50,
) -> list[dict[str, Any]]:
    """Return the most suspicious marked chunks for a user.

    Sorted by ``composite_score`` descending, capped at *limit*.
    """
    cursor = (
        db[MARKED_COLLECTION]
        .find(
            {"user_id": user_id, "composite_score": {"$gte": min_score}},
            {"_id": 0},
        )
        .sort("composite_score", -1)
        .limit(limit)
    )
    return await cursor.to_list(length=limit)


async def get_fraud_summary(
    db: AsyncIOMotorDatabase,
    user_id: str,
    date: str,
) -> dict[str, Any]:
    """Compute an aggregate fraud summary for a single day.

    Returns counts per risk label, average composite score, and
    the worst-scoring chunk index.
    """
    pipeline = [
        {"$match": {"user_id": user_id, "date": date}},
        {
            "$group": {
                "_id": None,
                "total_chunks": {"$sum": 1},
                "avg_score": {"$avg": "$composite_score"},
                "max_score": {"$max": "$composite_score"},
                "clean": {
                    "$sum": {"$cond": [{"$eq": ["$risk_label", "clean"]}, 1, 0]}
                },
                "low": {
                    "$sum": {"$cond": [{"$eq": ["$risk_label", "low"]}, 1, 0]}
                },
                "medium": {
                    "$sum": {"$cond": [{"$eq": ["$risk_label", "medium"]}, 1, 0]}
                },
                "high": {
                    "$sum": {"$cond": [{"$eq": ["$risk_label", "high"]}, 1, 0]}
                },
                "critical": {
                    "$sum": {"$cond": [{"$eq": ["$risk_label", "critical"]}, 1, 0]}
                },
                "all_flags": {"$push": "$risk_scores.all_flags"},
            }
        },
    ]
    results = await db[MARKED_COLLECTION].aggregate(pipeline).to_list(length=1)
    if not results:
        return {
            "user_id": user_id,
            "date": date,
            "total_chunks": 0,
            "avg_score": 0.0,
            "max_score": 0.0,
            "risk_breakdown": {
                "clean": 0, "low": 0, "medium": 0, "high": 0, "critical": 0,
            },
            "unique_flags": [],
        }

    r = results[0]
    # Flatten nested flag lists
    flat_flags: set[str] = set()
    for flag_list in r.get("all_flags", []):
        if isinstance(flag_list, list):
            flat_flags.update(flag_list)

    return {
        "user_id": user_id,
        "date": date,
        "total_chunks": r["total_chunks"],
        "avg_score": round(r["avg_score"], 4),
        "max_score": round(r["max_score"], 4),
        "risk_breakdown": {
            "clean": r["clean"],
            "low": r["low"],
            "medium": r["medium"],
            "high": r["high"],
            "critical": r["critical"],
        },
        "unique_flags": sorted(flat_flags),
    }
