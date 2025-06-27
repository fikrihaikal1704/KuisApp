import 'package:bcrypt/bcrypt.dart';

class PasswordService {
  /// Hash a password using bcrypt
  static String hashPassword(String password) {
    return BCrypt.hashpw(password, BCrypt.gensalt());
  }

  /// Verify a password against a hashed password
  static bool verifyPassword(String password, String hashedPassword) {
    return BCrypt.checkpw(password, hashedPassword);
  }

  /// Check if a password meets basic requirements (only minimum length)
  static bool isPasswordValid(String password) {
    // Only check minimum length, no other restrictions
    return password.length >= 6;
  }

  /// Get password validation message
  static String getPasswordValidationMessage(String password) {
    if (password.isEmpty) return '';
    if (password.length < 6) return 'Password minimal 6 karakter';
    return 'Password valid!';
  }
} 