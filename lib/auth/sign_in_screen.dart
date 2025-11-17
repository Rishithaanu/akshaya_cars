// lib/auth/sign_in_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../common/custom_textfield.dart';
import '../common/custom_button.dart';
import 'auth_controller.dart';

/// SignInScreen: keeps existing auth logic, replaces UI to match the
/// light rounded-card design (the first reference image).
class SignInScreen extends StatefulWidget {
  final AuthController controller;
  const SignInScreen({required this.controller, super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController emailC = TextEditingController();
  final TextEditingController passC = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    final email = emailC.text.trim();
    final pass = passC.text.trim();
    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter email & password')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass);
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Login failed.');
      if (user.email?.toLowerCase() == 'admin@gmail.com') {
        Navigator.pushReplacementNamed(context, '/admin');
      } else {
        await FirebaseAuth.instance.signOut();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Only admin can log in.')),
        );
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login error: ${e.message ?? e.code}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login error: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onCreateAccount() {
    // Keep placeholder behaviour consistent with project
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Create account tapped')));
  }

  @override
  Widget build(BuildContext context) {
    // Full-screen gradient background so the centered rounded card looks like the reference artboard.
    return Scaffold(
      // no AppBar here — the reference UI is a centered card with large logo
      backgroundColor: AppColors.bgTop,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgTop, AppColors.bgBottom],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(36),
                    boxShadow: [
                      // soft large shadow under the card
                      BoxShadow(color: Colors.black.withOpacity(0.06), offset: const Offset(0, 26), blurRadius: 60),
                      // subtle highlight on top-left for soft form factor
                      BoxShadow(color: Colors.white.withOpacity(0.9), offset: const Offset(-14, -10), blurRadius: 34),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Big top logo centered (matches first image)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 18),
                          child: Image.asset(
                            'assets/akshaya_cars.jpg',
                            width: 220,
                            height: 90,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              // fallback to icon + text if asset is missing
                              return Column(
                                children: [
                                  Icon(Icons.directions_car, size: 72, color: AppColors.primary),
                                  const SizedBox(height: 6),
                                  Text('AKSHAYA CARS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 26, color: Colors.black87)),
                                ],
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Input section: uses a slightly raised white panel with large rounded fields
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            // subtle inner shadow like the reference inset
                            BoxShadow(color: Colors.black.withOpacity(0.03), offset: const Offset(0, 10), blurRadius: 24),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // User ID label + field
                            Text('User ID', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.grey[800])),
                            const SizedBox(height: 10),
                            CustomTextField(
                              hint: 'User ID (email)',
                              controller: emailC,
                              prefix: const Icon(Icons.person, color: Color(0xFF2B78F6)),
                            ),
                            const SizedBox(height: 18),

                            // Password label + field
                            Text('Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.grey[800])),
                            const SizedBox(height: 10),
                            Stack(
                              alignment: Alignment.centerRight,
                              children: [
                                CustomTextField(
                                  hint: 'Password',
                                  controller: passC,
                                  obscure: true,
                                  prefix: const Icon(Icons.lock, color: Color(0xFF2B78F6)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(right: 14),
                                  child: Icon(Icons.remove_red_eye, color: Colors.grey[350], size: 22),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Large rounded gradient LOGIN button — tall pill, centered
                      SizedBox(
                        height: 64,
                        child: _loading
                            ? const Center(child: CircularProgressIndicator())
                            : CustomButton(
                          label: 'LOGIN',
                          onPressed: _doLogin,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Create account text (subtle)
                      Center(
                        child: TextButton(
                          onPressed: _onCreateAccount,
                          style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
                          child: const Text('Create an account', style: TextStyle(fontSize: 14)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
