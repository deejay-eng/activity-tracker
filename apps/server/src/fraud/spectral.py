"""
FFT-based spectral analysis for detecting mechanical step-faking.

Uses ``scipy.fft`` and ``numpy`` to identify telltale frequency peaks
that distinguish human walking from washing machines, fan motors,
hand-shaking, and vehicle vibrations.

All public functions accept raw numpy arrays and return plain Python
types suitable for JSON serialisation.
"""

from __future__ import annotations

import logging
from dataclasses import dataclass, field
from typing import Any

import numpy as np
from numpy.typing import NDArray
from scipy.fft import rfft, rfftfreq

logger = logging.getLogger(__name__)


@dataclass
class SpectralResult:
    """Container for spectral analysis output."""
    dominant_frequency_hz: float = 0.0
    dominant_magnitude: float = 0.0
    washing_machine: bool = False
    fan_motor: bool = False
    hand_shaking: bool = False
    vehicle_vibration: bool = False
    flags: list[str] = field(default_factory=list)
    details: dict[str, Any] = field(default_factory=dict)


# ── Core FFT helpers ────────────────────────────────────────────

def compute_magnitude_spectrum(
    signal: NDArray[np.floating],
) -> NDArray[np.floating]:
    """Return the **magnitude** spectrum of *signal* (one-sided).

    Parameters
    ----------
    signal : 1-D array
        Time-domain signal (e.g. accelerometer magnitude).

    Returns
    -------
    1-D array of the same dtype as the FFT output.
    """
    n = len(signal)
    if n == 0:
        return np.array([], dtype=np.float64)

    # Remove DC offset
    signal = signal - np.mean(signal)
    # Apply Hanning window to reduce spectral leakage
    window = np.hanning(n)
    windowed = signal * window

    spectrum = rfft(windowed)
    magnitudes = np.abs(spectrum) * (2.0 / n)
    return magnitudes


def find_dominant_frequency(
    signal: NDArray[np.floating],
    sampling_rate: float,
) -> tuple[float, float]:
    """Find the frequency with the highest energy.

    Returns ``(frequency_hz, magnitude)``.
    """
    n = len(signal)
    if n < 4 or sampling_rate <= 0:
        return 0.0, 0.0

    magnitudes = compute_magnitude_spectrum(signal)
    freqs = rfftfreq(n, d=1.0 / sampling_rate)

    # Ignore DC (index 0) and anything below 0.1 Hz
    valid_mask = freqs >= 0.1
    if not np.any(valid_mask):
        return 0.0, 0.0

    valid_mags = magnitudes[valid_mask]
    valid_freqs = freqs[valid_mask]

    peak_idx = int(np.argmax(valid_mags))
    return float(valid_freqs[peak_idx]), float(valid_mags[peak_idx])


# ── Mechanical pattern detectors ────────────────────────────────

def _band_energy(
    magnitudes: NDArray[np.floating],
    freqs: NDArray[np.floating],
    low: float,
    high: float,
) -> float:
    """Sum energy in the frequency band [low, high] Hz."""
    mask = (freqs >= low) & (freqs <= high)
    if not np.any(mask):
        return 0.0
    return float(np.sum(magnitudes[mask] ** 2))


def detect_washing_machine(
    magnitudes: NDArray[np.floating],
    sampling_rate: float,
    signal_length: int,
) -> tuple[bool, dict[str, Any]]:
    """Detect washing-machine vibration.

    Washing machines produce strong, narrow peaks between **0.8 – 3 Hz**
    (corresponding to 48 – 180 RPM drum speed) with very high spectral
    concentration (low spectral entropy).
    """
    if signal_length < 4 or sampling_rate <= 0:
        return False, {}

    freqs = rfftfreq(signal_length, d=1.0 / sampling_rate)
    total = float(np.sum(magnitudes ** 2)) or 1e-12
    band = _band_energy(magnitudes, freqs, 0.8, 3.0)
    ratio = band / total

    # Very narrow peak → high concentration
    detected = ratio > 0.65
    details = {
        "band_hz": "0.8-3.0",
        "band_energy_ratio": round(ratio, 4),
        "threshold": 0.65,
    }
    return detected, details


def detect_fan_motor(
    magnitudes: NDArray[np.floating],
    sampling_rate: float,
    signal_length: int,
) -> tuple[bool, dict[str, Any]]:
    """Detect fan / motor vibration.

    Fans produce a strong fundamental between **15 – 60 Hz** with clear
    harmonics (2×, 3× fundamental).
    """
    if signal_length < 4 or sampling_rate <= 0:
        return False, {}

    freqs = rfftfreq(signal_length, d=1.0 / sampling_rate)
    total = float(np.sum(magnitudes ** 2)) or 1e-12
    band = _band_energy(magnitudes, freqs, 15.0, 60.0)
    ratio = band / total

    detected = ratio > 0.55
    details = {
        "band_hz": "15.0-60.0",
        "band_energy_ratio": round(ratio, 4),
        "threshold": 0.55,
    }
    return detected, details


