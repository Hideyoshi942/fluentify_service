import 'package:google_sign_in/google_sign_in.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../shared/dto/request/auth/outbound_authentication_mobile_request.dart';
import '../../../shared/dto/response/auth/user_response.dart';
import '../../../config/configuration.dart';
import 'auth_service.dart';

class GoogleSignInResult {
  final UserResponse? userResponse;
  final bool needsPasswordCreation;
  final bool cancelled;
  final String? userEmail;
  final String? userName;
  final String? serverAuthCode;

  GoogleSignInResult({
    this.userResponse,
    this.needsPasswordCreation = false,
    this.cancelled = false,
    this.userEmail,
    this.userName,
    this.serverAuthCode,
  });
}

class GoogleAuthService {
  static final GoogleAuthService _instance = GoogleAuthService._internal();
  factory GoogleAuthService() => _instance;
  GoogleAuthService._internal();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // For Android, we don't need to specify clientId as it will be read from google-services.json
    // For web, we use the clientId from OAuthConfig
    clientId: kIsWeb ? OAuthConfig.clientId : null,
    scopes: ['email', 'profile'],
  );

  final Dio _dio = Dio();
  final AuthService _authService = AuthService.instance;

  Future<GoogleSignInResult> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      print('googleUser: ${googleUser?.toString()}');

      if (googleUser == null) {
        // User cancelled the sign-in
        return GoogleSignInResult(cancelled: true);
      }

      // Get server auth code
      final String? serverAuthCode = googleUser.serverAuthCode;

      if (serverAuthCode == null) {
        throw Exception('Failed to get server auth code');
      }

      final request = OutboundAuthenticationMobileRequest(
        name: googleUser.displayName ?? '',
        email: googleUser.email,
        photoUrl: googleUser.photoUrl ?? '',
      );

      // Call backend API for outbound authentication
      final authResponse = await _dio.post(
        '${AppConfig.identityApiGateway}/auth/outbound/authentication/mobile',
        options: Options(headers: {'Content-Type': 'application/json'}),
        data: request.toJson(),
      );

      if (authResponse.statusCode != 200) {
        throw Exception('Outbound authentication failed');
      }

      // Get token from outbound authentication response
      final authData = authResponse.data;
      final result = authData['result'] as Map<String, dynamic>?;
      final token = result?['token'] as String?;

      if (token == null) {
        throw Exception('No token received from outbound authentication');
      }

      // Call API to check if user has password
      final passwordCheckResponse = await _dio.post(
        '${AppConfig.identityApiGateway}${ApiConfig.isValidPassword}',
        data: {'email': googleUser.email},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (passwordCheckResponse.statusCode == 200) {
        final data = passwordCheckResponse.data;

        final result = data['result'] as Map<String, dynamic>?;
        final isValid = result?['valid'] as bool? ?? false;
        print('isValid: ${isValid}');

        if (isValid) {
          // User has valid password - redirect to home
          // Save authentication data with the token we got from outbound auth
          await _authService.saveAuthData(token);

          return GoogleSignInResult(needsPasswordCreation: false);
        } else {
          // User doesn't have valid password - redirect to create password page
          return GoogleSignInResult(
            needsPasswordCreation: true,
            userEmail: googleUser.email,
            userName: googleUser.displayName,
            serverAuthCode: serverAuthCode,
          );
        }
      } else {
        throw Exception('Password check failed');
      }
    } catch (e) {
      if (e is DioException) {
        if (e.response?.statusCode == 404) {
          // User doesn't exist - need to create new account
          final GoogleSignInAccount? googleUser = _googleSignIn.currentUser;
          return GoogleSignInResult(
            needsPasswordCreation: true,
            userEmail: googleUser?.email,
            userName: googleUser?.displayName,
            serverAuthCode: googleUser?.serverAuthCode,
          );
        }
        throw Exception('API Error: ${e.response?.data ?? e.message}');
      }
      throw Exception('Google Sign-In failed: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _authService.logout();
    } catch (e) {
      throw Exception('Google Sign-Out failed: $e');
    }
  }

  Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }

  GoogleSignInAccount? getCurrentGoogleUser() {
    return _googleSignIn.currentUser;
  }
}
