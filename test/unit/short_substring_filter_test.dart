@Tags(['unit'])
library;

import 'package:dartdap/dartdap.dart';
import 'package:test/test.dart';

void main() {
  test('a substring pattern can be two characters long', () {
    expect(Filter.substring('cn', 'a*'),
        equals(SubstringFilter.rfc224('cn', initial: 'a')));
    expect(Filter.substring('cn', '*a'),
        equals(SubstringFilter.rfc224('cn', finalValue: 'a')));
  });

  test('a pattern of only * is still rejected', () {
    expect(
        () => Filter.substring('cn', '*'), throwsA(isA<LdapUsageException>()));
  });
}
