import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:octo_image/octo_image.dart' show OctoImage;

import '../components/common/fakes/fake_stratum_theme.dart';
import '../components/display/media/fake_picture.dart';
import 'guarded_picture_fixtures.dart';

ImageProvider _handed(WidgetTester tester) =>
    tester.widget<OctoImage>(find.byType(OctoImage)).image;

/// What the guard over the handed provider draws.
ImageProvider _resized(WidgetTester tester) =>
    (_handed(tester) as GuardedImage).inner;

/// The opacity [layer] paints at: the product of the fades above it inside
/// the picture.
double _opacityOf(WidgetTester tester, Finder layer) {
  final fades = find.ancestor(
    of: layer,
    matching: find.descendant(
      of: find.byType(CoverPicture),
      matching: find.byType(FadeTransition),
    ),
  );
  return tester
      .widgetList<FadeTransition>(fades)
      .fold(1.0, (opacity, fade) => opacity * fade.opacity.value);
}

/// The share of the box no layer covers, so the ground shows through, when
/// each layer covers it alone.
double _groundShare(WidgetTester tester) {
  final layers = [
    for (final raw in tester.widgetList<RawImage>(find.byType(RawImage)))
      if (raw.image != null) find.byWidget(raw),
    find.byKey(const Key('loading')),
  ];
  return layers
      .where((layer) => layer.evaluate().isNotEmpty)
      .fold(1.0, (share, layer) => share * (1 - _opacityOf(tester, layer)));
}

/// A picture whose first load fails and whose later loads succeed.
class _FlakyPicture extends ImageProvider<_FlakyPicture> {
  new(this.image);

  final ui.Image image;
  int _loads = 0;

  @override
  Future<_FlakyPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_FlakyPicture>(this);

  @override
  ImageStreamCompleter loadImage(_FlakyPicture key, ImageDecoderCallback d) =>
      OneFrameImageStreamCompleter(
        _loads++ == 0
            ? Future<ImageInfo>.error(StateError('first load fails'))
            : SynchronousFuture<ImageInfo>(ImageInfo(image: image.clone())),
      );
}

/// A picture whose every load fails, counting each load in [loads].
class _CountedBrokenPicture extends ImageProvider<_CountedBrokenPicture> {
  new();

  static int loads = 0;

  @override
  Future<_CountedBrokenPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_CountedBrokenPicture>(this);

  @override
  ImageStreamCompleter loadImage(
    _CountedBrokenPicture key,
    ImageDecoderCallback decode,
  ) {
    loads++;
    return OneFrameImageStreamCompleter(
      Future<ImageInfo>.error(StateError('no picture')),
    );
  }
}

/// A picture whose first load fails and which drops only its own cache key
/// then, as a network picture does.
class _SelfEvictingPicture extends ImageProvider<_SelfEvictingPicture> {
  new(this.image);

  final ui.Image image;
  int loads = 0;

  @override
  Future<_SelfEvictingPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_SelfEvictingPicture>(this);

  @override
  ImageStreamCompleter loadImage(
    _SelfEvictingPicture key,
    ImageDecoderCallback decode,
  ) =>
      OneFrameImageStreamCompleter(
        loads++ == 0
            ? Future<ImageInfo>.error(StateError('first load fails'))
            : SynchronousFuture<ImageInfo>(ImageInfo(image: image.clone())),
      )..addEphemeralErrorListener(
        (_, _) => scheduleMicrotask(
          () => PaintingBinding.instance.imageCache.evict(key),
        ),
      );
}

/// A placeholder that counts each time its state starts.
class _CountedPlaceholder extends StatefulWidget {
  const new();

  static int starts = 0;

  @override
  State<_CountedPlaceholder> createState() => _CountedPlaceholderState();
}

