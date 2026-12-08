import 'package:flutter_test/flutter_test.dart';
import 'package:field_dashboard/core/validators.dart';

void main() {
  group('Mobile validator', () {
    test('rejects empty', () => expect(Validators.mobile(''), isNotNull));
    test('rejects short number', () => expect(Validators.mobile('12345'), isNotNull));
    test('rejects letters', () => expect(Validators.mobile('98765abcde'), isNotNull));
    test('accepts 10 digits', () => expect(Validators.mobile('9876543210'), isNull));
  });

  group('Name validator', () {
    test('rejects empty', () => expect(Validators.name('  '), isNotNull));
    test('rejects very short', () => expect(Validators.name('Ab'), isNotNull));
    test('accepts valid name', () => expect(Validators.name('Ramesh Patil'), isNull));
  });
}
