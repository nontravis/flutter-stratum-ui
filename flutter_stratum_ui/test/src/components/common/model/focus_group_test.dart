import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FocusGroup', () {
    // Built at run time from a parameter, so the checks read `==`.
    FocusGroup group({required bool loop}) =>
        FocusGroup(role: SemanticsRole.list, loop: loop);

    test('compares role and loop by value', () {
      expect(group(loop: true), group(loop: true));
      expect(group(loop: true).hashCode, group(loop: true).hashCode);
      expect(group(loop: true), isNot(group(loop: false)));
    });

    test('copyWith changes one field and keeps the other', () {
      final copy = group(loop: false).copyWith(loop: true);

      expect(copy.loop, isTrue);
      expect(copy.role, SemanticsRole.list);
    });

    test('loop defaults to false and role to none', () {
      const value = FocusGroup();

      expect(value.loop, isFalse);
      expect(value.role, isNull);
    });

    test("takes freezed's toString", () {
      expect(
        const FocusGroup().toString(),
        'FocusGroup(role: null, loop: false, label: null, entryIndex: null)',
      );
    });
  });
}
