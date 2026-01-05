import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/tweet_model.dart';

class TweetCard extends StatelessWidget {
  final TweetModel tweet;
  final VoidCallback onLike;
  final VoidCallback onRetweet;
  final VoidCallback onBookmark;
  final VoidCallback onReply;
  final VoidCallback? onOpenDetail;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onShare;

  const TweetCard({
    super.key,
    required this.tweet,
    required this.onLike,
    required this.onRetweet,
    required this.onBookmark,
    required this.onReply,
    this.onOpenDetail,
    this.onOpenProfile,
    this.onShare,
  });

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[900]!, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onOpenProfile,
            child: CircleAvatar(
              radius: 24,
              backgroundImage: NetworkImage(tweet.userAvatar),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(onTap: onOpenDetail, child: _buildHeader()),
                const SizedBox(height: 4),
                GestureDetector(onTap: onOpenDetail, child: _buildContent()),
                if (tweet.imageUrl != null) ...[
                  const SizedBox(height: 12),
                  GestureDetector(onTap: onOpenDetail, child: _buildImage()),
                ],
                const SizedBox(height: 12),
                _buildActions(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          tweet.userName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 4),
        if (tweet.isVerified)
          const Icon(
            Icons.verified,
            color: Color(0xFF1DA1F2),
            size: 18,
          ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '@${tweet.username} · ${timeago.format(tweet.createdAt, locale: 'th')}',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 15,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        GestureDetector(
          onTap: onOpenDetail,
          child: Icon(
            Icons.more_horiz,
            color: Colors.grey[600],
            size: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Text(
      tweet.content,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        height: 1.4,
      ),
    );
  }

  Widget _buildImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        tweet.imageUrl!,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 200,
            color: Colors.grey[900],
            child: Center(
              child: Icon(
                Icons.image,
                size: 60,
                color: Colors.grey[700],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          icon: Icons.chat_bubble_outline,
          count: tweet.repliesCount,
          color: Colors.grey[600]!,
          onTap: onReply,
        ),
        _ActionButton(
          icon: tweet.isRetweeted ? Icons.repeat : Icons.repeat,
          count: tweet.retweetsCount,
          color: tweet.isRetweeted ? Colors.green : Colors.grey[600]!,
          onTap: onRetweet,
        ),
        _ActionButton(
          icon: tweet.isLiked ? Icons.favorite : Icons.favorite_border,
          count: tweet.likesCount,
          color: tweet.isLiked ? Colors.pink : Colors.grey[600]!,
          onTap: onLike,
        ),
        _ActionButton(
          icon: tweet.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
          count: 0,
          color: tweet.isBookmarked ? const Color(0xFF1DA1F2) : Colors.grey[600]!,
          onTap: onBookmark,
          hideCount: true,
        ),
        _ActionButton(
          icon: Icons.share_outlined,
          count: 0,
          color: Colors.grey[600]!,
          onTap: onShare ?? () {},
          hideCount: true,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback onTap;
  final bool hideCount;

  const _ActionButton({
    required this.icon,
    required this.count,
    required this.color,
    required this.onTap,
    this.hideCount = false,
  });

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            if (!hideCount && count > 0) ...[
              const SizedBox(width: 6),
              Text(
                _formatNumber(count),
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}