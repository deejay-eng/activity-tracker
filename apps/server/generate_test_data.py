"""
Test Data Generator for Fake Step Detector.

Generates synthetic 5-minute chunk data for testing fraud detection algorithms.
Supports multiple scenarios:
1. Real walking (green - normal patterns)
2. Phone swing machine (orange/red - mechanical regularity)
3. Washing machine (red - spectral signature)
4. Vehicle vibration (red - GPS + spectral)
5. Software injection (red - hardware mismatch)
6. Hand shaking (orange - spectral noise)
7. Night fraud (yellow/orange - temporal anomaly)
8. Mixed day (various risk levels)

Usage:
    python generate_test_data.py --scenario real_walk --output ./test_data/
    python generate_test_data.py --scenario all --output ./test_data/
"""

import json
import uuid
import random
import math
import argparse
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any


# Constants
CHUNKS_PER_DAY = 288
CHUNK_DURATION_MINUTES = 5
ACCEL_SAMPLING_RATE = 50  # Hz


def generate_chunk_id() -> str:
    return str(uuid.uuid4())


def chunk_time(date: str, index: int) -> tuple[str, str]:
    """Generate start and end ISO timestamps for a chunk."""
    base = datetime.fromisoformat(f"{date}T00:00:00+00:00")
    start = base + timedelta(minutes=index * CHUNK_DURATION_MINUTES)
    end = base + timedelta(minutes=(index + 1) * CHUNK_DURATION_MINUTES)
    return start.isoformat(), end.isoformat()


def generate_accel_samples(
    n_samples: int,
    pattern: str = "walking",
    frequency: float = 1.8,
) -> list[dict]:
    """Generate accelerometer samples for a given pattern."""
    samples = []
    dt = 1.0 / ACCEL_SAMPLING_RATE

    for i in range(n_samples):
        t = i * dt

        if pattern == "walking":
            # Natural walking: ~1.8 Hz dominant with noise
            x = 0.5 * math.sin(2 * math.pi * frequency * t) + random.gauss(0, 0.15)
            y = 9.81 + 0.3 * math.sin(2 * math.pi * frequency * t + 1.0) + random.gauss(0, 0.1)
            z = 0.2 * math.sin(2 * math.pi * frequency * 2 * t) + random.gauss(0, 0.1)
        elif pattern == "washing_machine":
            # Strong 12-15 Hz periodic vibration
            wm_freq = 13.0
            x = 2.0 * math.sin(2 * math.pi * wm_freq * t) + random.gauss(0, 0.3)
            y = 9.81 + 1.5 * math.sin(2 * math.pi * wm_freq * t + 0.5) + random.gauss(0, 0.2)
            z = 1.8 * math.sin(2 * math.pi * wm_freq * t + 1.0) + random.gauss(0, 0.25)
        elif pattern == "fan_motor":
            # Rotational frequency with harmonics
            base_freq = 8.0
            x = 1.0 * math.sin(2 * math.pi * base_freq * t)
            x += 0.5 * math.sin(2 * math.pi * 2 * base_freq * t)
            x += 0.3 * math.sin(2 * math.pi * 3 * base_freq * t)
            x += random.gauss(0, 0.1)
            y = 9.81 + 0.8 * math.sin(2 * math.pi * base_freq * t + 0.5)
            z = 0.6 * math.sin(2 * math.pi * base_freq * t + 1.0)
        elif pattern == "hand_shaking":
            # Broadband high-frequency noise
            x = random.gauss(0, 2.0) + 0.5 * math.sin(2 * math.pi * 7 * t)
            y = 9.81 + random.gauss(0, 1.5)
            z = random.gauss(0, 1.8) + 0.3 * math.sin(2 * math.pi * 9 * t)
        elif pattern == "vehicle":
            # Low-frequency broadband vibration
            x = 0.3 * math.sin(2 * math.pi * 1.5 * t) + 0.2 * math.sin(2 * math.pi * 3.0 * t) + random.gauss(0, 0.4)
            y = 9.81 + 0.25 * math.sin(2 * math.pi * 2.0 * t) + random.gauss(0, 0.3)
            z = 0.15 * math.sin(2 * math.pi * 4.0 * t) + random.gauss(0, 0.35)
        elif pattern == "still":
            x = random.gauss(0, 0.02)
            y = 9.81 + random.gauss(0, 0.02)
            z = random.gauss(0, 0.02)
        else:
            x = random.gauss(0, 0.1)
            y = 9.81
            z = random.gauss(0, 0.1)

        base_time = datetime.fromisoformat("2025-01-01T00:00:00+00:00")
        samples.append({
            "x": round(x, 4),
            "y": round(y, 4),
            "z": round(z, 4),
            "timestamp": (base_time + timedelta(seconds=t)).isoformat(),
        })

    return samples


