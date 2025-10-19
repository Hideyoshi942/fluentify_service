import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../shared/dto/response/auth/user_response.dart';
import '../../../core/storage/local_storage.dart';

/// AuthService for managing user authentication
/// Handles login, logout, and user session management

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _tokenExpiryKey = 'token_expiry';
  static const String _userKey = 'user_data';

  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService._();

  AuthService._();

  UserResponse? _currentUser;
  String? _authToken;
  String? _refreshToken;
  DateTime? _tokenExpiry;
  bool _isInitialized = false;

  UserResponse? get currentUser => _currentUser;
  String? get authToken => _authToken;
  String? get refreshToken => _refreshToken;
  DateTime? get tokenExpiry => _tokenExpiry;

  bool get isLoggedIn => _authToken != null && _currentUser != null;
  bool get hasValidToken => _authToken != null && _isTokenValid();
  bool get hasRefreshToken => _refreshToken != null;

  /// Initialize the auth service by loading stored data
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      // Load auth token
      _authToken = prefs.getString(_tokenKey);

      // Load refresh token
      _refreshToken =
          prefs.getString(_refreshTokenKey) ??
          await LocalStorage.getRefreshToken();

      // Load token expiry
      final expiryString = prefs.getString(_tokenExpiryKey);
      if (expiryString != null) {
        _tokenExpiry = DateTime.parse(expiryString);
      }

      // Load user data
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        final userMap = json.decode(userJson) as Map<String, dynamic>;
        _currentUser = UserResponse.fromJson(userMap);
      }

      _isInitialized = true;
    } catch (e) {
      // If there's an error loading data, clear stored data
      await clearAuthData();
    }
  }

  /// Save authentication data
  Future<void> saveAuthData(
    String token, {
    String? refreshToken,
    DateTime? expiryTime,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save token
      await prefs.setString(_tokenKey, token);
      _authToken = token;

      // Save refresh token if provided
      if (refreshToken != null) {
        await prefs.setString(_refreshTokenKey, refreshToken);
        await LocalStorage.setRefreshToken(refreshToken);
        _refreshToken = refreshToken;
      }

      // Save token expiry if provided
      if (expiryTime != null) {
        await prefs.setString(_tokenExpiryKey, expiryTime.toIso8601String());
        _tokenExpiry = expiryTime;
      }
    } catch (e) {
      throw Exception('Failed to save authentication data: $e');
    }
  }

  /// Save user data
  Future<void> saveUserData(UserResponse user) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save user data
      await prefs.setString(_userKey, json.encode(user.toJson()));

      _currentUser = user;
    } catch (e) {
      throw Exception('Failed to save user data: $e');
    }
  }

  /// Clear authentication data
  Future<void> clearAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Remove stored data
      await prefs.remove(_tokenKey);
      await prefs.remove(_refreshTokenKey);
      await prefs.remove(_tokenExpiryKey);
      await prefs.remove(_userKey);

      // Also clear from LocalStorage
      await LocalStorage.removeToken();
      await LocalStorage.removeRefreshToken();

      _authToken = null;
      _refreshToken = null;
      _tokenExpiry = null;
      _currentUser = null;
    } catch (e) {
      throw Exception('Failed to clear authentication data: $e');
    }
  }

  /// Logout user
  Future<void> logout() async {
    await clearAuthData();
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    if (!_isInitialized) {
      await initialize();
    }
    return isLoggedIn;
  }

  /// Check if token is valid (not expired)
  bool _isTokenValid() {
    if (_tokenExpiry == null) return false;
    return DateTime.now().isBefore(_tokenExpiry!);
  }

  /// Check if token is expired
  bool get isTokenExpired {
    if (_tokenExpiry == null) return true;
    return DateTime.now().isAfter(_tokenExpiry!);
  }

  /// Check if token needs refresh (expires within 5 minutes)
  bool get needsTokenRefresh {
    if (_tokenExpiry == null) return true;
    final fiveMinutesFromNow = DateTime.now().add(const Duration(minutes: 5));
    return fiveMinutesFromNow.isAfter(_tokenExpiry!);
  }

  /// Update token after refresh
  Future<void> updateToken(String newToken, {DateTime? newExpiry}) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(_tokenKey, newToken);
      await LocalStorage.setToken(newToken);
      _authToken = newToken;

      if (newExpiry != null) {
        await prefs.setString(_tokenExpiryKey, newExpiry.toIso8601String());
        _tokenExpiry = newExpiry;
      }
    } catch (e) {
      throw Exception('Failed to update token: $e');
    }
  }

  /// Check authentication status with token validation
  Future<AuthStatus> checkAuthStatus() async {
    if (!_isInitialized) {
      await initialize();
    }

    // No token at all
    if (_authToken == null) {
      return AuthStatus.notAuthenticated;
    }

    // Token is valid
    if (_isTokenValid()) {
      return AuthStatus.authenticated;
    }

    // Token is expired but we have refresh token
    if (hasRefreshToken) {
      return AuthStatus.needsRefresh;
    }

    // Token is expired and no refresh token
    return AuthStatus.expired;
  }
}

enum AuthStatus { notAuthenticated, authenticated, needsRefresh, expired }
