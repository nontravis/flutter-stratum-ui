import 'dart:io' show File;

import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/floated_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/late_font_face.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';

/// What stands around a player, and counts how often it is painted.
class _Neighbor extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_Neighbor oldDelegate) => false;
}

/// The paints of a neighbor of [around] over 50 frames that each bring a new
/// position within one second.
Future<int> _paintsBesidePlayback(
  WidgetTester tester,
  Widget Function(FakePlaybackController controller, Widget neighbor) around, {
  VoidCallback? afterFirstFrame,
  double width = 480,
}) async {
  final painter = _Neighbor();
  final controller = readyController(
    position: const Duration(milliseconds: 1010),
  );
  controller.value = controller.value.copyWith(isPlaying: true);
  await tester.pumpWidget(
    playerHost(
      SizedBox(
        height: 500,
        child: around(controller, CustomPaint(painter: painter)),
      ),
      width: width,
    ),
  );
  afterFirstFrame?.call();
  await tester.pump(const Duration(seconds: 1));
  painter.paints = 0;
  for (var frame = 1; frame <= 50; frame++) {
    controller.value = controller.value.copyWith(
      position: Duration(milliseconds: 1010 + 16 * frame),
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pumpWidget(const SizedBox());
  return painter.paints;
}

void main() {
  group('a playing clip paints nothing around its player', () {
    testWidgets('a floated bar over a page', (tester) async {
      final paints = await _paintsBesidePlayback(
        tester,
        (controller, neighbor) => Stack(
          children: [
            Positioned.fill(child: neighbor),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: floated(controller),
            ),
          ],
        ),
      );

      expect(paints, 0);
    });

    testWidgets('an inline player in a scrolled article', (tester) async {
      final paints = await _paintsBesidePlayback(
        tester,
        (controller, neighbor) => SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(width: 400, height: 300, child: neighbor),
              player(controller),
              const Text('More of the article'),
            ],
          ),
        ),
      );

      expect(paints, 0);
    });
  });

  testWidgets('a parent too short for the player reports its overflow, and a '
      'playing clip still paints nothing around it', (tester) async {
    Object? reported;
    // Narrow, so the player stacks two lines, which can overflow.
    final paints = await _paintsBesidePlayback(tester, width: 200, (
      controller,
      neighbor,
    ) {
      return Stack(
        children: [
          Positioned.fill(child: neighbor),
          SizedBox(height: 24, child: player(controller)),
        ],
      );
    }, afterFirstFrame: () => reported = tester.takeException());

    expect('$reported', contains('overflowed'));
    expect(paints, 0);
  });

  // A box laid out at a measured height clips what that height misses.
  group('the box of a player keeps to what it holds', () {
    const ready = MediaPlaybackValue(
      phase: MediaPlaybackPhase.ready,
      duration: Duration(seconds: 100),
    );
    const failed = MediaPlaybackValue(
      phase: MediaPlaybackPhase.failed,
      failure: MediaPlaybackFailure(canRetry: true),
    );
    const live = MediaPlaybackValue(
      phase: MediaPlaybackPhase.ready,
      isLive: true,
    );

    void expectHeld(WidgetTester tester, Type type) {
      expect(tester.takeException(), isNull);
      final box = tester.getRect(find.byType(type));
      for (final element
          in find
              .descendant(
                of: find.byType(type),
                matching: find.byType(RichText),
              )
              .evaluate()) {
        final text = tester.getRect(find.byWidget(element.widget));
        expect(box.expandToInclude(text), box);
      }
    }

    for (final (name, value) in [
      ('ready', ready),
      ('failed', failed),
      ('live', live),
    ]) {
      testWidgets('through $name at each size, width, and text scale', (
        tester,
      ) async {
        await wideScreen(tester);
        final controller = readyController()..value = value;
        for (final scale in [1.0, 2.0, 3.0]) {
          for (final width in [280.0, 390.0, 1000.0]) {
            for (final size in [
              WidgetSize.small,
              WidgetSize.medium,
              WidgetSize.large,
            ]) {
              await tester.pumpWidget(
                playerHost(
                  StratumInlineAudioPlayer(
                    controller: controller,
                    semanticLabel: 'Article audio',
                    size: size,
                  ),
                  width: width,
                  textScale: scale,
                ),
              );
              expectHeld(tester, StratumInlineAudioPlayer);
            }
            await tester.pumpWidget(
              playerHost(floated(controller), width: width, textScale: scale),
            );
            expectHeld(tester, StratumFloatedAudioPlayer);
          }
        }
      });
    }

    testWidgets('as a title, a failure, and a live stream come', (
      tester,
    ) async {
      final controller = readyController()..value = ready;
      Future<double> heightWith(String? track) async {
        await tester.pumpWidget(
          playerHost(
            floated(
              controller,
              track: track,
              artist: null,
              onBack: null,
              onNext: null,
            ),
          ),
        );
        await tester.pump();
        expectHeld(tester, StratumFloatedAudioPlayer);
        return tester.getSize(floatedPlayer).height;
      }

      final bare = await heightWith(null);
      final titled = await heightWith('The story behind Inter');
      expect(titled, greaterThanOrEqualTo(bare));
      for (final value in [failed, live, ready]) {
        controller.value = value;
        await tester.pump();
        expectHeld(tester, StratumFloatedAudioPlayer);
      }
    });

    testWidgets('while its size changes', (tester) async {
      final controller = readyController()..value = ready;
      for (final size in [WidgetSize.large, WidgetSize.small]) {
        await tester.pumpWidget(
          playerHost(
            StratumInlineAudioPlayer(
              controller: controller,
              semanticLabel: 'Article audio',
              size: size,
            ),
            width: 280,
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expectHeld(tester, StratumInlineAudioPlayer);
    });

    // Each takes a family of its own, as the engine keeps a loaded font.
    for (final (name, face, type, build, value, width) in [
      (
        'floated',
        'LateFloatedFace',
        StratumFloatedAudioPlayer,
        floated,
        failed,
        320.0,
      ),
      (
        'inline',
        'LateInlineFace',
        StratumInlineAudioPlayer,
        player,
        ready,
        300.0,
      ),
    ]) {
      testWidgets('when the font of the $name player arrives late', (
        tester,
      ) async {
        fakeGoogleFaces();
        registerBothFaces(face);
        final controller = readyController()..value = value;
        final theme = centeredGoogleTheme(face);
        Widget host() =>
            playerHost(build(controller), theme: theme, width: width);
        final box = find.byType(type);
        await tester.pumpWidget(host());
        final before = tester.getSize(box).height;

        // Loaded behind the theme's back, as a fallback font is.
        final bytes = File('test/fixtures/fonts/Inter-Regular.ttf')
            .readAsBytesSync();
        await tester.runAsync(() async {
          for (final family in ['$face patched', '$face plain']) {
            await (FontLoader(
              family,
            )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
          }
        });
        // What the engine sends once a font has loaded.
        await PaintingBinding.instance.handleSystemMessage(<String, dynamic>{
          'type': 'fontsChange',
        });
        await tester.pumpAndSettle();
        final after = tester.getSize(box).height;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(host());

        expect(after, tester.getSize(box).height);
        expect(after, lessThan(before));
      });
    }
  });
}
