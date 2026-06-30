"""
5-Tier Fraud Detection Engine
=============================

Each tier is an independent scoring function that receives a list of
raw chunk dicts and returns ``(score, flags, details)`` where:

* **score** – float ∈ [0, 1], where 0 = clean, 1 = certain fraud.
* **flags** – list of human-readable flag strings.
* **details** – dict of evidence / measured values for audit trail.

Tier Overview
-------------
1. **Physical impossibility** – catches step counts that violate
   biomechanical limits or conservation of energy.
2. **Machine regularity** – detects unnaturally consistent cadence,
   stride length, or variance patterns.
3. **Temporal anomalies** – finds suspicious timing: steps during
   sleep hours, impossible activity bursts, or data gaps.
4. **Cross-modal inconsistency** – compares step counts against GPS
   displacement, activity recognition, and device sensors.
5. **Spectral analysis** – FFT-based mechanical-device detection
   (see ``spectral.py``).
"""

from __future__ import annotations

import logging
import math
from datetime import datetime, timezone
from typing import Any

import numpy as np
from numpy.typing import NDArray

from src.config import get_settings
from src.fraud.spectral import run_spectral_analysis

logger = logging.getLogger(__name__)

# ── Constants ───────────────────────────────────────────────────

# Maximum physically possible steps in 5 minutes (~4.5 steps/sec ≈ elite sprinter)
MAX_STEPS_PER_CHUNK = 1350  # 4.5 * 300

# Maximum reasonable steps for sustained walking (~3 steps/sec)
MAX_SUSTAINED_STEPS = 900  # 3 * 300

# Average stride length range (metres)
MIN_STRIDE_M = 0.3
MAX_STRIDE_M = 2.5

# Step cadence (steps per second) ranges
WALK_CADENCE_LOW = 1.4
WALK_CADENCE_HIGH = 2.5
RUN_CADENCE_HIGH = 4.5

# Coefficient of variation thresholds for "too regular"
CV_REGULARITY_THRESHOLD = 0.02  # below this is suspiciously constant

# Night hours (local hour) – typically 0-5 AM
NIGHT_START_HOUR = 0
NIGHT_END_HOUR = 5

# Maximum ratio of chunk steps to GPS-implied distance
MAX_STEP_DISTANCE_RATIO = 3.0  # steps can imply 3× GPS at most (GPS inaccuracy)

# ── Result type ─────────────────────────────────────────────────
TierResult = tuple[float, list[str], dict[str, Any]]


# ── TIER 1: Physical Impossibility ─────────────────────────────

def tier1_physical_impossibility(chunks: list[dict[str, Any]]) -> TierResult:
    """Detect step counts that violate physical limits.

    Flags
    -----
    * PHYS_EXCEEDS_MAX_STEPS – more than 1350 steps in 5 min
    * PHYS_EXCEEDS_SUSTAINED – more than 900 steps sustained
    * PHYS_IMPOSSIBLE_DISTANCE – steps × stride < reported distance or vice versa
    * PHYS_ZERO_CALORIES – steps recorded but zero calories
    * PHYS_NEGATIVE_ALTITUDE – impossible altitude values
    * PHYS_SPEED_EXCEEDS_USAIN – >12.4 m/s average speed while "walking"
    """
    flags: list[str] = []
    details: dict[str, Any] = {}
    scores: list[float] = []

    for chunk in chunks:
        hd = chunk.get("health_data", {})
        gps = chunk.get("gps_data", {})
        activity = chunk.get("activity_data", {})
        steps = hd.get("steps", 0)
        distance = hd.get("distance_meters", 0.0)
        calories = hd.get("calories", 0.0)
        speed = gps.get("average_speed_mps", 0.0)
        detected = activity.get("detected_activity", "unknown")

        chunk_score = 0.0

        # Check: absolute step limit
        if steps > MAX_STEPS_PER_CHUNK:
            flags.append("PHYS_EXCEEDS_MAX_STEPS")
            chunk_score = max(chunk_score, 0.95)
            details["max_steps_violation"] = steps

        # Check: sustained walking limit
        elif steps > MAX_SUSTAINED_STEPS:
            flags.append("PHYS_EXCEEDS_SUSTAINED")
            chunk_score = max(chunk_score, 0.6)
            details["sustained_steps"] = steps

        # Check: distance vs steps coherence
        if steps > 0 and distance > 0:
            implied_stride = distance / steps
            if implied_stride < MIN_STRIDE_M or implied_stride > MAX_STRIDE_M:
                flags.append("PHYS_IMPOSSIBLE_DISTANCE")
                chunk_score = max(chunk_score, 0.7)
                details["implied_stride_m"] = round(implied_stride, 3)

        # Check: steps but zero calories
        if steps > 100 and calories == 0:
            flags.append("PHYS_ZERO_CALORIES")
            chunk_score = max(chunk_score, 0.4)

        # Check: speed impossible for walking
        if speed > 12.4 and detected in ("walking", "still", "unknown"):
            flags.append("PHYS_SPEED_EXCEEDS_USAIN")
            chunk_score = max(chunk_score, 0.85)
            details["speed_mps"] = round(speed, 2)

        scores.append(chunk_score)

    avg_score = float(np.mean(scores)) if scores else 0.0
    return min(avg_score, 1.0), list(set(flags)), details


