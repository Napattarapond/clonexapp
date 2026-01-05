import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/tweet_model.dart';
import '../models/notification_model.dart';
import '../models/message_models.dart';

class StorageService {
  static const String _userKey = 'current_user';
  static const String _tweetsKey = 'tweets';
  static const String _usersKey = 'users';
  static const String _notificationsKey = 'notifications';
  static const String _conversationsKey = 'conversations';

  // User Management
  Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      return UserModel.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // Tweet Management
  Future<void> saveTweets(List<TweetModel> tweets) async {
    final prefs = await SharedPreferences.getInstance();
    final tweetsJson = tweets.map((t) => t.toJson()).toList();
    await prefs.setString(_tweetsKey, jsonEncode(tweetsJson));
  }

  Future<List<TweetModel>> getTweets() async {
    final prefs = await SharedPreferences.getInstance();
    final tweetsJson = prefs.getString(_tweetsKey);
    if (tweetsJson != null) {
      final List<dynamic> decoded = jsonDecode(tweetsJson);
      return decoded.map((t) => TweetModel.fromJson(t)).toList();
    }
    return _getDefaultTweets();
  }

  Future<void> addTweet(TweetModel tweet) async {
    final tweets = await getTweets();
    tweets.insert(0, tweet);
    await saveTweets(tweets);
  }

  List<TweetModel> _getDefaultTweets() {
    return [
      TweetModel(
        id: '1',
        userId: 'elon',
        userName: 'Elon Musk',
        username: 'elonmusk',
        userAvatar: 'https://pbs.twimg.com/profile_images/1683325380441128960/yRsRRjGO_400x400.jpg',
        isVerified: true,
        content: 'Making life multiplanetary 🚀',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        likesCount: 125000,
        retweetsCount: 32000,
        repliesCount: 8900,
      ),
      TweetModel(
        id: '2',
        userId: 'openai',
        userName: 'OpenAI',
        username: 'OpenAI',
        userAvatar: 'https://pbs.twimg.com/profile_images/1634058036934500352/b4F1eVpJ_400x400.jpg',
        isVerified: true,
        content: 'Introducing GPT-4 Turbo with improved capabilities and lower costs.',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        likesCount: 450000,
        retweetsCount: 120000,
        repliesCount: 34000,
      ),
      TweetModel(
        id: '3',
        userId: 'nasa',
        userName: 'NASA',
        username: 'NASA',
        userAvatar: 'https://pbs.twimg.com/profile_images/1321163587679784960/0ZxKlEKB_400x400.jpg',
        isVerified: true,
        content: '🌟 New images from James Webb Space Telescope reveal stunning details of distant galaxies!',
        imageUrl: 'https://images.unsplash.com/photo-1614732414444-096e5f1122d5',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        likesCount: 678000,
        retweetsCount: 156000,
        repliesCount: 21000,
      ),
      TweetModel(
        id: '4',
        userId: 'apple',
        userName: 'Apple',
        username: 'Apple',
        userAvatar: 'https://pbs.twimg.com/profile_images/1283958620359516160/p7zz5dxZ_400x400.jpg',
        isVerified: true,
        content: 'Think different. 💡',
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        likesCount: 345000,
        retweetsCount: 89000,
        repliesCount: 12000,
      ),
      TweetModel(
        id: '5',
        userId: 'google',
        userName: 'Google',
        username: 'Google',
        userAvatar: 'https://pbs.twimg.com/profile_images/1605297940242669568/q8-vPggS_400x400.jpg',
        isVerified: true,
        content: 'Search smarter with Google AI. Our latest updates bring more accurate and helpful results.',
        createdAt: DateTime.now().subtract(const Duration(hours: 15)),
        likesCount: 234000,
        retweetsCount: 67000,
        repliesCount: 9800,
      ),
    ];
  }

  // Users Database (Simulated)
  Future<List<UserModel>> getAllUsers() async {
    return [
      UserModel(
        id: 'user1',
        name: 'Elon Musk',
        username: 'elonmusk',
        email: 'elon@spacex.com',
        bio: 'CEO of Tesla, SpaceX, & Twitter',
        avatarUrl: 'https://pbs.twimg.com/profile_images/1683325380441128960/yRsRRjGO_400x400.jpg',
        joinDate: DateTime(2009, 6, 2),
        followersCount: 180000000,
        followingCount: 523,
      ),
    ];
  }

  // Notifications
  Future<void> saveNotifications(List<AppNotification> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((n) => n.toJson()).toList();
    await prefs.setString(_notificationsKey, jsonEncode(jsonList));
  }

  Future<List<AppNotification>> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_notificationsKey);
    if (data != null) {
      final decoded = jsonDecode(data) as List;
      return decoded.map((n) => AppNotification.fromJson(n)).toList();
    }
    return _getDefaultNotifications();
  }

  List<AppNotification> _getDefaultNotifications() {
    return [
      AppNotification(
        id: 'n1',
        type: 'like',
        message: 'Elon Musk ถูกใจโพสต์ของคุณ',
        avatarUrl: 'https://i.pravatar.cc/150?img=1',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        tweetId: '1',
      ),
      AppNotification(
        id: 'n2',
        type: 'retweet',
        message: 'OpenAI รีทวีตโพสต์ของคุณ',
        avatarUrl: 'https://i.pravatar.cc/150?img=2',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        tweetId: '2',
      ),
      AppNotification(
        id: 'n3',
        type: 'follow',
        message: 'NASA ติดตามคุณแล้ว',
        avatarUrl: 'https://i.pravatar.cc/150?img=3',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),
      AppNotification(
        id: 'n4',
        type: 'like',
        message: 'Apple และอีก 15 คน ถูกใจโพสต์ของคุณ',
        avatarUrl: 'https://i.pravatar.cc/150?img=4',
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        tweetId: '3',
      ),
    ];
  }

  // Messaging
  Future<List<ConversationModel>> getConversations() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_conversationsKey);
    if (data != null) {
      final decoded = jsonDecode(data) as List;
      return decoded.map((c) => ConversationModel.fromJson(c)).toList();
    }
    return _getDefaultConversations();
  }

  Future<void> saveConversations(List<ConversationModel> convos) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = convos.map((c) => c.toJson()).toList();
    await prefs.setString(_conversationsKey, jsonEncode(jsonList));
  }

  List<ConversationModel> _getDefaultConversations() {
    return [
      ConversationModel(
        id: 'c1',
        name: 'Elon Musk',
        avatarUrl: 'https://pbs.twimg.com/profile_images/1683325380441128960/yRsRRjGO_400x400.jpg',
        isOnline: true,
        messages: [
          MessageModel(
            id: 'm1',
            senderName: 'Elon Musk',
            senderAvatar: 'https://pbs.twimg.com/profile_images/1683325380441128960/yRsRRjGO_400x400.jpg',
            text: 'See you at the launch! 🚀',
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
        ],
      ),
      ConversationModel(
        id: 'c2',
        name: 'OpenAI',
        avatarUrl: 'https://pbs.twimg.com/profile_images/1634058036934500352/b4F1eVpJ_400x400.jpg',
        isOnline: false,
        messages: [
          MessageModel(
            id: 'm2',
            senderName: 'OpenAI',
            senderAvatar: 'https://pbs.twimg.com/profile_images/1634058036934500352/b4F1eVpJ_400x400.jpg',
            text: 'Thanks for the feedback!',
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          ),
        ],
      ),
    ];
  }
}