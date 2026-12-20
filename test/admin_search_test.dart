import 'package:deskfit/widgets/admin_search_field.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('empty query matches everything', () {
    expect(adminMatches('', ['Oak desk']), isTrue);
  });

  test('every word must appear in some field', () {
    expect(adminMatches('oak 120', ['Oak desk', '120 × 60 cm']), isTrue);
    expect(adminMatches('oak walnut', ['Oak desk', '120 × 60 cm']), isFalse);
  });

  test('null fields are ignored', () {
    expect(adminMatches('ulaanbaatar', [null, 'Ulaanbaatar, 3rd district']), isTrue);
  });
}