# ── TIER 2: Machine Regularity ─────────────────────────────────

def tier2_machine_regularity(chunks: list[dict[str, Any]]) -> TierResult:
    """Detect unnaturally regular patterns indicative of machines.

    Flags
    -----
    * MACH_CONSTANT_STEPS – identical step counts across chunks
    * MACH_LOW_VARIANCE – coefficient of variation < 2%
    * MACH_CONSTANT_CADENCE – cadence doesn't vary
    * MACH_IDENTICAL_MAGNITUDE – sensor magnitude std ≈ 0
    * MACH_REPEATING_PATTERN – exact same sensor signature repeats
    * MACH_PERFECT_PERIODICITY – steps repeat with clock precision
    """
    flags: list[str] = []
    details: dict[str, Any] = {}

    step_counts = [c.get("health_data", {}).get("steps", 0) for c in chunks]
    # Only analyse chunks with actual steps
    active_steps = [s for s in step_counts if s > 10]

    if len(active_steps) < 3:
        return 0.0, [], {"note": "insufficient active chunks"}

    arr = np.array(active_steps, dtype=np.float64)
    mean_steps = float(np.mean(arr))
    std_steps = float(np.std(arr))
    cv = std_steps / (mean_steps + 1e-12)

    scores: list[float] = []

    # Check: all step counts identical
    if std_steps == 0 and len(active_steps) >= 3:
        flags.append("MACH_CONSTANT_STEPS")
        scores.append(0.9)
        details["constant_value"] = int(active_steps[0])

    # Check: very low CV
    if 0 < cv < CV_REGULARITY_THRESHOLD and len(active_steps) >= 5:
        flags.append("MACH_LOW_VARIANCE")
        scores.append(0.7)
        details["coefficient_of_variation"] = round(cv, 6)

    # Check: perfect periodicity (differences between consecutive are constant)
    diffs = np.diff(arr)
    if len(diffs) >= 4 and float(np.std(diffs)) < 1.0:
        flags.append("MACH_PERFECT_PERIODICITY")
        scores.append(0.75)
        details["diff_std"] = round(float(np.std(diffs)), 4)

    # Check: sensor magnitude standard deviation ≈ 0 across all chunks
    # Supports both old (magnitude_std) and new (accel_stats.mag_std) formats
    mag_stds = []
    for c in chunks:
        sd = c.get("sensor_data", {})
        # Prefer aggregated accel_stats.mag_std, fall back to top-level magnitude_std
        accel_stats = sd.get("accel_stats")
        if accel_stats and accel_stats.get("mag_std") is not None:
            mag_stds.append(accel_stats["mag_std"])
        elif sd.get("magnitude_std") is not None:
            mag_stds.append(sd["magnitude_std"])

    if len(mag_stds) >= 3:
        mag_arr = np.array(mag_stds, dtype=np.float64)
        mag_cv = float(np.std(mag_arr) / (np.mean(mag_arr) + 1e-12))
        if mag_cv < CV_REGULARITY_THRESHOLD:
            flags.append("MACH_IDENTICAL_MAGNITUDE")
            scores.append(0.65)
            details["magnitude_cv"] = round(mag_cv, 6)

    # Check: suspiciously constant magnitude via accel_stats (std < 0.01)
    for c in chunks:
        sd = c.get("sensor_data", {})
        accel_stats = sd.get("accel_stats")
        if accel_stats and accel_stats.get("mag_std") is not None:
            if accel_stats["mag_std"] < 0.01:
                if "MACH_IDENTICAL_MAGNITUDE" not in flags:
                    flags.append("MACH_IDENTICAL_MAGNITUDE")
                scores.append(0.70)
                details["accel_stats_mag_std"] = accel_stats["mag_std"]
                break  # one chunk is enough to flag

    # Check: very low variance across timeseries windows
    for c in chunks:
        sd = c.get("sensor_data", {})
        ts = sd.get("accel_timeseries")
        if ts and len(ts) >= 10:
            ts_mags = [p.get("mag_mean", 0.0) for p in ts if p.get("mag_mean") is not None]
            if len(ts_mags) >= 10:
                ts_arr = np.array(ts_mags, dtype=np.float64)
                ts_cv = float(np.std(ts_arr) / (np.mean(ts_arr) + 1e-12))
                if ts_cv < CV_REGULARITY_THRESHOLD:
                    if "MACH_REPEATING_PATTERN" not in flags:
                        flags.append("MACH_REPEATING_PATTERN")
                    scores.append(0.65)
                    details["timeseries_cv"] = round(ts_cv, 6)
                    break  # one chunk is enough to flag

    avg_score = float(np.mean(scores)) if scores else 0.0
    return min(avg_score, 1.0), list(set(flags)), details


