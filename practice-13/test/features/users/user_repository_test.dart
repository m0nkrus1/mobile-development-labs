import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user_repository.dart';

import '../../fixtures/user_1.dart';

HttpUserRepository repoWith(Future<http.Response> Function(http.Request) h) =>
    HttpUserRepository(ApiClient(MockClient(h)));

void main() {
  group('HttpUserRepository', () {
    test('getAll parses a list', () async {
      final repo = repoWith((_) async => http.Response('[$user1Json]', 200));
      final result = await repo.getAll();
      expect(result.items.length, 1);
      expect(result.items.first.name, 'Leanne Graham');
    });

    test('404 maps to NotFoundException', () async {
      final repo = repoWith(
        (_) async => http.Response('{"error":"gone"}', 404),
      );
      expect(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 maps to ServerException', () async {
      final repo = repoWith((_) async => http.Response('oops', 500));
      expect(
        repo.getById(1),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('SocketException maps to NoConnectionException', () async {
      final repo = repoWith((_) async => throw const SocketException('down'));
      expect(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });

    test('a numeric lat maps to BadResponseException', () async {
      final map = user1Map();
      ((map['address'] as Map<String, dynamic>)['geo']
              as Map<String, dynamic>)['lat'] =
          -37.3159;
      final repo = repoWith((_) async => http.Response(jsonEncode(map), 200));
      expect(
        repo.getById(1),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.detail,
            'detail',
            contains('users/1'),
          ),
        ),
      );
    });
  });
}
