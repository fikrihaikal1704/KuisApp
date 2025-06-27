import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/profile_model.dart';
import 'password_service.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'profile';

  /// Creates a new user profile document in Firestore using the user's UID.
  Future<void> createProfile(ProfileModel profile) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(profile.uid)
          .set(profile.toMap());
    } catch (e) {
      // It's good practice to handle potential errors and log them.
      print('Error creating profile in Firestore: $e');
      // Rethrow the exception to be handled by the provider/UI layer.
      rethrow;
    }
  }

  /// Fetches a user's profile data from Firestore.
  Future<ProfileModel?> getProfile(String uid) async {
    try {
      final docSnapshot = await _firestore.collection(_collectionPath).doc(uid).get();
      if (docSnapshot.exists) {
        return ProfileModel.fromFirestore(docSnapshot);
      }
      return null;
    } catch (e) {
      print('Error getting profile: $e');
      rethrow;
    }
  }

  /// Updates the avatar URL for a specific user.
  Future<void> updateUserAvatar(String uid, String avatarUrl) async {
    try {
      // Use .set with merge: true to create the document if it doesn't exist,
      // or update it if it does. This prevents the 'not-found' error.
      await _firestore
          .collection(_collectionPath)
          .doc(uid)
          .set({'avatar': avatarUrl}, SetOptions(merge: true));
    } catch (e) {
      print('Error updating user avatar: $e');
      rethrow;
    }
  }

  /// Updates the username for a specific user.
  Future<void> updateUsername(String uid, String username) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(uid)
          .set({'username': username}, SetOptions(merge: true));
    } catch (e) {
      print('Error updating username: $e');
      rethrow;
    }
  }

  /// Updates the email for a specific user.
  Future<void> updateEmail(String uid, String email) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(uid)
          .set({'email': email}, SetOptions(merge: true));
    } catch (e) {
      print('Error updating email: $e');
      rethrow;
    }
  }

  /// Updates the hashed password for a specific user.
  Future<void> updateHashedPassword(String uid, String hashedPassword) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(uid)
          .set({'hashedPassword': hashedPassword}, SetOptions(merge: true));
    } catch (e) {
      print('Error updating hashed password: $e');
      rethrow;
    }
  }

  // Future methods for getting or updating the profile can be added here.
} 