import 'package:flutter/foundation.dart';
import 'friend_service.dart';
import 'feed_service.dart';
import 'notification_service.dart';
import 'real_chat_service.dart';
import 'random_match_service.dart';

/// LUMO Service Manager - Centralized service initialization
/// Manages all core services for the LUMO app
class LumoServiceManager {
  static final LumoServiceManager _instance = LumoServiceManager._internal();
  factory LumoServiceManager() => _instance;
  LumoServiceManager._internal();

  // Services
  final friendService = FriendService();
  final feedService = FeedService();
  final notificationService = NotificationService();
  final chatService = RealChatService();
  final videoService = RandomMatchService();

  bool _isInitialized = false;
  String? _currentUserId;

  /// Initialize all services
  Future<void> initialize(String userId) async {
    if (_isInitialized && _currentUserId == userId) {
      debugPrint('⚠️ Services already initialized for user: $userId');
      return;
    }

    try {
      debugPrint('🚀 Initializing LUMO services for user: $userId');
      _currentUserId = userId;

      // Initialize services in parallel for faster startup
      await Future.wait([
        friendService.initialize(userId),
        feedService.initialize(userId),
        notificationService.initialize(userId),
        // Chat service doesn't need initialization
        // Video service initialized on-demand
      ]);

      // Load initial data
      await Future.wait([
        friendService.loadFriends(),
        friendService.loadFriendRequests(),
        feedService.loadFeed(),
        notificationService.loadNotifications(),
      ]);

      _isInitialized = true;
      debugPrint('✅ All LUMO services initialized successfully');
    } catch (e) {
      debugPrint('❌ Failed to initialize services: $e');
      rethrow;
    }
  }

  /// Dispose all services
  Future<void> dispose() async {
    try {
      debugPrint('🔄 Disposing LUMO services...');

      await Future.wait([
        friendService.dispose(),
        feedService.dispose(),
        notificationService.dispose(),
      ]);

      _isInitialized = false;
      _currentUserId = null;

      debugPrint('✅ All services disposed');
    } catch (e) {
      debugPrint('❌ Error disposing services: $e');
    }
  }

  /// Check if services are initialized
  bool get isInitialized => _isInitialized;

  /// Get current user ID
  String? get currentUserId => _currentUserId;

  /// Refresh all data
  Future<void> refreshAll() async {
    if (!_isInitialized) return;

    try {
      debugPrint('🔄 Refreshing all data...');

      await Future.wait([
        friendService.loadFriends(),
        friendService.loadFriendRequests(),
        feedService.loadFeed(refresh: true),
        notificationService.loadNotifications(refresh: true),
      ]);

      debugPrint('✅ All data refreshed');
    } catch (e) {
      debugPrint('❌ Failed to refresh data: $e');
    }
  }
}
