import 'package:supabase_flutter/supabase_flutter.dart';
import './supabase_service.dart';
import '../models/friend_model.dart';

class FriendsService {
  SupabaseClient? get _client => SupabaseService.instance.client;

  // Send friend request
  Future<void> sendFriendRequest(String friendId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _client!.from('friendships').insert({
        'user_id': user.id,
        'friend_id': friendId,
        'status': 'pending',
      });
    } catch (e) {
      throw Exception('Failed to send friend request: $e');
    }
  }

  // Accept friend request
  Future<void> acceptFriendRequest(String friendshipId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      await _client!.from('friendships').update({
        'status': 'accepted',
        'accepted_at': DateTime.now().toIso8601String(),
      }).eq('id', friendshipId);
    } catch (e) {
      throw Exception('Failed to accept friend request: $e');
    }
  }

  // Reject/Remove friend
  Future<void> removeFriend(String friendshipId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      await _client!.from('friendships').delete().eq('id', friendshipId);
    } catch (e) {
      throw Exception('Failed to remove friend: $e');
    }
  }

  // Get friends list
  Future<List<FriendModel>> getFriends() async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client!
          .from('friendships')
          .select('*, user_profiles!friendships_friend_id_fkey(*)')
          .eq('user_id', user.id)
          .eq('status', 'accepted');

      return (response as List)
          .map((json) => FriendModel.fromJson(json['user_profiles']))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch friends: $e');
    }
  }

  // Get pending friend requests
  Future<List<FriendModel>> getPendingRequests() async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final user = _client!.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _client!
          .from('friendships')
          .select('*, user_profiles!friendships_user_id_fkey(*)')
          .eq('friend_id', user.id)
          .eq('status', 'pending');

      return (response as List)
          .map((json) => FriendModel.fromJson(json['user_profiles']))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch pending requests: $e');
    }
  }

  // Check friendship status
  Future<String> checkFriendshipStatus(String userId) async {
    if (_client == null) return 'none';
    try {
      final user = _client!.auth.currentUser;
      if (user == null) return 'none';

      final response = await _client!
          .from('friendships')
          .select('status')
          .or('user_id.eq.$userId,friend_id.eq.$userId')
          .or('user_id.eq.${user.id},friend_id.eq.${user.id}')
          .maybeSingle();

      if (response == null) return 'none';
      return response['status'] as String;
    } catch (e) {
      return 'none';
    }
  }

  // Get friend profile with stats
  Future<Map<String, dynamic>> getFriendProfile(String friendId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    try {
      final profile = await _client!
          .from('user_profiles')
          .select('*')
          .eq('id', friendId)
          .single();

      final reelsResponse = await _client!
          .from('premium_reels')
          .select('id')
          .eq('user_id', friendId);

      final friendsResponse = await _client!
          .from('friendships')
          .select('id')
          .or('user_id.eq.$friendId,friend_id.eq.$friendId')
          .eq('status', 'accepted');

      return {
        'profile': profile,
        'reels_count': (reelsResponse as List).length,
        'friends_count': (friendsResponse as List).length,
      };
    } catch (e) {
      throw Exception('Failed to fetch friend profile: $e');
    }
  }
}
