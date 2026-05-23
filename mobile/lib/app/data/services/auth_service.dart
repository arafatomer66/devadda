import 'package:get/get.dart';

import '../../core/api_client.dart';
import '../../core/token_store.dart';

class AuthService extends GetxService {
  final _dio = Get.find<ApiClient>().dio;

  Future<void> login(String email, String password) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    await _persist(res.data as Map<String, dynamic>);
  }

  Future<void> register(
      String email, String password, String displayName) async {
    final res = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'displayName': displayName,
    });
    await _persist(res.data as Map<String, dynamic>);
  }

  Future<void> _persist(Map<String, dynamic> data) => TokenStore.save(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
        userId: data['userId'] as String,
      );

  Future<void> logout() => TokenStore.clear();
}
