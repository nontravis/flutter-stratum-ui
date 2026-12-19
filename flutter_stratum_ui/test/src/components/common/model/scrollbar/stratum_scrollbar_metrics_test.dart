import 'package:flutter/services.dart';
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
        thumbColor: Color(0x3D000000),
        borderColor: Color(0xFFDEDEDE),
      ),
      StratumScrollbarLook.windows: const StratumScrollbarMetrics(
        barThickness: 16,
        crossPadding: 0,
        mainPadding: 0,
        thumbThickness: 16,
        hoverThumbThickness: 16,
        thumbRadius: 0,
        thumbColor: Color(0xFFC1C1C1),
        trackColor: Color(0xFFF1F1F1),
        buttonLength: 18,
        arrowWidth: 10,
        arrowHeight: 5,
        arrowColor: Color(0xFF505050),
      ),
    }.entries) {
      test('${look.name} look gives the bar, padding, border, and thumb sizes '
          'its Figma variant draws', () {
        expect(StratumScrollbarMetrics.of(look), expected);
      });
    }

    test('custom look names no thumb color, so the theme token colors it', () {
      expect(
        StratumScrollbarMetrics.of(StratumScrollbarLook.custom).thumbColor,
        isNull,
      );
    });
  });
}
