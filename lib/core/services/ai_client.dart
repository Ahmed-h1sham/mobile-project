import 'dart:convert';

import 'package:http/http.dart' as http;

class AiClient {
  AiClient({
    required this.apiKey,
    required this.model,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final String apiKey;
  final String model;
  final http.Client _httpClient;

  bool get isConfigured => apiKey.isNotEmpty;

  Future<String?> generateRecommendation({
    required String prompt,
    required List<String> preferences,
    required String budget,
    required List<String> atmosphereTags,
    required List<String> recentSignals,
  }) async {
    if (!isConfigured) {
      return null;
    }

    final systemPrompt = '''
You are LikeALocal, an in-app travel assistant.
Recommend authentic local places and concise plans.
Stay practical, warm, and specific.
Keep the answer under 120 words.
''';

    final userPrompt = '''
User prompt: $prompt
Preferences: ${preferences.join(', ')}
Budget: $budget
Atmosphere: ${atmosphereTags.join(', ')}
Recent signals: ${recentSignals.join(', ')}
''';

    final response = await _httpClient.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userPrompt},
        ],
        'temperature': 0.8,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      return null;
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = payload['choices'] as List<dynamic>? ?? const [];
    if (choices.isEmpty) {
      return null;
    }

    final first = choices.first as Map<String, dynamic>;
    final message = first['message'] as Map<String, dynamic>? ?? const {};
    final content = message['content'] as String?;
    if (content == null || content.trim().isEmpty) {
      return null;
    }

    return content.trim();
  }
}
