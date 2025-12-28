import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../services/impl/auth_service_impl.dart';
import 'package:logger/logger.dart';

/// Authentication states
enum AuthState { authenticated, unauthenticated, loading }

/// Authentication State Provider
///
/// Manages authentication state and provides methods for:
/// - Login/Logout
/// - Registration
/// - User profile management
class AuthProvider with ChangeNotifier {
  final LumoAuthService _authService = LumoAuthService();
  final Logger _logger = Logger();

  UserSession _currentSession = UserSession.empty();
  bool _isLoading = false;
  String? _error;

  // Getters
  UserSession get session => _currentSession;
  LumoUser? get currentUser => _currentSession.user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentSession.isAuthenticated;

  /// Initialize auth state
  Future<void> initialize() async {
    _setLoading(true);
    try {
      _logger.i('Initializing AuthProvider...');
      await _authService.initialize();
      _currentSession = await _authService.getCurrentSession();

      if (_currentSession.isAuthenticated) {
        _logger.i('✅ User authenticated: ${_currentSession.user?.email}');
      } else {
        _logger.w('⚠️ No user session found.');
      }
    } catch (e) {
      _logger.e('Auth initialization failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Register new user
  Future<bool> register({
    required String email,
    required String password,
    required String username,
    String? fullName,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _logger.i('Attempting registration: $email');
      _currentSession = await _authService.register(
        email: email,
        password: password,
        username: username,
        fullName: fullName,
      );
      _logger.i('✅ Registration successful');
      return true;
    } catch (e) {
      _logger.e('Registration failed: $e');
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Login with email and password
  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _clearError();

    try {
      _logger.i('Attempting login: $email');
      _currentSession = await _authService.login(email, password);
      _logger.i('✅ Login successful');
      return true;
    } catch (e) {
      _logger.e('Login failed: $e');
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _currentSession = UserSession.empty();
      _logger.i('✅ Logout successful');
    } catch (e) {
      _logger.e('Logout failed: $e');
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Update profile
  Future<bool> updateProfile({
    String? username,
    String? fullName,
    String? bio,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _logger.i('Updating profile for: ${currentUser?.email}');
      final success = await _authService.updateProfile(
        username: username,
        fullName: fullName,
        bio: bio,
      );

      if (success) {
        _currentSession = await _authService.getCurrentSession();
        _logger.i('✅ Profile updated');
      }
      return success;
    } catch (e) {
      _logger.e('Profile update failed: $e');
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.resetPassword(email);
      _logger.i('✅ Password recovery email sent');
    } catch (e) {
      _logger.e('Password recovery failed: $e');
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String value) {
    _error = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}
