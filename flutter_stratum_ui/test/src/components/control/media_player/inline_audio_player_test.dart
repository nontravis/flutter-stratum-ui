import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';

const _hour = Duration(hours: 1, minutes: 2, seconds: 3);

StratumInlineAudioPlayer _sized(
  FakePlaybackController controller, {
  WidgetSize? size,
  StratumFieldStyle style = StratumFieldStyle.outline,
}) => StratumInlineAudioPlayer(
  controller: controller,
  semanticLabel: 'Article audio',
  size: size,
  style: style,
);

/// Fails on a text of the player that draws outside its box or is cut.
void _expectTextWhole(WidgetTester tester) {
  final box = tester.getRect(find.byType(StratumInlineAudioPlayer));
  final texts = find.descendant(
    of: find.byType(StratumInlineAudioPlayer),
    matching: find.byType(RichText),
  );
  for (final element in texts.evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    if ((paragraph.text.style?.fontFamily ?? '').startsWith('Phosphor')) {
      continue;
    }
    expect(paragraph.didExceedMaxLines, isFalse);
    final drawn = paragraph.localToGlobal(Offset.zero) & paragraph.size;
    expect(
      box.expandToInclude(drawn),
      box,
      reason: '${paragraph.text.toPlainText()} $drawn',
    );
    // A time never wraps; the message wraps, so its box alone is checked.
    if (paragraph.softWrap) continue;
    expect(
      paragraph.size.width,
      greaterThanOrEqualTo(
        paragraph.getMinIntrinsicWidth(double.infinity).floorToDouble(),
      ),
      reason: '${paragraph.text.toPlainText()} $drawn $box',
    );
  }
}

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

