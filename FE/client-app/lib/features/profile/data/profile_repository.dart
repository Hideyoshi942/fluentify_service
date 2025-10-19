import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/config/http_client.dart';
import 'package:app/core/storage/local_storage.dart';
import '../../../shared/dto/request/user/update_profile_request.dart';
import '../../../shared/dto/response/user/user_profile_response.dart';
import '../../../config/configuration.dart';

class ProfileRepository {
  // Use authenticated client with interceptor to attach Authorization header
  final Dio _dio = identityServiceClient;

  Future<UserProfileResponse> getMyProfile() async {
    try {
      final token = await LocalStorage.getToken();
      final response = await _dio.get(
        '${AppConfig.identityApiGateway}${ApiConfig.getMyProfile}',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      if (response.statusCode == 200) {
        return UserProfileResponse.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to get profile with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 401) {
          throw Exception('Unauthorized access');
        } else if (statusCode == 404) {
          throw Exception('Profile not found');
        } else {
          throw Exception(
            'Failed to get profile: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<UserProfileResponse> updateMyProfile(
    UpdateProfileRequest request,
  ) async {
    try {
      final token = await LocalStorage.getToken();
      final response = await _dio.put(
        '${AppConfig.identityApiGateway}${ApiConfig.updateMyProfile}',
        data: request.toJson(),
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return UserProfileResponse.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Failed to update profile with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception(
            'Invalid profile data: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 401) {
          throw Exception('Unauthorized access');
        } else if (statusCode == 422) {
          throw Exception(
            'Validation error: ${data['message'] ?? 'Invalid data'}',
          );
        } else {
          throw Exception(
            'Failed to update profile: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> updateMyProfileAvatar(String imagePath) async {
    try {
      final formData = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(imagePath),
      });

      final token = await LocalStorage.getToken();
      final response = await _dio.put(
        '${AppConfig.identityApiGateway}${ApiConfig.updateMyProfileAvatar}',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data['avatarUrl'] ?? '';
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Failed to update avatar with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception(
            'Invalid image file: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 401) {
          throw Exception('Unauthorized access');
        } else if (statusCode == 413) {
          throw Exception('Image file too large');
        } else {
          throw Exception(
            'Failed to update avatar: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<String> updateMyProfileAvatarFile(XFile file) async {
    try {
      MultipartFile avatarPart;
      if (kIsWeb) {
        final bytes = await file.readAsBytes();
        avatarPart = MultipartFile.fromBytes(bytes, filename: file.name);
      } else {
        avatarPart = await MultipartFile.fromFile(
          file.path,
          filename: file.name,
        );
      }

      final formData = FormData.fromMap({'avatar': avatarPart});

      final token = await LocalStorage.getToken();
      final response = await _dio.put(
        '${AppConfig.identityApiGateway}${ApiConfig.updateMyProfileAvatar}',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data['avatarUrl'] ?? '';
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Failed to update avatar with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception(
            'Invalid image file: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 401) {
          throw Exception('Unauthorized access');
        } else if (statusCode == 413) {
          throw Exception('Image file too large');
        } else {
          throw Exception(
            'Failed to update avatar: ${data['message'] ?? 'Unknown error'}',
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
