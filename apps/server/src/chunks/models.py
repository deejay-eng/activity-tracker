"""
Pydantic v2 models for raw and marked step-data chunks.

Every model mirrors the MongoDB document shape so serialisation is
a straight ``model.model_dump()`` call.

Design notes
------------
* A **raw chunk** captures exactly what the mobile client measured during a
  5-minute window: step counts, sensor data, GPS pings, activity recognition,
  and device metadata.
* A **marked chunk** extends the raw chunk with computed fraud risk scores
  produced by the 5-tier detection engine.
* 288 chunks cover a full 24-hour day (24 × 60 / 5 = 288).
"""

from __future__ import annotations

from datetime import datetime
from typing import Any, Optional

from pydantic import BaseModel, Field, field_validator


# ── Sub-models (embedded documents) ────────────────────────────

class HealthData(BaseModel):
    """Step / distance / calorie data from the phone's health APIs."""
    steps: int = Field(0, ge=0, description="Step count in the 5-min window.")
    distance_meters: float = Field(0.0, ge=0.0)
    calories: float = Field(0.0, ge=0.0)
    floors_climbed: int = Field(0, ge=0)
    active_minutes: float = Field(0.0, ge=0.0)


class SensorSample(BaseModel):
    """A single tri-axial accelerometer / gyroscope sample."""
    timestamp: float = Field(..., description="Unix epoch in seconds (with ms precision).")
    x: float = 0.0
    y: float = 0.0
    z: float = 0.0


class SensorData(BaseModel):
    """Raw sensor readings collected during the 5-min window.

    Accepts BOTH the original raw-sample format AND the newer aggregated
    format.  All aggregated fields are optional so the model is fully
    backward-compatible.
    """

    # ── Original raw fields ─────────────────────────────────────
    accelerometer: list[SensorSample] = Field(default_factory=list)
    gyroscope: list[SensorSample] = Field(default_factory=list)
    sampling_rate_hz: float = Field(0.0, ge=0.0, description="Nominal sampling rate.")
    magnitude_mean: Optional[float] = None
    magnitude_std: Optional[float] = None
    magnitude_max: Optional[float] = None

    # ── Per-sensor statistical summaries (aggregated format) ────
    accel_stats: Optional[dict] = Field(
        default=None,
        description=(
            "Aggregated accelerometer stats: mean_x/y/z, std_x/y/z, "
            "min_x/y/z, max_x/y/z, mag_mean, mag_std."
        ),
    )
    gyro_stats: Optional[dict] = Field(
        default=None,
        description="Aggregated gyroscope stats (same schema as accel_stats).",
    )
    mag_stats: Optional[dict] = Field(
        default=None,
        description="Aggregated magnetometer stats (same schema as accel_stats).",
    )
    baro_stats: Optional[dict] = Field(
        default=None,
        description=(
            "Aggregated barometer stats: mean_pressure, std_pressure, "
            "min_pressure, max_pressure."
        ),
    )

    # ── 1-second windowed magnitude timeseries (≤300 pts / 5-min chunk) ──
    accel_timeseries: Optional[list[dict]] = Field(
        default=None,
        description="[{t, mag_mean, mag_std}, ...] – 1-sec windows.",
    )
    gyro_timeseries: Optional[list[dict]] = Field(
        default=None,
        description="[{t, mag_mean, mag_std}, ...] – 1-sec windows.",
    )
    mag_timeseries: Optional[list[dict]] = Field(
        default=None,
        description="[{t, mag_mean, mag_std}, ...] – 1-sec windows.",
    )
    baro_timeseries: Optional[list[dict]] = Field(
        default=None,
        description="[{t, pressure}, ...] – 1-sec windows.",
    )

    # ── Client-computed spectral features ───────────────────────
    accel_spectral: Optional[dict] = Field(
        default=None,
        description=(
            "Pre-computed spectral features: dominant_freq_hz, "
            "band_powers {stationary, walking, running, mechanical}, "
            "spectral_entropy."
        ),
    )
    gyro_spectral: Optional[dict] = Field(
        default=None,
        description="Pre-computed gyroscope spectral features.",
    )


class GpsPoint(BaseModel):
    """A single GPS fix."""
    latitude: float = Field(..., ge=-90, le=90)
    longitude: float = Field(..., ge=-180, le=180)
    altitude: Optional[float] = None
    accuracy: Optional[float] = Field(None, ge=0)
    timestamp: float = Field(..., description="Unix epoch (or ISO8601 string – auto-converted).")

    @field_validator("timestamp", mode="before")
    @classmethod
    def _coerce_timestamp(cls, v: Any) -> float:
        if isinstance(v, (int, float)):
            return float(v)
        if isinstance(v, str):
            try:
                return datetime.fromisoformat(v.replace("Z", "+00:00")).timestamp()
            except (ValueError, TypeError):
                pass
        raise ValueError(f"timestamp must be a Unix epoch number or an ISO8601 string, got {type(v).__name__}")


class GpsData(BaseModel):
    """GPS data for the 5-min window."""
    points: list[GpsPoint] = Field(default_factory=list)
    total_distance_meters: float = Field(0.0, ge=0.0)
    average_speed_mps: float = Field(0.0, ge=0.0)


