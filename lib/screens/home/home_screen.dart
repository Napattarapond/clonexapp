import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../widgets/tweet_card.dart';
import '../../models/tweet_model.dart';
import '../../services/storage_service.dart';
import 'compose_tweet_screen.dart';
import 'search_screen.dart';
import 'notifications_screen.dart';
import 'messages_screen.dart';
import '../profile/profile_screen.dart';
import 'tweet_detail_screen.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  List<TweetModel> _tweets = [];
  final _storageService = StorageService();
  bool _isLoading = true;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('th', timeago.ThMessages());
    _loadTweets();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadTweets() async {
    setState(() => _isLoading = true);
    final tweets = await _storageService.getTweets();
    setState(() {
      _tweets = tweets;
      _isLoading = false;
    });
  }

  Future<void> _refreshTweets() async {
    await _loadTweets();
  }

  void _onNavItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _handleTweetAction(int index, String action) {
    setState(() {
      if (action == 'like') {
        _tweets[index].isLiked = !_tweets[index].isLiked;
        _tweets[index].likesCount += _tweets[index].isLiked ? 1 : -1;
      } else if (action == 'retweet') {
        _showRetweetSheet(index);
      } else if (action == 'bookmark') {
        _tweets[index].isBookmarked = !_tweets[index].isBookmarked;
      }
    });
    _storageService.saveTweets(_tweets);
  }

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return const SearchScreen();
      case 2:
        return const NotificationsScreen();
      case 3:
        return const MessagesScreen();
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildHomeTab() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1DA1F2)),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshTweets,
      color: const Color(0xFF1DA1F2),
      backgroundColor: Colors.grey[900],
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          _buildAppBar(),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return TweetCard(
                  tweet: _tweets[index],
                  onLike: () => _handleTweetAction(index, 'like'),
                  onRetweet: () => _handleTweetAction(index, 'retweet'),
                  onBookmark: () => _handleTweetAction(index, 'bookmark'),
                  onReply: () => _showReplySheet(index),
                  onOpenDetail: () => _openTweetDetail(index),
                  onOpenProfile: () => _openProfile(_tweets[index]),
                  onShare: () => _shareTweet(_tweets[index]),
                );
              },
              childCount: _tweets.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.black.withOpacity(0.85),
      floating: true,
      pinned: false,
      snap: true,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildTabButton('สำหรับคุณ', true),
          const SizedBox(width: 8),
          _buildTabButton('กำลังติดตาม', false),
        ],
      ),
      leading: GestureDetector(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          );
          _refreshTweets();
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: Colors.white),
          onPressed: () {
            _showSettingsSheet();
          },
        ),
      ],
    );
  }

  Widget _buildTabButton(String text, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isActive ? Colors.white : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.grey[600],
          fontSize: 16,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('ออกจากระบบ', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  await _storageService.logout();
                  if (mounted) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showReplySheet(int tweetIndex) {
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
              // แสดงทวีตต้นฉบับ
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundImage: NetworkImage(_tweets[tweetIndex].avatarUrl),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _tweets[tweetIndex].username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '@${_tweets[tweetIndex].handle}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _tweets[tweetIndex].content,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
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
                      disabledBackgroundColor: Colors.grey[800],
                    ),
                    onPressed: () async {
                      final text = controller.text.trim();
                      if (text.isEmpty) return;
                      
                      setState(() {
                        _tweets[tweetIndex].repliesCount += 1;
                        // เพิ่มคอมเมนต์ลงในรายการคอมเมนต์ของทวีต
                        if (_tweets[tweetIndex].replies == null) {
                          _tweets[tweetIndex].replies = [];
                        }
                        _tweets[tweetIndex].replies!.add(ReplyModel(
                          username: 'คุณ',
                          handle: 'you',
                          content: text,
                          timestamp: DateTime.now().toIso8601String(),
                          avatarUrl: 'https://i.pravatar.cc/150?img=12',
                        ));
                      });
                      
                      await _storageService.saveTweets(_tweets);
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

  void _showRetweetSheet(int tweetIndex) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.repeat, color: Colors.white),
                title: const Text('รีทวีต', style: TextStyle(color: Colors.white)),
                onTap: () async {
                  Navigator.pop(context);
                  setState(() {
                    _tweets[tweetIndex].isRetweeted = !_tweets[tweetIndex].isRetweeted;
                    _tweets[tweetIndex].retweetsCount += _tweets[tweetIndex].isRetweeted ? 1 : -1;
                  });
                  await _storageService.saveTweets(_tweets);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.white),
                title: const Text('อ้างอิงโพสต์', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ฟีเจอร์อ้างอิงโพสต์กำลังพัฒนา'),
                      backgroundColor: Color(0xFF1DA1F2),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openTweetDetail(int index) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TweetDetailScreen(tweet: _tweets[index]),
      ),
    );
    // รีโหลดข้อมูลเมื่อกลับมาจากหน้ารายละเอียด
    _refreshTweets();
  }

  void _openProfile(TweetModel tweet) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
    // รีโหลดข้อมูลเมื่อกลับมาจากหน้าโปรไฟล์
    _refreshTweets();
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
      body: _buildCurrentScreen(),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ComposeTweetScreen()),
                );
                if (result == true) {
                  _refreshTweets();
                }
              },
              backgroundColor: const Color(0xFF1DA1F2),
              child: const Icon(Icons.add, size: 28),
            )
          : null,
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Colors.grey[900]!, width: 0.5)),
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey[600],
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined, size: 28),
            activeIcon: Icon(Icons.home, size: 28),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search, size: 28),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined, size: 28),
            activeIcon: Icon(Icons.notifications, size: 28),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mail_outline, size: 28),
            activeIcon: Icon(Icons.mail, size: 28),
            label: 'Messages',
          ),
        ],
      ),
    );
  }
}