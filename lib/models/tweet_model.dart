class TweetModel {
  final String id;
  final String userId;
  final String userName;
  final String username;
  final String userAvatar;
  final bool isVerified;
  final String content;
  final String? imageUrl;
  final DateTime createdAt;
  int likesCount;
  int retweetsCount;
  int repliesCount;
  bool isLiked;
  bool isRetweeted;
  bool isBookmarked;
  List<ReplyModel>? replies;

  TweetModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.username,
    required this.userAvatar,
    this.isVerified = false,
    required this.content,
    this.imageUrl,
    required this.createdAt,
    this.likesCount = 0,
    this.retweetsCount = 0,
    this.repliesCount = 0,
    this.isLiked = false,
    this.isRetweeted = false,
    this.isBookmarked = false,
    this.replies,
  });

  // Getter สำหรับความเข้ากันได้กับโค้ดเดิม
  String get handle => username;
  String get avatarUrl => userAvatar;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'username': username,
      'userAvatar': userAvatar,
      'isVerified': isVerified,
      'content': content,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'likesCount': likesCount,
      'retweetsCount': retweetsCount,
      'repliesCount': repliesCount,
      'isLiked': isLiked,
      'isRetweeted': isRetweeted,
      'isBookmarked': isBookmarked,
      'replies': replies?.map((r) => r.toJson()).toList(),
    };
  }

  factory TweetModel.fromJson(Map<String, dynamic> json) {
    return TweetModel(
      id: json['id'],
      userId: json['userId'],
      userName: json['userName'],
      username: json['username'],
      userAvatar: json['userAvatar'],
      isVerified: json['isVerified'] ?? false,
      content: json['content'],
      imageUrl: json['imageUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      likesCount: json['likesCount'] ?? 0,
      retweetsCount: json['retweetsCount'] ?? 0,
      repliesCount: json['repliesCount'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      isRetweeted: json['isRetweeted'] ?? false,
      isBookmarked: json['isBookmarked'] ?? false,
      replies: json['replies'] != null
          ? (json['replies'] as List)
              .map((r) => ReplyModel.fromJson(r))
              .toList()
          : null,
    );
  }

  TweetModel copyWith({
    int? likesCount,
    int? retweetsCount,
    int? repliesCount,
    bool? isLiked,
    bool? isRetweeted,
    bool? isBookmarked,
    List<ReplyModel>? replies,
  }) {
    return TweetModel(
      id: id,
      userId: userId,
      userName: userName,
      username: username,
      userAvatar: userAvatar,
      isVerified: isVerified,
      content: content,
      imageUrl: imageUrl,
      createdAt: createdAt,
      likesCount: likesCount ?? this.likesCount,
      retweetsCount: retweetsCount ?? this.retweetsCount,
      repliesCount: repliesCount ?? this.repliesCount,
      isLiked: isLiked ?? this.isLiked,
      isRetweeted: isRetweeted ?? this.isRetweeted,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      replies: replies ?? this.replies,
    );
  }
}

class ReplyModel {
  final String username;
  final String handle;
  final String content;
  final String timestamp;
  final String avatarUrl;

  ReplyModel({
    required this.username,
    required this.handle,
    required this.content,
    required this.timestamp,
    required this.avatarUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'handle': handle,
      'content': content,
      'timestamp': timestamp,
      'avatarUrl': avatarUrl,
    };
  }

  factory ReplyModel.fromJson(Map<String, dynamic> json) {
    return ReplyModel(
      username: json['username'],
      handle: json['handle'],
      content: json['content'],
      timestamp: json['timestamp'],
      avatarUrl: json['avatarUrl'],
    );
  }
}