import 'dart:async' show Completer;
import 'dart:convert' show utf8;
import 'dart:math' as math;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/browser_wheel/browser_wheel_note.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_swipe.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'recorded_trackpad_streams.dart';
import 'viewer_route.dart';

/// What the pages of a rig show.
enum FlickPage { picture, card, text, loading, pdf, mixed, failed }

/// How a browser tells of momentum: by a flag, by a flag that is never set, as
/// where a system makes no momentum, or not at all.
enum MomentumFlag { told, neverSet, missing }

/// One thing that happens [at] some microseconds into a run.
class FlickEvent {
  const new(this.at, this.run);

  final int at;
  final Future<void> Function(Duration timeStamp) run;
}

/// A move of [dx] px along the screen, [at] some microseconds into a run.
class FlickMove {
  const new(this.at, this.dx);

  final int at;
  final double dx;
}

/// One frame of 60 Hz, in microseconds.
const int flickFrame = 16667;

/// The fingers' moves of a small and of a large flick, in px a frame.
const List<double> smallFlick = [4, 8, 11, 13, 13, 12];
const List<double> largeFlick = [10, 25, 45, 55, 55, 50];

/// One flick of a recording in Chrome, in px a frame of 60 Hz: the fingers, the
/// dip as momentum takes over, its flat start, then its decay.
const List<double> recordedFlickShape = [
  1, 5, 20, 36, 39, 37, 17, 43, 50, 53, 53, 51, 50, 53, 51, 47, 43, 40, 37, //
  34, 31, 28, 26, 24, 22, 20, 19, 17, 16, 14, 13, 12, 11, 10, 9, 8, 8, 7, 6, //
  6, 5, 5, 5, 4, 4, 4, 3, 3, 3, 3, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1,
];

/// How many events of [recordedFlickShape] the fingers make.
const int _fingerEvents = 7;

/// How long two fingers rest on the trackpad before they move, which stops the
/// momentum.
const int _landing = 45000;

class _PagesPreviewer extends MediaViewerPreviewer {
  const new();

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      request.pages(
        count: 9,
        aspectRatioOf: (_) => 0.7,
        pageBuilder: (_, _) => const ColoredBox(color: Color(0xFFFFFFFF)),
      );
}

/// A media viewer on a long list, and the flicks that page it.
class FlickRig {
  new _(this.tester, this.window);

  /// The item each run starts on, with room both ways.
  static const int home = 20;
  static const int _count = 41;

  /// How many times the pages of [FlickPage.failed] tried to load.
  static int failedLoads = 0;

  final WidgetTester tester;
  final Size window;
  Duration _clock = const Duration(seconds: 1);
  int _pointer = 100;

  MediaViewerState get viewer => tester.state(find.byType(MediaViewer));

  MediaViewerPagerController get pager =>
      tester.widget<PageView>(find.byType(PageView)).controller!
          as MediaViewerPagerController;

  Offset get center => window.center(Offset.zero);

  /// How many items the viewer rests from [home].
  int get moved => viewer.index - home;

