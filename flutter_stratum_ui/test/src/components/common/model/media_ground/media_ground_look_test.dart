import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_test/flutter_test.dart';

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

Matcher _blackAt(double alpha) => isA<Color>()
    .having((color) => color.r, 'r', 0)
    .having((color) => color.g, 'g', 0)
    .having((color) => color.b, 'b', 0)
    .having((color) => color.a, 'a', closeTo(alpha, 1e-9));

void main() {
  test('the faint look is a faint black fill under black', () {
    final look = mediaLookOf(MediaTone.faint, plateOpacity: 0.6);

    expect(look.fill, _blackAt(0.04));
    expect(look.hoverFill, _blackAt(0.06));
    expect(look.pressFill, _blackAt(0.08));
    expect(look.content, _black);
  });

  test('the strong look fills at the given opacity under white', () {
    final look = mediaLookOf(MediaTone.strong, plateOpacity: 0.6);

    expect(look.fill, _blackAt(0.6));
    expect(look.hoverFill, _blackAt(0.7));
    expect(look.pressFill, _blackAt(0.8));
    expect(look.content, _white);
  });

  for (final (rest, hover) in [(0.8, 0.9), (1.0, 1.0)]) {
    test('hover and press stop at full black, at $rest', () {
      final look = mediaLookOf(MediaTone.strong, plateOpacity: rest);

      expect(look.hoverFill, _blackAt(hover));
      expect(look.pressFill, _blackAt(1));
    });
  }

  test('the strong look holds 4.5:1 over white from the lowest opacity a theme '
      'may set', () {
    final look = mediaLookOf(MediaTone.strong, plateOpacity: 0.54);

    final blended = Color.alphaBlend(look.fill, _white);

    expect(contrastRatio(look.content, blended), greaterThanOrEqualTo(4.5));
  });
}
