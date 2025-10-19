import 'package:dio/dio.dart';
import '../../../config/configuration.dart';
import 'package:app/config/http_client.dart';

class AiPracticeRepository {
  final Dio _aiClient = HttpClient(AppConfig.aiAssistantApiGateway).dio;
  final Dio _speechClient = HttpClient(AppConfig.speechVoiceApiGateway).dio;

  Future<List<Map<String, dynamic>>> getAllWritingTasks() async {
    final resp = await _aiClient.get(ApiConfig.getAllWritingTasks);
    final data = resp.data;
    final List list = (data is Map<String, dynamic>)
        ? ((data['result'] as List?) ?? [])
        : (data is List ? data : []);
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> speakingGetAllUser() async {
    final resp = await _speechClient.get(ApiConfig.speakingGetAllUser);
    final data = resp.data;
    final List list = (data is Map<String, dynamic>)
        ? ((data['result'] as List?) ?? [])
        : (data is List ? data : []);
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> pronounceTaskGetAll() async {
    final resp = await _speechClient.get(ApiConfig.pronounceTaskGetAll);
    final data = resp.data;
    final List list = (data is Map<String, dynamic>)
        ? ((data['result'] as List?) ?? [])
        : (data is List ? data : []);
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createWritingTask({
    required String title,
    required String theme,
    required String description,
    required String targetLanguage,
    String? imagePath,
    List<int>? imageBytes,
    String? imageFileName,
  }) async {
    final formData = FormData.fromMap({
      'title': title,
      'theme': theme,
      'description': description,
      'targetLanguage': targetLanguage,
      // createdAt is set by backend to now() per BE contract; omit here
    });

    // Priority 1: explicit bytes (Web-friendly)
    if (imageBytes != null && imageBytes.isNotEmpty) {
      formData.files.add(
        MapEntry(
          'image',
          MultipartFile.fromBytes(
            imageBytes,
            filename: imageFileName ?? 'writing.jpg',
          ),
        ),
      );
    } else if (imagePath != null && imagePath.isNotEmpty) {
      if (imagePath.startsWith('http') || imagePath.startsWith('blob:')) {
        // Download as bytes and attach (supports http/blob urls on Web)
        final Response<List<int>> resp = await _aiClient.get(
          imagePath,
          options: Options(responseType: ResponseType.bytes),
        );
        if (resp.statusCode == 200 && resp.data != null) {
          formData.files.add(
            MapEntry(
              'image',
              MultipartFile.fromBytes(
                resp.data!,
                filename: imageFileName ?? 'writing.jpg',
              ),
            ),
          );
        }
      } else {
        formData.files.add(
          MapEntry(
            'image',
            await MultipartFile.fromFile(
              imagePath,
              filename: imageFileName ?? 'writing.jpg',
            ),
          ),
        );
      }
    }

    final resp = await _aiClient.post(
      ApiConfig.createWritingTask,
      data: formData,
      options: Options(headers: {'Content-Type': 'multipart/form-data'}),
    );

    if (resp.statusCode == 200) {
      final data = resp.data;
      final result = data is Map<String, dynamic>
          ? (data['result'] ?? data)
          : data;
      return (result as Map).cast<String, dynamic>();
    }

    throw DioException(
      requestOptions: resp.requestOptions,
      response: resp,
      message: 'Create writing failed with status: ${resp.statusCode}',
    );
  }
}
