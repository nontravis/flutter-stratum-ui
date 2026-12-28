import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../display/media/fake_picture.dart';
import '../fakes/fake_stratum_theme.dart';
import '../fakes/media_ground_pictures.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _clear = Color(0x00000000);

const _side = 200.0;
const _quiet = Duration(milliseconds: 200);
const _frame = Duration(milliseconds: 16);

/// How long a picture holds still before its first reading.
const _firstQuiet = Duration(milliseconds: 130);

/// How long an animated picture shows each of its frames.
const _slowFrame = Duration(milliseconds: 300);

final MediaGroundLook _unread = _lookOf(MediaTone.unread);
final MediaGroundLook _faint = _lookOf(MediaTone.faint);
final MediaGroundLook _strong = _lookOf(MediaTone.strong);

MediaGroundLook _lookOf(MediaTone tone) =>
    mediaLookOf(tone, plateOpacity: fakeTheme.opacity.mediaPlate);

/// Records the look of each build. A test that keeps one instance sees only
/// the builds the look causes.
class _Probe extends StatelessWidget {
  const new(this.looks);

  final List<MediaGroundLook?> looks;

  @override
  Widget build(BuildContext context) {
    looks.add(MediaGround.maybeOf(context));
    return const SizedBox.expand();
  }
}

/// [probe] in a box of [size] at [offset] from the top left of the picture.
Widget _placed(
  Widget probe, {
  Offset offset = Offset.zero,
  Size size = const Size.square(40),
}) => Stack(
  clipBehavior: Clip.none,
  children: [
    Positioned(
      left: offset.dx,
      top: offset.dy,
      width: size.width,
      height: size.height,
      child: probe,
    ),
  ],
);

Widget _ground({
  required Widget media,
  required Widget child,
  double height = _side,
}) => SizedBox(
  width: _side,
  height: height,
  child: MediaGround(media: media, child: child),
);

Future<void> _pump(WidgetTester tester, Widget child) =>
    tester.pumpWidget(themedHost(child));

int _readCount(WidgetTester tester) => tester
    .widgetList<MediaGroundPicture>(find.byType(MediaGroundPicture))
    .fold(0, (reads, picture) => reads + picture.link.readCount);

/// White on its left half, black on its right, and twice as wide as the
/// ground, in a repaint boundary that [left] moves with no repaint.
class _SlidingPicture extends StatelessWidget {
  const new(this.left);

  final ValueListenable<double> left;

  static final Widget _picture = RepaintBoundary(
    child: RotatedBox(
      quarterTurns: 3,
      child: splitPicture(top: _white, bottom: _black),
    ),
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: left,
    builder: (context, value, _) => Stack(
      children: [
        Positioned(
          left: value,
          top: 0,
          width: _side * 2,
          height: _side,
          child: _picture,
        ),
      ],
    ),
  );
}

class _UnreadablePicture extends MediaGroundPicture {
  const new({required super.link, super.child});

  @override
  RenderMediaGroundPicture createRenderObject(BuildContext context) =>
      _RenderUnreadablePicture(link);
}

class _RenderUnreadablePicture extends RenderMediaGroundPicture {
  new(super.link);

  @override
  Future<ui.Image> toImage({double pixelRatio = 1.0}) =>
      Future.error(StateError('the engine refuses the pixels'));
}

class _FailingImage extends ImageProvider<_FailingImage> {
  const new();

  @override
  Future<_FailingImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _FailingImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(Future.error(StateError('no picture')));
}

/// Keeps a State, and records its look as [_Probe] does.
class _StatefulProbe extends StatefulWidget {
  const new(this.looks);

  final List<MediaGroundLook?> looks;

  @override
  State<_StatefulProbe> createState() => _StatefulProbeState();
}

class _StatefulProbeState extends State<_StatefulProbe> {
  @override
  Widget build(BuildContext context) {
    widget.looks.add(MediaGround.maybeOf(context));
    return const SizedBox.square(dimension: 40);
  }
}

final _target = LayerLink();

/// Cuts [left] off the left side.
class _LeftClip extends CustomClipper<Rect> {
  const new(this.left);

  final double left;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(left, 0, size.width, size.height);

  @override
  bool shouldReclip(_LeftClip oldClipper) => left != oldClipper.left;
}

int _semanticsNodeCount(WidgetTester tester) {
  var count = 0;
  bool visit(SemanticsNode node) {
    count++;
    node.visitChildren(visit);
    return true;
  }

  visit(tester.binding.renderViews.single.debugSemantics!);
  return count;
}

