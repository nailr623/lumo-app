import '../../core/services/ai_studio_interface.dart';

// Export canonical types from interface
export '../../core/services/ai_studio_interface.dart';

enum AIStudioStatus { generating, completed, error }

class GenerationProgress {
  final AIContentType type;
  final double progress;
  final String message;
  final AIStudioStatus status;

  GenerationProgress({
    required this.type,
    required this.progress,
    required this.message,
    required this.status,
  });
}
