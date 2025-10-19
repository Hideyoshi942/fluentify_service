import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// NavigationService provides global navigation management
class NavigationService {
  static NavigationService? _instance;
  static NavigationService get instance => _instance ??= NavigationService._();

  NavigationService._();

  GlobalKey<NavigatorState>? _navigatorKey;

  /// Initialize NavigationService with navigator key
  void initialize(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
  }

  /// Get current context
  BuildContext? get context => _navigatorKey?.currentContext;

  /// Navigate to login screen
  void goToLogin() {
    final ctx = context;
    if (ctx != null && ctx.mounted) {
      ctx.go('/login');
    }
  }

  /// Navigate to home screen
  void goToHome() {
    final ctx = context;
    if (ctx != null && ctx.mounted) {
      ctx.go('/home');
    }
  }

  /// Navigate to specific route
  void goTo(String route) {
    final ctx = context;
    if (ctx != null && ctx.mounted) {
      ctx.go(route);
    }
  }

  /// Push to specific route
  void pushTo(String route) {
    final ctx = context;
    if (ctx != null && ctx.mounted) {
      ctx.push(route);
    }
  }

  /// Pop current screen
  void pop() {
    final ctx = context;
    if (ctx != null && ctx.mounted) {
      ctx.pop();
    }
  }

  /// Show snackbar
  void showSnackBar(String message, {Color? backgroundColor}) {
    final ctx = context;
    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor ?? Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
