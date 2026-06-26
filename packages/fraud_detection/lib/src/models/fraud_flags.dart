import 'package:json_annotation/json_annotation.dart';

part 'fraud_flags.g.dart';

/// All boolean fraud detection flags.
///
/// Each flag corresponds to a specific fraud pattern detected
/// by the multi-tier scoring engine.
@JsonSerializable()
class FraudFlags {
  // Tier 1 - Physical Impossibility
  final bool flagImpossibleCadence; // Cadence > 220 SPM
  final bool flagBurstSteps; // >500 steps in <15 seconds
  final bool flagMarathonDuration; // >24 hours continuous
  final bool flagExtremeVolume; // >100,000 steps/day

  // Tier 2 - Machine-Like Regularity
  final bool flagLowCadenceVariance; // CV < 3% for >20 min
  final bool flagIdenticalRecords; // ≥20 identical consecutive counts
  final bool flagSquareWave; // Perfect 0/X flip pattern
  final bool flagCadenceLock; // Narrow band for >3 hours

  // Tier 3 - Temporal/Behavioral Anomalies
  final bool flagNightActivity; // >5,000 steps 2-5 AM
  final bool flagLongSession; // >4 hours continuous >30k steps
  final bool flagBackdated; // lastModifiedTime >24h after endTime
  final bool flagRoundNumbers; // Round counts with exact durations
  final bool flagNewSourceDominance; // New source >60% on first day

  // Tier 4 - Cross-Modal Inconsistency
  final bool flagHardwareMismatch; // Steps increased, hardware counter did not
  final bool flagActivityMismatch; // Steps present but STILL/IN_VEHICLE
  final bool flagZeroDistance; // Steps with 0 km distance
  final bool flagNoHrElevation; // HR < 100 BPM during activity
  final bool flagNoCalorieElevation; // Active calories = basal only
  final bool flagSleepOverlap; // Steps during sleep session
  final bool flagOvernightCharging; // Charging + steps at 2-5 AM
  final bool flagVehicleSpeed; // GPS speed >5 m/s during walking
  final bool flagFlatBarometer; // Barometer flat during elevation claim
  final bool flagStaticGravity; // Gravity vector static during steps

  // Tier 5 - Spectral Analysis
  final bool flagFftAnomaly; // Dominant frequency outside 1-2.5 Hz
  final bool flagWashingMachine; // 10-20 Hz FFT peak
  final bool flagFanMotor; // Rotational frequency with harmonics
  final bool flagHandShaking; // Broadband noise >5 Hz
  final bool flagVehicleVibration; // Low-frequency broadband vibration

  const FraudFlags({
    this.flagImpossibleCadence = false,
    this.flagBurstSteps = false,
    this.flagMarathonDuration = false,
    this.flagExtremeVolume = false,
    this.flagLowCadenceVariance = false,
    this.flagIdenticalRecords = false,
    this.flagSquareWave = false,
    this.flagCadenceLock = false,
    this.flagNightActivity = false,
    this.flagLongSession = false,
    this.flagBackdated = false,
    this.flagRoundNumbers = false,
    this.flagNewSourceDominance = false,
    this.flagHardwareMismatch = false,
    this.flagActivityMismatch = false,
    this.flagZeroDistance = false,
    this.flagNoHrElevation = false,
    this.flagNoCalorieElevation = false,
    this.flagSleepOverlap = false,
    this.flagOvernightCharging = false,
    this.flagVehicleSpeed = false,
    this.flagFlatBarometer = false,
    this.flagStaticGravity = false,
    this.flagFftAnomaly = false,
    this.flagWashingMachine = false,
    this.flagFanMotor = false,
    this.flagHandShaking = false,
    this.flagVehicleVibration = false,
  });

  factory FraudFlags.fromJson(Map<String, dynamic> json) =>
      _$FraudFlagsFromJson(json);

  Map<String, dynamic> toJson() => _$FraudFlagsToJson(this);

  /// Returns a list of all triggered flag names.
  List<String> get triggeredFlags {
    final flags = <String>[];
    if (flagImpossibleCadence) flags.add('impossible_cadence');
    if (flagBurstSteps) flags.add('burst_steps');
    if (flagMarathonDuration) flags.add('marathon_duration');
    if (flagExtremeVolume) flags.add('extreme_volume');
    if (flagLowCadenceVariance) flags.add('low_cadence_variance');
    if (flagIdenticalRecords) flags.add('identical_records');
    if (flagSquareWave) flags.add('square_wave');
    if (flagCadenceLock) flags.add('cadence_lock');
    if (flagNightActivity) flags.add('night_activity');
    if (flagLongSession) flags.add('long_session');
    if (flagBackdated) flags.add('backdated');
    if (flagRoundNumbers) flags.add('round_numbers');
    if (flagNewSourceDominance) flags.add('new_source_dominance');
    if (flagHardwareMismatch) flags.add('hardware_mismatch');
    if (flagActivityMismatch) flags.add('activity_mismatch');
    if (flagZeroDistance) flags.add('zero_distance');
    if (flagNoHrElevation) flags.add('no_hr_elevation');
    if (flagNoCalorieElevation) flags.add('no_calorie_elevation');
    if (flagSleepOverlap) flags.add('sleep_overlap');
    if (flagOvernightCharging) flags.add('overnight_charging');
    if (flagVehicleSpeed) flags.add('vehicle_speed');
    if (flagFlatBarometer) flags.add('flat_barometer');
    if (flagStaticGravity) flags.add('static_gravity');
    if (flagFftAnomaly) flags.add('fft_anomaly');
    if (flagWashingMachine) flags.add('washing_machine');
    if (flagFanMotor) flags.add('fan_motor');
    if (flagHandShaking) flags.add('hand_shaking');
    if (flagVehicleVibration) flags.add('vehicle_vibration');
    return flags;
  }

  /// Total number of flags triggered.
  int get triggeredCount => triggeredFlags.length;
}
