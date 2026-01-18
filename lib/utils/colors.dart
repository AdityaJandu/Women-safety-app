import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryColor =
      Color(0xFFE91E63); // Pinkish - adjust as needed
  static const Color secondaryColor = Color(0xFFFF6F91); // Lighter pink/coral
  static const Color accentColor = Color(0xFF8C1D40); // Darker accent
  static const Color backgroundColor =
      Color(0xFFFFF0F5); // Light pinkish background
  static const Color textFieldBackground =
      Color(0xFFFFFFFF); // White text fields
  static const Color textColor = Color(0xFF333333);
  static const Color lightTextColor = Color(0xFF666666);
  static Color yourMsgColor = Colors.blue.shade300;
  static Color myMsgColor = Colors.green.shade300;

  // Helper to create a MaterialColor swatch from a single color
  static MaterialColor createMaterialColor(Color color) {
    List strengths = <double>[.05];
    Map<int, Color> swatch = {};
    final int r = color.red, g = color.green, b = color.blue;

    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }
    for (var strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    }
    return MaterialColor(color.value, swatch);
  }

  static final MaterialColor primaryMaterialColor =
      createMaterialColor(primaryColor);
}
