import 'package:supabase_flutter/supabase_flutter.dart';
import './supabase_service.dart';
import '../models/premium_reel_model.dart';
import 'dart:io';

class ReelsService {
  SupabaseClient? get _client => SupabaseService.instance.client;

  // Upload reel video
  Future<String> uploadReelVideo(File videoFile) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final fileName =
          '${user.id}/${DateTime.now().millisecondsSinceEpoch}_${videoFile.path.split('/').last}';

      await _client!.storage.from('reels-content').upload(fileName, videoFile);

      return fileName;
    } catch (e) {
      throw Exception('Failed to upload video: $e');
    }
  }

  // Get signed URL for private video
  Future<String> getReelVideoUrl(String filePath) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final signedUrl = await _client!.storage
          .from('reels-content')
          .createSignedUrl(filePath, 3600);
      return signedUrl;
    } catch (e) {
      throw Exception('Failed to get video URL: $e');
    }
  }

  // Create new reel
  Future<void> createReel({
    required String videoPath,
    required String thumbnailPath,
    required String title,
    String? description,
    int? duration,
    String privacy = 'friends',
  }) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _client!.from('premium_reels').insert({
        'user_id': user.id,
        'video_url': videoPath,
        'thumbnail_url': thumbnailPath,
        'title': title,
        'description': description,
        'duration': duration,
        'privacy': privacy,
      });
    } catch (e) {
      throw Exception('Failed to create reel: $e');
    }
  }

  // Get friend's reels
  Future<List<PremiumReelModel>> getFriendReels(String friendId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final response = await _client!
          .rpc('get_friend_reels', params: {'friend_user_id': friendId});

      if (response == null || response is! List) return [];

      final reels =
          (response).map((json) => PremiumReelModel.fromJson(json)).toList();

      // Get signed URLs for all videos
      for (var reel in reels) {
        if (reel.videoUrl.isNotEmpty) {
          reel.videoUrl = await getReelVideoUrl(reel.videoUrl);
        }
        if (reel.thumbnailUrl != null && reel.thumbnailUrl!.isNotEmpty) {
          reel.thumbnailUrl = await getReelVideoUrl(reel.thumbnailUrl!);
        }
      }

      return reels;
    } catch (e) {
      throw Exception('Failed to fetch friend reels: $e');
    }
  }

  // Get my reels
  Future<List<PremiumReelModel>> getMyReels() async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client!
          .from('premium_reels')
          .select('*, reel_reactions(*), reel_comments(*)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final reels = (response as List)
          .map((json) => PremiumReelModel.fromJson(json))
          .toList();

      // Get signed URLs
      for (var reel in reels) {
        if (reel.videoUrl.isNotEmpty) {
          reel.videoUrl = await getReelVideoUrl(reel.videoUrl);
        }
        if (reel.thumbnailUrl != null && reel.thumbnailUrl!.isNotEmpty) {
          reel.thumbnailUrl = await getReelVideoUrl(reel.thumbnailUrl!);
        }
      }

      return reels;
    } catch (e) {
      throw Exception('Failed to fetch my reels: $e');
    }
  }

  // Add reaction to reel
  Future<void> addReaction(String reelId, String reactionType) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _client!.from('reel_reactions').upsert({
        'reel_id': reelId,
        'user_id': user.id,
        'reaction_type': reactionType,
      });
    } catch (e) {
      throw Exception('Failed to add reaction: $e');
    }
  }

  // Remove reaction from reel
  Future<void> removeReaction(String reelId, String reactionType) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _client!
          .from('reel_reactions')
          .delete()
          .eq('reel_id', reelId)
          .eq('user_id', user.id)
          .eq('reaction_type', reactionType);
    } catch (e) {
      throw Exception('Failed to remove reaction: $e');
    }
  }

  // Add comment to reel
  Future<void> addComment(String reelId, String comment) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _client!.from('reel_comments').insert({
        'reel_id': reelId,
        'user_id': user.id,
        'comment': comment,
      });
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  // Increment view count
  Future<void> incrementViewCount(String reelId) async {
    if (_client == null) return;
    try {
      await _client!.rpc('increment', params: {
        'row_id': reelId,
        'table_name': 'premium_reels',
        'column_name': 'view_count'
      });
    } catch (e) {
      // Silent fail for view count
    }
  }

  // Delete reel
  Future<void> deleteReel(String reelId, String videoPath) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Delete from storage
      await _client!.storage.from('reels-content').remove([videoPath]);

      // Delete from database
      await _client!.from('premium_reels').delete().eq('id', reelId);
    } catch (e) {
      throw Exception('Failed to delete reel: $e');
    }
  }

  // Get all friends' reels for feed
  Future<List<PremiumReelModel>> getAllFriendsReels() async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get all friends
      final friendsResponse = await _client!
          .from('friendships')
          .select('friend_id')
          .eq('user_id', user.id)
          .eq('status', 'accepted');

      final friendIds =
          (friendsResponse).map((f) => f['friend_id'] as String).toList();

      if (friendIds.isEmpty) return [];

      // Get reels from all friends
      final reelsResponse = await _client!
          .from('premium_reels')
          .select('*, user_profiles!inner(id, full_name, username, avatar_url)')
          .inFilter('user_id', friendIds)
          .or('privacy.eq.public,privacy.eq.friends')
          .order('created_at', ascending: false)
          .limit(50);

      final reels = (reelsResponse as List)
          .map((json) => PremiumReelModel.fromJson(json))
          .toList();

      // Get signed URLs for all videos
      for (var reel in reels) {
        if (reel.videoUrl.isNotEmpty) {
          reel.videoUrl = await getReelVideoUrl(reel.videoUrl);
        }
        if (reel.thumbnailUrl != null && reel.thumbnailUrl!.isNotEmpty) {
          reel.thumbnailUrl = await getReelVideoUrl(reel.thumbnailUrl!);
        }
      }

      return reels;
    } catch (e) {
      throw Exception('Failed to fetch friends reels: $e');
    }
  }
}