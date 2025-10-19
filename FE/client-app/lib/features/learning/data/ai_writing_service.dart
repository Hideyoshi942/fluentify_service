import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../../../config/http_client.dart';
import '../../../config/configuration.dart';
import '../../../shared/dto/request/ai/chat_with_image_request.dart';
import '../../../shared/dto/response/ai/writing_eval_response.dart';
import '../../../shared/dto/response/ai/writing_turn_response.dart';

class AIWritingService {
  final Dio _dio = aiAssistantServiceClient;

  /// Submit writing task for AI evaluation
  Future<WritingEvalResponse> submitWriting(
    ChatWithImageRequest request,
  ) async {
    try {
      // Create FormData for multipart request
      final formData = FormData.fromMap({
        'question': request.question,
        'message': request.message,
        'conversationId': request.conversationId,
      });

      // Add image if provided
      if (request.imagePath != null && request.imagePath!.isNotEmpty) {
        try {
          // Download image from URL to local file
          final localImagePath = await _downloadImageFromUrl(
            request.imagePath!,
          );
          if (localImagePath != null) {
            final imageFile = File(localImagePath);
            if (await imageFile.exists()) {
              formData.files.add(
                MapEntry(
                  'image',
                  await MultipartFile.fromFile(
                    localImagePath,
                    filename: 'writing_image.jpg',
                  ),
                ),
              );
            }
          }
        } catch (e) {
          // If image download fails, continue without image
          print('Failed to download image: $e');
        }
      }

      final response = await _dio.post(
        ApiConfig.submitWriting,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final result = data is Map<String, dynamic>
            ? (data['result'] ?? data)
            : data;

        return WritingEvalResponse.fromJson(result as Map<String, dynamic>);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Failed to submit writing with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 401) {
          throw Exception('Unauthorized access');
        } else if (statusCode == 400) {
          throw Exception(
            'Invalid request: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 500) {
          throw Exception(
            'Server error: ${data['message'] ?? 'Internal server error'}',
          );
        } else {
          throw Exception(
            'Failed to submit writing: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Download image from URL to local temporary file
  Future<String?> _downloadImageFromUrl(String imageUrl) async {
    try {
      // Create a temporary directory
      final tempDir = await getTemporaryDirectory();
      final fileName =
          'writing_image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final localPath = '${tempDir.path}/$fileName';

      // Download the image
      final response = await _dio.download(imageUrl, localPath);

      if (response.statusCode == 200) {
        return localPath;
      } else {
        return null;
      }
    } catch (e) {
      print('Error downloading image: $e');
      return null;
    }
  }

  /// Get writing history by writingId (conversationId)
  Future<List<WritingTurnResponse>> getWritingHistory(String writingId) async {
    final response = await _dio.get(
      ApiConfig.getWritingHistory,
      queryParameters: {'writingId': writingId},
    );

    final data = response.data;
    final dynamic result = data is Map<String, dynamic>
        ? (data['result'] ?? data)
        : data;

    final List list = (result is List)
        ? result
        : (result is Map<String, dynamic>)
        ? (result['items'] as List? ?? [])
        : const [];

    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => WritingTurnResponse.fromJson(e))
        .toList();
  }

  /// Get writing history turn by id
  Future<WritingTurnResponse> getWritingHistoryById(String id) async {
    final response = await _dio.get('${ApiConfig.getWritingHistoryById}/$id');
    final data = response.data;
    final dynamic result = data is Map<String, dynamic>
        ? (data['result'] ?? data)
        : data;
    return WritingTurnResponse.fromJson(result as Map<String, dynamic>);
  }
}
