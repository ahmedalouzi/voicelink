import 'package:flutter/material.dart';

import '../models/user_story_model.dart';
import '../presentation/camera_preview_screen/camera_preview_screen.dart';
import '../presentation/chat_screen/chat_screen.dart';
import '../presentation/contact_selection/contact_selection.dart';
import '../presentation/friends_list/friends_list.dart';
import '../presentation/home_dashboard/home_dashboard.dart';
import '../presentation/language_settings/language_settings.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/luxurious_friend_profile/luxurious_friend_profile.dart';
import '../presentation/premium_reels_sharing/premium_reels_sharing.dart';
import '../presentation/profile_creation/profile_creation.dart';
import '../presentation/profile_settings/profile_settings.dart';
import '../presentation/random_video_chat_interface/random_video_chat_interface.dart';
import '../presentation/reels_feed/reels_feed.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/stories_viewer/stories_viewer_screen.dart';
import '../presentation/user_profile/user_profile.dart';
import '../presentation/video_call_interface/video_call_interface.dart';
import '../presentation/room_selection/room_selection.dart';

class AppRoutes {
  static const String initial = '/';
  static const String languageSettings = '/language-settings';
  static const String splash = '/splash-screen';
  static const String contactSelection = '/contact-selection';
  static const String homeDashboard = '/home-dashboard';
  static const String videoCallInterface = '/video-call-interface';
  static const String roomSelection = '/room-selection';
  static const String login = '/login-screen';
  static const String userProfile = '/user-profile';
  static const String profileSettings = '/profile-settings';
  static const String randomVideoChatInterface = '/random-video-chat-interface';
  static const String storiesViewer = '/stories-viewer';
  static const String profileCreation = '/profile-creation';
  static const String cameraPreviewScreen = '/camera-preview-screen';
  static const String chatScreen = '/chat-screen';
  static const String friendsList = '/friends-list';
  static const String premiumReelsSharing = '/premium-reels-sharing';
  static const String luxuriousFriendProfile = '/luxurious-friend-profile';
  static const String reelsFeed = '/reels-feed';

  static Map<String, WidgetBuilder> get routes => {
        initial: (context) => const LoginScreen(),
        languageSettings: (context) => const LanguageSettings(),
        splash: (context) => const SplashScreen(),
        contactSelection: (context) => const ContactSelection(),
        homeDashboard: (context) => const HomeDashboard(),
        videoCallInterface: (context) => const VideoCallInterface(),
        roomSelection: (context) => const RoomSelectionScreen(),
        login: (context) => const LoginScreen(),
        userProfile: (context) => const UserProfile(),
        profileSettings: (context) => const ProfileSettings(),
        randomVideoChatInterface: (context) => const RandomVideoChatInterface(),
        storiesViewer: (context) => StoriesViewerScreen(
              stories: (ModalRoute.of(context)?.settings.arguments
                      as Map?)?['stories'] as List<UserStory>? ??
                  [],
              initialIndex: (ModalRoute.of(context)?.settings.arguments
                      as Map?)?['initialIndex'] as int? ??
                  0,
            ),
        profileCreation: (context) => const ProfileCreation(),
        cameraPreviewScreen: (context) => const CameraPreviewScreen(),
        chatScreen: (context) => const ChatScreen(),
        friendsList: (context) => const FriendsList(),
        premiumReelsSharing: (context) => const PremiumReelsSharingScreen(),
        luxuriousFriendProfile: (context) {
          final args = (ModalRoute.of(context)?.settings.arguments as Map?);
          return LuxuriousFriendProfileScreen(
            friendId: args?['friendId'] as String? ?? '',
          );
        },
        reelsFeed: (context) => const ReelsFeedScreen(),
      };
}
