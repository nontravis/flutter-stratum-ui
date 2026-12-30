import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_cue.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_caption_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_picture.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_player_host.dart';

const _rest = Duration(seconds: 3);
const List<MediaCaptionTrack> _tracks = [englishTrack, thaiTrack];

/// A clip with [englishTrack] on.
FakeVideoPlaybackController _captioned({bool isPlaying = false}) {
  final controller = readyVideo()..setCaption(englishTrack);
  // Played once, as a caption shows only after the clip was asked to play.
  controller.value = controller.value.copyWith(isPlaying: true);
  controller.value = controller.value.copyWith(isPlaying: isPlaying);
  return controller;
}

Future<void> _pump(
  WidgetTester tester,
  FakeVideoPlaybackController controller, {
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  List<MediaCaptionTrack>? tracks,
  double textScale = 1,
  StratumVideoPlayerCustomStyle? customStyle,
  Locale? locale,
}) => tester.pumpWidget(
  playerHost(
    Builder(
      builder: (context) {
        final player = video(
          controller,
          style: style,
          size: WidgetSize.large,
          captionTracks: tracks ?? _tracks,
          customStyle: customStyle,
        );
        return locale == null
            ? player
            : Localizations.override(
                context: context,
                locale: locale,
                child: player,
              );
      },
    ),
    width: 480,
    textScale: textScale,
  ),
);

Future<void> _at(
  WidgetTester tester,
  FakeVideoPlaybackController controller,
  int seconds,
) async {
  controller.value = controller.value.copyWith(
    position: Duration(seconds: seconds),
  );
  await tester.pump();
}

Rect _text(WidgetTester tester, String text) => tester.getRect(find.text(text));

Rect _bar(WidgetTester tester) =>
    tester.getRect(find.byType(VideoPlayerControls));

Rect _picture(WidgetTester tester) =>
    tester.getRect(find.byType(VideoPlayerPicture));

const Key _boundary = Key('paint boundary');

MediaCaptionTrack _trackOf(String text) => MediaCaptionTrack(
  label: 'Probe',
  language: const Locale('en'),
  cues: [
    MediaCaptionCue(
      start: Duration.zero,
      end: const Duration(seconds: 90),
      text: text,
    ),
  ],
);

/// Puts the focus on the play button.
Future<void> _focusPlay(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}

