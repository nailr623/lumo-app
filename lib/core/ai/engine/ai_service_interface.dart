/// Standard interface for all AI generation services
enum AIModelCapability {
  textToImage,
  textToVideo,
  imageToImage,
  videoToVideo,
  inpainting,
  animation,
}

enum GenerationType { image, video }

abstract class LumoAIServiceInterface {
  String get serviceId;
  String get displayName;
  List<AIModelCapability> get capabilities;
  bool get isOfflineCapable;

  Future<void> initialize();
  Future<String> generate(String prompt, Map<String, dynamic> config);
  Future<bool> validatePrompt(String prompt);
  Future<void> dispose();
}

class AIGenerationConfig {
  final int width;
  final int height;
  final int steps;
  final double guidanceScale;
  final int seed;
  final String? negativePrompt;

  const AIGenerationConfig({
    this.width = 512,
    this.height = 512,
    this.steps = 30,
    this.guidanceScale = 7.5,
    this.seed = -1,
    this.negativePrompt,
  });

  Map<String, dynamic> toMap() => {
    'width': width,
    'height': height,
    'steps': steps,
    'cfg_scale': guidanceScale,
    'seed': seed,
    'negative_prompt': negativePrompt,
  };
}
