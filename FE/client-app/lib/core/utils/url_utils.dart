class UrlUtils {
  /// Converts localhost or 127.0.0.1 URLs to LAN IP for Android emulator compatibility
  static String convertToLanUrl(String url) {
    if (url.isEmpty) return url;

    // Replace localhost with LAN IP
    String convertedUrl = url.replaceAll('localhost', '172.20.10.14');
    convertedUrl = convertedUrl.replaceAll('127.0.0.1', '172.20.10.14');

    return convertedUrl;
  }

  /// Checks if URL contains localhost or 127.0.0.1
  static bool isLocalhostUrl(String url) {
    return url.contains('localhost') || url.contains('127.0.0.1');
  }
}