class _CountedPlaceholderState extends State<_CountedPlaceholder> {
  @override
  void initState() {
    super.initState();
    _CountedPlaceholder.starts++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox(key: Key('loading'));
}

void main() {
  Widget boxed(Widget child) =>
      themedHost(Center(child: SizedBox.square(dimension: 100, child: child)));

  for (final fit in [BoxFit.cover, BoxFit.none]) {
    testWidgets('a picture over the decode budget is never decoded and shows '
        'the failed look under $fit', (tester) async {
      var grants = 0;
      Object? failure;

      await tester.pumpWidget(
        boxed(
          CoverPicture(
            image: overBudgetPicture(onGranted: () => grants++),
            fit: fit,
            errorBuilder: (_, error, _) {
              failure = error;
              return const SizedBox(key: Key('failed'));
            },
          ),
        ),
      );
      await letPicturesLoad(tester);

      expect(grants, 0);
      expect(failure, isA<StateError>());
      expect(find.byKey(const Key('failed')), findsOneWidget);
    });
  }

  testWidgets('a picture the header read cannot see, over the decode budget, '
      'shows the failed look', (tester) async {
    Object? failure;

    await tester.pumpWidget(
      boxed(
        CoverPicture(
          image: BytesImage(hostilePng(16000, 16000)),
          errorBuilder: (_, error, _) {
            failure = error;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await letPicturesLoad(tester);

    expect(failure, isA<StateError>());
  });

  testWidgets('an in-memory picture whose header only the engine reads shows', (
    tester,
  ) async {
    Object? failure;

    await tester.pumpWidget(
      boxed(
        CoverPicture(
          image: MemoryImage(oddGif()),
          errorBuilder: (_, error, _) {
            failure = error;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await letPicturesLoad(tester);

    expect(failure, isNull);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
  });

  testWidgets('a moving picture far larger than its box, within the decode '
      'budget, still shows', (tester) async {
    Object? failure;

    await tester.pumpWidget(
      boxed(
        CoverPicture(
          image: MemoryImage(animatedGif(2000, 2000)),
          errorBuilder: (_, error, _) {
            failure = error;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await letPicturesLoad(tester);

    expect(failure, isNull);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
  });

  testWidgets('a picture the app precached shows at its own size on the first '
      'frame, with no second load', (tester) async {
    final picture = SlowPicture(await pictureOf(tester));
    SlowPicture.loads = 0;
    picture.resolve(ImageConfiguration.empty);
    await tester.pump(picture.latency);

    await tester.pumpWidget(
      boxed(CoverPicture(image: picture, fit: BoxFit.none)),
    );

    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
    expect(SlowPicture.loads, 1);
  });

  testWidgets('a refused picture drawn at its own size leaves no entry under '
      "the picture's own key", (tester) async {
    final picture = overBudgetPicture(onGranted: () {});

    await tester.pumpWidget(
      boxed(CoverPicture(image: picture, fit: BoxFit.none)),
    );
    await letPicturesLoad(tester);

    expect(PaintingBinding.instance.imageCache.containsKey(picture), isFalse);
  });

  testWidgets('a failed picture drawn at its own size loads again on its next '
      'mount', (tester) async {
    final picture = _SelfEvictingPicture(await pictureOf(tester));
    Widget host(Key key) =>
        boxed(CoverPicture(key: key, image: picture, fit: BoxFit.none));
    await tester.pumpWidget(host(const Key('first')));
    await tester.pump();

    await tester.pumpWidget(host(const Key('second')));
    await tester.pump();

    expect(picture.loads, 2);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
  });

  testWidgets('a failed picture whose box grows fetches nothing again and '
      'keeps its failed look on every frame', (tester) async {
    final broken = _CountedBrokenPicture();
    Widget host(double width) => themedHost(
      SingleChildScrollView(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            height: width,
            child: CoverPicture(
              image: broken,
              placeholderBuilder: (_) => const SizedBox(key: Key('loading')),
              errorBuilder: (_, _, _) => const SizedBox(key: Key('failed')),
            ),
          ),
        ),
      ),
    );
    _CountedBrokenPicture.loads = 0;
    await tester.pumpWidget(host(100));
    await tester.pump();
    expect(find.byKey(const Key('failed')), findsOneWidget);

    for (var frame = 1; frame <= 10; frame++) {
      await tester.pumpWidget(host(100 + 200 * frame / 10));
      expect(find.byKey(const Key('loading')), findsNothing, reason: '$frame');
      await tester.pump();
      expect(find.byKey(const Key('failed')), findsOneWidget, reason: '$frame');
    }

    expect(_CountedBrokenPicture.loads, 1);
  });

  group('a picture that arrives after the first frame', () {
    const fade = Duration(milliseconds: 200);

    Widget host(ImageProvider picture) => themedHost(
      SizedBox.square(
        dimension: 100,
        child: CoverPicture(
          image: picture,
          fadeDuration: fade,
          placeholderBuilder: (_) => const SizedBox(key: Key('loading')),
        ),
      ),
    );

    /// Lands [arriving] over what shows, so its fade stands at its start.
    Future<void> land(WidgetTester tester, PendingPicture arriving) async {
      final image = await pictureOf(tester);
      await tester.pump();
      arriving.arrive(image);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('fades in over a placeholder that stays fully opaque, then '
        'drops it', (tester) async {
      final arriving = PendingPicture();
      await tester.pumpWidget(host(arriving));
      await land(tester, arriving);

      final loading = find.byKey(const Key('loading'));
      final pictureOpacities = <double>[];
      for (var step = 0; step < 10; step++) {
        expect(_opacityOf(tester, loading), 1, reason: 'frame $step');
        expect(_groundShare(tester), 0, reason: 'frame $step');
        pictureOpacities.add(_opacityOf(tester, find.byType(RawImage)));
        await tester.pump(fade ~/ 10);
      }

      expect(pictureOpacities.first, 0);
      expect(pictureOpacities.last, inExclusiveRange(0.9, 1));
      expect(pictureOpacities, orderedEquals([...pictureOpacities]..sort()));
      await tester.pump(fade);
      expect(loading, findsNothing);
      expect(_opacityOf(tester, find.byType(RawImage)), 1);
    });

    testWidgets('shows at once, with no fade, when the caller skips the first '
        'fade as the picture arrives', (tester) async {
      final arriving = PendingPicture();
      await tester.pumpWidget(
        themedHost(
          SizedBox.square(
            dimension: 100,
            child: CoverPicture(
              image: arriving,
              fadeDuration: fade,
              placeholderBuilder: (_) => const SizedBox(key: Key('loading')),
              skipsFirstFade: (_) => true,
            ),
          ),
        ),
      );
      await land(tester, arriving);

      expect(_opacityOf(tester, find.byType(RawImage)), 1);
      expect(find.byKey(const Key('loading')), findsNothing);
    });

    testWidgets('keeps one placeholder state from the load to the end of the '
        'fade', (tester) async {
      final arriving = PendingPicture();
      _CountedPlaceholder.starts = 0;
      await tester.pumpWidget(
        themedHost(
          SizedBox.square(
            dimension: 100,
            child: CoverPicture(
              image: arriving,
              fadeDuration: fade,
              placeholderBuilder: (_) => const _CountedPlaceholder(),
            ),
          ),
        ),
      );
      await land(tester, arriving);
      await tester.pump(fade ~/ 2);
      expect(find.byKey(const Key('loading')), findsOneWidget);
      await tester.pump(fade);

      expect(_CountedPlaceholder.starts, 1);
    });

    testWidgets('dissolves a picture it replaces when the first one comes '
        'back', (tester) async {
      final first = ReadyPicture(await pictureOf(tester));
      final second = PendingPicture();
      await tester.pumpWidget(host(first));
      await tester.pumpWidget(host(second));
      second.arrive(await pictureOf(tester));
      await tester.pump();
      await tester.pump();
      await tester.pump(fade);

      await tester.pumpWidget(host(first));
      await tester.pump();
      await tester.pump(fade ~/ 2);

      expect(find.byType(RawImage), findsNWidgets(2));
      expect(_groundShare(tester), 0);
    });

    testWidgets('dissolves the picture it replaces away over the new one', (
      tester,
    ) async {
      final shown = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(host(shown));
      final arriving = PendingPicture();
      await tester.pumpWidget(host(arriving));
      await land(tester, arriving);

      for (var step = 0; step < 10; step++) {
        expect(_groundShare(tester), 0, reason: 'frame $step');
        await tester.pump(fade ~/ 10);
      }
      await tester.pump(fade);

      expect(find.byType(RawImage), findsOneWidget);
    });
  });

  testWidgets('a picture that loads at once shows with no fade and no '
      'placeholder', (tester) async {
    final picture = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(
      themedHost(
        SizedBox.square(
          dimension: 100,
          child: CoverPicture(
            image: picture,
            fadeDuration: const Duration(milliseconds: 200),
            placeholderBuilder: (_) => const SizedBox(key: Key('loading')),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('loading')), findsNothing);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
    expect(find.byType(FadeTransition), findsNothing);
  });

  testWidgets('a picture in a row decodes to cover its box', (tester) async {
    final picture = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(
      themedHost(
        SizedBox(
          height: 90,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 160, child: CoverPicture(image: picture)),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_resized(tester), isA<CoverResizeImage>());
  });

  testWidgets('a decode box keeps the decode while the laid-out box grows', (
    tester,
  ) async {
    final picture = ReadyPicture(await pictureOf(tester));
    Widget host(double width) => themedHost(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          height: 48,
          child: CoverPicture(image: picture, decodeBox: const Size(96, 48)),
        ),
      ),
    );

    await tester.pumpWidget(host(48));
    await tester.pumpAndSettle();
    final before = _resized(tester) as CoverResizeImage;
    await tester.pumpWidget(host(96));
    await tester.pumpAndSettle();
    final after = _resized(tester) as CoverResizeImage;

    expect(before.box, const Size(96, 48));
    expect(after, before);
  });

  group('a box bounded on one side takes the picture aspect, so every fit '
      'that scales decodes that side on its ladder step', () {
    Widget widthOnly(BoxFit? fit, ImageProvider picture) => themedHost(
      SingleChildScrollView(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 100,
            child: CoverPicture(image: picture, fit: fit),
          ),
        ),
      ),
    );

    Widget heightOnly(BoxFit? fit, ImageProvider picture) => themedHost(
      SizedBox(
        height: 90,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [CoverPicture(image: picture, fit: fit)],
        ),
      ),
    );

    for (final fit in <BoxFit?>[
      BoxFit.cover,
      BoxFit.fill,
      BoxFit.contain,
      BoxFit.scaleDown,
      null,
      BoxFit.fitWidth,
      BoxFit.fitHeight,
    ]) {
      testWidgets('$fit bounded in width decodes the width', (tester) async {
        final picture = ReadyPicture(await pictureOf(tester));
        await tester.pumpWidget(widthOnly(fit, picture));

        final handed = _resized(tester) as ResizeImage;
        expect(handed.imageProvider, same(picture));
        expect(handed.policy, ResizeImagePolicy.fit);
        expect(handed.width, inInclusiveRange(300, 300 * 1.125));
        expect(handed.height, isNull);
      });

      testWidgets('$fit bounded in height decodes the height', (tester) async {
        final picture = ReadyPicture(await pictureOf(tester));
        await tester.pumpWidget(heightOnly(fit, picture));

        final handed = _resized(tester) as ResizeImage;
        expect(handed.imageProvider, same(picture));
        expect(handed.policy, ResizeImagePolicy.fit);
        expect(handed.height, inInclusiveRange(270, 270 * 1.125));
        expect(handed.width, isNull);
      });
    }

    testWidgets('BoxFit.none draws at the picture size, so it decodes the '
        'provider as it is on either side', (tester) async {
      final picture = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(widthOnly(BoxFit.none, picture));
      expect(_handed(tester), GuardedImage(picture));

      await tester.pumpWidget(heightOnly(BoxFit.none, picture));
      expect(_handed(tester), GuardedImage(picture));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a box that grows only in height loads a picture about six '
      'times, not once a frame', (tester) async {
    final picture = SlowPicture(await pictureOf(tester));
    Widget host(double height) => themedHost(
      SingleChildScrollView(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: height,
            child: CoverPicture(image: picture),
          ),
        ),
      ),
    );
    await tester.pumpWidget(host(200));
    await tester.pump(const Duration(seconds: 1));
    SlowPicture.loads = 0;

    for (var frame = 1; frame <= 30; frame++) {
      await tester.pumpWidget(host(200 + 200 * frame / 30));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(seconds: 1));

    expect(SlowPicture.loads, lessThanOrEqualTo(6));
    expect(
      tester
          .widgetList<RawImage>(find.byType(RawImage))
          .any((raw) => raw.image != null),
      isTrue,
    );
  });

  group('a fit-inside picture', () {
    Widget host(double width, double height, ImageProvider picture) =>
        themedHost(
          SingleChildScrollView(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                height: height,
                child: CoverPicture(image: picture, fit: BoxFit.contain),
              ),
            ),
          ),
        );

    bool painted(WidgetTester tester) => tester
        .widgetList<RawImage>(find.byType(RawImage))
        .any((raw) => raw.image != null);

    testWidgets('decodes inside its box on a ladder step', (tester) async {
      final picture = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(host(100, 100, picture));

      final handed = _resized(tester) as ResizeImage;
      expect(handed.policy, ResizeImagePolicy.fit);
      expect(handed.imageProvider, same(picture));
      expect(handed.width, greaterThanOrEqualTo(100 * 3));
      expect(handed.width, lessThanOrEqualTo(100 * 3 * 1.125));
    });

    testWidgets('a box that grows loads a picture about twelve times and '
        'never blanks', (tester) async {
      final picture = SlowPicture(await pictureOf(tester));
      await tester.pumpWidget(host(300, 200, picture));
      await tester.pump(const Duration(seconds: 1));
      SlowPicture.loads = 0;

      var blankFrames = 0;
      for (var frame = 1; frame <= 30; frame++) {
        await tester.pumpWidget(
          host(300 + 300 * frame / 30, 200 + 200 * frame / 30, picture),
        );
        await tester.pump(const Duration(milliseconds: 16));
        if (!painted(tester)) blankFrames++;
      }
      await tester.pump(const Duration(seconds: 1));

      // Each side steps on its own ladder, so a fixed-ratio resize crosses
      // about twice the steps.
      expect(SlowPicture.loads, lessThanOrEqualTo(12));
      expect(blankFrames, 0);
    });

    testWidgets('a box that shrinks keeps its decode and loads nothing', (
      tester,
    ) async {
      final picture = SlowPicture(await pictureOf(tester));
      await tester.pumpWidget(host(400, 400, picture));
      await tester.pump(const Duration(seconds: 1));
      SlowPicture.loads = 0;

      await tester.pumpWidget(host(200, 200, picture));
      await tester.pump(const Duration(seconds: 1));

      expect(SlowPicture.loads, 0);
    });

    testWidgets('a new picture keeps the one shown until it arrives', (
      tester,
    ) async {
      final first = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(host(100, 100, first));
      await tester.pump();
      expect(painted(tester), isTrue);

      await tester.pumpWidget(host(100, 100, PendingPicture()));
      await tester.pump();

      expect(painted(tester), isTrue);
    });

    testWidgets('a box with no bound paints from the provider as it is', (
      tester,
    ) async {
      final picture = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(
        themedHost(
          UnconstrainedBox(
            child: CoverPicture(image: picture, fit: BoxFit.contain),
          ),
        ),
      );

      expect(_handed(tester), GuardedImage(picture));
      expect(tester.takeException(), isNull);
    });
  });

  group('the decode of each fit holds what the fit draws', () {
    Widget host(BoxFit? fit, ImageProvider picture) => themedHost(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 100,
          height: 60,
          child: CoverPicture(image: picture, fit: fit),
        ),
      ),
    );

    // A fit that stretches the picture to the box decodes to cover both sides,
    // and a fit that fixes one side decodes that side alone.
    for (final (fit, kind) in <(BoxFit?, String)>[
      (BoxFit.fill, 'covers'),
      (BoxFit.fitWidth, 'width'),
      (BoxFit.fitHeight, 'height'),
      (BoxFit.none, 'intrinsic'),
      (BoxFit.scaleDown, 'inside'),
      (null, 'inside'),
    ]) {
      testWidgets('$fit decodes $kind', (tester) async {
        final picture = ReadyPicture(await pictureOf(tester));
        await tester.pumpWidget(host(fit, picture));

        final handed = _resized(tester);
        switch (kind) {
          case 'covers':
            expect(handed, isA<CoverResizeImage>());
          case 'width':
            expect((handed as ResizeImage).width, isNotNull);
            expect(handed.height, isNull);
          case 'height':
            expect((handed as ResizeImage).height, isNotNull);
            expect(handed.width, isNull);
          case 'intrinsic':
            expect(handed, same(picture));
          default:
            expect((handed as ResizeImage).width, isNotNull);
            expect(handed.height, isNotNull);
        }
      });
    }
  });

  group('the picture draws at medium quality', () {
    for (final fit in [BoxFit.cover, BoxFit.contain]) {
      testWidgets('under $fit', (tester) async {
        final picture = ReadyPicture(await pictureOf(tester));
        await tester.pumpWidget(
          themedHost(
            SizedBox.square(
              dimension: 100,
              child: CoverPicture(image: picture, fit: fit),
            ),
          ),
        );

        expect(
          tester.widget<OctoImage>(find.byType(OctoImage)).filterQuality,
          FilterQuality.medium,
        );
      });
    }
  });

  testWidgets('a picture that failed and then loaded keeps showing when a new '
      'picture arrives', (tester) async {
    final flaky = _FlakyPicture(
      await pictureOf(tester, width: 400, height: 400),
    );
    Widget host(double width, ImageProvider picture) => themedHost(
      SingleChildScrollView(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            height: width,
            child: CoverPicture(
              image: picture,
              placeholderBuilder: (_) => const SizedBox(key: Key('loading')),
              errorBuilder: (_, _, _) => const SizedBox(key: Key('failed')),
            ),
          ),
        ),
      ),
    );
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(100, flaky));
    await tester.pump();
    expect(find.byKey(const Key('failed')), findsOneWidget);

    // A new pixel density asks for a new decode, which loads this time.
    tester.view.devicePixelRatio = tester.view.devicePixelRatio * 2;
    await tester.pumpWidget(host(100, flaky));
    await tester.pump();
    await tester.pump();
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);

    await tester.pumpWidget(host(100, PendingPicture()));
    await tester.pump();

    expect(find.byKey(const Key('loading')), findsNothing);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
  });
}