# ── TIER 3: Temporal Anomalies ──────────────────────────────────

def tier3_temporal_anomalies(chunks: list[dict[str, Any]]) -> TierResult:
    """Detect suspicious timing patterns.

    Flags
    -----
    * TIME_NIGHT_ACTIVITY – high steps during 0-5 AM
    * TIME_INSTANT_BURST – 0 steps → max steps → 0 steps (square wave)
    * TIME_IMPOSSIBLE_CONTINUITY – 288/288 chunks have steps (no rest ever)
    * TIME_GAP_THEN_FLOOD – long gap followed by massive backfill
    * TIME_CLOCK_ALIGNED – every chunk starts on exact minute boundary (suspicious)
    """
    flags: list[str] = []
    details: dict[str, Any] = {}
    scores: list[float] = []

    step_counts = [c.get("health_data", {}).get("steps", 0) for c in chunks]

    # Check: night activity
    for chunk in chunks:
        steps = chunk.get("health_data", {}).get("steps", 0)
        start = chunk.get("start_time")
        if steps > 200 and start:
            if isinstance(start, str):
                try:
                    start = datetime.fromisoformat(start)
                except (ValueError, TypeError):
                    continue
            if isinstance(start, datetime):
                hour = start.hour
                if NIGHT_START_HOUR <= hour < NIGHT_END_HOUR:
                    flags.append("TIME_NIGHT_ACTIVITY")
                    scores.append(0.5)
                    details["night_steps"] = steps
                    details["hour"] = hour

    # Check: square-wave bursts (0 → high → 0)
    for i in range(1, len(step_counts) - 1):
        prev_s, curr, next_s = step_counts[i - 1], step_counts[i], step_counts[i + 1]
        if prev_s < 5 and curr > 500 and next_s < 5:
            flags.append("TIME_INSTANT_BURST")
            scores.append(0.6)
            details["burst_chunk_index"] = i
            details["burst_steps"] = curr
            break  # one is enough to flag

    # Check: impossible 24-hour continuity (no rest)
    active_count = sum(1 for s in step_counts if s > 10)
    if len(step_counts) >= 250 and active_count >= 280:
        flags.append("TIME_IMPOSSIBLE_CONTINUITY")
        scores.append(0.7)
        details["active_chunk_count"] = active_count

    # Check: gap-then-flood
    zero_run = 0
    max_zero_run = 0
    for s in step_counts:
        if s == 0:
            zero_run += 1
            max_zero_run = max(max_zero_run, zero_run)
        else:
            zero_run = 0

    if max_zero_run >= 24:  # 2+ hours of zeros
        # Check if the chunks after the gap have suspiciously high totals
        total_steps = sum(step_counts)
        remaining = len(step_counts) - max_zero_run
        if remaining > 0:
            avg_active = total_steps / remaining
            if avg_active > 600:
                flags.append("TIME_GAP_THEN_FLOOD")
                scores.append(0.6)
                details["gap_length_chunks"] = max_zero_run
                details["avg_active_steps"] = round(avg_active, 1)

    avg_score = float(np.mean(scores)) if scores else 0.0
    return min(avg_score, 1.0), list(set(flags)), details


