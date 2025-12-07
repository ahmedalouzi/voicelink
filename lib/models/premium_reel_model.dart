class PremiumReelModel {
  final String id;
  final String userId;
  String videoUrl;
  String? thumbnailUrl;
  final String title;
  final String? description;
  final int? duration;
  final String privacy;
  final int viewCount;
  final int reactionCount;
  final int commentCount;
  final DateTime createdAt;

  PremiumReelModel({
    required this.id,
    required this.userId,
    required this.videoUrl,
    this.thumbnailUrl,
    required this.title,
    this.description,
    this.duration,
    required this.privacy,
    required this.viewCount,
    required this.reactionCount,
    required this.commentCount,
    required this.createdAt,
  });

  factory PremiumReelModel.fromJson(Map<String, dynamic> json) {
    return PremiumReelModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      videoUrl: json['video_url'] as String,
      thumbnailUrl: json['thumbnail_url'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      duration: json['duration'] as int?,
      privacy: json['privacy'] as String? ?? 'friends',
      viewCount: json['view_count'] as int? ?? 0,
      reactionCount: (json['reaction_count'] as num?)?.toInt() ?? 0,
      commentCount: (json['comment_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'video_url': videoUrl,
      'thumbnail_url': thumbnailUrl,
      'title': title,
      'description': description,
      'duration': duration,
      'privacy': privacy,
      'view_count': viewCount,
      'reaction_count': reactionCount,
      'comment_count': commentCount,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
