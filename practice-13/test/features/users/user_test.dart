import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fixtures/user_1.dart';

void main() {
  group('User.fromJson', () {
    test('parses the real JSON of user 1', () {
      final user = User.fromJson(user1Map());
      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, isA<double>());
      expect(user.address.geo.lat, -37.3159);
    });

    test('round-trips through toJson', () {
      final user = User.fromJson(user1Map());
      expect(User.fromJson(user.toJson()), user);
      expect(user.toJson()['address'], isA<Map<String, dynamic>>());
    });

    test('a string id throws TypeError', () {
      final json = user1Map()..['id'] = '1';
      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('a numeric lat throws TypeError', () {
      final geo = {'lat': -37.3159, 'lng': '81.1496'};
      expect(() => Geo.fromJson(geo), throwsA(isA<TypeError>()));
    });
  });
}
