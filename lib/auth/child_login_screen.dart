import 'package:flutter/material.dart';
import 'package:women_safety_app/auth/auth_service.dart';
import 'package:women_safety_app/auth/child_register_screen.dart'; // Link to child register
import 'package:women_safety_app/utils/helpers.dart'; // For showSnackBar
import 'package:women_safety_app/widgets/custom_textfield.dart'; // Reusable TextField
import 'package:women_safety_app/utils/colors.dart'; // App Colors

class ChildLoginScreen extends StatefulWidget {
  const ChildLoginScreen({super.key});

  @override
  State<ChildLoginScreen> createState() => _ChildLoginScreenState();
}

class _ChildLoginScreenState extends State<ChildLoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      showSnackBar(context, "Please fill all fields");
      return;
    }
    setState(() => _isLoading = true);

    final userCredential = await _authService.loginUser(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    // Check role *after* login attempt, before updating loading state fully
    if (userCredential != null) {
      String? role = await _authService.getUserRole(userCredential.user!.uid);

      setState(() => _isLoading = false); // Stop loading indicator here

      if (role == 'child') {
        // Correct role, AuthGate will handle navigation
        if (mounted) {
          // Pop Auth Selection Screen and Login Screen if they are on the stack
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else {
        // Logged in, but wrong role for this screen
        await _authService.signOut(); // Log them out immediately
        if (mounted) {
          showSnackBar(
              context, "Login failed. Account is not registered as a Child.");
        }
      }
    } else {
      // Login failed (invalid credentials, user not found, etc.)
      setState(() => _isLoading = false);
      if (mounted) {
        showSnackBar(context, "Login Failed. Check credentials or register.");
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Child Login")),
      body: Center(
        child: SingleChildScrollView(
          // Prevents overflow
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Simple Icon/Greeting for Child
              const Icon(Icons.child_care,
                  size: 80, color: AppColors.secondaryColor),
              const SizedBox(height: 10),
              const Text(
                "Welcome Back!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor,
                ),
              ),
              const SizedBox(height: 30),
              CustomTextField(
                controller: _emailController,
                hintText: 'Your Email',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                controller: _passwordController,
                hintText: 'Your Password',
                obscureText: true,
                prefixIcon: Icons.lock_outline,
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors
                            .secondaryColor, // Child-specific button color maybe?
                      ),
                      child: const Text('Login'),
                    ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  // Navigate to Child Register Screen
                  Navigator.pushReplacement(
                    // Replace to avoid stacking login/register
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ChildRegisterScreen()),
                  );
                },
                child: const Text(
                  "Don't have an account? Register as Child",
                  style: TextStyle(
                      color: AppColors.primaryColor), // Different link color?
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
