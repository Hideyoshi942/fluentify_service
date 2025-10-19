import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../domain/user_service.dart';
import 'widgets/register_form.dart';

class ExampleRegisterScreen extends StatefulWidget {
  const ExampleRegisterScreen({super.key});

  @override
  State<ExampleRegisterScreen> createState() => _ExampleRegisterScreenState();
}

class _ExampleRegisterScreenState extends State<ExampleRegisterScreen> {
  final UserService _userService = UserService();
  bool _isLoading = false;

  Future<void> _handleRegister(
    String username,
    String email,
    String password,
    String country,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userResponse = await _userService.registerUser(
        username: username,
        email: email,
        password: password,
        country: country,
      );

      setState(() {
        _isLoading = false;
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đăng ký thành công! Chào mừng ${userResponse.username}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
        
        // Navigate to home screen
        context.go('/home');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đăng ký thất bại: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng ký người dùng'),
        backgroundColor: const Color(0xFF20B2AA),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Tạo tài khoản của bạn',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Vui lòng điền vào biểu mẫu bên dưới để tạo tài khoản của bạn',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF6B7280),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Expanded(
              child: RegisterForm(
                onRegister: _handleRegister,
                isLoading: _isLoading,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go('/login'),
              child: const Text(
                'Đã có tài khoản? Đăng nhập',
                style: TextStyle(
                  color: Color(0xFF20B2AA),
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
