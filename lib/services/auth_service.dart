import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../core/config.dart';
import '../core/enums.dart';
import '../data/models.dart';

/// Local-first authentication helpers.
///
/// Passwords are never stored in clear text: every account keeps a random salt
/// and a SHA-256 digest of `MyCIC|salt|password`. Demo accounts are migrated on
/// first launch using the shared demo password so existing data keeps working.
class AuthService {
  const AuthService._();

  static const int minPasswordLength = 6;
  static const String _pepper = 'MyCIC::local-auth::v1';

  static String defaultPasswordFor(AppRole role) =>
      AppConfig.demoPasswords[role] ?? '123456';

  static String defaultSaltFor(String userId) => 'mycic::$userId';

  static String hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$_pepper|$salt|$password')).toString();

  static String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static bool verify(AppUser user, String password) {
    final hash = user.passwordHash;
    final salt = user.passwordSalt;
    if (hash == null || hash.isEmpty || salt == null || salt.isEmpty) {
      return password == defaultPasswordFor(user.role);
    }
    return _constantTimeEquals(hash, hashPassword(password, salt));
  }

  /// Adds credentials to legacy users that were created before local auth.
  static AppUser ensureCredentials(AppUser user) {
    if ((user.passwordHash ?? '').isNotEmpty) return user;
    final salt = defaultSaltFor(user.id);
    return user.copyWith(
      passwordSalt: salt,
      passwordHash: hashPassword(defaultPasswordFor(user.role), salt),
      passwordUpdatedAt: DateTime.now(),
    );
  }

  static AppUser withPassword(
    AppUser user,
    String password, {
    bool mustChangePassword = false,
  }) {
    final salt = generateSalt();
    return user.copyWith(
      passwordSalt: salt,
      passwordHash: hashPassword(password, salt),
      passwordUpdatedAt: DateTime.now(),
      mustChangePassword: mustChangePassword,
    );
  }

  static String? validatePassword(String password) {
    if (password.trim().length < minPasswordLength) {
      return 'كلمة المرور يجب أن تكون $minPasswordLength أحرف على الأقل';
    }
    if (password.trim() != password) {
      return 'لا تبدأ كلمة المرور أو تنتهي بمسافات';
    }
    return null;
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}
