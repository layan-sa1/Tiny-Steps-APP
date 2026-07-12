import 'package:flutter/material.dart';
import 'user_main_screen.dart';
import 'admin_main_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'signup_screen.dart';
import '../services/firestore_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isUserSelected = true;
  String email = '';
  String password = '';
  String? errorMessage;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool _validatePassword(String password) {
    // Check if password has at least one lowercase letter
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    // Check if password has at least one uppercase letter
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    // Check if password has at least one number
    bool hasNumber = password.contains(RegExp(r'[0-9]'));

    return hasLowercase && hasUppercase && hasNumber && password.length >= 6;
  }

  String _getPasswordError(String password) {
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!password.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    return '';
  }

  Future<void> _handleLogin() async {
    email = emailController.text.trim();
    password = passwordController.text.trim();

    setState(() => errorMessage = null);

    if (email.isEmpty) {
      setState(() => errorMessage = 'Please enter your email');
      return;
    }
    if (!email.contains('@')) {
      setState(() => errorMessage = 'Please enter a valid email');
      return;
    }
    if (password.isEmpty) {
      setState(() => errorMessage = 'Please enter your password');
      return;
    }

    try {
      // 1) تسجيل الدخول من Firebase
      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      final uid = credential.user!.uid;

      // 2) نجلب الدور الحقيقي من Firestore
      final roleFromDb = await FirestoreService.instance.getUserRole(uid);

      if (roleFromDb == null) {
        setState(() => errorMessage = 'Account not configured.');
        await FirebaseAuth.instance.signOut();
        return;
      }

      // 3) لو اختار Admin من الواجهة وحسابه مو Admin → نرفضه
      if (!isUserSelected && roleFromDb != 'admin') {
        setState(() => errorMessage = 'This account is not an admin.');
        await FirebaseAuth.instance.signOut();
        return;
      }

      // 4) التوجيه حسب الدور الحقيقي وليس حسب اختيار الشاشة فقط
      if (roleFromDb == 'admin') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const AdminMainScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const UserMainScreen()),
        );
      }

    } on FirebaseAuthException catch (e) {
      setState(() => errorMessage = e.message ?? 'Login failed.');
    }
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Color(0xFF2E7CF6), Color(0xFF4ECDC4)]),
                ),
                child: const Icon(Icons.auto_awesome, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                'Welcome Back',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2E7CF6)),
              ),
              const SizedBox(height: 8),
              const Text(
                'Continue your journey of tiny steps',
                style: TextStyle(fontSize: 15, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 40),
              // User/Admin Toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            isUserSelected = true;
                            errorMessage = null;
                          });
                          print('👆 User mode selected');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isUserSelected ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person,
                                size: 20,
                                color: isUserSelected ? const Color(0xFF1F2937) : const Color(0xFF9CA3AF),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'User',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isUserSelected ? const Color(0xFF1F2937) : const Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            isUserSelected = false;
                            errorMessage = null;
                          });
                          print('👆 Admin mode selected');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !isUserSelected ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shield,
                                size: 20,
                                color: !isUserSelected ? const Color(0xFF1F2937) : const Color(0xFF9CA3AF),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Admin',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: !isUserSelected ? const Color(0xFF1F2937) : const Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Email Field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Email',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: TextField(
                      controller: emailController,
                      onChanged: (value) {
                        setState(() {
                          errorMessage = null;
                        });
                      },
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) {
                        FocusScope.of(context).nextFocus();           // 👈 ينقل الفوكس للباسورد
                      },
                      decoration: const InputDecoration(
                        hintText: 'you@example.com',
                        hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                        prefixIcon: Icon(Icons.person, color: Color(0xFF60A5FA)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Password Field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Password',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          'Forgot?',
                          style: TextStyle(color: Color(0xFF2E7CF6), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: TextField(
                      controller: passwordController,
                      onChanged: (value) {
                        setState(() {
                          errorMessage = null;
                        });
                      },
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        _handleLogin();                             // 👈 يدخل على طول لما تضغط Done
                      },
                      decoration: const InputDecoration(
                        hintText: '••••••••',
                        hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                        prefixIcon: Icon(Icons.lock, color: Color(0xFF60A5FA)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Color(0xFFDC2626), fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 32),
              // Sign In Button
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(colors: [Color(0xFF2E7CF6), Color(0xFF4ECDC4)]),
                ),
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sign In as ${isUserSelected ? "User" : "Admin"}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? "),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      );
                    },
                    child: const Text("Sign up"),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Demo Accounts Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12)),
                child: const Column(
                  children: [
                    Text('Demo Accounts:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
                    SizedBox(height: 8),
                    Text('User: user@tinysteps.com', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                    Text('Admin: admin@tinysteps.com', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                    SizedBox(height: 4),
                    Text('Password: Uppercase + lowercase + number (e.g., Pass123)', style: TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),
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