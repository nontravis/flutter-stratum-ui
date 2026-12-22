import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumScrollbarMetrics', () {
    for (final MapEntry(key: look, value: expected) in {
      StratumScrollbarLook.custom: const StratumScrollbarMetrics(
        barThickness: 8,
        crossPadding: 2,
        mainPadding: 2,
        thumbThickness: 4,
        hoverThumbThickness: 6,
        thumbRadius: 3,
      ),
      StratumScrollbarLook.macOs: const StratumScrollbarMetrics(
        barThickness: 15,
        crossPadding: 2,
        mainPadding: 3,
        thumbThickness: 11,
        hoverThumbThickness: 13,
        thumbRadius: 11,
      ),
      StratumScrollbarLook.windows: const StratumScrollbarMetrics(
        barThickness: 16,
        crossPadding: 0,
        mainPadding: 0,
        thumbThickness: 16,
        hoverThumbThickness: 16,
        thumbRadius: 0,
        buttonLength: 18,
        arrowWidth: 10,
        arrowHeight: 5,
      ),
    }.entries) {
      test('${look.name} look gives the bar, padding, border, and thumb sizes '
          'its Figma variant draws', () {
        expect(StratumScrollbarMetrics.of(look), expected);
      });
    }

    for (final look in StratumScrollbarLook.values) {
      test('${look.name} look names no color, so the theme roles paint', () {
        final metrics = StratumScrollbarMetrics.of(look);
        expect(metrics.thumbColor, isNull);
        expect(metrics.trackColor, isNull);
        expect(metrics.borderColor, isNull);
        expect(metrics.arrowColor, isNull);
      });
    }
  });
}
