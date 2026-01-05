class UserModel {
  final String id;
  final String name;
  final String username;
  final String email;
  final String bio;
  final String avatarUrl;
  final String coverUrl;
  final DateTime joinDate;
  final int followersCount;
  final int followingCount;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.bio = '',
    this.avatarUrl = 'https://i.pravatar.cc/150?img=12',
    this.coverUrl = 'https://images.unsplash.com/photo-1579546929518-9e396f3cc809',
    required this.joinDate,
    this.followersCount = 0,
    this.followingCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'coverUrl': coverUrl,
      'joinDate': joinDate.toIso8601String(),
      'followersCount': followersCount,
      'followingCount': followingCount,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      username: json['username'],
      email: json['email'],
      bio: json['bio'] ?? '',
      avatarUrl: json['avatarUrl'] ?? 'https://i.pravatar.cc/150?img=12',
      coverUrl: json['coverUrl'] ?? 'https://images.unsplash.com/photo-1579546929518-9e396f3cc809',
      joinDate: DateTime.parse(json['joinDate']),
      followersCount: json['followersCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,
    );
  }
}