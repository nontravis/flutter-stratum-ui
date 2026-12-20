import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';
import '../../components/display/media/fake_picture.dart';

const _tag = 'item';
const _transition = Duration(milliseconds: 300);
const _frame = Duration(milliseconds: 16);

const _thumbHash = '3OcRJYB4d3h/iIeHeEh3eIhw+j2w';

const _sourceSize = Size(60, 40);
const _destinationSize = Size(120, 90);

/// The source element at the top left and the destination at the bottom right
/// of the 800 by 600 test window.
const _sourceRect = Rect.fromLTWH(0, 0, 60, 40);
const _destinationRect = Rect.fromLTRB(680, 510, 800, 600);

final Finder _flight = find.byType(SharedElementFlightView);
final Finder _clip = find
    .descendant(of: _flight, matching: find.byType(ClipRRect))
    .first;
final Finder _flown = find.descendant(
  of: _flight,
  matching: find.byType(RawImage),
);

Widget _app(GlobalKey<NavigatorState> navigator, Widget home) => WidgetsApp(
  color: const Color(0xFF000000),
  navigatorKey: navigator,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    opaque: true,
    transitionDuration: _transition,
    reverseTransitionDuration: _transition,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: child!),
  ),
  home: home,
);

PageRoute<void> _route(Widget page) => PageRouteBuilder<void>(
  opaque: true,
  transitionDuration: _transition,
  reverseTransitionDuration: _transition,
  pageBuilder: (context, _, _) => page,
);

Widget _page(Widget element, Alignment alignment, Size size) => Align(
  alignment: alignment,
  child: SizedBox.fromSize(size: size, child: element),
);

/// The source page's element: a cover-cropped picture that is decoded at once.
Widget _source(
  ImageProvider picture, {
  double radius = 0,
  BoxFit fit = BoxFit.cover,
  AlignmentGeometry? alignment,
}) => _page(
  SharedElement(
    tag: _tag,
    borderRadius: BorderRadius.circular(radius),
    fit: fit,
    alignment: alignment,
    child: Image(image: picture, fit: BoxFit.cover),
  ),
  Alignment.topLeft,
  _sourceSize,
);

/// The destination page's element: a Stratum picture that shows [provider].
Widget _destination(
  ImageProvider provider, {
  double radius = 0,
  BoxFit fit = BoxFit.contain,
  AlignmentGeometry? alignment,
  Size? pictureSize,
  String? thumbHash,
}) => _page(
  SharedElement(
    tag: _tag,
    borderRadius: BorderRadius.circular(radius),
    fit: fit,
    alignment: alignment,
    pictureSize: pictureSize,
    child: StratumImage(
      image: provider,
      thumbHash: thumbHash,
      semanticLabel: 'Beach',
      customStyle: StratumMediaStyle(
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  ),
  Alignment.bottomRight,
  _destinationSize,
);

/// How far along the flight is: 0 at the source, 1 at the destination.
double _progress(WidgetTester tester) => tester
    .widget<SharedElementFlightView>(find.byType(SharedElementFlightView))
    .progress
    .value;

/// Runs the flight on to half of its clock, 100 ms of the theme's 200 ms.
Future<void> _midFlight(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 100));

/// Pumps the two frames after a push: the first starts the flight, the second
/// draws it.
Future<void> _startFlight(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void _expectRect(Rect actual, Rect expected, [double tolerance = 0.01]) {
  expect(actual.left, closeTo(expected.left, tolerance));
  expect(actual.top, closeTo(expected.top, tolerance));
  expect(actual.right, closeTo(expected.right, tolerance));
  expect(actual.bottom, closeTo(expected.bottom, tolerance));
}

/// The picture's edges against the clip's, which stay put while the whole
/// flight moves across the window.
List<double> _inClip(WidgetTester tester) {
  final picture = tester.getRect(_flown.first);
  final clip = tester.getRect(_clip);
  return [
    picture.left - clip.left,
    picture.top - clip.top,
    picture.right - clip.right,
    picture.bottom - clip.bottom,
  ];
}

double _largestStep(List<List<double>> frames) {
  var largest = 0.0;
  for (var i = 1; i < frames.length; i++) {
    for (var edge = 0; edge < 4; edge++) {
      final step = (frames[i][edge] - frames[i - 1][edge]).abs();
      if (step > largest) largest = step;
    }
  }
  return largest;
}

/// Flies a push from [source] to [destination], sampling the picture against
/// the clip every frame; [land] runs once after the flight's first frames.
Future<List<List<double>>> _sampleFlight(
  WidgetTester tester, {
  required Widget source,
  required Widget destination,
  Future<void> Function()? land,
}) async {
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(_app(navigator, source));
  navigator.currentState!.push(_route(destination));
  await _startFlight(tester);
  final frames = [_inClip(tester)];
  var elapsed = 100;
  await land?.call();
  while (elapsed + 16 < 296) {
    await tester.pump(_frame);
    elapsed += 16;
    frames.add(_inClip(tester));
  }
  return frames;
}

/// The opacity every [Opacity] and [FadeTransition] over [element] leave it.
double _opacityOver(Element element) {
  var opacity = 1.0;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is Opacity) opacity *= widget.opacity;
    if (widget is FadeTransition) opacity *= widget.opacity.value;
    return true;
  });
  return opacity;
}

