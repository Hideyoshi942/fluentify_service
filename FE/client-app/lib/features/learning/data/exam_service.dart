import 'package:dio/dio.dart';
import '../../../config/http_client.dart';
import '../../../config/configuration.dart';
import '../../../shared/dto/response/exam/exam_detail_response.dart';
import '../../../shared/dto/request/placement/placement_attempt_creation_request.dart';
import '../../../shared/dto/request/placement/placement_attempt_update_request.dart';
import '../../../shared/dto/request/placement/placement_detail_creation_request.dart';
import '../../../shared/dto/response/placement/placement_attempt_response.dart';

class ExamService {
  final Dio _dio = courseServiceClient;

  Future<ExamDetailResponse> getExamDetail(String examId) async {
    try {
      final response = await _dio.get('${ApiConfig.placementGetById}/$examId');

      if (response.statusCode == 200) {
        final data = response.data;
        final result = data is Map<String, dynamic>
            ? (data['result'] as Map<String, dynamic>?)
            : null;

        if (result != null) {
          return ExamDetailResponse.fromJson(result);
        } else {
          throw Exception('Exam not found');
        }
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Failed to get exam detail with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception(
            'Invalid request: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 401) {
          throw Exception('Unauthorized access');
        } else if (statusCode == 404) {
          throw Exception('Exam not found');
        } else {
          throw Exception(
            'Failed to get exam detail: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<PlacementAttemptResponse> createPlacementAttempt(
    PlacementAttemptCreationRequest request,
  ) async {
    try {
      final response = await _dio.post(
        ApiConfig.placementAttemptCreate,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final result = data is Map<String, dynamic>
            ? (data['result'] as Map<String, dynamic>?)
            : null;

        if (result != null) {
          return PlacementAttemptResponse.fromJson(result);
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Failed to create placement attempt with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception(
            'Invalid request: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 401) {
          throw Exception('Unauthorized access');
        } else {
          throw Exception(
            'Failed to create placement attempt: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<PlacementAttemptResponse> updatePlacementAttempt(
    String attemptId,
    PlacementAttemptUpdateRequest request,
  ) async {
    try {
      final response = await _dio.put(
        '${ApiConfig.placementAttemptUpdate}/$attemptId',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // Debug logging
        print('[ExamService] updatePlacementAttempt response: $data');
        print('[ExamService] response type: ${data.runtimeType}');

        // Handle different response formats
        if (data is Map<String, dynamic>) {
          print('[ExamService] data is Map<String, dynamic>');
          print('[ExamService] data keys: ${data.keys.toList()}');

          // Try to get result field first
          final result = data['result'] as Map<String, dynamic>?;
          if (result != null) {
            print('[ExamService] Found result field: $result');
            return PlacementAttemptResponse.fromJson(result);
          }

          // If no result field, try to parse the entire data
          print('[ExamService] No result field, parsing entire data');
          return PlacementAttemptResponse.fromJson(data);
        } else {
          throw Exception(
            'Invalid response format: expected Map<String, dynamic>, got ${data.runtimeType}',
          );
        }
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Failed to update placement attempt with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception(
            'Invalid request: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 401) {
          throw Exception('Unauthorized access');
        } else if (statusCode == 404) {
          throw Exception('Placement attempt not found');
        } else {
          throw Exception(
            'Failed to update placement attempt: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<void> createPlacementDetail(
    PlacementDetailCreationRequest request,
  ) async {
    try {
      print('[ExamService] createPlacementDetail request: ${request.toJson()}');
      final response = await _dio.post(
        ApiConfig.placementDetailCreate,
        data: request.toJson(),
      );
      print('[ExamService] createPlacementDetail response: ${response.data}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Failed to create placement detail with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception(
            'Invalid request: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 401) {
          throw Exception('Unauthorized access');
        } else {
          throw Exception(
            'Failed to create placement detail: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}
