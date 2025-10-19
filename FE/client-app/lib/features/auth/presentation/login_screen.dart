import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../domain/user_service.dart';
import '../../../core/utils/validation_utils.dart';
import '../../profile/domain/profile_service.dart';
import '../domain/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isLoginMode = true;
  bool _rememberMe = false;
  final UserService _userService = UserService();
  final ProfileService _profileService = ProfileService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        await _userService.loginUser(
          email: _emailController.text,
          password: _passwordController.text,
          rememberMe: _rememberMe,
        );

        // After login, verify token and fetch profile to decide redirect
        String? token = AuthService.instance.authToken;
        bool valid = false;
        try {
          if (token != null && token.isNotEmpty) {
            valid = await _userService.isValidToken(token);
          }
        } catch (_) {}

        bool goPlacement = false;
        try {
          final profile = await _profileService.getMyProfile();
          // If firstPlacementDone is false or missing, go to placement
          goPlacement = !(profile.firstPlacementDone);
        } catch (_) {}

        setState(() {
          _isLoading = false;
        });

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng nhập thành công!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (valid && goPlacement) {
            context.go('/select-language');
          } else {
            context.go('/home');
          }
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Đăng nhập thất bại: ${e.toString()}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }

  void _handleGoogleLogin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _userService.signInWithGoogle();

      setState(() {
        _isLoading = false;
      });

      if (result.cancelled) {
        // User cancelled the sign-in
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng nhập Google đã bị hủy'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      if (result.needsPasswordCreation) {
        // User needs to create password - navigate to create password screen
        if (mounted) {
          context.go(
            '/create-password',
            extra: {
              'userEmail': result.userEmail,
              'userName': result.userName,
              'serverAuthCode': result.serverAuthCode,
            },
          );
        }
      } else {
        // User exists and logged in successfully - navigate to home
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng nhập Google thành công!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );

          context.go('/home');
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đăng nhập Google thất bại: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.06, // 6% of screen width
                      vertical: screenHeight * 0.02, // 2% of screen height
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Flexible spacing
                          SizedBox(height: screenHeight * 0.03),

                          // Welcome Text - Responsive font size
                          Text(
                            'Chào mừng đến với Fluently!',
                            style: TextStyle(
                              fontSize:
                                  screenWidth * 0.06, // 6% of screen width
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1F2937),
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: screenHeight * 0.025),

                          // Login/Register Toggle - Responsive height
                          Container(
                            height: screenHeight * 0.06,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(
                                screenHeight * 0.03,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _isLoginMode = true;
                                      });
                                    },
                                    child: Container(
                                      height: screenHeight * 0.06,
                                      decoration: BoxDecoration(
                                        color: _isLoginMode
                                            ? const Color(0xFF20B2AA)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(
                                          screenHeight * 0.03,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Đăng nhập',
                                          style: TextStyle(
                                            color: _isLoginMode
                                                ? Colors.white
                                                : const Color(0xFF20B2AA),
                                            fontWeight: FontWeight.w600,
                                            fontSize: screenWidth * 0.04,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _isLoginMode = false;
                                      });
                                      context.go('/register');
                                    },
                                    child: Container(
                                      height: screenHeight * 0.06,
                                      decoration: BoxDecoration(
                                        color: !_isLoginMode
                                            ? const Color(0xFF20B2AA)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(
                                          screenHeight * 0.03,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Đăng ký',
                                          style: TextStyle(
                                            color: !_isLoginMode
                                                ? Colors.white
                                                : const Color(0xFF20B2AA),
                                            fontWeight: FontWeight.w600,
                                            fontSize: screenWidth * 0.04,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.02),

                          // Descriptive Text - Responsive font size
                          Text(
                            'Fluently là một ứng dụng học tiếng Anh miễn phí, giúp bạn học tiếng Anh một cách hiệu quả và thú vị.',
                            style: TextStyle(
                              fontSize: screenWidth * 0.035,
                              color: const Color(0xFF6B7280),
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: screenHeight * 0.03),

                          // Email Field
                          _buildInputField(
                            label: 'Email',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            hintText: 'Nhập email của bạn',
                            validator: (value) =>
                                ValidationUtils.validateEmail(value),
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                          ),

                          SizedBox(height: screenHeight * 0.02),

                          // Password Field
                          _buildInputField(
                            label: 'Mật khẩu',
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            hintText: 'Nhập mật khẩu của bạn',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Vui lòng nhập mật khẩu';
                              }
                              return null;
                            },
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: const Color(0xFF6B7280),
                                size: screenWidth * 0.05,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.015),

                          // Remember Me and Forgot Password
                          Row(
                            children: [
                              // Remember Me Checkbox
                              Row(
                                children: [
                                  Checkbox(
                                    value: _rememberMe,
                                    onChanged: (value) {
                                      setState(() {
                                        _rememberMe = value ?? false;
                                      });
                                    },
                                    activeColor: const Color(0xFF20B2AA),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  Text(
                                    'Nhớ tôi',
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.035,
                                      color: const Color(0xFF1F2937),
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              // Forgot Password
                              GestureDetector(
                                onTap: () {
                                  context.go('/forgot-password');
                                },
                                child: Text(
                                  'Quên mật khẩu?',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.035,
                                    color: const Color(0xFF1F2937),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: screenHeight * 0.03),

                          // Login Button
                          SizedBox(
                            height: screenHeight * 0.07,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF20B2AA),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? SizedBox(
                                      width: screenWidth * 0.06,
                                      height: screenWidth * 0.06,
                                      child: const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Đăng nhập',
                                      style: TextStyle(
                                        fontSize: screenWidth * 0.045,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.015),

                          // Or continue with
                          Text(
                            'Hoặc tiếp tục với',
                            style: TextStyle(
                              fontSize: screenWidth * 0.035,
                              color: const Color(0xFF6B7280),
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: screenHeight * 0.02),

                          // Login With Google
                          Container(
                            height: screenHeight * 0.07,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                                width: 1,
                              ),
                            ),
                            child: InkWell(
                              onTap: _isLoading ? null : _handleGoogleLogin,
                              borderRadius: BorderRadius.circular(12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/google.png',
                                    width: screenWidth * 0.06,
                                    height: screenWidth * 0.06,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        Icons.g_mobiledata,
                                        size: screenWidth * 0.06,
                                        color: const Color(0xFF4285F4),
                                      );
                                    },
                                  ),
                                  SizedBox(width: screenWidth * 0.03),
                                  Text(
                                    'Tiếp tục với Google',
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.04,
                                      color: const Color(0xFF1F2937),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Flexible spacing at bottom
                          SizedBox(height: screenHeight * 0.02),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required String? Function(String?) validator,
    required double screenWidth,
    required double screenHeight,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: screenWidth * 0.04,
            color: const Color(0xFF1F2937),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: screenHeight * 0.01),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF20B2AA), width: 1),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                color: const Color(0xFF9CA3AF),
                fontSize: screenWidth * 0.035,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.02,
              ),
              suffixIcon: suffixIcon,
            ),
            style: TextStyle(fontSize: screenWidth * 0.035),
            validator: validator,
          ),
        ),
      ],
    );
  }
}
