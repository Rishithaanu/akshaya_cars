import 'dart:convert';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _fire = FirebaseFirestore.instance;

  // Auth helpers
  Future<UserCredential> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<UserCredential> createUserWithEmail(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<void> signOut() => _auth.signOut();

  // Collection reference
  CollectionReference<Map<String, dynamic>> users() => _fire.collection('users');

  Future<void> createUserDoc(String uid, Map<String, dynamic> data) =>
      users().doc(uid).set(data);

  Future<DocumentSnapshot> getUserDocSnapshot(String uid) =>
      users().doc(uid).get();

  /// Vehicles collection helpers (ADDED)
  CollectionReference<Map<String, dynamic>> vehicles() => _fire.collection('vehicles');

  Future<DocumentReference<Map<String, dynamic>>> createVehicle(Map<String, dynamic> data) {
    return vehicles().add(data);
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getVehicle(String id) {
    return vehicles().doc(id).get();
  }

  /// Returns normalized user data as a Map (or null).
  ///
  /// This is defensive: Firestore platform adapters sometimes return
  /// a Map, a List, a QuerySnapshot-like object, or even a JSON string.
  /// We try to normalize to a single Map<String, dynamic> (first element wins).
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final snap = await getUserDocSnapshot(uid);

      // If doc doesn't exist, return null early.
      if (!snap.exists) return null;

      final raw = snap.data();

      // Normal case: DocumentSnapshot.data() returns Map<String, dynamic>
      if (raw == null) return null;
      if (raw is Map<String, dynamic>) return Map<String, dynamic>.from(raw);
      if (raw is Map) return Map<String, dynamic>.from(raw as Map);

      // If we somehow got a QuerySnapshot or a List of docs/rows,
      // try to extract the first element that is a Map.
      if (raw is QuerySnapshot) {
        if (raw.docs.isEmpty) return null;
        final d = raw.docs.first.data();
        if (d is Map<String, dynamic>) return Map<String, dynamic>.from(d);
      }

      if (raw is List) {
        if (raw.isEmpty) return null;
        final first = raw.first;
        if (first is Map<String, dynamic>) return Map<String, dynamic>.from(first);
        if (first is DocumentSnapshot) {
          final d = first.data();
          if (d is Map<String, dynamic>) return Map<String, dynamic>.from(d);
        }
      }

      // If raw is a DocumentSnapshot (sometimes some APIs return it)
      if (raw is DocumentSnapshot) {
        final d = raw.data();
        if (d is Map<String, dynamic>) return Map<String, dynamic>.from(d);
      }

      // If raw is a JSON string, try decode
      if (raw is String) {
        try {
          final decoded = json.decode(raw);
          if (decoded is Map<String, dynamic>) return decoded;
          if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
            return Map<String, dynamic>.from(decoded.first as Map);
          }
        } catch (e) {
          developer.log('getUserData JSON decode failed: $e', name: 'FirebaseService');
        }
      }

      developer.log('getUserData: unexpected data type ${raw.runtimeType}', name: 'FirebaseService');
      return null;
    } catch (e, st) {
      developer.log('getUserData error: $e\n$st', name: 'FirebaseService');
      rethrow;
    }
  }
}
