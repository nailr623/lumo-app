import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Infrastructure Configuration
/// Centralized configuration for all backend services
class InfrastructureConfig {
  static final InfrastructureConfig _instance =
      InfrastructureConfig._internal();
  factory InfrastructureConfig() => _instance;
  InfrastructureConfig._internal();

  // ============================================
  // APPWRITE CONFIGURATION (DATABASE)
  // ============================================

  /// Appwrite Cloud endpoint - Frankfurt region
  static String get appwriteEndpoint {
    return dotenv.env['APPWRITE_ENDPOINT'] ??
        'https://fra.cloud.appwrite.io/v1';
  }

  /// Appwrite Project ID
  static String get appwriteProjectId {
    return dotenv.env['APPWRITE_PROJECT_ID'] ?? '694a848e000ed6671554';
  }

  /// Appwrite Database ID
  static String get appwriteDatabaseId {
    return dotenv.env['APPWRITE_DATABASE_ID'] ?? 'lumo_db';
  }

  // ============================================
  // SIGNALING SERVER CONFIGURATION (VIDEO CHAT)
  // ============================================

  /// Get signaling server URL based on environment
  static String get signalingServerUrl {
    // Check for custom URL in environment
    final customUrl = dotenv.env['SIGNALING_SERVER_URL'];
    if (customUrl != null && customUrl.isNotEmpty) {
      return customUrl;
    }

    // For production, use a deployed server
    // Options:
    // 1. Railway: wss://your-app.up.railway.app
    // 2. Render: wss://your-app.onrender.com
    // 3. Self-hosted: wss://your-server.com

    if (kReleaseMode) {
      // Production - Use Render free tier (recommended)
      return 'wss://lumo-signaling.onrender.com';
    } else {
      // Development - Local server
      return 'ws://localhost:8080';
    }
  }

  // ============================================
  // WEBRTC / TURN CONFIGURATION
  // ============================================

  /// Get ICE servers (STUN/TURN) for WebRTC
  /// IMPORTANT: TURN servers are needed for NAT traversal
  static List<Map<String, dynamic>> get iceServers {
    return [
      // ============================================
      // FREE PUBLIC STUN SERVERS
      // ============================================
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
      {'urls': 'stun:stun2.l.google.com:19302'},
      {'urls': 'stun:stun3.l.google.com:19302'},
      {'urls': 'stun:stun4.l.google.com:19302'},

      // OpenRelay STUN
      {'urls': 'stun:openrelay.metered.ca:80'},

      // ============================================
      // FREE TURN SERVERS (OpenRelay - Metered.ca)
      // These are public test servers - works for development
      // For production, register at metered.ca for your own credentials
      // ============================================
      {
        'urls': 'turn:openrelay.metered.ca:80',
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
      },
      {
        'urls': 'turn:openrelay.metered.ca:443',
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
      },
      {
        'urls': 'turn:openrelay.metered.ca:443?transport=tcp',
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
      },

      // ============================================
      // CUSTOM TURN SERVER (if configured)
      // ============================================
      if (dotenv.env['TURN_SERVER_URL'] != null)
        {
          'urls': dotenv.env['TURN_SERVER_URL']!,
          'username': dotenv.env['TURN_USERNAME'] ?? '',
          'credential': dotenv.env['TURN_CREDENTIAL'] ?? '',
        },
    ];
  }

  // ============================================
  // AI CONFIGURATION
  // ============================================

  /// Groq API Key (Free AI inference)
  static String get groqApiKey {
    return dotenv.env['GROQ_API_KEY'] ?? '';
  }

  /// Google AI Studio API Key
  static String get googleAiKey {
    return dotenv.env['GOOGLE_AI_KEY'] ?? '';
  }

  // ============================================
  // STATUS CHECK
  // ============================================

  /// Check if all required configurations are present
  static Map<String, bool> checkConfiguration() {
    return {
      'appwrite_configured':
          appwriteProjectId.isNotEmpty &&
          appwriteProjectId != 'your_project_id_here',
      'signaling_configured': signalingServerUrl.isNotEmpty,
      'turn_configured': iceServers.length > 5, // Has TURN servers
      'ai_configured': groqApiKey.isNotEmpty || googleAiKey.isNotEmpty,
    };
  }

  /// Print configuration status (debug only)
  static void printStatus() {
    if (kDebugMode) {
      debugPrint('=====================================');
      debugPrint('🔧 INFRASTRUCTURE CONFIGURATION');
      debugPrint('=====================================');
      debugPrint('📦 Appwrite Endpoint: $appwriteEndpoint');
      debugPrint('📦 Appwrite Project: $appwriteProjectId');
      debugPrint('📹 Signaling Server: $signalingServerUrl');
      debugPrint('🌐 ICE Servers: ${iceServers.length} configured');
      debugPrint(
        '🤖 AI Key configured: ${groqApiKey.isNotEmpty || googleAiKey.isNotEmpty}',
      );
      debugPrint('=====================================');

      final status = checkConfiguration();
      status.forEach((key, value) {
        debugPrint('$key: ${value ? "✅" : "❌"}');
      });
      debugPrint('=====================================');
    }
  }
}
