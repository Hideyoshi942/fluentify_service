import 'package:dio/dio.dart';
import '../../../config/configuration.dart';
import 'package:app/config/http_client.dart';
import 'package:app/core/storage/local_storage.dart';
import '../../../shared/dto/response/placement/placement_models.dart';

class PlacementRepository {
  // Placement APIs are served from courseApiGateway
  final Dio _client = HttpClient(AppConfig.courseApiGateway).dio;

  // Get list of available type tests (public, no params)
  Future<List<PlacementResponse>> getTypeTestList() async {
    final response = await _client.get(ApiConfig.placementGetTypeTest);
    final data = response.data;
    final List<dynamic> list = (data is Map<String, dynamic>)
        ? ((data['result'] as List?) ?? [])
        : (data is List ? data : []);
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => PlacementResponse.fromJson(e))
        .toList();
  }

  // Get a single type test description (first item) for popup
  Future<PlacementResponse?> getTypeTest() async {
    final response = await _client.get(ApiConfig.placementGetTypeTest);
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final list =
          (data['result'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          [];
      if (list.isNotEmpty) return PlacementResponse.fromJson(list.first);
      return null;
    }
    if (data is List && data.isNotEmpty && data.first is Map<String, dynamic>) {
      return PlacementResponse.fromJson(data.first as Map<String, dynamic>);
    }
    return null;
  }

  Future<PlacementResponse> getFirstTest(String languageCode) async {
    final response = await _client.get(
      ApiConfig.placementGetFirstTest,
      queryParameters: {'language': languageCode},
    );
    final data = response.data;
    if (data is Map<String, dynamic>) {
      if (data['result'] is List) {
        final list = (data['result'] as List).cast<Map<String, dynamic>>();
        if (list.isNotEmpty) {
          return PlacementResponse.fromJson(list.first);
        }
      }
      return PlacementResponse.fromJson(data);
    }
    if (data is List && data.isNotEmpty && data.first is Map<String, dynamic>) {
      return PlacementResponse.fromJson(data.first as Map<String, dynamic>);
    }
    throw Exception('Invalid placement first-test response shape');
  }

  // Create placement attempt
  Future<Map<String, dynamic>> createPlacementAttempt(
    Map<String, dynamic> request,
  ) async {
    final response = await _client.post(
      ApiConfig.placementAttemptCreate,
      data: request,
    );
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return (data['result'] as Map<String, dynamic>?) ?? data;
    }
    return {'result': data};
  }

  // Create placement detail (per question)
  Future<Map<String, dynamic>> createPlacementDetail(
    Map<String, dynamic> request,
  ) async {
    final response = await _client.post(
      ApiConfig.placementDetailCreate,
      data: request,
    );
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return (data['result'] as Map<String, dynamic>?) ?? data;
    }
    return {'result': data};
  }

  // Update profile (firstPlacementDone, etc.) via identity service client
  Future<void> updateMyProfile(Map<String, dynamic> request) async {
    await identityServiceClient.put(ApiConfig.updateMyProfile, data: request);
  }

  // Introspect token to get current userId
  Future<String?> getCurrentUserId() async {
    final token = await LocalStorage.getToken();
    if (token == null || token.isEmpty) return null;
    final resp = await identityServiceClient.post(
      ApiConfig.isValidToken,
      data: {"token": token},
    );
    final data = resp.data;
    if (data is Map<String, dynamic>) {
      final result = (data['result'] as Map<String, dynamic>?) ?? data;
      final userId = result['userId']?.toString();
      return userId;
    }
    return null;
  }

  // Get my profile (to merge and update)
  Future<Map<String, dynamic>> getMyProfile() async {
    final resp = await identityServiceClient.get(ApiConfig.getMyProfile);
    final data = resp.data;
    if (data is Map<String, dynamic>) {
      return (data['result'] as Map<String, dynamic>?) ?? data;
    }
    return {'result': data};
  }

  // Get all placement tests available for current user
  Future<List<PlacementResponse>> getPlacementListForUser() async {
    final response = await _client.get(ApiConfig.placementGetListForUser);
    final data = response.data;
    final List<dynamic> list = (data is Map<String, dynamic>)
        ? ((data['result'] as List?) ?? [])
        : (data is List ? data : []);
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => PlacementResponse.fromJson(e))
        .toList();
  }
}