class ActivityData(BaseModel):
    """Activity recognition results from the phone OS."""
    detected_activity: str = Field(
        "unknown",
        description="Top activity label: still, walking, running, cycling, vehicle, unknown.",
    )
    confidence: float = Field(0.0, ge=0.0, le=100.0)
    is_stationary: bool = False


class DeviceInfo(BaseModel):
    """Metadata about the device that produced this chunk."""
    battery_level: Optional[float] = Field(None, ge=0.0, le=100.0)
    is_charging: Optional[bool] = None
    screen_on: Optional[bool] = None
    app_in_foreground: Optional[bool] = None


class DataSources(BaseModel):
    """Tracks which APIs actually produced data for this chunk."""
    health_api: bool = False
    accelerometer: bool = False
    gyroscope: bool = False
    gps: bool = False
    activity_recognition: bool = False


# ── Risk-scoring sub-models (for marked chunks) ────────────────

class TierScore(BaseModel):
    """Score + flags produced by a single detection tier."""
    score: float = Field(0.0, ge=0.0, le=1.0, description="0 = clean, 1 = certain fraud.")
    flags: list[str] = Field(default_factory=list, description="Human-readable flag labels.")
    details: dict[str, Any] = Field(
        default_factory=dict,
        description="Arbitrary details (thresholds, measured values, etc.).",
    )


class RiskScores(BaseModel):
    """Aggregated risk output from the 5-tier engine."""

    tier1_physical: TierScore = Field(default_factory=TierScore)
    tier2_machine: TierScore = Field(default_factory=TierScore)
    tier3_temporal: TierScore = Field(default_factory=TierScore)
    tier4_cross_modal: TierScore = Field(default_factory=TierScore)
    tier5_spectral: TierScore = Field(default_factory=TierScore)

    composite_score: float = Field(0.0, ge=0.0, le=1.0)
    risk_label: str = Field(
        "clean",
        description="One of: clean, low, medium, high, critical.",
    )

    # All 28 discrete flags coalesced into a flat list
    all_flags: list[str] = Field(default_factory=list)


class AnalysisMetadata(BaseModel):
    """Bookkeeping for when/how a chunk was analysed."""
    analyzed_at: Optional[datetime] = None
    engine_version: str = "1.0.0"
    analysis_duration_ms: Optional[float] = None


# ── Top-level chunk models ─────────────────────────────────────

class RawChunkModel(BaseModel):
    """Immutable 5-minute data chunk as received from the mobile client."""

    user_id: str = Field(..., min_length=1)
    date: str = Field(
        ...,
        pattern=r"^\d{4}-\d{2}-\d{2}$",
        description="ISO date string YYYY-MM-DD.",
    )
    chunk_index: int = Field(..., ge=0, le=287, description="0-based index (0-287).")

    # Timing
    start_time: datetime = Field(..., description="Window start (UTC).")
    end_time: datetime = Field(..., description="Window end (UTC).")

    # Payload
    health_data: HealthData = Field(default_factory=HealthData)
    sensor_data: SensorData = Field(default_factory=SensorData)
    gps_data: GpsData = Field(default_factory=GpsData)
    activity_data: ActivityData = Field(default_factory=ActivityData)
    device_info: DeviceInfo = Field(default_factory=DeviceInfo)
    data_sources: DataSources = Field(default_factory=DataSources)

    # Metadata
    received_at: Optional[datetime] = None
    client_version: str = ""

    @field_validator("chunk_index")
    @classmethod
    def _valid_chunk_index(cls, v: int) -> int:
        if not (0 <= v <= 287):
            raise ValueError("chunk_index must be 0-287 (288 chunks per day).")
        return v


class MarkedChunkModel(RawChunkModel):
    """A raw chunk extended with computed risk scores.

    Stored in the ``marked_chunks`` collection.  The raw data is
    **duplicated** so that marked_chunks are self-contained.
    """

    risk_scores: RiskScores = Field(default_factory=RiskScores)
    analysis_metadata: AnalysisMetadata = Field(default_factory=AnalysisMetadata)

    # Convenience top-level fields for indexing / querying
    composite_score: float = Field(0.0, ge=0.0, le=1.0)
    risk_label: str = Field("clean")


# ── Batch request / response envelopes ─────────────────────────

class BatchUploadRequest(BaseModel):
    """Wrapper for uploading multiple chunks at once."""
    chunks: list[RawChunkModel] = Field(
        ...,
        min_length=1,
        max_length=288,
        description="One or more raw chunks to ingest.",
    )


class MarkedBatchUploadRequest(BaseModel):
    """Wrapper for uploading pre-scored marked chunks."""
    chunks: list[MarkedChunkModel] = Field(
        ...,
        min_length=1,
        max_length=288,
    )


class BatchUploadResponse(BaseModel):
    """Result of a batch upload operation."""
    inserted: int = Field(0, description="Number of new documents inserted.")
    updated: int = Field(0, description="Number of existing documents updated (upsert).")
    errors: list[str] = Field(default_factory=list)
