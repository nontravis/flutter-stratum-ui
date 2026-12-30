import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ModalLayoutCustomStyle', () {
    test('merge replaces each part field by field', () {
      const base = ModalLayoutCustomStyle(
        surface: WidgetStyle(width: 1, height: 2),
        close: WidgetStyle(opacity: 0.5),
      );
      final merged = base.merge(
        const ModalLayoutCustomStyle(
          surface: WidgetStyle(height: 3),
          top: WidgetStyle(width: 4),
        ),
      );
      expect(merged.surface, const WidgetStyle(width: 1, height: 3));
      expect(merged.top, const WidgetStyle(width: 4));
      expect(merged.close, const WidgetStyle(opacity: 0.5));
      expect(merged.tab, isNull);
      expect(base.merge(null), base);
    });

    test('ModalLayoutCustomStyle copyWith changes only the given part', () {
      const base = ModalLayoutCustomStyle(surface: WidgetStyle(width: 1));
      final copy = base.copyWith(top: const WidgetStyle(width: 2));
      expect(copy.top, const WidgetStyle(width: 2));
      expect(copy.surface, base.surface);
    });

    test('equal part styles are equal, so an equal app-wide map '
        'rebuilds no modal layout', () {
      // Built at run time, so no const canonicalization makes them one
      // instance and the check reads `==`, not identity.
      ModalLayoutCustomStyle make(double width) =>
          ModalLayoutCustomStyle(surface: WidgetStyle(width: width));
      final a = make(1);
      final b = make(1);
      expect(identical(a, b), isFalse);
      expect(a == b, isTrue);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(make(2)));
      expect(
        a,
        isNot(const ModalLayoutCustomStyle(handle: WidgetStyle(width: 1))),
      );
    });

    test('copyWith(surface: null) clears surface and keeps the rest', () {
      const base = ModalLayoutCustomStyle(
        surface: WidgetStyle(width: 1),
        top: WidgetStyle(width: 2),
      );
      final cleared = base.copyWith(surface: null);

      expect(cleared.surface, isNull);
      expect(cleared.top, base.top);
    });
  });
}
