"""
Database connection management for MongoDB (motor) and Redis.

Exposes helper functions consumed by FastAPI's lifespan and route
dependencies.  All connections are created once and reused.
"""

from __future__ import annotations

import logging
from typing import AsyncGenerator

from motor.motor_asyncio import AsyncIOMotorClient, AsyncIOMotorDatabase
from redis.asyncio import Redis

from src.config import get_settings

logger = logging.getLogger(__name__)

# ── Module-level singletons (populated during startup) ──────────
_mongo_client: AsyncIOMotorClient | None = None
_database: AsyncIOMotorDatabase | None = None
_redis: Redis | None = None


# ── Startup / Shutdown ──────────────────────────────────────────

async def connect_to_mongo() -> None:
    """Create the Motor client and verify connectivity."""
    global _mongo_client, _database
    settings = get_settings()
    logger.info("Connecting to MongoDB at %s …", settings.MONGODB_URL)
    _mongo_client = AsyncIOMotorClient(
        settings.MONGODB_URL,
        maxPoolSize=50,
        minPoolSize=5,
        serverSelectionTimeoutMS=5000,
    )
    _database = _mongo_client[settings.DATABASE_NAME]
    # Quick connectivity check
    await _mongo_client.admin.command("ping")
    logger.info("MongoDB connected – database: %s", settings.DATABASE_NAME)


async def close_mongo() -> None:
    """Gracefully close the Motor client."""
    global _mongo_client, _database
    if _mongo_client is not None:
        _mongo_client.close()
        _mongo_client = None
        _database = None
        logger.info("MongoDB connection closed.")


async def connect_to_redis() -> None:
    """Create the async Redis client and verify connectivity."""
    global _redis
    settings = get_settings()
    logger.info("Connecting to Redis at %s …", settings.REDIS_URL)
    try:
        _redis = Redis.from_url(
            settings.REDIS_URL,
            decode_responses=True,
            max_connections=20,
        )
        await _redis.ping()
        logger.info("Redis connected.")
    except Exception as e:
        logger.warning("Redis connection failed: %s. Caching and Celery tasks will be disabled. Running server in non-Redis mode.", e)
        _redis = None


async def close_redis() -> None:
    """Gracefully close the Redis client."""
    global _redis
    if _redis is not None:
        try:
            await _redis.aclose()
        except Exception:
            pass
        _redis = None
        logger.info("Redis connection closed.")


# ── Dependency helpers ──────────────────────────────────────────

def get_database() -> AsyncIOMotorDatabase:
    """Return the active Motor database handle.

    Raises ``RuntimeError`` if called before startup.
    """
    if _database is None:
        raise RuntimeError(
            "MongoDB is not connected.  Ensure the lifespan handler ran."
        )
    return _database


def get_redis() -> Redis:
    """Return the active async Redis handle.

    Raises ``RuntimeError`` if called before startup.
    """
    if _redis is None:
        raise RuntimeError(
            "Redis is not connected.  Ensure the lifespan handler ran."
        )
    return _redis


async def get_db() -> AsyncGenerator[AsyncIOMotorDatabase, None]:
    """FastAPI dependency that yields the database handle."""
    yield get_database()


async def get_redis_dep() -> AsyncGenerator[Redis, None]:
    """FastAPI dependency that yields the Redis handle."""
    yield get_redis()
