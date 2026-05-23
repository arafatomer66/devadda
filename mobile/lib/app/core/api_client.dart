import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import 'api_config.dart';
import 'token_store.dart';

/// Single Dio instance, registered in GetX DI.
/// Attaches the bearer token and bounces to /login on 401.
class ApiClient extends GetxService {
  late final Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        contentType: 'application/json',
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = TokenStore.accessToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          if (e.response?.statusCode == 401) {
            await TokenStore.clear();
            if (Get.currentRoute != '/login') {
              Get.offAllNamed('/login');
            }
          }
          handler.next(e);
        },
      ),
    );
  }
}
