import 'package:flutter/foundation.dart';
import 'prompts/lumo_vision_prompts.dart';

enum LumoEngineType {
  sdxl, // High Quality Images
  waifu, // Anime
  openJourney, // Artistic
  svd, // Video Standard
  videoCrafter, // Video Advanced
}

class LumoModelOrchestrator {
  static final LumoModelOrchestrator _instance =
      LumoModelOrchestrator._internal();
  factory LumoModelOrchestrator() => _instance;
  LumoModelOrchestrator._internal();

  /// Decides which underlying open-source model fits the user's request best.
  LumoEngineType routeRequest(String prompt, bool isVideo) {
    prompt = prompt.toLowerCase();

    if (isVideo) {
      if (prompt.contains("complex") ||
          prompt.contains("movie") ||
          prompt.contains("action")) {
        return LumoEngineType.videoCrafter;
      }
      return LumoEngineType.svd;
    }

    if (prompt.contains("anime") ||
        prompt.contains("manga") ||
        prompt.contains("illustration")) {
      return LumoEngineType.waifu;
    }

    if (prompt.contains("art") ||
        prompt.contains("painting") ||
        prompt.contains("style")) {
      return LumoEngineType.openJourney;
    }

    return LumoEngineType.sdxl;
  }

  /// The Core "Lumo Vision" Generation Pipeline
  Future<String> generateLumoVisual(
    String userPrompt, {
    required bool isVideo,
  }) async {
    // 1. Enhance the prompt using Lumo's "System Brain"
    // In a real app, this might make a call to a local LLM (TinyLlama) to rewrite the prompt.
    // Here we use the static enhancer.
    String masterPrompt = LumoVisionPrompts.enhancePrompt(
      userPrompt,
      isVideo: isVideo,
    );

    debugPrint("🧠 LUMO VISION BRAIN: Enhanced Prompt -> '$masterPrompt'");

    // 2. Select the best sub-engine
    LumoEngineType engine = routeRequest(userPrompt, isVideo);
    debugPrint("⚙️ Routing to Engine: ${engine.name.toUpperCase()}");

    // 3. Simulate generation latency (Sora/Veo level computation)
    await Future<void>.delayed(const Duration(seconds: 4));

    // 4. Return result (Mock path since we don't have the 10GB+ models running locally yet)
    if (isVideo) {
      return "assets/videos/generated_sim.mp4";
    } else {
      return "assets/images/generated_placeholder.png";
    }
  }
}
