// บันทึกไฟล์นี้ที่: lib/screens/home/notifications_screen.dart

import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/notification_model.dart';
import '../../services/storage_service.dart';
import '../../models/tweet_model.dart';
import 'tweet_detail_screen.dart';
import '../profile/profile_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _storage = StorageService();
  List<AppNotification> _items = [];
  int _tabIndex = 0; // 0 = all, 1 = mentions
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('th', timeago.ThMessages());
    _load();
  }

  Future<void> _load() async {
    final list = await _storage.getNotifications();
    setState(() {
      _items = list;
      _loading = false;
    });
  }

  Future<void> _markAllRead() async {
    setState(() {
      _items = _items.map((n) => n.copyWith(isRead: true)).toList();
    });
    await _storage.saveNotifications(_items);
  }

  List<AppNotification> get _filteredItems {
    if (_tabIndex == 1) {
      return _items.where((n) => n.type == 'mention').toList();
    }
    return _items;
  }

  void _openTarget(AppNotification n) async {
    if (n.tweetId != null) {
      final tweets = await _storage.getTweets();
      final tweet = tweets.firstWhere((t) => t.id == n.tweetId, orElse: () => tweets.first);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TweetDetailScreen(tweet: tweet)),
      );
      if (!mounted) return;
      _load();
    } else {
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
      if (!mounted) return;
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            _buildTabs(),
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator(color: Color(0xFF1DA1F2))))
            else
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _load,
                  color: const Color(0xFF1DA1F2),
                  backgroundColor: Colors.grey[900],
                  child: ListView.builder(
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      return _buildNotificationItem(_filteredItems[index]);
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          const Text(
            'การแจ้งเตือน',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.done_all, color: Colors.grey[600]),
            tooltip: 'ทำเครื่องหมายว่าอ่านแล้วทั้งหมด',
            onPressed: _markAllRead,
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildTab('ทั้งหมด', _tabIndex == 0, onTap: () => setState(() => _tabIndex = 0)),
          const SizedBox(width: 24),
          _buildTab('ที่กล่าวถึง', _tabIndex == 1, onTap: () => setState(() => _tabIndex = 1)),
        ],
      ),
    );
  }

  Widget _buildTab(String text, bool isActive, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
      children: [
        Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[600],
            fontSize: 15,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 3,
          width: 40,
          color: isActive ? const Color(0xFF1DA1F2) : Colors.transparent,
        ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(AppNotification notification) {
    IconData icon;
    Color iconColor;

    switch (notification.type) {
      case 'like':
        icon = Icons.favorite;
        iconColor = Colors.pink;
        break;
      case 'retweet':
        icon = Icons.repeat;
        iconColor = Colors.green;
        break;
      case 'follow':
        icon = Icons.person_add;
        iconColor = const Color(0xFF1DA1F2);
        break;
      case 'mention':
        icon = Icons.alternate_email;
        iconColor = Colors.white;
        break;
      default:
        icon = Icons.notifications;
        iconColor = Colors.grey;
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[900]!, width: 0.5),
        ),
      ),
      child: InkWell(
        onTap: () => _openTarget(notification),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (notification.isRead ? Colors.transparent : iconColor.withOpacity(0.1)),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: NetworkImage(notification.avatarUrl),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        notification.message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  timeago.format(notification.createdAt, locale: 'th'),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          ],
        ),
        ),
      ),
    );
  }
}