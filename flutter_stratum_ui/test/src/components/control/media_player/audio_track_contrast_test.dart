import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';

/// The colors of one inline player, each as it shows over the page.
typedef _Shown = ({Color ground, Color rail, Color fill, Color time});

Future<_Shown> _shown(
  WidgetTester tester,
  StratumThemeData theme,
  StratumFieldStyle style,
) async {
  await tester.pumpWidget(
    playerHost(
      theme: theme,
      StratumInlineAudioPlayer(
        controller: readyController(position: const Duration(seconds: 50)),
        semanticLabel: 'Article audio',
        style: style,
      ),
    ),
  );
  await tester.pumpAndSettle();
  Color layer(Key key) =>
      tester.widget<ContainerLayout>(find.byKey(key)).style!.backgroundColor!;
  final box = tester
      .widgetList<ContainerLayout>(
        find.descendant(
          of: find.byType(StratumInlineAudioPlayer),
          matching: find.byType(ContainerLayout),
        ),
      )
      .firstWhere((layout) => layout.style?.border != null);
  final page = theme.color.background.defaults.normal;
  final ground = Color.alphaBlend(box.style!.backgroundColor!, page);
  final rail = Color.alphaBlend(layer(railKey), ground);
  return (
    ground: ground,
    rail: rail,
    fill: Color.alphaBlend(layer(fillKey), rail),
    time: Color.alphaBlend(
      tester.widget<Text>(find.text('00:50')).style!.color!,
      ground,
    ),
  );
}

double _contrast(Color first, Color second) {
  final a = first.computeLuminance() + 0.05;
  final b = second.computeLuminance() + 0.05;
  return a > b ? a / b : b / a;
}

/// [ratio] at the two decimals the recorded range is written in.
double _rounded(double ratio) => (ratio * 100).roundToDouble() / 100;

void main() {
  final themes = {
    'light': defaultThemeSet.light,
    'dark': defaultThemeSet.dark!,
  };

  testWidgets("the unplayed part of an inline player's track stands at its "
      'recorded contrast', (tester) async {
    for (final MapEntry(key: name, value: theme) in themes.entries) {
      for (final style in StratumFieldStyle.values) {
        final shown = await _shown(tester, theme, style);

        expect(
          _rounded(_contrast(shown.rail, shown.ground)),
          inInclusiveRange(1.13, 1.37),
          reason: '$name $style',
        );
      }
    }
  });

  testWidgets("the unplayed part of a floated player's track stands at its "
      'recorded contrast', (tester) async {
    await wideScreen(tester);
    for (final MapEntry(key: name, value: theme) in themes.entries) {
      await tester.pumpWidget(
        playerHost(
          theme: theme,
          width: null,
          floated(
            readyController(position: const Duration(seconds: 50)),
            platform: desktop,
            customWidth: 1366,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final box = tester
          .widgetList<ContainerLayout>(
            find.descendant(
              of: floatedPlayer,
              matching: find.byType(ContainerLayout),
            ),
          )
          .firstWhere((layout) => layout.style?.dropShadow != null);
      final ground = Color.alphaBlend(
        box.style!.backgroundColor!,
        theme.color.background.defaults.normal,
      );
      expect(tracks, findsNWidgets(2));
      for (var track = 0; track < 2; track++) {
        final rail = tester.widget<ContainerLayout>(
          find.descendant(of: tracks.at(track), matching: find.byKey(railKey)),
        );

        expect(
          _rounded(
            _contrast(
              Color.alphaBlend(rail.style!.backgroundColor!, ground),
              ground,
            ),
          ),
          inInclusiveRange(1.13, 1.37),
          reason: '$name track $track',
        );
      }
    }
  });

  testWidgets('the played part and the time meet their floor', (tester) async {
    for (final MapEntry(key: name, value: theme) in themes.entries) {
      for (final style in StratumFieldStyle.values) {
        final shown = await _shown(tester, theme, style);

        expect(
          _contrast(shown.fill, shown.ground),
          greaterThanOrEqualTo(3),
          reason: '$name $style played',
        );
        expect(
          _contrast(shown.time, shown.ground),
          greaterThanOrEqualTo(4.5),
          reason: '$name $style time',
        );
      }
    }
  });
}
