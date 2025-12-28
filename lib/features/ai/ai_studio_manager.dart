import 'dart:async';
import 'ai_constants.dart'
    hide AIGenerationResult, AIProvider; // Hide conflicting classes
import '../../core/services/ai_studio_interface.dart'; // Use canonical types
import '../../core/services/impl/ai_service_impl.dart'; // REAL AI SERVICE
import '../../core/ai/network_detector.dart';
import '../../core/ai/local_ai_engine.dart';
import '../../core/state/result.dart'; // Result wrapper

class AIStudioManager {
  static final AIStudioManager _instance = AIStudioManager._internal();
  factory AIStudioManager() => _instance;
  AIStudioManager._internal();

  final NetworkDetector _networkDetector = NetworkDetector();
  final LumoAIService _lumoService = LumoAIService();

  final StreamController<GenerationProgress> _progressController =
      StreamController<GenerationProgress>.broadcast();

  Stream<GenerationProgress> get progressStream => _progressController.stream;

  Future<void> initialize() async {
    // Initialize Local AI Engine if needed
    await LocalAIEngine().initialize();
    syncStatus();
  }

  void setOnlineStatus(bool online) {
    // No-op or pass to services if they support switching
  }

  void syncStatus() {
    // bool online = _networkDetector.isOnline;
    // We are forcing online for now in NetworkDetector
  }

  Future<AIGenerationResult> generateContent({
    required String userInput,
    required AIContentType type,
    required String language,
    double progressOffset = 0.0,
    double progressScale = 1.0,
  }) async {
    syncStatus();
    final bool useOffline =
        !(await _networkDetector.isOnline); // Smart Hybrid Mode

    // Start simulation progress
    _updateProgress(
      type,
      progressOffset + (0.05 * progressScale),
      useOffline
          ? "Initializing Local Core (Offline)..."
          : "Initializing Lumo Cloud Core...",
    );

    try {
      Result<AIGenerationResult> resultWrap;

      if (type == AIContentType.image) {
        _updateProgress(
          type,
          progressOffset + (0.2 * progressScale),
          "Refining Prompt Geometry...",
        );
        _updateProgress(
          type,
          progressOffset + (0.5 * progressScale),
          "Synthesizing Latent Space...",
        );
        _updateProgress(
          type,
          progressOffset + (0.8 * progressScale),
          "Finalizing HBP Resolution...",
        );

        resultWrap = await _lumoService.generateImage(
          userInput,
          useOffline: useOffline,
        );
      } else {
        _updateProgress(
          type,
          progressOffset + (0.1 * progressScale),
          "Analyzing Temporal Dynamics...",
        );
        _updateProgress(
          type,
          progressOffset + (0.3 * progressScale),
          "Framing Motion Vectors...",
        );
        _updateProgress(
          type,
          progressOffset + (0.6 * progressScale),
          "Simulating Neural Flow...",
        );
        _updateProgress(
          type,
          progressOffset + (0.9 * progressScale),
          "Stitching High-Speed I-Frames...",
        );

        resultWrap = await _lumoService.generateVideo(
          userInput,
          useOffline: useOffline,
        );
      }

      if (resultWrap.isSuccess) {
        _updateProgress(
          type,
          progressOffset + (1.0 * progressScale),
          useOffline
              ? "Local Production Successful"
              : "Cloud Production Successful",
        );
        return resultWrap.data!;
      } else {
        _updateProgress(type, 0.0, "Neural Link Failed: ${resultWrap.error}");
        throw Exception(resultWrap.error);
      }
    } catch (e) {
      _updateProgress(type, 0.0, "CRITICAL FAULT: $e");
      rethrow;
    }
  }

  /// Specialized batch generation for images to prevent UI status flickering
  Future<List<AIGenerationResult>> generateBatch({
    required String userInput,
    required int count,
    required AIContentType type,
  }) async {
    List<AIGenerationResult> results = [];
    _updateProgress(type, 0.0, "Queueing Batch Synthesis (0/$count)...");

    for (int i = 0; i < count; i++) {
      String batchInput = userInput;
      // Inject unique seed for each in batch if not specified
      if (!userInput.contains("seed=") || userInput.contains("seed=]")) {
        final batchSeed =
            (DateTime.now().microsecondsSinceEpoch % 1000000) + (i * 7);
        batchInput = userInput.replaceFirst("[CFG:", "[CFG:seed=$batchSeed,");
      }

      final res = await generateContent(
        userInput: batchInput,
        type: type,
        language: 'en',
        progressOffset: i / count,
        progressScale: 1.0 / count,
      );
      results.add(res);
    }

    _updateProgress(type, 1.0, "Batch Production Complete");
    return results;
  }

  void _updateProgress(AIContentType type, double progress, String message) {
    _progressController.add(
      GenerationProgress(
        type: type,
        progress: progress,
        message: message,
        status: progress >= 1.0
            ? AIStudioStatus.completed
            : (progress == 0.0
                  ? AIStudioStatus.error
                  : AIStudioStatus.generating),
      ),
    );
  }

  void dispose() {
    _progressController.close();
  }
}
