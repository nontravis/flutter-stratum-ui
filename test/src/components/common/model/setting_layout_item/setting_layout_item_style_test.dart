import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

void main() {
  group('SettingLayoutItemStyle', () {
    test('merge lays each set part over this one and keeps the parts the '
        'other leaves null', () {
      const base = SettingLayoutItemStyle(
        row: WidgetStyle(width: 1, height: 2),
        title: TextStyle(fontSize: 10, color: Color(0xFF111111)),
        description: TextStyle(fontSize: 12),
      );
      final merged = base.merge(
        const SettingLayoutItemStyle(
          row: WidgetStyle(height: 3),
          title: TextStyle(color: Color(0xFF222222)),
          requiredMark: TextStyle(fontSize: 20),
        ),
      );
      expect(merged.row, const WidgetStyle(width: 1, height: 3));
      expect(
        merged.title,
        const TextStyle(fontSize: 10, color: Color(0xFF222222)),
      );
      expect(merged.description, const TextStyle(fontSize: 12));
      expect(merged.requiredMark, const TextStyle(fontSize: 20));
      expect(base.merge(null), base);
    });

    test('two styles with equal parts are equal', () {
      // Built at run time, so no const canonicalization makes them one
      // instance and the check reads `==`, not identity.
      SettingLayoutItemStyle make(double width) =>
          SettingLayoutItemStyle(row: WidgetStyle(width: width));
      final a = make(1);
      final b = make(1);
      expect(identical(a, b), isFalse);
      expect(a == b, isTrue);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(make(2)));
      expect(
        a,
        isNot(const SettingLayoutItemStyle(title: TextStyle(fontSize: 1))),
      );
    });
  });
}
