"""
MongoDB initialisation script – creates collections and indexes.

Run standalone::

    cd apps/server
    python -m migrations.init_db

Or import and call ``await init_database(db)`` from application code.
"""

from __future__ import annotations

import asyncio
import logging
import sys

from motor.motor_asyncio import AsyncIOMotorClient

# Add parent to path so we can import src.config when run standalone
sys.path.insert(0, ".")

from src.config import get_settings

logging.basicConfig(level=logging.INFO, format="%(asctime)s | %(levelname)s | %(message)s")
logger = logging.getLogger(__name__)


async def init_database(client: AsyncIOMotorClient | None = None) -> None:
    """Create collections and indexes for the fake_step_detector database.

    Parameters
    ----------
    client : AsyncIOMotorClient, optional
        An existing Motor client.  If ``None`` a new one is created from
        settings and closed after setup.
    """
    settings = get_settings()
    own_client = client is None

    if own_client:
        client = AsyncIOMotorClient(settings.MONGODB_URL)

    db = client[settings.DATABASE_NAME]

    # ── Ensure collections exist ────────────────────────────────
    existing = await db.list_collection_names()

    for col_name in ("raw_chunks", "marked_chunks", "users", "reviews"):
        if col_name not in existing:
            await db.create_collection(col_name)
            logger.info("Created collection: %s", col_name)
        else:
            logger.info("Collection already exists: %s", col_name)

    # ── raw_chunks indexes ──────────────────────────────────────
    raw = db["raw_chunks"]

    await raw.create_index(
        [("user_id", 1), ("date", 1), ("chunk_index", 1)],
        unique=True,
        name="idx_raw_user_date_chunk_unique",
    )
    logger.info("Index: raw_chunks.idx_raw_user_date_chunk_unique")

    await raw.create_index(
        [("user_id", 1), ("date", -1)],
        name="idx_raw_user_date",
    )
    logger.info("Index: raw_chunks.idx_raw_user_date")

    # ── marked_chunks indexes ──────────────────────────────────
    marked = db["marked_chunks"]

    await marked.create_index(
        [("user_id", 1), ("date", 1), ("chunk_index", 1)],
        unique=True,
        name="idx_marked_user_date_chunk_unique",
    )
    logger.info("Index: marked_chunks.idx_marked_user_date_chunk_unique")

    await marked.create_index(
        [("composite_score", -1)],
        name="idx_marked_composite_score",
    )
    logger.info("Index: marked_chunks.idx_marked_composite_score")

    await marked.create_index(
        [("risk_label", 1), ("date", -1)],
        name="idx_marked_risk_label_date",
    )
    logger.info("Index: marked_chunks.idx_marked_risk_label_date")

    await marked.create_index(
        [("user_id", 1), ("composite_score", -1)],
        name="idx_marked_user_score",
    )
    logger.info("Index: marked_chunks.idx_marked_user_score")

    # ── users indexes ──────────────────────────────────────────
    users = db["users"]

    await users.create_index(
        [("user_id", 1)],
        unique=True,
        name="idx_users_user_id_unique",
    )
    logger.info("Index: users.idx_users_user_id_unique")

    await users.create_index(
        [("device_id", 1)],
        unique=True,
        name="idx_users_device_id_unique",
    )
    logger.info("Index: users.idx_users_device_id_unique")

    # ── reviews indexes ────────────────────────────────────────
    reviews = db["reviews"]

    await reviews.create_index(
        [("review_id", 1)],
        unique=True,
        name="idx_reviews_review_id_unique",
    )
    logger.info("Index: reviews.idx_reviews_review_id_unique")

    await reviews.create_index(
        [("user_id", 1), ("date", 1)],
        name="idx_reviews_user_date",
    )
    logger.info("Index: reviews.idx_reviews_user_date")

    # ── Done ───────────────────────────────────────────────────
    if own_client:
        client.close()

    logger.info("✅ Database initialisation complete.")


# ── CLI entrypoint ──────────────────────────────────────────────

if __name__ == "__main__":
    asyncio.run(init_database())
