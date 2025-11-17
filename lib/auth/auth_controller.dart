import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart'; // your AppUser or Pigeon mapping if present

class AuthController {
  final FirebaseService _fireService;
  AuthController(this._fireService);

  /// Sign in and return uid on success. Throws on failure.
  Future<String?> signIn(String email, String password) async {
    try {
      final cred = await _fireService.signInWithEmail(email, password);
      final user = cred.user;
      if (user == null) throw Exception('Sign-in failed (no user).');

      // Fetch normalized user data from Firestore (if you store user docs)
      final data = await _fireService.getUserData(user.uid);

      // SAFELY map to your model without assuming a particular structure.
      AppUser? appUser;
      if (data != null) {
        try {
          appUser = AppUser.fromMap(data);
        } catch (e, st) {
          // If mapping fails, log but continue; return uid so app can still proceed.
          // Replace developer.log with your logger if you have one.
          print('AppUser.fromMap failed: $e\n$st');
          appUser = null;
        }
      }

      // Optionally use appUser for in-memory session, etc.
      // For compatibility keep returning uid as before.
      return user.uid;
    } catch (e) {
      // Wrap or rethrow with clearer message if you prefer
      // This avoids type-cast crashes bubbling up raw.
      return Future.error('Login error: ${e.toString()}');
    }
  }

  Future<String?> signUp(String name, String email, String password) async {
    try {
      final cred = await _fireService.createUserWithEmail(email, password);
      final uid = cred.user?.uid;
      if (uid != null) {
        final userMap = {'name': name, 'email': email};
        await _fireService.createUserDoc(uid, userMap);
      }
      return uid;
    } catch (e) {
      return Future.error(e.toString());
    }
  }
}
