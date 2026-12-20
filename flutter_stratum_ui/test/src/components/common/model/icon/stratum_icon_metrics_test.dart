import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumIconMetrics', () {
    // side, tileGlyph, ghostEmoji, tileEmoji, padding
    const steps = <WidgetSize, (double, double, double, double, double)>{
      WidgetSize.extraTiny: (16, 12, 14, 12, 2),
      WidgetSize.tiny: (16, 12, 14, 12, 2),
      WidgetSize.small: (20, 16, 16, 16, 2),
      WidgetSize.medium: (24, 16, 20, 16, 4),
      WidgetSize.large: (32, 24, 28, 24, 4),
      WidgetSize.huge: (48, 32, 40, 32, 8),
      WidgetSize.extraHuge: (64, 40, 52, 40, 12),
    };

    test('each widget size takes its Figma step', () {
      for (final MapEntry(key: size, value: step) in steps.entries) {
        final metrics = StratumIconMetrics.of(size);
        expect(metrics.side, step.$1, reason: '$size side');
        expect(metrics.tileGlyph, step.$2, reason: '$size tileGlyph');
        expect(metrics.ghostEmoji, step.$3, reason: '$size ghostEmoji');
        expect(metrics.tileEmoji, step.$4, reason: '$size tileEmoji');
        expect(metrics.padding, step.$5, reason: '$size padding');
      }
    });

    test('extra tiny takes the tiny step', () {
      expect(
        StratumIconMetrics.of(WidgetSize.extraTiny),
        StratumIconMetrics.of(WidgetSize.tiny),
      );
    });

    test('draws six steps in ascending order', () {
      expect(StratumIconMetrics.drawnSteps, [
        WidgetSize.tiny,
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
        WidgetSize.huge,
        WidgetSize.extraHuge,
      ]);
    });
  });
}