void main() {
  testWidgets('contrast and labels: the times and the message read, and each '
      'tap target is named', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = readyController();
    await tester.pumpWidget(playerHost(player(controller)));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('target size: the play and Retry buttons take a whole target in '
      'every size', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      final controller = readyController();
      await tester.pumpWidget(playerHost(_sized(controller, size: size)));
      await tester.pumpAndSettle();
      for (final guideline in _targets) {
        await expectLater(tester, meetsGuideline(guideline));
      }

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: const MediaPlaybackFailure(canRetry: true),
      );
      await tester.pumpAndSettle();
      for (final guideline in _targets) {
        await expectLater(tester, meetsGuideline(guideline));
      }
    }
    semantics.dispose();
  });

  testWidgets('contrast in every theme: both styles keep their text readable', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final theme in _everyTheme) {
      for (final style in StratumFieldStyle.values) {
        await tester.pumpWidget(
          playerHost(theme: theme, _sized(readyController(), style: style)),
        );
        await tester.pumpAndSettle();
        await expectLater(
          tester,
          meetsGuideline(textContrastGuideline),
          reason: '${_everyTheme.indexOf(theme)} $style',
        );
      }
    }
    semantics.dispose();
  });

  testWidgets('reduced motion: a new position is drawn at once', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final isAppSetting in [true, false]) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(reduceMotion: !isAppSetting);
      final controller = readyController();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        playerHost(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(disableAnimations: isAppSetting),
              child: player(controller),
            ),
          ),
        ),
      );

      controller.value = controller.value.copyWith(
        position: const Duration(seconds: 50),
      );
      await tester.pump();

      expect(
        tester.getSize(find.byKey(fillKey)).width,
        closeTo(tester.getSize(find.byKey(railKey)).width / 2, 1),
      );
    }
  });

  testWidgets('text scale: at twice the text size no text is cut', (
    tester,
  ) async {
    for (final (size, width) in [
      (WidgetSize.small, 280.0),
      (WidgetSize.large, 238.0),
      (WidgetSize.medium, 246.0),
      (WidgetSize.large, 500.0),
    ]) {
      for (final duration in [const Duration(minutes: 3), _hour]) {
        await tester.pumpWidget(
          playerHost(
            width: width,
            textScale: 2,
            _sized(readyController(duration: duration), size: size),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        _expectTextWhole(tester);
      }
    }
    final failed = readyController();
    failed.value = failed.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    await tester.pumpWidget(
      playerHost(width: 240, textScale: 2, player(failed)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    _expectTextWhole(tester);
  });

  testWidgets('color-only meaning: playing, ended, and failed each change the '
      'icon', (tester) async {
    final controller = readyController();
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        highContrast: StratumHighContrastMode.on,
        child: MaterialApp(
          home: Material(
            child: HitOnlyRegion(child: Center(child: player(controller))),
          ),
        ),
      ),
    );
    expect(find.byIcon(PhosphorIconsFill.play), findsOneWidget);

    await controller.play();
    await tester.pumpAndSettle();
    expect(find.byIcon(PhosphorIconsFill.pause), findsOneWidget);

    controller.value = controller.value.copyWith(
      isPlaying: false,
      isEnded: true,
    );
    await tester.pumpAndSettle();
    expect(
      find.byIcon(PhosphorIconsFill.arrowCounterClockwise),
      findsOneWidget,
    );

    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('a parent with no set width gets the drawn width, and a set '
      'width is filled', (tester) async {
    await tester.pumpWidget(
      playerHost(
        width: null,
        UnconstrainedBox(child: player(readyController())),
      ),
    );
    expect(tester.getSize(find.byType(StratumInlineAudioPlayer)).width, 280);

    await tester.pumpWidget(playerHost(width: 500, player(readyController())));
    expect(tester.getSize(find.byType(StratumInlineAudioPlayer)).width, 500);
  });

  testWidgets('each size draws its height: 64, 56, and 40', (tester) async {
    for (final (size, height) in [
      (WidgetSize.large, 64.0),
      (WidgetSize.medium, 56.0),
      (WidgetSize.small, 40.0),
    ]) {
      await tester.pumpWidget(
        playerHost(width: 600, _sized(readyController(), size: size)),
      );
      await tester.pumpAndSettle();

      final player = find.byType(StratumInlineAudioPlayer);
      expect(tester.getSize(player).height, height);
    }
  });

  testWidgets('a failed player keeps the height of its size, and the width of '
      'its step under a parent that asks', (tester) async {
    final failed = readyController();
    failed.value = failed.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    for (final (size, height) in [
      (WidgetSize.large, 64.0),
      (WidgetSize.medium, 56.0),
      (WidgetSize.small, 40.0),
    ]) {
      await tester.pumpWidget(
        playerHost(width: 600, _sized(failed, size: size)),
      );
      await tester.pumpAndSettle();
      final player = find.byType(StratumInlineAudioPlayer);
      expect(tester.getSize(player).height, height);
    }

    await tester.pumpWidget(
      playerHost(width: null, AlertDialog(content: player(failed))),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(StratumInlineAudioPlayer)).width, 280);
  });

  testWidgets('a clip of ten hours is as high as a parent is told, near the '
      'width where its times wrap', (tester) async {
    final controller = readyController(duration: const Duration(hours: 12));
    for (var width = 200.0; width <= 420; width += 4) {
      await tester.pumpWidget(playerHost(width: width, player(controller)));
      await tester.pumpAndSettle();

      final box = tester.renderObject<RenderBox>(
        find.byType(StratumInlineAudioPlayer),
      );
      expect(
        box.getMinIntrinsicHeight(width),
        box.size.height,
        reason: '$width',
      );
      expect(box.getDryLayout(box.constraints), box.size, reason: '$width');
    }
  });

  testWidgets('with no length the scrubber keeps 48 px once an hour has '
      'played', (tester) async {
    for (var width = 180.0; width <= 240; width += 4) {
      final controller = readyController(
        duration: null,
        position: const Duration(minutes: 59, seconds: 59),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(playerHost(width: width, player(controller)));
      await tester.pumpAndSettle();

      controller.value = controller.value.copyWith(
        position: const Duration(hours: 1),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: '$width');
      expect(
        tester.getSize(find.byKey(railKey)).width,
        greaterThanOrEqualTo(48),
        reason: '$width',
      );
    }
  });

  testWidgets('a clip with no length keeps one row where it fits', (
    tester,
  ) async {
    await tester.pumpWidget(
      playerHost(width: 600, player(readyController(duration: null))),
    );

    expect(tester.getSize(find.byType(StratumInlineAudioPlayer)).height, 56);
    expect(
      tester.getRect(find.text('00:00')).right,
      lessThan(tester.getRect(find.byKey(railKey)).left),
    );
  });

  testWidgets('the narrowest player of each size draws one row, whole', (
    tester,
  ) async {
    // The test font draws each character as wide as its size, so at this scale
    // a time of five characters is under 45 px.
    for (final (size, width, height) in [
      (WidgetSize.large, 238.0, 64.0),
      (WidgetSize.medium, 246.0, 56.0),
      (WidgetSize.small, 280.0, 40.0),
    ]) {
      await tester.pumpWidget(
        playerHost(
          width: width,
          textScale: 0.6,
          _sized(readyController(), size: size),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final player = find.byType(StratumInlineAudioPlayer);
      expect(tester.getSize(player).height, height);
      expect(
        tester.getSize(find.byKey(railKey)).width,
        greaterThanOrEqualTo(48),
      );
      _expectTextWhole(tester);
    }
  });

  testWidgets("a Material alert dialog draws the player at the step's width", (
    tester,
  ) async {
    await tester.pumpWidget(
      playerHost(width: null, AlertDialog(content: player(readyController()))),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(StratumInlineAudioPlayer)).width, 280);
  });

  testWidgets('the height a parent asks for is the height drawn: one line, two '
      'lines, no length, and failed', (tester) async {
    final failed = readyController();
    failed.value = failed.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    for (final controller in [
      readyController(),
      readyController(duration: _hour),
      readyController(duration: null),
      failed,
    ]) {
      for (final (width, scale) in [(600.0, 1.0), (280.0, 1.0), (238.0, 2.0)]) {
        await tester.pumpWidget(
          playerHost(width: width, textScale: scale, player(controller)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final box = tester.renderObject<RenderBox>(
          find.byType(StratumInlineAudioPlayer),
        );
        final reason = '$width $scale';
        expect(
          box.getMinIntrinsicHeight(width),
          box.size.height,
          reason: reason,
        );
        expect(box.getDryLayout(box.constraints), box.size, reason: reason);
      }
    }
  });

  testWidgets('bold text and a wider button move the times to their own line '
      'before the scrubber falls under 48 px', (tester) async {
    for (var width = 260.0; width <= 420; width += 4) {
      await tester.pumpWidget(
        playerHost(
          width: width,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(boldText: true),
              child: StratumInlineAudioPlayer(
                controller: readyController(),
                semanticLabel: 'Article audio',
                customStyle: const StratumInlineAudioPlayerCustomStyle(
                  button: StratumIconButtonCustomStyle(side: 72),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byKey(railKey)).width,
        greaterThanOrEqualTo(48),
        reason: '$width',
      );
    }
  });

  testWidgets('a custom size between two steps draws the box at that size', (
    tester,
  ) async {
    await tester.pumpWidget(
      playerHost(
        width: null,
        StratumInlineAudioPlayer(
          controller: readyController(),
          semanticLabel: 'Article audio',
          customWidth: 300,
          customHeight: 62,
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(StratumInlineAudioPlayer)),
      const Size(300, 62),
    );
    expect(tester.getSize(button('Play')), const Size(40, 40));
    expect(tester.takeException(), isNull);
  });
}
