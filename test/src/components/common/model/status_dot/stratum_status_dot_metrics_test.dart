import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumStatusDotMetrics', () {
    for (final size in WidgetSize.values) {
      test('the ${size.name} size holds the one drawn step', () {
        expect(
          StratumStatusDotMetrics.of(size),
          const StratumStatusDotMetrics(side: 8),
        );
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumStatusDotMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(side: 12);
      expect(changed.side, 12);
      expect(changed.copyWith(side: base.side), base);
    });
  });
}
