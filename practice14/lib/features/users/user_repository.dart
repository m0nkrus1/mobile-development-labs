import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final json = await _api.getJson('/users');
      final fresh = _parse(
        () => [
          for (final e in json! as List<dynamic>)
            User.fromJson(e as Map<String, dynamic>),
        ],
      );
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async {
    final json = await _api.getJson('/users/$id');
    return _parse(() => User.fromJson(json! as Map<String, dynamic>));
  }

  @override
  Future<User> create(User draft) async {
    final json = await _api.postJson('/users', draft.toJson());
    return _parse(() => User.fromJson(json! as Map<String, dynamic>));
  }

  T _parse<T>(T Function() build) {
    try {
      return build();
    } on TypeError catch (e, st) {
      log('malformed users payload', name: 'users', error: e, stackTrace: st);
      throw const BadResponseException('users: a field has the wrong type');
    }
  }
}