void main() {
  late List<MediaGroundLook?> looks;
  late _Probe probe;

  setUp(() {
    looks = [];
    probe = _Probe(looks);
  });

  group('the look', () {
    testWidgets('outside a ground there is no look', (tester) async {
      await _pump(tester, probe);

      expect(looks, [null]);
    });

    for (final (picture, color, name, look) in [
      ('bright', _white, 'faint', _faint),
      ('dark', _black, 'strong', _strong),
    ]) {
      testWidgets('a component on a $picture picture takes the $name look', (
        tester,
      ) async {
        await _pump(
          tester,
          _ground(media: solidPicture(color), child: _placed(probe)),
        );
        await settleMediaGround(tester);

        expect(looks.last, look);
        expect(_readCount(tester), 1);
      });
    }

    testWidgets('two components on one picture take their own look', (
      tester,
    ) async {
      final lowerLooks = <MediaGroundLook?>[];
      await _pump(
        tester,
        _ground(
          media: splitPicture(top: _white, bottom: _black),
          child: Stack(
            children: [
              _placed(probe),
              _placed(_Probe(lowerLooks), offset: const Offset(0, 150)),
            ],
          ),
        ),
      );
      await settleMediaGround(tester);

      expect(looks.last, _faint);
      expect(lowerLooks, [_unread, _strong]);
    });

    testWidgets('a checkerboard gives the strong look', (tester) async {
      await _pump(
        tester,
        _ground(
          media: checkerPicture(cell: _side / 64),
          child: _placed(probe),
        ),
      );
      await settleMediaGround(tester);

      expect(looks, [_unread, _strong]);
      expect(_readCount(tester), 1);
    });

    testWidgets("a component that hangs over the picture's edge takes the "
        'strong look', (tester) async {
      await _pump(
        tester,
        _ground(
          media: solidPicture(_white),
          child: _placed(probe, offset: const Offset(-10, 20)),
        ),
      );
      await settleMediaGround(tester);

      expect(looks, [_unread, _strong]);
      expect(_readCount(tester), 1);
    });

    testWidgets('a component over a transparent part takes the strong look', (
      tester,
    ) async {
      await _pump(
        tester,
        _ground(
          media: splitPicture(top: _clear, bottom: _white),
          child: _placed(probe),
        ),
      );
      await settleMediaGround(tester);

      expect(looks, [_unread, _strong]);
      expect(_readCount(tester), 1);
    });

    for (final (name, size, spot) in [
      ('bottom of a wide', const Size(768, 200), const Offset(100, 152)),
      ('right of a tall', const Size(200, 590), const Offset(152, 100)),
    ]) {
      testWidgets('a component 8 px from the $name bright picture takes the '
          'faint look', (tester) async {
        await _pump(
          tester,
          SizedBox.fromSize(
            size: size,
            child: MediaGround(
              media: solidPicture(_white),
              child: _placed(probe, offset: spot),
            ),
          ),
        );
        await settleMediaGround(tester);

        expect(looks.last, _faint);
      });
    }

    testWidgets('a component squeezed to nothing takes the strong look', (
      tester,
    ) async {
      await _pump(
        tester,
        _ground(
          media: solidPicture(_white),
          child: _placed(
            FittedBox(child: SizedBox.square(dimension: 40, child: probe)),
            size: Size.zero,
          ),
        ),
      );
      await settleMediaGround(tester);

      expect(looks, [_unread, _strong]);
    });
  });

  group('a picture not read', () {
    testWidgets('the first frame draws nothing', (tester) async {
      await _pump(
        tester,
        _ground(media: solidPicture(_white), child: _placed(probe)),
      );

      expect(looks, [_unread]);
    });

    testWidgets('a picture that fails to load keeps the strong look', (
      tester,
    ) async {
      await _pump(
        tester,
        _ground(
          media: const Image(image: _FailingImage()),
          child: _placed(probe),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isA<StateError>());
      await settleMediaGround(tester);

      expect(looks, [_unread, _strong]);
    });

    testWidgets('a picture whose pixels cannot be read keeps the strong look', (
      tester,
    ) async {
      final link = MediaGroundPictureLink();
      await _pump(
        tester,
        SizedBox.square(
          dimension: _side,
          child: Stack(
            children: [
              _UnreadablePicture(link: link, child: solidPicture(_white)),
              MediaGroundScope(picture: link, child: _placed(probe)),
            ],
          ),
        ),
      );
      await settleMediaGround(tester);

      expect(looks, [_unread, _strong]);
      expect(link.readCount, 1);
    });

    testWidgets('a picture that keeps painting is never read', (tester) async {
      Widget frame(int step) => _ground(
        media: solidPicture(Color(0xFFFFFFFF - step)),
        child: _placed(probe),
      );
      for (var step = 0; step < 20; step++) {
        await _pump(tester, frame(step));
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(looks, [_unread, _strong]);
      expect(_readCount(tester), 0);
    });

    testWidgets('a texture is never read', (tester) async {
      await _pump(
        tester,
        _ground(media: const Texture(textureId: 1), child: _placed(probe)),
      );
      await tester.pump(const Duration(seconds: 1));
      await settleMediaGround(tester);

      expect(looks, [_unread, _strong]);
      expect(_readCount(tester), 0);
    });

    testWidgets('a later picture is not read while something animates', (
      tester,
    ) async {
      Widget on(Color color) =>
          _ground(media: solidPicture(color), child: _placed(probe));
      await _pump(tester, on(_black));
      await settleMediaGround(tester);
      expect(_readCount(tester), 1);

      final ticking = AnimationController(
        vsync: tester,
        duration: const Duration(milliseconds: 300),
      );
      addTearDown(ticking.dispose);
      final repeating = ticking.repeat();
      await _pump(tester, on(_white));
      for (var i = 0; i < 60; i++) {
        await tester.pump(_frame);
      }
      expect(_readCount(tester), 1);

      ticking.stop();
      await expectLater(repeating.orCancel, throwsA(isA<TickerCanceled>()));
      await settleMediaGround(tester);

      expect(_readCount(tester), 2);
      expect(looks, [_unread, _strong, _faint]);
    });

    testWidgets('an open tooltip stops no read and keeps no frame '
        'coming', (tester) async {
      final portal = OverlayPortalController()..show();
      await _pump(
        tester,
        OverlayPortal.overlayChildLayoutBuilder(
          controller: portal,
          overlayChildBuilder: (_, _) => const SizedBox.shrink(),
          child: _ground(media: solidPicture(_white), child: _placed(probe)),
        ),
      );
      await settleMediaGround(tester);

      expect(looks.last, _faint);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    group('reads of grounds shown together', () {
      Widget page(Color color, {required int count}) => SingleChildScrollView(
        child: Column(
          children: [
            for (var i = 0; i < count; i++)
              _ground(media: solidPicture(color), child: _placed(probe)),
          ],
        ),
      );

      testWidgets('the first ones start four a frame', (tester) async {
        await _pump(tester, page(_white, count: 5));
        await tester.pump(_firstQuiet);
        expect(_readCount(tester), 4);

        await tester.pump();
        expect(_readCount(tester), 5);
      });

      testWidgets('the later ones start one a frame', (tester) async {
        await _pump(tester, page(_white, count: 2));
        await settleMediaGround(tester);
        await outlastLastReading(tester);
        expect(_readCount(tester), 2);

        await _pump(tester, page(_black, count: 2));
        await tester.pump(_quiet);
        expect(_readCount(tester), 3);

        await tester.pump();
        expect(_readCount(tester), 4);
      });
    });

    testWidgets('nothing is read while the list around it scrolls', (
      tester,
    ) async {
      await _pump(
        tester,
        ListView(
          children: [
            _ground(media: solidPicture(_white), child: _placed(probe)),
            const SizedBox(height: 2000),
          ],
        ),
      );
      final drag = await tester.startGesture(const Offset(400, 400));
      await drag.moveBy(const Offset(0, -30));
      await drag.moveBy(const Offset(0, -30));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(_readCount(tester), 0);

      await drag.up();
      await tester.pump();
      await settleMediaGround(tester);

      expect(_readCount(tester), 1);
      expect(looks.last, _faint);
    });
  });

  testWidgets('a list that swaps its controller during a scroll is still '
      'waited for', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final children = [
      _ground(media: solidPicture(_white), child: _placed(probe)),
      const SizedBox(height: 2000),
    ];
    await _pump(tester, ListView(children: children));
    final drag = await tester.startGesture(const Offset(400, 400));
    await drag.moveBy(const Offset(0, -30));
    await drag.moveBy(const Offset(0, -30));
    await tester.pump(_quiet);
    await tester.pump(_quiet);

    await _pump(tester, ListView(controller: scroll, children: children));
    await tester.pump(_quiet);
    expect(_readCount(tester), 0);
    await drag.up();
    await tester.pump();
    await settleMediaGround(tester);

    expect(_readCount(tester), 1);
    expect(looks.last, _faint);
  });

  group('a list in a scrolled page', () {
    /// A page that scrolls, with a carousel at its top that holds the ground.
    Widget page({ScrollController? controller}) => ListView(
      controller: controller,
      children: [
        SizedBox(
          height: _side,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _ground(media: solidPicture(_white), child: _placed(probe)),
            ],
          ),
        ),
        const SizedBox(height: 2000),
      ],
    );

    /// Starts to drag the page and keeps the finger down.
    Future<TestGesture> dragPage(WidgetTester tester) async {
      final drag = await tester.startGesture(const Offset(400, 400));
      await drag.moveBy(const Offset(0, -30));
      await drag.moveBy(const Offset(0, -30));
      return drag;
    }

    testWidgets('nothing is read while the page around the list scrolls', (
      tester,
    ) async {
      await _pump(tester, page());
      final drag = await dragPage(tester);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(_readCount(tester), 0);

      await drag.up();
      await tester.pump();
      await settleMediaGround(tester);

      expect(_readCount(tester), 1);
      expect(looks.last, _faint);
    });

    testWidgets('a page that swaps its controller during a scroll is still '
        'waited for', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await _pump(tester, page());
      final drag = await dragPage(tester);
      await tester.pump(_quiet);
      await tester.pump(_quiet);

      await _pump(tester, page(controller: scroll));
      await tester.pump(_quiet);
      expect(_readCount(tester), 0);
      await drag.up();
      await tester.pump();
      await settleMediaGround(tester);

      expect(_readCount(tester), 1);
      expect(looks.last, _faint);
    });
  });

  group('what stands in for a picture', () {
    testWidgets('a held subtree is never read, also under a nested repaint '
        'boundary', (tester) async {
      final held = MediaGroundHold(child: solidPicture(_white));
      for (final media in [held, RepaintBoundary(child: held)]) {
        await _pump(tester, _ground(media: media, child: _placed(probe)));
        await settleMediaGround(tester);

        expect(looks.last, _strong);
        expect(_readCount(tester), 0);
      }
    });

    testWidgets('a hold for an empty child ends once the child paints', (
      tester,
    ) async {
      Widget scene(Widget child) => _ground(
        media: Stack(
          children: [
            solidPicture(_white),
            MediaGroundHold(onlyWhileEmpty: true, child: child),
          ],
        ),
        child: _placed(probe),
      );
      await _pump(tester, scene(const SizedBox.expand()));
      await settleMediaGround(tester);
      expect(looks.last, _strong);
      expect(_readCount(tester), 0);

      await _pump(tester, scene(solidPicture(_white)));
      await tester.pump();
      await settleMediaGround(tester);
      expect(looks.last, _faint);
    });

    testWidgets('a ground around an Image that failed keeps the strong look', (
      tester,
    ) async {
      await _pump(
        tester,
        _ground(
          media: const StratumImage(
            image: BrokenPicture(),
            semanticLabel: 'Beach at dusk',
          ),
          child: _placed(probe, offset: const Offset(20, 20)),
        ),
      );
      await tester.pump();
      await settleMediaGround(tester);

      expect(looks.last, _strong);
      expect(_readCount(tester), 0);
    });
  });

  group('a picture that changes', () {
    for (final (name, isNested) in [
      ('', false),
      (' inside a nested boundary', true),
    ]) {
      testWidgets('a picture that fades in$name changes the look once', (
        tester,
      ) async {
        final fade = AnimationController(
          vsync: tester,
          duration: const Duration(milliseconds: 300),
        );
        addTearDown(fade.dispose);
        final picture = FadeTransition(
          opacity: fade,
          child: solidPicture(_white),
        );
        await _pump(
          tester,
          _ground(
            media: isNested ? RepaintBoundary(child: picture) : picture,
            child: _placed(probe),
          ),
        );
        final faded = fade.forward();
        while (!fade.isCompleted) {
          await tester.pump(_frame);
        }
        await faded;
        await settleMediaGround(tester);

        expect(looks, [_unread, _strong, _faint]);
        expect(_readCount(tester), 1);
      });
    }

    testWidgets('a slow animated picture is read once, then keeps the strong '
        'look', (tester) async {
      for (var step = 0; step < 10; step++) {
        await _pump(
          tester,
          _ground(
            media: solidPicture(Color(0xFFFFFFFF - step)),
            child: _placed(probe),
          ),
        );
        for (var held = Duration.zero; held < _slowFrame; held += _frame) {
          await pumpMediaGroundFrame(tester);
        }
      }

      expect(_readCount(tester), 1);
      expect(looks, [_unread, _faint, _strong]);
    });

    testWidgets('a picture swapped long after its reading is read once it '
        'held still for 200 ms', (tester) async {
      Widget on(Color color) =>
          _ground(media: solidPicture(color), child: _placed(probe));
      await _pump(tester, on(_black));
      await settleMediaGround(tester);
      await outlastLastReading(tester);

      await _pump(tester, on(_white));
      await settleMediaGround(tester);

      expect(_readCount(tester), 2);
      expect(looks.last, _faint);
    });

    testWidgets(
      'a picture swapped for a dark one turns the look strong on the next '
      'frame',
      (tester) async {
        Widget on(Color color) =>
            _ground(media: solidPicture(color), child: _placed(probe));
        await _pump(tester, on(_white));
        await settleMediaGround(tester);
        expect(looks.last, _faint);

        await _pump(tester, on(_black));
        await tester.pump();

        expect(looks.last, _strong);
      },
    );

    testWidgets(
      'a picture that slides inside a nested boundary is read again',
      (tester) async {
        final left = ValueNotifier<double>(-_side);
        addTearDown(left.dispose);
        await _pump(
          tester,
          _ground(media: _SlidingPicture(left), child: _placed(probe)),
        );
        await settleMediaGround(tester);
        final before = looks.last;

        await outlastLastReading(tester);
        left.value = -_side / 2;
        await tester.pump();
        await tester.pump();
        expect(looks.last, _strong);
        await settleMediaGround(tester);
        final halfway = looks.last;

        await outlastLastReading(tester);
        left.value = 0;
        await tester.pump();
        await tester.pump();
        expect(looks.last, _strong);
        await settleMediaGround(tester);

        expect([before, halfway, looks.last], [_strong, _faint, _faint]);
        expect(_readCount(tester), 3);
      },
    );

    testWidgets('a new size of the picture is read again', (tester) async {
      Widget sized(double height) => _ground(
        media: splitPicture(top: _white, bottom: _black),
        height: height,
        child: _placed(probe),
      );
      await _pump(tester, sized(_side));
      await settleMediaGround(tester);
      expect(looks.last, _faint);

      await outlastLastReading(tester);
      await _pump(tester, sized(60));
      await settleMediaGround(tester);

      expect(looks.last, _strong);
      expect(_readCount(tester), 2);
    });

    testWidgets('a picture that gains room round a still part is read again', (
      tester,
    ) async {
      final still = Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            width: _side,
            height: 100,
            child: RepaintBoundary(
              child: splitPicture(top: _white, bottom: _black),
            ),
          ),
        ],
      );
      Widget sized(double height) => _ground(
        media: still,
        height: height,
        child: _placed(
          probe,
          offset: const Offset(0, 60),
          size: const Size(40, 30),
        ),
      );
      await _pump(tester, sized(_side));
      await settleMediaGround(tester);

      await outlastLastReading(tester);
      await _pump(tester, sized(_side * 2));
      await settleMediaGround(tester);

      expect(looks, [_unread, _strong]);
      expect(_readCount(tester), 2);
    });

    testWidgets('a picture that turns see-through is read again', (
      tester,
    ) async {
      final picture = RepaintBoundary(child: solidPicture(_white));
      Widget at(double opacity) => _ground(
        media: Opacity(opacity: opacity, child: picture),
        child: _placed(probe),
      );
      await _pump(tester, at(0.99));
      await settleMediaGround(tester);
      expect(looks.last, _faint);

      await outlastLastReading(tester);
      await _pump(tester, at(0.3));
      await settleMediaGround(tester);

      expect(looks.last, _strong);
      expect(_readCount(tester), 2);
    });

    for (final (change, wrap) in [
      (
        'a color filter that changes',
        (Widget picture, {required bool isAfter}) => ColorFiltered(
          colorFilter: ColorFilter.mode(
            isAfter ? _black : _white,
            BlendMode.multiply,
          ),
          child: picture,
        ),
      ),
      (
        'a clip that changes',
        (Widget picture, {required bool isAfter}) => ClipRect(
          clipper: _LeftClip(isAfter ? _side / 2 : 0),
          child: picture,
        ),
      ),
      (
        'a layer link target that moves',
        (Widget picture, {required bool isAfter}) => Stack(
          children: [
            Positioned(
              left: isAfter ? _side / 2 : 0,
              top: 0,
              width: _side,
              height: _side,
              child: CompositedTransformTarget(link: _target, child: picture),
            ),
          ],
        ),
      ),
    ]) {
      testWidgets('$change over a nested boundary turns the look strong on '
          'the next frame', (tester) async {
        final picture = RepaintBoundary(child: solidPicture(_white));
        Widget at({required bool isAfter}) => _ground(
          media: wrap(picture, isAfter: isAfter),
          child: _placed(probe),
        );
        await _pump(tester, at(isAfter: false));
        await settleMediaGround(tester);
        expect(looks.last, _faint);

        await outlastLastReading(tester);
        await _pump(tester, at(isAfter: true));
        await tester.pump();
        expect(looks.last, _strong);

        await settleMediaGround(tester);
        expect(looks.last, _strong);
        expect(_readCount(tester), 2);
      });
    }

    testWidgets('a part of the picture that follows a target outside it turns '
        'the look strong when the target moves', (tester) async {
      final link = LayerLink();
      final ground = _ground(
        media: CompositedTransformFollower(
          link: link,
          child: RepaintBoundary(child: solidPicture(_white)),
        ),
        child: _placed(probe),
      );
      Widget at(double left) => SizedBox.square(
        dimension: _side,
        child: Stack(
          children: [
            Positioned(
              left: left,
              child: CompositedTransformTarget(
                link: link,
                child: const SizedBox.square(dimension: 1),
              ),
            ),
            ground,
          ],
        ),
      );
      await _pump(tester, at(0));
      await settleMediaGround(tester);
      expect(looks.last, _faint);

      await _pump(tester, at(_side / 2));
      await tester.pump();

      expect(looks.last, _strong);
    });

    testWidgets('a reading of a picture swapped since is thrown away', (
      tester,
    ) async {
      Widget on(Color color) =>
          _ground(media: solidPicture(color), child: _placed(probe));
      await _pump(tester, on(_white));
      await tester.pump(_firstQuiet);
      expect(_readCount(tester), 1);

      await _pump(tester, on(_black));
      // The snapshot and its pixels each come back in real time.
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }

      expect(looks, [_unread]);
      expect(_readCount(tester), 1);
    });

    testWidgets('removing the ground during a read raises nothing', (
      tester,
    ) async {
      await _pump(
        tester,
        _ground(media: solidPicture(_white), child: _placed(probe)),
      );
      await tester.pump(_firstQuiet);
      expect(_readCount(tester), 1);

      await _pump(tester, const SizedBox());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      expect(looks, [_unread]);
    });
  });

  group('a component that changes', () {
    testWidgets('a list that scrolls the ground keeps the look', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await _pump(
        tester,
        ListView(
          controller: scroll,
          children: [
            const SizedBox(height: 100),
            _ground(media: solidPicture(_white), child: _placed(probe)),
            const SizedBox(height: 2000),
          ],
        ),
      );
      await settleMediaGround(tester);

      scroll.jumpTo(60);
      await tester.pump();
      await settleMediaGround(tester);

      expect(looks, [_unread, _faint]);
      expect(_readCount(tester), 1);
    });

    testWidgets('a component that moves takes the look of its new place', (
      tester,
    ) async {
      final picture = splitPicture(top: _white, bottom: _black);
      Widget at(double top) => _ground(
        media: picture,
        child: _placed(probe, offset: Offset(0, top)),
      );
      await _pump(tester, at(0));
      await settleMediaGround(tester);

      await _pump(tester, at(150));
      await tester.pump();
      expect(looks, [_unread, _faint, _strong]);

      await _pump(tester, at(10));
      await tester.pump();
      expect(looks, [_unread, _faint, _strong, _faint]);
      expect(_readCount(tester), 1);
    });

    testWidgets('a component that grows takes the look of its new size', (
      tester,
    ) async {
      final picture = splitPicture(top: _white, bottom: _black);
      Widget sized(double height) => _ground(
        media: picture,
        child: _placed(probe, size: Size(40, height)),
      );
      await _pump(tester, sized(40));
      await settleMediaGround(tester);

      await _pump(tester, sized(150));
      await tester.pump();

      expect(looks, [_unread, _faint, _strong]);
      expect(_readCount(tester), 1);
    });

    testWidgets('a component moved to another ground takes its look there', (
      tester,
    ) async {
      final key = GlobalKey();
      final component = KeyedSubtree(key: key, child: probe);
      Widget grounds({required bool isOnWhite}) => SingleChildScrollView(
        child: Column(
          children: [
            for (final (color, isHere) in [
              (_white, isOnWhite),
              (_black, !isOnWhite),
            ])
              _ground(
                media: solidPicture(color),
                child: _placed(isHere ? component : const SizedBox()),
              ),
          ],
        ),
      );
      await _pump(tester, grounds(isOnWhite: true));
      await settleMediaGround(tester);
      expect(looks.last, _faint);

      await outlastLastReading(tester);
      await _pump(tester, grounds(isOnWhite: false));
      await settleMediaGround(tester);
      expect(looks.last, _strong);

      await outlastLastReading(tester);
      await _pump(tester, grounds(isOnWhite: true));
      await settleMediaGround(tester);
      expect(looks.last, _faint);

      final builds = looks.length;
      await _pump(tester, const SizedBox());
      await tester.pump();
      expect(looks, hasLength(builds));
    });

    testWidgets('a component moved to a new parent on its spot keeps its '
        'look', (tester) async {
      final picture = solidPicture(_white);
      final component = KeyedSubtree(key: GlobalKey(), child: probe);
      Widget holding(Widget child) =>
          _ground(media: picture, child: _placed(child));
      await _pump(tester, holding(component));
      await settleMediaGround(tester);

      await _pump(tester, holding(RepaintBoundary(child: component)));
      await tester.pump(_frame);

      expect(looks.skip(1), everyElement(_faint));
    });

    testWidgets(
      'removing a component from a ground that stays raises nothing',
      (tester) async {
        final picture = solidPicture(_white);
        Widget holding(Widget child) =>
            _ground(media: picture, child: _placed(child));
        await _pump(tester, holding(probe));
        await settleMediaGround(tester);

        await _pump(tester, holding(const SizedBox()));
        await tester.pump(_frame);

        expect(looks, [_unread, _faint]);
      },
    );

    testWidgets('a ground moved with its component reads on', (tester) async {
      final ground = KeyedSubtree(
        key: GlobalKey(),
        child: _ground(media: solidPicture(_white), child: _placed(probe)),
      );
      await _pump(tester, ground);
      await settleMediaGround(tester);

      await _pump(tester, Padding(padding: EdgeInsets.zero, child: ground));
      await settleMediaGround(tester);

      expect(looks.last, _faint);
    });

    testWidgets('only the component whose look changed rebuilds', (
      tester,
    ) async {
      final otherLooks = <MediaGroundLook?>[];
      final other = _Probe(otherLooks);
      final picture = splitPicture(top: _white, bottom: _black);
      Widget at(double top) => _ground(
        media: picture,
        child: Stack(
          children: [
            _placed(probe, offset: Offset(0, top)),
            _placed(other, offset: const Offset(100, 0)),
          ],
        ),
      );
      await _pump(tester, at(0));
      await settleMediaGround(tester);
      expect([looks.length, otherLooks.length], [2, 2]);

      await _pump(tester, at(150));
      await tester.pump();

      expect([looks.length, otherLooks.length], [3, 2]);
    });
  });

  group('the parts', () {
    testWidgets('a scope with no picture gives the strong look and reads '
        'nothing', (tester) async {
      final link = MediaGroundPictureLink();
      await _pump(
        tester,
        SizedBox.square(
          dimension: _side,
          child: Stack(
            children: [
              MediaGroundPicture(link: link, child: solidPicture(_white)),
              MediaGroundScope(picture: null, child: _placed(probe)),
            ],
          ),
        ),
      );
      await settleMediaGround(tester);

      expect(looks, [_strong]);
      expect(link.readCount, 0);
    });

    testWidgets('a scope and its picture placed apart read as a ground does', (
      tester,
    ) async {
      final link = MediaGroundPictureLink();
      await _pump(
        tester,
        SizedBox.square(
          dimension: _side,
          child: Stack(
            children: [
              ClipRect(
                child: MediaGroundPicture(
                  link: link,
                  child: solidPicture(_white),
                ),
              ),
              Center(
                child: MediaGroundScope(
                  picture: link,
                  child: SizedBox.square(dimension: 40, child: probe),
                ),
              ),
            ],
          ),
        ),
      );
      await settleMediaGround(tester);

      expect(looks, [_unread, _faint]);
    });

    for (final (stripLeft, name, look) in [
      (110.0, 'strong', _strong),
      (98.0, 'faint', _faint),
    ]) {
      testWidgets('a scaled component over an inset picture, a dark strip at '
          '$stripLeft, takes the $name look', (tester) async {
        final link = MediaGroundPictureLink();
        await _pump(
          tester,
          SizedBox.square(
            dimension: _side,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 20,
                  width: _side,
                  height: _side,
                  child: MediaGroundPicture(
                    link: link,
                    child: Stack(
                      children: [
                        solidPicture(_white),
                        Positioned(
                          left: stripLeft,
                          width: 4,
                          height: _side,
                          child: const ColoredBox(color: _black),
                        ),
                      ],
                    ),
                  ),
                ),
                // Its left edge lies at 110 on the picture.
                MediaGroundScope(
                  picture: link,
                  child: Transform.translate(
                    offset: const Offset(130, 20),
                    child: Transform.scale(
                      scale: 0.5,
                      alignment: Alignment.topLeft,
                      child: _placed(probe),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        await settleMediaGround(tester);

        expect(link.readCount, 1);
        expect(looks.last, look);
      });
    }

    testWidgets('a picture part whose transform cannot be inverted gives the '
        'strong look', (tester) async {
      final link = MediaGroundPictureLink();
      final picture = MediaGroundPicture(
        link: link,
        child: solidPicture(_white),
      );
      final component = MediaGroundScope(picture: link, child: _placed(probe));
      Widget scene(double scale) => SizedBox.square(
        dimension: _side,
        child: Stack(
          children: [
            Positioned.fill(
              child: Transform.scale(scale: scale, child: picture),
            ),
            Positioned.fill(child: component),
          ],
        ),
      );
      // Read first: a picture never painted is strong before the transform is
      // asked for.
      await _pump(tester, scene(1));
      await settleMediaGround(tester);
      expect(looks.last, _faint);

      await _pump(tester, scene(0));
      await tester.pump(_frame);

      expect(looks.last, _strong);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a scope whose picture is taken away turns strong', (
      tester,
    ) async {
      final link = MediaGroundPictureLink();
      Widget scope(MediaGroundPictureLink? picture) => SizedBox.square(
        dimension: _side,
        child: Stack(
          children: [
            MediaGroundPicture(link: link, child: solidPicture(_white)),
            MediaGroundScope(picture: picture, child: _placed(probe)),
          ],
        ),
      );
      await _pump(tester, scope(link));
      await settleMediaGround(tester);
      expect(looks.last, _faint);

      await _pump(tester, scope(null));

      expect(looks.last, _strong);
    });

    testWidgets('a scope that is off gives no look, also inside a ground, and '
        "turning it on keeps the child's state", (tester) async {
      final child = _StatefulProbe(looks);
      Widget scope({required bool isOn}) => _ground(
        media: solidPicture(_white),
        child: MediaGroundScope(picture: null, isOn: isOn, child: child),
      );
      await _pump(tester, scope(isOn: false));
      await settleMediaGround(tester);
      expect(looks, [null]);
      final state = tester.state(find.byType(_StatefulProbe));

      await _pump(tester, scope(isOn: true));

      expect(looks, [null, _strong]);
      expect(tester.state(find.byType(_StatefulProbe)), same(state));
    });
  });

  testWidgets('a ground at rest asks for no frame', (tester) async {
    await _pump(
      tester,
      _ground(media: solidPicture(_white), child: _placed(probe)),
    );
    await settleMediaGround(tester);

    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(_readCount(tester), 1);
  });

  testWidgets('screen reader: the ground adds no node and reads the picture '
      'first', (tester) async {
    final semantics = tester.ensureSemantics();
    final picture = Semantics(
      container: true,
      image: true,
      label: 'picture',
      child: solidPicture(_white),
    );
    final button = Align(
      alignment: Alignment.topRight,
      child: Semantics(
        container: true,
        button: true,
        label: 'close',
        child: const SizedBox.square(dimension: 40),
      ),
    );
    await _pump(
      tester,
      SizedBox.square(
        dimension: _side,
        child: Stack(children: [picture, button]),
      ),
    );
    final nodesWithoutGround = _semanticsNodeCount(tester);

    await _pump(tester, _ground(media: picture, child: button));

    expect(_semanticsNodeCount(tester), nodesWithoutGround);
    expect(
      tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label),
      ['picture', 'close'],
    );
    semantics.dispose();
  });

  testWidgets('text scale: the ground lays out at twice the text size', (
    tester,
  ) async {
    await _pump(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: _ground(
          media: solidPicture(_white),
          child: const Align(
            alignment: Alignment.topLeft,
            child: Text('Aa', style: TextStyle(fontSize: 20)),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(MediaGround)), const Size.square(_side));
    expect(tester.getSize(find.text('Aa')).height, 40);
  });

  testWidgets('right to left: the child mirrors over the picture', (
    tester,
  ) async {
    await _pump(
      tester,
      Directionality(
        textDirection: TextDirection.rtl,
        child: _ground(
          media: solidPicture(_white),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox.square(dimension: 40, child: probe),
          ),
        ),
      ),
    );
    await settleMediaGround(tester);

    expect(
      tester.getTopRight(find.byWidget(probe)),
      tester.getTopRight(find.byType(MediaGround)),
    );
    expect(looks.last, _faint);
  });

  testWidgets('contrast and labels: a button on a picture', (tester) async {
    final handle = tester.ensureSemantics();
    for (final color in [_white, _black]) {
      await _pump(
        tester,
        _ground(
          media: solidPicture(color),
          child: Center(
            child: StratumButton(
              label: 'Save',
              style: StratumButtonStyle.ghost,
              onPressed: () {},
            ),
          ),
        ),
      );
      await settleMediaGround(tester);
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.pumpWidget(const SizedBox());
    }
    handle.dispose();
  });
}
