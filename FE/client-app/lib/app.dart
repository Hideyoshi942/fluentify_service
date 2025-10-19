import 'package:flutter/material.dart';
import 'config/router.dart';
import 'core/services/navigation_service.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final navigatorKey = GlobalKey<NavigatorState>();

    // Initialize NavigationService
    NavigationService.instance.initialize(navigatorKey);

    return MaterialApp.router(
      routerConfig: AppRouter.createRouter(),
      debugShowCheckedModeBanner: false,
    );
  }
}
