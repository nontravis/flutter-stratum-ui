import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_player_host.dart';

/// The pictures the controls must read over.
const Map<String, Color> _pictures = {
  'white': Color(0xFFFFFFFF),
  'black': Color(0xFF000000),
};

/// A bundled theme, by the app's mode and its high-contrast switch.
class _Theme {
  const new(this.name, this.mode, this.highContrast);

  final String name;
  final ThemeMode mode;
  final StratumHighContrastMode highContrast;
}

/// Every bundled theme; the bars take the dark one of each mode.
const List<_Theme> _themes = [
  _Theme('light', ThemeMode.light, StratumHighContrastMode.off),
  _Theme('dark', ThemeMode.dark, StratumHighContrastMode.off),
  _Theme('highContrastLight', ThemeMode.light, StratumHighContrastMode.on),
  _Theme('highContrastDark', ThemeMode.dark, StratumHighContrastMode.on),
];

Future<void> _pump(
  WidgetTester tester,
  FakeVideoPlaybackController controller, {
  required StratumVideoPlayerStyle style,
  required ThemeMode themeMode,
  required StratumHighContrastMode highContrast,
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    MaterialApp(
      home: StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: themeMode,
        highContrast: highContrast,
        child: Material(
          child: HitOnlyRegion(
            child: Center(
              child: SizedBox(
                width: 480,
                child: video(controller, style: style, size: WidgetSize.large),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double _contrast(Color first, Color second) {
  final a = first.computeLuminance() + 0.05;
  final b = second.computeLuminance() + 0.05;
  return a > b ? a / b : b / a;
}

/// [ratio] at one decimal, as the figures are written.
double _toOneDecimal(double ratio) => (ratio * 10).roundToDouble() / 10;

/// The color the controls stand on over [picture]: the bar's own fill, or the
/// foot of the gradient, laid over it.
Color _ground(
  WidgetTester tester,
  StratumVideoPlayerStyle style,
  Color picture,
) {
  final styles = tester
      .widgetList<ContainerLayout>(
        find.descendant(
          of: find.byType(StratumVideoPlayer),
          matching: find.byType(ContainerLayout),
        ),
      )
      .map((layout) => layout.style)
      .nonNulls;
  final fill = style == StratumVideoPlayerStyle.float
      ? styles
            .firstWhere((style) => style.backgroundBlur != null)
            .backgroundColor!
      : (styles
                    .firstWhere((style) => style.backgroundGradient != null)
                    .backgroundGradient!
                as LinearGradient)
            .colors
            .last;
  return Color.alphaBlend(fill, picture);
}

Color _text(WidgetTester tester, String text, Color ground) => Color.alphaBlend(
  tester.widget<Text>(find.text(text)).style!.color!,
  ground,
);

Color _layer(WidgetTester tester, Key key) =>
    tester.widget<ContainerLayout>(find.byKey(key)).style!.backgroundColor!;

void main() {
  testWidgets("contrast in every theme: the video's time, duration, and "
      'scrubber read over a white and a black picture', (tester) async {
    for (final _Theme(:name, :mode, :highContrast) in _themes) {
      for (final style in [
        StratumVideoPlayerStyle.faded,
        StratumVideoPlayerStyle.float,
      ]) {
        await _pump(
          tester,
          readyVideo(
            duration: const Duration(seconds: 100),
            position: const Duration(seconds: 50),
          ),
          style: style,
          themeMode: mode,
          highContrast: highContrast,
        );
        for (final MapEntry(key: picture, value: color) in _pictures.entries) {
          final reason = '$name ${style.name} over $picture';
          final ground = _ground(tester, style, color);
          final time = _text(tester, '00:50', ground);
          final length = _text(tester, '01:40', ground);
          final rail = Color.alphaBlend(_layer(tester, railKey), ground);
          final fill = Color.alphaBlend(_layer(tester, fillKey), rail);
          expect(
            _contrast(time, ground),
            greaterThanOrEqualTo(4.5),
            reason: '$reason time',
          );
          expect(
            _contrast(length, ground),
            greaterThanOrEqualTo(4.5),
            reason: '$reason duration',
          );
          expect(
            _toOneDecimal(_contrast(rail, ground)),
            greaterThanOrEqualTo(3.4),
            reason: '$reason rail against the ground',
          );
          expect(
            _toOneDecimal(_contrast(rail, fill)),
            greaterThanOrEqualTo(3.4),
            reason: '$reason rail against the played part',
          );
          expect(
            _contrast(fill, ground),
            greaterThanOrEqualTo(3),
            reason: '$reason played part',
          );
          // Black over white is the hardest case, whose figures the design
          // holds: 80% black under the faded time and the floating length.
          if (picture == 'white') {
            expect(
              (_contrast(length, ground) * 100).round() / 100,
              closeTo(5.66, 0.05),
              reason: '$reason duration',
            );
            if (style == StratumVideoPlayerStyle.faded) {
              expect(
                _toOneDecimal(_contrast(time, ground)),
                12.6,
                reason: '$reason time',
              );
            }
          }
        }
      }
    }
  });

  testWidgets('contrast in every theme: the no-control badge glyph reads over '
      'a white and a black picture', (tester) async {
    for (final _Theme(:name, :mode, :highContrast) in _themes) {
      await _pump(
        tester,
        idleVideo(),
        style: StratumVideoPlayerStyle.noControl,
        themeMode: mode,
        highContrast: highContrast,
      );
      final badge = find.byType(VideoPlayBadge);
      final shade = tester
          .widget<ColoredBox>(
            find.descendant(of: badge, matching: find.byType(ColoredBox)),
          )
          .color;
      final plate = tester
          .widgetList<ContainerLayout>(
            find.descendant(of: badge, matching: find.byType(ContainerLayout)),
          )
          .map((layout) => layout.style?.backgroundColor)
          .nonNulls
          .single;
      final glyph = tester
          .widget<Icon>(find.descendant(of: badge, matching: find.byType(Icon)))
          .color!;
      for (final MapEntry(key: picture, value: color) in _pictures.entries) {
        final ground = Color.alphaBlend(plate, Color.alphaBlend(shade, color));

        expect(
          _contrast(Color.alphaBlend(glyph, ground), ground),
          greaterThanOrEqualTo(3),
          reason: '$name over $picture',
        );
      }
    }
  });
}
