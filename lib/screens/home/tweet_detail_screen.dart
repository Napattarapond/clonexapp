import 'package:flutter/material.dart';
import '../../models/tweet_model.dart';
import '../../widgets/tweet_card.dart';

class TweetDetailScreen extends StatelessWidget {
  final TweetModel tweet;

  const TweetDetailScreen({super.key, required this.tweet});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text('โพสต์', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        children: [
          TweetCard(
            tweet: tweet,
            onLike: () {},
            onRetweet: () {},
            onBookmark: () {},
            onReply: () {},
            onOpenDetail: () {},
            onOpenProfile: () {},
            onShare: () {},
          ),
          const Divider(height: 0, color: Colors.white10),
          if (tweet.replies != null && tweet.replies!.isNotEmpty)
            ...tweet.replies!.map((r) => _ReplyTile(
                  userName: r.username,
                  handle: r.handle,
                  content: r.content,
                  avatarUrl: r.avatarUrl,
                  timestamp: r.timestamp,
                )),
          if (tweet.replies == null || tweet.replies!.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'ยังไม่มีการตอบกลับ',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReplyTile extends StatelessWidget {
  final String userName;
  final String handle;
  final String content;
  final String avatarUrl;
  final String timestamp;

  const _ReplyTile({
    required this.userName,
    required this.handle,
    required this.content,
    required this.avatarUrl,
    required this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[900]!, width: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 18, backgroundImage: NetworkImage(avatarUrl)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 6),
                    Text('@$handle', style: TextStyle(color: Colors.grey[600])),
                    const Spacer(),
                    Text(timestamp, style: TextStyle(color: Colors.grey[700], fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(content, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



