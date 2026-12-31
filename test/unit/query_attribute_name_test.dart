@Tags(['unit'])
library;

import 'package:dartdap/dartdap.dart';
import 'package:test/test.dart';

void main() {
  test('attribute names can have hyphens and options', () {
    for (final name in ['ms-Exch-Name', 'userCertificate;binary']) {
      expect(parseQuery('($name=abc)'), equals(Filter.equals(name, 'abc')));
      expect(parseQuery('($name=*)'), equals(Filter.present(name)));
    }
  });
}
