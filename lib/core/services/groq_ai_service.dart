import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Groq AI Service - Free and Fast AI
/// 14,400 requests/day for free!
class GroqAIService {
  static final GroqAIService _instance = GroqAIService._internal();
  factory GroqAIService() => _instance;
  GroqAIService._internal();

  final String _baseUrl = 'https://api.groq.com/openai/v1';
  String get _apiKey => dotenv.env['GROQ_API_KEY'] ?? '';

  /// Available models (all free!)
  static const String llama3_8b = 'llama3-8b-8192';
  static const String llama3_70b = 'llama3-70b-8192';
  static const String mixtral_8x7b = 'mixtral-8x7b-32768';
  static const String gemma_7b = 'gemma-7b-it';

  /// Generate text (non-streaming)
  Future<String> generateText(
    String prompt, {
    String model = llama3_8b,
    int maxTokens = 1024,
    double temperature = 0.7,
  }) async {
    if (_apiKey.isEmpty) {
      throw Exception('GROQ_API_KEY not found in .env file');
    }

    try {
      debugPrint('🤖 Groq AI: Generating text with $model');

      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': model,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'max_tokens': maxTokens,
          'temperature': temperature,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final content = data['choices'][0]['message']['content'] as String;
        
        debugPrint('✅ Groq AI: Response received (${content.length} chars)');
        return content;
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Try again in a minute.');
      } else {
        throw Exception('AI request failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('❌ Groq AI error: $e');
      rethrow;
    }
  }

  /// Generate text (streaming) - Real-time responses
  Stream<String> generateTextStream(
    String prompt, {
    String model = llama3_8b,
    int maxTokens = 1024,
    double temperature = 0.7,
  }) async* {
    if (_apiKey.isEmpty) {
      yield 'Error: GROQ_API_KEY not found in .env file';
      return;
    }

    try {
      debugPrint('🤖 Groq AI: Starting stream with $model');

      final request = http.Request(
        'POST',
        Uri.parse('$_baseUrl/chat/completions'),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      });

      request.body = jsonEncode({
        'model': model,
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
        'max_tokens': maxTokens,
        'temperature': temperature,
        'stream': true,
      });

      final streamedResponse = await request.send();

      if (streamedResponse.statusCode == 200) {
        await for (final chunk in streamedResponse.stream.transform(utf8.decoder)) {
          // Parse SSE (Server-Sent Events) format
          final lines = chunk.split('\n');
          
          for (final line in lines) {
            if (line.startsWith('data: ')) {
              final data = line.substring(6).trim();
              
              if (data == '[DONE]') {
                debugPrint('✅ Groq AI: Stream completed');
                break;
              }

              try {
                final json = jsonDecode(data) as Map<String, dynamic>;
                final delta = json['choices'][0]['delta'] as Map<String, dynamic>;
                
                if (delta.containsKey('content')) {
                  final content = delta['content'] as String;
                  yield content;
                }
              } catch (e) {
                // Skip malformed JSON
                continue;
              }
            }
          }
        }
      } else if (streamedResponse.statusCode == 429) {
        yield 'Error: Rate limit exceeded. Try again in a minute.';
      } else {
        yield 'Error: AI request failed (${streamedResponse.statusCode})';
      }
    } catch (e) {
      debugPrint('❌ Groq AI stream error: $e');
      yield 'Error: $e';
    }
  }

  /// Chat completion with conversation history
  Future<String> chat(
    List<Map<String, String>> messages, {
    String model = llama3_8b,
    int maxTokens = 1024,
    double temperature = 0.7,
  }) async {
    if (_apiKey.isEmpty) {
      throw Exception('GROQ_API_KEY not found in .env file');
    }

    try {
      debugPrint('🤖 Groq AI: Chat with ${messages.length} messages');

      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': model,
          'messages': messages,
          'max_tokens': maxTokens,
          'temperature': temperature,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final content = data['choices'][0]['message']['content'] as String;
        
        debugPrint('✅ Groq AI: Chat response received');
        return content;
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Try again in a minute.');
      } else {
        throw Exception('Chat request failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Groq AI chat error: $e');
      rethrow;
    }
  }

  /// Check if API key is configured
  bool get isConfigured => _apiKey.isNotEmpty;

  /// Get usage info (approximate)
  String getUsageInfo() {
    return '''
Groq AI - Free Tier:
• 14,400 requests/day
• Unlimited tokens (fair use)
• Models: Llama 3, Mixtral, Gemma
• Speed: Ultra-fast (LPU inference)
''';
  }
}
