import 'package:get/get.dart';

import '../../data/models/event.dart';
import '../../data/services/devadda_api.dart';

class EventsController extends GetxController {
  final _api = Get.find<DevAddaApi>();

  final events = <DevEvent>[].obs;
  final loading = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    try {
      events.value = await _api.events();
    } catch (_) {
      Get.snackbar('Events', 'Could not load events');
    } finally {
      loading.value = false;
    }
  }

  Future<void> rsvp(DevEvent e) async {
    try {
      await _api.rsvp(e.id);
      Get.snackbar('See you there!', "You're going to ${e.title}");
      await load();
    } catch (_) {
      Get.snackbar('Oops', 'Could not RSVP');
    }
  }
}
