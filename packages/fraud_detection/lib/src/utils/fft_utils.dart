import 'dart:math';

/// FFT (Fast Fourier Transform) utilities for spectral analysis.
///
/// Used by Tier 5 fraud detection to identify mechanical vibration patterns
/// (washing machines, fans, motors, vehicles) vs natural walking.
class FftUtils {
  FftUtils._();

  /// Performs a simple DFT (Discrete Fourier Transform) on real-valued input.
  ///
  /// For production, consider using a proper FFT library, but this
  /// implementation works for moderate-sized batches (≤1024 samples).
  ///
  /// Returns a list of magnitudes at each frequency bin.
  static List<double> computeMagnitudeSpectrum(List<double> signal) {
    final n = signal.length;
    if (n == 0) return [];

    final magnitudes = <double>[];

    // Only compute first half (Nyquist)
    for (int k = 0; k <= n ~/ 2; k++) {
      double realPart = 0;
      double imagPart = 0;

      for (int t = 0; t < n; t++) {
        final angle = -2 * pi * k * t / n;
        realPart += signal[t] * cos(angle);
        imagPart += signal[t] * sin(angle);
      }

      magnitudes.add(sqrt(realPart * realPart + imagPart * imagPart) / n);
    }

    return magnitudes;
  }

  /// Finds the dominant frequency in a signal.
  ///
  /// [samplingRate] is in Hz (samples per second).
  /// Returns the frequency in Hz of the strongest spectral component.
  static double findDominantFrequency(
    List<double> signal,
    double samplingRate,
  ) {
    if (signal.length < 4) return 0;

    final magnitudes = computeMagnitudeSpectrum(signal);
    if (magnitudes.length < 2) return 0;

    // Skip DC component (index 0), find max magnitude
    int maxIndex = 1;
    double maxMag = magnitudes[1];

    for (int i = 2; i < magnitudes.length; i++) {
      if (magnitudes[i] > maxMag) {
        maxMag = magnitudes[i];
        maxIndex = i;
      }
    }

    // Convert bin index to frequency
    return maxIndex * samplingRate / signal.length;
  }

  /// Checks if the dominant frequency is within the walking range (1-2.5 Hz).
  ///
  /// Normal human walking produces a dominant frequency between 1.0 and 2.5 Hz
  /// (60-150 steps per minute).
  static bool isWalkingFrequency(double frequencyHz) {
    return frequencyHz >= 1.0 && frequencyHz <= 2.5;
  }

  /// Detects washing machine signature (10-20 Hz peak).
  ///
  /// Washing machines produce strong periodic vibrations in the 10-20 Hz range
  /// during the spin cycle.
  static bool hasWashingMachineSignature(
    List<double> magnitudes,
    double samplingRate,
    int signalLength,
  ) {
    if (magnitudes.isEmpty || signalLength == 0) return false;

    final freqResolution = samplingRate / signalLength;
    final lowBin = (10.0 / freqResolution).round();
    final highBin = (20.0 / freqResolution).round().clamp(0, magnitudes.length - 1);

    if (lowBin >= magnitudes.length) return false;

    // Find max magnitude in washing machine range
    double maxInRange = 0;
    for (int i = lowBin; i <= highBin; i++) {
      maxInRange = max(maxInRange, magnitudes[i]);
    }

    // Find overall max (excluding DC)
    double overallMax = 0;
    for (int i = 1; i < magnitudes.length; i++) {
      overallMax = max(overallMax, magnitudes[i]);
    }

    // If the washing machine range contains >50% of the peak power
    return overallMax > 0 && maxInRange / overallMax > 0.5;
  }

  /// Detects fan/motor signature (exact rotational frequency with harmonics).
  ///
  /// Motors produce a fundamental frequency with integer harmonics (2x, 3x, etc.).
  static bool hasFanMotorSignature(
    List<double> magnitudes,
    double samplingRate,
    int signalLength,
  ) {
    if (magnitudes.length < 10 || signalLength == 0) return false;

    final freqResolution = samplingRate / signalLength;

    // Find the dominant frequency (skip DC)
    int dominantBin = 1;
    double dominantMag = magnitudes[1];

    for (int i = 2; i < magnitudes.length; i++) {
      if (magnitudes[i] > dominantMag) {
        dominantMag = magnitudes[i];
        dominantBin = i;
      }
    }

    if (dominantMag == 0) return false;

    // Check for harmonics at 2x, 3x, 4x the fundamental
    int harmonicsFound = 0;
    for (int harmonic = 2; harmonic <= 4; harmonic++) {
      final harmonicBin = dominantBin * harmonic;
      if (harmonicBin >= magnitudes.length) break;

      // Check within ±1 bin of the expected harmonic
      for (int offset = -1; offset <= 1; offset++) {
        final checkBin = harmonicBin + offset;
        if (checkBin > 0 && checkBin < magnitudes.length) {
          // Harmonic should be at least 20% of the fundamental
          if (magnitudes[checkBin] > dominantMag * 0.2) {
            harmonicsFound++;
            break;
          }
        }
      }
    }

    // Need at least 2 harmonics for a motor signature
    return harmonicsFound >= 2;
  }