void main() {
  setUp(FocusVisibility.resetForTesting);

  testWidgets(
    'the text at the position shows above the controls and moves down as they '
    'hide',
    (tester) async {
      for (final style in [
        StratumVideoPlayerStyle.faded,
        StratumVideoPlayerStyle.float,
      ]) {
        final controller = _captioned(isPlaying: true);
        await _pump(tester, controller, style: style);
        await tester.pumpAndSettle();

        final shown = _text(tester, 'Hello');
        expect(shown.bottom, lessThanOrEqualTo(_bar(tester).top));
        final bar = _bar(tester);

        await tester.pump(_rest);
        await tester.pumpAndSettle();

        final hidden = _text(tester, 'Hello');
        expect(hidden.top - shown.top, moreOrLessEquals(bar.height));
      }
    },
  );

  testWidgets('the caption’s move runs, and is at once with reduced motion', (
    tester,
  ) async {
    Widget app({required bool isReduced}) => playerHost(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: isReduced),
          child: video(
            _captioned(isPlaying: true),
            captionTracks: _tracks,
            size: WidgetSize.large,
          ),
        ),
      ),
      width: 480,
    );
    for (final isReduced in [false, true]) {
      await tester.pumpWidget(app(isReduced: isReduced));
      await tester.pumpAndSettle();
      final shown = _text(tester, 'Hello').top;
      final height = _bar(tester).height;

      await tester.pump(_rest);
      await tester.pump(const Duration(milliseconds: 20));
      final moved = _text(tester, 'Hello').top - shown;

      expect(
        moved,
        isReduced ? moreOrLessEquals(height) : lessThan(height),
        reason: 'reduced: $isReduced',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('between two cues nothing shows', (tester) async {
    final controller = _captioned();
    await _pump(tester, controller);
    expect(find.text('Hello'), findsOneWidget);

    await _at(tester, controller, 15);

    expect(find.text('Hello'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(VideoCaptionText),
        matching: find.byType(Text),
      ),
      findsNothing,
    );
  });

  testWidgets('text scale: the caption grows', (tester) async {
    await _pump(tester, _captioned());
    final small = _text(tester, 'Hello').width;

    await _pump(tester, _captioned(), textScale: 2);

    expect(
      _text(tester, 'Hello').width,
      moreOrLessEquals(small * 2, epsilon: 1),
    );
  });

  testWidgets('a large caption starts inside the picture', (tester) async {
    final controller = _captioned();
    await _pump(tester, controller, textScale: 6);
    await _at(tester, controller, 25);

    expect(
      _text(tester, 'One line\nand a much longer second line').top,
      greaterThanOrEqualTo(_picture(tester).top),
    );
  });

  testWidgets('two lines stay centered', (tester) async {
    final controller = _captioned();
    await _pump(tester, controller);
    await _at(tester, controller, 25);

    const text = 'One line\nand a much longer second line';
    expect(tester.widget<Text>(find.text(text)).textAlign, TextAlign.center);
    expect(
      _text(tester, text).center.dx,
      moreOrLessEquals(_picture(tester).center.dx),
    );
  });

  testWidgets('the caption looks as the doc gives it', (tester) async {
    await _pump(tester, _captioned());

    final style = tester.widget<Text>(find.text('Hello')).style!;
    final body = StratumTextStyle.body.s14.build(
      tester.element(find.text('Hello')),
    );
    expect(style.fontSize, body.fontSize);
    expect(style.color, fakeTheme.color.text.defaults.primaryOnColor);
    expect(_fill(tester), fakeTheme.transparent.black.p80);
  });

  testWidgets('the app’s own caption look takes over', (tester) async {
    await _pump(
      tester,
      _captioned(),
      customStyle: const StratumVideoPlayerCustomStyle(
        captionBackground: Color(0xFF102030),
        captionStyle: TextStyle(fontSize: 20),
      ),
    );

    final style = tester.widget<Text>(find.text('Hello')).style!;
    expect(style.fontSize, 20);
    expect(style.color, fakeTheme.color.text.defaults.primaryOnColor);
    expect(_fill(tester), const Color(0xFF102030));
  });

  testWidgets('a large caption is whole, and the controls stay over it', (
    tester,
  ) async {
    const line = 'A caption line of thirty seven letter';
    const green = Color(0xFF00FF00);
    for (final (width, ratio) in [
      (280.0, StratumMediaRatio.r4x3),
      (360.0, StratumMediaRatio.r16x9),
    ]) {
      for (final style in [
        StratumVideoPlayerStyle.faded,
        StratumVideoPlayerStyle.float,
      ]) {
        for (final text in [line, '$line\n$line']) {
          for (final isPlaying in [false, true]) {
            final controller = _captioned(isPlaying: isPlaying)
              ..setCaption(_trackOf(text));
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              playerHost(
                RepaintBoundary(
                  key: _boundary,
                  child: video(
                    controller,
                    style: style,
                    ratio: ratio,
                    size: WidgetSize.small,
                    captionTracks: _tracks,
                    customStyle: const StratumVideoPlayerCustomStyle(
                      captionBackground: green,
                      captionStyle: TextStyle(color: green),
                    ),
                  ),
                ),
                width: width,
                textScale: 2,
              ),
            );
            await tester.pumpAndSettle();
            if (isPlaying) {
              await tester.pump(_rest);
              await tester.pumpAndSettle();
            }
            final why = '$width $style playing: $isPlaying $text';
            final picture = _picture(tester);
            final box = _text(tester, text);
            expect(picture.expandToInclude(box), picture, reason: why);

            final origin = tester.getTopLeft(find.byKey(_boundary));
            final pixels = await pixelsOf(tester, find.byKey(_boundary));
            Color at(Offset point) {
              final offset = point - origin;
              final i =
                  (offset.dy.floor() * pixels.width + offset.dx.floor()) * 4;
              return Color.fromARGB(
                255,
                pixels.rgba[i],
                pixels.rgba[i + 1],
                pixels.rgba[i + 2],
              );
            }

            if (isPlaying) {
              // The bar is gone, and the caption stays.
              expect(
                at(box.centerLeft + const Offset(1, 0)),
                green,
                reason: why,
              );
            } else {
              // Under the bar's shade, the green caption is darkened.
              expect(
                at(tester.getCenter(button('Play'))).g,
                lessThan(0.5),
                reason: 'play: $why',
              );
              final rail = tester.getRect(find.byKey(railKey));
              expect(
                at(Offset(rail.left + rail.width * 3 / 4, rail.center.dy)).r,
                greaterThan(0.3),
                reason: 'scrubber: $why',
              );
            }
          }
        }
      }
    }
  });

  testWidgets('no caption before the clip was asked to play', (tester) async {
    final controller = readyVideo(wasPlayed: false)..setCaption(englishTrack);
    await _pump(tester, controller);
    expect(find.text('Hello'), findsNothing);

    await controller.play();
    await controller.pause();
    await tester.pump();

    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('no caption after the end, also at a place of zero', (
    tester,
  ) async {
    final controller = _captioned();
    await _pump(tester, controller);

    controller.value = controller.value.copyWith(
      isEnded: true,
      position: Duration.zero,
    );
    await tester.pump();
    expect(find.text('Hello'), findsNothing);

    await controller.seek(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('a cue with no text draws no box', (tester) async {
    final controller = _captioned()..setCaption(_trackOf(''));
    await _pump(tester, controller);

    expect(
      find.descendant(
        of: find.byType(VideoCaptionText),
        matching: find.byType(ContainerLayout),
      ),
      findsNothing,
    );
  });

  testWidgets('C brings back the track that was on last', (tester) async {
    final controller = readyVideo();
    await _pump(tester, controller);
    await _focusPlay(tester);
    controller.setCaption(thaiTrack);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    expect(controller.value.captionTrack, isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);

    expect(controller.value.captionTrack, thaiTrack);
  });

  testWidgets('C passes over a remembered track the list no longer holds', (
    tester,
  ) async {
    final controller = readyVideo();
    await _pump(tester, controller);
    await _focusPlay(tester);
    controller.setCaption(thaiTrack);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);

    await _pump(tester, controller, tracks: [englishTrack]);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);

    expect(controller.value.captionTrack, englishTrack);
  });

  testWidgets('a held C turns the captions once', (tester) async {
    final controller = readyVideo();
    await _pump(tester, controller);
    await _focusPlay(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyC);

    expect(controller.value.captionTrack, englishTrack);
  });

  testWidgets('the caption reads the dark theme and stands off the edge', (
    tester,
  ) async {
    await _pump(tester, _captioned(), style: StratumVideoPlayerStyle.noControl);

    expect(
      tester.widget<VideoCaptionText>(find.byType(VideoCaptionText)).themeMode,
      ThemeMode.dark,
    );
    final box = tester.getRect(
      find
          .ancestor(
            of: find.text('Hello'),
            matching: find.byType(ContainerLayout),
          )
          .first,
    );
    expect(
      _picture(tester).bottom - box.bottom,
      moreOrLessEquals(
        StratumTheme.of(tester.element(find.byType(VideoCaptionText)))
            .space
            .xs2,
      ),
    );
  });

  testWidgets('with no controls it sits at the bottom', (tester) async {
    await _pump(tester, _captioned(), style: StratumVideoPlayerStyle.noControl);

    final picture = _picture(tester);
    final text = _text(tester, 'Hello');
    expect(text.bottom, greaterThan(picture.bottom - 24));
    expect(text.bottom, lessThanOrEqualTo(picture.bottom));
  });

  testWidgets('a failed clip shows no caption', (tester) async {
    final controller = _captioned();
    await _pump(tester, controller);

    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsNothing);
  });

  testWidgets('a track the app never listed still shows', (tester) async {
    await _pump(tester, _captioned(), tracks: const []);

    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('a caption takes no pointer', (tester) async {
    final controller = _captioned();
    await _pump(tester, controller);

    await tester.tapAt(
      _text(tester, 'Hello').center,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(controller.commands, contains('play'));
  });

  testWidgets(
    'C turns on the app language’s track, else the first, else does nothing '
    'with no track',
    (tester) async {
      for (final (locale, expected) in [
        (const Locale('th', 'TH'), thaiTrack),
        (const Locale('fr'), englishTrack),
      ]) {
        final controller = readyVideo();
        await _pump(tester, controller, locale: locale);
        await _focusPlay(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyC);

        expect(controller.value.captionTrack, expected, reason: '$locale');
        await tester.pumpWidget(const SizedBox());
      }

      final controller = readyVideo();
      await _pump(tester, controller, tracks: const []);
      await _focusPlay(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);

      expect(controller.value.captionTrack, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('C again turns it off, in every style', (tester) async {
    for (final style in StratumVideoPlayerStyle.values) {
      final controller = readyVideo();
      await _pump(tester, controller, style: style);
      await _focusPlay(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      expect(controller.value.captionTrack, englishTrack, reason: '$style');

      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      expect(controller.value.captionTrack, isNull, reason: '$style');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a text field elsewhere keeps C', (tester) async {
    final controller = readyVideo();
    final field = TextEditingController();
    addTearDown(field.dispose);
    await tester.pumpWidget(
      playerHost(
        Column(
          children: [
            TextField(controller: field),
            video(controller, captionTracks: _tracks),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyC, character: 'c');
    await tester.pump();

    expect(controller.value.captionTrack, isNull);
  });

  testWidgets('a caption is no live region', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _captioned());

    expect(
      tester.getSemantics(find.text('Hello')).flagsCollection.isLiveRegion,
      isFalse,
    );
    semantics.dispose();
  });

  testWidgets('a position inside one cue rebuilds no caption', (tester) async {
    final controller = _captioned();
    await _pump(tester, controller);
    var builds = 0;
    debugOnRebuildDirtyWidget = (element, _) {
      final isCaption = element
          .findAncestorWidgetOfExactType<VideoCaptionText>();
      if (isCaption != null) builds++;
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    await _at(tester, controller, 3);
    debugOnRebuildDirtyWidget = null;

    expect(builds, 0);
  });
}

Color? _fill(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find
          .ancestor(
            of: find.text('Hello'),
            matching: find.byType(ContainerLayout),
          )
          .first,
    )
    .style
    ?.backgroundColor;
