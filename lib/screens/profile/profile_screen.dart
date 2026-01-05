import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  final UserModel? user; // if null, show current signed-in user
  const ProfileScreen({super.key, this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  final _storageService = StorageService();
  UserModel? _user;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadUser();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    if (widget.user != null) {
      setState(() => _user = widget.user);
      return;
    }
    final user = await _storageService.getCurrentUser();
    setState(() => _user = user);
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF1DA1F2)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: Colors.black,
              expandedHeight: 200,
              pinned: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onPressed: () {},
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Image.network(
                  _user!.coverUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(color: Colors.grey[900]);
                  },
                ),
              ),
            ),
          ];
        },
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileInfo(),
              _buildStats(),
              _buildTabs(),
              _buildTabContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileInfo() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black, width: 4),
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundImage: NetworkImage(_user!.avatarUrl),
                ),
              ),
              const Spacer(),
              _buildPrimaryActionButton(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _user!.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '@${_user!.username}',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _user!.bio,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.grey[600], size: 16),
              const SizedBox(width: 4),
              Text(
                'เข้าร่วมเมื่อ ${DateFormat('MMMM yyyy', 'th').format(_user!.joinDate)}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          _buildStatItem(_user!.followingCount, 'กำลังติดตาม'),
          const SizedBox(width: 20),
          _buildStatItem(_user!.followersCount, 'ผู้ติดตาม'),
        ],
      ),
    );
  }

  Widget _buildPrimaryActionButton() {
    final isOwn = widget.user == null; // if null, it's own profile
    return OutlinedButton(
      onPressed: () {
        if (!isOwn) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ฟีเจอร์ติดตามกำลังพัฒนา'),
              backgroundColor: Color(0xFF1DA1F2),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ฟีเจอร์แก้ไขโปรไฟล์กำลังพัฒนา'),
              backgroundColor: Color(0xFF1DA1F2),
            ),
          );
        }
      },
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: Colors.grey[800]!),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      ),
      child: Text(
        isOwn ? 'แก้ไขโปรไฟล์' : 'ติดตาม',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatItem(int count, String label) {
    return GestureDetector(
      onTap: () {},
      child: Row(
        children: [
          Text(
            _formatNumber(count),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[900]!, width: 0.5),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorColor: const Color(0xFF1DA1F2),
        indicatorWeight: 3,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey[600],
        tabs: const [
          Tab(text: 'โพสต์'),
          Tab(text: 'ตอบกลับ'),
          Tab(text: 'สื่อ'),
          Tab(text: 'ถูกใจ'),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return SizedBox(
      height: 400,
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildEmptyState('ไม่มีโพสต์', Icons.article_outlined),
          _buildEmptyState('ไม่มีการตอบกลับ', Icons.chat_bubble_outline),
          _buildEmptyState('ไม่มีสื่อ', Icons.photo_outlined),
          _buildEmptyState('ไม่มีโพสต์ที่ถูกใจ', Icons.favorite_border),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: Colors.grey[800]),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ],
      ),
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
}