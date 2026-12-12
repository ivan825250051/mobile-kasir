import 'package:bcrypt/bcrypt.dart';

class PasswordUtil {
  static const int _bcryptCost = 12;

  static bool isHashed(String? password) {
    if (password == null || password.isEmpty) return false;
    return password.startsWith(r'$2a$') ||
        password.startsWith(r'$2b$') ||
        password.startsWith(r'$2y$');
  }

  static String hashPassword(String plainPassword) {
    final salt = BCrypt.gensalt(logRounds: _bcryptCost);
    return BCrypt.hashpw(plainPassword, salt);
  }

  static String hashIfNeeded(String password) {
    if (password.isEmpty || isHashed(password)) return password;
    return hashPassword(password);
  }

  static bool verifyPassword(String? inputPassword, String? dbPassword) {
    if (inputPassword == null || dbPassword == null) return false;
    if (isHashed(dbPassword)) {
      try {
        final normalized = dbPassword.startsWith(r'$2y$')
            ? '\$2a\$${dbPassword.substring(4)}'
            : dbPassword;
        return BCrypt.checkpw(inputPassword, normalized);
      } catch (_) {
        return false;
      }
    }
    return inputPassword == dbPassword;
  }
}
