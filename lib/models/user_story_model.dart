class UserStory {
  final String id;
  final String userId;
  final String mediaUrl;
  final String mediaType;
  final String? caption;
  final String status;
  final int viewsCount;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // User profile information
  final String userName;
  final String? userAvatar;
  final String? username;

  UserStory({
    required this.id,
    required this.userId,
    required this.mediaUrl,
    required this.mediaType,
    this.caption,
    required this.status,
    required this.viewsCount,
    required this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
    required this.userName,
    this.userAvatar,
    this.username,
  });

  factory UserStory.fromJson(Map<String, dynamic> json) {
    final userProfile = json['user_profiles'] as Map<String, dynamic>?;

    return UserStory(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      mediaUrl: json['media_url'] as String,
      mediaType: json['media_type'] as String,
      caption: json['caption'] as String?,
      status: json['status'] as String,
      viewsCount: json['views_count'] as int? ?? 0,
      expiresAt: DateTime.parse(json['expires_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userName: userProfile?['full_name'] as String? ?? 'Unknown User',
      userAvatar: userProfile?['avatar_url'] as String?,
      username: userProfile?['username'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'media_url': mediaUrl,
      'media_type': mediaType,
      'caption': caption,
      'status': status,
      'views_count': viewsCount,
      'expires_at': expiresAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isActive => status == 'active' && !isExpired;
}