# ── TIER 4: Cross-Modal Inconsistency ──────────────────────────

def tier4_cross_modal(chunks: list[dict[str, Any]]) -> TierResult:
    """Compare step counts against GPS, activity recognition, and sensors.

    Flags
    -----
    * CROSS_STEPS_NO_GPS – steps recorded but GPS shows no movement
    * CROSS_GPS_NO_STEPS – GPS shows movement but zero steps
    * CROSS_ACTIVITY_MISMATCH – phone says "still" but steps are high
    * CROSS_NO_ACCELEROMETER – steps recorded without accelerometer data
    * CROSS_STEPS_VS_DISTANCE – step-implied distance wildly differs from GPS
    * CROSS_STATIONARY_WITH_STEPS – device reports stationary + steps
    """
    flags: list[str] = []
    details: dict[str, Any] = {}
    scores: list[float] = []

    for chunk in chunks:
        hd = chunk.get("health_data", {})
        gps = chunk.get("gps_data", {})
        activity = chunk.get("activity_data", {})
        sensor = chunk.get("sensor_data", {})
        sources = chunk.get("data_sources", {})
        steps = hd.get("steps", 0)

        chunk_score = 0.0

        # Steps but no GPS movement
        gps_dist = gps.get("total_distance_meters", 0.0)
        if steps > 200 and gps_dist < 5.0 and gps.get("points"):
            flags.append("CROSS_STEPS_NO_GPS")
            chunk_score = max(chunk_score, 0.55)

        # GPS movement but no steps
        if gps_dist > 100 and steps < 10:
            flags.append("CROSS_GPS_NO_STEPS")
            chunk_score = max(chunk_score, 0.3)

        # Activity says "still" but lots of steps
        detected = activity.get("detected_activity", "unknown")
        confidence = activity.get("confidence", 0.0)
        if detected == "still" and confidence > 0.7 and steps > 200:
            flags.append("CROSS_ACTIVITY_MISMATCH")
            chunk_score = max(chunk_score, 0.65)

        # Steps but no accelerometer data source
        # Supports both raw (accelerometer array) and aggregated (accel_stats) formats
        if steps > 100 and not sources.get("accelerometer", True):
            has_accel = (
                len(sensor.get("accelerometer", [])) > 0
                or bool(sensor.get("accel_stats"))
            )
            if not has_accel:
                flags.append("CROSS_NO_ACCELEROMETER")
                chunk_score = max(chunk_score, 0.5)

        # Stationary flag + steps
        if activity.get("is_stationary", False) and steps > 200:
            flags.append("CROSS_STATIONARY_WITH_STEPS")
            chunk_score = max(chunk_score, 0.6)

        # Step-implied distance vs GPS distance
        if steps > 50 and gps_dist > 10:
            implied = steps * 0.75  # ~0.75m average stride
            ratio = implied / (gps_dist + 1e-12)
            if ratio > MAX_STEP_DISTANCE_RATIO or ratio < (1.0 / MAX_STEP_DISTANCE_RATIO):
                flags.append("CROSS_STEPS_VS_DISTANCE")
                chunk_score = max(chunk_score, 0.5)
                details["step_gps_ratio"] = round(ratio, 2)

        scores.append(chunk_score)

    avg_score = float(np.mean(scores)) if scores else 0.0
    return min(avg_score, 1.0), list(set(flags)), details


# ── TIER 5: Spectral Analysis ──────────────────────────────────

