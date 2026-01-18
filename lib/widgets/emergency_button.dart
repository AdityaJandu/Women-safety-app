import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:women_safety_app/utils/colors.dart';
import 'package:women_safety_app/utils/helpers.dart';

class EmergencyButton extends StatelessWidget {
  final String serviceName;
  final IconData icon;
  final String phoneNumber;
  final double size;

  const EmergencyButton({
    super.key,
    required this.serviceName,
    required this.icon,
    required this.phoneNumber,
    this.size = 70.0, // Default size
  });

  Future<void> _makePhoneCall(BuildContext context, String phoneNumber) async {
    try {
      await FlutterPhoneDirectCaller.callNumber(phoneNumber);
      showSnackBar(context, "Calling now!");
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // Use InkWell for tap effect
      onTap: () => _makePhoneCall(context, phoneNumber),
      borderRadius: BorderRadius.circular(15), // Match container shape
      child: Container(
        width: size,
        height: size + 20, // Make slightly taller for text
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: AppColors.primaryColor,
                size: size * 0.5), // Adjust icon size relative to button
            const SizedBox(height: 5),
            Text(
              serviceName,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: size * 0.15,
                  color: AppColors.textColor,
                  fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
