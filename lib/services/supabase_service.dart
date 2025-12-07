import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance =>
      _instance ??= SupabaseService._internal();

  SupabaseService._internal();

  SupabaseClient? _client;

  SupabaseClient? get client => _client;
  
  bool get isInitialized => _client != null;

  Future<void> initialize() async {
    // Try to get from environment variables first (for --dart-define)
    String supabaseUrl = const String.fromEnvironment('SUPABASE_URL');
    String supabaseAnonKey = const String.fromEnvironment('SUPABASE_ANON_KEY');

    // If not found, use hardcoded values from env.json
    if (supabaseUrl.isEmpty) {
      supabaseUrl = 'https://yiqrgdlinvwlsriiukzr.supabase.co';
      debugPrint('📝 Using hardcoded Supabase URL');
    }
    
    if (supabaseAnonKey.isEmpty) {
      supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlpcXJnZGxpbnZ3bHNyaWl1a3pyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ4NjYxNzUsImV4cCI6MjA4MDQ0MjE3NX0.vglHc4sihuLJIGlZQXp0MwcbI8hhHa-WiAK6KqKrQ-E';
      debugPrint('📝 Using hardcoded Supabase Anon Key');
    }

    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      debugPrint('⚠️ Supabase URL or Anon Key not configured. Supabase features will be disabled.');
      return; // Don't throw, just skip initialization
    }

    try {
      debugPrint('🔄 Initializing Supabase with URL: ${supabaseUrl.substring(0, 30)}...');
      await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
      _client = Supabase.instance.client;
      debugPrint('✅ Supabase initialized successfully');
    } catch (e) {
      debugPrint('⚠️ Failed to initialize Supabase: $e. Supabase features will be disabled.');
      // Don't throw, allow app to continue without Supabase
    }
  }

  // Auth Methods
  Future<AuthResponse> signUp(
    String email,
    String password, {
    Map<String, dynamic>? userData,
  }) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized. Call initialize() first.');
    }
    try {
      final response = await _client!.auth.signUp(
        email: email,
        password: password,
        data: userData,
      );
      return response;
    } catch (error) {
      throw Exception('Sign-up failed: $error');
    }
  }

  Future<AuthResponse> signIn(String email, String password) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized. Call initialize() first.');
    }
    try {
      debugPrint('Attempting sign-in for email: $email');

      final response = await _client!.auth.signInWithPassword(
        email: email,
        password: password,
      );

      debugPrint('Sign-in response received - User: ${response.user?.email}');

      return response;
    } on AuthException catch (e) {
      debugPrint(
        'AuthException during sign-in: ${e.statusCode} - ${e.message}',
      );
      rethrow;
    } catch (error) {
      debugPrint('Unexpected error during sign-in: $error');
      throw Exception('Sign-in failed: $error');
    }
  }

  Future<void> signOut() async {
    if (_client == null) return;
    try {
      await _client!.auth.signOut();
    } catch (error) {
      throw Exception('Sign-out failed: $error');
    }
  }

  User? get currentUser => _client?.auth.currentUser;

  Stream<AuthState>? get authStateChanges => _client?.auth.onAuthStateChange;

  // Profile Methods
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      final response =
          await _client!
              .from('user_profiles')
              .select('*')
              .eq('id', userId)
              .maybeSingle();
      return response;
    } catch (error) {
      throw Exception('Failed to get user profile: $error');
    }
  }

  Future<void> updateUserProfile(
    String userId,
    Map<String, dynamic> data,
  ) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      final currentUser = _client!.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Check if profile exists
      final existingProfile = await getUserProfile(userId);
      
      final profileData = {
        'id': userId,
        'email': currentUser.email ?? '',
        'full_name': data['full_name'] ?? 'User',
        'username': data['username'] ?? 'user_${userId.substring(0, 8)}',
        ...data,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (existingProfile == null) {
        // Profile doesn't exist, create it
        profileData['created_at'] = DateTime.now().toIso8601String();
        await _client!
            .from('user_profiles')
            .insert(profileData);
        debugPrint('✅ Created new user profile for $userId');
      } else {
        // Profile exists, update it
        await _client!
            .from('user_profiles')
            .update(profileData)
            .eq('id', userId);
        debugPrint('✅ Updated user profile for $userId');
      }
    } catch (error) {
      debugPrint('❌ Error in updateUserProfile: $error');
      throw Exception('Failed to update user profile: $error');
    }
  }

  Future<List<Map<String, dynamic>>> getUserLanguages(String userId) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      final response = await _client!
          .from('user_languages')
          .select('*')
          .eq('user_id', userId)
          .order('is_primary', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to get user languages: $error');
    }
  }

  Future<void> addUserLanguage(
    String userId,
    Map<String, dynamic> languageData,
  ) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      await _client!.from('user_languages').insert({
        'user_id': userId,
        ...languageData,
      });
    } catch (error) {
      throw Exception('Failed to add user language: $error');
    }
  }

  Future<void> removeUserLanguage(String languageId) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      await _client!.from('user_languages').delete().eq('id', languageId);
    } catch (error) {
      throw Exception('Failed to remove user language: $error');
    }
  }

  // Matching Methods - For Azar-like functionality
  Future<List<Map<String, dynamic>>> getRandomMatches({int count = 10}) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      final response = await _client!.rpc(
        'get_random_matches',
        params: {'match_count': count},
      );
      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to get random matches: $error');
    }
  }

  Future<void> updateMatchingPreferences(
    String userId,
    Map<String, dynamic> preferences,
  ) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      await _client!.from('user_matching_preferences').upsert({
        'user_id': userId,
        ...preferences,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (error) {
      throw Exception('Failed to update matching preferences: $error');
    }
  }

  Future<Map<String, dynamic>?> getMatchingPreferences(String userId) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      final response =
          await _client!
              .from('user_matching_preferences')
              .select('*')
              .eq('user_id', userId)
              .maybeSingle();
      return response;
    } catch (error) {
      throw Exception('Failed to get matching preferences: $error');
    }
  }

  // Call History Methods
  Future<void> recordCallHistory(Map<String, dynamic> callData) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      await _client!.from('call_history').insert(callData);
    } catch (error) {
      throw Exception('Failed to record call history: $error');
    }
  }

  Future<List<Map<String, dynamic>>> getCallHistory(
    String userId, {
    int limit = 50,
  }) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      final response = await _client!
          .from('call_history')
          .select('''
            *,
            caller:caller_id(username, full_name, avatar_url),
            receiver:receiver_id(username, full_name, avatar_url)
          ''')
          .or('caller_id.eq.$userId,receiver_id.eq.$userId')
          .order('created_at', ascending: false)
          .limit(limit);
      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to get call history: $error');
    }
  }

  // Profile Image Upload Methods
  Future<String> uploadProfileImage(String userId, String filePath) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = '$userId/$fileName';

      await _client!.storage.from('profile-images').upload(path, File(filePath));

      final url = _client!.storage.from('profile-images').getPublicUrl(path);

      return url;
    } catch (error) {
      throw Exception('Failed to upload profile image: $error');
    }
  }

  Future<void> deleteProfileImage(String filePath) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      await _client!.storage.from('profile-images').remove([filePath]);
    } catch (error) {
      throw Exception('Failed to delete profile image: $error');
    }
  }

  // Online Status Methods
  Future<void> updateOnlineStatus(bool isOnline) async {
    if (_client == null) return;
    try {
      final userId = currentUser?.id;
      if (userId != null) {
        await _client!
            .from('user_profiles')
            .update({
              'is_online': isOnline,
              'last_seen': DateTime.now().toIso8601String(),
            })
            .eq('id', userId);
      }
    } catch (error) {
      if (kDebugMode) {
        print('Failed to update online status: $error');
      }
      // Don't throw here as this is not critical
    }
  }

  // Search Methods
  Future<List<Map<String, dynamic>>> searchUsersByLanguage(
    String languageCode, {
    int limit = 20,
  }) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      final response = await _client!
          .from('user_profiles')
          .select('''
            *,
            user_languages!inner(language_code, language_name, proficiency)
          ''')
          .eq('user_languages.language_code', languageCode)
          .eq('status', 'active')
          .neq('id', currentUser?.id ?? '')
          .limit(limit);
      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to search users by language: $error');
    }
  }

  Future<List<Map<String, dynamic>>> searchUsersByUsername(
    String query, {
    int limit = 20,
  }) async {
    if (_client == null) {
      throw Exception('Supabase client not initialized.');
    }
    try {
      final response = await _client!
          .from('user_profiles')
          .select('*')
          .ilike('username', '%$query%')
          .eq('status', 'active')
          .neq('profile_visibility', 'private')
          .neq('id', currentUser?.id ?? '')
          .limit(limit);
      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to search users by username: $error');
    }
  }
}
