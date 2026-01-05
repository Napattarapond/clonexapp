import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/tweet_model.dart';
import '../../services/storage_service.dart';
import '../../widgets/tweet_card.dart';
import 'tweet_detail_screen.dart';
import '../profile/profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _storage = StorageService();
  List<TweetModel> _allTweets = [];
  List<TweetModel> _filtered = [];
  bool _isLoading = true;
  final List<String> _trendingTopics = [
    'Flutter',
    'AI',
    'SpaceX',
    'Tesla',
    'ChatGPT',
    'JavaScript',
    'React',
    'Python',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _init();
    _searchController.addListener(_applyFilter);
  }

  Future<void> _init() async {
    final tweets = await _storage.getTweets();
    setState(() {
      _allTweets = tweets;
      _filtered = tweets;
      _isLoading = false;
    });
  }

  void _applyFilter() {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _filtered = _allTweets);
      return;
    }
    setState(() {
      _filtered = _allTweets.where((t) {
        return t.content.toLowerCase().contains(q) ||
            t.userName.toLowerCase().contains(q) ||
            t.username.toLowerCase().contains(q);
      }).toList();
    });
  }

  void _handleAction(int index, String action) {
    setState(() {
      if (action == 'like') {
        _filtered[index].isLiked = !_filtered[index].isLiked;
        _filtered[index].likesCount += _filtered[index].isLiked ? 1 : -1;
      } else if (action == 'retweet') {
        _filtered[index].isRetweeted = !_filtered[index].isRetweeted;
        _filtered[index].retweetsCount += _filtered[index].isRetweeted ? 1 : -1;
      } else if (action == 'bookmark') {
        _filtered[index].isBookmarked = !_filtered[index].isBookmarked;
      }
      // reflect changes into _allTweets as well
      final id = _filtered[index].id;
      final pos = _allTweets.indexWhere((t) => t.id == id);
      if (pos != -1) {
        _allTweets[pos] = _filtered[index];
      }
    });
    _storage.saveTweets(_allTweets);
  }

  void _showReplySheet(int index) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ตอบกลับ',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _filtered[index].content,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 4,
                minLines: 2,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'เขียนการตอบกลับ...',
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('ยกเลิก'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1DA1F2),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final text = controller.text.trim();
                      if (text.isEmpty) return;
                      setState(() {
                        _filtered[index].repliesCount += 1;
                        _filtered[index].replies ??= [];
                        _filtered[index].replies!.add(ReplyModel(
                          username: 'คุณ',
                          handle: 'you',
                          content: text,
                          timestamp: DateTime.now().toIso8601String(),
                          avatarUrl: 'https://i.pravatar.cc/150?img=12',
                        ));
                        final id = _filtered[index].id;
                        final pos = _allTweets.indexWhere((t) => t.id == id);
                        if (pos != -1) {
                          _allTweets[pos] = _filtered[index];
                        }
                      });
                      await _storage.saveTweets(_allTweets);
                      if (!mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('ส่งการตอบกลับแล้ว'),
                          backgroundColor: Color(0xFF1DA1F2),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: const Text('ตอบกลับ'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _shareTweet(TweetModel tweet) async {
    final text = tweet.content + (tweet.imageUrl != null ? "\n${tweet.imageUrl!}" : '');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('คัดลอกข้อความไปยังคลิปบอร์ดแล้ว'),
        backgroundColor: Color(0xFF1DA1F2),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            _buildTabs(),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'ค้นหา',
          hintStyle: TextStyle(color: Colors.grey[600]),
          prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
          filled: true,
          fillColor: Colors.grey[900],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        onChanged: (_) => _applyFilter(),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildTab('สำหรับคุณ', true),
          const SizedBox(width: 24),
          _buildTab('แนวโน้ม', false),
          const SizedBox(width: 24),
          _buildTab('ข่าว', false),
          const SizedBox(width: 24),
          _buildTab('กีฬา', false),
        ],
      ),
    );
  }

  Widget _buildTab(String text, bool isActive) {
    return Column(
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
    );
  }

  Widget _buildTrendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'แนวโน้มสำหรับคุณ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _trendingTopics.length,
          itemBuilder: (context, index) {
            return _buildTrendingItem(
              _trendingTopics[index],
              index + 1,
              (index * 12345 + 10000),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTrendingItem(String topic, int rank, int tweetCount) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Text(
        '$rank',
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      title: Text(
        topic,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        '${_formatNumber(tweetCount)} โพสต์',
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 13,
        ),
      ),
      trailing: Icon(Icons.more_horiz, color: Colors.grey[600]),
      onTap: () {
        _searchController.text = topic;
        _applyFilter();
      },
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1DA1F2)));
    }
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      return ListView(children: [_buildTrendingSection()]);
    }
    if (_filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text('ไม่พบผลลัพธ์สำหรับ "$query"', style: TextStyle(color: Colors.grey[600])),
        ),
      );
    }
    return ListView.builder(
      itemCount: _filtered.length,
      itemBuilder: (context, index) {
        final t = _filtered[index];
        return TweetCard(
          tweet: t,
          onLike: () => _handleAction(index, 'like'),
          onRetweet: () => _handleAction(index, 'retweet'),
          onBookmark: () => _handleAction(index, 'bookmark'),
          onReply: () => _showReplySheet(index),
          onShare: () => _shareTweet(t),
          onOpenDetail: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TweetDetailScreen(tweet: t)),
            );
          },
          onOpenProfile: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          },
        );
      },
    );
  }
}