import 'package:get/get.dart';

import '../data/services/auth_service.dart';
import '../data/services/devadda_api.dart';
import 'api_client.dart';

/// Registers the shared singletons before the app runs.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ApiClient(), permanent: true);
    Get.put(AuthService(), permanent: true);
    Get.put(DevAddaApi(), permanent: true);
  }
}
