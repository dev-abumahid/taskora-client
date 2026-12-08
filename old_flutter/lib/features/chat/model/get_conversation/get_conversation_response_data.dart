import 'package:service_marketplace_au_frontend/features/chat/model/post_conversation/post_conversation_response.dart';

class GetConversationResponseData {
  final List<ConversationItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetConversationResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetConversationResponseData.fromJson(Map<String, dynamic> json) =>
      GetConversationResponseData(
        items: (json['items'] as List)
            .map((x) => ConversationItem.fromJson(x as Map<String, dynamic>))
            .toList(),
        total: json['total'] as int,
        page: json['page'] as int,
        limit: json['limit'] as int,
        totalPages: json['totalPages'] as int,
      );

  GetConversationResponseData copyWith({
    List<ConversationItem>? items,
    int? total,
    int? page,
    int? limit,
    int? totalPages,
  }) {
    return GetConversationResponseData(
      items: items ?? this.items,
      total: total ?? this.total,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      totalPages: totalPages ?? this.totalPages,
    );
  }
}

class ConversationItem {
  final String id;
  final OtherParticipant otherParticipant;
  final PostMessage lastMessage;
  final int unreadCount;

  const ConversationItem({
    required this.id,
    required this.otherParticipant,
    required this.lastMessage,
    required this.unreadCount,
  });

  ConversationItem copyWith({
    String? id,
    OtherParticipant? otherParticipant,
    PostMessage? lastMessage,
    int? unreadCount,
  }) {
    return ConversationItem(
      id: id ?? this.id,
      otherParticipant: otherParticipant ?? this.otherParticipant,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  factory ConversationItem.fromJson(Map<String, dynamic> json) =>
      ConversationItem(
        id: json['id'] as String,
        otherParticipant: OtherParticipant.fromJson(
          json['otherParticipant'] as Map<String, dynamic>,
        ),
        lastMessage: PostMessage.fromJson(
          json['lastMessage'] as Map<String, dynamic>,
        ),

        unreadCount: json['unreadCount'] as int,
      );
}

class OtherParticipant {
  final String id;
  final String name;
  final String? avatarUrl;
  final String role;

  const OtherParticipant({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.role,
  });

  factory OtherParticipant.fromJson(Map<String, dynamic> json) =>
      OtherParticipant(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarUrl: json['avatarUrl'] as String?,
        role: json['role'] as String,
      );
}
