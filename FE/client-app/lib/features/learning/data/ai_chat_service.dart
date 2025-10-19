import 'package:app/shared/dto/request/ai/chat_with_image_request.dart';
import 'package:dio/dio.dart';
import '../../../config/configuration.dart';
import '../../../config/http_client.dart';
import '../../../shared/dto/request/ai/chat_request.dart';
import '../../../shared/dto/response/ai/chat_response.dart';

class AIChatService {
  final Dio _client;

  AIChatService({Dio? client})
    : _client = client ?? HttpClient(AppConfig.courseApiGateway).dio;

  /// Chat với AI Assistant
  Future<ChatResponse> chatWithAI(ChatRequest request) async {
    try {
      final response = await _client.post(
        ApiConfig.aiAssistantChat,
        data: request.toJson(),
      );

      final data = response.data;

      if (data is Map<String, dynamic>) {
        return ChatResponse.fromJson(data);
      }

      throw Exception('Failed to get AI response');
    } catch (e) {
      throw Exception('Error chatting with AI: $e');
    }
  }

  Future askAi(ChatWithImageRequest req) async {
    try {
      final response = await _client.post(
        ApiConfig.aiAssistantChat,
        data: req.toJson(),
      );
      final data = response.data;

      if (data is Map<String, dynamic>) {
        return ChatResponse.fromJson(data);
      }

      throw Exception('Failed to get AI response');
    } catch (e) {
      throw Exception('Error chatting with AI: $e');
    }
  }
}
