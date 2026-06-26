"""
Application configuration loaded from environment variables.

Uses pydantic-settings so every value can be overridden via a `.env` file or
real environment variables without touching code.
"""

from __future__ import annotations

import secrets
from functools import lru_cache
from typing import Literal

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Global application settings – all values are env-overridable."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    # ── MongoDB ─────────────────────────────────────────────────
    MONGODB_URL: str = "mongodb://localhost:27017"
    DATABASE_NAME: str = "fake_step_detector"

    # ── Redis ───────────────────────────────────────────────────
    REDIS_URL: str = "redis://localhost:6379"

    # ── JWT ─────────────────────────────────────────────────────
    JWT_SECRET: str = secrets.token_urlsafe(64)
    JWT_ALGORITHM: Literal["HS256", "HS384", "HS512"] = "HS256"
    JWT_EXPIRY_HOURS: int = 24
    JWT_REFRESH_EXPIRY_DAYS: int = 30

    # ── API Server ──────────────────────────────────────────────
    API_HOST: str = "0.0.0.0"
    API_PORT: int = 8000
    DEBUG: bool = False

    # ── Celery ──────────────────────────────────────────────────
    CELERY_BROKER_URL: str = "redis://localhost:6379/0"
    CELERY_RESULT_BACKEND: str = "redis://localhost:6379/1"

    # ── Attestation Feature Flags ───────────────────────────────
    PLAY_INTEGRITY_ENABLED: bool = False
    APP_ATTEST_ENABLED: bool = False

    # Play Integrity config (only used when flag is True)
    PLAY_INTEGRITY_DECRYPTION_KEY: str = ""
    PLAY_INTEGRITY_VERIFICATION_KEY: str = ""
    PLAY_INTEGRITY_PACKAGE_NAME: str = ""

    # App Attest config (only used when flag is True)
    APP_ATTEST_TEAM_ID: str = ""
    APP_ATTEST_BUNDLE_ID: str = ""

    # ── Fraud Engine Tuning ─────────────────────────────────────
    CHUNK_DURATION_MINUTES: int = 5
    CHUNKS_PER_DAY: int = 288          # 24 * 60 / 5

    # Tier weights for composite score (must sum to 1.0)
    WEIGHT_TIER1_PHYSICAL: float = 0.30
    WEIGHT_TIER2_MACHINE: float = 0.25
    WEIGHT_TIER3_TEMPORAL: float = 0.15
    WEIGHT_TIER4_CROSS_MODAL: float = 0.15
    WEIGHT_TIER5_SPECTRAL: float = 0.15


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    """Return a cached singleton of the application settings."""
    return Settings()
