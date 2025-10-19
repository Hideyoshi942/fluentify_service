import 'package:app/shared/dto/response/auth/authentication_token_response.dart';

import '../data/user_repository.dart';
import '../data/auth_repository.dart';
import '../domain/auth_service.dart';
import '../domain/google_auth_service.dart';
import '../../../shared/dto/request/auth/user_creation_request.dart';
import '../../../shared/dto/response/auth/user_response.dart';

class UserService {
  final UserRepository _userRepository;
  final AuthRepository _authRepository;
  final AuthService _authService;
  final GoogleAuthService _googleAuthService;

  UserService({
    UserRepository? userRepository,
    AuthRepository? authRepository,
    AuthService? authService,
    GoogleAuthService? googleAuthService,
  }) : _userRepository = userRepository ?? UserRepository(),
       _authRepository = authRepository ?? AuthRepository(),
       _authService = authService ?? AuthService.instance,
       _googleAuthService = googleAuthService ?? GoogleAuthService();

  Future<UserResponse> registerUser({
    required String username,
    required String email,
    required String password,
    required String country,
  }) async {
    // Validate input parameters
    if (username.trim().isEmpty) {
      throw Exception('Username cannot be empty');
    }

    if (email.trim().isEmpty) {
      throw Exception('Email cannot be empty');
    }

    if (password.trim().isEmpty) {
      throw Exception('Password cannot be empty');
    }

    if (country.trim().isEmpty) {
      throw Exception('Country cannot be empty');
    }

    // Create the request DTO
    final request = UserCreationRequest(
      username: username.trim(),
      email: email.trim().toLowerCase(),
      password: password,
      country: country.trim(),
    );

    // Call the repository
    final result = await _userRepository.registerUser(request);

    final user = result['user'] as UserResponse;

    // If registration includes token (auto-login), save it to AuthService
    if (result.containsKey('token')) {
      final token = result['token'] as String;
      final refreshToken = result['refreshToken'] as String?;
      final expiryTime = result['expiryTime'] as DateTime?;

      await _authService.saveAuthData(
        token,
        refreshToken: refreshToken,
        expiryTime: expiryTime,
      );
      await _authService.saveUserData(user);
    }

    return user;
  }

