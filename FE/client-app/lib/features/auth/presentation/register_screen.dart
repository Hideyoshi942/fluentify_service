import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../domain/user_service.dart';
import '../../../core/utils/validation_utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isLoginMode = false;
  String? _selectedCountry;
  List<Map<String, dynamic>> _countries = [];
  bool _isLoadingCountries = true;
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadCountries() async {
    try {
      final dio = Dio();
      final response = await dio.get(
        'https://restcountries.com/v3.1/all?fields=name,cca2',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        setState(() {
          _countries = data
              .map(
                (country) => {
                  'name': country['name']['common'],
                  'code': country['cca2'],
                },
              )
              .toList();
          _countries.sort((a, b) => a['name'].compareTo(b['name']));
          _isLoadingCountries = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingCountries = false;
      });
      // Handle error silently or show a message
    }
  }

  void _handleRegister() async {
    // Validate form first
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Additional validation
    if (_selectedCountry == null || _selectedCountry!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng chọn quốc gia của bạn'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Call API to register user
      final userResponse = await _userService.registerUser(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        country: _selectedCountry!.trim(),
      );

      setState(() {
        _isLoading = false;
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đăng ký thành công! Chào mừng ${userResponse.username}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        // Inform user to verify email
        await showDialog(
          context: context,
          barrierDismissible: true,
          builder: (ctx) {
            final screenWidth = MediaQuery.of(ctx).size.width;
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Text(
                'Xác thực email',
                style: TextStyle(
                  fontSize: screenWidth * 0.05,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: Text(
                'Chúng tôi đã gửi một email xác thực đến địa chỉ của bạn. Vui lòng kiểm tra hộp thư (hoặc thư rác) và nhấn vào liên kết để xác thực tài khoản.',
                style: TextStyle(fontSize: screenWidth * 0.038, height: 1.4),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Để sau'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF20B2AA),
                  ),
                  child: const Text('Đã hiểu'),
                ),
              ],
            );
          },
        );

        // Clear form
        _usernameController.clear();
        _emailController.clear();
        _passwordController.clear();
        setState(() {
          _selectedCountry = null;
        });

        // After successful registration, start placement flow
        context.go('/select-language');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      // Handle different types of errors
      String errorMessage = 'Đăng ký thất bại';

      if (e.toString().contains('email')) {
        errorMessage = 'Email đã được sử dụng hoặc không hợp lệ';
      } else if (e.toString().contains('username')) {
        errorMessage = 'Tên người dùng đã được sử dụng';
      } else if (e.toString().contains('password')) {
        errorMessage = 'Mật khẩu không đủ mạnh';
      } else if (e.toString().contains('network') ||
          e.toString().contains('connection')) {
        errorMessage = 'Lỗi kết nối. Vui lòng kiểm tra internet và thử lại';
      } else if (e.toString().contains('timeout')) {
        errorMessage = 'Hết thời gian chờ. Vui lòng thử lại';
      } else {
        errorMessage = 'Đăng ký thất bại: ${e.toString()}';
      }

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Thử lại',
              textColor: Colors.white,
              onPressed: () {
                _handleRegister();
              },
            ),
          ),
        );
      }
    }
  }

  void _handleGoogleRegister() async {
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
              content: Text('Đăng ký Google đã bị hủy'),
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
      } else if (result.userResponse != null) {
        // User exists and logged in successfully - navigate to home
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Đăng ký Google thành công! Chào mừng ${result.userResponse!.username}',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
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
            content: Text('Đăng ký Google thất bại: ${e.toString()}'),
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
                      horizontal: screenWidth * 0.06,
                      vertical: screenHeight * 0.02,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: screenHeight * 0.02),

                          // Title only
                          Text(
                            'Chào mừng đến với Fluently!',
                            style: TextStyle(
                              fontSize: screenWidth * 0.05,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1F2937),
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: screenHeight * 0.02),

                          // Login/Register Toggle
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
                                      context.go('/login');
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

                          SizedBox(height: screenHeight * 0.015),

                          // Descriptive Text
                          Text(
                            'Fluently là một ứng dụng học tiếng Anh miễn phí, giúp bạn học tiếng Anh một cách hiệu quả và thú vị.',
                            style: TextStyle(
                              fontSize: screenWidth * 0.032,
                              color: const Color(0xFF6B7280),
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: screenHeight * 0.025),

                          // Username Field
                          _buildInputField(
                            label: 'Tên người dùng',
                            controller: _usernameController,
                            hintText: 'Nhập tên người dùng của bạn',
                            validator: (value) => ValidationUtils.validateName(
                              value,
                              'Tên người dùng',
                            ),
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                          ),

                          SizedBox(height: screenHeight * 0.015),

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

                          SizedBox(height: screenHeight * 0.015),

                          // Password Field
                          _buildPasswordField(
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                          ),

                          SizedBox(height: screenHeight * 0.015),

                          // Country Field
                          _buildCountryField(
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                          ),

                          SizedBox(height: screenHeight * 0.025),

                          // Register Button
                          SizedBox(
                            height: screenHeight * 0.07,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleRegister,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF20B2AA),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: screenWidth * 0.05,
                                          height: screenWidth * 0.05,
                                          child:
                                              const CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                        ),
                                        SizedBox(width: screenWidth * 0.03),
                                        Text(
                                          'Đang đăng ký...',
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.04,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      'Đăng ký',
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

                          SizedBox(height: screenHeight * 0.015),

                          // Register With Google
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
                              onTap: _isLoading ? null : _handleGoogleRegister,
                              borderRadius: BorderRadius.circular(12),
                              child: _isLoading
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: screenWidth * 0.05,
                                          height: screenWidth * 0.05,
                                          child:
                                              const CircularProgressIndicator(
                                                color: Color(0xFF4285F4),
                                                strokeWidth: 2,
                                              ),
                                        ),
                                        SizedBox(width: screenWidth * 0.03),
                                        Text(
                                          'Đang xử lý...',
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.04,
                                            color: const Color(0xFF1F2937),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          'assets/images/google.png',
                                          width: screenWidth * 0.06,
                                          height: screenWidth * 0.06,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Icon(
                                                  Icons.g_mobiledata,
                                                  size: screenWidth * 0.06,
                                                  color: const Color(
                                                    0xFF4285F4,
                                                  ),
                                                );
                                              },
                                        ),
                                        SizedBox(width: screenWidth * 0.03),
                                        Text(
                                          'Đăng ký với Google',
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
            ),
            style: TextStyle(fontSize: screenWidth * 0.035),
            validator: validator,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required double screenWidth,
    required double screenHeight,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPasswordLabel(),
        SizedBox(height: screenHeight * 0.01),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF20B2AA), width: 1),
          ),
          child: TextFormField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            onChanged: (value) {
              setState(() {
                // Trigger rebuild to update password label
              });
            },
            validator: (value) => ValidationUtils.validatePassword(value),
            decoration: InputDecoration(
              hintText: 'Nhập mật khẩu của bạn',
              hintStyle: TextStyle(
                color: const Color(0xFF9CA3AF),
                fontSize: screenWidth * 0.035,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.02,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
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
            style: TextStyle(fontSize: screenWidth * 0.035),
          ),
        ),
      ],
    );
  }

  Widget _buildCountryField({
    required double screenWidth,
    required double screenHeight,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quốc gia',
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
          child: _isLoadingCountries
              ? Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.04,
                    vertical: screenHeight * 0.02,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: screenWidth * 0.04,
                        height: screenWidth * 0.04,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF20B2AA),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Text(
                        'Đang tải quốc gia...',
                        style: TextStyle(
                          color: const Color(0xFF9CA3AF),
                          fontSize: screenWidth * 0.035,
                        ),
                      ),
                    ],
                  ),
                )
              : DropdownButtonFormField<String>(
                  value: _selectedCountry,
                  decoration: InputDecoration(
                    hintText: 'Chọn quốc gia của bạn',
                    hintStyle: TextStyle(
                      color: const Color(0xFF9CA3AF),
                      fontSize: screenWidth * 0.035,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.04,
                      vertical: screenHeight * 0.02,
                    ),
                  ),
                  items: _countries.isNotEmpty
                      ? _countries.map((country) {
                          return DropdownMenuItem<String>(
                            value: country['name']?.toString() ?? '',
                            child: Text(
                              country['name']?.toString() ?? 'Unknown',
                              style: TextStyle(fontSize: screenWidth * 0.035),
                            ),
                          );
                        }).toList()
                      : [
                          DropdownMenuItem<String>(
                            value: '',
                            child: Text(
                              'Không có quốc gia nào',
                              style: TextStyle(fontSize: screenWidth * 0.035),
                            ),
                          ),
                        ],
                  onChanged: (value) {
                    setState(() {
                      _selectedCountry = value;
                    });
                  },
                  validator: (value) =>
                      ValidationUtils.validateRequired(value, 'Quốc gia'),
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    color: const Color(0xFF20B2AA),
                    size: screenWidth * 0.05,
                  ),
                  dropdownColor: Colors.white,
                  style: TextStyle(
                    color: const Color(0xFF1F2937),
                    fontSize: screenWidth * 0.035,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildPasswordLabel() {
    final password = _passwordController.text;
    final screenWidth = MediaQuery.of(context).size.width;

    if (password.isEmpty) {
      return Text(
        'Mật khẩu',
        style: TextStyle(
          fontSize: screenWidth * 0.04,
          color: const Color(0xFF1F2937),
          fontWeight: FontWeight.w500,
        ),
      );
    }

    // Use ValidationUtils to check password strength
    final strength = ValidationUtils.getPasswordStrength(password);

    return Text(
      strength.label.isEmpty ? 'Mật khẩu' : strength.label,
      style: TextStyle(
        fontSize: screenWidth * 0.04,
        color: strength.color,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
