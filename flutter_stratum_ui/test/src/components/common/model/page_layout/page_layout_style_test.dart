import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PageLayoutStyle has value equality over every field', () {
    // Non-const values, so canonicalization cannot stand in for ==.
    PageLayoutStyle style([int? differ]) {
      WidgetStyle at(int field) => WidgetStyle(
        width: double.parse('$field') + (field == differ ? 100 : 0),
      );
      return PageLayoutStyle(
        outer: at(0),
        header: at(1),
        mainTop: at(2),
        top: at(3),
        tab: at(4),
        left: at(5),
        body: at(6),
        right: at(7),
        bottom: at(8),
        footer: at(9),
        snack: at(10),
        loading: at(11),
      );
    }

    expect(style(), isNot(same(style())));
    expect(style(), style());
    expect(style().hashCode, style().hashCode);
    for (var field = 0; field < 12; field++) {
      expect(style(field), isNot(style()), reason: 'field $field');
    }
  });

  test('PageLayoutStyle has value equality and copyWith', () {
    // Built at run time from a parameter, so no const canonicalization
    // makes them one instance and the check reads `==`, not identity.
    PageLayoutStyle make(double width) =>
        PageLayoutStyle(header: WidgetStyle(width: width));
    final a = make(1);
    final b = make(1);
    expect(identical(a, b), isFalse);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    final c = a.copyWith(header: const WidgetStyle(width: 2));
    expect(c.header, const WidgetStyle(width: 2));
    expect(c.outer, a.outer);
  });

  test('PageLayoutStyle copyWith sets a nullable field back to '
      'null', () {
    const a = PageLayoutStyle(header: WidgetStyle(width: 1));
    final c = a.copyWith(header: null);
    expect(c.header, isNull);
  });

  test('merge replaces only the fields the other style sets', () {
    const base = PageLayoutStyle(
      body: WidgetStyle(width: 1, height: 2),
      header: WidgetStyle(width: 3),
      mainTop: WidgetStyle(width: 5, height: 6),
      loading: WidgetStyle(width: 7, height: 8),
    );
    final merged = base.merge(
      const PageLayoutStyle(
        body: WidgetStyle(width: 10),
        footer: WidgetStyle(height: 4),
        mainTop: WidgetStyle(width: 50),
        loading: WidgetStyle(width: 70),
      ),
    );
    expect(merged.mainTop, const WidgetStyle(width: 50, height: 6));
    expect(merged.loading, const WidgetStyle(width: 70, height: 8));
    expect(merged.body, const WidgetStyle(width: 10, height: 2));
    expect(merged.header, const WidgetStyle(width: 3));
    expect(merged.footer, const WidgetStyle(height: 4));
    expect(base.merge(null), same(base));
  });
}
