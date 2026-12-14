import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/auth/sign_in_page.dart';
import 'package:hotel_reservation_app/home_shell.dart';

/// Shows the sign-in page until a user is signed in, then the app.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) return const SignInPage();
        return HomeShell(
          email: user.email ?? '',
          onSignOut: FirebaseAuth.instance.signOut,
        );
      },
    );
  }
}
