import 'package:flutter_test/flutter_test.dart';
import 'package:getx_mvp_template/core/utils/app_validators.dart';

void main() {
  test('required rejects blank input', () {
    expect(AppValidators.required('  '), isNotNull);
    expect(AppValidators.required('a'), isNull);
  });

  test('email accepts a normal address and rejects a malformed one', () {
    expect(AppValidators.email('dev@example.com'), isNull);
    expect(AppValidators.email('dev@example'), isNotNull);
    expect(AppValidators.email(''), isNotNull);
  });

  test('password enforces the minimum length', () {
    expect(AppValidators.password('12345'), isNotNull);
    expect(AppValidators.password('123456'), isNull);
  });

  test('confirmPassword must match', () {
    expect(AppValidators.confirmPassword('abcdef', 'abcdef'), isNull);
    expect(AppValidators.confirmPassword('abcdeg', 'abcdef'), isNotNull);
  });
}
