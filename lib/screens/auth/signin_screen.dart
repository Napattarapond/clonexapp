import 'package:flutter/material.dart';
import '../home/home_screen.dart';
import 'signup_screen.dart';
import '../../services/storage_service.dart';
import '../../models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _storageService = StorageService();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน', Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      final fbUser = credential.user;
      if (fbUser != null) {
        // Create/update local profile for app usage
        final user = UserModel(
          id: fbUser.uid,
          name: fbUser.displayName ?? _emailController.text.split('@')[0],
          username: _emailController.text.split('@')[0],
          email: fbUser.email ?? _emailController.text.trim(),
          bio: 'ยินดีต้อนรับสู่ X 👋',
          joinDate: fbUser.metadata.creationTime ?? DateTime.now(),
          followersCount: 0,
          followingCount: 0,
        );
        await _storageService.saveUser(user);
      }

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);
      String message = 'เข้าสู่ระบบไม่สำเร็จ';
      if (e.code == 'invalid-email') message = 'อีเมลไม่ถูกต้อง';
      else if (e.code == 'user-not-found') message = 'ไม่พบบัญชีผู้ใช้นี้';
      else if (e.code == 'wrong-password') message = 'รหัสผ่านไม่ถูกต้อง';
      else if (e.code == 'user-disabled') message = 'บัญชีถูกปิดการใช้งาน';
      _showSnackBar(message, Colors.red);
    } catch (_) {
      setState(() => _isLoading = false);
      _showSnackBar('เกิดข้อผิดพลาด กรุณาลองใหม่', Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.close, size: 50, color: Colors.white),
              const SizedBox(height: 60),
              const Text(
                'เข้าสู่ระบบ X',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),
              _buildTextField(
                controller: _emailController,
                hintText: 'อีเมลหรือชื่อผู้ใช้',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _passwordController,
                hintText: 'รหัสผ่าน',
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey[600],
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),
              const SizedBox(height: 24),
              _buildSignInButton(),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  _showSnackBar('ฟีเจอร์นี้กำลังพัฒนา', const Color(0xFF1DA1F2));
                },
                child: const Text(
                  'ลืมรหัสผ่าน?',
                  style: TextStyle(color: Color(0xFF1DA1F2), fontSize: 15),
                ),
              ),
              const SizedBox(height: 40),
              _buildDivider(),
              const SizedBox(height: 20),
              _buildGoogleButton(),
              const SizedBox(height: 12),
              _buildAppleButton(),
              const SizedBox(height: 40),
              _buildSignUpLink(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[600]),
        filled: true,
        fillColor: Colors.grey[900],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        suffixIcon: suffixIcon,
      ),
    );
  }

  Widget _buildSignInButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _signIn,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        elevation: 0,
      ),
      child: _isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
              ),
            )
          : const Text(
              'เข้าสู่ระบบ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey[800])),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('หรือ', style: TextStyle(color: Colors.grey[600])),
        ),
        Expanded(child: Divider(color: Colors.grey[800])),
      ],
    );
  }

  Widget _buildGoogleButton() {
    return OutlinedButton.icon(
      onPressed: () => _showSnackBar('ฟีเจอร์นี้กำลังพัฒนา', const Color(0xFF1DA1F2)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        side: BorderSide(color: Colors.grey[800]!),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      ),
      icon: const Icon(Icons.g_mobiledata, color: Colors.white, size: 28),
      label: const Text(
        'เข้าสู่ระบบด้วย Google',
        style: TextStyle(color: Colors.white, fontSize: 15),
      ),
    );
  }

  Widget _buildAppleButton() {
    return OutlinedButton.icon(
      onPressed: () => _showSnackBar('ฟีเจอร์นี้กำลังพัฒนา', const Color(0xFF1DA1F2)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        side: BorderSide(color: Colors.grey[800]!),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      ),
      icon: const Icon(Icons.apple, color: Colors.white, size: 24),
      label: const Text(
        'เข้าสู่ระบบด้วย Apple',
        style: TextStyle(color: Colors.white, fontSize: 15),
      ),
    );
  }

  Widget _buildSignUpLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('ยังไม่มีบัญชี? ', style: TextStyle(color: Colors.grey[600], fontSize: 15)),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SignUpScreen()),
            );
          },
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'สมัครสมาชิก',
            style: TextStyle(
              color: Color(0xFF1DA1F2),
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}