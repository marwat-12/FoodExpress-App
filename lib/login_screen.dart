import 'package:flutter/material.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';
import 'home_screen.dart';
import 'services/app_service.dart';
import 'services/db_manager.dart';
import 'admin/admin_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _rememberMe = false;
  bool _passwordVisible = false;
  bool _loading = false;
  bool _googleLoading = false;
  bool _appleLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  // ── Global set + navigate ──────────────────────────────────
  void _handleLoginSuccess(Map<String, dynamic> userData, String email) {
    globalUserEmail = email;
    globalUserPassword = '';
    globalUserName = userData['name'] ??
        email.split('@')[0].replaceAll('.', ' ').replaceAll('_', ' ');
    globalUserPhone = userData['phone'] ?? '';
    globalUserLocation = userData['location'] ?? '';
    globalUserImagePath = userData['imagePath'] ?? '';

    if (!mounted) return;

    if (email == 'admin@foodexpress.com') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  // ── Email/Password Sign In ─────────────────────────────────
  void _signIn() async {
    String email = _emailCtrl.text.trim();
    String password = _passwordCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnack('Enter Email & password ', Colors.red);
      return;
    }
    if (!email.contains('@')) {
      _showSnack('Enter Valid email', Colors.red);
      return;
    }

    setState(() => _loading = true);
    try {
      Map<String, dynamic> userData = await DBManager.instance.signIn(
        email: email,
        password: password,
      );
      setState(() => _loading = false);
      _handleLoginSuccess(userData, email);
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        _showSnack(e.toString().replaceAll('Exception: ', ''), Colors.red);
      }
    }
  }

  // ── Google Sign In ─────────────────────────────────────────
  void _signInWithGoogle() async {
    setState(() => _googleLoading = true);
    try {
      Map<String, dynamic> userData =
      await DBManager.instance.signInWithGoogle();
      setState(() => _googleLoading = false);
      _handleLoginSuccess(userData, userData['email'] ?? '');
    } catch (e) {
      setState(() => _googleLoading = false);
      String msg = e.toString().replaceAll('Exception: ', '');
      if (msg.contains('cancelled')) return;
      if (mounted) _showSnack(msg, Colors.red);
    }
  }

  // ── Apple Sign In ──────────────────────────────────────────
  void _signInWithApple() async {
    setState(() => _appleLoading = true);
    try {
      Map<String, dynamic> userData =
      await DBManager.instance.signInWithApple();
      setState(() => _appleLoading = false);
      _handleLoginSuccess(userData, userData['email'] ?? '');
    } catch (e) {
      setState(() => _appleLoading = false);
      String msg = e.toString().replaceAll('Exception: ', '');
      if (msg.contains('cancelled')) return;
      if (mounted) _showSnack(msg, Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Logo ──────────────────────────────────
                  Center(
                    child: Container(
                      height: 90, width: 90,
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.fastfood,
                          size: 50, color: Colors.orange),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text('FoodExpress',
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange)),
                  ),
                  const SizedBox(height: 28),

                  // ── Email ─────────────────────────────────
                  const Text('Email Address',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Enter your email',
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.email_outlined,
                          color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Password ──────────────────────────────
                  const Text('Password',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _passwordCtrl,
                    obscureText: !_passwordVisible,
                    decoration: InputDecoration(
                      hintText: 'Enter your password',
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.lock_outline,
                          color: Colors.grey),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.grey,
                        ),
                        onPressed: () => setState(
                                () => _passwordVisible = !_passwordVisible),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Remember Me + Forgot Password ─────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            activeColor: Colors.orange,
                            onChanged: (val) =>
                                setState(() => _rememberMe = val!),
                          ),
                          const Text('Remember me',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.black87)),
                        ],
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const ForgotPasswordScreen()),
                        ),
                        child: const Text('Forgot Password?',
                            style: TextStyle(
                                color: Colors.orange,
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── Sign In Button ────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _signIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding:
                        const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _loading
                          ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                          : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Sign In',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward,
                              color: Colors.white, size: 18),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Divider ───────────────────────────────
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey[300])),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('or continue with',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 13)),
                      ),
                      Expanded(child: Divider(color: Colors.grey[300])),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Google + Apple Buttons ─────────────────
                  Row(
                    children: [
                      // Google
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                          _googleLoading ? null : _signInWithGoogle,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: Colors.grey[300]!),
                          ),
                          child: _googleLoading
                              ? const SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.orange))
                              : const Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Icon(Icons.g_mobiledata,
                                  color: Colors.red, size: 26),
                              SizedBox(width: 6),
                              Text('Google',
                                  style: TextStyle(
                                      color: Colors.black87,
                                      fontWeight:
                                      FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Apple
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                          _appleLoading ? null : _signInWithApple,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: Colors.grey[300]!),
                          ),
                          child: _appleLoading
                              ? const SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black))
                              : const Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Icon(Icons.apple,
                                  color: Colors.black, size: 22),
                              SizedBox(width: 6),
                              Text('Apple',
                                  style: TextStyle(
                                      color: Colors.black87,
                                      fontWeight:
                                      FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Sign Up Link ──────────────────────────
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account? ",
                            style: TextStyle(
                                color: Colors.grey, fontSize: 14)),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SignupScreen()),
                          ),
                          child: const Text('Sign Up',
                              style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}