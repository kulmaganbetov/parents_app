import 'package:flutter/foundation.dart';

import '../../data/models/chat_message_model.dart';
import '../../data/services/openai_service.dart';

class AiAssistantProvider extends ChangeNotifier {
  final OpenAIService _service = OpenAIService();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    _error = null;
    _messages.add(ChatMessage(
      text: trimmed,
      author: ChatAuthor.user,
      time: DateTime.now(),
    ));
    _isLoading = true;
    notifyListeners();

    try {
      final reply = await _service.sendMessage(_messages);
      _messages.add(ChatMessage(
        text: reply,
        author: ChatAuthor.assistant,
        time: DateTime.now(),
      ));
    } catch (e) {
      _error = e.toString();
      _messages.add(ChatMessage(
        text: 'Извините, не удалось получить ответ. Попробуйте ещё раз.',
        author: ChatAuthor.assistant,
        time: DateTime.now(),
      ));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
