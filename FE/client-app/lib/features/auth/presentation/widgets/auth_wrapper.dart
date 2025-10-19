import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../domain/user_service.dart';
import '../../../../shared/dto/response/auth/user_response.dart';

class AuthWrapper extends StatefulWidget {
  final Widget child;
  
  const AuthWrapper({
    super.key,
    required this.child,
  });

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final UserService _userService = UserService();
  bool _isLoading = true;
  bool _isAuthenticated = false;
  UserResponse? _currentUser;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      final isLoggedIn = await _userService.isUserLoggedIn();
      final currentUser = _userService.getCurrentUser();
      
      setState(() {
        _isAuthenticated = isLoggedIn;
        _currentUser = currentUser;
        _isLoading = false;
      });

      // Navigate based on authentication status
      if (mounted) {
        if (_isAuthenticated) {
          context.go('/home');
        } else {
          context.go('/login');
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isAuthenticated = false;
      });
      
      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return widget.child;
  }
}
