import 'package:dio/dio.dart';
import 'package:dio/browser.dart' as dio_browser;

void configureDioAdapter(Dio dio) {
  final adapter = dio_browser.BrowserHttpClientAdapter();
  adapter.withCredentials = true;
  dio.httpClientAdapter = adapter;
}

