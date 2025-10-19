import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:dio/dio.dart';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'http_adapter.dart';
import 'configuration.dart';

// ---- App configs & utils của bạn (giữ nguyên import cũ nếu khác đường dẫn) ----
import '../core/storage/local_storage.dart';
import '../core/services/auth_manager.dart';

class HttpClient {
  final Dio dio;
  final CookieJar? _cookieJar;
  bool _isRefreshing = false;
  final List<void Function(String?)> _pending = [];

  HttpClient(String baseUrl)
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {'Content-Type': 'application/json'},
        ),
      ),
      _cookieJar = kIsWeb ? null : CookieJar() {
    // 1) Cấu hình adapter theo platform (Web: withCredentials)
    configureDioAdapter(dio);

    if (!kIsWeb) {
      // Non-web: để CookieJar quản lý cookie tự động
      dio.interceptors.add(CookieManager(_cookieJar!));
    }

    // 2) Interceptor gắn Authorization & xử lý 401 -> refresh
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Đính kèm access token nếu có
          final accessToken = await LocalStorage.getToken();
          if (accessToken != null && accessToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          }

          // KHÔNG tự gắn refreshToken vào header Cookie nữa
          // Web: trình duyệt tự lo. Non-web: CookieJar lo.

          handler.next(options);
        },

        onError: (error, handler) async {
          final req = error.requestOptions;

          // Bỏ qua nếu:
          // - request được đánh dấu skipAuth
          // - không phải 401
          // - hoặc đã retry rồi
          if (req.extra['skipAuth'] == true ||
              error.response?.statusCode != 401 ||
              req.extra['retry'] == true) {
            return handler.reject(error);
          }
          req.extra['retry'] = true;

          try {
            // Nếu đang refresh: xếp hàng đợi, tới lượt sẽ nhận token mới
            if (_isRefreshing) {
              final newToken = await _queue();
              if (newToken != null) {
                req.headers['Authorization'] = 'Bearer $newToken';
              }
              final retried = await dio.fetch(req);
              return handler.resolve(retried);
            }

            _isRefreshing = true;

            // 3) Tạo authDio KHÔNG interceptor để gọi refresh
            final authDio = Dio(
              BaseOptions(baseUrl: AppConfig.identityApiGateway),
            );
            configureDioAdapter(authDio);
            if (!kIsWeb) {
              // non-web cũng chia sẻ CookieJar để gửi refresh cookie đúng domain/path
              if (_cookieJar != null) {
                authDio.interceptors.add(CookieManager(_cookieJar));
              }
            }

            // 4) Refresh THẲNG sau khi 401 (không introspect)
            // Backend expects refresh cookie + body { token }
            final currentAccessToken = await LocalStorage.getToken();
            final refreshResp = await authDio.post(
              ApiConfig.refreshToken,
              data: {
                if (currentAccessToken != null && currentAccessToken.isNotEmpty)
                  'token': currentAccessToken,
              },
              options: Options(
                extra: const {'skipAuth': true},
                headers: {'Content-Type': 'application/json'},
              ),
            );

            // Chuẩn hoá field token trả về
            final dynamic result =
                refreshResp.data['result'] ?? refreshResp.data;
            final String? newAccess = (result is Map<String, dynamic>)
                ? (result['token'] ?? result['accessToken'])
                : null;

            if (newAccess == null || newAccess.isEmpty) {
              _drain(error: Exception('No new access token from refresh'));
              await LocalStorage.removeToken();
              return handler.reject(error);
            }

            // 5) Lưu access token mới
            await LocalStorage.setToken(newAccess);

            // 6) Đánh thức hàng đợi
            _drain(token: newAccess);

            // 7) Retry request gốc với token mới
            req.headers['Authorization'] = 'Bearer $newAccess';
            final retried = await dio.fetch(req);
            return handler.resolve(retried);
          } catch (e) {
            // Refresh thất bại: dọn dẹp & fail tất cả
            _drain(error: e);
            await LocalStorage.removeToken();

            // Handle automatic logout when refresh token expires
            AuthManager.instance.handleTokenExpired();

            return handler.reject(error);
          } finally {
            _isRefreshing = false; // luôn reset trạng thái
          }
        },
      ),
    );
  }

  // ---- Hàng đợi chờ refresh ----
  Future<String?> _queue() {
    final c = Completer<String?>();
    _pending.add((t) => c.complete(t));
    return c.future;
  }

  void _drain({Object? error, String? token}) {
    for (final cb in _pending) {
      cb(error != null ? null : token);
    }
    _pending.clear();
  }
}

// ---- Export sẵn các client theo gateway của bạn ----
final identityServiceClient = HttpClient(AppConfig.identityApiGateway).dio;
final notificationServiceClient = HttpClient(
  AppConfig.notificationApiGateway,
).dio;
final courseServiceClient = HttpClient(AppConfig.courseApiGateway).dio;
final aiAssistantServiceClient = HttpClient(
  AppConfig.aiAssistantApiGateway,
).dio;
final speechVoiceServiceClient = HttpClient(
  AppConfig.speechVoiceApiGateway,
).dio;