  /// Detects hand-shaking signature (broadband high-frequency noise >5 Hz).
  ///
  /// Hand-shaking produces broadband noise across many frequencies above 5 Hz.
  static bool hasHandShakingSignature(
    List<double> magnitudes,
    double samplingRate,
    int signalLength,
  ) {
    if (magnitudes.isEmpty || signalLength == 0) return false;

    final freqResolution = samplingRate / signalLength;
    final highFreqBin = (5.0 / freqResolution).round();

    if (highFreqBin >= magnitudes.length) return false;

    // Calculate power in high-frequency range vs total
    double highFreqPower = 0;
    double totalPower = 0;

    for (int i = 1; i < magnitudes.length; i++) {
      totalPower += magnitudes[i] * magnitudes[i];
      if (i >= highFreqBin) {
        highFreqPower += magnitudes[i] * magnitudes[i];
      }
    }

    if (totalPower == 0) return false;

    // Hand-shaking: high-frequency power is >40% of total, and it's spread
    // (not concentrated at a single frequency)
    if (highFreqPower / totalPower < 0.4) return false;

    // Check for broadband: count how many bins in the high range have
    // significant power (>10% of max)
    double maxHighFreq = 0;
    for (int i = highFreqBin; i < magnitudes.length; i++) {
      maxHighFreq = max(maxHighFreq, magnitudes[i]);
    }

    int significantBins = 0;
    for (int i = highFreqBin; i < magnitudes.length; i++) {
      if (magnitudes[i] > maxHighFreq * 0.1) significantBins++;
    }

    final highBinCount = magnitudes.length - highFreqBin;
    return highBinCount > 0 && significantBins / highBinCount > 0.3;
  }

  /// Detects vehicle vibration signature (low-frequency broadband vibration).
  ///
  /// Vehicles produce broadband low-frequency vibrations (0.5-5 Hz)
  /// without a clear walking pattern.
  static bool hasVehicleVibrationSignature(
    List<double> magnitudes,
    double samplingRate,
    int signalLength,
  ) {
    if (magnitudes.isEmpty || signalLength == 0) return false;

    final freqResolution = samplingRate / signalLength;
    final lowBin = max(1, (0.5 / freqResolution).round());
    final highBin = (5.0 / freqResolution).round().clamp(0, magnitudes.length - 1);

    if (lowBin >= magnitudes.length) return false;

    // Calculate power in vehicle range
    double vehiclePower = 0;
    double totalPower = 0;

    for (int i = 1; i < magnitudes.length; i++) {
      totalPower += magnitudes[i] * magnitudes[i];
      if (i >= lowBin && i <= highBin) {
        vehiclePower += magnitudes[i] * magnitudes[i];
      }
    }

    if (totalPower == 0) return false;

    // Vehicle: low-frequency power is dominant (>60%) and broadband
    if (vehiclePower / totalPower < 0.6) return false;

    // Check for broadband (not a single peak like walking)
    double maxInRange = 0;
    for (int i = lowBin; i <= highBin; i++) {
      maxInRange = max(maxInRange, magnitudes[i]);
    }

    int significantBins = 0;
    for (int i = lowBin; i <= highBin; i++) {
      if (magnitudes[i] > maxInRange * 0.15) significantBins++;
    }

    final rangeSize = highBin - lowBin + 1;
    return rangeSize > 0 && significantBins / rangeSize > 0.4;
  }

  /// Computes the magnitude of accelerometer readings (sqrt(x² + y² + z²))
  /// and removes the gravity component by subtracting the mean.
  static List<double> preprocessAccelForFft(
    List<double> x,
    List<double> y,
    List<double> z,
  ) {
    if (x.isEmpty || x.length != y.length || y.length != z.length) {
      return [];
    }

    final magnitudes = <double>[];
    for (int i = 0; i < x.length; i++) {
      magnitudes.add(sqrt(x[i] * x[i] + y[i] * y[i] + z[i] * z[i]));
    }

    // Remove DC component (gravity)
    final avg = magnitudes.reduce((a, b) => a + b) / magnitudes.length;
    return magnitudes.map((m) => m - avg).toList();
  }
}
