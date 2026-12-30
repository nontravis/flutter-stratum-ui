import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/rendered_pixels.dart';
import '../../display/media/fake_picture.dart';
import 'media_player_host.dart';
import 'video_player_host.dart';

const Key _boundary = Key('paint boundary');

/// A white poster, decoded.
Future<ui.Image> _white(WidgetTester tester) async =>
    (await tester.runAsync(() {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawRect(
        const Rect.fromLTWH(0, 0, 16, 12),
        Paint()..color = Colors.white,
      );
      return recorder.endRecording().toImage(16, 12);
    }))!;

/// The color of the pixel at [at], counted from the boundary's corner.
Color _pixel(RenderedPixels pixels, Offset at) {
  final i = (at.dy.floor() * pixels.width + at.dx.floor()) * 4;
  final rgba = pixels.rgba;
  return Color.fromARGB(255, rgba[i], rgba[i + 1], rgba[i + 2]);
}

double _contrast(Color first, Color second) {
  final a = first.computeLuminance() + 0.05;
  final b = second.computeLuminance() + 0.05;
  return a > b ? a / b : b / a;
}

void main() {
  testWidgets('with no controls the badge glyph stands at 3:1 over a white '
      'poster, and a playing clip is clear', (tester) async {
    final controller = idleVideo();
    await tester.pumpWidget(
      playerHost(
        RepaintBoundary(
          key: _boundary,
          child: video(
            controller,
            style: StratumVideoPlayerStyle.noControl,
            poster: ReadyPicture(await _white(tester)),
            size: WidgetSize.large,
          ),
        ),
        width: 480,
      ),
    );
    await tester.pumpAndSettle();
    final origin = tester.getTopLeft(find.byKey(_boundary));
    final badge = find.descendant(
      of: find.byType(VideoPlayBadge),
      matching: find.byType(Icon),
    );
    final glyph = tester.widget<Icon>(badge).color!;
    // Inside the badge, left of its glyph.
    final ground = tester.getRect(badge).centerLeft - const Offset(5, 0);

    final paused = await pixelsOf(tester, find.byKey(_boundary));

    expect(
      _contrast(glyph, _pixel(paused, ground - origin)),
      greaterThanOrEqualTo(3),
    );
    // The poster itself lies under the same shade, far from the badge.
    expect(_pixel(paused, const Offset(40, 40)).r, closeTo(0.7, 0.02));

    await controller.play();
    await controller.pause();
    await tester.pumpAndSettle();
    await controller.play();
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(VideoPlayBadge),
        matching: find.byType(ColoredBox),
      ),
      findsNothing,
    );
  });

  testWidgets('the faded ground darkens without a light line at a fraction of '
      'a pixel', (tester) async {
    final poster = ReadyPicture(await _white(tester));
    for (final offset in [0.0, 0.25, 0.5, 0.75]) {
      await tester.pumpWidget(
        playerHost(
          RepaintBoundary(
            key: _boundary,
            child: Padding(
              padding: EdgeInsets.only(top: offset),
              child: video(readyVideo(), size: WidgetSize.large),
            ),
          ),
          width: 480,
        ),
      );
      await tester.pumpWidget(
        playerHost(
          RepaintBoundary(
            key: _boundary,
            child: Padding(
              padding: EdgeInsets.only(top: offset),
              child: video(
                readyVideo(),
                poster: poster,
                size: WidgetSize.large,
              ),
            ),
          ),
          width: 480,
        ),
      );
      await tester.pumpAndSettle();
      final origin = tester.getTopLeft(find.byKey(_boundary));
      final track = tester.getRect(find.byType(MediaScrubber)).shift(-origin);
      final pixels = await pixelsOf(tester, find.byKey(_boundary));

      // Beside every part, from above the bar to above its round corner.
      var last = 1.0;
      for (var y = track.top - 50; y < track.bottom + 30; y++) {
        final value = _pixel(pixels, Offset(4, y)).r;
        expect(
          value,
          lessThanOrEqualTo(last + 0.004),
          reason: 'row $y at $offset',
        );
        last = value;
      }
    }
  });
}
