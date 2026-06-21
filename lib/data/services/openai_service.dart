import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/chat_message_model.dart';

class OpenAIService {
  static const _apiKey = dotenv.env['OPENAI_API_KEY']!;
  static const _baseUrl = 'https://api.openai.com/v1/chat/completions';

  Future<String> sendMessage(List<ChatMessage> history) async {
    final messages = <Map<String, String>>[
      {
        'role': 'system',
        'content':
            'Ты — полезный ИИ-помощник для родителей, которые следят за учёбой своих детей. '
            'Отвечай на русском языке, давай практичные и понятные советы.',
      },
      for (final message in history)
        {
          'role':
              message.author == ChatAuthor.user ? 'user' : 'assistant',
          'content': message.text,
        },
    ];

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': 'gpt-4o-mini',
        'messages': messages,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>;
      final message = choices.first['message'] as Map<String, dynamic>;
      return message['content'] as String;
    }

    final errorBody = response.body;
    throw Exception('OpenAI API error ${response.statusCode}: $errorBody');
  }
}
