import 'package:flutter/foundation.dart';

/// Security configuration and best practices
class SecurityConfig {
  // Prevent instantiation
  SecurityConfig._();

  /// API Key obfuscation - DO NOT store real keys in code
  /// Use environment variables or secure backend
  static const bool useSecureKeyStorage = true;

  /// HTTPS Certificate Pinning (for production)
  static const bool enableCertificatePinning = kReleaseMode;

  /// Rate limiting configuration
  static const int maxLoginAttemptsPerHour = 5;
  static const int maxApiCallsPerMinute = 60;

  /// Session configuration
  static const Duration sessionTimeout = Duration(hours: 24);
  static const Duration refreshTokenLifetime = Duration(days: 30);

  /// Content security
  static const int maxMessageLength = 5000;
  static const int maxFileSize = 10 * 1024 * 1024; // 10 MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
  static const List<String> allowedVideoTypes = ['mp4', 'mov', 'avi'];

  /// Input validation patterns
  static final RegExp emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp usernamePattern = RegExp(
    r'^[a-zA-Z0-9_]{3,20}$',
  );

  /// Password requirements
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static final RegExp passwordPattern = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$',
  );

  /// XSS Prevention
  static String sanitizeInput(String input) {
    return input
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('/', '&#x2F;');
  }

  /// Validate email
  static bool isValidEmail(String email) {
    return emailPattern.hasMatch(email);
  }

  /// Validate username
  static bool isValidUsername(String username) {
    return usernamePattern.hasMatch(username);
  }

  /// Validate password strength
  static bool isStrongPassword(String password) {
    if (password.length < minPasswordLength) return false;
    if (password.length > maxPasswordLength) return false;
    return passwordPattern.hasMatch(password);
  }

  /// Get password strength message
  static String getPasswordStrengthMessage(String password) {
    if (password.isEmpty) return 'Password is required';
    if (password.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    if (!password.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain lowercase letters';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain uppercase letters';
    }
    if (!password.contains(RegExp(r'\d'))) {
      return 'Password must contain numbers';
    }
    return 'Strong password';
  }

  /// Check if file type is allowed
  static bool isAllowedFileType(String filename, {bool isImage = true}) {
    final extension = filename.split('.').last.toLowerCase();
    if (isImage) {
      return allowedImageTypes.contains(extension);
    } else {
      return allowedVideoTypes.contains(extension);
    }
  }

  /// Validate file size
  static bool isValidFileSize(int bytes) {
    return bytes <= maxFileSize;
  }
}
