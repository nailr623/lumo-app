import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../auth_service.dart';
import '../appwrite_service.dart';

/// Real Appwrite-based authentication service with persistent sessions
class LumoAuthService implements IAuthService {
  final AppwriteService _appwriteService = AppwriteService();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  UserSession _currentSession = UserSession.empty();

  /// Initialize and check for existing session
  Future<void> initialize() async {
    await _appwriteService.initialize();
    await _restoreSession();
  }

  /// Restore session from secure storage
  Future<void> _restoreSession() async {
    try {
      final sessionId = await _secureStorage.read(key: 'lumo_session_id');
      final userId = await _secureStorage.read(key: 'lumo_user_id');
      final userEmail = await _secureStorage.read(key: 'lumo_user_email');
      final userName = await _secureStorage.read(key: 'lumo_user_name');
      final userFullName = await _secureStorage.read(key: 'lumo_user_fullname');

      if (sessionId != null && userId != null && userEmail != null) {
        // Try to verify the session is still valid
        try {
          await _appwriteService.account.get();

          _currentSession = UserSession(
            token: sessionId,
            user: LumoUser(
              id: userId,
              email: userEmail,
              username: userName ?? 'User',
              fullName: userFullName,
            ),
            isAuthenticated: true,
          );

          debugPrint("✅ Session restored for: $userEmail");
        } catch (e) {
          // Session expired or invalid
          debugPrint("⚠️ Stored session invalid: $e");
          await _clearSession();
        }
      }
    } catch (e) {
      debugPrint("⚠️ Session restore failed: $e");
    }
  }

  @override
  Future<UserSession> login(String email, String password) async {
    try {
      debugPrint("🔐 Attempting login: $email");

      // Try to create email session with Appwrite
      final session = await _appwriteService.account.createEmailPasswordSession(
        email: email,
        password: password,
      );

      // Get user details
      final user = await _appwriteService.account.get();

      _currentSession = UserSession(
        token: session.$id,
        user: LumoUser(
          id: user.$id,
          email: user.email,
          username: user
              .name, // In Appwrite 'name' is often used for full name or username
          fullName: user.name,
        ),
        isAuthenticated: true,
      );

      // Save session securely
      await _saveSession();

      debugPrint("✅ Login successful: ${user.email}");
      return _currentSession;
    } on AppwriteException catch (e) {
      debugPrint("❌ Login failed: ${e.message}");

      if (e.code == 401) {
        throw Exception("Invalid email or password");
      } else if (e.code == 429) {
        throw Exception("Too many login attempts. Please try again later.");
      }

      throw Exception("Login failed: ${e.message}");
    } catch (e) {
      debugPrint("❌ Login error: $e");
      throw Exception("Login failed: $e");
    }
  }

  @override
  Future<UserSession> register({
    required String email,
    required String password,
    required String username,
    String? fullName,
  }) async {
    try {
      debugPrint("📝 Attempting registration: $email");

      // Create account with Appwrite
      final user = await _appwriteService.account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: fullName ?? username,
      );

      debugPrint("✅ Account created: ${user.email}");

      // Auto-login after registration
      return await login(email, password);
    } on AppwriteException catch (e) {
      debugPrint("❌ Registration failed: ${e.message}");

      if (e.code == 409) {
        throw Exception("Email already registered");
      } else if (e.code == 400) {
        throw Exception("Invalid email or password format");
      }

      throw Exception("Registration failed: ${e.message}");
    } catch (e) {
      debugPrint("❌ Registration error: $e");
      throw Exception("Registration failed: $e");
    }
  }

  @override
  Future<void> logout() async {
    try {
      debugPrint("🚪 Logging out...");

      // Delete Appwrite session
      try {
        await _appwriteService.account.deleteSession(sessionId: 'current');
      } catch (e) {
        debugPrint("⚠️ Server logout failed: $e");
      }

      // Clear local session
      await _clearSession();

      _currentSession = UserSession.empty();
      debugPrint("✅ Logout successful");
    } catch (e) {
      debugPrint("⚠️ Logout error: $e");
      // Clear local session anyway
      await _clearSession();
      _currentSession = UserSession.empty();
    }
  }

  @override
  Future<UserSession> getCurrentSession() async {
    return _currentSession;
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      debugPrint("🔄 Password reset requested for: $email");

      await _appwriteService.account.createRecovery(
        email: email,
        url: 'https://lumo.app/auth/reset',
      );

      debugPrint("✅ Password reset email sent to: $email");
    } on AppwriteException catch (e) {
      debugPrint("❌ Password reset failed: ${e.message}");
      throw Exception('Password reset failed: ${e.message}');
    } catch (e) {
      debugPrint("❌ Unexpected error during password reset: $e");
      throw Exception('Password reset failed');
    }
  }

  @override
  Future<bool> updateProfile({
    String? username,
    String? fullName,
    String? bio,
  }) async {
    try {
      debugPrint("👤 Updating profile...");

      if (fullName != null || username != null) {
        await _appwriteService.account.updateName(
          name: fullName ?? username ?? '',
        );
      }

      // Prefs can be used for bio
      if (bio != null) {
        final prefs = await _appwriteService.account.getPrefs();
        final newData = Map<String, dynamic>.from(prefs.data);
        newData['bio'] = bio;
        await _appwriteService.account.updatePrefs(prefs: newData);
      }

      // Update local state
      if (_currentSession.user != null) {
        final u = _currentSession.user!;
        _currentSession = UserSession(
          token: _currentSession.token,
          user: LumoUser(
            id: u.id,
            email: u.email,
            username: username ?? u.username,
            fullName: fullName ?? u.fullName,
            bio: bio ?? u.bio,
          ),
          isAuthenticated: true,
        );
        await _saveSession();
      }

      debugPrint("✅ Profile updated successfully");
      return true;
    } catch (e) {
      debugPrint("❌ Profile update failed: $e");
      return false;
    }
  }

  /// Save session to secure storage
  Future<void> _saveSession() async {
    if (_currentSession.isAuthenticated && _currentSession.user != null) {
      await _secureStorage.write(
        key: 'lumo_session_id',
        value: _currentSession.token,
      );
      await _secureStorage.write(
        key: 'lumo_user_id',
        value: _currentSession.user!.id,
      );
      await _secureStorage.write(
        key: 'lumo_user_email',
        value: _currentSession.user!.email,
      );
      await _secureStorage.write(
        key: 'lumo_user_name',
        value: _currentSession.user!.username,
      );
      if (_currentSession.user!.fullName != null) {
        await _secureStorage.write(
          key: 'lumo_user_fullname',
          value: _currentSession.user!.fullName,
        );
      }
      debugPrint("💾 Session saved securely");
    }
  }

  /// Clear session from secure storage
  Future<void> _clearSession() async {
    await _secureStorage.delete(key: 'lumo_session_id');
    await _secureStorage.delete(key: 'lumo_user_id');
    await _secureStorage.delete(key: 'lumo_user_email');
    await _secureStorage.delete(key: 'lumo_user_name');
    await _secureStorage.delete(key: 'lumo_user_fullname');
    debugPrint("🗑️ Session cleared");
  }

  /// Check if user has valid session
  bool get hasValidSession => _currentSession.isAuthenticated;
}
