import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_test/flutter_test.dart';

/// The `hhea` metrics of Inter Regular after the optical-center patch.
const _patchedInter = FontVerticalMetrics(
  ascender: 1891,
  descender: -587,
  unitsPerEm: 2048,
);

const _family = 'Inter_regular_oc';
const _lineBox = 24.0;

void main() {
  tearDown(PatchedFontMetrics.clear);

  group('PatchedFontMetrics.roundsTooHigh', () {
    test('picks the plain face only where baseline rounding lifts the '
        'patched text more than the tolerance', () {
      PatchedFontMetrics.record(_family, _patchedInter);

      final tooHigh = {
        for (final size in [13.0, 14.0, 15.0, 16.0, 17.0, 18.0])
          size: PatchedFontMetrics.roundsTooHigh(
            _family,
            fontSize: size,
            lineBox: _lineBox,
          ),
      };

      expect(tooHigh, {
        13.0: false,
        14.0: true,
        15.0: false,
        16.0: false,
        17.0: true,
        18.0: false,
      });
    });

    test('keeps the patched face of a family whose metrics are unknown', () {
      expect(
        PatchedFontMetrics.roundsTooHigh(
          _family,
          fontSize: 14,
          lineBox: _lineBox,
        ),
        isFalse,
      );
    });

    test('moves to a new generation on each recorded family', () {
      final before = PatchedFontMetrics.generation;

      PatchedFontMetrics.record(_family, _patchedInter);

      expect(PatchedFontMetrics.generation, isNot(before));
    });
  });
}
