import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_keys.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/inter_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

final _liveSource = MediaSource.network(
  Uri.parse('https://a.test/live.m3u8'),
  isLive: true,
);

const _ready = MediaPlaybackValue(
  phase: MediaPlaybackPhase.ready,
  duration: Duration(seconds: 1),
  position: Duration(seconds: 7),
);

/// A clip of the same length as the design's samples, to lay a stream beside.
const _clip = MediaPlaybackValue(
  phase: MediaPlaybackPhase.ready,
  duration: Duration(seconds: 51),
  position: Duration(seconds: 25),
);

FakePlaybackController _audio({bool isLive = true}) {
  final controller = FakePlaybackController(
    source: isLive ? _liveSource : const MediaSource.asset('clip.mp3'),
  )..value = isLive ? _ready : _clip;
  addTearDown(controller.dispose);
  return controller;
}

FakeVideoPlaybackController _video({bool isLive = true}) {
  final controller =
      FakeVideoPlaybackController(
          source: isLive ? _liveSource : const MediaSource.asset('clip.mp4'),
        )
        ..wasPlayedBefore = true
        ..value = isLive ? _ready : _clip;
  addTearDown(controller.dispose);
  return controller;
}

/// The color the fill of the first track draws in.
Color _fillColor(WidgetTester tester) => tester
    .widget<ContainerLayout>(find.byKey(const Key('slider_track.fill')).first)
    .style!
    .backgroundColor!;

final Finder _scrubber = find.byType(StratumTrackHorizontal).first;

/// The box of each button, from the start corner of its player.
List<Rect> _boxes(WidgetTester tester, List<String> buttons) {
  final player = tester.getTopLeft(find.byType(MediaPlayerKeys));
  return [
    for (final name in buttons) tester.getRect(button(name)).shift(-player),
  ];
}

Rect _rail(WidgetTester tester) => tester.getRect(find.byKey(railKey).first);

/// Whether the clip's times sit in the line of the rail, not under it.
bool _timesBesideRail(WidgetTester tester) {
  final rail = _rail(tester);
  return find.byType(MediaTimeText).evaluate().any((element) {
    final time = tester.getRect(find.byElementPredicate((e) => e == element));
    return time.top < rail.center.dy && time.bottom > rail.center.dy;
  });
}

typedef _Player = ({
  String name,
  List<String> buttons,
  double width,
  Widget Function(
    FakePlaybackController Function() audio,
    FakeVideoPlaybackController Function() picture,
  )
  build,
});

final _players = <_Player>[
  (
    name: 'inline',
    buttons: const ['Play', 'Mute'],
    width: 320,
    build: (audio, picture) => player(audio()),
  ),
  (
    name: 'inline narrow',
    buttons: const ['Play', 'Mute'],
    width: 280,
    build: (audio, picture) => player(audio()),
  ),
  (
    name: 'floated desktop',
    buttons: const ['Play', 'Mute', 'Previous', 'Next'],
    width: 1366,
    build: (audio, picture) =>
        floated(audio(), platform: desktop, customWidth: 1366),
  ),
  (
    name: 'floated mobile',
    buttons: const ['Play', 'Previous', 'Next'],
    width: 280,
    build: (audio, picture) =>
        floated(audio(), platform: mobile, customWidth: 280),
  ),
  for (final style in [
    StratumVideoPlayerStyle.faded,
    StratumVideoPlayerStyle.float,
  ])
    for (final (size, width) in const [
      (WidgetSize.large, 480.0),
      (WidgetSize.small, 280.0),
    ])
      (
        name: 'video ${style.name} $width',
        buttons: const ['Play', 'Full screen'],
        width: width,
        build: (audio, picture) => video(
          picture(),
          style: style,
          size: size,
          // A clip then has no settings button either.
          speeds: const [1],
        ),
      ),
];

