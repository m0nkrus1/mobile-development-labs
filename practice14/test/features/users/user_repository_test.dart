import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user_repository.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/fake_user_repository.dart';
import '../../fakes/fake_users_cache.dart';
import '../../fakes/planted_lat_client.dart';
import '../../fakes/user_json.dart';

HttpUserRepository _repo(http.Client client, [FakeUsersCache? cache]) =>
    HttpUserRepository(
      ApiClient(client, FakeSecureStore()),
      cache ?? FakeUsersCache(),
    );

void main() {
  group('status mapping', () {
    test('404 -> NotFoundException', () {
      final repo = _repo(
        MockClient((_) async => http.Response('{"error":"gone"}', 404)),
      );

      expect(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException', () {
      final repo = _repo(MockClient((_) async => http.Response('oops', 500)));

      expect(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException -> NoConnectionException', () {
      final repo = _repo(
        MockClient((_) async => throw const SocketException('down')),
      );

      expect(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });
  });

  group('getAll', () {
    test('saves to the cache on success', () async {
      final cache = FakeUsersCache();
      final repo = _repo(
        MockClient((_) async => http.Response('[$user1Json]', 200)),
        cache,
      );

      final result = await repo.getAll();

      expect(result.fromCache, isFalse);
      expect(result.items.length, 1);
      expect(cache.saves, 1);
    });

    test('returns the cache on NoConnection', () async {
      final cache = FakeUsersCache(fakeUsers);
      final repo = _repo(
        MockClient((_) async => throw const SocketException('down')),
        cache,
      );

      final result = await repo.getAll();

      expect(result.fromCache, isTrue);
      expect(result.items.length, 2);
    });

    test('rethrows NoConnection when there is no cache', () {
      final repo = _repo(
        MockClient((_) async => throw const SocketException('down')),
      );

      expect(repo.getAll(), throwsA(isA<NoConnectionException>()));
    });

    test('lat as a number -> BadResponseException', () {
      final repo = _repo(plantedLatClient());

      expect(repo.getAll(), throwsA(isA<BadResponseException>()));
    });
  });

  test('create posts the draft and parses the answer', () async {
    late http.Request seen;
    final repo = _repo(
      MockClient((req) async {
        seen = req;
        return http.Response(
          jsonEncode({...fakeUsers.first.toJson(), 'id': 11}),
          201,
        );
      }),
    );

    final created = await repo.create(fakeUsers.first);

    expect(seen.method, 'POST');
    expect(created.id, 11);
  });
}
