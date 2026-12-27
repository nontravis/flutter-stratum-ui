import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show SynchronousFuture, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Duration _midFlight = Duration(milliseconds: 40);

Finder get _subject => find.byType(StratumMediaPreview);
Finder get _surface => find.byType(MediaPreviewSurface);
Finder get _viewer => find.byType(MediaViewer);
Finder get _flight => find.byType(SharedElementFlightView);

MediaViewerFile _file(String name, {String? mimeType, String content = 'x'}) =>
    MediaViewerFile.bytes(
      Uint8List.fromList(content.codeUnits),
      name: name,
      mimeType: mimeType,
    );

double _groundAlpha(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find
          .descendant(of: _viewer, matching: find.byType(ContainerLayout))
          .first,
    )
    .style!
    .backgroundColor!
    .a;

/// The opacity every fading layer above [element] leaves it.
double _shownOpacity(Element element) {
  var opacity = 1.0;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is Opacity) opacity *= widget.opacity;
    if (widget is FadeTransition) opacity *= widget.opacity.value;
    if (widget is MediaViewerItemFade) opacity *= widget.opacity.value;
    return true;
  });
  return opacity;
}

Future<MediaViewerFile> _pngFile(WidgetTester tester) async {
  final image = await pictureOf(tester);
  late final Uint8List bytes;
  await tester.runAsync(() async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = data!.buffer.asUint8List();
  });
  return MediaViewerFile.bytes(bytes, name: 'photo.png');
}

Future<MediaViewerItem> _image(WidgetTester tester) async =>
    MediaViewerItem.image(ReadyPicture(await pictureOf(tester)));

Future<void> _pumpApp(
  WidgetTester tester,
  Widget home, {
  bool reducesMotion = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) {
        final themed = StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        );
        return reducesMotion
            ? MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: themed,
              )
            : themed;
      },
      home: Scaffold(body: Center(child: home)),
    ),
  );
  await tester.pump();
}

Widget _sized(Widget child) => SizedBox(width: 100, child: child);

/// The route's first frame, then the one that draws the flight.
Future<void> _startFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

Future<void> _tapOpen(WidgetTester tester, [Finder? finder]) async {
  await tester.tap(finder ?? _subject);
  await _startFrames(tester);
}

Future<void> _close(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await _startFrames(tester);
}

/// A picture that loads at once until [pending] is set, then when it completes.
class _ReloadingPicture extends ImageProvider<_ReloadingPicture> {
  new(this.image);

  final ui.Image image;
  Completer<ImageInfo>? pending;

  @override
  Future<_ReloadingPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_ReloadingPicture>(this);

  @override
  ImageStreamCompleter loadImage(
    _ReloadingPicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    pending?.future ??
        SynchronousFuture<ImageInfo>(ImageInfo(image: image.clone())),
  );
}

/// Opens a preview, replaces it with one whose picture is still loading, and
/// closes the viewer. Returns the picture and the finder of the pictures the
/// preview draws.
Future<(_ReloadingPicture, Finder)> _closeOntoAReload(
  WidgetTester tester,
) async {
  final picture = _ReloadingPicture(await pictureOf(tester));
  final generation = ValueNotifier(0);
  addTearDown(generation.dispose);
  await _pumpApp(
    tester,
    ValueListenableBuilder(
      valueListenable: generation,
      builder: (_, value, _) => _sized(
        StratumMediaPreview(
          key: ValueKey(value),
          item: MediaViewerItem.image(picture, tag: 'a'),
        ),
      ),
    ),
  );
  await _tapOpen(tester);
  await tester.pumpAndSettle();
  picture.pending = Completer<ImageInfo>();
  imageCache
    ..clear()
    ..clearLiveImages();
  generation.value++;
  await tester.pump();
  await _close(tester);
  // The shimmer of the picture still loading never settles.
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
  final drawn = find.descendant(
    of: _subject,
    matching: find.byWidgetPredicate(
      (widget) => widget is RawImage && widget.image != null,
    ),
  );
  return (picture, drawn);
}

