/// A single message inside an Organizer <-> Service Owner conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.isFromOrganizer,
    required this.body,
    required this.sentAt,
    this.isDemoMessage = true,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final bool isFromOrganizer;
  final String body;
  final DateTime sentAt;
  final bool isDemoMessage;
}

/// Scoped conversation between the logged-in Organizer and a Service Owner.
class ConversationThread {
  const ConversationThread({
    required this.id,
    required this.organizerId,
    required this.businessId,
    required this.businessName,
    required this.ownerName,
    required this.eventName,
    required this.messages,
    this.unreadCount = 0,
  });

  final String id;
  final String organizerId;
  final String businessId;
  final String businessName;
  final String ownerName;
  final String eventName;
  final List<ChatMessage> messages;
  final int unreadCount;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  ConversationThread copyWith({
    List<ChatMessage>? messages,
    int? unreadCount,
  }) {
    return ConversationThread(
      id: id,
      organizerId: organizerId,
      businessId: businessId,
      businessName: businessName,
      ownerName: ownerName,
      eventName: eventName,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
