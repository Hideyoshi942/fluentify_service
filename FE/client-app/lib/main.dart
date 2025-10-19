import 'package:app/app.dart';
import 'package:flutter/material.dart';
import 'features/auth/domain/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize AuthService to load stored authentication data
  await AuthService.instance.initialize();

  runApp(const MyApp());
}
