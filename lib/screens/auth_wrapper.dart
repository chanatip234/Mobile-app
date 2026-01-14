import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main_navigation.dart'; // ✅ import main_navigation.dart
import 'login_screen.dart'; // ✅ import login screen ด้วย

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        } else if (snapshot.hasData) {
          return MainNavigation(); // ✅ ถ้ามี user -> เข้า MainNavigation
        } else {
          return LoginScreen(); // ❌ ถ้าไม่มี user -> ไป Login
        }
      },
    );
  }
}
