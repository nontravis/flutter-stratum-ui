import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

/// One step's lengths, in the order of the model's fields.
class _Step {
  const new(
    this.side,
    this.icon,
    this.statusDot,
    this.cutOut,
    this.ringGap,
    this.ringWidth,
    this.circleDotInset,
    this.circleBadgeInset,
  );

  final double side;
  final double icon;
  final double statusDot;
  final double cutOut;
  final double ringGap;
  final double ringWidth;
  final double circleDotInset;
  final double circleBadgeInset;
}

void main() {
  group('StratumAvatarMetrics', () {
    const tiny = _Step(16, 10, 4, 2, 1, 1, 0, 0);
    const small = _Step(24, 12, 6, 2, 1, 1, 1, 1);
    const medium = _Step(32, 16, 8, 2, 2, 1, 1, 1);
    const large = _Step(48, 24, 12, 2, 2, 2, 1, -1);
    const huge = _Step(64, 32, 12, 2, 2, 2, 3, 1);
    const extraHuge = _Step(96, 48, 12, 2, 2, 2, 8, 6);
    final steps = {
      WidgetSize.extraTiny: tiny,
      WidgetSize.tiny: tiny,
      WidgetSize.small: small,
      WidgetSize.medium: medium,
      WidgetSize.large: large,
      WidgetSize.huge: huge,
      WidgetSize.extraHuge: extraHuge,
    };

    for (final MapEntry(key: size, value: step) in steps.entries) {
      test('the ${size.name} step holds the Figma lengths', () {
        final metrics = StratumAvatarMetrics.of(size);
        expect(metrics.side, step.side);
        expect(metrics.icon, step.icon);
        expect(metrics.statusDot, step.statusDot);
        expect(metrics.cutOut, step.cutOut);
        expect(metrics.ringGap, step.ringGap);
        expect(metrics.ringWidth, step.ringWidth);
        expect(metrics.circleDotInset, step.circleDotInset);
        expect(metrics.circleBadgeInset, step.circleBadgeInset);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumAvatarMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(ringWidth: 5);
      expect(changed.ringWidth, 5);
      expect(changed.side, base.side);
      expect(changed.icon, base.icon);
      expect(changed.statusDot, base.statusDot);
      expect(changed.cutOut, base.cutOut);
      expect(changed.ringGap, base.ringGap);
      expect(changed.circleDotInset, base.circleDotInset);
      expect(changed.circleBadgeInset, base.circleBadgeInset);
      expect(changed.copyWith(ringWidth: base.ringWidth), base);
    });
  });
}
