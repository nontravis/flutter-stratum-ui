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

    test('keeps the patched face up to a rise of exactly the tolerance and '
        'gives way just above it', () {
      // Ascender plus descender of 0 puts the baseline at half the line box.
      PatchedFontMetrics.record(
        _family,
        const FontVerticalMetrics(
          ascender: 1000,
          descender: -1000,
          unitsPerEm: 2048,
        ),
      );

      final tooHigh = {
        for (final rise in [0.29, 0.3, 0.31])
          rise: PatchedFontMetrics.roundsTooHigh(
            _family,
            fontSize: 16,
            lineBox: 2 * (10 + rise),
          ),
      };

      expect(tooHigh, {0.29: false, 0.3: false, 0.31: true});
    });

    test('keeps the patched face of a family whose units per em are 0', () {
      PatchedFontMetrics.record(
        _family,
        const FontVerticalMetrics(
          ascender: 1891,
          descender: -587,
          unitsPerEm: 0,
        ),
      );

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

  group('PatchedFontMetrics plain faces', () {
    test('knows a plain face only once it is recorded as registered', () {
      final before = PatchedFontMetrics.isPlainRegistered('Inter_regular');

      PatchedFontMetrics.recordPlain('Inter_regular');

      expect(before, isFalse);
      expect(PatchedFontMetrics.isPlainRegistered('Inter_regular'), isTrue);
    });

    test('tells its listeners and moves to a new generation on each new '
        'metrics or plain face, and not on a plain face it already '
        'knows', () {
      var heard = 0;
      void listener() => heard++;
      PatchedFontMetrics.changes.addListener(listener);
      addTearDown(() => PatchedFontMetrics.changes.removeListener(listener));
      final before = PatchedFontMetrics.generation;

      PatchedFontMetrics.record(_family, _patchedInter);
      PatchedFontMetrics.recordPlain('Inter_regular');
      final afterTwo = PatchedFontMetrics.generation;
      PatchedFontMetrics.recordPlain('Inter_regular');

      expect(heard, 2);
      expect(afterTwo, isNot(before));
      expect(PatchedFontMetrics.generation, afterTwo);
    });
  });
}
