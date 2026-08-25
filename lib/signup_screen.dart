import 'package:flutter/material.dart';
import 'services/db_manager.dart';
import 'services/app_service.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _passwordVisible = false;
  bool _agreeTerms = false;
  bool _loading = false;
  bool _googleLoading = false;
  bool _appleLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Global set + navigate ──────────────────────────────────
  void _handleSuccess(Map<String, dynamic> userData) {
    globalUserEmail = userData['email'] ?? '';
    globalUserName = userData['name'] ?? '';
    globalUserPhone = userData['phone'] ?? '';
    globalUserLocation = userData['location'] ?? '';
    globalUserImagePath = userData['imagePath'] ?? '';

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  // ── Email/Password Sign Up ─────────────────────────────────
  void _createAccount() async {
    String name = _nameController.text.trim();
    String email = _emailController.text.trim();
    String phone = _phoneController.text.trim();
    String password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty ||
        phone.isEmpty || password.isEmpty) {
      _showSnack('Please fill all fields', Colors.red);
      return;
    }
    if (!email.contains('@')) {
      _showSnack('Please enter a valid email', Colors.red);
      return;
    }
    if (password.length < 6) {
      _showSnack('Password must be at least 6 characters', Colors.red);
      return;
    }
    if (!_agreeTerms) {
      _showSnack('Please agree to Terms of Service', Colors.red);
      return;
    }

    setState(() => _loading = true);
    try {
      await DBManager.instance.signUp(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      setState(() => _loading = false);
      if (!mounted) return;
      _showSnack('Account Created Successfully!', Colors.green);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        _showSnack(e.toString().replaceAll('Exception: ', ''), Colors.red);
      }
    }
  }

  // ── Google Sign Up ─────────────────────────────────────────
  void _signUpWithGoogle() async {
    if (!_agreeTerms) {
      _showSnack('Please agree to Terms of Service first', Colors.red);
      return;
    }
    setState(() => _googleLoading = true);
    try {
      Map<String, dynamic> userData =
      await DBManager.instance.signInWithGoogle();
      setState(() => _googleLoading = false);
      _handleSuccess(userData);
    } catch (e) {
      setState(() => _googleLoading = false);
      String msg = e.toString().replaceAll('Exception: ', '');
      if (msg.contains('cancelled')) return;
      if (mounted) _showSnack(msg, Colors.red);
    }
  }

  // ── Apple Sign Up ──────────────────────────────────────────
  void _signUpWithApple() async {
    if (!_agreeTerms) {
      _showSnack('Please agree to Terms of Service first', Colors.red);
      return;
    }
    setState(() => _appleLoading = true);
    try {
      Map<String, dynamic> userData =
      await DBManager.instance.signInWithApple();
      setState(() => _appleLoading = false);
      _handleSuccess(userData);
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
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text('Create Account',
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87)),
                    const SizedBox(height: 6),
                    const Text('Sign up to get started',
                        style:
                        TextStyle(fontSize: 14, color: Colors.grey)),
                    const SizedBox(height: 28),

                    // Full Name
                    _label('Full Name'),
                    _field(_nameController, 'Enter your full name',
                        Icons.person_outline),
                    const SizedBox(height: 20),

                    // Email
                    _label('Email Address'),
                    _field(_emailController, 'Enter your email',
                        Icons.email_outlined,
                        type: TextInputType.emailAddress),
                    const SizedBox(height: 20),

                    // Phone
                    _label('Phone Number'),
                    _field(_phoneController, '+92 300 0000000',
                        Icons.phone_outlined,
                        type: TextInputType.phone),
                    const SizedBox(height: 20),

                    // Password
                    _label('Password'),
                    TextField(
                      controller: _passwordController,
                      obscureText: !_passwordVisible,
                      decoration: InputDecoration(
                        hintText: 'Create a password',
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
                          onPressed: () => setState(() =>
                          _passwordVisible = !_passwordVisible),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Terms
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _agreeTerms,
                          activeColor: Colors.orange,
                          onChanged: (value) =>
                              setState(() => _agreeTerms = value!),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: RichText(
                              text: const TextSpan(
                                text: 'I agree to the ',
                                style: TextStyle(
                                    color: Colors.black87, fontSize: 13),
                                children: [
                                  TextSpan(
                                    text: 'Terms of Service',
                                    style: TextStyle(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  TextSpan(text: ' and '),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    style: TextStyle(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Create Account Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _createAccount,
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
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            Text('Create Account',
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

                    // Divider
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey[300])),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('or sign up with',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 13)),
                        ),
                        Expanded(child: Divider(color: Colors.grey[300])),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Google + Apple Buttons
                    Row(
                      children: [
                        // Google
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _googleLoading
                                ? null
                                : _signUpWithGoogle,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                              side:
                              BorderSide(color: Colors.grey[300]!),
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
                            onPressed: _appleLoading
                                ? null
                                : _signUpWithApple,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                              side:
                              BorderSide(color: Colors.grey[300]!),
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
                                    color: Colors.black,
                                    size: 22),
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

                    // Sign In Link
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Already have an account? ',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 14)),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text('Sign In',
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
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87)),
    );
  }

  Widget _field(
      TextEditingController ctrl,
      String hint,
      IconData icon, {
        TextInputType type = TextInputType.text,
      }) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}