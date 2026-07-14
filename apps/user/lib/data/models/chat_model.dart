class Chat {
  final String id;
  final String participantName;
  final String participantImageUrl;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isOnline;

  Chat({
    required this.id,
    required this.participantName,
    required this.participantImageUrl,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.isOnline = false,
  });
}
