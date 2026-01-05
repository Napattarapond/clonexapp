class AppNotification {
  final String id;
  final String type; // like, retweet, follow, mention
  final String message;
  final String avatarUrl;
  final DateTime createdAt;
  final String? tweetId; // for like/retweet/mention
  final bool isRead;

  AppNotification({
    required this.id,
    required this.type,
    required this.message,
    required this.avatarUrl,
    required this.createdAt,
    this.tweetId,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      message: message,
      avatarUrl: avatarUrl,
      createdAt: createdAt,
      tweetId: tweetId,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'message': message,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt.toIso8601String(),
      'tweetId': tweetId,
      'isRead': isRead,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      type: json['type'],
      message: json['message'],
      avatarUrl: json['avatarUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      tweetId: json['tweetId'],
      isRead: json['isRead'] ?? false,
    );
  }
}


