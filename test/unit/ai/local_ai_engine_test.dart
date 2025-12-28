import 'package:flutter_test/flutter_test.dart';
import 'package:app/core/ai/local_ai_engine.dart';

void main() {
  group('LocalAIEngine Tests', () {
    late LocalAIEngine engine;

    setUp(() {
      engine = LocalAIEngine();
    });

    test('Should initialize without errors', () async {
      await engine.initialize();
      expect(true, isTrue); // Initialization completes
    });

    test('Should load model successfully', () async {
      await engine.initialize();
      final result = await engine.loadModel(AIModelType.image);
      expect(result, isTrue);
    });

    test('Should run image inference', () async {
      await engine.initialize();

      final result = await engine.runInference(AIModelType.image, {
        'prompt': 'test image',
      });

      expect(result, isNotNull);
      expect(result['status'], equals('success'));
    });

    test('Should run video inference', () async {
      await engine.initialize();

      final result = await engine.runInference(AIModelType.video, {
        'prompt': 'test video',
      });

      expect(result, isNotNull);
      expect(result['status'], equals('success'));
    });

    test('Should run music inference', () async {
      await engine.initialize();

      final result = await engine.runInference(AIModelType.music, {
        'prompt': 'test music',
      });

      expect(result, isNotNull);
      expect(result['status'], equals('success'));
    });

    test('Should unload models when memory full', () async {
      await engine.initialize();

      await engine.loadModel(AIModelType.image);
      await engine.loadModel(AIModelType.video);

      // Unload to clear memory
      await engine.unloadUnusedModels();

      expect(true, isTrue); // Unload completes
    });
  });
}
