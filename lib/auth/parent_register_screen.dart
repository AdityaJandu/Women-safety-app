import 'package:flutter/material.dart';
import 'package:women_safety_app/auth/auth_service.dart';
import 'package:women_safety_app/auth/parent_login_screen.dart'; // Link back to login
import 'package:women_safety_app/utils/helpers.dart'; // For showSnackBar
import 'package:women_safety_app/widgets/custom_textfield.dart'; // Reusable TextField
import 'package:women_safety_app/utils/colors.dart'; // App Colors

class ParentRegisterScreen extends StatefulWidget {
  const ParentRegisterScreen({super.key});

  @override
  State<ParentRegisterScreen> createState() => _ParentRegisterScreenState();
}

class _ParentRegisterScreenState extends State<ParentRegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController(); // Added for confirmation
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _register() async {
    // Basic validation
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      showSnackBar(context, "Please fill all fields");
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      showSnackBar(context, "Passwords do not match");
      return;
    }
    // Could add more robust password validation (length, complexity) here

    setState(() => _isLoading = true);

    final userCredential = await _authService.registerParent(
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _nameController.text.trim(), // Pass name to AuthService
    );

    setState(() => _isLoading = false);

    if (userCredential != null) {
      // Registration successful
      if (mounted) {
        showSnackBar(context, "Registration Successful!");
        // AuthGate will handle navigation to the correct home screen after registration
        // Pop until the first route (AuthSelectionScreen or initial route)
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } else {
      // Registration failed (AuthService handles specific error logging)
      if (mounted) {
        showSnackBar(context,
            "Registration Failed. Please try again (check email format or if email already exists).");
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Parent Registration")),
      body: Center(
        child: SingleChildScrollView(
          // Prevents overflow
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Create Parent Account",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor,
                ),
              ),
              const SizedBox(height: 30),
              CustomTextField(
                controller: _nameController,
                hintText: 'Full Name',
                keyboardType: TextInputType.name,
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                controller: _emailController,
                hintText: 'Email Address',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                controller: _passwordController,
                hintText: 'Password (min. 6 characters)',
                obscureText: true,
                prefixIcon: Icons.lock_outline,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                controller: _confirmPasswordController,
                hintText: 'Confirm Password',
                obscureText: true,
                prefixIcon: Icons.lock_reset_outlined,
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _register,
                      child: const Text('Register'),
                    ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  // Navigate back to Parent Login Screen
                  Navigator.pushReplacement(
                    // Replace to avoid stacking register/login
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ParentLoginScreen()),
                  );
                },
                child: const Text(
                  "Already have an account? Login",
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
