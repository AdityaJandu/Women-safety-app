import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:women_safety_app/auth/auth_selection_screen.dart';
import 'package:women_safety_app/auth/auth_service.dart';
import 'package:women_safety_app/screens/child/child_home_screen.dart';
import 'package:women_safety_app/screens/parent/parent_home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService(); // Instantiate once

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // User is not logged in
        if (!snapshot.hasData) {
          return const AuthSelectionScreen();
        }

        // User is logged in, determine role
        final user = snapshot.data!;
        return FutureBuilder<String?>(
          // Prevent future from re-running on every rebuild using a key or state
          // For simplicity here, we rely on StreamBuilder re-triggering it appropriately
          key: ValueKey(user.uid), // Add key to help FutureBuilder
          future: authService.getUserRole(user.uid),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (roleSnapshot.hasError || !roleSnapshot.hasData) {
              // Handle error or missing role - log out for safety
              debugPrint(
                  "Error fetching role or role not found for ${user.uid}. Logging out.");
              WidgetsBinding.instance.addPostFrameCallback((_) {
                authService.signOut(); // Log out if role cannot be determined
              });
              return const AuthSelectionScreen(); // Show auth selection again
            }

            final role = roleSnapshot.data!;

            if (role == 'parent') {
              return const ParentHomeScreen();
            } else if (role == 'child') {
              return const ChildHomeScreen();
            } else {
              // Fallback or handle unexpected role
              debugPrint(
                  "Unexpected user role '$role' for ${user.uid}. Logging out.");
              WidgetsBinding.instance.addPostFrameCallback((_) {
                authService.signOut();
              });
              return const AuthSelectionScreen();
            }
          },
        );
      },
    );
  }
}
