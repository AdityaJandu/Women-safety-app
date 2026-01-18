import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user UID
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // Get user role
  Future<String?> getUserRole(String uid) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return (doc.data() as Map<String, dynamic>)['role'];
      }
      return null;
    } catch (e) {
      debugPrint("Error getting user role: $e");
      return null;
    }
  }

  // Register Parent
  Future<UserCredential?> registerParent(
      String email, String password, String name) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Store additional user info in Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'email': email,
        'name': name,
        'role': 'parent',
        'createdAt': Timestamp.now(),
        'children': [], // Initialize empty list of children UIDs
        'fcmToken': null, // Initialize FCM token field
      });
      // await saveFcmToken(userCredential.user!.uid); // Now handled by AuthGate
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint("Parent Registration Error: ${e.message}");
      return null;
    } catch (e, s) {
      debugPrint("Generic Error during Parent Registration: $e\n$s");
      return null;
    }
  }

  // Register Child
  Future<UserCredential?> registerChild(
      String email, String password, String name) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Store additional user info in Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'email': email,
        'name': name,
        'role': 'child',
        'createdAt': Timestamp.now(),
        'parentId': null, // Initially no parent linked
        'fcmToken': null, // Initialize FCM token field
      });
      // await saveFcmToken(userCredential.user!.uid); // Now handled by AuthGate
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint("Child Registration Error: ${e.message}");
      return null;
    } catch (e, s) {
      debugPrint("Generic Error during Child Registration: $e\n$s");
      return null;
    }
  }

  // Login User
  Future<UserCredential?> loginUser(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // await saveFcmToken(userCredential.user!.uid); // Now handled by AuthGate
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint("Login Error: ${e.message}");
      return null;
    } catch (e, s) {
      debugPrint("Generic Error during Login: $e\n$s");
      return null;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    // Optional: Remove FCM token on sign out? Decide based on your logic.
    final uid = getCurrentUserId();
    if (uid != null) {
      await _firestore.collection('users').doc(uid).update({'fcmToken': null});
    }
    await _auth.signOut();
  }

  // --- Parent Specific Functions ---

  // Add Child (Example: Find by email and link)
  Future<bool> addChildByEmail(String parentUid, String childEmail) async {
    try {
      QuerySnapshot childQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: childEmail)
          .where('role', isEqualTo: 'child')
          .limit(1)
          .get();

      if (childQuery.docs.isEmpty) {
        debugPrint("Child not found or not registered as a child.");
        return false;
      }

      DocumentSnapshot childDoc = childQuery.docs.first;
      String childUid = childDoc.id;
      Map<String, dynamic> childData = childDoc.data() as Map<String, dynamic>;

      if (childData['parentId'] != null) {
        debugPrint("Child already linked to a parent.");
        return false;
      }

      return await _firestore.runTransaction((transaction) async {
        DocumentReference parentRef =
            _firestore.collection('users').doc(parentUid);
        DocumentReference childRef =
            _firestore.collection('users').doc(childUid);

        transaction.update(parentRef, {
          'children': FieldValue.arrayUnion([childUid])
        });
        transaction.update(childRef, {'parentId': parentUid});

        return true; // Success
      });
    } catch (e) {
      debugPrint("Error adding child: $e");
      return false;
    }
  }

  // --- Firestore Data Fetching ---
  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  Stream<QuerySnapshot> getChildrenStream(List<String> childrenUids) {
    if (childrenUids.isEmpty) {
      return const Stream.empty();
    }
    return _firestore
        .collection('users')
        .where('uid', whereIn: childrenUids)
        .snapshots();
  }
}
