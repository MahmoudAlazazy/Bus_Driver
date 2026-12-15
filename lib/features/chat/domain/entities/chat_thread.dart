/// A conversation between the driver and one passenger.
class ChatThread {
  const ChatThread({
    required this.id,
    required this.otherName,
    required this.unread,
    this.lastMessage,
    this.lastMessageAt,
  });

  final String id;
  final String otherName;
  final int unread;
  final String? lastMessage;
  final DateTime? lastMessageAt;
}

/// One message inside a thread.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.body,
    required this.mine,
    this.sentAt,
  });

  final String id;
  final String body;
  final bool mine;
  final DateTime? sentAt;
}
