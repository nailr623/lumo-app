import 'package:flutter/foundation.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'appwrite_service.dart';
import '../config/appwrite_config.dart';

/// DatabaseService - Handles all Firestore-like operations on Appwrite
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  final AppwriteService _appwrite = AppwriteService();

  /// Fetch user profile from the database
  Future<models.Document?> getUserProfile(String userId) async {
    try {
      final doc = await _appwrite.databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.usersCollectionId,
        documentId: userId,
      );
      return doc;
    } catch (e) {
      debugPrint("⚠️ DATABASE_ERROR (Fetch Profile): $e");
      return null;
    }
  }

  /// Create or update user profile
  Future<models.Document?> upsertUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    try {
      // Try to update first
      try {
        final doc = await _appwrite.databases.updateDocument(
          databaseId: AppwriteConfig.databaseId,
          collectionId: AppwriteConfig.usersCollectionId,
          documentId: userId,
          data: data,
        );
        return doc;
      } on AppwriteException catch (e) {
        if (e.code == 404) {
          // If not found, create
          final doc = await _appwrite.databases.createDocument(
            databaseId: AppwriteConfig.databaseId,
            collectionId: AppwriteConfig.usersCollectionId,
            documentId: userId,
            data: data,
          );
          return doc;
        }
        rethrow;
      }
    } catch (e) {
      debugPrint("⚠️ DATABASE_ERROR (Upsert Profile): $e");
      return null;
    }
  }
}
