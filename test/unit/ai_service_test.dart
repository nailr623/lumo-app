import 'package:flutter_test/flutter_test.dart';
import 'package:app/core/services/impl/ai_service_impl.dart';

void main() {
  group('LumoAI Engine Tests', () {
    final aiService = LumoAIService();

    test('Chat response should not be empty', () async {
      final result = await aiService.chat("Hello", useOffline: true);
      expect(result.isSuccess, true);
      expect(result.data, contains("LUMO_OFFLINE_CORE"));
    });

    test('Image generation should handle empty prompt', () async {
      final result = await aiService.generateImage("", useOffline: false);
      expect(result.isSuccess, false);
      expect(result.error, "EMPTY_PROMPT");
    });
  });
}
