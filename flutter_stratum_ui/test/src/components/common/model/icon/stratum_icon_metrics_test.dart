import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumIconMetrics', () {
    void expectStep(
      WidgetSize size, {
      required double side,
      required double tileGlyph,
      required double ghostEmoji,
      required double tileEmoji,
      required double padding,
    }) {
      final metrics = StratumIconMetrics.of(size);
      expect(metrics.side, side);
      expect(metrics.tileGlyph, tileGlyph);
      expect(metrics.ghostEmoji, ghostEmoji);
      expect(metrics.tileEmoji, tileEmoji);
      expect(metrics.padding, padding);
    }

    test('the huge step holds the Figma lengths', () {
      expectStep(
        WidgetSize.huge,
        side: 40,
        tileGlyph: 24,
        ghostEmoji: 32,
        tileEmoji: 24,
        padding: 8,
      );
    });

    test('the large step holds the Figma lengths', () {
      expectStep(
        WidgetSize.large,
        side: 32,
        tileGlyph: 24,
        ghostEmoji: 28,
        tileEmoji: 24,
        padding: 4,
      );
    });

    test('the medium step holds the Figma lengths', () {
      expectStep(
        WidgetSize.medium,
        side: 24,
        tileGlyph: 16,
        ghostEmoji: 20,
        tileEmoji: 16,
        padding: 4,
      );
    });

    test('the small step holds the Figma lengths', () {
      expectStep(
        WidgetSize.small,
        side: 16,
        tileGlyph: 12,
        ghostEmoji: 14,
        tileEmoji: 12,
        padding: 2,
      );
    });

    test(
      'extraTiny and tiny take the small step and extraHuge the huge step',
      () {
        expect(
          StratumIconMetrics.of(WidgetSize.extraTiny),
          StratumIconMetrics.of(WidgetSize.small),
        );
        expect(
          StratumIconMetrics.of(WidgetSize.tiny),
          StratumIconMetrics.of(WidgetSize.small),
        );
        expect(
          StratumIconMetrics.of(WidgetSize.extraHuge),
          StratumIconMetrics.of(WidgetSize.huge),
        );
      },
    );

    test('the drawn steps run from small to huge', () {
      expect(StratumIconMetrics.drawnSteps, [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
        WidgetSize.huge,
      ]);
    });
  });
}
