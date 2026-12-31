import 'package:act_thumbhash/act_thumbhash.dart';
import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:octo_image/octo_image.dart' show OctoImage;
import 'package:skeletonizer/skeletonizer.dart' hide ShimmerEffect;
import 'package:skeletonizer/skeletonizer.dart'
    as skeletonizer
    show ShimmerEffect;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/media_ground_pictures.dart';
import '../../common/fakes/rendered_pixels.dart';
import 'blurred_picture.dart';
import 'fake_picture.dart';

Finder get _frame => find.byType(MediaFrame);

Widget _frameOf({
  StratumMediaRatio ratio = StratumMediaRatio.square,
  bool portrait = false,
  ImageProvider? picture,
  String? thumbHash,
  StratumMediaLoadingLook loadingLook = StratumMediaLoadingLook.spinner,
  bool loading = false,
  Widget? emptyLook,
  Widget? failedLook,
  Widget? placeholder,
  Widget? child,
  Widget? closeButton,
  double? closeButtonSide,
  StratumMediaStyle? customStyle,
  StratumMediaMetrics? metrics,
  StratumSpinnerMetrics? spinnerMetrics,
}) => MediaFrame(
  ratio: ratio,
  portrait: portrait,
  picture: picture,
  thumbHash: thumbHash,
  loadingLook: loadingLook,
  loading: loading,
  emptyLook: emptyLook,
  failedLook: failedLook,
  placeholder: placeholder,
  closeButton: closeButton,
  closeButtonSide: closeButtonSide,
  customStyle: customStyle,
  metrics: metrics,
  spinnerMetrics: spinnerMetrics,
  child: child,
);

/// [child] [width] wide under a scroll view, which leaves its height
/// unbounded as a page does.
Widget _inWidth(double width, Widget child) => themedHost(
  SingleChildScrollView(
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: child),
    ),
  ),
);

const _marker = SizedBox(key: Key('marker'), width: 4, height: 4);

class _CloseInsetCase {
  const new(this.platform, this.description, this.drawnInset, [this.metrics]);

  final TargetPlatform platform;
  final String description;
  final double drawnInset;
  final StratumMediaMetrics? metrics;
}

final List<_CloseInsetCase> _closeInsetCases = [
  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.fuchsia,
  ])
    _CloseInsetCase(platform, 'the default metrics', 12),
  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ])
    _CloseInsetCase(platform, 'the default metrics', 8),
  for (final platform in [TargetPlatform.android, TargetPlatform.macOS])
    _CloseInsetCase(
      platform,
      'a metrics inset of 16',
      16,
      StratumMediaMetrics.of(WidgetSize.medium).copyWith(closeInset: 16),
    ),
];

/// The drawn side of the close button the frame is told about.
const double _drawn = 24;

Finder get _spinner => find.byType(StratumSpinnerIndeterminate);
Finder get _preview => find.byWidgetPredicate(
  (widget) => widget is Image && widget.image is ThumbHashImage,
);

/// A base64 ThumbHash of an 8 by 8 picture.
final String _hash = base64Encode(
  ThumbHash.encodeSync(
    8,
    8,
    Uint8List.fromList([
      for (var i = 0; i < 64; i++) ...[220, 90, 40 + (i % 8) * 10, 255],
    ]),
  ),
);

/// A base64 string that decodes to bytes no ThumbHash can read.
final String _undecodableHash = base64Encode([1, 2, 3]);

/// Decodes [hash] into the image cache, which the isolate decode needs the
/// real clock for.
Future<void> _decodeHash(WidgetTester tester, String hash) async {
  await tester.runAsync(() {
    final done = Completer<void>();
    final stream = ThumbHashImage.tryParse(hash)!
        .resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener((_, _) {
      stream.removeListener(listener);
      done.complete();
    });
    stream.addListener(listener);
    return done.future;
  });
}