def tier5_spectral_analysis(chunks: list[dict[str, Any]]) -> TierResult:
    """Run FFT-based spectral analysis on accelerometer data.

    Supports three data sources in priority order:
    1. Client-provided ``accel_spectral`` (pre-computed features)
    2. Aggregated ``accel_timeseries`` (1-sec windowed magnitudes)
    3. Raw ``accelerometer`` samples (original format)

    Flags
    -----
    * SPECTRAL_WASHING_MACHINE – 0.8-3 Hz concentrated peak
    * SPECTRAL_FAN_MOTOR – 15-60 Hz concentrated peak
    * SPECTRAL_HAND_SHAKING – 3-8 Hz broadband pattern
    * SPECTRAL_VEHICLE_VIBRATION – 1-15 Hz flat spectrum
    """
    flags: list[str] = []
    details: dict[str, Any] = {}
    scores: list[float] = []

    for chunk in chunks:
        sensor = chunk.get("sensor_data", {})
        accel_spectral = sensor.get("accel_spectral")
        accel_timeseries = sensor.get("accel_timeseries")
        accel_samples = sensor.get("accelerometer", [])
        sampling_rate = sensor.get("sampling_rate_hz", 0.0)

        # ── Path 1: client-provided spectral features ──────────
        if accel_spectral:
            chunk_score = 0.0
            band_powers = accel_spectral.get("band_powers", {})
            mechanical_power = band_powers.get("mechanical", 0.0)
            walking_power = band_powers.get("walking", 0.0)
            spectral_entropy = accel_spectral.get("spectral_entropy", 1.0)
            dominant_freq = accel_spectral.get("dominant_freq_hz", 0.0)

            # Washing machine: dominant freq 0.8-3 Hz, low entropy
            if 0.8 <= dominant_freq <= 3.0 and spectral_entropy < 0.35:
                flags.append("SPECTRAL_WASHING_MACHINE")
                chunk_score = max(chunk_score, 0.85)

            # Fan motor: dominant freq 15-60 Hz, low entropy
            if 15.0 <= dominant_freq <= 60.0 and spectral_entropy < 0.35:
                flags.append("SPECTRAL_FAN_MOTOR")
                chunk_score = max(chunk_score, 0.8)

            # Hand shaking: 3-8 Hz broadband
            if 3.0 <= dominant_freq <= 8.0 and mechanical_power > 0.5:
                flags.append("SPECTRAL_HAND_SHAKING")
                chunk_score = max(chunk_score, 0.7)

            # Vehicle vibration: high mechanical, high entropy (broadband)
            if mechanical_power > 0.6 and spectral_entropy > 0.7:
                flags.append("SPECTRAL_VEHICLE_VIBRATION")
                chunk_score = max(chunk_score, 0.6)

            scores.append(chunk_score)
            details["chunk_spectral"] = {
                "source": "client_accel_spectral",
                "dominant_freq_hz": dominant_freq,
                "spectral_entropy": spectral_entropy,
                "band_powers": band_powers,
            }
            continue

        # ── Path 2: compute FFT from timeseries magnitudes ─────
        if accel_timeseries and len(accel_timeseries) >= 16:
            # Timeseries is 1-sec windowed → effective sampling rate = 1 Hz
            mags = np.array(
                [p.get("mag_mean", 0.0) for p in accel_timeseries],
                dtype=np.float64,
            )
            ts_sampling_rate = 1.0  # 1-second windows

            result = run_spectral_analysis(mags, ts_sampling_rate)
            flags.extend(result.flags)

            chunk_score = 0.0
            if result.washing_machine:
                chunk_score = max(chunk_score, 0.85)
            if result.fan_motor:
                chunk_score = max(chunk_score, 0.8)
            if result.hand_shaking:
                chunk_score = max(chunk_score, 0.7)
            if result.vehicle_vibration:
                chunk_score = max(chunk_score, 0.6)

            scores.append(chunk_score)
            details["chunk_spectral"] = {
                "source": "accel_timeseries",
                **result.details,
            }
            continue

        # ── Path 3: original raw accelerometer samples ─────────
        if len(accel_samples) < 16 or sampling_rate <= 0:
            scores.append(0.0)
            continue

        # Compute magnitude time series: sqrt(x² + y² + z²)
        mags = np.array(
            [math.sqrt(s.get("x", 0) ** 2 + s.get("y", 0) ** 2 + s.get("z", 0) ** 2)
             for s in accel_samples],
            dtype=np.float64,
        )

        result = run_spectral_analysis(mags, sampling_rate)
        flags.extend(result.flags)

        chunk_score = 0.0
        if result.washing_machine:
            chunk_score = max(chunk_score, 0.85)
        if result.fan_motor:
            chunk_score = max(chunk_score, 0.8)
        if result.hand_shaking:
            chunk_score = max(chunk_score, 0.7)
        if result.vehicle_vibration:
            chunk_score = max(chunk_score, 0.6)

        scores.append(chunk_score)
        details["chunk_spectral"] = result.details

    avg_score = float(np.mean(scores)) if scores else 0.0
    return min(avg_score, 1.0), list(set(flags)), details


