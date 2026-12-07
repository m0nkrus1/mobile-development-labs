import 'package:flutter_test/flutter_test.dart';

import 'package:warmup3_form/main.dart';

void main() {
  group('validateEmail', () {
    test('rejects empty or invalid emails and accepts valid email', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('rauan'), isNotNull);
      expect(validateEmail('rauan@kbtu.kz'), isNull);
    });
  });

  group('validatePassword', () {
    test('requires at least 8 characters', () {
      expect(validatePassword('short'), isNotNull);
      expect(validatePassword('longenough1'), isNull);
    });
  });
}
