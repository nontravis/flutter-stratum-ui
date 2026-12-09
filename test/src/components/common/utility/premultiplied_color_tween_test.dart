import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PremultipliedColorTween', () {
    test('opaque ends match Color.lerp at every step', () {
      const begin = Color(0xff102030);
      const end = Color(0xffe0a040);
      final tween = PremultipliedColorTween(begin: begin, end: end);

      for (final t in [0.0, 0.25, 0.5, 0.75, 1.0]) {
        expect(
          tween.transform(t),
          isSameColorAs(Color.lerp(begin, end, t)!, threshold: 0.002),
        );
      }
    });

    test('equal colors stay that color at every step', () {
      const color = Color(0x80336699);
      final tween = PremultipliedColorTween(begin: color, end: color);

      for (final t in [0.0, 0.3, 1.0]) {
        expect(tween.transform(t), isSameColorAs(color, threshold: 0.002));
      }
    });

    test('a fade from transparent black keeps the target color and moves only '
        'its alpha', () {
      const target = Color(0xffffb800);
      final tween = PremultipliedColorTween(
        begin: const Color(0x00000000),
        end: target,
      );

      final mid = tween.transform(0.5)!;

      expect(mid.a, closeTo(0.5, 0.002));
      expect(
        mid,
        isSameColorAs(target.withValues(alpha: 0.5), threshold: 0.002),
      );
    });

    test('a translucent end blends by its alpha so no mid color is darker '
        'than both ends over a light page', () {
      const page = Color(0xffffffff);
      const begin = Color(0x0f000000);
      const end = Color(0xffffb800);
      final tween = PremultipliedColorTween(begin: begin, end: end);
      final low = Color.alphaBlend(begin, page).computeLuminance();
      final high = Color.alphaBlend(end, page).computeLuminance();

      for (var step = 0; step <= 20; step++) {
        final mid = Color.alphaBlend(tween.transform(step / 20)!, page);

        expect(
          mid.computeLuminance(),
          inInclusiveRange(low < high ? low : high, low < high ? high : low),
        );
      }
    });

    test('both ends fully transparent give a transparent color', () {
      final tween = PremultipliedColorTween(
        begin: const Color(0x00ff0000),
        end: const Color(0x0000ff00),
      );

      expect(tween.transform(0.5)!.a, 0);
    });

    test('a null end fades the other end in or out at its own color', () {
      const color = Color(0xff3366cc);

      expect(
        PremultipliedColorTween(end: color).transform(0.5),
        isSameColorAs(color.withValues(alpha: 0.5), threshold: 0.002),
      );
      expect(
        PremultipliedColorTween(begin: color).transform(0.25),
        isSameColorAs(color.withValues(alpha: 0.75), threshold: 0.002),
      );
      expect(PremultipliedColorTween().transform(0.5), isNull);
    });
  });
}
