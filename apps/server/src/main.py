"""
FastAPI application entry-point for the Fake Step Detector backend.

Start with::

    uvicorn src.main:app --host 0.0.0.0 --port 8000 --reload

Or via the Dockerfile / docker-compose.
"""

from __future__ import annotations

import logging
import sys
from contextlib import asynccontextmanager
from datetime import datetime, timezone
from typing import AsyncGenerator

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from src.auth.router import router as auth_router
from src.chunks.router import router as chunks_router
from src.config import get_settings
from src.database import (
    close_mongo,
    close_redis,
    connect_to_mongo,
    connect_to_redis,
)
from src.fraud.router import router as fraud_router
from src.review.router import router as review_router

# ── Logging ─────────────────────────────────────────────────────
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)-8s | %(name)s | %(message)s",
    stream=sys.stdout,
)
logger = logging.getLogger(__name__)


# ── Lifespan ────────────────────────────────────────────────────

@asynccontextmanager
async def lifespan(_app: FastAPI) -> AsyncGenerator[None, None]:
    """Startup / shutdown lifecycle hook.

    * Connects to MongoDB and Redis on startup.
    * Gracefully closes both on shutdown.
    """
    logger.info("🚀 Starting Fake Step Detector API …")
    await connect_to_mongo()
    await connect_to_redis()
    logger.info("✅ All connections established.")
    yield
    logger.info("🛑 Shutting down …")
    await close_redis()
    await close_mongo()
    logger.info("✅ Clean shutdown complete.")


# ── App factory ─────────────────────────────────────────────────

settings = get_settings()

app = FastAPI(
    title="Fake Step Detector API",
    description=(
        "Backend service for detecting fraudulent step-count data using "
        "a 5-tier analysis engine (physical impossibility, machine regularity, "
        "temporal anomalies, cross-modal inconsistency, and FFT spectral analysis)."
    ),
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url="/openapi.json",
    lifespan=lifespan,
)


# ── CORS ────────────────────────────────────────────────────────
# Allow all origins in development; tighten for production.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ── Routers ─────────────────────────────────────────────────────
app.include_router(auth_router)
app.include_router(chunks_router)
app.include_router(fraud_router)
app.include_router(review_router)


# ── Health check ────────────────────────────────────────────────

@app.get(
    "/health",
    tags=["health"],
    summary="Health check",
)
async def health() -> dict:
    """Return service status and uptime info."""
    return {
        "status": "healthy",
        "service": "fake-step-detector",
        "version": "1.0.0",
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }


@app.get(
    "/",
    tags=["health"],
    include_in_schema=False,
)
async def root() -> dict:
    """Redirect-free root that shows basic service info."""
    return {
        "service": "Fake Step Detector API",
        "docs": "/docs",
        "health": "/health",
    }
