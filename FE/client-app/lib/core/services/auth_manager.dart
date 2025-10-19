import 'package:flutter/material.dart';
import '../../features/auth/domain/auth_service.dart';
import '../storage/local_storage.dart';
import 'navigation_service.dart';

/// AuthManager handles automatic logout when refresh token expires
class AuthManager {
  static AuthManager? _instance;
  static AuthManager get instance => _instance ??= AuthManager._();

  AuthManager._();

  final AuthService _authService = AuthService.instance;
  final NavigationService _navigationService = NavigationService.instance;

  /// Handle automatic logout when refresh token expires
  Future<void> handleTokenExpired() async {
    try {
      // Clear all authentication data
      await _authService.clearAuthData();
      await LocalStorage.removeToken();
      await LocalStorage.removeRefreshToken();

      // Navigate to login screen
      _navigationService.goToLogin();

      // Show notification to user
      _navigationService.showSnackBar(
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        backgroundColor: Colors.orange,
      );
    } catch (e) {
      // If there's an error, still try to navigate to login
      _navigationService.goToLogin();
    }
  }

  /// Handle logout manually
  Future<void> logout() async {
    try {
      await _authService.clearAuthData();
      await LocalStorage.removeToken();
      await LocalStorage.removeRefreshToken();

      _navigationService.goToLogin();
    } catch (e) {
      // Force navigation to login even if there's an error
      _navigationService.goToLogin();
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    try {
      final authStatus = await _authService.checkAuthStatus();
      return authStatus == AuthStatus.authenticated;
    } catch (e) {
      return false;
    }
  }
}
