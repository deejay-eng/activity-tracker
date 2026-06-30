import 'dart:math' as math;

class SensorAggregator {
  /// Computes overall statistics for a tri-axial sensor (accel/gyro/mag).
  static Map<String, dynamic>? computeStats(List<Map<String, dynamic>> samples) {
    if (samples.isEmpty) return null;

    double sumX = 0, sumY = 0, sumZ = 0, sumMag = 0;
    double minX = double.infinity, minY = double.infinity, minZ = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity, maxZ = double.negativeInfinity;

    List<double> mags = [];

    for (var s in samples) {
      double x = (s['x'] as num?)?.toDouble() ?? 0.0;
      double y = (s['y'] as num?)?.toDouble() ?? 0.0;
      double z = (s['z'] as num?)?.toDouble() ?? 0.0;
      
      sumX += x;
      sumY += y;
      sumZ += z;

      if (x < minX) minX = x;
      if (y < minY) minY = y;
      if (z < minZ) minZ = z;

      if (x > maxX) maxX = x;
      if (y > maxY) maxY = y;
      if (z > maxZ) maxZ = z;

      double mag = math.sqrt(x * x + y * y + z * z);
      sumMag += mag;
      mags.add(mag);
    }

    int n = samples.length;
    double meanX = sumX / n;
    double meanY = sumY / n;
    double meanZ = sumZ / n;
    double meanMag = sumMag / n;

    double sqDiffX = 0, sqDiffY = 0, sqDiffZ = 0, sqDiffMag = 0;

    for (int i = 0; i < n; i++) {
      var s = samples[i];
      double x = (s['x'] as num?)?.toDouble() ?? 0.0;
      double y = (s['y'] as num?)?.toDouble() ?? 0.0;
      double z = (s['z'] as num?)?.toDouble() ?? 0.0;
      
      sqDiffX += math.pow(x - meanX, 2);
      sqDiffY += math.pow(y - meanY, 2);
      sqDiffZ += math.pow(z - meanZ, 2);
      sqDiffMag += math.pow(mags[i] - meanMag, 2);
    }

    return {
      'mean_x': meanX,
      'mean_y': meanY,
      'mean_z': meanZ,
      'std_x': math.sqrt(sqDiffX / n),
      'std_y': math.sqrt(sqDiffY / n),
      'std_z': math.sqrt(sqDiffZ / n),
      'min_x': minX,
      'min_y': minY,
      'min_z': minZ,
      'max_x': maxX,
      'max_y': maxY,
      'max_z': maxZ,
      'mag_mean': meanMag,
      'mag_std': math.sqrt(sqDiffMag / n),
    };
  }

  /// Computes statistics for a 1D sensor (like barometer).
  static Map<String, dynamic>? compute1DStats(List<Map<String, dynamic>> samples, String key) {
    if (samples.isEmpty) return null;

    double sum = 0;
    double minV = double.infinity;
    double maxV = double.negativeInfinity;

    for (var s in samples) {
      double v = (s[key] as num?)?.toDouble() ?? 0.0;
      sum += v;
      if (v < minV) minV = v;
      if (v > maxV) maxV = v;
    }

    int n = samples.length;
    double mean = sum / n;
    double sqDiff = 0;

    for (var s in samples) {
      double v = (s[key] as num?)?.toDouble() ?? 0.0;
      sqDiff += math.pow(v - mean, 2);
    }

    return {
      'mean_pressure': mean,
      'std_pressure': math.sqrt(sqDiff / n),
      'min_pressure': minV,
      'max_pressure': maxV,
    };
  }

  /// Computes 1-second windowed magnitude timeseries.
  static List<Map<String, dynamic>> computeWindowedTimeseries(List<Map<String, dynamic>> samples) {
    if (samples.isEmpty) return [];

    List<Map<String, dynamic>> windows = [];
    
    // Group by second
    Map<int, List<double>> secondsMap = {};

    for (var s in samples) {
      String timestampStr = s['timestamp'];
      DateTime? ts = DateTime.tryParse(timestampStr);
      if (ts == null) continue;
      
      int epochSec = ts.millisecondsSinceEpoch ~/ 1000;
      
      double x = (s['x'] as num?)?.toDouble() ?? 0.0;
      double y = (s['y'] as num?)?.toDouble() ?? 0.0;
      double z = (s['z'] as num?)?.toDouble() ?? 0.0;
      double mag = math.sqrt(x * x + y * y + z * z);
      
      if (!secondsMap.containsKey(epochSec)) {
        secondsMap[epochSec] = [];
      }
      secondsMap[epochSec]!.add(mag);
    }

    var sortedKeys = secondsMap.keys.toList()..sort();
    
    for (var sec in sortedKeys) {
      var mags = secondsMap[sec]!;
      double sum = 0;
      for (var m in mags) sum += m;
      double mean = sum / mags.length;
      
      double sqDiff = 0;
      for (var m in mags) sqDiff += math.pow(m - mean, 2);
      double std = math.sqrt(sqDiff / mags.length);
      
      windows.add({
        't': sec.toDouble(),
        'mag_mean': mean,
        'mag_std': std,
      });
    }

    return windows;
  }

  /// Computes 1-second windowed timeseries for 1D sensor (barometer).
  static List<Map<String, dynamic>> compute1DWindowedTimeseries(List<Map<String, dynamic>> samples, String key) {
    if (samples.isEmpty) return [];

    List<Map<String, dynamic>> windows = [];
    Map<int, List<double>> secondsMap = {};

    for (var s in samples) {
      String timestampStr = s['timestamp'];
      DateTime? ts = DateTime.tryParse(timestampStr);
      if (ts == null) continue;
      
      int epochSec = ts.millisecondsSinceEpoch ~/ 1000;
      double v = (s[key] as num?)?.toDouble() ?? 0.0;
      
      if (!secondsMap.containsKey(epochSec)) {
        secondsMap[epochSec] = [];
      }
      secondsMap[epochSec]!.add(v);
    }

    var sortedKeys = secondsMap.keys.toList()..sort();
    
    for (var sec in sortedKeys) {
      var vals = secondsMap[sec]!;
      double sum = 0;
      for (var v in vals) sum += v;
      double mean = sum / vals.length;
      
      windows.add({
        't': sec.toDouble(),
        'pressure': mean,
      });
    }

    return windows;
  }
}
