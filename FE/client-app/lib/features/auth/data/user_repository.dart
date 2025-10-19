import 'package:dio/dio.dart';
import '../../../shared/dto/request/auth/user_creation_request.dart';
import '../../../shared/dto/response/auth/user_response.dart';
import '../../../shared/dto/response/auth/authentication_token_response.dart';
import '../../../config/configuration.dart';
import 'package:app/config/http_client.dart';

class UserRepository {
  final identityServiceClient = HttpClient(AppConfig.identityApiGateway).dio;

  Future<Map<String, dynamic>> registerUser(UserCreationRequest request) async {
    try {
      final response = await identityServiceClient.post(
        ApiConfig.register,
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Check if response contains token
        if (response.data is Map<String, dynamic> && 
            response.data.containsKey('token')) {
          // Registration with token (auto-login)
          final tokenResponse = AuthenticationTokenResponse.fromJson(response.data);
          final userResponse = await _getUserData(tokenResponse.token);
          
          return {
            'token': tokenResponse.token,
            'user': userResponse,
          };
        } else {
          // Registration without token (need to login separately)
          final userResponse = UserResponse.fromJson(response.data);
          return {
            'user': userResponse,
          };
        }
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Registration failed with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        // Handle specific error responses
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;
        
        if (statusCode == 400) {
          throw Exception('Invalid registration data: ${data['message'] ?? 'Bad request'}');
        } else if (statusCode == 409) {
          throw Exception('User already exists with this email or username');
        } else if (statusCode == 422) {
          throw Exception('Validation error: ${data['message'] ?? 'Invalid data'}');
        } else {
          throw Exception('Registration failed: ${data['message'] ?? 'Unknown error'}');
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<UserResponse> _getUserData(String token) async {
    try {
      final response = await identityServiceClient.get(
        ApiConfig.getMyProfile,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return UserResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to get user data');
      }
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }
}
