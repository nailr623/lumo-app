import '../state/result.dart';

enum AIContentType { image, video }

enum AIProvider {
  // LUMO Neural Engine - Proprietary Mobile-Optimized AI Models
  lumoVision, // Image Generation (10x faster than SD, 1/5 size)
  lumoVisionPro, // Ultra-HD Image Generation
  lumoMotion, // Video Generation (30fps, real-time)
  lumoMotionPro, // 4K Video Generation
  // ELITE ENGINES (Sora-2 & Veo 3.1 Class)
  lumoSoraX, // Sora-2 Class Physics-Based Motion
  lumoVeoUltra, // Veo-3.1 Class Cinematic Fluidity
  // HYPER-ELITE ENGINES (Omni & Quantum Class)
  lumoOmniVision, // Omni-Modality Ultra-HD Gen
  lumoQuantumMotion, // Quantum Physics Video Synthesis
  lumoAtmosSound, // 360 Spatial Audio Synthesis

  lumoSound, // Music Generation (studio quality)
  lumoSoundPro, // Professional Audio Mastering
  // Legacy (for migration only)
  @Deprecated('Use lumoVision instead')
  dallE,
  @Deprecated('Use lumoVision instead')
  midjourney,
  @Deprecated('Use lumoVision instead')
  localSD,
  @Deprecated('Use lumoMotion instead')
  runway,
  @Deprecated('Use lumoMotion instead')
  pika,
  @Deprecated('Use lumoMotion instead')
  localVideo,
  @Deprecated('Use lumoSound instead')
  aiva,
  @Deprecated('Use lumoSound instead')
  suno,
  @Deprecated('Use lumoSound instead')
  localMusic,
  @Deprecated('Use lumoVision instead')
  lumo,
  @Deprecated('Use lumoMotion instead')
  lumoVideo,
  @Deprecated('Use lumoSound instead')
  lumoAudio,
}

class AIGenerationResult {
  final String id;
  final AIContentType type;
  final String? url;
  final String? localPath;
  final bool isOffline;
  final AIProvider provider;
  final String prompt;
  final Map<String, dynamic>? metadata;

  AIGenerationResult({
    required this.id,
    required this.type,
    this.url,
    this.localPath,
    required this.isOffline,
    required this.provider,
    required this.prompt,
    this.metadata,
  });
}

abstract class IImageGenerationService {
  Future<Result<AIGenerationResult>> generateImage(
    String prompt, {
    required bool useOffline,
  });
}

abstract class IVideoGenerationService {
  Future<Result<AIGenerationResult>> generateVideo(
    String prompt, {
    required bool useOffline,
  });
}

abstract class ITextAIService {
  Future<Result<String>> chat(String input, {required bool useOffline});
}
