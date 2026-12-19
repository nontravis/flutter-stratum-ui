import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

/// One step's lengths, in the order of the model's fields.
class _Step {
  const new(this.side, this.glyph, this.depth, this.inset);

  final double side;
  final double glyph;
  final double depth;
  final double inset;
}

void main() {
  group('StratumShortcutMetrics', () {
    const small = _Step(14, 12, 2, 2);
    const medium = _Step(18, 14, 2, 3);
    const large = _Step(22, 16, 2, 4);
    final steps = {
      WidgetSize.extraTiny: small,
      WidgetSize.tiny: small,
      WidgetSize.small: small,
      WidgetSize.medium: medium,
      WidgetSize.large: large,
      WidgetSize.huge: large,
      WidgetSize.extraHuge: large,
    };

    for (final MapEntry(key: size, value: step) in steps.entries) {
      test('the ${size.name} step holds the Figma lengths', () {
        final metrics = StratumShortcutMetrics.of(size);
        expect(metrics.side, step.side);
        expect(metrics.glyph, step.glyph);
        expect(metrics.depth, step.depth);
        expect(metrics.inset, step.inset);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumShortcutMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(glyph: 20);
      expect(changed.glyph, 20);
      expect(changed.side, base.side);
      expect(changed.depth, base.depth);
      expect(changed.inset, base.inset);
      expect(changed.copyWith(glyph: base.glyph), base);
    });
  });
}
