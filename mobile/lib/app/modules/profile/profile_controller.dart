import 'package:get/get.dart';

import '../../data/models/profile.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/devadda_api.dart';
import '../../routes/app_routes.dart';

class ProfileController extends GetxController {
  final _api = Get.find<DevAddaApi>();
  final _auth = Get.find<AuthService>();

  final profile = Rxn<Profile>();
  final loading = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    try {
      profile.value = await _api.myProfile();
    } catch (_) {
      Get.snackbar('Profile', 'Could not load your profile');
    } finally {
      loading.value = false;
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    Get.offAllNamed(Routes.login);
  }
}
