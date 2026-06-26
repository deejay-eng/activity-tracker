"""
Pydantic models for device registration and authentication responses.
"""

from __future__ import annotations

from datetime import datetime
from typing import Any, Optional

from pydantic import BaseModel, Field


# ── Request Models ──────────────────────────────────────────────

class DeviceRegistration(BaseModel):
    """Payload sent by a mobile client to register a new device."""

    device_id: str = Field(
        ...,
        min_length=8,
        max_length=256,
        description="Unique identifier for the physical device (e.g. Android ID or IDFV).",
    )
    platform: str = Field(
        ...,
        pattern=r"^(android|ios)$",
        description="Mobile platform: 'android' or 'ios'.",
    )
    os_version: str = Field(
        ...,
        min_length=1,
        max_length=32,
        description="Operating system version string.",
    )
    app_version: str = Field(
        ...,
        min_length=1,
        max_length=32,
        description="Application version string (semver recommended).",
    )
    device_model: str = Field(
        default="",
        max_length=128,
        description="Hardware model name (e.g. 'Pixel 7', 'iPhone 14 Pro').",
    )
    hardware_features: dict[str, Any] = Field(
        default_factory=dict,
        description=(
            "Optional key/value bag describing sensors present on device "
            "(e.g. {'accelerometer': true, 'gyroscope': true, 'gps': true})."
        ),
    )

    # ── Play Integrity / App Attest hooks ───────────────────────
    play_integrity_token: Optional[str] = Field(
        default=None,
        description="Google Play Integrity API token (required when PLAY_INTEGRITY_ENABLED=true).",
    )
    app_attest_assertion: Optional[str] = Field(
        default=None,
        description="Apple App Attest assertion (required when APP_ATTEST_ENABLED=true).",
    )


class RefreshRequest(BaseModel):
    """Payload to request a new access token using a refresh token."""

    refresh_token: str = Field(
        ...,
        min_length=16,
        description="The refresh JWT issued at registration or last refresh.",
    )


# ── Response Models ─────────────────────────────────────────────

class AuthResponse(BaseModel):
    """Returned on successful registration or token refresh."""

    user_id: str = Field(..., description="Internal user/device identifier.")
    access_token: str = Field(..., description="Short-lived JWT for API calls.")
    refresh_token: str = Field(..., description="Long-lived JWT for obtaining new access tokens.")
    token_type: str = Field(default="bearer")
    expires_in: int = Field(
        ...,
        description="Access token lifetime in seconds.",
    )


# ── Stored Document ────────────────────────────────────────────

class UserDocument(BaseModel):
    """Shape of documents stored in the `users` collection."""

    user_id: str
    device_id: str
    platform: str
    os_version: str
    app_version: str
    device_model: str
    hardware_features: dict[str, Any]
    registered_at: datetime
    last_seen: datetime
    is_active: bool = True
