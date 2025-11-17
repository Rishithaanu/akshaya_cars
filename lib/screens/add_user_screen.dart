// lib/screens/add_user_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> with SingleTickerProviderStateMixin {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final phoneC = TextEditingController();
  final passC = TextEditingController();
  bool isActive = true;
  bool emailHasError = false;
  String? emailErrorText;
  final List<String> roles = ['Driver', 'Manager', 'HR', 'Sales'];
  final Set<String> selectedRoles = {};

  late final AnimationController _btnAnim;

  @override
  void initState() {
    super.initState();
    _btnAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    emailC.addListener(() {
      final text = emailC.text.trim();
      final ok = text.isEmpty || RegExp(r"^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$").hasMatch(text);
      if (ok != !emailHasError) {
        setState(() {
          emailHasError = !ok;
          emailErrorText = emailHasError ? 'Enter a valid email address' : null;
        });
      }
    });
  }

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    phoneC.dispose();
    passC.dispose();
    _btnAnim.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    final name = nameC.text.trim();
    final email = emailC.text.trim().toLowerCase();
    final phone = phoneC.text.trim();
    final rolesList = selectedRoles.toList();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter full name')));
      return;
    }

    final emailRegex = RegExp(r"^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$");
    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      setState(() {
        emailHasError = true;
        emailErrorText = 'Enter a valid email address';
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid email')));
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
    );

    try {
      final firebase = FirebaseService();
      await firebase.users().add({
        'name': name,
        'email': email,
        'phone': phone,
        'roles': rolesList,
        'isActive': isActive,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': 'admin',
      });

      if (!mounted) return;
      Navigator.pop(context); // close dialog
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User added successfully')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.cyanAccent),
          onPressed: () => Navigator.pop(context),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(colors: [Colors.cyan, Colors.purpleAccent]).createShader(bounds),
          child: const Text(
            'ADD USER',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 6, fontSize: 22, color: Colors.white),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B1020), Color(0xFF1A0B2E), Color(0xFF0F1C3A), Color(0xFF0D1B2A)],
            stops: [0.0, 0.4, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Avatar
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Colors.cyanAccent, Colors.purpleAccent]),
                  boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.6), blurRadius: 30, spreadRadius: 6)],
                ),
                child: const CircleAvatar(
                  radius: 54,
                  backgroundColor: Color(0xFF0F1C2E),
                  child: Icon(Icons.person_add_rounded, size: 64, color: Colors.cyanAccent),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Create New User', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5)),

              const SizedBox(height: 32),

              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: const LinearGradient(colors: [Color(0xFF0F1C2E), Color(0xFF1E2A38)]),
                    border: Border.all(color: Colors.cyan.withOpacity(0.4), width: 1.5),
                    boxShadow: [
                      BoxShadow(color: Colors.black87, offset: const Offset(8, 8), blurRadius: 24),
                      BoxShadow(color: Colors.cyan.withOpacity(0.3), blurRadius: 40),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _neonField(label: 'Full Name', controller: nameC, hint: 'Enter full name'),
                        const SizedBox(height: 20),
                        _neonField(label: 'Email', controller: emailC, hint: 'user@example.com', keyboardType: TextInputType.emailAddress, hasError: emailHasError, errorText: emailErrorText),
                        const SizedBox(height: 20),
                        _neonField(label: 'Phone', controller: phoneC, hint: '+91 98765 43210', keyboardType: TextInputType.phone, prefixIcon: Icons.phone),
                        const SizedBox(height: 20),
                        _neonField(label: 'Password', controller: passC, hint: '••••••••', obscureText: true, prefixIcon: Icons.lock_outline),

                        const SizedBox(height: 28),
                        const Text('Select Roles', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white70)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: roles.map((r) => _neonChip(r)).toList(),
                        ),

                        const SizedBox(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Active Status', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
                            Transform.scale(
                              scale: 1.2,
                              child: Switch(
                                value: isActive,
                                activeColor: Colors.cyanAccent,
                                onChanged: (v) => setState(() => isActive = v),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        // Buttons Row
                        Row(
                          children: [
                            Expanded(
                              child: AnimatedScaleButton(
                                onTap: _onSave,
                                child: Container(
                                  height: 64,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF8A2BE2)]),
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(color: Colors.cyan.withOpacity(0.7), blurRadius: 30, spreadRadius: 4),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Text('SAVE USER', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            AnimatedScaleButton(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                height: 64, width: 64,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white38),
                                ),
                                child: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _neonField({
    required String label,
    required TextEditingController controller,
    required String hint,
    IconData? prefixIcon,
    bool obscureText = false,
    bool hasError = false,
    String? errorText,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 15, color: Colors.white70, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [const Color(0xFF1E2A38), const Color(0xFF0F1C2E)]),
            border: Border.all(color: hasError ? Colors.redAccent : Colors.cyan.withOpacity(0.5), width: 1.5),
            boxShadow: [
              BoxShadow(color: Colors.black87, offset: const Offset(4, 4), blurRadius: 12),
              if (!hasError) BoxShadow(color: Colors.cyan.withOpacity(0.3), blurRadius: 20),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: Colors.cyanAccent) : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            ),
          ),
        ),
        if (hasError && errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 8),
            child: Text(errorText, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
          ),
      ],
    );
  }

  Widget _neonChip(String label) {
    final selected = selectedRoles.contains(label);
    final color = _getRoleColor(label);

    return GestureDetector(
      onTap: () => setState(() => selected ? selectedRoles.remove(label) : selectedRoles.add(label)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.3) : Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : Colors.white38, width: 1.5),
          boxShadow: selected
              ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 20)]
              : [BoxShadow(color: Colors.black87, offset: const Offset(4, 4), blurRadius: 10)],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : Colors.white70,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // Fixed for older Dart versions
  Color _getRoleColor(String role) {
    switch (role) {
      case 'Driver':
        return const Color(0xFF1DE9B6);
      case 'Manager':
        return Colors.orangeAccent;
      case 'HR':
        return const Color(0xFFA29BFE);
      case 'Sales':
        return const Color(0xFFFF5E78);
      default:
        return const Color(0xFF00E5FF);
    }
  }
}

// Reusable animated button
class AnimatedScaleButton extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget child;
  const AnimatedScaleButton({super.key, this.onTap, required this.child});

  @override
  State<AnimatedScaleButton> createState() => _AnimatedScaleButtonState();
}

class _AnimatedScaleButtonState extends State<AnimatedScaleButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.95),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: Transform.scale(scale: _scale, child: widget.child),
    );
  }
}