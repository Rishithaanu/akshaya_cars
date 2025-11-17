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
      backgroundColor: const Color(0xFFF4F8FB),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF6BA7FF), Color(0xFF3D6BFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(26), bottomRight: Radius.circular(26)),
              ),
              child: Row(
                children: [
                  Material(color: Colors.transparent, child: InkWell(onTap: () => Navigator.pop(context), borderRadius: BorderRadius.circular(30), child: const Padding(padding: EdgeInsets.all(8.0), child: Icon(Icons.arrow_back, color: Colors.white, size: 26)))),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Users', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800))),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/add_user'),
                      borderRadius: BorderRadius.circular(32),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(32), border: Border.all(color: Colors.white.withOpacity(0.22))),
                        child: const Text('Add User', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Search bar (visual only - you can wire to a real filter later)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 14, offset: const Offset(0, 6))]),
                child: const TextField(
                  cursorColor: Color(0xFF3D6BFF),
                  decoration: InputDecoration(prefixIcon: Icon(Icons.search, color: Color(0xFF95A1B3)), hintText: 'Search users', border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 16)),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // LIST: StreamBuilder reading users collection in real-time
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: firebase.users().orderBy('createdAt', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

                    final docs = snapshot.data?.docs ?? [];
                    if (docs.isEmpty) return const Center(child: Text('No users found'));

                    return ListView.separated(
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      padding: const EdgeInsets.only(bottom: 20, top: 4),
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final data = doc.data();
                        final name = (data['name'] ?? '') as String;
                        final email = (data['email'] ?? '') as String;
                        final roles = (data['roles'] is List) ? List<String>.from(data['roles']) : <String>[];
                        final role = roles.isNotEmpty ? roles.first : 'User';
                        final isActive = (data['isActive'] ?? true) as bool;

                        Color badgeBg;
                        Color badgeText;
                        if (!isActive) {
                          badgeBg = const Color(0xFFFFEEEE);
                          badgeText = const Color(0xFFB84A4A);
                        } else {
                          switch (role) {
                            case 'Driver':
                              badgeBg = const Color(0xFFDFF8F0);
                              badgeText = const Color(0xFF18794E);
                              break;
                            case 'Sales':
                              badgeBg = const Color(0xFFDFF5F8);
                              badgeText = const Color(0xFF0B6C6C);
                              break;
                            case 'HR':
                              badgeBg = const Color(0xFFEDE9FF);
                              badgeText = const Color(0xFF5B46C8);
                              break;
                            default:
                              badgeBg = const Color(0xFFE8F2FF);
                              badgeText = const Color(0xFF2B78F6);
                          }
                        }

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              // Optional: navigate to edit screen with doc.id
                            },
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 18, offset: const Offset(0, 8))]),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(color: const Color(0xFFF0F6FF), borderRadius: BorderRadius.circular(12)),
                                    child: Center(child: Text(name.split(' ').map((s) => s.isNotEmpty ? s[0] : '').take(2).join(), style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2B78F6)))),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F2540))),
                                      const SizedBox(height: 6),
                                      Text(email, style: const TextStyle(fontSize: 14, color: Color(0xFF6B7A8A)), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    ]),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(16)), child: Text(isActive ? role : 'Inactive', style: TextStyle(color: badgeText, fontWeight: FontWeight.w700))),
                                ],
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
    );
  }
}
