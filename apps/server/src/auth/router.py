"""
Auth router – device registration and token refresh.

Endpoints
---------
POST /api/v1/auth/register   – register a device, obtain JWT pair
POST /api/v1/auth/refresh    – exchange a refresh token for a new access token
"""

from __future__ import annotations

import logging
import uuid
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, status
from motor.motor_asyncio import AsyncIOMotorDatabase

from src.auth.jwt_handler import (
    create_access_token,
    create_refresh_token,
    verify_token,
)
from src.auth.models import AuthResponse, DeviceRegistration, RefreshRequest
from src.config import get_settings
from src.database import get_db

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api/v1/auth", tags=["auth"])


# ── Play Integrity / App Attest stub hooks ──────────────────────

async def _verify_play_integrity(token: str) -> bool:
    """Stub – will call Google's Play Integrity API when enabled.

    TODO: implement real verification using
    ``settings.PLAY_INTEGRITY_DECRYPTION_KEY`` and
    ``settings.PLAY_INTEGRITY_VERIFICATION_KEY``.
    """
    logger.info("Play Integrity verification stub called (token len=%d)", len(token))
    return True  # always passes while feature-flagged off


async def _verify_app_attest(assertion: str) -> bool:
    """Stub – will call Apple's App Attest when enabled.

    TODO: implement real verification using
    ``settings.APP_ATTEST_TEAM_ID`` and ``settings.APP_ATTEST_BUNDLE_ID``.
    """
    logger.info("App Attest verification stub called (assertion len=%d)", len(assertion))
    return True  # always passes while feature-flagged off


# ── POST /register ──────────────────────────────────────────────

@router.post(
    "/register",
    response_model=AuthResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Register a device and receive a JWT pair",
)
async def register_device(
    body: DeviceRegistration,
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> AuthResponse:
    """Register a new device or return existing credentials if already registered.

    When ``PLAY_INTEGRITY_ENABLED`` is ``True`` the request **must** carry a
    valid ``play_integrity_token``.  Similarly for ``APP_ATTEST_ENABLED``.
    """
    settings = get_settings()

    # ── Attestation gate ────────────────────────────────────────
    if settings.PLAY_INTEGRITY_ENABLED:
        if not body.play_integrity_token:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Play Integrity token required.",
            )
        if not await _verify_play_integrity(body.play_integrity_token):
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Play Integrity verification failed.",
            )

    if settings.APP_ATTEST_ENABLED:
        if not body.app_attest_assertion:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="App Attest assertion required.",
            )
        if not await _verify_app_attest(body.app_attest_assertion):
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="App Attest verification failed.",
            )

    # ── Upsert user document ───────────────────────────────────
    users = db["users"]
    existing = await users.find_one({"device_id": body.device_id})
    now = datetime.now(timezone.utc)

    if existing:
        user_id = existing["user_id"]
        await users.update_one(
            {"_id": existing["_id"]},
            {
                "$set": {
                    "os_version": body.os_version,
                    "app_version": body.app_version,
                    "device_model": body.device_model,
                    "hardware_features": body.hardware_features,
                    "last_seen": now,
                }
            },
        )
        logger.info("Device %s re-registered (user_id=%s)", body.device_id, user_id)
    else:
        user_id = uuid.uuid4().hex
        doc = {
            "user_id": user_id,
            "device_id": body.device_id,
            "platform": body.platform,
            "os_version": body.os_version,
            "app_version": body.app_version,
            "device_model": body.device_model,
            "hardware_features": body.hardware_features,
            "registered_at": now,
            "last_seen": now,
            "is_active": True,
        }
        await users.insert_one(doc)
        logger.info("New device registered: device_id=%s → user_id=%s", body.device_id, user_id)

    # ── Issue tokens ────────────────────────────────────────────
    access = create_access_token(user_id)
    refresh = create_refresh_token(user_id)

    return AuthResponse(
        user_id=user_id,
        access_token=access,
        refresh_token=refresh,
        expires_in=settings.JWT_EXPIRY_HOURS * 3600,
    )


# ── POST /refresh ──────────────────────────────────────────────

@router.post(
    "/refresh",
    response_model=AuthResponse,
    summary="Refresh an access token",
)
async def refresh_token(
    body: RefreshRequest,
    db: AsyncIOMotorDatabase = Depends(get_db),
) -> AuthResponse:
    """Exchange a valid refresh token for a fresh access + refresh pair."""
    payload = verify_token(body.refresh_token, expected_type="refresh")
    user_id: str = payload["sub"]

    # Ensure the user still exists
    users = db["users"]
    user = await users.find_one({"user_id": user_id, "is_active": True})
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User not found or deactivated.",
        )

    # Update last_seen
    await users.update_one(
        {"_id": user["_id"]},
        {"$set": {"last_seen": datetime.now(timezone.utc)}},
    )

    settings = get_settings()
    access = create_access_token(user_id)
    refresh = create_refresh_token(user_id)

    return AuthResponse(
        user_id=user_id,
        access_token=access,
        refresh_token=refresh,
        expires_in=settings.JWT_EXPIRY_HOURS * 3600,
    )
