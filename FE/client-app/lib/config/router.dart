import '../features/home/presentation/home_screen.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/create_password_screen.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/verify_code_screen.dart';
import '../features/auth/presentation/reset_password_screen.dart';
import '../features/auth/presentation/change_password_screen.dart';
import '../features/learning/presentation/lesson_screen.dart';
import '../features/learning/presentation/lesson_detail_new_screen.dart';
import '../features/learning/presentation/all_courses_screen.dart';
import '../features/learning/presentation/course_detail_screen.dart';

import '../features/learning/presentation/ai_practice_screen.dart';
import '../features/learning/presentation/ai_writing_detail_screen.dart';
import '../features/learning/presentation/ai_writing_history_screen.dart';
import '../features/learning/presentation/ai_speaking_detail_screen.dart';
import '../features/learning/presentation/ai_speaking_history_screen.dart';
import '../features/learning/presentation/ai_pronunciation_detail_screen.dart';
import '../features/learning/presentation/ai_pronunciation_history_screen.dart';
import '../features/learning/presentation/ai_chat_screen.dart';
import '../features/learning/presentation/exam_screen.dart';
import '../features/learning/presentation/exam_detail_screen.dart';
import '../features/learning/presentation/learning_progress_screen.dart';
import '../features/learning/presentation/enrollment_list_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/profile_manage_screen.dart';
import '../core/debug/debug_screen.dart';
import '../core/debug/simple_debug_screen.dart';
import '../features/learning/presentation/language_selection_screen.dart';
import '../features/learning/presentation/placement_test_screen.dart';
import '../features/notification/presentation/notifications_screen.dart';

class AppRouter {
  static GoRouter createRouter() => GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/verify-code',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return VerifyCodeScreen(email: extra?['email'] as String? ?? '');
        },
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ResetPasswordScreen(
            email: extra?['email'] as String? ?? '',
            code: extra?['code'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/create-password',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return CreatePasswordScreen(
            userEmail: extra?['userEmail'] as String?,
            userName: extra?['userName'] as String?,
            serverAuthCode: extra?['serverAuthCode'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/lesson',
        builder: (context, state) => const LessonScreen(),
      ),
      GoRoute(
        path: '/courses',
        builder: (context, state) {
          final section = state.uri.queryParameters['section'] ?? 'all';
          return AllCoursesScreen(initialSection: section);
        },
      ),
      GoRoute(
        path: '/course/:courseId',
        builder: (context, state) {
          final courseId = state.pathParameters['courseId']!;
          return CourseDetailScreen(courseId: courseId);
        },
      ),
      GoRoute(
        path: '/lesson/:lessonId',
        builder: (context, state) {
          final lessonId = state.pathParameters['lessonId']!;
          return LessonDetailNewScreen(lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/ai-practice',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AIPracticeScreen(
            suggestionType: extra?['suggestionType'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/ai-writing-detail',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AIWritingDetailScreen(
            item: extra?['item'] as Map<String, dynamic>? ?? {},
          );
        },
      ),
      GoRoute(
        path: '/ai-writing-history',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AIWritingHistoryScreen(
            conversationId: (extra?['conversationId'] ?? '').toString(),
            title: extra?['title'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/ai-speaking-detail',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AISpeakingDetailScreen(
            item: extra?['item'] as Map<String, dynamic>? ?? {},
          );
        },
      ),
      GoRoute(
        path: '/ai-speaking-history',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AISpeakingHistoryScreen(
            speakingId: (extra?['speakingId'] ?? '').toString(),
            title: extra?['title'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/ai-pronunciation-detail',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AIPronunciationDetailScreen(
            item: extra?['item'] as Map<String, dynamic>? ?? {},
          );
        },
      ),
      GoRoute(
        path: '/ai-pronunciation-history',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AIPronunciationHistoryScreen(
            speakingId: (extra?['speakingId'] ?? '').toString(),
            title: extra?['title'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/ai-chat',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AIChatScreen(lessonData: extra);
        },
      ),
      GoRoute(path: '/exam', builder: (context, state) => const ExamScreen()),
      GoRoute(
        path: '/exam/:examId',
        builder: (context, state) {
          final examId = state.pathParameters['examId']!;
          final examTitle = state.extra as String? ?? 'Bài thi';
          return ExamDetailScreen(examId: examId, examTitle: examTitle);
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/learning-progress',
        builder: (context, state) => const LearningProgressScreen(),
      ),
      GoRoute(
        path: '/enrollments',
        builder: (context, state) {
          final status = state.uri.queryParameters['status'] ?? 'IN_PROGRESS';
          return EnrollmentListScreen(status: status);
        },
      ),
      GoRoute(
        path: '/profile/manage',
        builder: (context, state) => const ProfileManageScreen(),
      ),
      GoRoute(path: '/debug', builder: (context, state) => const DebugScreen()),
      GoRoute(
        path: '/simple-debug',
        builder: (context, state) => const SimpleDebugScreen(),
      ),
      GoRoute(
        path: '/select-language',
        builder: (context, state) => const LanguageSelectionScreen(),
      ),
      GoRoute(
        path: '/placement-test',
        builder: (context, state) => const PlacementTestScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
  );
}
