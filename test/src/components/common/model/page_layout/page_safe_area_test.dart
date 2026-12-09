import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_safe_area.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PageSafeArea has value equality and copyWith', () {
    // Built at run time from a parameter, so no const canonicalization
    // makes them one instance and the check reads `==`, not identity.
    PageSafeArea make(bool top) => PageSafeArea(top: top, left: false);
    final a = make(false);
    final b = make(false);
    expect(identical(a, b), isFalse);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    final c = a.copyWith(left: true);
    expect(c.left, isTrue);
    expect(c.top, isFalse);
  });
}
