import 'package:get/get.dart';

import '../../data/models/post.dart';
import '../../data/services/devadda_api.dart';

class FeedController extends GetxController {
  final _api = Get.find<DevAddaApi>();

  final posts = <FeedPost>[].obs;
  final loading = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    try {
      posts.value = await _api.feed();
    } catch (_) {
      Get.snackbar('Feed', 'Could not load the feed');
    } finally {
      loading.value = false;
    }
  }

  Future<void> post(String body, String type) async {
    if (body.trim().isEmpty) return;
    try {
      await _api.createPost(body.trim(), type: type);
      Get.back();
      await load();
    } catch (_) {
      Get.snackbar('Oops', 'Could not publish your post');
    }
  }

  Future<void> like(FeedPost p) async {
    try {
      await _api.toggleLike(p.id);
      await load();
    } catch (_) {/* ignore */}
  }
}
