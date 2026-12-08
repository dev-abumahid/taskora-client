class ConversationModel {
  final String id;
  final String participantName;
  final String participantAvatar;
  final String lastMessage;
  final String lastMessageTime;
  final bool hasUnread;

  const ConversationModel({
    required this.id,
    required this.participantName,
    required this.participantAvatar,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.hasUnread,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    // The other participant in the conversation
    final other =
        json['otherParticipant'] as Map<String, dynamic>? ??
        json['participant'] as Map<String, dynamic>? ??
        {};

    final lastMsg = json['lastMessage'] as Map<String, dynamic>? ?? {};

    return ConversationModel(
      id: json['id'] as String? ?? '',
      participantName:
          other['fullName'] as String? ??
          other['full_name'] as String? ??
          other['name'] as String? ??
          'User',
      participantAvatar:
          other['avatarUrl'] as String? ?? other['avatar_url'] as String? ?? '',
      lastMessage:
          lastMsg['content'] as String? ?? json['lastMessage'] as String? ?? '',
      lastMessageTime: _formatTime(
        lastMsg['createdAt'] as String? ??
            json['updatedAt'] as String? ??
            json['createdAt'] as String? ??
            '',
      ),
      hasUnread: (json['unreadCount'] as int? ?? 0) > 0,
    );
  }

  static String _formatTime(String raw) {
    final date = DateTime.tryParse(raw);
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes} min ago';
    return 'Just now';
  }
}
