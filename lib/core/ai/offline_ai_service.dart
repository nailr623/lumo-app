import '../../core/services/ai/local_ai_service.dart';
import '../services/ai_studio_interface.dart';

class OfflineAIService {
  static final OfflineAIService _instance = OfflineAIService._internal();
  factory OfflineAIService() => _instance;
  OfflineAIService._internal();

  Future<String> chat(String input) async {
    final localAI = LocalAIService();

    if (!localAI.isReady) {
      return "System: AI Core not available or not loaded.";
    }

    try {
      // Use the Llama engine via FFI
      return await localAI.generateText(input);
    } catch (e) {
      return "System: Local Inference Error - $e";
    }
  }

  Future<AIGenerationResult> generateImage(String prompt) async {
    // Return a placeholder or pattern-based local image asset if available,
    // or just a description for now.
    await Future<void>.delayed(const Duration(milliseconds: 1000));

    return AIGenerationResult(
      id: "offline_img_${DateTime.now().millisecondsSinceEpoch}",
      type: AIContentType.image,
      isOffline: true,
      provider: AIProvider.lumoOmniVision,
      prompt: prompt,
      // In a real app, this might point to a local asset or generated pattern
      localPath: "assets/images/placeholder_gen.png",
    );
  }
}
