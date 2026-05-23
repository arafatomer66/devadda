import 'package:get_storage/get_storage.dart';

/// Tiny wrapper around GetStorage for the JWT + current user id.
class TokenStore {
  static final _box = GetStorage();
  static const _kAccess = 'accessToken';
  static const _kRefresh = 'refreshToken';
  static const _kUserId = 'userId';

  static String? get accessToken => _box.read(_kAccess);
  static String? get userId => _box.read(_kUserId);
  static bool get isLoggedIn => accessToken != null;

  static Future<void> save({
    required String accessToken,
    required String refreshToken,
    required String userId,
  }) async {
    await _box.write(_kAccess, accessToken);
    await _box.write(_kRefresh, refreshToken);
    await _box.write(_kUserId, userId);
  }

  static Future<void> clear() => _box.erase();
}
