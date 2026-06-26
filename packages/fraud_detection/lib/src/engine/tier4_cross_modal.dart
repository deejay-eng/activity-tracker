import '../models/chunk_data.dart';
import '../utils/chunk_utils.dart';
import '../utils/statistics_utils.dart';

/// Tier 4: Cross-Modal Inconsistency Detection (max score: 20)
///
/// Detects contradictions between different data streams:
/// - Steps increase but hardware step counter does not
/// - Steps present but Activity Recognition = STILL or IN_VEHICLE
/// - 10,000 steps with 0 km distance
/// - 10,000 steps with no HR elevation (HR < 100 BPM during "activity")
/// - 10,000 steps with active calories = basal rate only
/// - Steps during detected sleep session
/// - Charging + steps at 2-5 AM
/// - GPS speed >5 m/s during "walking" steps
/// - Barometer flat for hours during claimed elevation activity
/// - Gravity vector static (no sway) during step accumulation
class Tier4CrossModal {
  Tier4CrossModal._();

  /// Maximum score for this tier.
  static const int maxScore = 20;

  /// Evaluate chunks for cross-modal inconsistencies.
  static ({
    int score,
    bool hardwareMismatch,
    bool activityMismatch,
    bool zeroDistance,
    bool noHrElevation,
    bool noCalorieElevation,
    bool sleepOverlap,
    bool overnightCharging,
    bool vehicleSpeed,
    bool flatBarometer,
    bool staticGravity,
  }) evaluate(
    List<RawChunk> dayChunks, {
    int? dailyTotalSteps,
    double? dailyTotalDistance,
    double? basalCalorieRate,
  }) {
    bool hardwareMismatch = false;
    bool activityMismatch = false;
    bool zeroDistance = false;
    bool noHrElevation = false;
    bool noCalorieElevation = false;
    bool sleepOverlap = false;
    bool overnightCharging = false;
    bool vehicleSpeed = false;
    bool flatBarometer = false;
    bool staticGravity = false;

    if (dayChunks.isEmpty) {
      return (
        score: 0,
        hardwareMismatch: false,
        activityMismatch: false,
        zeroDistance: false,
        noHrElevation: false,
        noCalorieElevation: false,
        sleepOverlap: false,
        overnightCharging: false,
        vehicleSpeed: false,
        flatBarometer: false,
        staticGravity: false,
      );
    }

    final sorted = List<RawChunk>.from(dayChunks)
      ..sort((a, b) => a.chunkIndex.compareTo(b.chunkIndex));

    final totalSteps = dailyTotalSteps ?? _dailySteps(sorted);
    final totalDistance = dailyTotalDistance ?? _dailyDistance(sorted);

    // Hardware step counter mismatch
    hardwareMismatch = _checkHardwareMismatch(sorted);

    // Activity recognition mismatch
    activityMismatch = _checkActivityMismatch(sorted);

    // Zero distance with significant steps
    if (totalSteps >= 10000 && totalDistance < 100) {
      zeroDistance = true;
    }

    // No HR elevation during activity
    noHrElevation = _checkNoHrElevation(sorted);

    // No calorie elevation
    noCalorieElevation = _checkNoCalorieElevation(sorted, basalCalorieRate);

    // Sleep overlap
    sleepOverlap = _checkSleepOverlap(sorted);

    // Overnight charging + steps
    overnightCharging = _checkOvernightCharging(sorted);

    // Vehicle speed during walking
    vehicleSpeed = _checkVehicleSpeed(sorted);

    // Flat barometer
    flatBarometer = _checkFlatBarometer(sorted);

    // Static gravity
    staticGravity = _checkStaticGravity(sorted);

    final triggered = hardwareMismatch ||
        activityMismatch ||
        zeroDistance ||
        noHrElevation ||
        noCalorieElevation ||
        sleepOverlap ||
        overnightCharging ||
        vehicleSpeed ||
        flatBarometer ||
        staticGravity;

    return (
      score: triggered ? maxScore : 0,
      hardwareMismatch: hardwareMismatch,
      activityMismatch: activityMismatch,
      zeroDistance: zeroDistance,
      noHrElevation: noHrElevation,
      noCalorieElevation: noCalorieElevation,
      sleepOverlap: sleepOverlap,
      overnightCharging: overnightCharging,
      vehicleSpeed: vehicleSpeed,
      flatBarometer: flatBarometer,
      staticGravity: staticGravity,
    );
  }

  static int _dailySteps(List<RawChunk> chunks) {
    return chunks.fold(0, (sum, c) => sum + (c.rawHealthData?.totalSteps ?? 0));
  }

  static double _dailyDistance(List<RawChunk> chunks) {
    return chunks.fold(
        0.0, (sum, c) => sum + (c.rawHealthData?.totalDistanceMeters ?? 0));
  }

  /// Check if health steps increased but hardware step counter did not.
  static bool _checkHardwareMismatch(List<RawChunk> chunks) {
    int? prevHardwareCounter;

    for (final chunk in chunks) {
      final healthSteps = chunk.rawHealthData?.totalSteps ?? 0;
      final hwCounter = chunk.rawSensorData?.stepCounterValue;

      if (hwCounter != null && prevHardwareCounter != null && healthSteps > 0) {
        final hwDelta = hwCounter - prevHardwareCounter;
        // Hardware counter should increase roughly proportionally to health steps
        // Flag if health shows steps but hardware shows none
        if (hwDelta <= 0 && healthSteps > 50) {
          return true;
        }
      }

      if (hwCounter != null) prevHardwareCounter = hwCounter;
    }

    return false;
  }

