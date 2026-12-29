import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/inter_theme.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

const _duration = Duration(seconds: 100);
final _states = <String, MediaPlaybackValue>{
  'playing': const MediaPlaybackValue(
    phase: MediaPlaybackPhase.ready,
    duration: _duration,
    isPlaying: true,
  ),
  'loading': const MediaPlaybackValue(phase: MediaPlaybackPhase.loading),
  'failed': const MediaPlaybackValue(
    phase: MediaPlaybackPhase.failed,
    failure: MediaPlaybackFailure(canRetry: true),
  ),
  'live': const MediaPlaybackValue(
    phase: MediaPlaybackPhase.ready,
    isLive: true,
  ),
  'ended': const MediaPlaybackValue(
    phase: MediaPlaybackPhase.ready,
    duration: _duration,
    position: _duration,
    isEnded: true,
  ),
};

const _title = 'The story behind Inter Changelog';

/// The order a player is read in, after its own name. A live stream has no
/// scrubber to read and no speed to set.
List<String> _expected(String player, String state) => [
  for (final part in _expectedOfClip(player, state))
    if (state != 'live' || (part != 'Playback position' && part != 'Settings'))
      part,
];

List<String> _expectedOfClip(String player, String state) {
  final isAndroid = defaultTargetPlatform == TargetPlatform.android;
  final failed = state.startsWith('failed');
  final play = switch (state) {
    'playing' => 'Pause',
    'ended' => 'Replay',
    _ => 'Play',
  };
  // Android reads the load and a failure from the live region, which comes
  // first in each direction.
  final load = [if (isAndroid && state == 'loading') 'Loading'];
  if (player.startsWith('inline')) {
    return failed
        ? ['Audio unavailable', 'Retry']
        : [...load, play, 'Playback position', 'Mute'];
  }
  if (player.startsWith('floated')) {
    final mobile = player.contains('mobile');
    final narrow = mobile || player.contains('narrow');
    final controls = narrow
        ? ['Close', 'Playback position']
        : ['Playback position', 'Mute', 'Volume', 'Close'];
    final skips = mobile
        ? ['Previous', 'Next', if (!failed) play]
        : ['Previous', if (!failed) play, 'Next'];
    if (!failed) return [...load, _title, ...skips, ...controls];
    final line = [if (!isAndroid) 'Audio unavailable', 'Retry'];
    return [
      if (isAndroid) 'Audio unavailable',
      _title,
      'Previous',
      if (mobile) 'Next',
      ...line,
      if (!mobile) 'Next',
      'Close',
    ];
  }
  final isFull = player.startsWith('full');
  final float = player.contains('float');
  final small = player.contains('small');
  final last = isFull ? 'Exit full screen' : 'Full screen';
  if (failed) return ['Video unavailable', 'Retry', if (isFull) last];
  // The floating bar of a small page player has no room for Mute beside the
  // times of a clip with a length and the settings button.
  final hasMute =
      !float || !small || isFull || state == 'loading' || state == 'live';
  final buttons = [if (hasMute) 'Mute', 'Settings'];
  if (!float) {
    return [...load, 'Playback position', play, ...buttons, last];
  }
  // Off Android, full screen reads the scrubber of a floating bar late.
  return isFull && !isAndroid && (!small || _isDesktop)
      ? [...load, play, ...buttons, 'Playback position', last]
      : [...load, play, 'Playback position', ...buttons, last];
}

bool get _isDesktop => defaultTargetPlatform == TargetPlatform.macOS;

List<String> _read(WidgetTester tester, String player) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal(
    startNode: find.semantics.byLabel(player),
  ))
    if (node.getSemanticsData() case final data
        when '${data.label}${data.value}'.isNotEmpty)
      (data.label.isEmpty ? data.value : data.label).replaceAll('\n', ' '),
].skip(1).toList();

void main() {
  testWidgets(
    'each player reads its parts in one order in each state, the '
    'message of a failure before Retry',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await wideScreen(tester);
      await registerInter(tester);
      final theme = inInter(fakeTheme);
      final themes = inInterSet(defaultThemeSet);
      for (final direction in TextDirection.values) {
        for (final MapEntry(key: state, :value) in _states.entries) {
          Future<void> walk(
            String name,
            String player,
            Widget Function() build, {
            double width = 320,
            double textScale = 1,
          }) async {
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(build());
            await tester.pump(const Duration(seconds: 1));
            expect(
              _read(tester, player),
              _expected(name, state),
              reason: '$name ${direction.name} $state',
            );
          }

          for (final style in StratumFieldStyle.values) {
            for (final size in [WidgetSize.large, WidgetSize.small]) {
              await walk(
                'inline ${style.name} ${size.name}',
                'Article audio',
                () {
                  return playerHost(
                    theme: theme,
                    textDirection: direction,
                    StratumInlineAudioPlayer(
                      controller: readyController()..value = value,
                      semanticLabel: 'Article audio',
                      size: size,
                      style: style,
                    ),
                  );
                },
              );
            }
          }
          for (final style in [
            StratumVideoPlayerStyle.faded,
            StratumVideoPlayerStyle.float,
          ]) {
            for (final (size, width) in [
              (WidgetSize.large, 480.0),
              (WidgetSize.small, 280.0),
            ]) {
              await walk('video ${style.name} ${size.name}', 'Lesson 1', () {
                return playerHost(
                  theme: theme,
                  width: width,
                  textDirection: direction,
                  video(readyVideo()..value = value, style: style, size: size),
                );
              });
            }
          }
          for (final (name, platform, width) in [
            ('floated desktop', desktop, 1366.0),
            ('floated desktop narrow', desktop, 320.0),
            ('floated mobile', mobile, 320.0),
          ]) {
            await walk(name, 'Podcast player', () {
              return playerHost(
                theme: theme,
                width: width,
                textDirection: direction,
                floated(
                  readyController()..value = value,
                  platform: platform,
                  onClose: noop,
                  customWidth: width,
                ),
              );
            });
          }
        }
      }
      for (final style in [
        StratumVideoPlayerStyle.faded,
        StratumVideoPlayerStyle.float,
      ]) {
        for (final (size, width) in [
          (WidgetSize.large, 480.0),
          (WidgetSize.small, 280.0),
        ]) {
          for (final state in ['playing', 'failed']) {
            await tester.pumpWidget(const SizedBox());
            final controller = readyVideo();
            await tester.pumpWidget(
              fullScreenApp(
                themes: themes,
                video(controller, style: style, size: size),
                width: width,
              ),
            );
            await tester.pumpAndSettle();
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
            await tester.pumpAndSettle();
            controller.value = _states[state]!;
            await tester.pump(const Duration(seconds: 1));
            final name = 'full ${style.name} ${size.name}';
            expect(
              _read(tester, 'Lesson 1'),
              _expected(name, state),
              reason: '$name $state',
            );
          }
        }
      }
      // Enlarged text puts Retry under the message, its target reaching up.
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          playerHost(
            theme: theme,
            width: 240,
            textScale: 2,
            textDirection: direction,
            StratumInlineAudioPlayer(
              controller: readyController()..value = _states['failed']!,
              semanticLabel: 'Article audio',
              size: WidgetSize.small,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(_read(tester, 'Article audio'), [
          'Audio unavailable',
          'Retry',
        ], reason: 'enlarged ${direction.name}');
      }
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );
}
