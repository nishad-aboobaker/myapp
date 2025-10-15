
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:secure_video_call/models/user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<AppUser?> get user {
    return _auth.authStateChanges().map((firebaseUser) {
      if (firebaseUser == null) {
        return null;
      }
      // For anonymous users, you can decide what to store.
      // UID is the most important part.
      return AppUser(uid: firebaseUser.uid, email: 'anonymous');
    });
  }

  Future<AppUser?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        return null;
      }

      return AppUser(uid: firebaseUser.uid, email: 'anonymous');
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }

  Future<void> signOut() async {
    // For anonymous auth, signing out deletes the user.
    // You might want to handle this differently depending on your app's logic.
    await _auth.signOut();
  }
}
