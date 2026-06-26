/// Model representing an item in the sync queue.
///
/// Tracks upload status for chunks awaiting server sync.
class SyncQueueItem {
  final int? id;
  final String chunkId;
  final String chunkType; // 'raw' or 'marked'
  final String payloadJson;
  final String status; // 'pending', 'in_progress', 'synced', 'failed'
  final int retryCount;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final String? errorMessage;
  final String? hmacSignature;

  const SyncQueueItem({
    this.id,
    required this.chunkId,
    required this.chunkType,
    required this.payloadJson,
    this.status = 'pending',
    this.retryCount = 0,
    required this.createdAt,
    this.lastAttemptAt,
    this.errorMessage,
    this.hmacSignature,
  });

  factory SyncQueueItem.fromJson(Map<String, dynamic> json) {
    return SyncQueueItem(
      id: json['id'] as int?,
      chunkId: json['chunk_id'] as String,
      chunkType: json['chunk_type'] as String,
      payloadJson: json['payload_json'] as String,
      status: json['status'] as String? ?? 'pending',
      retryCount: json['retry_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastAttemptAt: json['last_attempt_at'] != null
          ? DateTime.parse(json['last_attempt_at'] as String)
          : null,
      errorMessage: json['error_message'] as String?,
      hmacSignature: json['hmac_signature'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chunk_id': chunkId,
      'chunk_type': chunkType,
      'payload_json': payloadJson,
      'status': status,
      'retry_count': retryCount,
      'created_at': createdAt.toIso8601String(),
      'last_attempt_at': lastAttemptAt?.toIso8601String(),
      'error_message': errorMessage,
      'hmac_signature': hmacSignature,
    };
  }

  SyncQueueItem copyWith({
    int? id,
    String? chunkId,
    String? chunkType,
    String? payloadJson,
    String? status,
    int? retryCount,
    DateTime? createdAt,
    DateTime? lastAttemptAt,
    String? errorMessage,
    String? hmacSignature,
  }) {
    return SyncQueueItem(
      id: id ?? this.id,
      chunkId: chunkId ?? this.chunkId,
      chunkType: chunkType ?? this.chunkType,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      errorMessage: errorMessage ?? this.errorMessage,
      hmacSignature: hmacSignature ?? this.hmacSignature,
    );
  }
}
