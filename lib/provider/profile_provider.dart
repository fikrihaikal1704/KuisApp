import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/profile_model.dart';
import '../services/profile_service.dart';
import '../services/password_service.dart';

class ProfileProvider with ChangeNotifier {
  final ProfileService _profileService = ProfileService();
  bool _isLoading = false;
  String? _error;

  ProfileModel? _userProfile;
  ProfileModel? get userProfile => _userProfile;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetches the current logged-in user's profile.
  Future<void> fetchCurrentUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return; // No user logged in

    _isLoading = true;
    notifyListeners();

    try {
      _userProfile = await _profileService.getProfile(user.uid);
    } catch (e) {
      _error = "Failed to fetch profile: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Calls the ProfileService to create a new profile in Firestore.
  /// Returns true on success, false on failure.
  Future<bool> createProfile(ProfileModel profile) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _profileService.createProfile(profile);
      _isLoading = false;
      notifyListeners();
      return true; // Indicates success
    } catch (e) {
      _error = 'Failed to create profile: $e';
      _isLoading = false;
      notifyListeners();
      return false; // Indicates failure
    }
  }

  /// Updates the current user's avatar URL.
  Future<bool> updateUserAvatar(String avatarUrl) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _error = "No user logged in to update avatar.";
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      await _profileService.updateUserAvatar(user.uid, avatarUrl);
      // Optimistically update the local profile model
      if (_userProfile != null) {
        _userProfile = _userProfile!.copyWith(avatar: avatarUrl);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update avatar: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Updates the current user's username in Firestore.
  Future<bool> updateUsername(String username) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _error = "No user logged in to update username.";
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      await _profileService.updateUsername(user.uid, username);
      // Optimistically update the local profile model
      if (_userProfile != null) {
        _userProfile = _userProfile!.copyWith(username: username);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update username: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Updates the current user's password in Firebase Auth.
  Future<bool> updatePassword(String newPassword) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _error = "No user logged in to update password.";
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      await user.updatePassword(newPassword);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update password: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Updates both username and password.
  /// Note: Password is updated in both Firebase Authentication and Firestore (hashed)
  /// for backup and audit purposes.
  Future<bool> updateAccountSettings({
    required String username,
    String? newPassword,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _error = "No user logged in to update account settings.";
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      // Update username in Firestore
      await _profileService.updateUsername(user.uid, username);
      
      // Update password in Firebase Auth and Firestore if provided
      if (newPassword != null && newPassword.isNotEmpty) {
        // Validate password (only minimum length)
        if (!PasswordService.isPasswordValid(newPassword)) {
          _error = 'Password minimal 6 karakter';
          _isLoading = false;
          notifyListeners();
          return false;
        }
        
        // Update password in Firebase Auth
        await user.updatePassword(newPassword);
        
        // Hash and store password in Firestore for backup/audit
        String hashedPassword = PasswordService.hashPassword(newPassword);
        await _profileService.updateHashedPassword(user.uid, hashedPassword);
      }

      // Optimistically update the local profile model
      if (_userProfile != null) {
        _userProfile = _userProfile!.copyWith(username: username);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Failed to update account settings';
      
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'Password is too weak. Please choose a stronger password.';
          break;
        case 'requires-recent-login':
          errorMessage = 'For security reasons, please log in again before changing your password.';
          break;
        case 'invalid-credential':
          errorMessage = 'Invalid credentials. Please check your current password.';
          break;
        default:
          errorMessage = 'Authentication error: ${e.message}';
      }
      
      _error = errorMessage;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to update account settings: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
} 