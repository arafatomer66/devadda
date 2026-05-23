import 'package:get/get.dart';

import '../../data/models/dev_card.dart';
import '../../data/services/devadda_api.dart';

class DiscoverController extends GetxController {
  final _api = Get.find<DevAddaApi>();

  final devs = <DevCard>[].obs;
  final loading = false.obs;
  final city = ''.obs;
  final skill = ''.obs;
  final intent = ''.obs;

  static const intents = [
    'COLLABORATE',
    'COFOUND',
    'MENTOR',
    'BE_MENTORED',
    'PAIR',
    'HIRE',
    'JOB',
  ];

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    try {
      devs.value = await _api.discover(
        city: city.value,
        skill: skill.value,
        intent: intent.value,
      );
    } catch (_) {
      Get.snackbar('Discover', 'Could not load developers');
    } finally {
      loading.value = false;
    }
  }

  void toggleIntent(String value) {
    intent.value = intent.value == value ? '' : value;
    load();
  }

  Future<void> connect(DevCard dev) async {
    try {
      await _api.connect(dev.userId);
      Get.snackbar('Sent', 'Connection request sent to ${dev.displayName}');
    } catch (_) {
      Get.snackbar('Oops', 'Could not send request');
    }
  }
}
