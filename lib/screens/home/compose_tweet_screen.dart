import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/tweet_model.dart';
import '../../services/storage_service.dart';

class ComposeTweetScreen extends StatefulWidget {
  const ComposeTweetScreen({super.key});

  @override
  State<ComposeTweetScreen> createState() => _ComposeTweetScreenState();
}

class _ComposeTweetScreenState extends State<ComposeTweetScreen> {
  final TextEditingController _controller = TextEditingController();
  final _storageService = StorageService();
  final int _maxLength = 280;
  String? _selectedImagePath;
  bool _isPosting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImagePath = pickedFile.path;
      });
    }
  }

  Future<void> _postTweet() async {
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('โปรดเขียนข้อความก่อนโพสต์'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isPosting = true);

    final user = await _storageService.getCurrentUser();

    final newTweet = TweetModel(
      id: 'tweet_${DateTime.now().millisecondsSinceEpoch}',
      userId: user?.id ?? 'demo',
      userName: user?.name ?? 'Demo User',
      username: user?.username ?? 'demouser',
      userAvatar: user?.avatarUrl ?? 'https://i.pravatar.cc/150?img=12',
      isVerified: false,
      content: _controller.text.trim(),
      imageUrl: _selectedImagePath,
      createdAt: DateTime.now(),
    );

    await _storageService.addTweet(newTweet);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('โพสต์สำเร็จ! 🎉'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));
      Navigator.pop(context, true);
    }
  }

  int get _remainingChars => _maxLength - _controller.text.length;

  Color get _counterColor {
    if (_remainingChars < 0) return Colors.red;
    if (_remainingChars < 20) return Colors.orange;
    return Colors.grey[600]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: _isPosting || _controller.text.trim().isEmpty
                  ? null
                  : _postTweet,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1DA1F2),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF1DA1F2).withOpacity(0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                elevation: 0,
              ),
              child: _isPosting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'โพสต์',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage(
                      'https://i.pravatar.cc/150?img=12',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _controller,
                          autofocus: true,
                          maxLength: null,
                          maxLines: null,
                          minLines: 3,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                          decoration: InputDecoration(
                            hintText: 'มีอะไรเกิดขึ้นบ้าง?',
                            hintStyle: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 18,
                            ),
                            border: InputBorder.none,
                            counterText: '',
                          ),
                          onChanged: (text) => setState(() {}),
                        ),
                        if (_selectedImagePath != null) ...[
                          const SizedBox(height: 12),
                          _buildImagePreview(),
                        ],
                        const SizedBox(height: 12),
                        _buildCharacterCounter(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildToolbar(),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: _selectedImagePath != null
              ? Image.file(
                  File(_selectedImagePath!),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              : Container(
                  height: 200,
                  width: double.infinity,
                  color: Colors.grey[900],
                  child: const Center(
                    child: Icon(
                      Icons.image,
                      size: 60,
                      color: Colors.grey,
                    ),
                  ),
                ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: () {
              setState(() => _selectedImagePath = null);
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCharacterCounter() {
    return Row(
      children: [
        if (_controller.text.isNotEmpty) ...[
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  value: (_maxLength - _remainingChars) / _maxLength,
                  strokeWidth: 2,
                  backgroundColor: Colors.grey[800],
                  valueColor: AlwaysStoppedAnimation<Color>(_counterColor),
                ),
              ),
              if (_remainingChars <= 20)
                Text(
                  _remainingChars.toString(),
                  style: TextStyle(
                    color: _counterColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[900]!, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          _buildToolbarButton(Icons.image_outlined, _pickImage),
          _buildToolbarButton(Icons.gif_box_outlined, () {}),
          _buildToolbarButton(Icons.poll_outlined, () {}),
          _buildToolbarButton(Icons.emoji_emotions_outlined, () {}),
          _buildToolbarButton(Icons.schedule_outlined, () {}),
          _buildToolbarButton(Icons.location_on_outlined, () {}),
        ],
      ),
    );
  }

  Widget _buildToolbarButton(IconData icon, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, color: const Color(0xFF1DA1F2)),
      onPressed: onTap,
      splashRadius: 24,
    );
  }
}
