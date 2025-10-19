import 'package:flutter/material.dart' show BuildContext, CircularProgressIndicator, Column, CrossAxisAlignment, DropdownButtonFormField, DropdownMenuItem, ElevatedButton, Form, FormState, GlobalKey, Icon, IconButton, Icons, InputDecoration, OutlineInputBorder, SizedBox, State, StatefulWidget, Text, TextEditingController, TextFormField, TextInputType, Widget;
import '../../../../core/utils/validation_utils.dart';

class RegisterForm extends StatefulWidget {
  final Function(String username, String email, String password, String country)? onRegister;
  final bool isLoading;

  const RegisterForm({
    super.key,
    this.onRegister,
    this.isLoading = false,
  });

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  String? _selectedCountry;
  List<Map<String, dynamic>> _countries = [];
  bool _isLoadingCountries = true;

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
      // Load countries from a simple list for demo purposes
      setState(() {
        _countries = [
          {'name': 'United States', 'code': 'US'},
          {'name': 'United Kingdom', 'code': 'UK'},
          {'name': 'Canada', 'code': 'CA'},
          {'name': 'Australia', 'code': 'AU'},
          {'name': 'Germany', 'code': 'DE'},
          {'name': 'France', 'code': 'FR'},
          {'name': 'Japan', 'code': 'JP'},
          {'name': 'South Korea', 'code': 'KR'},
          {'name': 'China', 'code': 'CN'},
          {'name': 'India', 'code': 'IN'},
        ];
        _isLoadingCountries = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingCountries = false;
      });
    }
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate() && _selectedCountry != null) {
      widget.onRegister?.call(
        _usernameController.text,
        _emailController.text,
        _passwordController.text,
        _selectedCountry!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Username Field
          TextFormField(
            controller: _usernameController,
            decoration: const InputDecoration(
              labelText: 'Tên người dùng',
              border: OutlineInputBorder(),
            ),
            validator: (value) => ValidationUtils.validateRequired(value, 'Tên người dùng'),
          ),
          
          const SizedBox(height: 16),
          
          // Email Field
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
            validator: (value) => ValidationUtils.validateEmail(value),
          ),
          
          const SizedBox(height: 16),
          
          // Password Field
          TextFormField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              labelText: 'Mật khẩu',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              ),
            ),
            validator: (value) => ValidationUtils.validatePassword(value),
          ),
          
          const SizedBox(height: 16),
          
          // Country Field
          DropdownButtonFormField<String>(
            value: _selectedCountry,
            decoration: const InputDecoration(
              labelText: 'Quốc gia',
              border: OutlineInputBorder(),
            ),
            items: _countries.map((country) {
              return DropdownMenuItem<String>(
                value: country['code'],
                child: Text(country['name']),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCountry = value;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng chọn quốc gia của bạn';
              }
              return null;
            },
          ),
          
          const SizedBox(height: 24),
          
          // Submit Button
          ElevatedButton(
            onPressed: widget.isLoading ? null : _handleSubmit,
            child: widget.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Đăng ký'),
          ),
        ],
      ),
    );
  }
}
