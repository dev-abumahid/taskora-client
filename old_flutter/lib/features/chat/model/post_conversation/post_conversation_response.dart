class PostConversationResponse {
  final String id;
  final Participant otherParticipant;
  final PostMessage? lastMessage;
  final int unreadCount;

  const PostConversationResponse({
    required this.id,
    required this.otherParticipant,
    this.lastMessage,
    required this.unreadCount,
  });

  factory PostConversationResponse.fromJson(Map<String, dynamic> json) {
    // Unwrap 'data' key if the top-level response map was passed
    final data =
        json.containsKey('data') && json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return PostConversationResponse(
      id: data['id'] as String? ?? '',
      otherParticipant: Participant.fromJson(
        data['otherParticipant'] as Map<String, dynamic>? ?? {},
      ),
      lastMessage: data['lastMessage'] != null
          ? PostMessage.fromJson(data['lastMessage'] as Map<String, dynamic>)
          : null,
      unreadCount: (data['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class Participant {
  final String id;
  final String? name;
  final String? avatarUrl;
  final String? role;

  const Participant({required this.id, this.name, this.avatarUrl, this.role});

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      id: json['id'] as String? ?? '',
      name: json['name'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      role: json['role'] as String?,
    );
  }
}

class PostMessage {
  final String body;
  final DateTime createdAt;
  final bool isFromMe;

  const PostMessage({
    required this.body,
    required this.createdAt,
    required this.isFromMe,
  });

  factory PostMessage.fromJson(Map<String, dynamic> json) {
    return PostMessage(
      body: json['body'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      isFromMe: json['isFromMe'] as bool? ?? false,
    );
  }

  PostMessage copyWith({String? body, DateTime? createdAt, bool? isFromMe}) {
    return PostMessage(
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      isFromMe: isFromMe ?? this.isFromMe,
    );
  }
}
