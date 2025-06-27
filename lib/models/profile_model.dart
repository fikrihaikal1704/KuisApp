import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileModel {
  final String uid;
  final String username;
  final String email;
  final String avatar;
  final String hashedPassword; // Store hashed password for backup/audit

  ProfileModel({
    required this.uid,
    required this.username,
    required this.email,
    this.avatar = '',
    this.hashedPassword = '',
  });

  // Convert a ProfileModel into a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'avatar': avatar,
      'hashedPassword': hashedPassword,
    };
  }

  // Create a ProfileModel from a Firestore document
  factory ProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProfileModel(
      uid: doc.id,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      avatar: data['avatar'] ?? '',
      hashedPassword: data['hashedPassword'] ?? '',
    );
  }

  ProfileModel copyWith({
    String? uid,
    String? username,
    String? email,
    String? avatar,
    String? hashedPassword,
  }) {
    return ProfileModel(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      hashedPassword: hashedPassword ?? this.hashedPassword,
    );
  }
} 