  /// Opens the viewer, which stays open and runs [onClose] when it would
  /// close.
  static Future<FlickRig> pump(
    WidgetTester tester, {
    FlickPage page = FlickPage.picture,
    Size window = const Size(1280, 800),
    TextDirection direction = TextDirection.ltr,
    bool reducesMotion = false,
    List<MediaViewerPreviewer> previewers = const [_PagesPreviewer()],
    String? caption,
    List<MediaViewerAction> actions = const [],
    VoidCallback? onClose,
    Widget Function(Widget app)? wrap,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late ReadyPicture picture;
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => Directionality(
          textDirection: direction,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reducesMotion),
            child: StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.dark,
              child: wrap?.call(child!) ?? child!,
            ),
          ),
        ),
        onGenerateRoute: (_) => viewerRoute(
          (_) => PopScope(
            canPop: false,
            onPopInvokedWithResult: (_, _) => onClose?.call(),
            child: MediaViewer(
              items: [
                for (var i = 0; i < _count; i++)
                  _itemOf(page, i, picture, caption),
              ],
              initialIndex: home,
              previewers: previewers,
              actions: actions,
            ),
          ),
        ),
      ),
    );
    final rig = FlickRig._(tester, window);
    await rig.rest(const Duration(seconds: 3));
    return rig;
  }

  static MediaViewerItem _itemOf(
    FlickPage page,
    int index,
    ImageProvider picture,
    String? caption,
  ) => switch (page) {
    FlickPage.picture => MediaViewerItem.image(picture, caption: caption),
    FlickPage.card => MediaViewerItem.file(
      MediaViewerFile.bytes(Uint8List.fromList([1, 2, 3]), name: 'a.svg'),
    ),
    FlickPage.text => MediaViewerItem.file(
      MediaViewerFile.bytes(
        utf8.encode(List.generate(400, (i) => 'Line $i of the log').join('\n')),
        name: 'notes.txt',
      ),
    ),
    FlickPage.loading => MediaViewerItem.file(
      MediaViewerFile.load(
        (_) => Completer<Uint8List>().future,
        name: 'notes.txt',
      ),
    ),
    FlickPage.failed => MediaViewerItem.file(
      MediaViewerFile.load((_) async {
        failedLoads++;
        throw const FormatException('gone');
      }, name: 'notes.txt'),
    ),
    FlickPage.pdf => MediaViewerItem.file(
      MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
    ),
    FlickPage.mixed => _itemOf(
      FlickPage.values[index % FlickPage.mixed.index],
      index,
      picture,
      caption,
    ),
  };

  /// Lets [time] pass, 50 ms at a time, as a spinner never settles.
  Future<void> rest(Duration time, {VoidCallback? onFrame}) async {
    const step = Duration(milliseconds: 50);
    for (var at = Duration.zero; at < time; at += step) {
      await tester.pump(step);
      onFrame?.call();
    }
    _clock += time;
  }

  Future<void> goHome() async {
    viewer.showItem(home);
    await rest(const Duration(milliseconds: 500));
  }

  /// Runs [events] a frame of [hz] at a time, then lets the pager rest.
  Future<void> play(
    List<FlickEvent> events, {
    int hz = 60,
    VoidCallback? onFrame,
  }) async {
    final frame = Duration(microseconds: Duration.microsecondsPerSecond ~/ hz);
    var now = Duration.zero;
    var next = 0;
    while (next < events.length) {
      while (next < events.length && events[next].at <= now.inMicroseconds) {
        final event = events[next++];
        await event.run(_clock + Duration(microseconds: event.at));
      }
      await tester.pump(frame);
      now += frame;
      onFrame?.call();
    }
    _clock += now;
    await rest(const Duration(milliseconds: 1200), onFrame: onFrame);
  }

  void _send(PointerEvent event) => tester.binding.handlePointerEvent(event);

  FlickEvent key(int at, LogicalKeyboardKey key) =>
      FlickEvent(at, (_) => tester.sendKeyEvent(key));

  /// A wheel event of a browser, with its flag.
  FlickEvent wheel(
    int at,
    Offset delta, {
    PointerDeviceKind kind = PointerDeviceKind.trackpad,
    Offset? over,
    bool? isMomentum,
    bool isTrackpad = false,
    double travelScale = 1,
    Offset notches = Offset.zero,
  }) => FlickEvent(at, (timeStamp) async {
    tester
        .widget<MediaViewerSwipeArea>(find.byType(MediaViewerSwipeArea))
        .swipe
        .noteBrowserWheel(
          BrowserWheelNote(
            timeStamp: timeStamp,
            isMomentum: isMomentum,
            isTrackpad: isTrackpad,
            travelScale: travelScale,
            notches: notches,
          ),
        );
    _send(
      PointerScrollEvent(
        timeStamp: timeStamp,
        kind: kind,
        device: kind == PointerDeviceKind.trackpad ? 7 : 8,
        position: over ?? center,
        scrollDelta: delta,
      ),
    );
  });

  /// A turn of a mouse wheel as a native app gets it.
  FlickEvent nativeWheel(int at, Offset delta) => FlickEvent(
    at,
    (timeStamp) async => _send(
      PointerScrollEvent(
        timeStamp: timeStamp,
        device: 8,
        position: center,
        scrollDelta: delta,
      ),
    ),
  );

  /// The events of a recorded [stream], each told as the browser did when
  /// [isFlagged], and with the fingers' vertical drift turned over when
  /// [mirrorsDrift].
  List<FlickEvent> recorded(
    RecordedWheelStream stream, {
    bool isFlagged = false,
    bool mirrorsDrift = false,
    PointerDeviceKind kind = PointerDeviceKind.trackpad,
    bool isTrackpad = false,
  }) => [
    for (var i = 0; i < stream.deltas.length; i++)
      wheel(
        (stream.timeStamps[i] * 1000).round(),
        Offset(
          stream.deltas[i],
          mirrorsDrift ? -stream.crossDeltaAt(i) : stream.crossDeltaAt(i),
        ),
        kind: kind,
        isTrackpad: isTrackpad,
        isMomentum: isFlagged ? stream.isMomentumAt(i) : null,
      ),
  ];

  /// [count] web flicks of the recorded shape times [size] at [hz], [gapMs]
  /// from a lift to the next first event, every other one back when
  /// [alternates]. With no momentum the wheel is silent between them.
  List<FlickEvent> webFlicks(
    int count, {
    required int gapMs,
    double size = 1.5,
    int hz = 60,
    bool alternates = false,
    MomentumFlag flag = MomentumFlag.told,
    bool hasMomentum = true,
    Offset first = Offset.zero,
  }) {
    final step = Duration.microsecondsPerSecond / hz;
    final perFrame = hz ~/ 60;
    final events = <FlickEvent>[];
    var start = 0.0;
    for (var flick = 0; flick < count; flick++) {
      final sign = alternates && flick.isOdd ? -1 : 1;
      final lift = start + _fingerEvents * Duration.microsecondsPerSecond / 60;
      final next = lift + gapMs * 1000;
      final end = flick == count - 1 ? double.infinity : next - _landing;
      for (var i = 0; i < recordedFlickShape.length * perFrame; i++) {
        final at = start + i * step;
        final isLifted = i >= _fingerEvents * perFrame;
        if (isLifted && (!hasMomentum || at > end)) break;
        final delta = recordedFlickShape[i ~/ perFrame] * size / perFrame;
        final dx = sign * math.max(1, delta.round()).toDouble();
        final isFirst = flick == 0 && i == 0 && first != Offset.zero;
        events.add(
          wheel(
            at.round(),
            isFirst ? first : Offset(dx, 0),
            isMomentum: switch (flag) {
              MomentumFlag.told => isLifted,
              MomentumFlag.neverSet => false,
              MomentumFlag.missing => null,
            },
          ),
        );
      }
      start = next;
    }
    return events;
  }

  /// A native trackpad pan of [moves] px a frame from [at], and its end 4 ms
  /// after the last.
  List<FlickEvent> pan(List<double> moves, {int at = 0, Offset? over}) => panAt(
    [
      for (final (i, dx) in moves.indexed)
        FlickMove(at + (i + 1) * flickFrame, dx),
    ],
    start: at,
    end: at + moves.length * flickFrame + 4000,
    over: over,
  );

  /// A native pan of the fingers alone in each flick of a recorded [stream].
  List<FlickEvent> recordedPans(RecordedWheelStream stream) {
    final flicks = <List<FlickMove>>[];
    for (var i = 0; i < stream.deltas.length; i++) {
      if (stream.isMomentumAt(i)!) continue;
      if (i == 0 || stream.isMomentumAt(i - 1)!) flicks.add([]);
      flicks.last.add(
        FlickMove((stream.timeStamps[i] * 1000).round(), -stream.deltas[i]),
      );
    }
    return [
      for (final moves in flicks)
        ...panAt(
          moves,
          start: moves.first.at - 1000,
          end: moves.last.at + 1000,
        ),
    ];
  }

  List<FlickEvent> panAt(
    List<FlickMove> moves, {
    required int start,
    required int end,
    Offset? over,
  }) {
    final pointer = ++_pointer;
    final place = over ?? center;
    var pan = 0.0;
    return [
      FlickEvent(
        start,
        (timeStamp) async => _send(
          PointerPanZoomStartEvent(
            timeStamp: timeStamp,
            pointer: pointer,
            device: 7,
            position: place,
          ),
        ),
      ),
      for (final move in moves)
        FlickEvent(move.at, (timeStamp) async {
          pan += move.dx;
          _send(
            PointerPanZoomUpdateEvent(
              timeStamp: timeStamp,
              pointer: pointer,
              device: 7,
              position: place,
              pan: Offset(pan, 0),
              panDelta: Offset(move.dx, 0),
            ),
          );
        }),
      FlickEvent(
        end,
        (timeStamp) async => _send(
          PointerPanZoomEndEvent(
            timeStamp: timeStamp,
            pointer: pointer,
            device: 7,
            position: place,
          ),
        ),
      ),
    ];
  }

  /// A drag of a finger or the mouse, [moves] px a frame from [at], that starts
  /// at the place [from] gives as it lands.
  List<FlickEvent> drag(
    List<double> moves, {
    int at = 0,
    PointerDeviceKind kind = PointerDeviceKind.touch,
    ValueGetter<Offset>? from,
  }) {
    final pointer = ++_pointer;
    final travel = moves.reduce((a, b) => a + b);
    var place = center - Offset(travel / 2, 0);
    return [
      FlickEvent(at, (timeStamp) async {
        place = from?.call() ?? place;
        _send(
          PointerDownEvent(
            timeStamp: timeStamp,
            pointer: pointer,
            kind: kind,
            position: place,
          ),
        );
      }),
      for (final (i, dx) in moves.indexed)
        FlickEvent(at + (i + 1) * flickFrame, (timeStamp) async {
          place += Offset(dx, 0);
          _send(
            PointerMoveEvent(
              timeStamp: timeStamp,
              pointer: pointer,
              kind: kind,
              position: place,
              delta: Offset(dx, 0),
            ),
          );
        }),
      FlickEvent(
        at + moves.length * flickFrame + 4000,
        (timeStamp) async => _send(
          PointerUpEvent(
            timeStamp: timeStamp,
            pointer: pointer,
            kind: kind,
            position: place,
          ),
        ),
      ),
    ];
  }

  /// [count] of [flick] in a row, [gapMs] from a lift to the next touch, each
  /// [moves] to the left, or every other one to the right when [alternates].
  static List<FlickEvent> inARow(
    int count,
    List<double> moves,
    List<FlickEvent> Function(List<double> moves, int at) flick, {
    required int gapMs,
    bool alternates = false,
  }) {
    final length = moves.length * flickFrame + 4000 + gapMs * 1000;
    return [
      for (var i = 0; i < count; i++)
        ...flick([
          for (final move in moves)
            if (alternates && i.isOdd) move else -move,
        ], i * length),
    ];
  }
}
