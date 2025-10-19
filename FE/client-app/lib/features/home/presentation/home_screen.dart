import '../../auth/domain/user_service.dart';
// Removed user progress import
import 'package:flutter/material.dart';
import '../../../config/http_client.dart';
import '../../../config/configuration.dart';
import '../../../shared/widgets/bottom_navigation.dart';
import 'widgets/home_header.dart';
import 'widgets/quick_actions.dart';
// Removed DailyGoalCard import
import 'widgets/current_lesson_card.dart';
import 'widgets/ai_assistant_card.dart';
// Removed ProgressOverview widget import
// Removed AchievementsSection widget import
// Removed RecentActivities widget import

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  final UserService _userService = UserService();

  String userName = "Người dùng";
  String currentLanguage = "Tiếng Anh";
  int currentStreak = 0;
  int totalXP = 0;
  String currentLevel = "Sơ cấp";


  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      // Load user profile data
      final currentUser = _userService.getCurrentUser();
      if (currentUser != null) {
        setState(() {
          userName = currentUser.username;
        });
      }

      // Load user progress data from API
      await _loadUserProgress();
    } catch (e) {
      // TODO: Implement proper error handling
    }
  }

  Future<void> _loadUserProgress() async {
    try {
      // Removed language stats loading flag

      // Load profile for learningStreak
      int streak = currentStreak;
      try {
        final resp = await identityServiceClient.get(ApiConfig.getMyProfile);
        final data = resp.data;
        if (data is Map<String, dynamic>) {
          final result = (data['result'] as Map<String, dynamic>?) ?? data;
          final ls = result['learningStreak'];
          if (ls is int) {
            streak = ls;
          } else if (ls is String) {
            final parsed = int.tryParse(ls);
            if (parsed != null) streak = parsed;
          }
        }
      } catch (_) {}

      setState(() {
        currentStreak = streak;
      });
    } catch (e) {
      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không thể tải dữ liệu: ${e.toString()}'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Thử lại',
              textColor: Colors.white,
              onPressed: () {
                _loadUserProgress();
              },
            ),
          ),
        );
      }
    }
  }

  // Removed _buildLoadingCard; language stats section deleted

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  HomeHeader(
                    userName: userName,
                    currentLanguage: currentLanguage,
                    currentStreak: currentStreak,
                    totalXP: totalXP,
                    currentLevel: currentLevel,
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const QuickActions(),
                        const SizedBox(height: 24),
                        const CurrentLessonCard(),
                        const SizedBox(height: 24),
                        const AIAssistantCard(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentRoute: '/home'),
    );
  }
}
