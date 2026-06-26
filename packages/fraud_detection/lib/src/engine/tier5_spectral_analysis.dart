import 'dart:math';
import '../models/chunk_data.dart';
import '../utils/fft_utils.dart';

/// Tier 5: Spectral Analysis Detection (max score: 25)
///
/// Uses FFT on accelerometer data to detect mechanical vibration patterns:
/// - Dominant frequency outside 1-2.5 Hz during "walking"
/// - Washing machine signature: 10-20 Hz peak
/// - Fan/motor signature: exact rotational frequency with harmonics
/// - Hand-shaking signature: broadband high-frequency noise >5 Hz
/// - Vehicle signature: low-frequency broadband vibration
class Tier5SpectralAnalysis {
  Tier5SpectralAnalysis._();

  /// Maximum score for this tier.
  static const int maxScore = 25;

  /// Default sampling rate for accelerometer data (Hz).
  static const double defaultSamplingRate = 50.0;

  /// Evaluate chunks for spectral anomalies.
  static ({
    int score,
    bool fftAnomaly,
    bool washingMachine,
    bool fanMotor,
    bool handShaking,
    bool vehicleVibration,
  }) evaluate(
    List<RawChunk> chunks, {
    double samplingRate = defaultSamplingRate,
  }) {
    bool fftAnomaly = false;
    bool washingMachine = false;
    bool fanMotor = false;
    bool handShaking = false;
    bool vehicleVibration = false;

    if (chunks.isEmpty) {
      return (
        score: 0,
        fftAnomaly: false,
        washingMachine: false,
        fanMotor: false,
        handShaking: false,
        vehicleVibration: false,
      );
    }

    for (final chunk in chunks) {
      final steps = chunk.rawHealthData?.totalSteps ?? 0;
      if (steps < 10) continue; // Skip inactive chunks

      final sensor = chunk.rawSensorData;
      if (sensor == null || !sensor.hasAccelData) continue;
      if (sensor.accelSamples.length < 16) continue; // Need minimum samples for FFT

      // Extract accelerometer magnitude signal
      final accelX = sensor.accelSamples.map((s) => s.x).toList();
      final accelY = sensor.accelSamples.map((s) => s.y).toList();
      final accelZ = sensor.accelSamples.map((s) => s.z).toList();

      final signal = FftUtils.preprocessAccelForFft(accelX, accelY, accelZ);
      if (signal.isEmpty) continue;

      // Limit signal length for FFT performance (use power of 2)
      final fftLength = _nextPowerOf2(min(signal.length, 1024));
      final paddedSignal = signal.length >= fftLength
          ? signal.sublist(0, fftLength)
          : [...signal, ...List.filled(fftLength - signal.length, 0.0)];

      // Compute FFT
      final magnitudes = FftUtils.computeMagnitudeSpectrum(paddedSignal);
      if (magnitudes.isEmpty) continue;

      // Check dominant frequency
      final dominantFreq = FftUtils.findDominantFrequency(
        paddedSignal,
        samplingRate,
      );

      // Flag: dominant frequency outside walking range during "walking"
      if (dominantFreq > 0 && !FftUtils.isWalkingFrequency(dominantFreq)) {
        fftAnomaly = true;
      }

      // Check for specific signatures
      if (FftUtils.hasWashingMachineSignature(
        magnitudes,
        samplingRate,
        paddedSignal.length,
      )) {
        washingMachine = true;
      }

      if (FftUtils.hasFanMotorSignature(
        magnitudes,
        samplingRate,
        paddedSignal.length,
      )) {
        fanMotor = true;
      }

      if (FftUtils.hasHandShakingSignature(
        magnitudes,
        samplingRate,
        paddedSignal.length,
      )) {
        handShaking = true;
      }

      if (FftUtils.hasVehicleVibrationSignature(
        magnitudes,
        samplingRate,
        paddedSignal.length,
      )) {
        vehicleVibration = true;
      }
    }

    final triggered = fftAnomaly ||
        washingMachine ||
        fanMotor ||
        handShaking ||
        vehicleVibration;

    return (
      score: triggered ? maxScore : 0,
      fftAnomaly: fftAnomaly,
      washingMachine: washingMachine,
      fanMotor: fanMotor,
      handShaking: handShaking,
      vehicleVibration: vehicleVibration,
    );
  }

  /// Finds the next power of 2 greater than or equal to n.
  static int _nextPowerOf2(int n) {
    if (n <= 0) return 1;
    int p = 1;
    while (p < n) {
      p <<= 1;
    }
    return p;
  }
}
