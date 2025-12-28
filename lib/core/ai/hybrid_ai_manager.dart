import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'network_detector.dart';
import '../../features/ai/ai_studio_manager.dart';
import '../services/ai_studio_interface.dart'; // Canonical Type
import 'offline_ai_service.dart';

/// AI Mode
enum AIMode {
  auto, // Auto-switch between offline/online
  offlineOnly, // Force offline
  onlineOnly, // Force online
}

/// Hybrid AI Manager - Seamlessly switches between offline and online AI
class HybridAIManager {
  static final HybridAIManager _instance = HybridAIManager._internal();
  factory HybridAIManager() => _instance;
  HybridAIManager._internal();

  final _networkDetector = NetworkDetector();
  final _onlineManager = AIStudioManager(); // Our existing manager
  final _offlineService = OfflineAIService();

  AIMode _mode = AIMode.auto;
  bool _isInitialized = false;

  /// Current AI mode
  AIMode get mode => _mode;

  /// Set AI mode
  void setMode(AIMode newMode) {
    if (_mode != newMode) {
      _mode = newMode;
      debugPrint('🤖 AI Mode changed to: ${newMode.name}');
    }
  }

  /// Initialize
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Listen to network changes
    _networkDetector.onConnectivityChanged.listen((isOnline) {
      _handleNetworkChange(isOnline);
    });

    _isInitialized = true;
    debugPrint('🤖 Hybrid AI Manager initialized');
  }

  /// Handle network change
  void _handleNetworkChange(bool isOnline) {
    if (_mode != AIMode.auto) return;

    if (isOnline) {
      debugPrint('🌐 Network online - Upgrading to online AI');
      _onlineManager.setOnlineStatus(true);
    } else {
      debugPrint('📴 Network offline - Switching to offline AI');
      _onlineManager.setOnlineStatus(false);
    }
  }

  /// Chat with AI (auto-switching)
  Future<String> chat(String input, {String language = 'en'}) async {
    if (!_isInitialized) await initialize();

    // Check mode
    if (_mode == AIMode.offlineOnly) {
      return _offlineChat(input, language);
    }

    if (_mode == AIMode.onlineOnly) {
      final isOnline = await _networkDetector.isOnline;
      if (!isOnline) {
        throw Exception('Online mode requires internet connection');
      }
      return _onlineChat(input, language);
    }

    // AUTO mode - try online first, fallback to offline
    final isOnline = await _networkDetector.isOnline;
    if (isOnline) {
      try {
        return await _onlineChat(input, language);
      } catch (e) {
        debugPrint('⚠️ Online chat failed, falling back to offline: $e');
        return _offlineChat(input, language);
      }
    } else {
      return _offlineChat(input, language);
    }
  }

  /// Generate content (auto-switching)
  Future<AIGenerationResult> generate({
    required String prompt,
    required AIContentType type,
    required String language,
  }) async {
    if (!_isInitialized) await initialize();

    // Check mode
    if (_mode == AIMode.offlineOnly) {
      return _offlineGenerate(prompt, type, language);
    }

    if (_mode == AIMode.onlineOnly) {
      final isOnline = await _networkDetector.isOnline;
      if (!isOnline) {
        throw Exception('Online mode requires internet connection');
      }
      return _onlineGenerate(prompt, type, language);
    }

    // AUTO mode
    final isOnline = await _networkDetector.isOnline;
    if (isOnline) {
      try {
        return await _onlineGenerate(prompt, type, language);
      } catch (e) {
        debugPrint('⚠️ Online generation failed, falling back to offline: $e');
        return _offlineGenerate(prompt, type, language);
      }
    } else {
      return _offlineGenerate(prompt, type, language);
    }
  }

  /// Online chat
  Future<String> _onlineChat(String input, String language) async {
    debugPrint('🌐 Using online AI for chat (Pollinations Text)');

    // Use Pollinations Text API (No Key Required)
    // It's a simple GET request for now, or POST.
    try {
      final prompt = Uri.encodeComponent(input);
      // Pollinations text endpoint is simple: GET https://text.pollinations.ai/{prompt}
      // Note: This endpoint is experimental but often works for simple chat.
      // If it fails, we fall back to a local response.

      final url = Uri.parse('https://text.pollinations.ai/$prompt');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return response.body;
      }
    } catch (e) {
      debugPrint('Pollinations Text API failed: $e');
    }

    // Fallback Mock with Personality if API fails
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return "I am Lumo, your neural assistant. My online core is currently recalibrating, but I can still assist you with local tasks.";
  }

  /// Offline chat
  Future<String> _offlineChat(String input, String language) async {
    debugPrint('📴 Using offline AI for chat');
    return _offlineService.chat(input);
  }

  /// Online generation
  Future<AIGenerationResult> _onlineGenerate(
    String prompt,
    AIContentType type,
    String language,
  ) async {
    debugPrint('🌐 Using online AI for generation');
    return _onlineManager.generateContent(
      userInput: prompt,
      type: type,
      language: language,
    );
  }

  /// Offline generation
  Future<AIGenerationResult> _offlineGenerate(
    String prompt,
    AIContentType type,
    String language,
  ) async {
    debugPrint('📴 Using offline AI for generation');

    // Set offline mode
    _onlineManager.setOnlineStatus(false);

    // Generate with offline fallback
    final result = await _onlineManager.generateContent(
      userInput: prompt,
      type: type,
      language: language,
    );

    return result;
  }

  /// Get current status
  Future<Map<String, dynamic>> getStatus() async {
    return {
      'mode': _mode.name,
      'isOnline': await _networkDetector.isOnline,
      'connectionType': await _networkDetector.getConnectionType(),
      'isFastConnection': await _networkDetector.isFastConnection(),
      'initialized': _isInitialized,
    };
  }

  /// Check if feature is available
  Future<bool> isFeatureAvailable(String feature) async {
    // Some features require online
    final onlineOnlyFeatures = ['video_generation', 'professional_music'];

    if (onlineOnlyFeatures.contains(feature)) {
      final isOnline = await _networkDetector.isOnline;
      return isOnline || _mode == AIMode.onlineOnly;
    }

    return true; // Most features work offline
  }

  /// Dispose
  void dispose() {
    _networkDetector.dispose();
    debugPrint('🤖 Hybrid AI Manager disposed');
  }
}