  Future<AuthenticationTokenResponse> loginUser({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    // Validate input parameters
    if (email.trim().isEmpty) {
      throw Exception('Email cannot be empty');
    }

    if (password.trim().isEmpty) {
      throw Exception('Password cannot be empty');
    }

    try {
      // Call the auth repository
      final result = await _authRepository.login(
        email.trim().toLowerCase(),
        password,
        rememberMe: rememberMe,
      );

      final tokenString = result['token'] as String;
      final expiryTime = result['expiryTime'] as DateTime;
      final refreshToken = result['refreshToken'] as String?;

      // Save authentication data with expiry time and refresh token
      await _authService.saveAuthData(
        tokenString,
        refreshToken: refreshToken,
        expiryTime: expiryTime,
      );

      // Fetch and save user data
      try {
        final userData = await _authRepository.getUserData(tokenString);
        await _authService.saveUserData(userData);
      } catch (e) {
        // If we can't fetch user data, that's okay - we still have the token
        // TODO: Implement proper error logging
      }

      // Create AuthenticationTokenResponse
      final tokenResponse = AuthenticationTokenResponse(
        token: tokenString,
        expiryTime: expiryTime,
      );

      return tokenResponse;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<bool> isUserLoggedIn() async {
    final authStatus = await _authService.checkAuthStatus();

    switch (authStatus) {
      case AuthStatus.authenticated:
        return true;
      case AuthStatus.needsRefresh:
        // Try to refresh token
        try {
          await _refreshTokenIfNeeded();
          return true;
        } catch (e) {
          // Refresh failed, user needs to login again
          await _authService.logout();
          return false;
        }
      case AuthStatus.notAuthenticated:
      case AuthStatus.expired:
        return false;
    }
  }

  /// Refresh token if needed
  Future<void> _refreshTokenIfNeeded() async {
    if (!_authService.needsTokenRefresh) return;

    final refreshToken = _authService.refreshToken;
    if (refreshToken == null) {
      throw Exception('No refresh token available');
    }

    try {
      final result = await _authRepository.refreshToken(refreshToken);
      final newToken = result['token'] as String;
      final newRefreshToken = result['refreshToken'] as String?;

      await _authService.updateToken(newToken);

      // Update refresh token if provided
      if (newRefreshToken != null) {
        await _authService.saveAuthData(
          newToken,
          refreshToken: newRefreshToken,
        );
      }
    } catch (e) {
      throw Exception('Token refresh failed: $e');
    }
  }

  UserResponse? getCurrentUser() {
    return _authService.currentUser;
  }

  Future<GoogleSignInResult> signInWithGoogle() async {
    try {
      return await _googleAuthService.signInWithGoogle();
    } catch (e) {
      throw Exception('Google Sign-In failed: $e');
    }
  }

  Future<void> signOutFromGoogle() async {
    try {
      await _googleAuthService.signOut();
    } catch (e) {
      throw Exception('Google Sign-Out failed: $e');
    }
  }

  Future<bool> isGoogleSignedIn() async {
    return await _googleAuthService.isSignedIn();
  }

  Future<void> forgotPassword({required String email}) async {
    // Validate input parameters
    if (email.trim().isEmpty) {
      throw Exception('Email cannot be empty');
    }

    try {
      // Call the auth repository
      await _authRepository.forgotPassword(email.trim().toLowerCase());
    } catch (e) {
      throw Exception('Forgot password failed: $e');
    }
  }

  Future<void> verifyResetCode({
    required String email,
    required String code,
  }) async {
    // Validate input parameters
    if (email.trim().isEmpty) {
      throw Exception('Email cannot be empty');
    }

    if (code.trim().isEmpty) {
      throw Exception('Verification code cannot be empty');
    }

    try {
      // Call the auth repository
      await _authRepository.verifyResetCode(
        email.trim().toLowerCase(),
        code.trim(),
      );
    } catch (e) {
      throw Exception('Verify reset code failed: $e');
    }
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    // Validate input parameters
    if (email.trim().isEmpty) {
      throw Exception('Email cannot be empty');
    }

    if (code.trim().isEmpty) {
      throw Exception('Verification code cannot be empty');
    }

    if (newPassword.trim().isEmpty) {
      throw Exception('New password cannot be empty');
    }

    try {
      // Call the auth repository
      await _authRepository.resetPassword(
        email.trim().toLowerCase(),
        code.trim(),
        newPassword,
      );
    } catch (e) {
      throw Exception('Reset password failed: $e');
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    // Validate input parameters
    if (currentPassword.trim().isEmpty) {
      throw Exception('Current password cannot be empty');
    }

    if (newPassword.trim().isEmpty) {
      throw Exception('New password cannot be empty');
    }

    try {
      // Call the auth repository
      await _authRepository.changePassword(currentPassword, newPassword);
    } catch (e) {
      throw Exception('Change password failed: $e');
    }
  }

  Future<void> logoutUser() async {
    try {
      // Try to notify backend, but don't block logout if it fails
      try {
        await _authRepository.logout();
      } catch (_) {}
      await _authService.logout();
    } catch (e) {
      // Ensure local logout even if API fails
      await _authService.logout();
      // Do not rethrow to avoid UI failure
    }
  }

  Future<Map<String, dynamic>> refreshToken(String currentToken) async {
    try {
      return await _authRepository.refreshToken(currentToken);
    } catch (e) {
      throw Exception('Token refresh failed: $e');
    }
  }

  Future<bool> isValidToken(String token) async {
    try {
      return await _authRepository.isValidToken(token);
    } catch (e) {
      return false;
    }
  }

  Future<void> createPasswordForGoogleUser({
    required String email,
    required String password,
    required String serverAuthCode,
  }) async {
    if (email.trim().isEmpty) {
      throw Exception('Email cannot be empty');
    }

    if (password.trim().isEmpty) {
      throw Exception('Password cannot be empty');
    }

    if (serverAuthCode.trim().isEmpty) {
      throw Exception('Server auth code cannot be empty');
    }

    try {
      await _authRepository.createPasswordForGoogleUser(
        email: email.trim().toLowerCase(),
        password: password,
        serverAuthCode: serverAuthCode,
      );
    } catch (e) {
      throw Exception('Create password failed: $e');
    }
  }

  Future<bool> isValidPassword(String password) async {
    if (password.trim().isEmpty) {
      return false;
    }

    try {
      return await _authRepository.isValidPassword(password);
    } catch (e) {
      return false;
    }
  }
}
