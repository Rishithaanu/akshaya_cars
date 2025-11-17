import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final FirebaseFirestore _fire = FirebaseFirestore.instance;

  Stream<QuerySnapshot> threads(String uid) {
    return _fire.collection('threads').where('members', arrayContains: uid).snapshots();
  }

  Future<void> sendMessage(String threadId, Map<String, dynamic> message) async {
    await _fire.collection('threads').doc(threadId).collection('messages').add(message);
  }
}
