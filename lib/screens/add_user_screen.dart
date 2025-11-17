// lib/screens/add_user_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../common/custom_textfield.dart';
import '../common/custom_button.dart';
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

  AnimationController? _btnAnim;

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
    _btnAnim?.dispose();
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

    // show progress
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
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
        'createdBy': 'admin', // replace with auth uid if you have it
      });

      Navigator.of(context).pop(); // close progress

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User added successfully')));
      Navigator.of(context).pop(); // go back to users list
    } catch (e) {
      Navigator.of(context).pop(); // close progress
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add user: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = 16.0;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.pop(context)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF8FBFF), Color(0xFFF2F6FB)]),
        ),
        child: Column(
          children: [
            const SizedBox(height: 56),
            Container(
              decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.blue.shade50.withOpacity(0.9), blurRadius: 20, spreadRadius: 6)]),
              child: const CircleAvatar(radius: 52, backgroundColor: Color(0xFFDFF3FF), child: Icon(Icons.person, size: 56, color: Color(0xFF2B78F6))),
            ),
            const SizedBox(height: 14),
            const Text('Add User', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: Colors.black87)),
            const SizedBox(height: 18),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(radius), topRight: Radius.circular(radius)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 18, offset: const Offset(0, -6))],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    const SizedBox(height: 6),
                    const Text('Full Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    _beautifulField(controller: nameC, hint: 'Full Name'),
                    const SizedBox(height: 14),
                    const Text('Email', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    _beautifulField(controller: emailC, hint: 'Email', hasError: emailHasError, errorText: emailErrorText, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next),
                    const SizedBox(height: 14),
                    const Text('Phone', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    _beautifulField(controller: phoneC, hint: 'Phone', prefix: const Icon(Icons.phone, size: 18, color: Colors.black54), keyboardType: TextInputType.phone),
                    const SizedBox(height: 14),
                    const Text('Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    _beautifulField(controller: passC, hint: 'Password', obscureText: true, prefix: const Icon(Icons.lock_outline, size: 18, color: Colors.black54)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 12, runSpacing: 8, children: roles.map((r) => _selectableChip(r)).toList()),
                    const SizedBox(height: 20),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      Transform.scale(scale: 1.15, child: Switch(value: isActive, onChanged: (v) => setState(() => isActive = v))),
                    ]),
                    const SizedBox(height: 18),
                    Row(children: [
                      Expanded(
                        flex: 2,
                        child: GestureDetector(
                          onTapDown: (_) => _btnAnim?.forward(),
                          onTapUp: (_) => _btnAnim?.reverse(),
                          onTapCancel: () => _btnAnim?.reverse(),
                          onTap: _onSave,
                          child: _btnAnim == null
                              ? Container(
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF6D4CFF), Color(0xFF6DD8FF)]),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [BoxShadow(color: const Color(0xFF6D4CFF).withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 8))],
                            ),
                            alignment: Alignment.center,
                            child: const Text('Save', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                          )
                              : AnimatedBuilder(
                            animation: _btnAnim!,
                            builder: (context, child) {
                              final t = _btnAnim!.value;
                              return Transform.translate(offset: Offset(0, -6 * t), child: child);
                            },
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [Color(0xFF6D4CFF), Color(0xFF6DD8FF)]),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [BoxShadow(color: const Color(0xFF6D4CFF).withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 8))],
                              ),
                              alignment: Alignment.center,
                              child: const Text('Save', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 56,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              backgroundColor: Colors.white,
                            ),
                            child: const Text('Cancel', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        height: 56,
                        width: 98,
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              nameC.clear();
                              emailC.clear();
                              phoneC.clear();
                              passC.clear();
                              selectedRoles.clear();
                              isActive = true;
                              emailHasError = false;
                              emailErrorText = null;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            backgroundColor: Colors.white,
                          ),
                          child: const Text('Reset', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 24),
                  ]),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _beautifulField({
    required TextEditingController controller,
    required String hint,
    bool obscureText = false,
    bool hasError = false,
    String? errorText,
    Widget? prefix,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: hasError ? Colors.red : Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          if (prefix != null) ...[Padding(padding: const EdgeInsets.only(left: 12, right: 8), child: prefix)],
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              decoration: InputDecoration(hintText: hint, border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12)),
            ),
          ),
        ]),
      ),
      if (hasError && errorText != null)
        Padding(padding: const EdgeInsets.only(top: 8, left: 8), child: Text(errorText, style: const TextStyle(color: Colors.red, fontSize: 13))),
    ]);
  }

  Widget _selectableChip(String label) {
    final selected = selectedRoles.contains(label);
    return GestureDetector(
      onTap: () => setState(() => selected ? selectedRoles.remove(label) : selectedRoles.add(label)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEEF7FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? const Color(0xFF6D4CFF) : Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 6))],
        ),
        child: Text(label, style: TextStyle(color: selected ? const Color(0xFF6D4CFF) : Colors.black87, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
