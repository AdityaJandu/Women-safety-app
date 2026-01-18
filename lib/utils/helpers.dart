import 'package:flutter/material.dart';

// Simple helper to show a SnackBar
void showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating, // Optional: make it float
    ),
  );
}
