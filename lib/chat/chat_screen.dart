// lib/chat/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Adjust the collection name to whatever you actually use
    final Stream<QuerySnapshot<Map<String, dynamic>>> stream =
    FirebaseFirestore.instance.collection('threads').snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final snap = snapshot.data;
          if (snap == null || snap.docs.isEmpty) {
            return const Center(child: Text('No threads yet'));
          }

          // docs is List<QueryDocumentSnapshot<Map<String, dynamic>>>
          final docs = snap.docs;

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data(); // Map<String, dynamic>

              final title = data['title']?.toString() ?? 'Thread';
              final lastMessage = data['lastMessage']?.toString() ?? '';
              final subtitle = lastMessage.isNotEmpty ? lastMessage : 'No messages';

              return ListTile(
                title: Text(title),
                subtitle: Text(subtitle),
                onTap: () {
                  // navigate to thread details...
                },
              );
            },
          );
        },
      ),
    );
  }
}