  /// Check if steps are present while activity recognition says STILL or IN_VEHICLE.
  static bool _checkActivityMismatch(List<RawChunk> chunks) {
    for (final chunk in chunks) {
      final steps = chunk.rawHealthData?.totalSteps ?? 0;
      if (steps < 50) continue;

      final activities = chunk.rawActivityData;
      if (activities == null || activities.isEmpty) continue;

      // Get dominant activity (highest confidence)
      final dominant = activities.reduce(
        (a, b) => a.confidence > b.confidence ? a : b,
      );

      if ((dominant.type == 'STILL' || dominant.type == 'IN_VEHICLE') &&
          dominant.confidence > 70) {
        return true;
      }
    }

    return false;
  }

  /// Check if there's no HR elevation during high-step activity.
  static bool _checkNoHrElevation(List<RawChunk> chunks) {
    int activeChunksWithLowHr = 0;
    int activeChunksWithHr = 0;

    for (final chunk in chunks) {
      final steps = chunk.rawHealthData?.totalSteps ?? 0;
      if (steps < 200) continue; // ~40 SPM, significant activity

      final avgHr = chunk.rawHealthData?.avgHeartRate;
      if (avgHr != null) {
        activeChunksWithHr++;
        if (avgHr < 100) {
          activeChunksWithLowHr++;
        }
      }
    }

    // Flag if >80% of active chunks with HR data show no elevation
    return activeChunksWithHr > 5 &&
        activeChunksWithLowHr / activeChunksWithHr > 0.8;
  }

  /// Check if active calories match basal rate only during steps.
  static bool _checkNoCalorieElevation(
    List<RawChunk> chunks,
    double? basalRate,
  ) {
    if (basalRate == null || basalRate <= 0) return false;

    int activeChunksNoCalories = 0;
    int activeChunks = 0;

    final perChunkBasal = basalRate / ChunkUtils.chunksPerDay;

    for (final chunk in chunks) {
      final steps = chunk.rawHealthData?.totalSteps ?? 0;
      if (steps < 200) continue;

      activeChunks++;
      final calories = chunk.rawHealthData?.activeCalories ?? 0;
      // If active calories are within 20% of basal rate
      if (calories <= perChunkBasal * 1.2) {
        activeChunksNoCalories++;
      }
    }

    return activeChunks > 5 &&
        activeChunksNoCalories / activeChunks > 0.8;
  }

  /// Check for steps during detected sleep sessions.
  static bool _checkSleepOverlap(List<RawChunk> chunks) {
    for (final chunk in chunks) {
      final sleepDetected = chunk.rawHealthData?.sleepDetected ?? false;
      final steps = chunk.rawHealthData?.totalSteps ?? 0;

      if (sleepDetected && steps > 100) {
        return true;
      }
    }
    return false;
  }

  /// Check for charging + steps at 2-5 AM.
  static bool _checkOvernightCharging(List<RawChunk> chunks) {
    for (final chunk in chunks) {
      if (!ChunkUtils.isNightChunkIndex(chunk.chunkIndex)) continue;

      final isCharging = chunk.rawSensorData?.isCharging ?? false;
      final steps = chunk.rawHealthData?.totalSteps ?? 0;

      if (isCharging && steps > 50) {
        return true;
      }
    }
    return false;
  }

  /// Check for GPS speed >5 m/s during walking steps.
  static bool _checkVehicleSpeed(List<RawChunk> chunks) {
    for (final chunk in chunks) {
      final steps = chunk.rawHealthData?.totalSteps ?? 0;
      if (steps < 50) continue;

      final gps = chunk.rawGpsData;
      if (gps == null || !gps.hasData) continue;

      if (gps.hasVehicleSpeed) return true;
    }
    return false;
  }

  /// Check for flat barometer during claimed elevation activity.
  static bool _checkFlatBarometer(List<RawChunk> chunks) {
    // Collect pressure readings during active chunks
    final pressures = <double>[];

    for (final chunk in chunks) {
      final steps = chunk.rawHealthData?.totalSteps ?? 0;
      final floors = chunk.rawHealthData?.floorsClimbed ?? 0;
      if (steps < 100 || floors <= 0) continue;

      final sensor = chunk.rawSensorData;
      if (sensor == null || !sensor.hasBarometerData) continue;

      for (final sample in sensor.pressureSamples) {
        pressures.add(sample.pressure);
      }
    }

    if (pressures.length < 10) return false;

    // Barometer should change with elevation; flat = suspicious
    final cv = StatisticsUtils.coefficientOfVariation(pressures);
    return cv < 0.01; // Extremely flat pressure during elevation claims
  }

  /// Check for static gravity vector during step accumulation.
  static bool _checkStaticGravity(List<RawChunk> chunks) {
    int staticChunks = 0;
    int activeChunks = 0;

    for (final chunk in chunks) {
      final steps = chunk.rawHealthData?.totalSteps ?? 0;
      if (steps < 50) continue;

      final gravity = chunk.rawSensorData?.gravityVector;
      if (gravity == null || gravity.length != 3) continue;

      activeChunks++;

      // During walking, the gravity vector should show oscillation
      // Static gravity means the device is not actually being carried
      // We check the accelerometer for sway patterns instead
      final accel = chunk.rawSensorData?.accelSamples ?? [];
      if (accel.length < 10) continue;

      final magnitudes = accel.map((s) => s.magnitude).toList();
      final cv = StatisticsUtils.coefficientOfVariation(
          magnitudes.map((m) => m.toDouble()).toList());

      // Very low CV means no sway (device sitting still)
      if (cv < 1.0) {
        staticChunks++;
      }
    }

    return activeChunks > 5 && staticChunks / activeChunks > 0.7;
  }
}
