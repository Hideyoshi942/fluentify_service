import 'package:shared_preferences/shared_preferences.dart';
import '../storage/local_storage.dart';

class DebugStorage {
  /// Kiểm tra tất cả dữ liệu đã lưu trong storage
  static Future<Map<String, dynamic>> checkStoredData() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();

    final storedData = <String, dynamic>{};

    for (final key in keys) {
      final value = prefs.get(key);
      storedData[key] = value;
    }

    return storedData;
  }

  /// Kiểm tra token và refresh token
  static Future<Map<String, String?>> checkAuthTokens() async {
    final token = await LocalStorage.getToken();
    final refreshToken = await LocalStorage.getRefreshToken();
    final user = await LocalStorage.getUser();

    return {
      'auth_token': token,
      'refresh_token': refreshToken,
      'user_data': user?.toString(),
    };
  }

  /// Xóa tất cả dữ liệu authentication
  static Future<void> clearAllAuthData() async {
    await LocalStorage.clearAll();
    print('✅ Đã xóa tất cả dữ liệu authentication');
  }

  /// In ra tất cả dữ liệu đã lưu
  static Future<void> printStoredData() async {
    print('🔍 Kiểm tra dữ liệu đã lưu trong storage:');
    print('=' * 50);

    final storedData = await checkStoredData();
    if (storedData.isEmpty) {
      print('📭 Không có dữ liệu nào được lưu');
    } else {
      storedData.forEach((key, value) {
        print('🔑 $key: $value');
      });
    }

    print('=' * 50);

    final authData = await checkAuthTokens();
    print('🔐 Dữ liệu authentication:');
    authData.forEach((key, value) {
      if (value != null) {
        print(
          '✅ $key: ${value.length > 50 ? '${value.substring(0, 50)}...' : value}',
        );
      } else {
        print('❌ $key: null');
      }
    });
  }
}
