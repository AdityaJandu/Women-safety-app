import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:women_safety_app/auth/auth_service.dart';
import 'package:women_safety_app/screens/chat/chat_screen.dart';
import 'package:women_safety_app/utils/colors.dart';
import 'package:women_safety_app/utils/helpers.dart'; // For showSnackBar
import 'package:women_safety_app/widgets/emergency_button.dart';

class ChildHomeScreen extends StatefulWidget {
  const ChildHomeScreen({super.key});

  @override
  State<ChildHomeScreen> createState() => _ChildHomeScreenState();
}

class _ChildHomeScreenState extends State<ChildHomeScreen> {
  final AuthService _authService = AuthService();
  String? _childName;
  String? _parentId;
  String? _parentName;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final uid = _authService.getCurrentUserId();
    if (uid == null) return;

    final snapshot =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (snapshot.exists) {
      final data = snapshot.data()!;
      setState(() {
        _childName = data['name'];
        _parentId = data['parentId'];
      });

      if (_parentId != null) {
        final parentSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(_parentId)
            .get();
        if (parentSnapshot.exists) {
          setState(() {
            _parentName = parentSnapshot.data()!['name'];
          });
        }
      }
    }
  }

  Future<void> _sendSOSLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        showSnackBar(context, "Location services are disabled.");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          showSnackBar(context, "Location permission denied.");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        showSnackBar(context, "Location permission permanently denied.");
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      String locationMessage =
          "🚨 *SOS Alert!*\n\nChild's Location:\nLat: ${position.latitude}, Long: ${position.longitude}\n\n📍 [View on Map](https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude})";

      final childUid = _authService.getCurrentUserId();

      if (_parentId != null && childUid != null) {
        List<String> ids = [childUid, _parentId!];
        ids.sort(); // Sort UIDs alphabetically
        String chatId = ids.join('_');
        final chatDocRef =
            FirebaseFirestore.instance.collection('chats').doc(chatId);

        // Ensure chat document exists (or create it)
        await chatDocRef.set({
          'participants': [childUid, _parentId],
          'lastMessage': locationMessage,
          'lastUpdated': Timestamp.now(),
        }, SetOptions(merge: true));

        // Send message to messages subcollection
        await chatDocRef.collection('messages').add({
          'senderId': childUid,
          'receiverId': _parentId,
          'text': locationMessage,
          'timestamp': Timestamp.now(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Sent successfully."),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        showSnackBar(context, "Unable to send alert. Parent not connected.");
      }
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  String _getChatRoomId(String user1, String user2) {
    return user1.hashCode <= user2.hashCode
        ? '${user1}_$user2'
        : '${user2}_$user1';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(_childName != null ? 'Hi, $_childName!' : 'Child Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await _authService.signOut();
              // AuthGate handles navigation
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text("Emergency Help",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accentColor)),
            const SizedBox(height: 10),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                EmergencyButton(
                    serviceName: "Police",
                    icon: Icons.local_police,
                    phoneNumber: "100",
                    size: 60),
                EmergencyButton(
                    serviceName: "Ambulance",
                    icon: Icons.medical_services,
                    phoneNumber: "108",
                    size: 60),
                EmergencyButton(
                    serviceName: "Fire Dept",
                    icon: Icons.fire_truck,
                    phoneNumber: "101",
                    size: 60),
              ],
            ),
            const SizedBox(height: 30),
            const Text("Connected Parent",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accentColor)),
            const SizedBox(height: 15),
            _parentId == null
                ? Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        "Not connected to a parent yet. Ask your parent to add you using your email.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: AppColors.lightTextColor, fontSize: 15),
                      ),
                    ),
                  )
                : Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.primaryColor.withOpacity(0.2),
                        child: const Icon(Icons.family_restroom,
                            color: AppColors.primaryColor),
                      ),
                      title: Text(_parentName ?? "Loading Parent...",
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text("Tap to chat"),
                      trailing: const Icon(Icons.arrow_forward_ios,
                          size: 16, color: AppColors.lightTextColor),
                      onTap: () {
                        final childUid = _authService.getCurrentUserId();
                        if (childUid != null &&
                            _parentId != null &&
                            _parentName != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                peerId: _parentId!,
                                peerName: _parentName!,
                                currentUserId: childUid,
                              ),
                            ),
                          );
                        } else {
                          showSnackBar(context,
                              "Error starting chat. Parent info missing.");
                        }
                      },
                    ),
                  ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.sos, size: 28),
                label: const Text("Send SOS Alert",
                    style: TextStyle(fontSize: 18)),
                onPressed: _sendSOSLocation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  disabledBackgroundColor: Colors.red[200],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
