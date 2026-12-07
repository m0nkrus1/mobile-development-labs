import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fakes/user_json.dart';

Map<String, dynamic> _user1() => jsonDecode(user1Json) as Map<String, dynamic>;

void main() {
  group('User.fromJson', () {
    test('parses the real JSON of user 1', () {
      final user = User.fromJson(_user1());

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, isA<double>());
      expect(user.address.geo.lat, -37.3159);
    });

    test('a string id throws TypeError', () {
      final json = _user1()..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('a numeric lat throws TypeError', () {
      final json = jsonDecode(plantedLatJson) as Map<String, dynamic>;
      final geo =
          (json['address'] as Map<String, dynamic>)['geo']
              as Map<String, dynamic>;

      expect(() => Geo.fromJson(geo), throwsA(isA<TypeError>()));
    });
  });
}
