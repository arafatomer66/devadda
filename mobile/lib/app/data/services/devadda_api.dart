import 'package:get/get.dart';

import '../../core/api_client.dart';
import '../models/dev_card.dart';
import '../models/event.dart';
import '../models/post.dart';
import '../models/profile.dart';

/// Thin repository over the DevAdda REST API for the feature controllers.
class DevAddaApi extends GetxService {
  final _dio = Get.find<ApiClient>().dio;

  // ── Profile ──
  Future<Profile> myProfile() async {
    final res = await _dio.get('/profiles/me');
    return Profile.fromJson(res.data as Map<String, dynamic>);
  }

  // ── Discover ──
  Future<List<DevCard>> discover({
    String? skill,
    String? city,
    String? intent,
    String? q,
  }) async {
    final res = await _dio.get('/discover', queryParameters: {
      if (skill != null && skill.isNotEmpty) 'skill': skill,
      if (city != null && city.isNotEmpty) 'city': city,
      if (intent != null && intent.isNotEmpty) 'intent': intent,
      if (q != null && q.isNotEmpty) 'q': q,
    });
    return (res.data as List)
        .map((e) => DevCard.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> connect(String addresseeId) =>
      _dio.post('/connections/request/$addresseeId');

  // ── Feed ──
  Future<List<FeedPost>> feed() async {
    final res = await _dio.get('/posts/feed');
    return (res.data as List)
        .map((e) => FeedPost.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createPost(String body, {String type = 'UPDATE'}) =>
      _dio.post('/posts', data: {'body': body, 'type': type});

  Future<void> toggleLike(String postId) => _dio.post('/posts/$postId/like');

  // ── Events ──
  Future<List<DevEvent>> events({String? city}) async {
    final res = await _dio.get('/events', queryParameters: {
      if (city != null && city.isNotEmpty) 'city': city,
    });
    return (res.data as List)
        .map((e) => DevEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> rsvp(String eventId, {String status = 'GOING'}) =>
      _dio.post('/events/$eventId/rsvp', data: {'status': status});
}