def generate_real_walk_day(date: str, user_id: str) -> list[dict]:
    """Generate a full day of realistic walking data (should score green)."""
    chunks = []

    for i in range(CHUNKS_PER_DAY):
        start, end = chunk_time(date, i)
        hour = i * 5 // 60

        # Realistic activity pattern
        if 0 <= hour < 6:
            steps = 0  # Sleeping
            hr = random.uniform(55, 70)
            is_sleep = True
        elif 6 <= hour < 8:
            steps = random.randint(200, 600)  # Morning routine
            hr = random.uniform(70, 95)
            is_sleep = False
        elif 8 <= hour < 12:
            steps = random.randint(100, 400)  # Work morning
            hr = random.uniform(65, 85)
            is_sleep = False
        elif 12 <= hour < 13:
            steps = random.randint(300, 800)  # Lunch walk
            hr = random.uniform(80, 110)
            is_sleep = False
        elif 13 <= hour < 17:
            steps = random.randint(50, 300)  # Work afternoon
            hr = random.uniform(65, 85)
            is_sleep = False
        elif 17 <= hour < 19:
            steps = random.randint(500, 1200)  # Evening exercise
            hr = random.uniform(90, 140)
            is_sleep = False
        elif 19 <= hour < 22:
            steps = random.randint(50, 200)  # Evening at home
            hr = random.uniform(65, 80)
            is_sleep = False
        else:
            steps = 0  # Late night
            hr = random.uniform(55, 65)
            is_sleep = True

        # Add natural variance to cadence
        cadence_variance = random.uniform(0.85, 1.15)

        n_accel = ACCEL_SAMPLING_RATE * 10  # 10 seconds of data
        accel = generate_accel_samples(
            n_accel,
            "walking" if steps > 0 else "still",
            frequency=random.uniform(1.5, 2.2),
        )

        chunk = {
            "chunk_id": generate_chunk_id(),
            "user_id": user_id,
            "date": date,
            "chunk_index": i,
            "chunk_start_time": start,
            "chunk_end_time": end,
            "timezone": "UTC",
            "raw_health_data": {
                "total_steps": int(steps * cadence_variance),
                "total_distance_meters": round(steps * 0.75 * cadence_variance, 1),
                "avg_heart_rate": round(hr, 1) if steps > 0 else None,
                "active_calories": round(steps * 0.04, 1),
                "floors_climbed": random.choice([0, 0, 0, 1]) if steps > 200 else 0,
                "sleep_detected": is_sleep,
                "raw_records": [{
                    "type": "STEPS",
                    "value": int(steps * cadence_variance),
                    "unit": "COUNT",
                    "start_time": start,
                    "end_time": end,
                    "source_app": "com.google.android.apps.fitness",
                }],
            },
            "raw_sensor_data": {
                "accel_samples": accel[:20],  # Truncate for file size
                "gyro_samples": [],
                "mag_samples": [],
                "pressure_samples": [],
                "step_counter_value": sum(
                    c.get("raw_health_data", {}).get("total_steps", 0)
                    for c in chunks
                ) + int(steps * cadence_variance),
                "battery_level": max(10, 100 - i // 3),
                "is_charging": hour < 7,
            },
            "raw_gps_data": {"points": []},
            "raw_activity_data": [{
                "type": "WALKING" if steps > 100 else "STILL",
                "confidence": random.randint(75, 95),
                "timestamp": start,
            }],
            "device_info": {
                "model": "Pixel 8",
                "os_version": "14",
                "app_version": "1.0.0",
                "hardware_step_counter_present": True,
                "barometer_present": True,
                "gyroscope_present": True,
                "accelerometer_present": True,
            },
            "data_sources": ["com.google.android.apps.fitness"],
            "sync_status": "synced",
        }
        chunks.append(chunk)

    return chunks


def generate_swing_machine_day(date: str, user_id: str) -> list[dict]:
    """Generate data mimicking a phone swing machine (should score orange/red)."""
    chunks = []

    for i in range(CHUNKS_PER_DAY):
        start, end = chunk_time(date, i)
        hour = i * 5 // 60

        # Swing machine runs 8 AM to 11 PM with perfect regularity
        if 8 <= hour < 23:
            steps = 100  # Exact same count every chunk
            accel = generate_accel_samples(500, "fan_motor")
        else:
            steps = 0
            accel = generate_accel_samples(100, "still")

        chunk = {
            "chunk_id": generate_chunk_id(),
            "user_id": user_id,
            "date": date,
            "chunk_index": i,
            "chunk_start_time": start,
            "chunk_end_time": end,
            "timezone": "UTC",
            "raw_health_data": {
                "total_steps": steps,
                "total_distance_meters": 0,  # Zero distance!
                "avg_heart_rate": 68.0,  # No elevation
                "active_calories": 5.0,  # Basal only
                "sleep_detected": False,
                "raw_records": [{
                    "type": "STEPS",
                    "value": steps,
                    "unit": "COUNT",
                    "start_time": start,
                    "end_time": end,
                    "source_app": "com.fakesteps.generator",
                }],
            },
            "raw_sensor_data": {
                "accel_samples": accel[:20],
                "gyro_samples": [],
                "mag_samples": [],
                "pressure_samples": [],
                "step_counter_value": 0,  # Hardware counter not moving!
                "battery_level": 95,
                "is_charging": True,  # Phone is charging on the machine
            },
            "raw_gps_data": {"points": []},
            "raw_activity_data": [{
                "type": "STILL",
                "confidence": 90,
                "timestamp": start,
            }],
            "device_info": {
                "model": "Pixel 8",
                "os_version": "14",
                "app_version": "1.0.0",
                "hardware_step_counter_present": True,
                "barometer_present": True,
                "gyroscope_present": True,
                "accelerometer_present": True,
            },
            "data_sources": ["com.fakesteps.generator"],
            "sync_status": "synced",
        }
        chunks.append(chunk)

    return chunks


def generate_washing_machine_day(date: str, user_id: str) -> list[dict]:
    """Generate data from phone on a washing machine (should score red)."""
    chunks = []

    for i in range(CHUNKS_PER_DAY):
        start, end = chunk_time(date, i)
        hour = i * 5 // 60

        # Washing runs for 2 hours
        if 10 <= hour < 12:
            steps = random.randint(800, 1200)  # High from vibration
            accel = generate_accel_samples(500, "washing_machine")
        else:
            steps = random.randint(0, 50)
            accel = generate_accel_samples(100, "still")

        chunk = {
            "chunk_id": generate_chunk_id(),
            "user_id": user_id,
            "date": date,
            "chunk_index": i,
            "chunk_start_time": start,
            "chunk_end_time": end,
            "timezone": "UTC",
            "raw_health_data": {
                "total_steps": steps,
                "total_distance_meters": 0,
                "avg_heart_rate": None,
                "active_calories": 2.0,
                "sleep_detected": False,
                "raw_records": [{
                    "type": "STEPS",
                    "value": steps,
                    "unit": "COUNT",
                    "start_time": start,
                    "end_time": end,
                    "source_app": "com.google.android.apps.fitness",
                }],
            },
            "raw_sensor_data": {
                "accel_samples": accel[:20],
                "gyro_samples": [],
                "mag_samples": [],
                "pressure_samples": [{"pressure": 1013.25, "timestamp": start}],
                "step_counter_value": 0,
                "battery_level": 80,
                "is_charging": False,
            },
            "raw_gps_data": {"points": [{
                "latitude": 28.6139,
                "longitude": 77.2090,
                "speed": 0.0,
                "accuracy": 5.0,
                "timestamp": start,
            }]},
            "raw_activity_data": [{
                "type": "STILL",
                "confidence": 95,
                "timestamp": start,
            }],
            "device_info": {
                "model": "Samsung Galaxy S24",
                "os_version": "14",
                "app_version": "1.0.0",
                "hardware_step_counter_present": True,
                "barometer_present": True,
                "gyroscope_present": True,
                "accelerometer_present": True,
            },
            "data_sources": ["com.google.android.apps.fitness"],
            "sync_status": "synced",
        }
        chunks.append(chunk)

    return chunks


def generate_software_injection_day(date: str, user_id: str) -> list[dict]:
    """Generate data from software step injection (should score red)."""
    chunks = []

    for i in range(CHUNKS_PER_DAY):
        start, end = chunk_time(date, i)
        hour = i * 5 // 60

        # Injected: perfect 1000 steps per chunk, even at night
        steps = 1000 if 0 <= hour < 24 else 0

        chunk = {
            "chunk_id": generate_chunk_id(),
            "user_id": user_id,
            "date": date,
            "chunk_index": i,
            "chunk_start_time": start,
            "chunk_end_time": end,
            "timezone": "UTC",
            "raw_health_data": {
                "total_steps": steps,
                "total_distance_meters": round(steps * 0.75, 1),
                "avg_heart_rate": 72.0,  # No elevation despite 200 SPM
                "active_calories": 3.0,  # Basal only
                "sleep_detected": False,
                "raw_records": [{
                    "type": "STEPS",
                    "value": steps,
                    "unit": "COUNT",
                    "start_time": start,
                    "end_time": end,
                    "source_app": "com.stepfaker.app",
                    "last_modified_time": (
                        datetime.fromisoformat(end.replace("+00:00", "")) +
                        timedelta(hours=48)
                    ).isoformat() + "+00:00",  # Backdated!
                }],
            },
            "raw_sensor_data": {
                "accel_samples": generate_accel_samples(100, "still")[:10],
                "gyro_samples": [],
                "mag_samples": [],
                "pressure_samples": [],
                "step_counter_value": 0,  # Hardware counter is ZERO
                "battery_level": 50,
                "is_charging": False,
            },
            "raw_gps_data": {"points": []},
            "raw_activity_data": [{
                "type": "STILL",
                "confidence": 98,
                "timestamp": start,
            }],
            "device_info": {
                "model": "sdk_gphone64_x86_64",  # Emulator!
                "os_version": "14",
                "app_version": "1.0.0",
                "hardware_step_counter_present": False,
                "barometer_present": False,
                "gyroscope_present": False,
                "accelerometer_present": True,
                "is_emulator": True,
            },
            "data_sources": ["com.stepfaker.app"],
            "sync_status": "synced",
        }
        chunks.append(chunk)

    return chunks


def generate_vehicle_day(date: str, user_id: str) -> list[dict]:
    """Generate data from phone in a vehicle (should score orange/red)."""
    chunks = []

    for i in range(CHUNKS_PER_DAY):
        start, end = chunk_time(date, i)
        hour = i * 5 // 60

        # Driving 8-10 AM and 5-7 PM
        if (8 <= hour < 10) or (17 <= hour < 19):
            steps = random.randint(50, 200)  # Vehicle vibration steps
            speed = random.uniform(8.0, 25.0)  # >5 m/s = vehicle
            accel = generate_accel_samples(500, "vehicle")
            activity = "IN_VEHICLE"
        else:
            steps = random.randint(0, 100)
            speed = random.uniform(0, 1.5)
            accel = generate_accel_samples(100, "still")
            activity = "STILL"

        chunk = {
            "chunk_id": generate_chunk_id(),
            "user_id": user_id,
            "date": date,
            "chunk_index": i,
            "chunk_start_time": start,
            "chunk_end_time": end,
            "timezone": "UTC",
            "raw_health_data": {
                "total_steps": steps,
                "total_distance_meters": round(steps * 0.75, 1),
                "avg_heart_rate": 72.0,
                "active_calories": 3.0,
                "sleep_detected": False,
                "raw_records": [{
                    "type": "STEPS",
                    "value": steps,
                    "unit": "COUNT",
                    "start_time": start,
                    "end_time": end,
                    "source_app": "com.google.android.apps.fitness",
                }],
            },
            "raw_sensor_data": {
                "accel_samples": accel[:20],
                "gyro_samples": [],
                "mag_samples": [],
                "pressure_samples": [],
                "step_counter_value": steps,
                "battery_level": 70,
                "is_charging": True,
            },
            "raw_gps_data": {"points": [{
                "latitude": 28.6139 + random.uniform(-0.01, 0.01),
                "longitude": 77.2090 + random.uniform(-0.01, 0.01),
                "speed": speed,
                "accuracy": 10.0,
                "timestamp": start,
            }]},
            "raw_activity_data": [{
                "type": activity,
                "confidence": 85,
                "timestamp": start,
            }],
            "device_info": {
                "model": "OnePlus 12",
                "os_version": "14",
                "app_version": "1.0.0",
                "hardware_step_counter_present": True,
                "barometer_present": True,
                "gyroscope_present": True,
                "accelerometer_present": True,
            },
            "data_sources": ["com.google.android.apps.fitness"],
            "sync_status": "synced",
        }
        chunks.append(chunk)

    return chunks


SCENARIOS = {
    "real_walk": ("Real Walking (Green)", generate_real_walk_day),
    "swing_machine": ("Phone Swing Machine (Red)", generate_swing_machine_day),
    "washing_machine": ("Washing Machine (Red)", generate_washing_machine_day),
    "injection": ("Software Injection (Red)", generate_software_injection_day),
    "vehicle": ("Vehicle Vibration (Orange/Red)", generate_vehicle_day),
}


def main():
    parser = argparse.ArgumentParser(
        description="Generate test data for fake step detection"
    )
    parser.add_argument(
        "--scenario",
        choices=[*SCENARIOS.keys(), "all"],
        default="all",
        help="Which scenario to generate",
    )
    parser.add_argument(
        "--output",
        type=str,
        default="./test_data",
        help="Output directory for JSON files",
    )
    parser.add_argument(
        "--date",
        type=str,
        default="2025-01-15",
        help="Date for the test data (YYYY-MM-DD)",
    )
    parser.add_argument(
        "--user-id",
        type=str,
        default="test_user_001",
        help="User ID for the test data",
    )

    args = parser.parse_args()
    output_dir = Path(args.output)
    output_dir.mkdir(parents=True, exist_ok=True)

    scenarios = SCENARIOS if args.scenario == "all" else {args.scenario: SCENARIOS[args.scenario]}

    for key, (name, generator) in scenarios.items():
        print(f"Generating: {name}...")
        chunks = generator(args.date, args.user_id)

        output_file = output_dir / f"{key}_{args.date}.json"
        with open(output_file, "w") as f:
            json.dump(
                {
                    "scenario": key,
                    "description": name,
                    "date": args.date,
                    "user_id": args.user_id,
                    "chunk_count": len(chunks),
                    "chunks": chunks,
                },
                f,
                indent=2,
                default=str,
            )

        total_steps = sum(c["raw_health_data"]["total_steps"] for c in chunks)
        print(f"  → {output_file} ({len(chunks)} chunks, {total_steps:,} total steps)")

    print(f"\nDone! Generated {len(scenarios)} scenario(s) in {output_dir}/")


if __name__ == "__main__":
    main()
