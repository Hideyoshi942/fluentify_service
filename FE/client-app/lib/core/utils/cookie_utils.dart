class CookieUtils {
  /// Extract refresh token from Set-Cookie header
  static String? extractRefreshToken(List<String>? cookies) {
    if (cookies == null || cookies.isEmpty) return null;

    for (final cookie in cookies) {
      if (cookie.contains('refreshToken=')) {
        final parts = cookie.split('refreshToken=');
        if (parts.length > 1) {
          // Get the value part and remove any trailing attributes
          final value = parts[1].split(';')[0].trim();
          return value.isNotEmpty ? value : null;
        }
      }
    }
    return null;
  }

  /// Extract any cookie value by name from Set-Cookie header
  static String? extractCookieValue(List<String>? cookies, String cookieName) {
    if (cookies == null || cookies.isEmpty) return null;

    for (final cookie in cookies) {
      if (cookie.contains('$cookieName=')) {
        final parts = cookie.split('$cookieName=');
        if (parts.length > 1) {
          // Get the value part and remove any trailing attributes
          final value = parts[1].split(';')[0].trim();
          return value.isNotEmpty ? value : null;
        }
      }
    }
    return null;
  }
}
