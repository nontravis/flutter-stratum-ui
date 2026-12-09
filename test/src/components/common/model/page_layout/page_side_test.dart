import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_side.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/assertion_matchers.dart';

void main() {
  test('PageSide has value equality and copyWith', () {
    // Built at run time from a parameter, so no const canonicalization
    // makes them one instance and the check reads `==`, not identity.
    PageSide make(double minWidth) =>
        PageSide(type: PageDrawerType.front, minWidth: minWidth);
    final a = make(200);
    final b = make(200);
    expect(identical(a, b), isFalse);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    final c = a.copyWith(minWidth: 240);
    expect(c.minWidth, 240);
    expect(c.type, PageDrawerType.front);
  });

  test('PageSide copyWith honors the page scale assert', () {
    const side = PageSide(pageScale: 0.5);
    expect(() => side.copyWith(pageScale: 2), throwsA(isA<AssertionError>()));
  });

  test('an empty semanticsLabel asserts in debug builds', () {
    var label = 'Menu';
    PageSide build() => PageSide(semanticsLabel: label);
    label = '';
    expect(build, throwsAssertionNaming('PageSide.semanticsLabel'));
  });

  test('an empty dividerLabel asserts in debug builds', () {
    const side = PageSide(dividerLabel: 'Menu width');
    expect(
      () => side.copyWith(dividerLabel: ''),
      throwsAssertionNaming('PageSide.dividerLabel'),
    );
    expect(side.copyWith(dividerLabel: null).dividerLabel, isNull);
  });

  test('copyWith(type: null) clears type and keeps the rest', () {
    const side = PageSide(type: PageDrawerType.front, minWidth: 200);
    final cleared = side.copyWith(type: null);

    expect(cleared.type, isNull);
    expect(cleared.minWidth, 200);
  });
}
