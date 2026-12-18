import 'package:flutter_test/flutter_test.dart';
import 'package:serviflow/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email validates format', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('user@serviflow.com'), isNull);
    });

    test('password requires >= 8 chars and a digit unless optional empty', () {
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('longnodigit'), isNotNull);
      expect(Validators.password('Pass1234'), isNull);
      expect(Validators.password('', optional: true), isNull);
      expect(Validators.password('bad', optional: true), isNotNull);
    });

    test('phone requires exactly 10 digits', () {
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('9876543210'), isNull);
      expect(Validators.phone('98765-43210'), isNull);
    });

    test('positiveNumber and positiveInt reject zero or negative', () {
      expect(Validators.positiveNumber('0'), isNotNull);
      expect(Validators.positiveNumber('-5'), isNotNull);
      expect(Validators.positiveNumber('499'), isNull);
      expect(Validators.positiveInt('45.5'), isNotNull);
      expect(Validators.positiveInt('60'), isNull);
    });
  });
}
