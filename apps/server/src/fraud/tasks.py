"""
Celery tasks for asynchronous fraud analysis.

These tasks run outside the FastAPI process.  They use synchronous
``pymongo`` (not motor) because Celery workers are thread/process-based,
not asyncio-based.
"""

from __future__ import annotations

import logging
import os
import time
from typing import Any

from celery import shared_task
from dotenv import load_dotenv
from pymongo import MongoClient, UpdateOne
from pymongo.errors import BulkWriteError

from src.fraud.engine import compute_composite_score

load_dotenv()

logger = logging.getLogger(__name__)

# Lazy-initialised synchronous client (one per worker process)
_sync_client: MongoClient | None = None


def _get_sync_db():
    """Return a synchronous pymongo Database handle."""
    global _sync_client
    if _sync_client is None:
        url = os.getenv("MONGODB_URL", "mongodb://localhost:27017")
        db_name = os.getenv("DATABASE_NAME", "fake_step_detector")
        _sync_client = MongoClient(url, maxPoolSize=10)
    db_name = os.getenv("DATABASE_NAME", "fake_step_detector")
    return _sync_client[db_name]


@shared_task(
    bind=True,
    name="src.fraud.tasks.analyze_day_task",
    max_retries=3,
    default_retry_delay=30,
    acks_late=True,
)
def analyze_day_task(self, user_id: str, date: str) -> dict[str, Any]:
    """Read raw_chunks for *(user_id, date)*, compute risk scores, write marked_chunks.

    Parameters
    ----------
    user_id : str
        The user whose data should be analysed.
    date : str
        ISO date string ``YYYY-MM-DD``.

    Returns
    -------
    dict
        Summary of the analysis including counts and composite score.
    """
    task_id = self.request.id or "local"
    logger.info("[%s] Starting analysis for user=%s date=%s", task_id, user_id, date)
    t0 = time.monotonic()

    try:
        db = _get_sync_db()

        # ── 1. Fetch raw chunks ─────────────────────────────────
        raw_chunks = list(
            db["raw_chunks"]
            .find({"user_id": user_id, "date": date}, {"_id": 0})
            .sort("chunk_index", 1)
        )

        if not raw_chunks:
            logger.warning("[%s] No raw chunks found for user=%s date=%s", task_id, user_id, date)
            return {
                "status": "no_data",
                "user_id": user_id,
                "date": date,
                "chunks_analyzed": 0,
            }

        # ── 2. Run the fraud engine ─────────────────────────────
        marked_chunks = compute_composite_score(raw_chunks)

        # ── 3. Upsert marked chunks ────────────────────────────
        operations = []
        for mc in marked_chunks:
            filt = {
                "user_id": mc["user_id"],
                "date": mc["date"],
                "chunk_index": mc["chunk_index"],
            }
            operations.append(UpdateOne(filt, {"$set": mc}, upsert=True))

        inserted = 0
        updated = 0
        if operations:
            try:
                result = db["marked_chunks"].bulk_write(operations, ordered=False)
                inserted = result.upserted_count
                updated = result.modified_count
            except BulkWriteError as bwe:
                inserted = bwe.details.get("nUpserted", 0)
                updated = bwe.details.get("nModified", 0)
                logger.warning("[%s] BulkWriteError: %s", task_id, bwe.details.get("writeErrors"))

        elapsed = time.monotonic() - t0
        composite = marked_chunks[0].get("composite_score", 0.0) if marked_chunks else 0.0
        risk_label = marked_chunks[0].get("risk_label", "clean") if marked_chunks else "clean"

        summary = {
            "status": "completed",
            "user_id": user_id,
            "date": date,
            "chunks_analyzed": len(raw_chunks),
            "inserted": inserted,
            "updated": updated,
            "composite_score": composite,
            "risk_label": risk_label,
            "elapsed_seconds": round(elapsed, 3),
        }

        logger.info("[%s] Analysis complete: %s", task_id, summary)
        return summary

    except Exception as exc:
        logger.exception("[%s] Analysis failed: %s", task_id, exc)
        raise self.retry(exc=exc)