/// The scaled rect [finder]'s box draws at.
Rect _drawnRect(WidgetTester tester, Finder finder) {
  final box = tester.renderObject<RenderBox>(finder);
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
}

/// Pumps to the last frame the flight draws, running [check] on it.
Future<void> _pumpToLastFrame(WidgetTester tester, VoidCallback check) async {
  for (var frame = 0; frame < 500 && _flight.evaluate().isNotEmpty; frame++) {
    check();
    await tester.pump(const Duration(milliseconds: 1));
  }
}

/// The drawn rect of every clip between [finder] and the root.
List<Rect> _clipsOf(WidgetTester tester, Finder finder) => tester
    .elementList(
      find.ancestor(
        of: finder,
        matching: find.byWidgetPredicate(
          (widget) => widget is ClipRRect || widget is ClipRect,
        ),
      ),
    )
    .map((element) {
      final box = element.renderObject! as RenderBox;
      return MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
    })
    .toList();

Matcher _covers(Rect inner) => predicate<Rect>(
  (outer) => outer.intersect(inner) == inner,
  'covers $inner',
);

/// Opens the preview, then closes it; returns the rects [flown] draws at in the
/// first frame of the open and the last frame of the close.
Future<(Rect, Rect)> _endsOfFlight(WidgetTester tester, Finder flown) async {
  await _tapOpen(tester);
  final first = _drawnRect(tester, flown);
  await tester.pumpAndSettle();
  await _close(tester);
  var last = _drawnRect(tester, flown);
  for (var frame = 0; frame < 500 && _flight.evaluate().isNotEmpty; frame++) {
    last = _drawnRect(tester, flown);
    await tester.pump(const Duration(milliseconds: 1));
  }
  return (first, last);
}

