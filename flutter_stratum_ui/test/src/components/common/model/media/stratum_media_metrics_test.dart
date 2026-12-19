import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumMediaMetrics', () {
    const drawn = StratumMediaMetrics(iconSize: 32, gap: 4, closeInset: 8);
    for (final size in WidgetSize.values) {
      test('the ${size.name} size holds the one drawn step', () {
        expect(StratumMediaMetrics.of(size), drawn);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumMediaMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(closeInset: 16);
      expect(changed.closeInset, 16);
      expect(changed.iconSize, base.iconSize);
      expect(changed.gap, base.gap);
      expect(changed.copyWith(closeInset: base.closeInset), base);
    });
  });
}
