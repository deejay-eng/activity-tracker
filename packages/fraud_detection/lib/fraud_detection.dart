/// Shared fraud detection library for fake step detection.
///
/// Provides multi-tier fraud scoring algorithms, data models for
/// 5-minute chunks, and risk classification utilities.
library fraud_detection;

// Models
export 'src/models/chunk_data.dart';
export 'src/models/risk_score.dart';
export 'src/models/sensor_data.dart';
export 'src/models/health_data.dart';
export 'src/models/gps_data.dart';
export 'src/models/device_info.dart';
export 'src/models/fraud_flags.dart';

// Scoring Engine
export 'src/engine/fraud_engine.dart';
export 'src/engine/tier1_physical_impossibility.dart';
export 'src/engine/tier2_machine_regularity.dart';
export 'src/engine/tier3_temporal_anomalies.dart';
export 'src/engine/tier4_cross_modal.dart';
export 'src/engine/tier5_spectral_analysis.dart';

// Utilities
export 'src/utils/chunk_utils.dart';
export 'src/utils/fft_utils.dart';
export 'src/utils/statistics_utils.dart';
