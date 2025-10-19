import 'package:dio/dio.dart';
import '../../../shared/dto/response/home/user_progress_response.dart';
import '../../../shared/dto/response/home/recent_activity_response.dart';
import '../../../shared/dto/response/home/achievement_response.dart';
import '../../../config/configuration.dart';
import '../../../config/http_client.dart';

class HomeRepository {
  final courseServiceClient = HttpClient(AppConfig.courseApiGateway).dio;

  /// Get user progress data
  Future<UserProgressResponse> getUserProgress() async {
    try {
      final response = await courseServiceClient.get('/user/progress');

      if (response.statusCode == 200) {
        return UserProgressResponse.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to get user progress: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 401) {
          throw Exception('Unauthorized - please login again');
        } else if (statusCode == 404) {
          throw Exception('User progress not found');
        } else if (statusCode == 500) {
          throw Exception('Server error - please try again later');
        } else {
          throw Exception(
            'Failed to get user progress: ${data['message'] ?? e.message}',
          );
        }
      } else {
        throw Exception('Network error - please check your connection');
      }
    }
  }

  /// Get recent activities
  Future<List<RecentActivityResponse>> getRecentActivities() async {
    try {
      final response = await courseServiceClient.get('/user/activities/recent');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data
            .map((item) => RecentActivityResponse.fromJson(item))
            .toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to get recent activities: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 401) {
          throw Exception('Unauthorized - please login again');
        } else if (statusCode == 404) {
          throw Exception('No recent activities found');
        } else if (statusCode == 500) {
          throw Exception('Server error - please try again later');
        } else {
          throw Exception(
            'Failed to get recent activities: ${data['message'] ?? e.message}',
          );
        }
      } else {
        throw Exception('Network error - please check your connection');
      }
    }
  }

  /// Get user achievements
  Future<List<AchievementResponse>> getAchievements() async {
    try {
      final response = await courseServiceClient.get('/user/achievements');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((item) => AchievementResponse.fromJson(item)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to get achievements: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 401) {
          throw Exception('Unauthorized - please login again');
        } else if (statusCode == 404) {
          throw Exception('No achievements found');
        } else if (statusCode == 500) {
          throw Exception('Server error - please try again later');
        } else {
          throw Exception(
            'Failed to get achievements: ${data['message'] ?? e.message}',
          );
        }
      } else {
        throw Exception('Network error - please check your connection');
      }
    }
  }

  /// Update daily goal
  Future<void> updateDailyGoal(int minutes) async {
    try {
      final response = await courseServiceClient.put(
        '/user/daily-goal',
        data: {'minutes': minutes},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to update daily goal: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 401) {
          throw Exception('Unauthorized - please login again');
        } else if (statusCode == 400) {
          throw Exception('Invalid daily goal value');
        } else if (statusCode == 500) {
          throw Exception('Server error - please try again later');
        } else {
          throw Exception(
            'Failed to update daily goal: ${data['message'] ?? e.message}',
          );
        }
      } else {
        throw Exception('Network error - please check your connection');
      }
    }
  }

  /// Record learning session
  Future<void> recordLearningSession({
    required int durationMinutes,
    required String activityType,
    double? score,
  }) async {
    try {
      final response = await courseServiceClient.post(
        '/user/sessions',
        data: {
          'durationMinutes': durationMinutes,
          'activityType': activityType,
          'score': score,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to record learning session: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 401) {
          throw Exception('Unauthorized - please login again');
        } else if (statusCode == 400) {
          throw Exception('Invalid session data');
        } else if (statusCode == 500) {
          throw Exception('Server error - please try again later');
        } else {
          throw Exception(
            'Failed to record learning session: ${data['message'] ?? e.message}',
          );
        }
      } else {
        throw Exception('Network error - please check your connection');
      }
    }
  }
}
