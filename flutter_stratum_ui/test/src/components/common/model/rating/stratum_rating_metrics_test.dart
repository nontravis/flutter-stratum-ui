import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumRatingMetrics', () {
    for (final (step, side, labelGap, text) in [
      (WidgetSize.large, 40.0, 16.0, StratumTextStyle.number.s24),
      (WidgetSize.medium, 24.0, 8.0, StratumTextStyle.number.s14),
      (WidgetSize.small, 16.0, 4.0, StratumTextStyle.number.s12),
    ]) {
      test('${step.name} gives its Figma side, gaps, and number text', () {
        final metrics = StratumRatingMetrics.resolve(step, side);

        expect(metrics.step, step);
        expect(metrics.side, side);
        expect(metrics.symbolGap, 0.0);
        expect(metrics.labelGap, labelGap);
        expect(metrics.labelStyle, text);
      });
    }

    for (final (size, step) in [
      (WidgetSize.extraTiny, WidgetSize.small),
      (WidgetSize.tiny, WidgetSize.small),
      (WidgetSize.huge, WidgetSize.large),
      (WidgetSize.extraHuge, WidgetSize.large),
    ]) {
      test('${size.name} maps to the nearest Figma step ${step.name}', () {
        final metrics = StratumRatingMetrics.resolve(
          size,
          StratumRatingMetrics.sideOf(size),
        );

        expect(metrics.step, step);
        expect(metrics.side, StratumRatingMetrics.sideOf(step));
        expect(
          metrics.labelGap,
          StratumRatingMetrics.resolve(step, metrics.side).labelGap,
        );
      });
    }

    test('a custom side keeps its own side and the step it is given', () {
      final metrics = StratumRatingMetrics.resolve(WidgetSize.medium, 30);

      expect(metrics.side, 30.0);
      expect(metrics.step, WidgetSize.medium);
      expect(metrics.labelGap, 8.0);
      expect(metrics.labelStyle, StratumTextStyle.number.s14);
    });

    for (final (size, dotBox) in [
      (WidgetSize.large, const Size(30, 40)),
      (WidgetSize.medium, const Size(18, 24)),
      (WidgetSize.small, const Size(12, 16)),
    ]) {
      test(
        'a dot box is three quarters as wide as its height at ${size.name}',
        () {
          final metrics = StratumRatingMetrics.resolve(
            size,
            StratumRatingMetrics.sideOf(size),
          );

          expect(metrics.boxOf(StratumRatingStyle.dot), dotBox);
          for (final style in [
            StratumRatingStyle.star,
            StratumRatingStyle.heart,
          ]) {
            expect(
              metrics.boxOf(style),
              Size.square(StratumRatingMetrics.sideOf(size)),
            );
          }
        },
      );
    }

    for (final (step, side, star, heart, disc, ownShapes, pageTeeth) in [
      (
        WidgetSize.large,
        40.0,
        const Rect.fromLTWH(10 / 3, 10 / 3, 100 / 3, 95 / 3),
        const Rect.fromLTWH(5, 8.33, 30, 24.2014),
        36.0,
        false,
        true,
      ),
      (
        WidgetSize.medium,
        24.0,
        const Rect.fromLTWH(2, 2, 20, 19),
        const Rect.fromLTWH(3, 5, 18, 14.5208),
        20.0,
        false,
        false,
      ),
      (
        WidgetSize.small,
        16.0,
        const Rect.fromLTWH(2, 2, 12, 12),
        const Rect.fromLTWH(2, 3, 12, 10.2426),
        12.0,
        true,
        false,
      ),
    ]) {
      test('${step.name} gives its drawn lengths in its Figma box', () {
        final metrics = StratumRatingMetrics.resolve(step, 30);

        expect(metrics.stepSide, side);
        expect(metrics.starBox, star);
        expect(metrics.heartBox, heart);
        expect(metrics.faceDisc, disc);
        expect(metrics.faceInset, 2.0);
        expect(metrics.hasOwnShapes, ownShapes);
        expect(metrics.hasPageTeeth, pageTeeth);
      });
    }

    for (final (size, step) in [
      (WidgetSize.extraTiny, WidgetSize.small),
      (WidgetSize.tiny, WidgetSize.small),
      (WidgetSize.huge, WidgetSize.large),
      (WidgetSize.extraHuge, WidgetSize.large),
    ]) {
      test('a ${size.name} step reads the drawn lengths of ${step.name}', () {
        final given = StratumRatingMetrics.resolve(
          WidgetSize.medium,
          30,
        ).copyWith(step: size);
        final expected = StratumRatingMetrics.resolve(step, 30);

        expect(given.stepSide, expected.stepSide);
        expect(given.starBox, expected.starBox);
        expect(given.heartBox, expected.heartBox);
        expect(given.faceDisc, expected.faceDisc);
        expect(given.hasOwnShapes, expected.hasOwnShapes);
        expect(given.hasPageTeeth, expected.hasPageTeeth);
      });
    }

    test('copyWith retunes one length and keeps the rest', () {
      final metrics = StratumRatingMetrics.resolve(
        WidgetSize.medium,
        24,
      ).copyWith(symbolGap: 2);

      expect(metrics.symbolGap, 2.0);
      expect(metrics.labelGap, 8.0);
    });
  });
}
