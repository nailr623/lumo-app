/// Appwrite Configuration
///
/// Contains all Appwrite project constants and IDs.
/// Database structure is optimized with indexes for performance.
class AppwriteConfig {
  // Project Configuration
  // Project Configuration
  static const String projectId = '694a848e000ed6671554';
  static const String endpoint = 'https://fra.cloud.appwrite.io/v1';

  // Database Configuration
  static const String databaseId = 'lumo_db';

  // Collection IDs
  static const String usersCollectionId = 'users';
  static const String conversationsCollectionId = 'conversations';
  static const String messagesCollectionId = 'messages';
  static const String videoCallsCollectionId = 'video_calls';

  // Storage Configuration
  static const String storageId = 'default';

  // Realtime Configuration
  static const Duration realtimeTimeout = Duration(seconds: 10);
  static const int maxRetries = 3;

  // Performance Settings
  static const int queryLimit = 50; // Default query limit
  static const int messagesQueryLimit = 100; // Messages per load

  // Cache Settings
  static const Duration cacheExpiry = Duration(minutes: 5);
}
