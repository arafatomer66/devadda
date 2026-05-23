import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../data/services/auth_service.dart';
import '../../routes/app_routes.dart';

class AuthController extends GetxController {
  final _auth = Get.find<AuthService>();

  final isRegister = false.obs;
  final loading = false.obs;

  Future<void> submit(String email, String password, String name) async {
    if (email.isEmpty || password.isEmpty || (isRegister.value && name.isEmpty)) {
      Get.snackbar('Missing info', 'Please fill in all fields');
      return;
    }
    loading.value = true;
    try {
      if (isRegister.value) {
        await _auth.register(email.trim(), password, name.trim());
      } else {
        await _auth.login(email.trim(), password);
      }
      Get.offAllNamed(Routes.home);
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response?.data['message']?.toString() ?? 'Request failed')
          : 'Could not reach the server';
      Get.snackbar('Oops', msg);
    } finally {
      loading.value = false;
    }
  }
}
