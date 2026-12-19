import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumBadgeCloseButtonMetrics', () {
    for (final size in WidgetSize.values) {
      test('the ${size.name} size holds the one drawn glyph and box', () {
        expect(
          StratumBadgeCloseButtonMetrics.of(size),
          const StratumBadgeCloseButtonMetrics(glyph: 7, box: 16),
        );
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumBadgeCloseButtonMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(glyph: 9);
      expect(changed.glyph, 9);
      expect(changed.box, base.box);
      expect(changed.copyWith(glyph: base.glyph), base);
    });
  });
}