def detect_hand_shaking(
    magnitudes: NDArray[np.floating],
    sampling_rate: float,
    signal_length: int,
) -> tuple[bool, dict[str, Any]]:
    """Detect manual hand-shaking.

    Hand-shaking produces broadband energy in **3 – 8 Hz** with high
    variance across the band (less peaked than machines).
    """
    if signal_length < 4 or sampling_rate <= 0:
        return False, {}

    freqs = rfftfreq(signal_length, d=1.0 / sampling_rate)
    total = float(np.sum(magnitudes ** 2)) or 1e-12
    band = _band_energy(magnitudes, freqs, 3.0, 8.0)
    ratio = band / total

    # Also check that it's "spread" – not a single peak
    mask = (freqs >= 3.0) & (freqs <= 8.0)
    if np.any(mask):
        band_mags = magnitudes[mask]
        cv = float(np.std(band_mags) / (np.mean(band_mags) + 1e-12))
    else:
        cv = 0.0

    # High ratio + moderate spread → hand shaking
    detected = ratio > 0.50 and cv < 1.5
    details = {
        "band_hz": "3.0-8.0",
        "band_energy_ratio": round(ratio, 4),
        "coefficient_of_variation": round(cv, 4),
        "threshold_ratio": 0.50,
        "threshold_cv": 1.5,
    }
    return detected, details


def detect_vehicle_vibration(
    magnitudes: NDArray[np.floating],
    sampling_rate: float,
    signal_length: int,
) -> tuple[bool, dict[str, Any]]:
    """Detect vehicle engine / road vibration.

    Vehicles produce broadband low-frequency energy **1 – 15 Hz** with
    relatively flat spectral shape.
    """
    if signal_length < 4 or sampling_rate <= 0:
        return False, {}

    freqs = rfftfreq(signal_length, d=1.0 / sampling_rate)
    total = float(np.sum(magnitudes ** 2)) or 1e-12
    band = _band_energy(magnitudes, freqs, 1.0, 15.0)
    ratio = band / total

    # Flatness check – spectral entropy should be high
    mask = (freqs >= 1.0) & (freqs <= 15.0)
    if np.any(mask):
        band_mags = magnitudes[mask]
        psd = band_mags ** 2
        psd_norm = psd / (np.sum(psd) + 1e-12)
        entropy = float(-np.sum(psd_norm * np.log2(psd_norm + 1e-12)))
    else:
        entropy = 0.0

    max_entropy = np.log2(max(np.sum(mask), 1))
    normalised_entropy = entropy / (max_entropy + 1e-12)

    detected = ratio > 0.60 and normalised_entropy > 0.70
    details = {
        "band_hz": "1.0-15.0",
        "band_energy_ratio": round(ratio, 4),
        "spectral_entropy": round(normalised_entropy, 4),
        "threshold_ratio": 0.60,
        "threshold_entropy": 0.70,
    }
    return detected, details


# ── Composite spectral analysis ─────────────────────────────────

def run_spectral_analysis(
    accel_magnitudes: NDArray[np.floating],
    sampling_rate: float,
) -> SpectralResult:
    """Run the full spectral analysis pipeline on a chunk's accelerometer data.

    Parameters
    ----------
    accel_magnitudes : 1-D array
        Accelerometer magnitude (sqrt(x²+y²+z²)) time series.
    sampling_rate : float
        Sampling rate in Hz.

    Returns
    -------
    SpectralResult
    """
    result = SpectralResult()
    n = len(accel_magnitudes)
    if n < 4 or sampling_rate <= 0:
        return result

    spectrum = compute_magnitude_spectrum(accel_magnitudes)
    dom_freq, dom_mag = find_dominant_frequency(accel_magnitudes, sampling_rate)
    result.dominant_frequency_hz = dom_freq
    result.dominant_magnitude = dom_mag

    # Run each detector
    wm, wm_d = detect_washing_machine(spectrum, sampling_rate, n)
    fm, fm_d = detect_fan_motor(spectrum, sampling_rate, n)
    hs, hs_d = detect_hand_shaking(spectrum, sampling_rate, n)
    vv, vv_d = detect_vehicle_vibration(spectrum, sampling_rate, n)

    result.washing_machine = wm
    result.fan_motor = fm
    result.hand_shaking = hs
    result.vehicle_vibration = vv

    result.details = {
        "dominant_frequency_hz": dom_freq,
        "dominant_magnitude": dom_mag,
        "washing_machine": wm_d,
        "fan_motor": fm_d,
        "hand_shaking": hs_d,
        "vehicle_vibration": vv_d,
    }

    if wm:
        result.flags.append("SPECTRAL_WASHING_MACHINE")
    if fm:
        result.flags.append("SPECTRAL_FAN_MOTOR")
    if hs:
        result.flags.append("SPECTRAL_HAND_SHAKING")
    if vv:
        result.flags.append("SPECTRAL_VEHICLE_VIBRATION")

    return result
