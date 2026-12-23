import '/core/config/allowed_paths.dart';
import '/core/config/app_logger.dart';
import '/core/config/local_storage.dart';

class SecurityUtils {
  static final _log = AppLogger.getLogger("SecurityUtils");

  static bool isUserLoggedIn() {
    _log.trace("BEGIN:isUserLoggedIn");

    final token = AppLocalStorageCached.accessToken;
    final result = token?.trim().isNotEmpty == true && !isTokenExpired();

    _log.trace("END:isUserLoggedIn", [result]);
    return result;
  }

  static bool isCurrentUserAdmin() {
    _log.trace("BEGIN:isCurrentUserAdmin");

    final roles = AppLocalStorageCached.roles;
    final result = roles?.contains("ROLE_ADMIN") ?? false;

    _log.trace("END:isCurrentUserAdmin - {}", [result]);
    return result;
  }

  /// Checks expiry using the expiry timestamp saved when
  /// the OAuth token response was received.
  ///
  /// This works with opaque access tokens as well as JWTs.
  static bool isTokenExpired() {
    _log.trace("BEGIN:isTokenExpired");

    final token = AppLocalStorageCached.accessToken;

    if (token == null || token.trim().isEmpty) {
      return true;
    }

    final expiresAt = AppLocalStorageCached.accessTokenExpiry;

    if (expiresAt == null) {
      _log.trace("END:isTokenExpired - expiry missing");
      return true;
    }

    final expired = !DateTime.now().toUtc().isBefore(
      expiresAt.subtract(const Duration(seconds: 30)),
    );

    _log.trace("END:isTokenExpired - {}", [expired]);

    return expired;
  }

  static Future<void> clearAuthSession() async {
    final storage = AppLocalStorage();

    await Future.wait([
      storage.remove(StorageKeys.accessToken.name),
      storage.remove(StorageKeys.loggedUser.name),
      storage.remove(StorageKeys.username.name),
      storage.remove(StorageKeys.roles.name),
      storage.remove('access_token_expires_at'),
      storage.remove('refresh_token'),
    ]);

    await AppLocalStorageCached.loadCache();
  }

  static bool isAllowedPath(String path) {
    _log.trace("BEGIN:isAllowedPath", [path]);

    final result = allowedPaths.contains(path);

    _log.trace("END:isAllowedPath", [result]);
    return result;
  }
}
