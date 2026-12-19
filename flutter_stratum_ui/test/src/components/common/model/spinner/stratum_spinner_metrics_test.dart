import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumSpinnerMetrics', () {
    for (final MapEntry(key: size, value: expected) in const {
      WidgetSize.extraTiny: StratumSpinnerMetrics(
        side: 8.0,
        stroke: 1.5,
        pieOutline: 1.0,
        pieSegment: 6.0,
        glyph: 8.0,
        labelGap: 4.0,
      ),
      WidgetSize.tiny: StratumSpinnerMetrics(
        side: 16.0,
        stroke: 2.0,
        pieOutline: 1.0,
        pieSegment: 8.0,
        glyph: 16.0,
        labelGap: 0.0,
      ),
      WidgetSize.small: StratumSpinnerMetrics(
        side: 24.0,
        stroke: 2.0,
        pieOutline: 1.0,
        pieSegment: 12.0,
        glyph: 24.0,
        labelGap: 0.0,
      ),
      WidgetSize.medium: StratumSpinnerMetrics(
        side: 32.0,
        stroke: 3.0,
        pieOutline: 2.0,
        pieSegment: 16.0,
        glyph: 20.0,
        labelGap: 0.0,
      ),
      WidgetSize.large: StratumSpinnerMetrics(
        side: 48.0,
        stroke: 4.0,
        pieOutline: 2.0,
        pieSegment: 32.0,
        glyph: 24.0,
        labelGap: 2.0,
      ),
      WidgetSize.huge: StratumSpinnerMetrics(
        side: 64.0,
        stroke: 4.0,
        pieOutline: 2.0,
        pieSegment: 48.0,
        glyph: 24.0,
        labelGap: 2.0,
      ),
      WidgetSize.extraHuge: StratumSpinnerMetrics(
        side: 96.0,
        stroke: 5.0,
        pieOutline: 3.0,
        pieSegment: 76.0,
        glyph: 24.0,
        labelGap: 4.0,
      ),
    }.entries) {
      test('the ${size.name} step holds its Figma lengths and no inset', () {
        final metrics = StratumSpinnerMetrics.of(size);
        expect(metrics.side, expected.side);
        expect(metrics.stroke, expected.stroke);
        expect(metrics.inset, isNull);
        expect(metrics.pieOutline, expected.pieOutline);
        expect(metrics.pieSegment, expected.pieSegment);
        expect(metrics.glyph, expected.glyph);
        expect(metrics.labelGap, expected.labelGap);
      });
    }

    test('huge takes its own step, apart from large', () {
      expect(
        StratumSpinnerMetrics.of(WidgetSize.huge),
        isNot(StratumSpinnerMetrics.of(WidgetSize.large)),
      );
    });

    test('copyWith changes only the field it names', () {
      final base = StratumSpinnerMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(labelGap: 10);
      expect(changed.labelGap, 10);
      expect(changed.copyWith(labelGap: base.labelGap), base);
    });
  });
}
