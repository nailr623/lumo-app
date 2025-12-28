import 'package:appwrite/appwrite.dart';
import 'appwrite_service.dart';
import '../config/appwrite_config.dart';
import 'database_service.dart';

class LumoUserProfile {
  final String id;
  final String username;
  final String fullName;
  final String bio;
  final String website;
  final String email;
  final String avatarUrl;
  final String membershipType;
  final int aiCredits;
  final List<String> achievements;
  final DateTime updatedAt;

  LumoUserProfile({
    required this.id,
    required this.username,
    this.fullName = '',
    this.bio = '',
    this.website = '',
    this.email = '',
    this.avatarUrl = '',
    required this.membershipType,
    required this.aiCredits,
    this.achievements = const [],
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'fullName': fullName,
      'bio': bio,
      'website': website,
      'email': email,
      'avatarUrl': avatarUrl,
      'membershipType': membershipType,
      'aiCredits': aiCredits,
      'achievements': achievements,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory LumoUserProfile.fromMap(Map<String, dynamic> map) {
    return LumoUserProfile(
      id: (map['\$id'] as String?) ?? (map['id'] as String?) ?? '',
      username: (map['username'] as String?) ?? '',
      fullName: (map['fullName'] as String?) ?? '',
      bio: (map['bio'] as String?) ?? '',
      website: (map['website'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      avatarUrl: (map['avatarUrl'] as String?) ?? '',
      membershipType: (map['membershipType'] as String?) ?? 'FREE',
      aiCredits: (map['aiCredits'] as int?) ?? 0,
      achievements: List<String>.from((map['achievements'] as Iterable?) ?? []),
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'] as String)
          : null,
    );
  }

  LumoUserProfile copyWith({
    String? username,
    String? fullName,
    String? bio,
    String? website,
    String? email,
    String? avatarUrl,
  }) {
    return LumoUserProfile(
      id: id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      bio: bio ?? this.bio,
      website: website ?? this.website,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      membershipType: membershipType,
      aiCredits: aiCredits,
      achievements: achievements,
      updatedAt: DateTime.now(),
    );
  }
}

class ProfileService {
  static final ProfileService _instance = ProfileService._internal();
  factory ProfileService() => _instance;
  ProfileService._internal();

  final DatabaseService _db = DatabaseService();
  final AppwriteService _appwrite = AppwriteService();

  Future<LumoUserProfile> fetchProfile(String userId) async {
    final doc = await _db.getUserProfile(userId);

    if (doc == null) {
      // Create initial profile if not exists
      final newProfile = LumoUserProfile(
        id: userId,
        username: "PILOT_${userId.substring(0, 4)}",
        membershipType: "CORE",
        aiCredits: 100,
      );
      await _db.upsertUserProfile(userId: userId, data: newProfile.toMap());
      return newProfile;
    }

    return LumoUserProfile.fromMap(doc.data);
  }

  Future<void> updateProfile(LumoUserProfile profile) async {
    await _db.upsertUserProfile(userId: profile.id, data: profile.toMap());
  }

  Future<String> uploadAvatar(String userId, String filePath) async {
    try {
      final fileId = "avatar_$userId";

      // Delete old one if exists (ignoring fail)
      try {
        await _appwrite.storage.deleteFile(
          bucketId: AppwriteConfig.profileBuckedId,
          fileId: fileId,
        );
      } catch (_) {}

      final file = await _appwrite.storage.createFile(
        bucketId: AppwriteConfig.profileBuckedId,
        fileId: fileId,
        file: InputFile.fromPath(
          path: filePath,
          filename: "avatar_$userId.jpg",
        ),
      );

      final url = _appwrite.storage.getFileView(
        bucketId: AppwriteConfig.profileBuckedId,
        fileId: file.$id,
      );

      return url.toString();
    } catch (e) {
      throw Exception("AVATAR_UPLOAD_FAILED: $e");
    }
  }
}
