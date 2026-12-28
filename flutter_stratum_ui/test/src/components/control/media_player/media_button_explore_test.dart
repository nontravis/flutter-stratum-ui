import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_parts.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/explore_probe.dart';
import '../../common/fakes/late_font_face.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

const _platforms = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
  TargetPlatform.macOS,
});

double _target() => switch (defaultTargetPlatform) {
  TargetPlatform.iOS => 44,
  TargetPlatform.android => 48,
  _ => 24,
};

/// Expects each button of the screen to be a node of the platform's size, and
/// a finger to meet it over the whole of that node. Where the nodes of two
/// buttons lie over each other, the finger meets one of the two.
void _expectWholeButtons(
  WidgetTester tester,
  String reason, {
  required int count,
}) {
  final buttons = buttonNodesOf(tester);
  // A scrubber's node may lie over a button's, as two buttons' do.
  final sliders = [
    for (final element in find.byType(SliderHandleNode).evaluate())
      tester.getSemantics(find.byElementPredicate((e) => e == element)),
  ];
  expect(buttons, hasLength(count), reason: reason);
  for (final button in buttons) {
    final rect = screenRectOf(tester, button);
    final at = '$reason: ${button.label}';
    expect(rect.width, greaterThanOrEqualTo(_target() - 0.01), reason: at);
    expect(rect.height, greaterThanOrEqualTo(_target() - 0.01), reason: at);
    expectFingerMeets(
      tester,
      button,
      neighbours: [...buttons, ...sliders],
      reason: reason,
    );
  }
}

void main() {
  for (final style in [
    StratumVideoPlayerStyle.faded,
    StratumVideoPlayerStyle.float,
  ]) {
    for (final (size, width) in const [
      (WidgetSize.large, 480.0),
      (WidgetSize.small, 280.0),
    ]) {
      testWidgets('${style.name} ${size.name}: a finger meets each button of '
          'the bar whole, on the page and in full screen', (tester) async {
        final semantics = tester.ensureSemantics();
        // A phone window, where the design's type sizes apply.
        tester.view
          ..physicalSize = const Size(520, 844)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        // The design's font, whose digits leave every button its room.
        await registerRealFace(tester, 'Inter');
        final controller = readyVideo();
        await tester.pumpWidget(
          fullScreenApp(
            video(controller, style: style, size: size),
            width: width,
            // The design's weight, which the default theme leaves out.
            themes: mediumThemes,
          ),
        );
        await tester.pumpAndSettle();
        // Every button: the drawn widths are the design's.
        _expectWholeButtons(tester, 'page', count: 4);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
        await tester.pumpAndSettle();
        expect(exitButton, findsOneWidget);
        _expectWholeButtons(tester, 'full screen', count: 4);

        controller.value = controller.value.copyWith(
          phase: MediaPlaybackPhase.failed,
          failure: const MediaPlaybackFailure(canRetry: true),
        );
        await tester.pumpAndSettle();
        _expectWholeButtons(tester, 'full screen failed', count: 2);
        semantics.dispose();
      }, variant: _platforms);
    }
  }

  for (final style in [
    StratumVideoPlayerStyle.faded,
    StratumVideoPlayerStyle.float,
  ]) {
    testWidgets('${style.name}: a finger meets each button of a live stream '
        'whole, on the page and in full screen', (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..physicalSize = const Size(520, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await registerRealFace(tester, 'Inter');
      final controller = readyVideo()
        ..value = const MediaPlaybackValue(
          phase: MediaPlaybackPhase.ready,
          isLive: true,
        );
      await tester.pumpWidget(
        fullScreenApp(
          video(controller, style: style, size: WidgetSize.small),
          width: 280,
          themes: mediumThemes,
        ),
      );
      await tester.pumpAndSettle();
      // With no speed and no caption there is no settings button.
      _expectWholeButtons(tester, 'page', count: 3);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();
      _expectWholeButtons(tester, 'full screen', count: 3);
      semantics.dispose();
    }, variant: _platforms);
  }

  for (final size in [WidgetSize.large, WidgetSize.small]) {
    testWidgets('inline ${size.name}: a finger meets play and mute whole', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final style in StratumFieldStyle.values) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          playerHost(
            StratumInlineAudioPlayer(
              controller: readyController(),
              semanticLabel: 'Article audio',
              size: size,
              style: style,
            ),
          ),
        );
        await tester.pumpAndSettle();
        _expectWholeButtons(tester, style.name, count: 2);
      }
      semantics.dispose();
    }, variant: _platforms);
  }

  for (final (name, platform, width, count) in [
    ('desktop', desktop, 1366.0, 5),
    ('mobile', mobile, 320.0, 4),
  ]) {
    testWidgets('floated $name: a finger meets each button whole', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await wideScreen(tester);
      await tester.pumpWidget(
        playerHost(
          width: width,
          floated(
            readyController(),
            platform: platform,
            onClose: noop,
            customWidth: width,
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectWholeButtons(tester, name, count: count);
      semantics.dispose();
    }, variant: _platforms);
  }
}
