import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/docs_contrast.dart';

const _lightSurface = Color(0xFFDFE2EB);
const _darkSurface = Color(0xFF43474E);

void main() {
  test('a color that already reads well stays as it is', () {
    const color = Color(0xFF1A1C1E);

    expect(readableOn(color, _lightSurface), color);
  });

  for (final (name, color, surface, darker) in [
    ('green on a light surface', const Color(0xFF09885A), _lightSurface, true),
    ('blue on a dark surface', const Color(0xFF569CD6), _darkSurface, false),
    ('red on a light surface', const Color(0xFFFF0000), _lightSurface, true),
    ('olive on a dark surface', const Color(0xFF608B4E), _darkSurface, false),
  ]) {
    test('$name moves to 4.5:1 in its own hue, ${darker ? 'darker' : 'lighter'}'
        ', and no further', () {
      final moved = readableOn(color, surface);

      expect(contrastRatio(moved, surface), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(moved, surface), lessThan(4.7));
      expect(
        HSLColor.fromColor(moved).hue,
        closeTo(HSLColor.fromColor(color).hue, 2),
      );
      expect(
        HSLColor.fromColor(moved).lightness,
        darker
            ? lessThan(HSLColor.fromColor(color).lightness)
            : greaterThan(HSLColor.fromColor(color).lightness),
      );
    });
  }

  test('the contrast ratio of black on white is 21', () {
    expect(
      contrastRatio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 0.001),
    );
  });
}
