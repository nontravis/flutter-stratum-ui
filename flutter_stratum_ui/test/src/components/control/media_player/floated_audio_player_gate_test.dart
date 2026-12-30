import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';

const List<(StratumFloatedAudioPlayerPlatform, double)> _layouts = [
  (mobile, 320.0),
  (desktop, 1000.0),
];

const List<AccessibilityGuideline> _targets = [
  androidTapTargetGuideline,
  iOSTapTargetGuideline,
  MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
];

List<StratumThemeData> get _everyTheme => [
  defaultThemeSet.light,
  defaultThemeSet.dark!,
  ?defaultThemeSet.highContrastLight,
  ?defaultThemeSet.highContrastDark,
];

void _fail(FakePlaybackController controller) =>
    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );

Widget _host(
  FakePlaybackController controller,
  StratumFloatedAudioPlayerPlatform platform,
  double width, {
  StratumThemeData? theme,
  double textScale = 1,
  bool disabled = false,
}) => playerHost(
  width: width,
  theme: theme,
  textScale: textScale,
  floated(controller, platform: platform, onClose: noop, disabled: disabled),
);

void main() {
  testWidgets('contrast and labels: the texts read and each tap target is '
      'named, on both layouts', (tester) async {
    await wideScreen(tester);
    final semantics = tester.ensureSemantics();
    for (final (platform, width) in _layouts) {
      final controller = readyController();
      await tester.pumpWidget(_host(controller, platform, width));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      _fail(controller);
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    semantics.dispose();
  });

  testWidgets('keyboard and focus: each button and each track show a focused '
      'look on both layouts', (tester) async {
    await wideScreen(tester);
    for (final (platform, width) in _layouts) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_host(readyController(), platform, width));
      final stops = [
        for (final name in ['Previous', 'Play', 'Next', 'Mute', 'Close'])
          if (button(name).evaluate().isNotEmpty) button(name),
        for (var i = 0; i < tracks.evaluate().length; i++) tracks.at(i),
      ];
      expect(stops, hasLength(platform == desktop ? 7 : 5));
      for (final stop in stops) {
        expect(focusRingAlpha(tester, stop), 0, reason: '$platform $stop');
      }

      final ringed = <Finder>{};
      for (var i = 0; i < stops.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        ringed.addAll([
          for (final stop in stops)
            if (focusRingAlpha(tester, stop) > 0) stop,
        ]);
      }
      expect(ringed, stops.toSet(), reason: '$platform');
    }
  });

  testWidgets('keyboard and focus: Space plays and Right seeks from inside, '
      'on both layouts', (tester) async {
    await wideScreen(tester);
    for (final (platform, width) in _layouts) {
      final controller = readyController();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        playerHost(
          width: width,
          FocusScope(
            autofocus: true,
            child: floated(controller, platform: platform),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(controller.commands, ['play', 'seek 0:00:05.000000']);
    }
  });

  testWidgets('reduced motion: one frame after a failure the box has its '
      'settled size, on both layouts', (tester) async {
    await wideScreen(tester);
    for (final (platform, width) in _layouts) {
      Widget host(FakePlaybackController controller) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _host(controller, platform, width),
      );
      final controller = readyController();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(host(controller));
      _fail(controller);
      await tester.pump();
      final first = tester.getRect(floatedPlayer);
      await tester.pumpAndSettle();

      expect(tester.getRect(floatedPlayer), first);
    }
  });

  testWidgets('text scale: twice the text size cuts no time and shows no '
      'overflow, on both layouts', (tester) async {
    await wideScreen(tester);
    for (final (platform, width) in [..._layouts, (desktop, 840.0)]) {
      final controller = readyController(duration: const Duration(hours: 2));
      await tester.pumpWidget(_host(controller, platform, width, textScale: 2));
      expect(tester.takeException(), isNull, reason: '$platform $width');
      final box = tester.getRect(floatedPlayer);
      for (final time in ['0:00:00', '2:00:00']) {
        expect(box.expandToInclude(tester.getRect(find.text(time))), box);
      }

      _fail(controller);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$platform $width');
    }
  });

  testWidgets('target size: every target meets the platform size, on both '
      'layouts', (tester) async {
    await wideScreen(tester);
    final semantics = tester.ensureSemantics();
    for (final (platform, width) in _layouts) {
      final controller = readyController();
      await tester.pumpWidget(_host(controller, platform, width));
      await tester.pumpAndSettle();
      for (final guideline in _targets) {
        await expectLater(tester, meetsGuideline(guideline));
      }

      _fail(controller);
      await tester.pumpAndSettle();
      for (final guideline in _targets) {
        await expectLater(tester, meetsGuideline(guideline));
      }
    }
    semantics.dispose();
  });

  testWidgets('screen reader: one group named for the player, with the title, '
      'the named buttons, and the scrubber, on both layouts', (tester) async {
    await wideScreen(tester);
    final semantics = tester.ensureSemantics();
    for (final (platform, width) in _layouts) {
      await tester.pumpWidget(_host(readyController(), platform, width));

      expect(find.bySemanticsLabel('Podcast player'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('The story behind Inter')),
        findsOneWidget,
      );
      for (final name in ['Previous', 'Next', 'Close', 'Play']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(name)),
          isSemantics(label: name, isButton: true, isEnabled: true),
        );
      }
      expect(
        tester.getSemantics(find.bySemanticsLabel('Playback position')),
        isSemantics(label: 'Playback position', isSlider: true),
      );
    }
    semantics.dispose();
  });

  testWidgets('contrast in every theme: the title and the times read on both '
      'layouts', (tester) async {
    await wideScreen(tester);
    final semantics = tester.ensureSemantics();
    for (final theme in _everyTheme) {
      for (final (platform, width) in _layouts) {
        await tester.pumpWidget(
          _host(readyController(), platform, width, theme: theme),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
    }
    semantics.dispose();
  });

  testWidgets('color-only meaning: playing, ended, and failed each change the '
      'glyph or show words, under high contrast', (tester) async {
    final controller = readyController();
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        highContrast: StratumHighContrastMode.on,
        child: playerHost(floated(controller)),
      ),
    );
    expect(find.byIcon(PhosphorIconsFill.play), findsOneWidget);

    controller.value = controller.value.copyWith(isPlaying: true);
    await tester.pump();
    expect(find.byIcon(PhosphorIconsFill.pause), findsOneWidget);

    controller.value = controller.value.copyWith(
      isPlaying: false,
      isEnded: true,
    );
    await tester.pump();
    expect(
      find.byIcon(PhosphorIconsFill.arrowCounterClockwise),
      findsOneWidget,
    );

    _fail(controller);
    await tester.pumpAndSettle();
    expect(find.text('Audio unavailable'), findsOneWidget);
    expect(retry, findsOneWidget);
  });

  testWidgets('pointer and drag: a tap on the scrubber seeks, and one on the '
      'volume track sets the volume', (tester) async {
    await wideScreen(tester);
    final controller = readyController();
    await tester.pumpWidget(_host(controller, desktop, 1000));

    await tester.tap(tracks.first);
    await tester.tapAt(
      tester.getRect(tracks.last).centerLeft + const Offset(20, 0),
    );
    await tester.pumpAndSettle();

    expect(seeksOf(controller), hasLength(1));
    expect(controller.value.volume, lessThan(0.5));
  });

  testWidgets('mouse cursor: the buttons and the tracks show the tap cursor, '
      'and a disabled player does not', (tester) async {
    await wideScreen(tester);
    await tester.pumpWidget(_host(readyController(), desktop, 1000));
    for (final name in ['Previous', 'Play', 'Next', 'Mute', 'Close']) {
      expect(
        await cursorAt(tester, tester.getCenter(button(name))),
        enabledTapCursor,
        reason: name,
      );
    }
    for (final track in [tracks.first, tracks.last]) {
      expect(await cursorAt(tester, tester.getCenter(track)), enabledTapCursor);
    }

    await tester.pumpWidget(
      _host(readyController(), desktop, 1000, disabled: true),
    );
    expect(
      await cursorAt(
        tester,
        tester.getCenter(find.byType(IconButtonFrame).at(1)),
      ),
      isNot(SystemMouseCursors.click),
    );
  });

  testWidgets('a disabled player takes no input', (tester) async {
    await wideScreen(tester);
    var closes = 0;
    final controller = readyController();
    await tester.pumpWidget(
      playerHost(
        width: 1000,
        floated(controller, disabled: true, onClose: () => closes++),
      ),
    );

    await tester.tap(button('Play'), warnIfMissed: false);
    await tester.tap(button('Close'), warnIfMissed: false);
    await tester.tap(tracks.first, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(controller.commands, isEmpty);
    expect(closes, 0);
  });
}