Future<void> _pump(
  WidgetTester tester,
  _Player entry, {
  required bool isLive,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    playerHost(
      theme: inInter(fakeTheme),
      entry.build(() => _audio(isLive: isLive), () => _video(isLive: isLive)),
      width: entry.width,
      textDirection: direction,
      textScale: textScale,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('a controller of a live source says so, and states no length whatever '
      'its value is set to', () {
    final controller = _audio();

    expect(controller.value.isLive, isTrue);
    expect(controller.value.duration, isNull);
  });

  test('a controller whose value is set to live keeps no length either', () {
    final controller = FakePlaybackController()
      ..value = _ready.copyWith(isLive: true);
    addTearDown(controller.dispose);

    expect(controller.value.duration, isNull);
  });

  for (final entry in _players) {
    for (final direction in TextDirection.values) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('${entry.name} ${direction.name} $scale: a live stream '
            'shows no time, gives the rail the room of the times, and keeps '
            'each button', (tester) async {
          await wideScreen(tester);
          await registerInter(tester);

          await _pump(
            tester,
            entry,
            isLive: false,
            direction: direction,
            textScale: scale,
          );
          final boxes = _boxes(tester, entry.buttons);
          final rail = _rail(tester);
          final besideRail = _timesBesideRail(tester);
          expect(find.byType(MediaTimeText), findsWidgets);

          await _pump(
            tester,
            entry,
            isLive: true,
            direction: direction,
            textScale: scale,
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(MediaTimeText), findsNothing);
          expect(find.text('/'), findsNothing);
          expect(
            _rail(tester).width,
            besideRail
                ? greaterThan(rail.width + 30)
                : greaterThanOrEqualTo(rail.width),
          );
          final live = _boxes(tester, entry.buttons);
          for (var i = 0; i < boxes.length; i++) {
            expect(live[i].size, boxes[i].size, reason: entry.buttons[i]);
            expect(live[i].left, boxes[i].left, reason: entry.buttons[i]);
            // A button that shared a row with the times moves with that row.
            if (besideRail) {
              expect(live[i], boxes[i], reason: entry.buttons[i]);
            }
          }
        });
      }
    }

    testWidgets('${entry.name}: the scrubber of a live stream takes no press, '
        'no key, and no Tab stop, and a screen reader does not meet it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await wideScreen(tester);
      late MediaPlaybackController controller;
      await tester.pumpWidget(
        playerHost(
          entry.build(
            () => _audio().also((it) => controller = it),
            () => _video().also((it) => controller = it),
          ),
          width: entry.width,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Playback position'), findsNothing);
      expect(_fillColor(tester).a, 0);
      expect(_handleOpacity(tester), 0);
      for (var i = 0; i < 8; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_isFocusInScrubber(), isFalse);
      }
      final rail = tester.getRect(find.byKey(railKey).first);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(rail.center);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: _scrubber,
          matching: find.byType(StratumSimpleTooltip),
        ),
        findsNothing,
      );
      await tester.tapAt(rail.center);
      await tester.dragFrom(rail.center, const Offset(60, 0));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();

      expect(
        _commandsOf(controller).where((c) => c.startsWith('seek')),
        isEmpty,
      );
      expect(_handleOpacity(tester), 0);
      semantics.dispose();
    });
  }

  for (final entry in _players) {
    testWidgets('${entry.name}: a live stream past an hour keeps the rail '
        'where it was', (tester) async {
      await wideScreen(tester);
      await registerInter(tester);
      late MediaPlaybackController controller;
      await tester.pumpWidget(
        playerHost(
          theme: inInter(fakeTheme),
          entry.build(
            () => _audio().also((it) => controller = it),
            () => _video().also((it) => controller = it),
          ),
          width: entry.width,
        ),
      );
      await tester.pumpAndSettle();
      final rail = tester.getRect(find.byKey(railKey).first);

      _report(controller, const Duration(hours: 11));
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byKey(railKey).first), rail);
    });
  }

  for (final entry in _players) {
    testWidgets('${entry.name}: a clip with no known length that is not marked '
        'live keeps its fill and its time', (tester) async {
      await wideScreen(tester);
      const value = MediaPlaybackValue(phase: MediaPlaybackPhase.ready);
      await tester.pumpWidget(
        playerHost(
          entry.build(
            () => _audio(isLive: false)..value = value,
            () => _video(isLive: false)..value = value,
          ),
          width: entry.width,
        ),
      );
      await tester.pumpAndSettle();

      expect(_fillColor(tester).a, greaterThan(0));
      expect(find.byType(MediaTimeText), findsOneWidget);
    });
  }

  testWidgets('play, mute, and the volume keys work on a live stream', (
    tester,
  ) async {
    final controller = _audio();
    await tester.pumpWidget(playerHost(player(controller)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(controller.commands, containsAll(<String>['play', 'setMuted true']));
    expect(
      controller.commands.where((c) => c.startsWith('setVolume')),
      isNotEmpty,
    );
  });

  testWidgets('a live video in full screen shows no time and no scrubber to '
      'a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(fullScreenApp(video(_video()), width: 480));
    await tester.pumpAndSettle();

    await enterFullScreen(tester);

    expect(exitButton, findsOneWidget);
    expect(find.byType(MediaTimeText), findsNothing);
    expect(find.bySemanticsLabel('Playback position'), findsNothing);
    semantics.dispose();
  });

  for (final style in [
    StratumVideoPlayerStyle.faded,
    StratumVideoPlayerStyle.float,
  ]) {
    testWidgets('${style.name}: in full screen, right to left at 200 % text, a '
        'live video shows no time and keeps each button', (tester) async {
      await registerInter(tester);
      final boxes = <List<Rect>>[];
      final rails = <double>[];
      for (final isLive in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          fullScreenApp(
            Directionality(
              textDirection: TextDirection.rtl,
              child: video(
                _video(isLive: isLive),
                style: style,
                speeds: const [1],
              ),
            ),
            width: 280,
            themes: inInterSet(defaultThemeSet),
          ),
        );
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpAndSettle();
        await enterFullScreen(tester);
        expect(tester.takeException(), isNull);
        expect(
          find.byType(MediaTimeText),
          isLive ? findsNothing : findsWidgets,
        );
        boxes.add([
          for (final name in const ['Play', 'Exit full screen'])
            tester.getRect(button(name)),
        ]);
        rails.add(_rail(tester).width);
      }
      expect(boxes.last, boxes.first);
      expect(rails.last, greaterThanOrEqualTo(rails.first));
    });

    testWidgets('${style.name}: a live video offers no speed, and keeps the '
        'settings button only for its captions', (tester) async {
      await tester.pumpWidget(
        playerHost(video(_video(), style: style), width: 480),
      );
      await tester.pumpAndSettle();
      expect(button('Settings'), findsNothing);

      await tester.pumpWidget(
        playerHost(
          video(_video(), style: style, captionTracks: const [englishTrack]),
          width: 480,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(button('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('English'), findsOneWidget);
      expect(find.text('Normal'), findsNothing);
    });
  }
}

/// Whether the focus sits in the scrubber, which is the first track.
bool _isFocusInScrubber() {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final scrubber = _scrubber.evaluate().single;
  var isInside = false;
  focused.visitAncestorElements((element) {
    isInside = element == scrubber;
    return !isInside;
  });
  return isInside;
}

double _handleOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.byKey(handleKey).first,
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    )
    .opacity;

void _report(MediaPlaybackController controller, Duration position) =>
    switch (controller) {
      FakePlaybackController() => controller.reportPosition(position),
      FakeVideoPlaybackController() => controller.reportPosition(position),
      _ => throw StateError('not a fake'),
    };

List<String> _commandsOf(MediaPlaybackController controller) =>
    switch (controller) {
      FakePlaybackController(:final commands) => commands,
      FakeVideoPlaybackController(:final commands) => commands,
      _ => throw StateError('not a fake'),
    };

extension<T> on T {
  T also(void Function(T) use) {
    use(this);
    return this;
  }
}
