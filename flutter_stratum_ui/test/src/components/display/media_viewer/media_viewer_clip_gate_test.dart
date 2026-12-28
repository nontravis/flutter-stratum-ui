import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, SystemMouseCursors;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/focus_ring_probe.dart';
import '../../control/media_player/video_player_host.dart' show englishTrack;
import 'media_viewer_clip_host.dart';

const Size _phone = Size(390, 844);

/// The press area over the badge of a video that nobody played.
final Finder _badgePress = find.byWidgetPredicate(
  (widget) =>
      widget is ContainerLayout &&
      (widget.semantics?.label?.startsWith('Play, ') ?? false),
);

void main() {
  /// Opens a video and a sound beside it, then runs [check] on each look a clip
  /// takes: the badge, the bar, a failure in it, and the sound's player.
  Future<void> onEachLook(
    WidgetTester tester,
    Future<void> Function(String look) check, {
    Size window = const Size(800, 844),
    double textScale = 1,
    ThemeMode mode = ThemeMode.light,
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  }) async {
    final factory = FakePlaybackFactory();
    final poster = await readyPicture(tester);
    await tester.pumpWidget(const SizedBox());
    await openClips(
      tester,
      [
        MediaViewerItem.video(
          poster,
          source: clipSource,
          caption: 'Small waves at dawn',
          captionTracks: const [englishTrack],
          initialCaptionTrack: englishTrack,
        ),
        const MediaViewerItem.file(
          MediaViewerFile.path('/files/a.mp3', name: 'a.mp3'),
          caption: 'A voice memo',
        ),
      ],
      factory: factory,
      window: window,
      textScale: textScale,
      mode: mode,
      highContrast: highContrast,
    );
    MediaPlaybackValue failed(MediaPlaybackValue value) => value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
      isPlaying: false,
    );

    await check('a video with its badge');
    await pressBadge(tester);
    final video = factory.videos.single;
    await moveOn(tester, video);
    await check('a video with its bar');
    video.value = failed(video.value);
    await settleClips(tester);
    expect(find.widgetWithText(StratumButton, 'Retry'), findsOneWidget);
    await check('a video that failed');

    await pageBy(tester, 'Next');
    await check('a sound');
    await tester.tap(iconButton('Play'));
    await settleClips(tester);
    final sound = factory.sounds.single;
    sound.value = failed(sound.value);
    await settleClips(tester);
    expect(find.widgetWithText(StratumButton, 'Retry'), findsOneWidget);
    await check('a sound that failed');
  }

  testWidgets(
    'contrast and labels, target size: every text of a clip reads, and each '
    'target is named and whole',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final target = switch (defaultTargetPlatform) {
        TargetPlatform.iOS => iOSTapTargetGuideline,
        TargetPlatform.android => androidTapTargetGuideline,
        _ => const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
      };
      for (final window in const [_phone, Size(800, 844)]) {
        await onEachLook(tester, window: window, (look) async {
          for (final guideline in [
            textContrastGuideline,
            labeledTapTargetGuideline,
            target,
          ]) {
            await expectLater(
              tester,
              meetsGuideline(guideline),
              reason: '$look, $window',
            );
          }
        });
      }
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('contrast in every theme: every text of a clip reads', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final highContrast in [
        StratumHighContrastMode.off,
        StratumHighContrastMode.on,
      ]) {
        await onEachLook(
          tester,
          mode: mode,
          highContrast: highContrast,
          (look) => expectLater(
            tester,
            meetsGuideline(textContrastGuideline),
            reason: '$look, $mode, $highContrast',
          ),
        );
      }
    }
    semantics.dispose();
  });

  testWidgets('text scale: at twice the text size on a phone the bar of a clip '
      'stands whole between the bands', (tester) async {
    await onEachLook(tester, window: _phone, textScale: 2, (look) async {
      expect(tester.takeException(), isNull, reason: look);
      final bar = find.byType(VideoPlayerControls);
      if (bar.evaluate().isEmpty) return;
      final rect = tester.getRect(bar);
      expect(
        rect.top,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(MediaViewerTopBar)).bottom,
        ),
        reason: look,
      );
      expect(
        rect.bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(MediaViewerCaption)).top),
        reason: look,
      );
    });
  });

  testWidgets('keyboard and focus: the badge of a clip shows a focused look', (
    tester,
  ) async {
    await openClips(tester, [
      MediaViewerItem.video(await readyPicture(tester), source: clipSource),
    ], factory: FakePlaybackFactory());
    expect(focusRingAlpha(tester, _badgePress), 0);

    for (var i = 0; i < 6 && focusRingAlpha(tester, _badgePress) == 0; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(focusRingAlpha(tester, _badgePress), greaterThan(0));
  });

  testWidgets(
    'mouse cursor: the badge and the controls of a clip show the tap cursor, '
    'and the clip keeps the arrow',
    (tester) async {
      final factory = FakePlaybackFactory();
      await openClips(tester, [
        MediaViewerItem.video(await readyPicture(tester), source: clipSource),
      ], factory: factory);
      expect(
        await cursorAt(tester, tester.getCenter(_badgePress)),
        enabledTapCursor,
      );

      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
      for (final target in [
        for (final name in ['Pause', 'Mute', 'Settings', 'Full screen'])
          iconButton(name),
        find.byType(MediaScrubber),
      ]) {
        expect(
          await cursorAt(tester, tester.getCenter(target)),
          enabledTapCursor,
          reason: '$target',
        );
        await settleClips(tester);
      }
      expect(
        await cursorAt(tester, const Offset(400, 250)),
        SystemMouseCursors.basic,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
