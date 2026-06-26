import 'package:json_annotation/json_annotation.dart';

part 'risk_score.g.dart';

/// Risk classification labels based on composite score.
enum RiskLabel {
  @JsonValue('green')
  green, // 0-30: Accept
  @JsonValue('yellow')
  yellow, // 30-60: Soft flag
  @JsonValue('orange')
  orange, // 60-85: Hard flag
  @JsonValue('red')
  red; // 85-100: Critical flag (data NEVER deleted)

  /// Get label from composite score.
  static RiskLabel fromScore(int score) {
    if (score < 30) return RiskLabel.green;
    if (score < 60) return RiskLabel.yellow;
    if (score < 85) return RiskLabel.orange;
    return RiskLabel.red;
  }

  /// Human-readable description.
  String get description {
    switch (this) {
      case RiskLabel.green:
        return 'Accept — No action needed';
      case RiskLabel.yellow:
        return 'Soft flag — Logged for analysis';
      case RiskLabel.orange:
        return 'Hard flag — Queued for manual review';
      case RiskLabel.red:
        return 'Critical flag — Escalate immediately';
    }
  }
}

/// Manual review status for a flagged chunk.
enum ReviewStatus {
  @JsonValue('none')
  none,
  @JsonValue('pending')
  pending,
  @JsonValue('reviewed')
  reviewed,
  @JsonValue('confirmed_fake')
  confirmedFake,
  @JsonValue('confirmed_real')
  confirmedReal,
}

/// Appeal status for a flagged chunk.
enum AppealStatus {
  @JsonValue('none')
  none,
  @JsonValue('pending')
  pending,
  @JsonValue('appealed')
  appealed,
}

/// Computed risk score for a 5-minute chunk.
@JsonSerializable()
class RiskScore {
  final int tier1Score; // 0-50: Physical impossibility
  final int tier2Score; // 0-30: Machine regularity
  final int tier3Score; // 0-15: Temporal/behavioral
  final int tier4Score; // 0-20: Cross-modal inconsistency
  final int tier5Score; // 0-25: Spectral analysis
  final int compositeScore; // 0-100: sum of tiers, capped at 100
  final RiskLabel riskLabel;
  final DateTime computedAt;
  final String computationVersion;
  final bool baselineUsed;
  final double? mlAnomalyScore; // Optional ML model score (0-1)
  final ReviewStatus manualReviewStatus;
  final String? reviewerNotes;
  final AppealStatus appealStatus;

  const RiskScore({
    required this.tier1Score,
    required this.tier2Score,
    required this.tier3Score,
    required this.tier4Score,
    required this.tier5Score,
    required this.compositeScore,
    required this.riskLabel,
    required this.computedAt,
    required this.computationVersion,
    this.baselineUsed = false,
    this.mlAnomalyScore,
    this.manualReviewStatus = ReviewStatus.none,
    this.reviewerNotes,
    this.appealStatus = AppealStatus.none,
  });

  factory RiskScore.fromJson(Map<String, dynamic> json) =>
      _$RiskScoreFromJson(json);

  Map<String, dynamic> toJson() => _$RiskScoreToJson(this);

  /// Creates a RiskScore from individual tier scores.
  factory RiskScore.compute({
    required int tier1,
    required int tier2,
    required int tier3,
    required int tier4,
    required int tier5,
    required String version,
    bool baselineUsed = false,
    double? mlScore,
  }) {
    final t1 = tier1.clamp(0, 50);
    final t2 = tier2.clamp(0, 30);
    final t3 = tier3.clamp(0, 15);
    final t4 = tier4.clamp(0, 20);
    final t5 = tier5.clamp(0, 25);
    final composite = (t1 + t2 + t3 + t4 + t5).clamp(0, 100);

    return RiskScore(
      tier1Score: t1,
      tier2Score: t2,
      tier3Score: t3,
      tier4Score: t4,
      tier5Score: t5,
      compositeScore: composite,
      riskLabel: RiskLabel.fromScore(composite),
      computedAt: DateTime.now().toUtc(),
      computationVersion: version,
      baselineUsed: baselineUsed,
      mlAnomalyScore: mlScore,
    );
  }

  /// Whether this chunk requires manual review.
  bool get requiresReview =>
      riskLabel == RiskLabel.orange || riskLabel == RiskLabel.red;
}
