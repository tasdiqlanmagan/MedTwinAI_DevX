// Loyiha DevX jamoasi tomonidan tuzildi!!!
enum MessageSender { user, ai }

class ChatMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime createdAt;
  final bool isTyping;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.createdAt,
    this.isTyping = false,
  });

  bool get isUser => sender == MessageSender.user;
  bool get isAi => sender == MessageSender.ai;

  ChatMessage copyWith({
    String? id,
    String? text,
    MessageSender? sender,
    DateTime? createdAt,
    bool? isTyping,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      sender: sender ?? this.sender,
      createdAt: createdAt ?? this.createdAt,
      isTyping: isTyping ?? this.isTyping,
    );
  }

  factory ChatMessage.userMessage({required String text}) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      sender: MessageSender.user,
      createdAt: DateTime.now(),
    );
  }

  factory ChatMessage.aiMessage({required String text}) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      sender: MessageSender.ai,
      createdAt: DateTime.now(),
    );
  }

  factory ChatMessage.aiTyping() {
    return ChatMessage(
      id: 'typing',
      text: '',
      sender: MessageSender.ai,
      createdAt: DateTime.now(),
      isTyping: true,
    );
  }
}
