import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import '../domain/auth_service.dart';
import '../domain/user_service.dart';
import '../../profile/domain/profile_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      // Add a small delay to show splash screen
      await Future.delayed(const Duration(seconds: 2));
      final auth = AuthService.instance;
      await auth.initialize();
      final hasToken = auth.authToken != null && auth.authToken!.isNotEmpty;
      if (kDebugMode) {
        print('[Splash] initialized. token exists: $hasToken');
        if (hasToken) {
          print(
            '[Splash] token (truncated): '
            '${auth.authToken!.length > 30 ? auth.authToken!.substring(0, 30) + '...' : auth.authToken}',
          );
        }
      }

      if (!hasToken) {
        if (mounted) context.go('/login');
        return;
      }

      // Introspect token; refresh if invalid
      final userService = UserService();
      bool isValid = false;
      try {
        isValid = await userService.isValidToken(auth.authToken!);
        if (kDebugMode) print('[Splash] introspect valid=$isValid');
      } catch (_) {}

      if (!isValid) {
        try {
          if (kDebugMode) print('[Splash] attempting refresh');
          await userService.refreshToken(auth.authToken!);
          await auth.initialize();
          if (kDebugMode) print('[Splash] refresh success');
        } catch (e) {
          // Refresh token expired or failed => force login
          if (kDebugMode) print('[Splash] refresh failed: $e');
          await auth.logout();
          if (mounted) context.go('/login');
          return;
        }
      }

      // Logged in: fetch profile and decide
      try {
        final profile = await ProfileService().getMyProfile();
        if (kDebugMode) {
          print(
            '[Splash] profile loaded. user=${profile.username}, firstPlacementDone=${profile.firstPlacementDone}',
          );
        }
        final needsPlacement = !(profile.firstPlacementDone);
        if (mounted) {
          if (needsPlacement) {
            if (kDebugMode) print('[Splash] redirect -> /select-language');
            context.go('/select-language');
          } else {
            if (kDebugMode) print('[Splash] redirect -> /home');
            context.go('/home');
          }
        }
      } catch (e) {
        if (kDebugMode) print('[Splash] profile load failed: $e');
        if (mounted) context.go('/home');
      }
    } catch (e) {
      // If there's an error, redirect to login
      if (kDebugMode) print('[Splash] fatal error: $e');
      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF20B2AA),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo or icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school,
                size: 60,
                color: Color(0xFF20B2AA),
              ),
            ),

            const SizedBox(height: 32),

            // App name
            const Text(
              'Fluently',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 16),

            // Loading indicator
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            ),

            const SizedBox(height: 24),

            // Loading text
            const Text(
              'Loading...',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