/// Lets the real clock run until [done] holds, pumping between ticks.
Future<void> _pumpUntil(WidgetTester tester, bool Function() done) async {
  for (var tick = 0; tick < 100 && !done(); tick++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

PaintingEffect _shimmerEffect(WidgetTester tester) =>
    Skeletonizer.of(tester.element(find.byType(BoneRenderObjectWidget)))
        .config
        .effect;

/// The pictures in the frame that no blur covers.
int _unblurredPictures(WidgetTester tester) {
  final all = find.descendant(of: _frame, matching: find.byType(RawImage));
  final blurred = find.descendant(
    of: find.descendant(
      of: _frame,
      matching: find.byWidgetPredicate(
        (widget) => widget is ImageFiltered && widget.enabled,
      ),
    ),
    matching: find.byType(RawImage),
  );
  return all.evaluate().length - blurred.evaluate().length;
}

/// The landscape width to height of each ratio, written out so a wrong table
/// entry in the enum fails.
const _landscapeAspects = <StratumMediaRatio, double>{
  StratumMediaRatio.square: 1,
  StratumMediaRatio.golden: 1.618,
  StratumMediaRatio.a4: 297 / 210,
  StratumMediaRatio.letter: 11 / 8.5,
  StratumMediaRatio.r21x9: 21 / 9,
  StratumMediaRatio.r2x1: 2,
  StratumMediaRatio.r16x9: 16 / 9,
  StratumMediaRatio.r16x10: 16 / 10,
  StratumMediaRatio.r3x2: 3 / 2,
  StratumMediaRatio.r4x3: 4 / 3,
  StratumMediaRatio.r5x4: 5 / 4,
};

void main() {
  group('box size', () {
    test('the table below names all eleven ratios', () {
      expect(_landscapeAspects.keys, StratumMediaRatio.values);
    });

    for (final MapEntry(key: ratio, value: aspect)
        in _landscapeAspects.entries) {
      for (final portrait in [false, true]) {
        testWidgets(
          'the ${ratio.name} box${portrait ? ' in portrait' : ''} fills the '
          'parent width and takes the height its ratio gives',
          (tester) async {
            await tester.pumpWidget(
              _inWidth(320, _frameOf(ratio: ratio, portrait: portrait)),
            );

            final size = tester.getSize(_frame);
            expect(size.width, closeTo(320, 1));
            expect(
              size.height,
              closeTo(portrait ? 320 * aspect : 320 / aspect, 1),
            );
          },
        );
      }
    }

    testWidgets('a square box stays square in portrait', (tester) async {
      await tester.pumpWidget(_inWidth(200, _frameOf(portrait: true)));

      expect(tester.getSize(_frame), const Size(200, 200));
    });

    testWidgets('a 16:9 box 320 px wide is 320 by 180 px', (tester) async {
      await tester.pumpWidget(
        _inWidth(320, _frameOf(ratio: StratumMediaRatio.r16x9)),
      );

      expect(tester.getSize(_frame), const Size(320, 180));
    });

    testWidgets('in a row the box takes the parent height and the width the '
        'ratio gives for it', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            height: 90,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [_frameOf(ratio: StratumMediaRatio.r16x9)],
            ),
          ),
        ),
      );

      final size = tester.getSize(_frame);
      expect(size.height, closeTo(90, 1));
      expect(size.width, closeTo(160, 1));
    });

    testWidgets('a parent unbounded on both sides fails a debug assertion', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(UnconstrainedBox(child: _frameOf())));

      expect(tester.takeException(), isNotNull);
    });

    testWidgets('a zero-width parent lays the box out 0 by 0 with no '
        'exception', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          0,
          _frameOf(
            ratio: StratumMediaRatio.r16x9,
            picture: ReadyPicture(await pictureOf(tester)),
          ),
        ),
      );
      await tester.pump();

      expect(tester.getSize(_frame), Size.zero);
      expect(tester.takeException(), isNull);
    });
  });

  group('picture', () {
    testWidgets('a large picture fills the box, cropped to cover', (
      tester,
    ) async {
      final picture = ReadyPicture(
        await pictureOf(tester, width: 400, height: 100),
      );
      await tester.pumpWidget(_inWidth(100, _frameOf(picture: picture)));
      await tester.pumpAndSettle();

      final raw = tester.widget<RawImage>(find.byType(RawImage));
      expect(raw.fit, BoxFit.cover);
      expect(tester.getSize(find.byType(RawImage)), const Size(100, 100));
    });

    testWidgets('the provider handed to the image covers the laid-out box at '
        'the device pixel ratio', (tester) async {
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final picture = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(
        _inWidth(
          320,
          _frameOf(ratio: StratumMediaRatio.r16x9, picture: picture),
        ),
      );

      final guard = tester.widget<OctoImage>(find.byType(OctoImage)).image;
      final handed = (guard as GuardedImage).inner;
      expect(handed, isA<CoverResizeImage>());
      final cover = handed as CoverResizeImage;
      expect(cover.inner, picture);
      expect(cover.box, const Size(320, 180));
      expect(cover.devicePixelRatio, 2);
    });
  });

  group('fade', () {
    final fade = fakeTheme.animation.normal.duration!;
    const frame = Duration(milliseconds: 16);

    /// The opacity the picture paints at.
    double pictureOpacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byType(RawImage),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    /// The opacity the spinner placeholder paints at.
    double placeholderOpacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(of: _spinner, matching: find.byType(FadeTransition))
              .first,
        )
        .opacity
        .value;

    /// Pumps a frame in a box still loading [picture], then ends its load.
    Future<void> arriveAfterFirstFrame(
      WidgetTester tester,
      PendingPicture picture,
    ) async {
      await tester.pumpWidget(_inWidth(100, _frameOf(picture: picture)));
      expect(_spinner, findsOneWidget);
      picture.arrive(await pictureOf(tester));
      await tester.pump();
    }

    testWidgets('a picture arriving after the first frame fades in over the '
        'placeholder over the normal duration and the placeholder leaves the '
        'tree', (tester) async {
      await arriveAfterFirstFrame(tester, PendingPicture());

      expect(_spinner, findsOneWidget);
      expect(pictureOpacity(tester), 0);

      await tester.pump(fade ~/ 4);
      final eased = Curves.easeInOutSine.transform(0.25);
      expect(eased, isNot(closeTo(0.25, 0.05)));
      expect(_spinner, findsOneWidget);
      expect(pictureOpacity(tester), closeTo(eased, 0.01));
      expect(placeholderOpacity(tester), 1);

      await tester.pump(fade * 3 ~/ 4);
      await tester.pump(frame);
      expect(_spinner, findsNothing);
      expect(pictureOpacity(tester), 1);
    });

    /// The opacity the spinner paints at, through every fade above it.
    double spinnerOpacity(WidgetTester tester) => tester
        .widgetList<FadeTransition>(
          find.ancestor(of: _spinner, matching: find.byType(FadeTransition)),
        )
        .fold(1.0, (opacity, fade) => opacity * fade.opacity.value);

    testWidgets('the spinner above a child follows the picture through the '
        'one load the frame makes', (tester) async {
      SlowPicture.loads = 0;
      final picture = SlowPicture(await pictureOf(tester));

      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: picture,
            child: const SizedBox(key: Key('child')),
          ),
        ),
      );
      await tester.pump(picture.latency);

      expect(SlowPicture.loads, 1);
    });

    testWidgets('the spinner above a child fades out over the normal '
        'duration when the picture arrives, not in one frame', (tester) async {
      final picture = PendingPicture();
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: picture,
            child: const SizedBox(key: Key('child')),
          ),
        ),
      );
      expect(_spinner, findsOneWidget);
      picture.arrive(await pictureOf(tester));
      await tester.pump();

      expect(spinnerOpacity(tester), 1);
      await tester.pump(fade ~/ 4);
      final eased = Curves.easeInOutSine.transform(0.25);
      expect(spinnerOpacity(tester), closeTo(1 - eased, 0.01));

      await tester.pump(fade * 3 ~/ 4);
      await tester.pump(frame);
      expect(_spinner, findsNothing);
    });

    testWidgets('the spinner above a child keeps fading out when the poster '
        'changes mid-fade', (tester) async {
      const child = SizedBox(key: Key('child'));
      final first = PendingPicture();
      await tester.pumpWidget(
        _inWidth(100, _frameOf(picture: first, child: child)),
      );
      first.arrive(await pictureOf(tester));
      await tester.pump();
      await tester.pump(fade ~/ 4);
      var previous = spinnerOpacity(tester);

      final second = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(
        _inWidth(100, _frameOf(picture: second, child: child)),
      );
      for (var step = 0; step < 8 && _spinner.evaluate().isNotEmpty; step++) {
        final opacity = spinnerOpacity(tester);
        expect(opacity, lessThanOrEqualTo(previous + 0.001), reason: '$step');
        previous = opacity;
        await tester.pump(fade ~/ 8);
      }

      expect(previous, lessThan(0.1));
      expect(_spinner, findsNothing);
    });

    testWidgets('with disableAnimations the spinner above a child is gone '
        'after one pump', (tester) async {
      final picture = PendingPicture();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _inWidth(
            100,
            _frameOf(
              picture: picture,
              child: const SizedBox(key: Key('child')),
            ),
          ),
        ),
      );
      picture.arrive(await pictureOf(tester));
      await tester.pump();

      expect(_spinner, findsNothing);
    });

    testWidgets('the crossfade runs as long as the normal motion level', (
      tester,
    ) async {
      const slowNormal = Duration(milliseconds: 600);
      final picture = PendingPicture();
      await tester.pumpWidget(
        themedHost(
          SingleChildScrollView(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 100, child: _frameOf(picture: picture)),
            ),
          ),
          theme: motionTheme(normal: slowNormal),
        ),
      );
      picture.arrive(await pictureOf(tester));
      await tester.pump();

      await tester.pump(slowNormal ~/ 4);
      expect(
        pictureOpacity(tester),
        closeTo(Curves.easeInOutSine.transform(0.25), 0.01),
      );
      await tester.pump(slowNormal * 3 ~/ 4);
      await tester.pump(frame);
      expect(pictureOpacity(tester), 1);
    });

    testWidgets('a picture ready in the first frame paints fully opaque with '
        'no fade', (tester) async {
      final picture = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(_inWidth(100, _frameOf(picture: picture)));

      expect(_spinner, findsNothing);
      expect(
        find.ancestor(
          of: find.byType(RawImage),
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
    });

    testWidgets('with disableAnimations the picture is opaque and the '
        'placeholder gone after one pump', (tester) async {
      final picture = PendingPicture();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _inWidth(100, _frameOf(picture: picture)),
        ),
      );
      picture.arrive(await pictureOf(tester));
      await tester.pump();

      expect(_spinner, findsNothing);
      expect(pictureOpacity(tester), 1);
    });

    testWidgets('a caller placeholder stays under a late picture only while it '
        'crossfades in', (tester) async {
      const standIn = Key('stand-in');
      final picture = PendingPicture();
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: picture,
            placeholder: const SizedBox(key: standIn),
          ),
        ),
      );
      picture.arrive(await pictureOf(tester));
      await tester.pump();

      await tester.pump(fade ~/ 2);
      expect(find.byKey(standIn), findsOneWidget);
      expect(find.byType(RawImage), findsOneWidget);

      await tester.pump(fade - fade ~/ 2);
      await tester.pump(frame);
      expect(find.byKey(standIn), findsNothing);
      expect(pictureOpacity(tester), 1);
    });

    testWidgets('under disableAnimations a late picture replaces the caller '
        'placeholder in one frame', (tester) async {
      const standIn = Key('stand-in');
      final picture = PendingPicture();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _inWidth(
            100,
            _frameOf(
              picture: picture,
              placeholder: const SizedBox(key: standIn),
            ),
          ),
        ),
      );
      picture.arrive(await pictureOf(tester));
      await tester.pump();

      expect(find.byKey(standIn), findsNothing);
      expect(pictureOpacity(tester), 1);
    });

    testWidgets('with the platform asking for reduced motion the picture is '
        'opaque and the placeholder gone after one pump', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await arriveAfterFirstFrame(tester, PendingPicture());

      expect(_spinner, findsNothing);
      expect(pictureOpacity(tester), 1);
    });

    testWidgets('a new image keeps the old picture until the new one is '
        'ready, then crossfades', (tester) async {
      final first = ReadyPicture(await pictureOf(tester, width: 4, height: 4));
      final second = PendingPicture();
      await tester.pumpWidget(_inWidth(100, _frameOf(picture: first)));

      await tester.pumpWidget(_inWidth(100, _frameOf(picture: second)));
      await tester.pump();

      int shownWidth(WidgetTester tester) => tester
          .widgetList<RawImage>(find.byType(RawImage))
          .map((raw) => raw.image?.width)
          .whereType<int>()
          .reduce((a, b) => a > b ? a : b);
      expect(_spinner, findsNothing);
      expect(shownWidth(tester), 4);

      second.arrive(await pictureOf(tester, width: 8, height: 8));
      await tester.pump();
      await tester.pump(fade ~/ 2);
      expect(_spinner, findsNothing);
      expect(shownWidth(tester), 8);

      await tester.pump(fade);
      await tester.pump(frame);
      expect(
        [
          for (final raw in tester.widgetList<RawImage>(find.byType(RawImage)))
            raw.image?.width,
        ],
        [8],
      );
    });
  });

  group('resize', () {
    const pictureCount = 20;
    const frameCount = 30;

    Widget column(double width, List<ImageProvider> pictures) => _inWidth(
      width,
      ColumnLayout(
        children: [
          for (final picture in pictures)
            MediaFrame(
              ratio: StratumMediaRatio.r16x9,
              portrait: false,
              picture: picture,
            ),
        ],
      ),
    );

    /// How many of the pictures paint nothing right now.
    int blankPictures(WidgetTester tester) {
      var painted = 0;
      for (final octo in tester.widgetList(
        find.byType(OctoImage, skipOffstage: false),
      )) {
        final raws = tester.widgetList<RawImage>(
          find.descendant(
            of: find.byWidget(octo),
            matching: find.byType(RawImage, skipOffstage: false),
            skipOffstage: false,
          ),
        );
        if (raws.any((raw) => raw.image != null)) painted++;
      }
      return pictureCount - painted;
    }

    /// Settles [pictureCount] pictures at [from] logical px wide, then
    /// resizes them to [to] over [frameCount] frames, and counts the loads
    /// and the blank pictures of those frames.
    Future<({int loads, int blank})> sweep(
      WidgetTester tester, {
      required double from,
      required double to,
    }) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(2800, 1800);
      addTearDown(tester.view.reset);
      final image = await pictureOf(tester, width: 8, height: 8);
      final pictures = [
        for (var i = 0; i < pictureCount; i++) SlowPicture(image),
      ];
      await tester.pumpWidget(column(from, pictures));
      await tester.pump(const Duration(seconds: 1));
      SlowPicture.loads = 0;
      var blank = 0;
      for (var frame = 1; frame <= frameCount; frame++) {
        final width = from + (to - from) * frame / frameCount;
        await tester.pumpWidget(column(width, pictures));
        await tester.pump(const Duration(milliseconds: 16));
        blank += blankPictures(tester);
      }
      await tester.pump(const Duration(seconds: 1));
      return (loads: SlowPicture.loads, blank: blank + blankPictures(tester));
    }

    testWidgets('growing every box over thirty frames loads each picture a '
        'few times and never blanks one', (tester) async {
      final result = await sweep(tester, from: 360, to: 600);

      // Each side steps on its own ladder, so a fixed-ratio resize crosses
      // about twice the steps.
      expect(result.loads, lessThanOrEqualTo(160));
      expect(result.blank, 0);
    });

    testWidgets('shrinking every box loads nothing and never blanks a '
        'picture', (tester) async {
      final result = await sweep(tester, from: 600, to: 360);

      expect(result.loads, 0);
      expect(result.blank, 0);
    });

    testWidgets('dragging a window wide keeps every picture painted', (
      tester,
    ) async {
      final result = await sweep(tester, from: 400, to: 1300);

      // Each side steps on its own ladder, so a fixed-ratio resize crosses
      // about twice the steps.
      expect(result.loads, lessThanOrEqualTo(300));
      expect(result.blank, 0);
    });

    testWidgets('a one pixel resize of a decoded picture loads nothing '
        'again and keeps it painted', (tester) async {
      final picture = SlowPicture(await pictureOf(tester));
      await tester.pumpWidget(column(300, [picture]));
      await tester.pump(const Duration(seconds: 1));
      SlowPicture.loads = 0;

      await tester.pumpWidget(column(301, [picture]));
      await tester.pump();

      expect(SlowPicture.loads, 0);
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
    });

    testWidgets('a new picture keeps the old one painted while it loads', (
      tester,
    ) async {
      final old = await pictureOf(tester, width: 4, height: 4);
      final next = await pictureOf(tester, width: 8, height: 8);
      await tester.pumpWidget(column(200, [SlowPicture(old)]));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 3));
      expect(_spinner, findsNothing);

      await tester.pumpWidget(column(200, [SlowPicture(next)]));
      await tester.pump();

      expect(_spinner, findsNothing);
      expect(tester.widget<RawImage>(find.byType(RawImage)).image?.width, 4);
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('a new picture after a failed one shows the loading look', (
      tester,
    ) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(picture: const BrokenPicture(), failedLook: _marker),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('marker')), findsOneWidget);

      await tester.pumpWidget(
        _inWidth(100, _frameOf(picture: PendingPicture(), failedLook: _marker)),
      );
      await tester.pump();

      expect(_spinner, findsOneWidget);
      expect(find.byKey(const Key('marker')), findsNothing);
    });

    testWidgets('a new picture after a failed one shows the placeholder while '
        'it loads', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(picture: const BrokenPicture(), placeholder: _marker),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('marker')), findsOneWidget);

      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(picture: PendingPicture(), placeholder: _marker),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('marker')), findsOneWidget);
      expect(_spinner, findsNothing);
    });

    testWidgets('a picture whose key cannot be made shows the failed look', (
      tester,
    ) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(picture: const BrokenKeyPicture(), failedLook: _marker),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('marker')), findsOneWidget);
    });
  });

  group('slots', () {
    testWidgets('with no picture the empty look fills the box', (tester) async {
      await tester.pumpWidget(_inWidth(100, _frameOf(emptyLook: _marker)));

      expect(find.byKey(const Key('marker')), findsOneWidget);
      expect(find.byType(OctoImage), findsNothing);
    });

    testWidgets('with a placeholder and no picture the placeholder fills the '
        'box', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          320,
          _frameOf(
            ratio: StratumMediaRatio.r16x9,
            placeholder: const SizedBox(key: Key('stand-in')),
            emptyLook: const Text('empty'),
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(const Key('stand-in'))),
        const Size(320, 180),
      );
      expect(find.text('empty'), findsNothing);
    });

    testWidgets('an oversized placeholder keeps the box size with no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          320,
          _frameOf(
            ratio: StratumMediaRatio.r16x9,
            placeholder: const SizedBox(
              key: Key('stand-in'),
              width: 1000,
              height: 1000,
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('stand-in')), findsOneWidget);
      expect(tester.getSize(_frame), const Size(320, 180));
      expect(tester.takeException(), isNull);
    });

    testWidgets('when the picture fails the failed look shows', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: const BrokenPicture(),
            thumbHash: _hash,
            failedLook: _marker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('marker')), findsOneWidget);
      expect(_spinner, findsNothing);
      expect(_preview, findsNothing);
    });

    testWidgets('a failed picture shows the placeholder and drops the hash '
        'preview', (tester) async {
      await _decodeHash(tester, _hash);
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: const BrokenPicture(),
            thumbHash: _hash,
            placeholder: const SizedBox(key: Key('stand-in')),
            failedLook: const Text('failed'),
          ),
        ),
      );
      await _pumpUntil(
        tester,
        () => find.byKey(const Key('stand-in')).evaluate().isNotEmpty,
      );

      expect(find.byKey(const Key('stand-in')), findsOneWidget);
      expect(find.text('failed'), findsNothing);
      expect(_preview, findsNothing);
    });

    testWidgets('a child and the close button show over the picture', (
      tester,
    ) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: ReadyPicture(await pictureOf(tester)),
            child: const SizedBox(key: Key('child')),
            closeButton: _marker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('child')), findsOneWidget);
      expect(find.byKey(const Key('marker')), findsOneWidget);
    });

    testWidgets('with a child, a picture whose phases show no spinner above '
        'it builds one picture, not a second unseen one', (tester) async {
      for (final (thumbHash, look) in [
        (_hash, StratumMediaLoadingLook.spinner),
        (null, StratumMediaLoadingLook.skeleton),
      ]) {
        await tester.pumpWidget(
          _inWidth(
            100,
            _frameOf(
              picture: PendingPicture(),
              thumbHash: thumbHash,
              loadingLook: look,
              child: const SizedBox(key: Key('child')),
            ),
          ),
        );

        expect(find.byType(OctoImage), findsOneWidget, reason: look.name);
        expect(_spinner, findsNothing, reason: look.name);
      }
    });

    testWidgets('with a child, setting loading over a failed picture shows '
        'the spinner over the failed look', (tester) async {
      Widget host({required bool loading}) => _inWidth(
        100,
        _frameOf(
          picture: const BrokenPicture(),
          thumbHash: _hash,
          loading: loading,
          failedLook: _marker,
          child: const SizedBox(key: Key('child')),
        ),
      );
      await tester.pumpWidget(host(loading: false));
      await tester.pumpAndSettle();
      expect(_spinner, findsNothing);

      await tester.pumpWidget(host(loading: true));
      await tester.pump();
      await tester.pump();

      expect(_spinner, findsOneWidget);
      expect(find.byKey(const Key('marker')), findsOneWidget);
    });

    for (final c in _closeInsetCases) {
      testWidgets(
        'on ${c.platform.name} with ${c.description} the drawn close button '
        'sits ${c.drawnInset} px from the top-end corner, mirrored in '
        'right-to-left',
        (tester) async {
          debugDefaultTargetPlatformOverride = c.platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          // The frame moves the button toward the corner by the growth of
          // its target to the platform minimum, so the drawn part keeps the
          // inset; a marker that does not grow shows that offset.
          final growth =
              (TapTargetSize.minimumFor(c.platform, web: false).shortestSide -
                      _drawn)
                  .clamp(0, double.infinity) /
              2;
          Future<Offset> cornerOffset(TextDirection direction) async {
            await tester.pumpWidget(
              themedHost(
                SizedBox(
                  width: 100,
                  child: _frameOf(
                    closeButton: _marker,
                    closeButtonSide: _drawn,
                    metrics: c.metrics,
                  ),
                ),
                textDirection: direction,
              ),
            );
            final frame = tester.getRect(_frame);
            final mark = tester.getRect(find.byKey(const Key('marker')));
            return direction == TextDirection.ltr
                ? Offset(frame.right - mark.right, mark.top - frame.top)
                : Offset(mark.left - frame.left, mark.top - frame.top);
          }

          final expected = Offset(c.drawnInset - growth, c.drawnInset - growth);
          expect(await cornerOffset(TextDirection.ltr), expected);
          expect(await cornerOffset(TextDirection.rtl), expected);
        },
      );
    }

    testWidgets('a custom close inset wins on a touch platform', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 100,
            child: _frameOf(
              closeButton: _marker,
              closeButtonSide: _drawn,
              customStyle: const StratumMediaStyle(closeInset: 3),
            ),
          ),
        ),
      );

      // The drawn part sits 3 px in, so the marker that does not grow sits
      // the target's growth nearer the corner than that.
      final growth =
          (TapTargetSize.minimumFor(
                TargetPlatform.android,
                web: false,
              ).shortestSide -
              _drawn) /
          2;
      expect(growth, greaterThan(0));
      final frame = tester.getRect(_frame);
      final mark = tester.getRect(find.byKey(const Key('marker')));
      expect(frame.right - mark.right, 3 - growth);
    });
  });

  group('metrics', () {
    final tuned = StratumMediaMetrics.of(WidgetSize.medium)
        .copyWith(iconSize: 20, gap: 10, closeInset: 16);

    testWidgets('a custom style inset wins over the metrics inset', (
      tester,
    ) async {
      Future<double> insetOf(StratumMediaStyle? style) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 100,
              child: _frameOf(
                closeButton: _marker,
                customStyle: style,
                metrics: tuned,
              ),
            ),
          ),
        );
        return tester.getRect(_frame).right -
            tester.getRect(find.byKey(const Key('marker'))).right;
      }

      expect(await insetOf(null), 16);
      expect(await insetOf(const StratumMediaStyle(closeInset: 3)), 3);
    });

    testWidgets('a placeholder look draws the metrics icon size and gap, '
        'while a sibling with none draws the step', (tester) async {
      Widget frame(StratumMediaMetrics? metrics) => themedHost(
        SizedBox(
          width: 200,
          child: _frameOf(
            emptyLook: MediaPlaceholder(
              icon: PhosphorIconsFill.image,
              showIcon: true,
              label: 'Add',
              metrics: metrics,
            ),
          ),
        ),
      );
      final icon = find.byIcon(PhosphorIconsFill.image);

      await tester.pumpWidget(frame(tuned));
      expect(tester.getSize(icon), const Size(20, 20));
      expect(
        tester.getTopLeft(find.text('Add')).dy - tester.getBottomLeft(icon).dy,
        10,
      );

      await tester.pumpWidget(frame(null));
      expect(tester.getSize(icon), const Size(32, 32));
      expect(
        tester.getTopLeft(find.text('Add')).dy - tester.getBottomLeft(icon).dy,
        4,
      );
    });
  });

  group('spinner metrics', () {
    final tall = StratumSpinnerMetrics.of(WidgetSize.medium).copyWith(side: 24);
    final arc = find.byType(CircularProgressIndicator);

    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.pump();
    }

    final sites = <String, Widget Function(StratumSpinnerMetrics?)>{
      'waiting on the picture with the spinner look': (metrics) =>
          _frameOf(picture: PendingPicture(), spinnerMetrics: metrics),
      'waiting on the picture under a child': (metrics) => _frameOf(
        picture: PendingPicture(),
        child: const SizedBox(),
        spinnerMetrics: metrics,
      ),
      'loading with no picture': (metrics) =>
          _frameOf(loading: true, spinnerMetrics: metrics),
      'loading over a failed picture': (metrics) => _frameOf(
        picture: const BrokenPicture(),
        loading: true,
        spinnerMetrics: metrics,
      ),
      'loading over a failed picture under a child': (metrics) => _frameOf(
        picture: const BrokenPicture(),
        loading: true,
        child: const SizedBox(),
        spinnerMetrics: metrics,
      ),
    };

    for (final MapEntry(key: phase, value: build) in sites.entries) {
      testWidgets('$phase draws the spinner at the metrics side, while a '
          'sibling with none keeps the step', (tester) async {
        await tester.pumpWidget(_inWidth(100, build(tall)));
        await settle(tester);
        expect(tester.getSize(arc), const Size(24, 24));

        await tester.pumpWidget(_inWidth(100, build(null)));
        await settle(tester);
        expect(tester.getSize(arc), const Size(48, 48));
      });
    }
  });

  group('loading look', () {
    tearDown(() {
      imageCache
        ..clear()
        ..clearLiveImages();
    });

    testWidgets('with no hash the plain surface and a centered spinner show '
        'while the picture loads', (tester) async {
      await tester.pumpWidget(
        _inWidth(100, _frameOf(picture: PendingPicture())),
      );

      expect(_spinner, findsOneWidget);
      expect(_preview, findsNothing);
      expect(
        tester.getCenter(_spinner).dx,
        closeTo(tester.getCenter(_frame).dx, 0.5),
      );
      expect(
        tester.getCenter(_spinner).dy,
        closeTo(tester.getCenter(_frame).dy, 0.5),
      );
    });

    testWidgets('with a valid hash the blurred preview fills the box and no '
        'spinner shows', (tester) async {
      await _decodeHash(tester, _hash);
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            ratio: StratumMediaRatio.r16x9,
            picture: PendingPicture(),
            thumbHash: _hash,
          ),
        ),
      );

      expect(_preview, findsOneWidget);
      expect(tester.getSize(_preview), tester.getSize(_frame));
      expect(_spinner, findsNothing);
    });

    testWidgets('an undecodable hash shows the plain surface with the '
        'spinner', (tester) async {
      for (final child in [null, const SizedBox(key: Key('child'))]) {
        for (final hash in [_undecodableHash, 'not base64 !!']) {
          final reason = '$hash, ${child == null ? 'no child' : 'a child'}';
          await tester.pumpWidget(
            _inWidth(
              100,
              _frameOf(
                picture: PendingPicture(),
                thumbHash: hash,
                child: child,
              ),
            ),
          );
          await _pumpUntil(tester, () => _spinner.evaluate().isNotEmpty);

          expect(_spinner, findsOneWidget, reason: reason);
          expect(_preview, findsNothing, reason: reason);
          expect(tester.takeException(), isNull, reason: reason);
        }
      }
    });

    testWidgets('with a placeholder and no hash the placeholder shows and no '
        'spinner', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(picture: PendingPicture(), placeholder: _marker),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('marker')), findsOneWidget);
      expect(_spinner, findsNothing);
    });

    testWidgets('with a placeholder and an undecodable hash the placeholder '
        'shows and no spinner', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: PendingPicture(),
            thumbHash: _undecodableHash,
            placeholder: _marker,
          ),
        ),
      );
      await _pumpUntil(
        tester,
        () => find.byKey(const Key('marker')).evaluate().isNotEmpty,
      );
      await tester.pump();

      expect(find.byKey(const Key('marker')), findsOneWidget);
      expect(_spinner, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'with a placeholder and a valid hash the preview shows, not the '
      'placeholder',
      (tester) async {
        await _decodeHash(tester, _hash);
        await tester.pumpWidget(
          _inWidth(
            100,
            _frameOf(
              picture: PendingPicture(),
              thumbHash: _hash,
              placeholder: _marker,
            ),
          ),
        );

        expect(_preview, findsOneWidget);
        expect(tester.getSize(_preview), tester.getSize(_frame));
        expect(find.byKey(const Key('marker')), findsNothing);
        expect(_spinner, findsNothing);
      },
    );

    testWidgets('with a placeholder the skeleton look shows one shimmer, not '
        'the placeholder', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: PendingPicture(),
            loadingLook: StratumMediaLoadingLook.skeleton,
            placeholder: _marker,
          ),
        ),
      );

      expect(find.byType(SkeletonShape), findsOneWidget);
      expect(find.byKey(const Key('marker')), findsNothing);
    });

    testWidgets('a rebuild with the same hash decodes it no second time', (
      tester,
    ) async {
      final hash = base64Encode(
        ThumbHash.encodeSync(
          4,
          4,
          Uint8List.fromList([
            for (var i = 0; i < 16; i++) ...[30, 140, 200 - i * 5, 255],
          ]),
        ),
      );
      final decode = ThumbHashImage.decodeHash;
      addTearDown(() => ThumbHashImage.decodeHash = decode);
      var decodes = 0;
      ThumbHashImage.decodeHash = (bytes) {
        decodes++;
        return decode(bytes);
      };
      final picture = PendingPicture();

      for (final width in [100.0, 120.0, 140.0]) {
        await tester.pumpWidget(
          _inWidth(width, _frameOf(picture: picture, thumbHash: hash)),
        );
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      expect(_preview, findsOneWidget);
      expect(decodes, 1);
    });

    testWidgets('the skeleton look shows one shimmer and ignores the hash', (
      tester,
    ) async {
      await _decodeHash(tester, _hash);
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: PendingPicture(),
            thumbHash: _hash,
            loadingLook: StratumMediaLoadingLook.skeleton,
          ),
        ),
      );

      expect(find.byType(SkeletonShape), findsOneWidget);
      expect(_shimmerEffect(tester), isA<skeletonizer.ShimmerEffect>());
      expect(_preview, findsNothing);
      expect(_spinner, findsNothing);
      expect(
        tester.getSize(find.byType(SkeletonShape)),
        tester.getSize(_frame),
      );
    });

    for (final withPicture in [false, true]) {
      testWidgets('inside a skeleton mode the box is one skeleton shape '
          '${withPicture ? 'with a picture' : 'with no picture'}', (
        tester,
      ) async {
        await tester.pumpWidget(
          _inWidth(
            100,
            SkeletonModeScope(
              child: Skeletonizer(
                child: _frameOf(
                  picture: withPicture
                      ? ReadyPicture(await pictureOf(tester))
                      : null,
                  thumbHash: _hash,
                ),
              ),
            ),
          ),
        );

        expect(find.byType(SkeletonShape), findsOneWidget);
        expect(
          find.byWidgetPredicate((widget) => widget is Skeletonizer),
          findsOneWidget,
        );
        expect(find.byType(OctoImage), findsNothing);
        expect(_spinner, findsNothing);
        expect(_preview, findsNothing);
      });
    }

    for (final pending in [false, true]) {
      testWidgets('inside a skeleton mode a box with a placeholder is one '
          'skeleton shape ${pending ? 'with a pending picture' : 'with no '
                    'picture'}', (tester) async {
        await tester.pumpWidget(
          _inWidth(
            100,
            SkeletonModeScope(
              child: Skeletonizer(
                child: _frameOf(
                  picture: pending ? PendingPicture() : null,
                  placeholder: _marker,
                ),
              ),
            ),
          ),
        );

        expect(find.byType(SkeletonShape), findsOneWidget);
        expect(find.byKey(const Key('marker')), findsNothing);
      });
    }

    testWidgets('with loading and no picture the loading look shows, a null '
        'picture included', (tester) async {
      await tester.pumpWidget(
        _inWidth(100, _frameOf(loading: true, emptyLook: _marker)),
      );

      expect(_spinner, findsOneWidget);
      expect(find.byKey(const Key('marker')), findsNothing);

      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            loading: true,
            loadingLook: StratumMediaLoadingLook.skeleton,
          ),
        ),
      );

      expect(find.byType(SkeletonShape), findsOneWidget);
    });

    testWidgets('the empty and failed looks stay hidden while the picture '
        'loads', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: PendingPicture(),
            emptyLook: _marker,
            failedLook: const SizedBox(key: Key('failed')),
          ),
        ),
      );

      expect(find.byKey(const Key('marker')), findsNothing);
      expect(find.byKey(const Key('failed')), findsNothing);
    });

    for (final look in StratumMediaLoadingLook.values) {
      testWidgets('reduced motion stops the ${look.name} look', (tester) async {
        Widget host({required bool reduced}) => MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: _inWidth(
            100,
            _frameOf(picture: PendingPicture(), loadingLook: look),
          ),
        );

        await tester.pumpWidget(host(reduced: false));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.hasRunningAnimations, isTrue);

        await tester.pumpWidget(host(reduced: true));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('the semantics tree holds the alt text alone while the '
        'picture loads', (tester) async {
      final handle = tester.ensureSemantics();
      for (final look in StratumMediaLoadingLook.values) {
        await tester.pumpWidget(
          _inWidth(
            100,
            StratumImage(
              image: PendingPicture(),
              semanticLabel: 'Beach at dusk',
              thumbHash: _hash,
              loadingLook: look,
              label: 'Add a cover',
            ),
          ),
        );

        final named = <SemanticsNode>[];
        void collect(SemanticsNode node) {
          if (node.label.isNotEmpty ||
              node.value.isNotEmpty ||
              node.hint.isNotEmpty) {
            named.add(node);
          }
          node.visitChildren((child) {
            collect(child);
            return true;
          });
        }

        collect(tester.getSemantics(find.byType(StratumImage)));

        expect(
          [for (final node in named) node.label],
          ['Beach at dusk'],
          reason: look.name,
        );
        expect(named.single.value, isEmpty);
        expect(named.single.hint, isEmpty);
      }
      handle.dispose();
    });

    testWidgets('a widget disposed before its picture arrives throws '
        'nothing', (tester) async {
      final picture = PendingPicture();
      await tester.pumpWidget(_inWidth(100, _frameOf(picture: picture)));
      await tester.pumpWidget(_inWidth(100, const SizedBox()));

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      picture.arrive(await pictureOf(tester));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('busy', () {
    tearDown(() {
      imageCache
        ..clear()
        ..clearLiveImages();
    });

    Finder blur() =>
        find.descendant(of: _frame, matching: find.byType(ImageFiltered));

    for (final look in StratumMediaLoadingLook.values) {
      testWidgets('loading over a shown picture blurs it with no spinner in '
          'the ${look.name} look', (tester) async {
        await tester.pumpWidget(
          _inWidth(
            100,
            _frameOf(
              picture: ReadyPicture(await pictureOf(tester)),
              thumbHash: _hash,
              loadingLook: look,
              loading: true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expectBlurredAlone(tester, _frame);
        expect(
          tester.widget<ImageFiltered>(blur()).imageFilter,
          fakeTheme.blur.level4.blur,
        );
        expect(_spinner, findsNothing);
        expect(_preview, findsNothing);
        expect(find.byType(SkeletonShape), findsNothing);
      });
    }

    testWidgets('the blur covers the picture alone, never the close button '
        'or the child', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: ReadyPicture(await pictureOf(tester)),
            loading: true,
            child: const SizedBox(key: Key('child')),
            closeButton: _marker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(blur(), findsOneWidget);
      expect(
        find.descendant(of: blur(), matching: find.byKey(const Key('child'))),
        findsNothing,
      );
      expect(
        find.descendant(of: blur(), matching: find.byKey(const Key('marker'))),
        findsNothing,
      );
      expect(find.byKey(const Key('child')), findsOneWidget);
      expect(find.byKey(const Key('marker')), findsOneWidget);
    });

    testWidgets('a new picture arriving while loading is set shows blurred, '
        'never sharp', (tester) async {
      final first = ReadyPicture(await pictureOf(tester));
      final second = PendingPicture();
      await tester.pumpWidget(
        _inWidth(100, _frameOf(picture: first, loading: true)),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _inWidth(100, _frameOf(picture: second, loading: true)),
      );
      await tester.pump();

      expect(blur(), findsOneWidget);
      expect(_spinner, findsNothing);

      second.arrive(await pictureOf(tester));
      for (var tick = 0; tick < 4; tick++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(_unblurredPictures(tester), 0);
      }
      expect(blur(), findsOneWidget);
      expect(_spinner, findsNothing);
    });

    testWidgets('the blur follows the flag through a crossfade', (
      tester,
    ) async {
      final picture = PendingPicture();
      Widget host({required bool loading}) =>
          _inWidth(100, _frameOf(picture: picture, loading: loading));
      await tester.pumpWidget(host(loading: true));
      picture.arrive(await pictureOf(tester));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(RawImage), findsWidgets);
      expect(_unblurredPictures(tester), 0);

      await tester.pumpWidget(host(loading: false));
      await tester.pump(const Duration(milliseconds: 20));
      expect(blur(), findsNothing);

      await tester.pumpWidget(host(loading: true));
      await tester.pump(const Duration(milliseconds: 20));
      expect(blur(), findsOneWidget);
      expect(_unblurredPictures(tester), 0);

      await tester.pumpAndSettle();
      expect(blur(), findsOneWidget);
    });

    testWidgets('clearing the flag shows the picture sharp again', (
      tester,
    ) async {
      final picture = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(
        _inWidth(100, _frameOf(picture: picture, loading: true)),
      );
      await tester.pumpAndSettle();
      expect(blur(), findsOneWidget);

      await tester.pumpWidget(_inWidth(100, _frameOf(picture: picture)));
      await tester.pumpAndSettle();

      expect(blur(), findsNothing);
      expect(find.byType(RawImage), findsOneWidget);
      expect(_spinner, findsNothing);
    });

    testWidgets('with loading false no filter widget is in the tree', (
      tester,
    ) async {
      final shown = ReadyPicture(await pictureOf(tester));
      for (final picture in <ImageProvider?>[
        shown,
        PendingPicture(),
        const BrokenPicture(),
        null,
      ]) {
        await tester.pumpWidget(
          _inWidth(
            100,
            _frameOf(
              picture: picture,
              thumbHash: _hash,
              failedLook: _marker,
              emptyLook: _marker,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(blur(), findsNothing, reason: '$picture');
      }
    });

    testWidgets('loading before any picture arrives shows the loading look, '
        'unblurred', (tester) async {
      await tester.pumpWidget(
        _inWidth(100, _frameOf(picture: PendingPicture(), loading: true)),
      );

      expect(_spinner, findsOneWidget);
      expect(blur(), findsNothing);
    });

    testWidgets('loading over a failed picture keeps the failed look with the '
        'spinner centered on it', (tester) async {
      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            picture: const BrokenPicture(),
            failedLook: _marker,
            loading: true,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('marker')), findsOneWidget);
      expect(_spinner, findsOneWidget);
      expect(blur(), findsNothing);
      expect(tester.getCenter(_spinner), tester.getCenter(_frame));
    });

    for (final state in ['shown', 'still loading', 'no picture', 'failed']) {
      testWidgets('the busy flag beside a placeholder: $state', (tester) async {
        const standIn = Key('stand-in');
        ImageProvider? picture;
        if (state == 'shown') picture = ReadyPicture(await pictureOf(tester));
        if (state == 'still loading') picture = PendingPicture();
        if (state == 'failed') picture = const BrokenPicture();
        await tester.pumpWidget(
          _inWidth(
            100,
            _frameOf(
              picture: picture,
              loading: true,
              placeholder: const SizedBox(key: standIn),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        if (state == 'shown') {
          expect(blur(), findsOneWidget);
          expect(_spinner, findsNothing);
          expect(find.byKey(standIn), findsNothing);
          return;
        }
        expect(find.byKey(standIn), findsOneWidget);
        expect(blur(), findsNothing);
        if (state == 'failed') {
          expect(_spinner, findsOneWidget);
          expect(
            tester.widget<StratumSpinnerIndeterminate>(_spinner).size,
            WidgetSize.large,
          );
          expect(tester.getCenter(_spinner), tester.getCenter(_frame));
        } else {
          expect(_spinner, findsNothing);
        }
      });
    }

    testWidgets('a failed picture with the flag cleared drops the spinner', (
      tester,
    ) async {
      Widget host({required bool loading}) => _inWidth(
        100,
        _frameOf(
          picture: const BrokenPicture(),
          failedLook: _marker,
          loading: loading,
        ),
      );
      await tester.pumpWidget(host(loading: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(_spinner, findsOneWidget);

      await tester.pumpWidget(host(loading: false));
      await tester.pump();

      expect(_spinner, findsNothing);
      expect(find.byKey(const Key('marker')), findsOneWidget);
    });

    testWidgets('the semantics tree holds one node and no announcement while '
        'busy over a shown or failed picture', (tester) async {
      final handle = tester.ensureSemantics();
      final shown = ReadyPicture(await pictureOf(tester));
      for (final (picture, expected) in <(ImageProvider, String)>[
        (shown, 'Beach at dusk'),
        (const BrokenPicture(), 'Beach at dusk\nImage unavailable'),
      ]) {
        await tester.pumpWidget(
          _inWidth(
            100,
            StratumImage(
              image: picture,
              semanticLabel: 'Beach at dusk',
              loading: true,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final named = <SemanticsNode>[];
        void collect(SemanticsNode node) {
          if (node.label.isNotEmpty ||
              node.value.isNotEmpty ||
              node.hint.isNotEmpty) {
            named.add(node);
          }
          node.visitChildren((child) {
            collect(child);
            return true;
          });
        }

        collect(tester.getSemantics(find.byType(StratumImage)));

        expect([for (final node in named) node.label], [expected]);
        expect(named.single.value, isEmpty);
        expect(named.single.hint, isEmpty);
      }
      handle.dispose();
    });
  });

  group('look', () {
    testWidgets('the box takes the themed surface and radius, and a custom '
        'style replaces them', (tester) async {
      Iterable<DecoratedBox> boxes() => tester.widgetList<DecoratedBox>(
        find.descendant(of: _frame, matching: find.byType(DecoratedBox)),
      );
      Color? fill() => [
        for (final box in boxes())
          if (box.decoration case StyleDecoration(:final color?)) color,
      ].firstOrNull;

      await tester.pumpWidget(_inWidth(100, _frameOf()));
      expect(fill(), fakeTheme.color.background.defaults.surfaceLight);

      await tester.pumpWidget(
        _inWidth(
          100,
          _frameOf(
            customStyle: const StratumMediaStyle(background: Color(0xFF123456)),
          ),
        ),
      );
      expect(fill(), const Color(0xFF123456));
    });
  });

  testWidgets('a see-through surface color is painted once', (tester) async {
    final pixels = await renderPixels(
      tester,
      themedHost(
        ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: SizedBox(
            width: 100,
            child: _frameOf(
              customStyle: const StratumMediaStyle(
                background: Color(0x80000000),
              ),
            ),
          ),
        ),
      ),
    );

    final center = (pixels.height ~/ 2 * pixels.width + pixels.width ~/ 2) * 4;
    expect(pixels.rgba[center], closeTo(127, 1));
  });

  testWidgets('a picture or a close button that arrives later keeps the state '
      'of the child', (tester) async {
    final child = StatefulBuilder(
      builder: (context, _) => const SizedBox.expand(),
    );
    final picture = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(_inWidth(100, _frameOf(child: child)));
    final before = tester.state(find.byWidget(child));

    await tester.pumpWidget(
      _inWidth(100, _frameOf(child: child, picture: picture)),
    );
    expect(tester.state(find.byWidget(child)), same(before));

    await tester.pumpWidget(
      _inWidth(
        100,
        _frameOf(child: child, picture: picture, closeButton: _marker),
      ),
    );
    expect(tester.state(find.byWidget(child)), same(before));
  });

  testWidgets('a box with no close button never reads its picture', (
    tester,
  ) async {
    int readCount() => tester
        .widget<MediaGroundPicture>(find.byType(MediaGroundPicture))
        .link
        .readCount;
    final picture = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(_inWidth(100, _frameOf(picture: picture)));
    await settleMediaGround(tester);
    expect(readCount(), 0);

    await tester.pumpWidget(
      _inWidth(100, _frameOf(picture: picture, closeButton: _marker)),
    );
    await tester.pump();
    await settleMediaGround(tester);
    expect(readCount(), 1);
  });

  testWidgets('a hidden placeholder label is read and not drawn', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themedHost(
        const SizedBox(
          width: 200,
          height: 200,
          child: MediaPlaceholder(
            icon: PhosphorIconsFill.image,
            showIcon: true,
            label: 'Add a cover',
            showLabel: false,
          ),
        ),
      ),
    );

    expect(find.text('Add a cover'), findsNothing);
    expect(find.bySemanticsLabel('Add a cover'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a release build passes an empty placeholder label through '
      'unchanged', (tester) async {
    // MediaPlaceholder skips the asserts of Image and Video, as a release
    // build does, so an empty label reaches it.
    await tester.pumpWidget(
      themedHost(
        const SizedBox(
          width: 200,
          height: 200,
          child: MediaPlaceholder(
            icon: PhosphorIconsFill.image,
            showIcon: true,
            label: '',
          ),
        ),
      ),
    );

    expect(find.text(''), findsOneWidget);
    expect(find.text('Image unavailable'), findsNothing);
  });
}
