import 'package:flutter/material.dart';
import 'package:women_safety_app/auth/auth_service.dart';
import 'package:women_safety_app/utils/helpers.dart';
import 'package:women_safety_app/widgets/custom_textfield.dart';

class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key});

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final TextEditingController _childEmailController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _addChild() async {
    if (_childEmailController.text.isEmpty) {
      showSnackBar(context, "Please enter the child's email");
      return;
    }

    final parentUid = _authService.getCurrentUserId();
    if (parentUid == null) {
      showSnackBar(context, "Error: Could not identify parent.");
      return;
    }

    setState(() => _isLoading = true);

    bool success = await _authService.addChildByEmail(
        parentUid, _childEmailController.text.trim());

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        showSnackBar(context, "Child added successfully!");
        Navigator.pop(context); // Go back to parent home
      } else {
        showSnackBar(context,
            "Failed to add child. Ensure email is correct, child is registered, and not already linked.");
      }
    }
  }

  @override
  void dispose() {
    _childEmailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Child")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Enter the email address your child used to register:",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            CustomTextField(
              controller: _childEmailController,
              hintText: "Child's Email Address",
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    icon: const Icon(Icons.person_add),
                    label: const Text('Add Child'),
                    onPressed: _addChild,
                  ),
          ],
        ),
      ),
    );
  }
}
