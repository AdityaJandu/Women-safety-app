import 'package:flutter/material.dart';
import 'package:women_safety_app/utils/colors.dart';
import 'package:women_safety_app/auth/auth_service.dart';
import 'package:women_safety_app/auth/parent_register_screen.dart'; // Link to register
import 'package:women_safety_app/utils/helpers.dart'; // For showSnackBar
import 'package:women_safety_app/widgets/custom_textfield.dart'; // Reusable TextField

class ParentLoginScreen extends StatefulWidget {
  const ParentLoginScreen({super.key});

  @override
  State<ParentLoginScreen> createState() => _ParentLoginScreenState();
}

class _ParentLoginScreenState extends State<ParentLoginScreen> {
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
    setState(() => _isLoading = false);

    if (userCredential != null) {
      // Check if the logged-in user is actually a parent
      String? role = await _authService.getUserRole(userCredential.user!.uid);
      if (role == 'parent') {
        // Navigate to Parent Home only if role matches
        if (mounted) {
          // Pop Auth Selection Screen and Login Screen if they are still on the stack
          Navigator.of(context).popUntil((route) => route.isFirst);
          // AuthGate will handle navigation to the correct home screen now
        }
      } else {
        // Log out user if they logged in via parent screen but aren't a parent
        await _authService.signOut();
        if (mounted) {
          showSnackBar(
              context, "Login failed. Account is not registered as a Parent.");
        }
      }
    } else {
      if (mounted) {
        showSnackBar(context, "Login Failed. Check credentials.");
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
      appBar: AppBar(title: const Text("Parent Login")),
      body: Center(
        child: SingleChildScrollView(
          // Prevents overflow when keyboard appears
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("Welcome Back, Parent!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor)),
              const SizedBox(height: 30),
              CustomTextField(
                controller: _emailController,
                hintText: 'Email',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                controller: _passwordController,
                hintText: 'Password',
                obscureText: true,
                prefixIcon: Icons.lock_outline,
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _login,
                      child: const Text('Login'),
                    ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  // Navigate to Parent Register Screen
                  Navigator.pushReplacement(
                    // Use pushReplacement to avoid stacking login/register
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ParentRegisterScreen()),
                  );
                },
                child: const Text(
                  "Don't have an account? Register as Parent",
                  style: TextStyle(color: AppColors.secondaryColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- ParentRegisterScreen --- (Similar structure, using _authService.registerParent)
// You'll need a Name field as well.

// --- ChildLoginScreen & ChildRegisterScreen ---
// Create these similarly, calling the appropriate AuthService methods (_authService.registerChild)
// and ensuring navigation logic fits the child flow.