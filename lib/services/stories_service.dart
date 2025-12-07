import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_story_model.dart';
import './supabase_service.dart';

class StoriesService {
  SupabaseClient? get _client => SupabaseService.instance.client;

  /// Get current user ID
  String? getCurrentUserId() {
    try {
      return SupabaseService.instance.currentUser?.id;
    } catch (e) {
      return null;
    }
  }

  /// Fetch all active stories from users
  /// Returns stories grouped by user with their profile information
  Future<Map<String, List<UserStory>>> fetchActiveStories() async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      // Expire old stories first
      await _expireOldStories();

      final response = await _client!
          .from('user_stories')
          .select('''
            *,
            user_profiles!inner(
              id,
              full_name,
              username,
              avatar_url
            )
          ''')
          .eq('status', 'active')
          .gt('expires_at', DateTime.now().toIso8601String())
          .order('created_at', ascending: false);

      final Map<String, List<UserStory>> groupedStories = {};

      for (var storyData in response) {
        final story = UserStory.fromJson(storyData);
        final userId = story.userId;

        if (!groupedStories.containsKey(userId)) {
          groupedStories[userId] = [];
        }
        groupedStories[userId]!.add(story);
      }

      return groupedStories;
    } catch (e) {
      print('Error fetching stories: $e');
      rethrow;
    }
  }

  /// Get stories for a specific user
  Future<List<UserStory>> getUserStories(String userId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final response = await _client!
          .from('user_stories')
          .select('''
            *,
            user_profiles!inner(
              id,
              full_name,
              username,
              avatar_url
            )
          ''')
          .eq('user_id', userId)
          .eq('status', 'active')
          .gt('expires_at', DateTime.now().toIso8601String())
          .order('created_at', ascending: false);

      return (response as List)
          .map((storyData) => UserStory.fromJson(storyData))
          .toList();
    } catch (e) {
      print('Error fetching user stories: $e');
      rethrow;
    }
  }

  /// Mark story as viewed
  Future<void> markStoryAsViewed(String storyId, String viewerId) async {
    if (_client == null) return;
    try {
      await _client!.from('story_views').upsert({
        'story_id': storyId,
        'viewer_id': viewerId,
        'viewed_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error marking story as viewed: $e');
      // Don't throw - viewing is non-critical
    }
  }

  /// Upload a new story
  Future<UserStory> uploadStory({
    required String userId,
    required String mediaUrl,
    required String mediaType,
    String? caption,
  }) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final expiresAt = DateTime.now().add(Duration(hours: 24));

      final response = await _client!.from('user_stories').insert({
        'user_id': userId,
        'media_url': mediaUrl,
        'media_type': mediaType,
        'caption': caption,
        'expires_at': expiresAt.toIso8601String(),
      }).select('''
            *,
            user_profiles!inner(
              id,
              full_name,
              username,
              avatar_url
            )
          ''').single();

      return UserStory.fromJson(response);
    } catch (e) {
      print('Error uploading story: $e');
      rethrow;
    }
  }

  /// Delete a story (soft delete)
  Future<void> deleteStory(String storyId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      await _client!.from('user_stories').update({
        'status': 'deleted',
        'updated_at': DateTime.now().toIso8601String()
      }).eq('id', storyId);
    } catch (e) {
      print('Error deleting story: $e');
      rethrow;
    }
  }

  /// Get viewers list for a story
  Future<List<Map<String, dynamic>>> getStoryViewers(String storyId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final response = await _client!.from('story_views').select('''
            viewer_id,
            viewed_at,
            user_profiles!inner(
              id,
              full_name,
              username,
              avatar_url
            )
          ''').eq('story_id', storyId).order('viewed_at', ascending: false);

      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error fetching story viewers: $e');
      rethrow;
    }
  }

  /// Call server function to expire old stories
  Future<void> _expireOldStories() async {
    if (_client == null) return;
    try {
      await _client!.rpc('expire_old_stories');
    } catch (e) {
      print('Error expiring old stories: $e');
      // Don't throw - this is background cleanup
    }
  }
}
