import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../config/http_client.dart';
import '../../../shared/dto/request/ai/pronounce_turn_request.dart';
import '../../../shared/dto/response/ai/pronounce_turn_response.dart';
import '../../../config/configuration.dart';
import '../../../shared/dto/response/ai/speaking_history_response.dart';

class AIPronunciationService {
  final Dio _dio = speechVoiceServiceClient;

  /// Submit pronunciation audio for AI evaluation
  Future<PronounceTurnResponse> pronounceWithAi(
    PronounceTurnRequest request,
    String audioFilePath, {
    Uint8List? audioBytes,
  }) async {
    try {
      // Create FormData for multipart request
      final formData = FormData.fromMap({
        'conversationId': request.conversationId,
        if (request.context != null) 'context': request.context,
        if (request.expectedLanguage != null)
          'expectedLanguage': request.expectedLanguage,
      });

      // Add audio file to FormData - prioritize audio bytes
      if (audioBytes != null && audioBytes.isNotEmpty) {
        // Use provided audio bytes directly
        formData.files.add(
          MapEntry(
            'userVoice',
            MultipartFile.fromBytes(audioBytes, filename: 'user_voice.mp3'),
          ),
        );
      } else if (audioFilePath.isNotEmpty) {
        if (audioFilePath.startsWith('http')) {
          // For web URLs, download as bytes
          try {
            final Response<List<int>> resp = await _dio.get(
              audioFilePath,
              options: Options(responseType: ResponseType.bytes),
            );
            if (resp.statusCode == 200 && resp.data != null) {
              formData.files.add(
                MapEntry(
                  'userVoice',
                  MultipartFile.fromBytes(
                    resp.data!,
                    filename: 'user_voice.${_getFileExtension(audioFilePath)}',
                  ),
                ),
              );
            }
          } catch (e) {
            throw Exception('Failed to download audio file: $e');
          }
        } else if (audioFilePath.startsWith('blob:')) {
          if (kIsWeb) {
            // Handle blob URLs on web
            throw Exception('Blob URLs not supported for pronunciation API');
          } else {
            throw Exception('Blob URLs are not expected on non-web platforms');
          }
        } else {
          // For local files - read as bytes and send to backend
          try {
            final file = File(audioFilePath);
            if (await file.exists()) {
              final bytes = await file.readAsBytes();
              formData.files.add(
                MapEntry(
                  'userVoice',
                  MultipartFile.fromBytes(bytes, filename: 'user_voice.mp3'),
                ),
              );
            }
          } catch (e) {
            throw Exception('Failed to read audio file: $e');
          }
        }
      }

      final response = await _dio.post(
        ApiConfig.speakingPronounceAi,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final result = data is Map<String, dynamic>
            ? (data['result'] ?? data)
            : data;

        if (result is Map<String, dynamic>) {
          return PronounceTurnResponse.fromJson(result);
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Failed to submit pronunciation audio with status: ${response.statusCode}',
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
        } else if (statusCode == 413) {
          throw Exception('Audio file too large');
        } else {
          throw Exception(
            'Failed to submit pronunciation audio: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  String _getFileExtension(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    // Map common audio extensions
    switch (extension) {
      case 'webm':
        return 'webm';
      case 'm4a':
        return 'm4a';
      case 'mp3':
        return 'mp3';
      case 'wav':
        return 'wav';
      default:
        return 'mp3'; // Default to MP3
    }
  }

  /// Pronunciation history list by speakingId
  Future<List<SpeakingHistoryResponse>> pronounceHistory(
    String speakingId,
  ) async {
    final response = await _dio.get(
      ApiConfig.pronounceHistory,
      queryParameters: {'speakingId': speakingId},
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
        .map((e) => SpeakingHistoryResponse.fromJson(e))
        .toList();
  }

  /// Pronunciation history detail by id
  Future<SpeakingHistoryResponse> pronounceHistoryGetById(String id) async {
    final response = await _dio.get('${ApiConfig.pronounceHistoryGetById}/$id');
    final data = response.data;
    final dynamic result = data is Map<String, dynamic>
        ? (data['result'] ?? data)
        : data;
    return SpeakingHistoryResponse.fromJson(result as Map<String, dynamic>);
  }
}
