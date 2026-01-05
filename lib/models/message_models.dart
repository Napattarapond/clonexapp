class MessageModel {
  final String id;
  final String senderName;
  final String senderAvatar;
  final String text;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.senderName,
    required this.senderAvatar,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderName': senderName,
        'senderAvatar': senderAvatar,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id'],
        senderName: json['senderName'],
        senderAvatar: json['senderAvatar'],
        text: json['text'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class ConversationModel {
  final String id;
  final String name;
  final String avatarUrl;
  final bool isOnline;
  final List<MessageModel> messages;

  ConversationModel({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.isOnline,
    required this.messages,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatarUrl': avatarUrl,
        'isOnline': isOnline,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ConversationModel.fromJson(Map<String, dynamic> json) => ConversationModel(
        id: json['id'],
        name: json['name'],
        avatarUrl: json['avatarUrl'],
        isOnline: json['isOnline'] ?? false,
        messages: (json['messages'] as List).map((m) => MessageModel.fromJson(m)).toList(),
      );

  MessageModel? get lastMessage => messages.isNotEmpty ? messages.last : null;
}