/// How much of the picture [preview] draws shows through the [covering]
/// pictures drawn after it: 1 when none covers it, 0 when they hide it whole.
double _previewShare(ui.Image preview, List<ui.Image> covering) {
  bool draws(Element element, ui.Image picture) =>
      (element.widget as RawImage).image?.isCloneOf(picture) ?? false;
  final drawn = find.byType(RawImage).evaluate().toList();
  final at = drawn.indexWhere((element) => draws(element, preview));
  if (at < 0) return 0;
  var share = 1.0;
  for (final above in drawn.skip(at + 1)) {
    if (covering.any((picture) => draws(above, picture))) {
      share *= 1 - _opacityOver(above);
    }
  }
  return share;
}

/// The element of the [RawImage] under [root] that draws [picture].
Element _drawnIn(Finder root, ui.Image picture) => find
    .descendant(
      of: root,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is RawImage && (widget.image?.isCloneOf(picture) ?? false),
      ),
    )
    .evaluate()
    .single;

Opacity _opacityOf(WidgetTester tester, Finder raw) => tester.widget<Opacity>(
  find.ancestor(of: raw, matching: find.byType(Opacity)).first,
);

void main() {
  late GlobalKey<NavigatorState> navigator;

  setUp(() {
    SharedElementRegistry.instance.reset();
    navigator = GlobalKey<NavigatorState>();
  });

  testWidgets('reuses the source decode with zero extra loads and no blend', (
    tester,
  ) async {
    final source = await pictureOf(tester);
    final real = await pictureOf(tester, width: 8, height: 8);
    SlowPicture.loads = 0;
    await tester.pumpWidget(_app(navigator, _source(SlowPicture(source))));
    await tester.pump(const Duration(milliseconds: 100));
    final loadsBefore = SlowPicture.loads;
    expect(loadsBefore, 1);

    navigator.currentState!.push(_route(_destination(ReadyPicture(real))));
    await _startFlight(tester);

    expect(_flight, findsOneWidget);
    expect(_flown, findsOneWidget);
    expect(tester.widget<RawImage>(_flown).image!.isCloneOf(source), isTrue);
    expect(
      find.descendant(of: _flight, matching: find.byType(Image)),
      findsNothing,
    );
    expect(
      find.descendant(of: _flight, matching: find.byType(StratumImage)),
      findsNothing,
    );
    expect(
      find.descendant(of: _flight, matching: find.byType(FadeTransition)),
      findsNothing,
    );
    expect(
      find.descendant(of: _flight, matching: find.byType(Opacity)),
      findsNothing,
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(_flight, findsNothing);
    expect(SlowPicture.loads, loadsBefore);
  });

  testWidgets('fades the source out and the destination in inside the clip '
      'when a side shows no picture', (tester) async {
    await tester.pumpWidget(
      _app(
        navigator,
        _page(
          const SharedElement(
            tag: _tag,
            child: ColoredBox(
              key: ValueKey('source'),
              color: Color(0xFFFF0000),
            ),
          ),
          Alignment.topLeft,
          _sourceSize,
        ),
      ),
    );
    final route = _route(
      _page(
        const SharedElement(
          tag: _tag,
          child: ColoredBox(key: ValueKey('dest'), color: Color(0xFF0000FF)),
        ),
        Alignment.bottomRight,
        _destinationSize,
      ),
    );

    navigator.currentState!.push(route);
    await _startFlight(tester);
    await _midFlight(tester);

    final progress = _progress(tester);
    final fades = tester
        .widgetList<FadeTransition>(
          find.descendant(of: _flight, matching: find.byType(FadeTransition)),
        )
        .toList();
    expect(fades, hasLength(2));
    expect(fades[0].opacity.value, closeTo(1 - progress, 0.001));
    expect(fades[1].opacity.value, closeTo(progress, 0.001));
    for (final name in ['source', 'dest']) {
      expect(
        find.descendant(
          of: find.descendant(of: _flight, matching: find.byType(ClipRRect)),
          matching: find.byKey(ValueKey(name)),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('flies the destination alone, scaled, with no fade, when '
      'flagged', (tester) async {
    await tester.pumpWidget(
      _app(
        navigator,
        _page(
          const SharedElement(
            tag: _tag,
            child: ColoredBox(
              key: ValueKey('source'),
              color: Color(0xFFFF0000),
            ),
          ),
          Alignment.topLeft,
          _sourceSize,
        ),
      ),
    );
    final route = _route(
      _page(
        const SharedElement(
          tag: _tag,
          flyDestinationAlone: true,
          child: ColoredBox(key: ValueKey('dest'), color: Color(0xFF0000FF)),
        ),
        Alignment.bottomRight,
        _destinationSize,
      ),
    );

    navigator.currentState!.push(route);
    await _startFlight(tester);
    await _midFlight(tester);

    final inFlight = find.descendant(
      of: _flight,
      matching: find.byKey(const ValueKey('dest')),
    );
    expect(inFlight, findsOneWidget);
    expect(
      find.descendant(
        of: _flight,
        matching: find.byKey(const ValueKey('source')),
      ),
      findsNothing,
    );
    expect(
      find.descendant(of: _flight, matching: find.byType(FadeTransition)),
      findsNothing,
    );
    _expectRect(
      tester.getRect(inFlight),
      Rect.lerp(_sourceRect, _destinationRect, _progress(tester))!,
    );
  });

  testWidgets('targets the contained rect of pictureSize at frame one', (
    tester,
  ) async {
    final source = await pictureOf(tester);
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    final route = _route(
      _destination(PendingPicture(), pictureSize: const Size(80, 20)),
    );

    navigator.currentState!.push(route);
    await _startFlight(tester);
    await _midFlight(tester);

    // The cover crop of a square picture in 60 by 40 spills 10 above and
    // below; the contained 80 by 20 picture fills the width of 120 by 90.
    const opener = Rect.fromLTRB(0, -10, 60, 50);
    const viewer = Rect.fromLTRB(680, 540, 800, 570);
    _expectRect(
      tester.getRect(_flown.first),
      Rect.lerp(opener, viewer, _progress(tester))!,
    );
  });

  testWidgets('crossfades to the real decode when it lands', (tester) async {
    final source = await pictureOf(tester);
    final real = await pictureOf(tester, width: 8, height: 8);
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(
      _route(_destination(pending, pictureSize: const Size(8, 8))),
    );
    await _startFlight(tester);
    expect(_flown, findsOneWidget);

    pending.arrive(real);
    await tester.pump(_frame);
    await tester.pump(_frame);

    expect(_flown, findsNWidgets(2));
    final landed = _flown.last;
    final landedImage = tester.widget<RawImage>(landed).image!;
    expect(landedImage.isCloneOf(real), isTrue);
    await tester.pump(_frame);
    await tester.pump(_frame);
    final early = _opacityOf(tester, landed).opacity;
    expect(early, lessThan(1));
    await tester.pump(const Duration(milliseconds: 40));
    final later = _opacityOf(tester, landed).opacity;
    expect(later, greaterThan(early));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacityOf(tester, landed).opacity, 1);
    expect(landedImage.debugDisposed, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(_flight, findsNothing);
    expect(landedImage.debugDisposed, isTrue);
  });

  testWidgets('retargets to the real rect from the frame the decode lands', (
    tester,
  ) async {
    final source = await pictureOf(tester);
    final real = await pictureOf(tester, width: 8, height: 2);
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(_route(_destination(pending)));
    await _startFlight(tester);
    // A square picture contained in 120 by 90, until the real one lands.
    expect(tester.getRect(_flown.first).size, isNot(const Size(120, 30)));

    pending.arrive(real);
    var elapsed = 100;
    while (elapsed + 16 < 299) {
      await tester.pump(_frame);
      elapsed += 16;
    }
    await tester.pump(Duration(milliseconds: 299 - elapsed));

    // Contained 8 by 2 picture in the destination: 120 wide, 30 tall; the
    // clip still has the last 1 ms of its path to run.
    _expectRect(
      tester.getRect(_flown.first),
      const Rect.fromLTRB(680, 540, 800, 570),
      3,
    );
  });

  testWidgets('settles to the rect after a decode that lands after the '
      'flight', (tester) async {
    final source = await pictureOf(tester);
    final real = await pictureOf(tester, width: 8, height: 2);
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(_route(_destination(pending)));
    await _startFlight(tester);
    await tester.pump(const Duration(milliseconds: 250));
    expect(_flight, findsNothing);

    final held = find.descendant(
      of: find.byType(SharedElement).last,
      matching: find.byWidgetPredicate(
        (widget) => widget is RawImage && widget.image!.isCloneOf(source),
      ),
    );
    expect(held, findsOneWidget);
    final image = tester.widget<RawImage>(held).image!;
    // A square picture contained in 120 by 90 at the bottom right.
    _expectRect(tester.getRect(held), const Rect.fromLTRB(695, 510, 785, 600));

    pending.arrive(real);
    await tester.pump(_frame);
    await tester.pump(_frame);
    await tester.pump(const Duration(milliseconds: 50));

    final height = tester.getRect(held).height;
    expect(height, lessThan(90));
    expect(height, greaterThan(30));
    expect(image.debugDisposed, isFalse);

    await tester.pump(const Duration(milliseconds: 200));
    expect(held, findsNothing);
    expect(image.debugDisposed, isTrue);
  });

  testWidgets('moves the picture no further in one frame than the eased '
      'path', (tester) async {
    final source = await pictureOf(tester);
    final real = await pictureOf(tester, width: 8, height: 2);
    final eased = await _sampleFlight(
      tester,
      source: _source(ReadyPicture(source)),
      destination: _destination(
        ReadyPicture(real),
        pictureSize: const Size(8, 2),
      ),
    );
    final pending = PendingPicture();
    final retargeted = await _sampleFlight(
      tester,
      source: _source(ReadyPicture(source)),
      destination: _destination(pending),
      land: () async => pending.arrive(real),
    );

    // A picture that jumped to the real rect when the decode landed would
    // move several times the eased path's step in that frame.
    expect(
      _largestStep(retargeted),
      lessThanOrEqualTo(_largestStep(eased) * 2 + 0.5),
    );
  });

  group(
    'disposes the cloned decode once when a flight ends or is cut short',
    () {
      late ui.Image source;
      late ui.Image real;

      setUp(() => SlowPicture.loads = 0);

      Future<ui.Image> startPush(
        WidgetTester tester,
        GlobalKey<NavigatorState> key, {
        required Widget destination,
        PageRoute<void>? route,
      }) async {
        await tester.pumpWidget(_app(key, _source(ReadyPicture(source))));
        key.currentState!.push(route ?? _route(destination));
        await _startFlight(tester);
        final clone = tester.widget<RawImage>(_flown).image!;
        expect(clone.debugDisposed, isFalse);
        return clone;
      }

      testWidgets('when the flight ends', (tester) async {
        source = await pictureOf(tester);
        real = await pictureOf(tester, width: 8, height: 8);
        final clone = await startPush(
          tester,
          navigator,
          destination: _destination(ReadyPicture(real)),
        );

        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();

        expect(_flight, findsNothing);
        expect(clone.debugDisposed, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('when the route is removed mid-flight', (tester) async {
        source = await pictureOf(tester);
        real = await pictureOf(tester, width: 8, height: 8);
        final route = _route(_destination(ReadyPicture(real)));
        final clone = await startPush(
          tester,
          navigator,
          destination: const SizedBox(),
          route: route,
        );

        navigator.currentState!.removeRoute(route);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(_flight, findsNothing);
        expect(clone.debugDisposed, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('when a pop cuts the open short', (tester) async {
        source = await pictureOf(tester);
        real = await pictureOf(tester, width: 8, height: 8);
        final clone = await startPush(
          tester,
          navigator,
          destination: _destination(ReadyPicture(real)),
        );

        navigator.currentState!.pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();

        expect(_flight, findsNothing);
        expect(clone.debugDisposed, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('when the navigator is disposed mid-flight', (tester) async {
        source = await pictureOf(tester);
        real = await pictureOf(tester, width: 8, height: 8);
        final clone = await startPush(
          tester,
          navigator,
          destination: _destination(ReadyPicture(real)),
        );

        await tester.pumpWidget(const SizedBox());
        await tester.pump();

        expect(clone.debugDisposed, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('when the element holds it and its route is removed first', (
        tester,
      ) async {
        source = await pictureOf(tester);
        real = await pictureOf(tester, width: 8, height: 8);
        final route = _route(_destination(PendingPicture()));
        final clone = await startPush(
          tester,
          navigator,
          destination: const SizedBox(),
          route: route,
        );
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();
        expect(_flight, findsNothing);
        expect(clone.debugDisposed, isFalse);

        navigator.currentState!.removeRoute(route);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(clone.debugDisposed, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('when a pop flies back and ends', (tester) async {
        source = await pictureOf(tester);
        real = await pictureOf(tester, width: 8, height: 8);
        await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
        final route = _route(_destination(ReadyPicture(real)));
        navigator.currentState!.push(route);
        await tester.pumpAndSettle();

        navigator.currentState!.pop();
        await _startFlight(tester);
        await _midFlight(tester);

        // The flight starts at the destination, so it draws the destination's
        // decode, cover-cropped back into the source.
        final clone = tester.widget<RawImage>(_flown).image!;
        expect(clone.isCloneOf(real), isTrue);
        const cover = Rect.fromLTRB(0, -10, 60, 50);
        const contain = Rect.fromLTRB(695, 510, 785, 600);
        _expectRect(
          tester.getRect(_flown.first),
          Rect.lerp(cover, contain, _progress(tester))!,
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();

        expect(_flight, findsNothing);
        expect(clone.debugDisposed, isTrue);
        expect(tester.takeException(), isNull);
      });
    },
  );

  testWidgets('keeps holding the picture while a same-shaped held copy fills '
      'the box before the real decode', (tester) async {
    final source = await pictureOf(tester, width: 4, height: 3);
    final real = await pictureOf(tester, width: 8, height: 6);
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(_route(_destination(pending)));
    await _startFlight(tester);
    await tester.pump(const Duration(milliseconds: 250));
    expect(_flight, findsNothing);
    final held = find.descendant(
      of: find.byType(SharedElement).last,
      matching: find.byWidgetPredicate(
        (widget) => widget is RawImage && widget.image!.isCloneOf(source),
      ),
    );

    await tester.pump(_frame);
    await tester.pump(_frame);
    await tester.pump(const Duration(milliseconds: 200));

    // A 4 by 3 picture contained in 120 by 90 fills the box, so a held copy
    // is no sign the element's own decode landed.
    expect(held, findsOneWidget);
    expect(_opacityOf(tester, held).opacity, 1);
    pending.arrive(real);
    await tester.pump(_frame);
    await tester.pump(_frame);
    await tester.pump(const Duration(milliseconds: 300));
    expect(held, findsNothing);
  });

  testWidgets('never shows the ThumbHash preview between the held copy and '
      'the decode', (tester) async {
    final source = await pictureOf(tester, width: 4, height: 3);
    final real = await pictureOf(tester, width: 8, height: 6);
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(
      _route(_destination(pending, thumbHash: _thumbHash)),
    );
    await _startFlight(tester);
    await tester.pump(const Duration(milliseconds: 250));
    final preview = tester
        .widget<RawImage>(
          find.descendant(
            of: find.byType(StratumImage),
            matching: find.byType(RawImage),
          ),
        )
        .image!;
    expect(_previewShare(preview, [source, real]), 0);

    pending.arrive(real);
    for (var elapsed = 0; elapsed < 600; elapsed += 16) {
      await tester.pump(_frame);
      expect(
        _previewShare(preview, [source, real]),
        lessThan(0.01),
        reason: 'the preview shows $elapsed ms after the decode lands',
      );
    }
  });

  testWidgets('shows a decode that lands after the flight in full, with no '
      'first-load fade of its own', (tester) async {
    final source = await pictureOf(tester, width: 4, height: 3);
    final real = await pictureOf(tester, width: 8, height: 6);
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(
      _route(_destination(pending, thumbHash: _thumbHash)),
    );
    await _startFlight(tester);
    await tester.pump(const Duration(milliseconds: 250));
    expect(_flight, findsNothing);

    pending.arrive(real);
    await tester.pump(_frame);
    await tester.pump(_frame);

    expect(_opacityOver(_drawnIn(find.byType(StratumImage), real)), 1);
  });

  testWidgets('fades in a decode no flight carries', (tester) async {
    final real = await pictureOf(tester, width: 8, height: 6);
    final pending = PendingPicture();
    await tester.pumpWidget(
      _app(navigator, _destination(pending, thumbHash: _thumbHash)),
    );

    pending.arrive(real);
    await tester.pump(_frame);
    await tester.pump(_frame);

    expect(
      _opacityOver(_drawnIn(find.byType(StratumImage), real)),
      lessThan(1),
    );
  });

  testWidgets('fades the held copy out and shows the error look when the '
      'destination decode fails', (tester) async {
    final source = await pictureOf(tester);
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(_route(_destination(pending)));
    await _startFlight(tester);
    await tester.pump(const Duration(milliseconds: 250));
    final held = find.descendant(
      of: find.byType(SharedElement).last,
      matching: find.byWidgetPredicate(
        (widget) => widget is RawImage && widget.image!.isCloneOf(source),
      ),
    );
    final image = tester.widget<RawImage>(held).image!;
    expect(_opacityOf(tester, held).opacity, 1);

    pending.fail();
    await tester.pump(_frame);
    await tester.pump(_frame);
    await tester.pump(const Duration(milliseconds: 30));

    expect(held, findsOneWidget);
    expect(_opacityOf(tester, held).opacity, lessThan(1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(held, findsNothing);
    expect(image.debugDisposed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('walks no render subtree for the destination decode after the '
      'flight starts', (tester) async {
    final source = await pictureOf(tester);
    final real = await pictureOf(tester, width: 8, height: 2);
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(_route(_destination(pending)));
    await _startFlight(tester);
    final atStart = pictureInWalks;

    for (var i = 0; i < 5; i++) {
      await tester.pump(_frame);
    }
    expect(pictureInWalks, atStart);

    pending.arrive(real);
    for (var i = 0; i < 30; i++) {
      await tester.pump(_frame);
    }
    // The picture reports its own decode once; nothing polls for it.
    expect(pictureInWalks - atStart, lessThanOrEqualTo(1));
  });

  testWidgets('eases the carried picture to the source rect when a pop cuts '
      'an open short after a late decode', (tester) async {
    final source = await pictureOf(tester);
    final real = await pictureOf(tester, width: 8, height: 2);
    final eased = await _sampleFlight(
      tester,
      source: _source(ReadyPicture(source)),
      destination: _destination(
        ReadyPicture(real),
        pictureSize: const Size(8, 2),
      ),
    );
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(_route(_destination(pending)));
    await _startFlight(tester);
    pending.arrive(real);
    await tester.pump(_frame);
    await tester.pump(_frame);
    await tester.pump(_frame);
    navigator.currentState!.pop();
    final frames = [_inClip(tester)];
    while (_flight.evaluate().isNotEmpty) {
      await tester.pump(_frame);
      if (_flight.evaluate().isNotEmpty) frames.add(_inClip(tester));
    }

    // Back at the source the picture lies where the source draws it: a
    // cover crop of a square picture spills 10 above and below.
    expect(frames.last[1], closeTo(-10, 3));
    expect(
      _largestStep(frames),
      lessThanOrEqualTo(_largestStep(eased) * 2 + 0.5),
    );
  });

  testWidgets('holds the copy when only a picture the destination holds has '
      'loaded', (tester) async {
    final source = await pictureOf(tester);
    final avatar = await pictureOf(tester, width: 8, height: 8);
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(
      _route(
        _page(
          SharedElement(
            tag: _tag,
            fit: BoxFit.contain,
            child: StratumVideo(
              semanticLabel: 'Tour',
              poster: PendingPicture(),
              child: StratumCircleAvatar(
                name: 'Jane Cooper',
                image: ReadyPicture(avatar),
              ),
            ),
          ),
          Alignment.bottomRight,
          _destinationSize,
        ),
      ),
    );
    await _startFlight(tester);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 100));

    final held = find.descendant(
      of: find.byType(SharedElement).last,
      matching: find.byWidgetPredicate(
        (widget) => widget is RawImage && widget.image!.isCloneOf(source),
      ),
    );
    expect(held, findsOneWidget);
    expect(_opacityOf(tester, held).opacity, 1);
  });

  testWidgets('fades the two children, and holds nothing, for a picture '
      'component that shows no picture', (tester) async {
    final source = await pictureOf(tester);
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(
      _route(
        _page(
          const SharedElement(
            tag: _tag,
            fit: BoxFit.contain,
            child: StratumImage(image: null, semanticLabel: 'Beach'),
          ),
          Alignment.bottomRight,
          _destinationSize,
        ),
      ),
    );
    await _startFlight(tester);

    // Both children fade inside the clip instead of one copy flying.
    expect(
      find.descendant(of: _flight, matching: find.byType(StratumImage)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _flight, matching: find.byType(Image)),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.descendant(
        of: find.byType(SharedElement).last,
        matching: find.byWidgetPredicate(
          (widget) => widget is RawImage && widget.image!.isCloneOf(source),
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('fades the copy out at the flight end when the decode failed '
      'during the flight', (tester) async {
    final source = await pictureOf(tester);
    final pending = PendingPicture();
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    navigator.currentState!.push(_route(_destination(pending)));
    await _startFlight(tester);
    pending.fail();
    await tester.pump(_frame);
    await tester.pump(_frame);
    expect(_flown, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(_frame);
    await tester.pump(const Duration(milliseconds: 30));
    final held = find.descendant(
      of: find.byType(SharedElement).last,
      matching: find.byWidgetPredicate(
        (widget) => widget is RawImage && widget.image!.isCloneOf(source),
      ),
    );
    final image = tester.widget<RawImage>(held).image!;
    expect(_opacityOf(tester, held).opacity, lessThan(1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(held, findsNothing);
    expect(image.debugDisposed, isTrue);
  });

  group('an avatar destination', () {
    late ui.Image source;
    late PendingPicture pending;
    late Finder held;

    Future<void> flyToAvatar(WidgetTester tester) async {
      source = await pictureOf(tester);
      pending = PendingPicture();
      await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
      navigator.currentState!.push(
        _route(
          _page(
            SharedElement(
              tag: _tag,
              fit: BoxFit.contain,
              child: StratumCircleAvatar(name: 'Jane Cooper', image: pending),
            ),
            Alignment.bottomRight,
            _destinationSize,
          ),
        ),
      );
      await _startFlight(tester);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 100));
      held = find.descendant(
        of: find.byType(SharedElement).last,
        matching: find.byWidgetPredicate(
          (widget) => widget is RawImage && widget.image!.isCloneOf(source),
        ),
      );
      expect(held, findsOneWidget);
    }

    testWidgets('lands and releases the hold on an avatar destination whose '
        'image decodes', (tester) async {
      await flyToAvatar(tester);
      final image = tester.widget<RawImage>(held).image!;

      pending.arrive(await pictureOf(tester, width: 8, height: 8));
      await tester.pump(_frame);
      await tester.pump(_frame);
      await tester.pump(const Duration(milliseconds: 300));

      expect(held, findsNothing);
      expect(image.debugDisposed, isTrue);
    });

    testWidgets('fades the copy out on an avatar destination whose image '
        'fails', (tester) async {
      await flyToAvatar(tester);
      final image = tester.widget<RawImage>(held).image!;

      pending.fail();
      await tester.pump(_frame);
      await tester.pump(_frame);
      await tester.pump(const Duration(milliseconds: 30));
      expect(_opacityOf(tester, held).opacity, lessThan(1));
      await tester.pump(const Duration(milliseconds: 300));

      expect(held, findsNothing);
      expect(image.debugDisposed, isTrue);
    });
  });

  testWidgets('reads the new size after a picture swapped under a loaded '
      'destination decodes', (tester) async {
    final first = await pictureOf(tester, width: 8, height: 8);
    final second = await pictureOf(tester, width: 8, height: 2);
    final provider = ValueNotifier<ImageProvider>(ReadyPicture(first));
    await tester.pumpWidget(
      _app(
        navigator,
        _page(
          ValueListenableBuilder<ImageProvider>(
            valueListenable: provider,
            builder: (context, image, _) => SharedElement(
              tag: _tag,
              fit: BoxFit.contain,
              child: StratumImage(image: image, semanticLabel: 'Beach'),
            ),
          ),
          Alignment.bottomRight,
          _destinationSize,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    final element = tester.state<SharedElementState>(
      find.byType(SharedElement),
    );
    expect(element.landedSize, const Size(8, 8));

    final later = PendingPicture();
    provider.value = later;
    await tester.pump(_frame);
    later.arrive(second);
    await tester.pump(_frame);
    await tester.pump(const Duration(milliseconds: 400));

    expect(element.landedSize, const Size(8, 2));
  });

  testWidgets('shows the lerped corners on a flown Stratum picture', (
    tester,
  ) async {
    final source = await pictureOf(tester);
    final real = await pictureOf(tester, width: 8, height: 8);
    await tester.pumpWidget(
      _app(
        navigator,
        _page(
          SharedElement(
            tag: _tag,
            child: StratumImage(
              image: ReadyPicture(source),
              semanticLabel: 'Beach',
              customStyle: StratumMediaStyle(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          Alignment.topLeft,
          _sourceSize,
        ),
      ),
    );
    final route = _route(
      _page(
        SharedElement(
          tag: _tag,
          child: StratumImage(
            image: ReadyPicture(real),
            semanticLabel: 'Beach',
            customStyle: StratumMediaStyle(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        Alignment.bottomRight,
        _destinationSize,
      ),
    );

    navigator.currentState!.push(route);
    await _startFlight(tester);
    await _midFlight(tester);

    final radius = tester
        .widget<ClipRRect>(_clip)
        .borderRadius
        .resolve(TextDirection.ltr)
        .topLeft
        .x;
    expect(radius, closeTo(8 + 12 * _progress(tester), 0.01));
    expect(radius, inExclusiveRange(8, 20));
    expect(_progress(tester), inExclusiveRange(0.4, 0.6));
    expect(
      find.descendant(of: _flight, matching: find.byType(StratumImage)),
      findsNothing,
    );
  });

  testWidgets('morphs the crop fit through a flight', (tester) async {
    final source = await pictureOf(tester);
    await tester.pumpWidget(_app(navigator, _source(ReadyPicture(source))));
    final route = _route(
      _destination(PendingPicture(), pictureSize: const Size(4, 4)),
    );

    navigator.currentState!.push(route);
    await _startFlight(tester);
    await _midFlight(tester);

    // Cover in the source spills out of the 60 by 40 box; contain in the
    // destination holds a square of 90 inside 120 by 90.
    const cover = Rect.fromLTRB(0, -10, 60, 50);
    const contain = Rect.fromLTRB(695, 510, 785, 600);
    final drawn = tester.getRect(_flown.first);
    final progress = _progress(tester);
    expect(progress, inExclusiveRange(0.4, 0.6));
    _expectRect(drawn, Rect.lerp(cover, contain, progress)!);
    expect(drawn.width, inExclusiveRange(cover.width, contain.width));
    expect(drawn.height, inExclusiveRange(cover.height, contain.height));
  });

  testWidgets('morphs the crop alignment through a flight', (tester) async {
    final source = await pictureOf(tester);
    await tester.pumpWidget(
      _app(
        navigator,
        _source(
          ReadyPicture(source),
          fit: BoxFit.contain,
          alignment: AlignmentDirectional.centerStart,
        ),
      ),
    );
    final route = _route(
      _destination(
        PendingPicture(),
        pictureSize: const Size(4, 4),
        alignment: Alignment.centerRight,
      ),
    );

    navigator.currentState!.push(route);
    await _startFlight(tester);
    await _midFlight(tester);

    // A square of 40 holds the left of the 60 by 40 box; a square of 90 holds
    // the right of the 120 by 90 box.
    const start = Rect.fromLTRB(0, 0, 40, 40);
    const end = Rect.fromLTRB(710, 510, 800, 600);
    final progress = _progress(tester);
    expect(progress, inExclusiveRange(0.4, 0.6));
    _expectRect(tester.getRect(_flown.first), Rect.lerp(start, end, progress)!);
  });
}
