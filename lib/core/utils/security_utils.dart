import 'dart:convert';

import '/core/config/allowed_paths.dart';
import '/core/config/app_logger.dart';
import '/core/config/local_storage.dart';

class SecurityUtils {
  static final _log = AppLogger.getLogger("SecurityUtils");

  static bool isUserLoggedIn() {
    _log.trace("BEGIN:isUserLoggedIn");
    final result =
        AppLocalStorageCached.accessToken?.trim().isNotEmpty == true;
    _log.trace("END:isUserLoggedIn", [result]);
    return result;
  }

  static bool isCurrentUserAdmin() {
    _log.trace("BEGIN:isCurrentUserAdmin");
    final roles = AppLocalStorageCached.roles;
    if (roles != null) {
      var result = roles.contains("ROLE_ADMIN");
      _log.trace("END:isCurrentUserAdmin - {}", [result]);
      return result;
    } else {
      _log.trace("END:isCurrentUserAdmin - roles null");
      return false;
    }
  }

  static bool isTokenExpired() {
    _log.trace("BEGIN:isTokenExpired");

    final token = AppLocalStorageCached.accessToken;
    if (token == null || token.trim().isEmpty) return true;

    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      final normalizedPayload = base64Url.normalize(parts[1]);
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(normalizedPayload)),
      );

      if (payload is! Map || payload['exp'] == null) return true;

      final expiry = (payload['exp'] as num).toInt();
      final expired = DateTime.now().millisecondsSinceEpoch ~/ 1000 >= expiry;
      _log.trace("END:isTokenExpired - {}", [expired]);
      return expired;
    } catch (error, stack) {
      _log.error("END:isTokenExpired - Error parsing token", [error, stack]);
      return true;
    }
  }

  static Future<void> clearAuthSession() async {
    final storage = AppLocalStorage();

    await Future.wait([
      storage.remove(StorageKeys.accessToken.name),
      storage.remove(StorageKeys.loggedUser.name),
      storage.remove(StorageKeys.username.name),
      storage.remove(StorageKeys.roles.name),
    ]);

    await AppLocalStorageCached.loadCache();
  }

  /// Check if the path is allowed
  ///
  /// Some paths are allowed to be accessed without JWT token like login, register, forgot-password, etc.
  static bool isAllowedPath(String path) {
    _log.trace("BEGIN:isAllowedPath", [path]);
    final result = allowedPaths.contains(path);
    _log.trace("END:isAllowedPath", [result]);
    return result;
  }
}
