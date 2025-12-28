import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';
import '../config/env_config.dart';
import 'appwrite_client.dart' as appwrite;

/// AppwriteService - Safe management of Cloud Sync
class AppwriteService {
  static final AppwriteService _instance = AppwriteService._internal();
  factory AppwriteService() => _instance;
  AppwriteService._internal();

  Client get client => appwrite.AppwriteClient.instance;
  late Account account;
  late Databases databases;
  late Storage storage;
  late Realtime realtime;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  String? _lastError;
  String? get lastError => _lastError;

  DateTime? _lastPingTime;
  bool get isHealthy =>
      _lastPingTime != null &&
      DateTime.now().difference(_lastPingTime!).inMinutes < 5;

  /// ONLY FOR TESTING
  @visibleForTesting
  void resetForTesting() {
    _isInitialized = false;
    _lastError = null;
    _lastPingTime = null;
  }

  /// Initialize client configuration safely using Environment config
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      client
          .setEndpoint(EnvConfig.instance.appwriteEndpoint)
          .setProject(EnvConfig.instance.appwriteProjectId)
          .setSelfSigned(status: kDebugMode);

      account = Account(client);
      databases = Databases(client);
      storage = Storage(client);
      realtime = Realtime(client);

      _isInitialized = true;
      _lastError = null;
      debugPrint(
        "🚀 LUMO_CLOUD: Appwrite initialized successfully for ${EnvConfig.instance.environment.toString()}.",
      );
    } catch (e) {
      _lastError = e.toString();
      debugPrint("⚠️ LUMO_CLOUD_ERROR: Initialization failed: $e");
      rethrow;
    }
  }

  /// Test database connection
  Future<bool> testConnection() async {
    try {
      if (!_isInitialized) await initialize();

      // Try to ping account service
      await account.get();
      _lastPingTime = DateTime.now();
      _lastError = null;
      debugPrint("✅ LUMO_CLOUD: Connection test PASSED");
      return true;
    } catch (e) {
      _lastError = e.toString();
      debugPrint("❌ LUMO_CLOUD: Connection test FAILED: $e");
      return false;
    }
  }

  /// Safe Wrapper for Account/Session
  Future<bool> createAnonymousSession() async {
    if (!_isInitialized) await initialize();

    try {
      // Check if session exists first
      try {
        await account.get();
        debugPrint("🚀 LUMO_CLOUD: Existing session restored.");
        _lastPingTime = DateTime.now();
        return true;
      } catch (_) {
        // No session, create one
        await account.createAnonymousSession();
        debugPrint("🚀 LUMO_CLOUD: New anonymous session established.");
        _lastPingTime = DateTime.now();
        return true;
      }
    } catch (e) {
      _lastError = e.toString();
      debugPrint("⚠️ LUMO_CLOUD_ERROR: Auth failed: $e");
      return false;
    }
  }

  /// Verify setup with a ping (Checks session status)
  Future<bool> ping() async {
    try {
      if (!_isInitialized) await initialize();
      final user = await account.get();
      _lastPingTime = DateTime.now();
      _lastError = null;
      debugPrint("📡 LUMO_CLOUD: PING SUCCESS. User ID: ${user.$id}");
      return true;
    } catch (e) {
      _lastError = e.toString();
      debugPrint("📡 LUMO_CLOUD: PING FAILED: $e");
      // Try to re-establish session if it failed
      return createAnonymousSession();
    }
  }

  /// Generic safe database getter
  Future<Map<String, dynamic>?> getDocument(
    String dbId,
    String collId,
    String docId,
  ) async {
    if (!_isInitialized) {
      _lastError = "Service not initialized";
      return null;
    }

    try {
      final doc = await databases.getDocument(
        databaseId: dbId,
        collectionId: collId,
        documentId: docId,
      );
      _lastError = null;
      return doc.data;
    } catch (e) {
      _lastError = e.toString();
      debugPrint("⚠️ LUMO_CLOUD_ERROR: Fetch failed ($docId): $e");
      return null;
    }
  }

  /// Create document (CRUD - CREATE)
  Future<Map<String, dynamic>?> createDocument(
    String dbId,
    String collId,
    String docId,
    Map<String, dynamic> data,
  ) async {
    if (!_isInitialized) {
      _lastError = "Service not initialized";
      return null;
    }

    try {
      final doc = await databases.createDocument(
        databaseId: dbId,
        collectionId: collId,
        documentId: docId,
        data: data,
      );
      _lastError = null;
      debugPrint("✅ LUMO_CLOUD: Document created: $docId");
      return doc.data;
    } catch (e) {
      _lastError = e.toString();
      debugPrint("⚠️ LUMO_CLOUD_ERROR: Create failed ($docId): $e");
      return null;
    }
  }

  /// Update document (CRUD - UPDATE)
  Future<Map<String, dynamic>?> updateDocument(
    String dbId,
    String collId,
    String docId,
    Map<String, dynamic> data,
  ) async {
    if (!_isInitialized) {
      _lastError = "Service not initialized";
      return null;
    }

    try {
      final doc = await databases.updateDocument(
        databaseId: dbId,
        collectionId: collId,
        documentId: docId,
        data: data,
      );
      _lastError = null;
      debugPrint("✅ LUMO_CLOUD: Document updated: $docId");
      return doc.data;
    } catch (e) {
      _lastError = e.toString();
      debugPrint("⚠️ LUMO_CLOUD_ERROR: Update failed ($docId): $e");
      return null;
    }
  }

  /// Delete document (CRUD - DELETE)
  Future<bool> deleteDocument(String dbId, String collId, String docId) async {
    if (!_isInitialized) {
      _lastError = "Service not initialized";
      return false;
    }

    try {
      await databases.deleteDocument(
        databaseId: dbId,
        collectionId: collId,
        documentId: docId,
      );
      _lastError = null;
      debugPrint("✅ LUMO_CLOUD: Document deleted: $docId");
      return true;
    } catch (e) {
      _lastError = e.toString();
      debugPrint("⚠️ LUMO_CLOUD_ERROR: Delete failed ($docId): $e");
      return false;
    }
  }

  /// List documents with pagination
  Future<List<Map<String, dynamic>>> listDocuments(
    String dbId,
    String collId, {
    int limit = 25,
    int offset = 0,
  }) async {
    if (!_isInitialized) {
      _lastError = "Service not initialized";
      return [];
    }

    try {
      final response = await databases.listDocuments(
        databaseId: dbId,
        collectionId: collId,
      );
      _lastError = null;
      return response.documents.map((doc) => doc.data).toList();
    } catch (e) {
      _lastError = e.toString();
      debugPrint("⚠️ LUMO_CLOUD_ERROR: List failed: $e");
      return [];
    }
  }

  /// Get connection status
  Map<String, dynamic> getStatus() {
    return {
      'initialized': _isInitialized,
      'healthy': isHealthy,
      'lastPing': _lastPingTime?.toIso8601String(),
      'lastError': _lastError,
      'endpoint': EnvConfig.instance.appwriteEndpoint,
      'projectId': EnvConfig.instance.appwriteProjectId,
    };
  }
}
