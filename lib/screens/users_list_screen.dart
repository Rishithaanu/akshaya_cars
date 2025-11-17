// lib/screens/users_list_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class UsersListScreen extends StatelessWidget {
  const UsersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firebase = FirebaseService();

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
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.cyan, Colors.purpleAccent],
          ).createShader(bounds),
          child: const Text(
            'USERS',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 6,
              fontSize: 22,
              color: Colors.white,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AnimatedScaleButton(
              onTap: () => Navigator.pushNamed(context, '/add_user'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF8A2BE2)]),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: Colors.cyan.withOpacity(0.6), blurRadius: 20),
                  ],
                ),
                child: const Text(
                  'ADD USER',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0B1020),
              Color(0xFF1A0B2E),
              Color(0xFF0F1C3A),
              Color(0xFF0D1B2A),
            ],
            stops: [0.0, 0.4, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Glowing Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(colors: [Color(0xFF1E2A38), Color(0xFF0F1C2E)]),
                    border: Border.all(color: Colors.cyan.withOpacity(0.4), width: 1.5),
                    boxShadow: [
                      BoxShadow(color: Colors.black87, offset: const Offset(6, 6), blurRadius: 16),
                      BoxShadow(color: Colors.cyan.withOpacity(0.3), blurRadius: 24),
                    ],
                  ),
                  child: const TextField(
                    cursorColor: Colors.cyanAccent,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search users...',
                      hintStyle: TextStyle(color: Colors.white38),
                      prefixIcon: Icon(Icons.search, color: Colors.cyanAccent),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Users List
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: firebase.users().orderBy('createdAt', descending: true).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(child: Text('Error loading users', style: TextStyle(color: Colors.redAccent)));
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: Colors.cyanAccent));
                      }

                      final docs = snapshot.data?.docs ?? [];
                      if (docs.isEmpty) {
                        return const Center(
                          child: Text(
                            'No users found',
                            style: TextStyle(color: Colors.white70, fontSize: 18),
                          ),
                        );
                      }

                      return ListView.separated(
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data();
                          final name = (data['name'] ?? 'Unknown') as String;
                          final email = (data['email'] ?? '') as String;
                          final roles = (data['roles'] is List) ? List<String>.from(data['roles']) : <String>[];
                          final role = roles.isNotEmpty ? roles.first : 'User';
                          final isActive = (data['isActive'] ?? true) as bool;

                          final Color glowColor = _getRoleColor(role, isActive);

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0F1C2E), Color(0xFF1E2A38)],
                              ),
                              border: Border.all(color: glowColor.withOpacity(0.6), width: 1.8),
                              boxShadow: [
                                BoxShadow(color: Colors.black87, offset: const Offset(8, 8), blurRadius: 20),
                                BoxShadow(color: glowColor.withOpacity(0.4), offset: const Offset(-4, -4), blurRadius: 16),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(26),
                                onTap: () {
                                  // Navigate to edit user later
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Row(
                                    children: [
                                      // Avatar
                                      Container(
                                        width: 62,
                                        height: 62,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(colors: [glowColor.withOpacity(0.3), glowColor.withOpacity(0.1)]),
                                          borderRadius: BorderRadius.circular(18),
                                          border: Border.all(color: glowColor.withOpacity(0.7), width: 2),
                                        ),
                                        child: Center(
                                          child: Text(
                                            name.split(' ').map((s) => s.isNotEmpty ? s[0].toUpperCase() : '').take(2).join(),
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.w900,
                                              color: glowColor,
                                              shadows: [Shadow(color: glowColor, blurRadius: 12)],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 18),

                                      // Name + Email
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name,
                                              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              email,
                                              style: const TextStyle(fontSize: 14, color: Colors.white60),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      // Role Badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: glowColor.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: glowColor.withOpacity(0.6)),
                                        ),
                                        child: Text(
                                          isActive ? role.toUpperCase() : 'INACTIVE',
                                          style: TextStyle(
                                            color: glowColor,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 12,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Fixed for older Dart versions
  Color _getRoleColor(String role, bool isActive) {
    if (!isActive) return Colors.redAccent;

    switch (role) {
      case 'Driver':
        return const Color(0xFF1DE9B6);
      case 'Sales':
        return const Color(0xFFFF5E78);
      case 'HR':
        return const Color(0xFFA29BFE);
      case 'Admin':
        return Colors.orangeAccent;
      default:
        return const Color(0xFF00E5FF);
    }
  }
}

// Reusable animated button (same as admin screen)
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