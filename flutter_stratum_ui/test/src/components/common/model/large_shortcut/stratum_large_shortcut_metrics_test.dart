import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumLargeShortcutMetrics', () {
    for (final size in WidgetSize.values) {
      test('the ${size.name} size answers with the one Figma step', () {
        final metrics = StratumLargeShortcutMetrics.of(size);
        expect(metrics.depth, 4);
        expect(metrics.height, 48);
        expect(metrics.characterSize, 24);
        expect(metrics.shiftMinWidth, 104);
        expect(metrics.controlMinWidth, 58);
        expect(metrics.optionMinWidth, 58);
        expect(metrics.commandMinWidth, 80);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumLargeShortcutMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(characterSize: 30);
      expect(changed.characterSize, 30);
      expect(changed.depth, base.depth);
      expect(changed.height, base.height);
      expect(changed.shiftMinWidth, base.shiftMinWidth);
      expect(changed.controlMinWidth, base.controlMinWidth);
      expect(changed.optionMinWidth, base.optionMinWidth);
      expect(changed.commandMinWidth, base.commandMinWidth);
      expect(changed.copyWith(characterSize: base.characterSize), base);
    });
  });
}
