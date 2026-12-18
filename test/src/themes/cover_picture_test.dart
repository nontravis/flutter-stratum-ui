import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:octo_image/octo_image.dart' show OctoImage;

import '../components/common/fakes/fake_stratum_theme.dart';
import '../components/display/media/fake_picture.dart';

ImageProvider _handed(WidgetTester tester) =>
    tester.widget<OctoImage>(find.byType(OctoImage)).image;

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

void main() {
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

    expect(_handed(tester), isA<CoverResizeImage>());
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
    final before = _handed(tester) as CoverResizeImage;
    await tester.pumpWidget(host(96));
    await tester.pumpAndSettle();
    final after = _handed(tester) as CoverResizeImage;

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

        final handed = _handed(tester) as ResizeImage;
        expect(handed.imageProvider, same(picture));
        expect(handed.policy, ResizeImagePolicy.fit);
        expect(handed.width, inInclusiveRange(300, 300 * 1.125));
        expect(handed.height, isNull);
      });

      testWidgets('$fit bounded in height decodes the height', (tester) async {
        final picture = ReadyPicture(await pictureOf(tester));
        await tester.pumpWidget(heightOnly(fit, picture));

        final handed = _handed(tester) as ResizeImage;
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
      expect(_handed(tester), same(picture));

      await tester.pumpWidget(heightOnly(BoxFit.none, picture));
      expect(_handed(tester), same(picture));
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

      final handed = _handed(tester) as ResizeImage;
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

      expect(_handed(tester), same(picture));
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

        final handed = _handed(tester);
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
