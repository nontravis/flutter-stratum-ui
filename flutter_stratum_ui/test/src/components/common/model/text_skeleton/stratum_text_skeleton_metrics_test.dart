import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumTextSkeletonMetrics', () {
    for (final MapEntry(key: size, value: rowHeight) in {
      FontSize.s10: 16.0,
      FontSize.s12: 16.0,
      FontSize.s14: 24.0,
      FontSize.s16: 24.0,
      FontSize.s18: 28.0,
      FontSize.s20: 34.0,
      FontSize.s24: 48.0,
      FontSize.s36: 48.0,
      FontSize.s48: 72.0,
      FontSize.s56: 72.0,
    }.entries) {
      test('the ${size.name} step holds its Figma row height', () {
        expect(StratumTextSkeletonMetrics.of(size).rowHeight, rowHeight);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumTextSkeletonMetrics.of(FontSize.s16);
      final changed = base.copyWith(rowHeight: 30);
      expect(changed.rowHeight, 30);
      expect(changed.copyWith(rowHeight: base.rowHeight), base);
    });
  });
}
