import 'package:app/config/http_client.dart';
import 'package:dio/dio.dart';
import '../domain/auth_service.dart';
import '../../../shared/dto/request/auth/authentication_request.dart';
import '../../../shared/dto/request/auth/create_password_request.dart';
import '../../../shared/dto/request/auth/is_valid_password_request.dart';
import '../../../shared/dto/response/auth/authentication_token_response.dart';
import '../../../shared/dto/response/auth/user_response.dart';
import '../../../config/configuration.dart';
import '../../../core/utils/cookie_utils.dart';
import '../../../core/storage/local_storage.dart';

class AuthRepository {
  final identityServiceClient = HttpClient(AppConfig.identityApiGateway).dio;

  Future<Map<String, dynamic>> login(
    String email,
    String password, {
    bool rememberMe = false,
  }) async {
    try {
      final request = AuthenticationRequest(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );

      final response = await identityServiceClient.post(
        ApiConfig.login,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final tokenResponse = AuthenticationTokenResponse.fromJson(
          response.data,
        );

        // Get refresh token from cookie
        final cookies = response.headers['set-cookie'];
        final refreshToken = CookieUtils.extractRefreshToken(cookies);

        return {
          'token': tokenResponse.token,
          'expiryTime': tokenResponse.expiryTime,
          'refreshToken': refreshToken,
        };
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Login failed with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 401) {
          throw Exception('Invalid email or password');
        } else if (statusCode == 400) {
          throw Exception(
            'Invalid login data: ${data['message'] ?? 'Bad request'}',
          );
        } else {
          throw Exception(
            'Login failed: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<UserResponse> getUserData(String token) async {
    try {
      final response = await identityServiceClient.get(
        ApiConfig.getMyProfile,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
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

  Future<void> forgotPassword(String email) async {
    try {
      final response = await identityServiceClient.post(
        ApiConfig.forgotPassword,
        data: {'email': email},
      );

      if (response.statusCode != 200) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Forgot password failed with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 404) {
          throw Exception('Email not found');
        } else if (statusCode == 400) {
          throw Exception('Invalid email: ${data['message'] ?? 'Bad request'}');
        } else {
          throw Exception(
            'Forgot password failed: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<void> verifyResetCode(String email, String code) async {
    try {
      final response = await identityServiceClient.post(
        ApiConfig.verifyForgotPasswordCode,
        data: {'email': email, 'code': code},
      );

      if (response.statusCode != 200) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message:
              'Verify reset code failed with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception('Invalid verification code');
        } else if (statusCode == 404) {
          throw Exception('Email not found');
        } else {
          throw Exception(
            'Verify reset code failed: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    try {
      final response = await identityServiceClient.post(
        ApiConfig.resetPassword,
        data: {'email': email, 'code': code, 'newPassword': newPassword},
      );

      if (response.statusCode != 200) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Reset password failed with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception('Invalid data: ${data['message'] ?? 'Bad request'}');
        } else if (statusCode == 404) {
          throw Exception('Email not found');
        } else {
          throw Exception(
            'Reset password failed: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      // Get current token
      final token = await _getCurrentToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await identityServiceClient.post(
        ApiConfig.changePassword,
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode != 200) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Change password failed with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception(
            'Invalid password: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 401) {
          throw Exception('Current password is incorrect');
        } else {
          throw Exception(
            'Change password failed: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<void> logout() async {
    String? accessToken;

    try {
      accessToken = await LocalStorage.getToken();

      // Header: Authorization là tùy chọn (BE có thể không cần)
      final headers = <String, String>{};
      if (accessToken != null && accessToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $accessToken';
      }

      // Body: BE của bạn yêu cầu { token } + refreshToken từ cookie
      final body = <String, dynamic>{};
      if (accessToken != null && accessToken.isNotEmpty) {
        body['token'] = accessToken;
      }

      final resp = await identityServiceClient.post(
        ApiConfig.logout, // ví dụ: '/auth/logout'
        data: body.isEmpty ? null : body,
        options: Options(
          // Nếu bạn có interceptor tự refresh token, đánh dấu để skip
          extra: const {'skipAuth': true},
          headers: headers,
        ),
      );

      // Chấp nhận 200 OK hoặc 204 No Content
      final ok = (resp.statusCode == 200 || resp.statusCode == 204);
      if (!ok) {
        throw DioException(
          requestOptions: resp.requestOptions,
          response: resp,
          message: 'Logout failed with status: ${resp.statusCode}',
        );
      }
    } on DioException catch (e) {
      // Trường hợp thường gặp: 400 do thiếu cookie refreshToken
      // hoặc 401 nếu access token đã hết hạn
      final code = e.response?.statusCode;
      final msg = e.response?.data is Map ? e.response?.data['message'] : null;

      // Dọn client state & báo lỗi rõ ràng
      if (code == 400) {
        throw Exception(
          'Logout failed (400): Missing/invalid refresh cookie? $msg',
        );
      } else if (code == 401) {
        throw Exception('Logout failed (401): Unauthorized.');
      } else {
        throw Exception('Logout failed: ${msg ?? e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    } finally {
      // Dọn local state phía client để chắc chắn “đăng xuất” UI
      await LocalStorage.removeToken();
      await LocalStorage.removeRefreshToken();
    }
  }

  Future<Map<String, dynamic>> refreshToken(String currentToken) async {
    try {
      // Backend expects refresh cookie + body { token }
      // Cookies are handled by CookieManager (mobile) or withCredentials (web)
      final response = await identityServiceClient.post(
        ApiConfig.refreshToken,
        data: {'token': currentToken},
        options: Options(
          // avoid auth interceptor loops if any
          extra: const {'skipAuth': true},
        ),
      );

      if (response.statusCode == 200) {
        final tokenResponse = AuthenticationTokenResponse.fromJson(
          response.data,
        );
        final cookies = response.headers['set-cookie'];
        final newRefreshToken = CookieUtils.extractRefreshToken(cookies);
        return {
          'token': tokenResponse.token,
          'refreshToken': newRefreshToken,
          'expiryTime': tokenResponse.expiryTime,
        };
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Token refresh failed with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 401) {
          throw Exception('Invalid token');
        } else {
          throw Exception(
            'Token refresh failed: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<bool> isValidToken(String token) async {
    try {
      final response = await identityServiceClient.post(
        ApiConfig.isValidToken,
        data: {'token': token},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return data['result']?['valid'] ?? data['valid'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<void> createPasswordForGoogleUser({
    required String email,
    required String password,
    required String serverAuthCode,
  }) async {
    try {
      final request = CreatePasswordRequest(
        email: email,
        password: password,
        serverAuthCode: serverAuthCode,
      );

      final response = await identityServiceClient.post(
        ApiConfig.createPasswordUserGoogle,
        data: request.toJson(),
      );

      if (response.statusCode != 200) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Create password failed with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final data = e.response!.data;

        if (statusCode == 400) {
          throw Exception(
            'Invalid password: ${data['message'] ?? 'Bad request'}',
          );
        } else if (statusCode == 404) {
          throw Exception('User not found');
        } else {
          throw Exception(
            'Create password failed: ${data['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<bool> isValidPassword(String password) async {
    try {
      final request = IsValidPasswordRequest(password: password);

      final response = await identityServiceClient.post(
        ApiConfig.isValidPassword,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return data['isValid'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<String?> _getCurrentToken() async {
    // Get the current token from the auth service
    final authService = AuthService.instance;
    await authService.initialize();
    return authService.authToken;
  }
}
