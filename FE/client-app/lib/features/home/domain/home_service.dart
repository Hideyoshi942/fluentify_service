import '../../../shared/dto/response/home/user_progress_response.dart';
import '../../../shared/dto/response/home/recent_activity_response.dart';
import '../../../shared/dto/response/home/achievement_response.dart';
import '../data/home_repository.dart';

class HomeService {
  final HomeRepository _homeRepository;

  HomeService({HomeRepository? homeRepository})
    : _homeRepository = homeRepository ?? HomeRepository();

  /// Get user progress data (streak, XP, level, etc.)
  Future<UserProgressResponse> getUserProgress() async {
    try {
      return await _homeRepository.getUserProgress();
    } catch (e) {
      throw Exception('Failed to get user progress: $e');
    }
  }

  /// Get recent activities
  Future<List<RecentActivityResponse>> getRecentActivities() async {
    try {
      return await _homeRepository.getRecentActivities();
    } catch (e) {
      throw Exception('Failed to get recent activities: $e');
    }
  }

  /// Get user achievements
  Future<List<AchievementResponse>> getAchievements() async {
    try {
      return await _homeRepository.getAchievements();
    } catch (e) {
      throw Exception('Failed to get achievements: $e');
    }
  }

  /// Update daily goal
  Future<void> updateDailyGoal(int minutes) async {
    try {
      await _homeRepository.updateDailyGoal(minutes);
    } catch (e) {
      throw Exception('Failed to update daily goal: $e');
    }
  }

  /// Record learning session
  Future<void> recordLearningSession({
    required int durationMinutes,
    required String activityType,
    double? score,
  }) async {
    try {
      await _homeRepository.recordLearningSession(
        durationMinutes: durationMinutes,
        activityType: activityType,
        score: score,
      );
    } catch (e) {
      throw Exception('Failed to record learning session: $e');
    }
  }
}
