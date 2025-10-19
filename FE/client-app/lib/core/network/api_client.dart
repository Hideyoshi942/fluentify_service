import 'package:app/config/configuration.dart';
import 'package:dio/dio.dart';

class ApiClient {
  static final Dio identityApiGateway = Dio(BaseOptions(
    baseUrl: AppConfig.identityApiGateway,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));
  static final Dio notificationApiGateway = Dio(BaseOptions(
    baseUrl: AppConfig.notificationApiGateway,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  static final Dio courseApiGateway = Dio(BaseOptions(
    baseUrl: AppConfig.courseApiGateway,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));
}
