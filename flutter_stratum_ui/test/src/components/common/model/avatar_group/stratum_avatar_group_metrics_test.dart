import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _assertionNaming(String field) => throwsA(
  isA<AssertionError>().having(
    (error) => '${error.message}',
    'message',
    startsWith(field),
  ),
);

void main() {
  group('StratumAvatarGroupMetrics', () {
    final medium = StratumAvatarGroupMetrics.of(WidgetSize.medium);

    for (final gap in const [4.0, 0.0]) {
      test('a gap of $gap fails a debug assertion naming it', () {
        expect(() => medium.copyWith(gap: gap), _assertionNaming('gap'));
      });
    }

    test('a negative ring width fails a debug assertion naming it', () {
      expect(
        () => medium.copyWith(ringWidth: -1),
        _assertionNaming('ringWidth'),
      );
    });

    test('a zero ring width passes', () {
      expect(medium.copyWith(ringWidth: 0).ringWidth, 0);
    });
  });
}
