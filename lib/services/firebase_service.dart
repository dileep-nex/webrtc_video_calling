
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../app/models/user_model.dart';

class FirebaseService {
  static FirebaseService? _instance;
  static FirebaseService get instance => _instance ??= FirebaseService._();

  FirebaseService._();

  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  static const String _usersCollection = 'users';
  static const String _callHistoryCollection = 'call_history';

  // Getters
  FirebaseAuth get auth => _auth;
  FirebaseFirestore get firestore => _firestore;
  User? get currentUser => _auth.currentUser;

  // Auth Methods
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Update last login time in Firestore
      if (credential.user != null) {
        await updateUserLastLogin(credential.user!.uid);
      }

      return credential;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Update display name if provided
      if (displayName != null && credential.user != null) {
        await credential.user!.updateDisplayName(displayName);
        await credential.user!.reload();
      }

      return credential;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // User Document Methods
  Future<void> createUserDocument(UserModel user) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .set(user.toMap());
    } catch (e) {
      print('Error creating user document: $e');
      rethrow;
    }
  }

  Future<UserModel?> getUserDocument(String uid) async {
    try {
      final doc = await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting user document: $e');
      return null;
    }
  }

  Future<void> updateUserDocument(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .update({
        ...data,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error updating user document: $e');
      rethrow;
    }
  }

  Future<void> updateUserLastLogin(String uid) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .update({
        'lastLoginAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error updating last login: $e');
    }
  }

  Future<void> deleteUserDocument(String uid) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .delete();
    } catch (e) {
      print('Error deleting user document: $e');
      rethrow;
    }
  }

  // Check if user document exists
  Future<bool> userDocumentExists(String uid) async {
    try {
      final doc = await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .get();
      return doc.exists;
    } catch (e) {
      print('Error checking user document existence: $e');
      return false;
    }
  }

  // Call History Methods
// Call History Methods
  Future<void> saveCallHistory({
    required String roomId,
    required String roomName,
    required String participantName,
    required DateTime startTime,
    required DateTime endTime,
    required int duration, // in seconds
  }) async {
    print("This is roomId: ${roomId}");
    try {
      await _firestore
          .collection(_callHistoryCollection)
          .doc(roomId) // use roomId as document ID
          .set({
        'roomId': roomId,
        'roomName': roomName,
        'participantName': participantName,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'duration': duration,
        'createdAt': DateTime.now().toIso8601String(),
      }); // merge to avoid overwriting other fields
    } catch (e) {
      print('Error saving call history: $e');
    }
  }


  Stream<QuerySnapshot> getCallHistory({int limit = 50}) {
    try {
      return _firestore
          .collection(_callHistoryCollection)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots();
    } catch (e) {
      print('Error getting call history: $e');
      return const Stream.empty();
    }
  }

  Future<void> deleteCallHistory(String roomId) async {
    try {
      await _firestore
          .collection(_callHistoryCollection)
          .doc(roomId)
          .delete();
      print("Call history for room $roomId deleted successfully.");
    } catch (e) {
      print('Error deleting call history: $e');
    }
  }
  // Utility Methods
  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _firestore
        .collection(_usersCollection)
        .doc(uid)
        .snapshots();
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Stream<User?> get userChanges => _auth.userChanges();

  // Batch operations
  Future<void> batchUpdateUsers(List<Map<String, dynamic>> updates) async {
    final batch = _firestore.batch();

    for (final update in updates) {
      final docRef = _firestore
          .collection(_usersCollection)
          .doc(update['uid']);
      batch.update(docRef, update['data']);
    }

    await batch.commit();
  }

  // Error handling helper
  String getFirebaseErrorMessage(FirebaseException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }
}