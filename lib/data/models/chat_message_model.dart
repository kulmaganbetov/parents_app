enum ChatAuthor { user, assistant }

class ChatMessage {
  final String text;
  final ChatAuthor author;
  final DateTime time;

  const ChatMessage({
    required this.text,
    required this.author,
    required this.time,
  });
}