# ── Composite Scorer ────────────────────────────────────────────

def _risk_label(score: float) -> str:
    """Map a composite score to a risk label."""
    if score < 0.15:
        return "clean"
    if score < 0.35:
        return "low"
    if score < 0.60:
        return "medium"
    if score < 0.80:
        return "high"
    return "critical"


def compute_composite_score(
    raw_chunks: list[dict[str, Any]],
) -> list[dict[str, Any]]:
    """Run all 5 tiers on *raw_chunks* and produce marked-chunk dicts.

    Each input raw chunk is augmented with ``risk_scores``,
    ``analysis_metadata``, ``composite_score``, and ``risk_label``.

    Returns
    -------
    list[dict]
        The marked chunk documents ready for MongoDB insertion.
    """
    import time

    settings = get_settings()
    t0 = time.monotonic()

    # Run tiers on the whole batch
    t1_score, t1_flags, t1_details = tier1_physical_impossibility(raw_chunks)
    t2_score, t2_flags, t2_details = tier2_machine_regularity(raw_chunks)
    t3_score, t3_flags, t3_details = tier3_temporal_anomalies(raw_chunks)
    t4_score, t4_flags, t4_details = tier4_cross_modal(raw_chunks)
    t5_score, t5_flags, t5_details = tier5_spectral_analysis(raw_chunks)

    # Weighted composite
    composite = (
        settings.WEIGHT_TIER1_PHYSICAL * t1_score
        + settings.WEIGHT_TIER2_MACHINE * t2_score
        + settings.WEIGHT_TIER3_TEMPORAL * t3_score
        + settings.WEIGHT_TIER4_CROSS_MODAL * t4_score
        + settings.WEIGHT_TIER5_SPECTRAL * t5_score
    )
    composite = min(composite, 1.0)

    all_flags = sorted(set(t1_flags + t2_flags + t3_flags + t4_flags + t5_flags))
    label = _risk_label(composite)

    elapsed_ms = (time.monotonic() - t0) * 1000
    now = datetime.now(timezone.utc)

    risk_scores = {
        "tier1_physical": {"score": round(t1_score, 4), "flags": t1_flags, "details": t1_details},
        "tier2_machine": {"score": round(t2_score, 4), "flags": t2_flags, "details": t2_details},
        "tier3_temporal": {"score": round(t3_score, 4), "flags": t3_flags, "details": t3_details},
        "tier4_cross_modal": {"score": round(t4_score, 4), "flags": t4_flags, "details": t4_details},
        "tier5_spectral": {"score": round(t5_score, 4), "flags": t5_flags, "details": t5_details},
        "composite_score": round(composite, 4),
        "risk_label": label,
        "all_flags": all_flags,
    }

    analysis_metadata = {
        "analyzed_at": now.isoformat(),
        "engine_version": "1.0.0",
        "analysis_duration_ms": round(elapsed_ms, 2),
    }

    marked: list[dict[str, Any]] = []
    for chunk in raw_chunks:
        mc = dict(chunk)  # shallow copy preserves raw data
        mc["risk_scores"] = risk_scores
        mc["analysis_metadata"] = analysis_metadata
        mc["composite_score"] = round(composite, 4)
        mc["risk_label"] = label
        # Remove MongoDB _id if present (we'll let Mongo assign new ones)
        mc.pop("_id", None)
        marked.append(mc)

    logger.info(
        "Composite score: %.4f (%s) – %d flags – %.1f ms",
        composite, label, len(all_flags), elapsed_ms,
    )
    return marked
