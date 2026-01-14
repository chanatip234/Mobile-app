import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Login
  static Future<User?> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return credential.user;
    } catch (e) {
      throw e.toString();
    }
  }

  // Register
  static Future<User?> registerWithEmail(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return credential.user;
    } catch (e) {
      throw e.toString();
    }
  }

  // Logout
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get Current User
  static User? get currentUser => _auth.currentUser;
}
