/// User and authentication model.
class UserModel {
  final String id;
  final String? email;
  final String deviceId;
  final String? displayName;
  final String accessToken;
  final String refreshToken;
  final DateTime? createdAt;
  final DateTime? lastActiveAt;
  final bool isAdmin;

  const UserModel({
    required this.id,
    this.email,
    required this.deviceId,
    this.displayName,
    required this.accessToken,
    required this.refreshToken,
    this.createdAt,
    this.lastActiveAt,
    this.isAdmin = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['user_id'] as String? ?? json['id'] as String? ?? '',
      email: json['email'] as String?,
      deviceId: json['device_id'] as String? ?? '',
      displayName: json['display_name'] as String?,
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      lastActiveAt: json['last_active_at'] != null
          ? DateTime.parse(json['last_active_at'] as String)
          : null,
      isAdmin: json['is_admin'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'device_id': deviceId,
      'display_name': displayName,
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'created_at': createdAt?.toIso8601String(),
      'last_active_at': lastActiveAt?.toIso8601String(),
      'is_admin': isAdmin,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? deviceId,
    String? displayName,
    String? accessToken,
    String? refreshToken,
    DateTime? createdAt,
    DateTime? lastActiveAt,
    bool? isAdmin,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      deviceId: deviceId ?? this.deviceId,
      displayName: displayName ?? this.displayName,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}
