import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:women_safety_app/utils/colors.dart';
import 'package:women_safety_app/auth/auth_service.dart';
import 'package:women_safety_app/screens/chat/chat_screen.dart';
import 'package:women_safety_app/screens/parent/add_child_screen.dart';
import 'package:women_safety_app/widgets/emergency_button.dart';

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  final AuthService _authService = AuthService();
  String? _parentName;
  List<String> _childrenUids = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final uid = _authService.getCurrentUserId();
    if (uid != null) {
      _authService.getUserStream(uid).listen((snapshot) {
        if (mounted && snapshot.exists && snapshot.data() != null) {
          final data = snapshot.data() as Map<String, dynamic>;
          setState(() {
            _parentName = data['name'] ?? 'Parent';
            // Ensure children is treated as a List<String>
            _childrenUids = List<String>.from(data['children'] ?? []);
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            _parentName != null ? 'Welcome, $_parentName' : 'Parent Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await _authService.signOut();
              // AuthGate will handle navigation
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Emergency Buttons ---
            const Text("Quick Actions",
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
                    phoneNumber: "100"), // Use actual numbers
                EmergencyButton(
                    serviceName: "Ambulance",
                    icon: Icons.medical_services,
                    phoneNumber: "108"),
                EmergencyButton(
                    serviceName: "Fire Dept",
                    icon: Icons.fire_truck,
                    phoneNumber: "101"),
                // Add more buttons if needed (e.g., custom contact)
              ],
            ),
            const SizedBox(height: 30),

            // --- Children List ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("My Children",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accentColor)),
                IconButton(
                  icon: const Icon(Icons.person_add_alt_1,
                      color: AppColors.secondaryColor),
                  tooltip: 'Add Child',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AddChildScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _authService
                    .getChildrenStream(_childrenUids), // Use the fetched UIDs
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                        child:
                            Text('Error loading children: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No children added yet.\nTap the '+' icon to add one.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: AppColors.lightTextColor, fontSize: 16),
                      ),
                    );
                  }

                  final childrenDocs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: childrenDocs.length,
                    itemBuilder: (context, index) {
                      final childData =
                          childrenDocs[index].data() as Map<String, dynamic>;
                      final childName = childData['name'] ?? 'Unknown Child';
                      final childUid = childData['uid']; // Get child UID

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                AppColors.secondaryColor.withOpacity(0.2),
                            child: const Icon(Icons.child_care,
                                color: AppColors.secondaryColor),
                          ),
                          title: Text(childName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(childData['email'] ?? 'No email'),
                          trailing: const Icon(
                            CupertinoIcons.chat_bubble_fill,
                            color: AppColors.secondaryColor,
                          ),
                          onTap: () {
                            final parentUid = _authService.getCurrentUserId();
                            if (parentUid != null && childUid != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    peerId: childUid, // Pass child's UID
                                    peerName: childName,
                                    currentUserId:
                                        parentUid, // Pass parent's UID
                                  ),
                                ),
                              );
                            } else {
                              // Handle error: unable to get IDs
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          "Error starting chat. Please try again.")));
                            }
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