void main() {
  testWidgets('a tap opens the viewer on the one item', (tester) async {
    await _pumpApp(
      tester,
      _sized(StratumMediaPreview(item: await _image(tester))),
    );

    await _tapOpen(tester);
    await tester.pumpAndSettle();

    expect(tester.widget<MediaViewer>(_viewer).items, hasLength(1));
  });

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets(
      'keyboard and focus: ${key.keyLabel} opens the viewer, and its close '
      'returns focus',
      (tester) async {
        await _pumpApp(
          tester,
          _sized(StratumMediaPreview(item: await _image(tester))),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focused = FocusManager.instance.primaryFocus;

        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(_viewer, findsOneWidget);

        await _close(tester);
        await tester.pumpAndSettle();
        expect(_viewer, findsNothing);
        expect(FocusManager.instance.primaryFocus, same(focused));
      },
    );
  }

  testWidgets('onPressed runs in place of the viewer', (tester) async {
    var calls = 0;
    await _pumpApp(
      tester,
      _sized(
        StratumMediaPreview(
          item: await _image(tester),
          onPressed: () => calls++,
        ),
      ),
    );

    await _tapOpen(tester);
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(_viewer, findsNothing);
  });

  testWidgets('opensViewer false: Tab skips it, a press shows no tint, and it '
      'reads as an image', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(
      tester,
      _sized(
        StratumMediaPreview(
          item: await _image(tester),
          semanticLabel: 'Team lunch',
          opensViewer: false,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focus = FocusManager.instance.primaryFocus!.context;
    expect(focus?.findAncestorWidgetOfExactType<StratumMediaPreview>(), isNull);

    final finger = await tester.startGesture(tester.getCenter(_subject));
    await tester.pumpAndSettle();
    final press = StratumTheme.of(tester.element(_surface)).color.state.press;
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == press,
      ),
      findsNothing,
    );
    await finger.up();
    await tester.pumpAndSettle();

    expect(_viewer, findsNothing);
    expect(
      tester.getSemantics(_surface),
      matchesSemantics(isImage: true, label: 'Team lunch'),
    );
    semantics.dispose();
  });

  testWidgets('opensViewer false: a forced hovered or pressed state draws no '
      'tint', (tester) async {
    for (final state in [FullWidgetState.hovered, FullWidgetState.pressed]) {
      await tester.pumpWidget(
        themedHost(
          _sized(
            StratumMediaPreview(
              item: const MediaViewerItem.image(BrokenPicture()),
              semanticLabel: 'a',
              opensViewer: false,
              state: state,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final colors = StratumTheme.of(tester.element(_surface)).color.state;
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox &&
              (widget.color == colors.hover || widget.color == colors.press),
        ),
        findsNothing,
        reason: '$state',
      );
    }
  });

  test('onPressed beside opensViewer false asserts', () {
    expect(
      () => StratumMediaPreview(
        item: const MediaViewerItem.image(BrokenPicture()),
        opensViewer: false,
        onPressed: () {},
      ),
      throwsAssertionError,
    );
  });

  testWidgets('a preview that does not open asserts with no name', (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(
        _sized(
          const StratumMediaPreview(
            item: MediaViewerItem.image(BrokenPicture()),
            opensViewer: false,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('two quick taps open one viewer', (tester) async {
    await _pumpApp(
      tester,
      _sized(StratumMediaPreview(item: await _image(tester))),
    );
    final center = tester.getCenter(_subject);

    await tester.tapAt(center);
    await tester.pump();
    await tester.tapAt(center);
    await tester.pumpAndSettle();

    expect(_viewer, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an item with no tag flies into the viewer and back', (
    tester,
  ) async {
    final logs = <String>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
    addTearDown(() => debugPrint = print);
    await _pumpApp(
      tester,
      _sized(StratumMediaPreview(item: await _image(tester))),
    );

    await _tapOpen(tester);
    await tester.pump(_midFlight);
    expect(_flight, findsOneWidget);
    await tester.pumpAndSettle();

    await _close(tester);
    await tester.pump(_midFlight);
    expect(_flight, findsOneWidget);
    await tester.pumpAndSettle();
    debugPrint = print;
    expect(logs, isEmpty);
  });

  testWidgets('two previews of one untagged item share a screen and both fly', (
    tester,
  ) async {
    final item = await _image(tester);
    await _pumpApp(
      tester,
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _sized(StratumMediaPreview(item: item)),
          _sized(StratumMediaPreview(item: item)),
        ],
      ),
    );

    for (final preview in [_subject.first, _subject.last]) {
      await _tapOpen(tester, preview);
      await tester.pump(_midFlight);
      expect(_flight, findsOneWidget);
      await tester.pumpAndSettle();
      await _close(tester);
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('a file with no cover and no tag flies its mark into the '
      'viewer and back', (tester) async {
    await _pumpApp(
      tester,
      _sized(
        StratumMediaPreview(item: MediaViewerItem.file(_file('report.zip'))),
      ),
    );
    final mark = find.descendant(of: _flight, matching: find.byType(FileMark));

    await _tapOpen(tester);
    await tester.pump(_midFlight);
    expect(mark, findsOneWidget);
    await tester.pumpAndSettle();

    await _close(tester);
    await tester.pump(_midFlight);
    expect(mark, findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final entry in {
    'a text file': () => _file('notes.txt', content: 'Title'),
    'an audio file with no cover': () => _file('song.mp3'),
    'an image file with no cover': null,
  }.entries) {
    testWidgets('${entry.key} fades into the viewer and back, and nothing '
        'flies', (tester) async {
      final file = entry.value?.call() ?? await _pngFile(tester);
      await _pumpApp(
        tester,
        _sized(StratumMediaPreview(item: MediaViewerItem.file(file))),
      );

      await _tapOpen(tester);
      await tester.pump(_midFlight);
      expect(_flight, findsNothing);
      await tester.pumpAndSettle();
      expect(_viewer, findsOneWidget);

      await _close(tester);
      await tester.pump(_midFlight);
      expect(_flight, findsNothing);
      await tester.pumpAndSettle();
      expect(_viewer, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets("a text file's content fades with the ground on the open and "
      'the close', (tester) async {
    await _pumpApp(
      tester,
      _sized(
        StratumMediaPreview(
          item: MediaViewerItem.file(_file('notes.txt', content: 'Title')),
        ),
      ),
    );
    final content = find.descendant(of: _viewer, matching: find.text('Title'));

    await _tapOpen(tester);
    final duration = ModalRoute.of(tester.element(_viewer))!.transitionDuration;
    double expectTogether(String at) {
      final ground = _groundAlpha(tester);
      expect(
        _shownOpacity(tester.element(content)),
        closeTo(ground, 0.01),
        reason: at,
      );
      return ground;
    }

    expect(expectTogether('first frame'), 0);
    await tester.pump(duration ~/ 3);
    expect(expectTogether('one third'), inExclusiveRange(0, 1));
    await tester.pump(duration ~/ 3);
    expect(expectTogether('two thirds'), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(expectTogether('at rest'), 1);

    await _close(tester);
    await tester.pump(duration ~/ 2);
    expect(_flight, findsNothing);
    expect(expectTogether('middle of the close'), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();

    await _tapOpen(tester);
    await tester.pump(duration ~/ 2);
    final before = expectTogether('middle of the open');
    await _close(tester);
    expect(expectTogether('the close starts'), closeTo(before, 0.01));
    await tester.pump(duration ~/ 4);
    expect(expectTogether('closing from the middle'), lessThan(before));
    await tester.pumpAndSettle();
  });

  testWidgets("a text file's lines stay whole and in place through the open "
      'and the close', (tester) async {
    await _pumpApp(
      tester,
      _sized(
        StratumMediaPreview(
          item: MediaViewerItem.file(_file('notes.txt', content: 'Title\nb')),
        ),
      ),
    );
    final lines = find.descendant(
      of: _subject,
      matching: find.textContaining('Title'),
    );
    final box = tester.getRect(_surface);
    final rest = _drawnRect(tester, lines);

    void expectAtRest(String at) {
      expect(_drawnRect(tester, lines), rest, reason: at);
      expect(_clipsOf(tester, lines), everyElement(_covers(box)), reason: at);
      for (final fade in tester.widgetList<FadeTransition>(
        find.ancestor(of: lines, matching: find.byType(FadeTransition)),
      )) {
        expect(fade.opacity.value, 1, reason: at);
      }
      expect(
        find.descendant(of: _flight, matching: find.textContaining('Title')),
        findsNothing,
        reason: at,
      );
    }

    await _tapOpen(tester);
    expectAtRest('first frame of the open');
    await tester.pump(_midFlight);
    expectAtRest('middle of the open');
    await _pumpToLastFrame(
      tester,
      () => expectAtRest('last frame of the open'),
    );
    await tester.pumpAndSettle();
    await _close(tester);
    expectAtRest('first frame of the close');
    await tester.pump(_midFlight);
    expectAtRest('middle of the close');
    await _pumpToLastFrame(
      tester,
      () => expectAtRest('last frame of the close'),
    );
  });

  testWidgets('a picture that loads late fades in over an empty box', (
    tester,
  ) async {
    final picture = PendingPicture();
    await tester.pumpWidget(
      themedHost(
        _sized(StratumMediaPreview(item: MediaViewerItem.image(picture))),
      ),
    );

    picture.arrive(await pictureOf(tester));
    await tester.idle();
    await tester.pump();
    await tester.pump(_midFlight);

    final fade = find.ancestor(
      of: find.byType(RawImage),
      matching: find.byType(FadeTransition),
    );
    expect(
      tester.widget<FadeTransition>(fade.first).opacity.value,
      lessThan(1),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('a video with no tag flies its picture from the preview and '
      'back', (tester) async {
    final image = await _image(tester);
    await _pumpApp(
      tester,
      _sized(StratumMediaPreview(item: MediaViewerItem.video(image.picture!))),
    );
    final at = tester.getRect(_subject);

    final (first, last) = await _endsOfFlight(
      tester,
      find.descendant(of: _flight, matching: find.byType(ClipRRect)).first,
    );

    expect(first, rectMoreOrLessEquals(at, epsilon: 0.5));
    expect(last, rectMoreOrLessEquals(at, epsilon: 0.5));
  });

  testWidgets('the flight of a file mark starts with no rounded corner', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _sized(
        StratumMediaPreview(item: MediaViewerItem.file(_file('report.zip'))),
      ),
    );

    await _tapOpen(tester);

    final clip = tester.widget<ClipRRect>(
      find.descendant(of: _flight, matching: find.byType(ClipRRect)).first,
    );
    expect(clip.borderRadius.resolve(TextDirection.ltr), BorderRadius.zero);
    await tester.pumpAndSettle();
  });

  testWidgets("the flight starts from the preview's rounded corners", (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _sized(StratumMediaPreview(item: await _image(tester))),
    );
    final radius = StratumTheme.of(tester.element(_subject)).radius.md;

    await _tapOpen(tester);

    final clip = tester.widget<ClipRRect>(
      find.descendant(of: _flight, matching: find.byType(ClipRRect)).first,
    );
    final progress = tester
        .widget<SharedElementFlightView>(_flight)
        .progress
        .value;
    expect(
      clip.borderRadius.resolve(TextDirection.ltr).topLeft.x,
      closeTo(radius * (1 - progress), 0.5),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('the flown picture stays until the preview shows its own on '
      'close', (tester) async {
    final (picture, drawn) = await _closeOntoAReload(tester);
    expect(drawn, findsOneWidget);

    picture.pending!.complete(ImageInfo(image: picture.image.clone()));
    await tester.idle();
    await tester.pump();
    expect(drawn, findsNWidgets(2), reason: 'its own picture and the copy');
    final fade = find.ancestor(
      of: drawn.first,
      matching: find.byType(FadeTransition),
    );
    expect(
      tester.widget<FadeTransition>(fade.first).opacity.value,
      1,
      reason: 'the crossfade from the flown picture is the only fade',
    );
    await tester.pumpAndSettle();
    expect(drawn, findsOneWidget, reason: 'the flown copy is gone');
  });

  testWidgets('the flown picture leaves when the preview fails to load its own '
      'on close', (tester) async {
    final (picture, drawn) = await _closeOntoAReload(tester);
    expect(drawn, findsOneWidget);

    picture.pending!.completeError(StateError('no picture'));
    await tester.pumpAndSettle();

    expect(drawn, findsNothing);
  });

  for (final (source, app, platform) in [
    ('app', true, false),
    ('platform', false, true),
  ]) {
    testWidgets('reduced motion: with $source reduced motion an open fades and '
        'flies nothing', (tester) async {
      if (platform) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      await _pumpApp(
        tester,
        _sized(StratumMediaPreview(item: await _image(tester))),
        reducesMotion: app,
      );

      await _tapOpen(tester);
      await tester.pump(_midFlight);

      expect(_viewer, findsOneWidget);
      expect(_flight, findsNothing);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a preview removed while the viewer shows closes with no error', (
    tester,
  ) async {
    final item = await _image(tester);
    final isShown = ValueNotifier(true);
    addTearDown(isShown.dispose);
    await _pumpApp(
      tester,
      ValueListenableBuilder(
        valueListenable: isShown,
        builder: (_, shown, _) => shown
            ? _sized(StratumMediaPreview(item: item))
            : const SizedBox.shrink(),
      ),
    );
    await _tapOpen(tester);
    await tester.pumpAndSettle();

    isShown.value = false;
    await tester.pump();
    await _close(tester);
    await tester.pumpAndSettle();

    expect(_viewer, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen reader: the button names the real kind', (tester) async {
    final semantics = tester.ensureSemantics();
    final picture = ReadyPicture(await pictureOf(tester));
    final cases = <String, StratumMediaPreview>{
      'Open picture, Team lunch': StratumMediaPreview(
        item: MediaViewerItem.image(picture),
        semanticLabel: 'Team lunch',
      ),
      'Open file, plan.pdf': StratumMediaPreview(
        item: MediaViewerItem.file(_file('plan.pdf'), cover: picture),
      ),
      'Open audio, song.mp3': StratumMediaPreview(
        item: MediaViewerItem.file(_file('song.mp3')),
      ),
      'Open video, clip.mp4': StratumMediaPreview(
        item: MediaViewerItem.file(_file('clip.mp4')),
      ),
      'Open picture': StratumMediaPreview(item: MediaViewerItem.image(picture)),
      'Open video': StratumMediaPreview(item: MediaViewerItem.video(picture)),
      'Open audio': StratumMediaPreview(
        item: MediaViewerItem.file(_file('', mimeType: 'audio/mpeg')),
      ),
      'Open file': StratumMediaPreview(item: MediaViewerItem.file(_file(''))),
    };

    for (final MapEntry(:key, :value) in cases.entries) {
      await tester.pumpWidget(themedHost(_sized(value)));

      expect(
        tester.getSemantics(_surface),
        matchesSemantics(
          label: key,
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
        reason: key,
      );
    }
    semantics.dispose();
  });

  testWidgets('openLabel replaces the whole phrase', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themedHost(
        _sized(
          const StratumMediaPreview(
            item: MediaViewerItem.image(BrokenPicture()),
            semanticLabel: 'Lunch',
            openLabel: 'See the menu',
          ),
        ),
      ),
    );

    expect(tester.getSemantics(_surface).label, 'See the menu');
    semantics.dispose();
  });

  testWidgets('mouse cursor: the tap cursor when it opens, the arrow when it '
      'does not', (tester) async {
    final picture = ReadyPicture(await pictureOf(tester));
    for (final (opens, cursor) in [
      (true, enabledTapCursor),
      (false, SystemMouseCursors.basic),
    ]) {
      await tester.pumpWidget(
        themedHost(
          withCursorSentinel(
            _sized(
              StratumMediaPreview(
                item: MediaViewerItem.image(picture),
                semanticLabel: 'a',
                opensViewer: opens,
              ),
            ),
          ),
        ),
      );

      expect(
        await cursorAt(tester, tester.getCenter(_subject)),
        cursor,
        reason: 'opens $opens',
      );
    }
  });

  testWidgets('pointer and drag: one tap opens it with no path', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _sized(StratumMediaPreview(item: await _image(tester))),
    );

    await tester.tap(_subject);
    await tester.pumpAndSettle();

    expect(_viewer, findsOneWidget);
  });

  testWidgets('target size: the preview is its own target on each platform', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(
      tester,
      _sized(
        const StratumMediaPreview(
          item: MediaViewerItem.image(BrokenPicture()),
          semanticLabel: 'a',
        ),
      ),
    );

    expect(tester.getSemantics(_surface).rect.size, tester.getSize(_subject));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    semantics.dispose();
  }, variant: TargetPlatformVariant.all());

  for (final side in [24.0, 32.0]) {
    testWidgets(
      'target size: a $side px preview keeps its drawn size and grows its '
      'target to the platform size',
      (tester) async {
        final semantics = tester.ensureSemantics();
        // The web minimum is 24 px, which both sides meet, so none grows.
        final target = kIsWeb
            ? side
            : defaultTargetPlatform == TargetPlatform.iOS
            ? 44.0
            : 48.0;
        var presses = 0;
        final picture = ReadyPicture(await pictureOf(tester));
        await _pumpApp(
          tester,
          StratumMediaPreview(
            item: MediaViewerItem.image(picture),
            semanticLabel: 'a',
            customWidth: side,
            onPressed: () => presses++,
          ),
        );

        expect(tester.getSize(_surface), Size.square(side));
        expect(tester.getSize(_subject), Size.square(target));
        expect(tester.getSemantics(_surface).rect.size, Size.square(target));
        await tester.tapAt(
          tester.getCenter(_surface) + Offset(side / 2 + 3, 0),
        );
        await tester.pump();
        expect(presses, kIsWeb ? 0 : 1);
        semantics.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );
  }

  testWidgets('target size: a preview that does not open grows nothing', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      const StratumMediaPreview(
        item: MediaViewerItem.image(BrokenPicture()),
        semanticLabel: 'a',
        customWidth: 24,
        opensViewer: false,
      ),
    );

    expect(tester.getSize(_subject), const Size.square(24));
  });
}
