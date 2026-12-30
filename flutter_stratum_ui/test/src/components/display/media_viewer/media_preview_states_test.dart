import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/file/middle_ellipsis_text.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_look.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/indeterminate_bar_painter.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/blurred_picture.dart';
import '../media/fake_picture.dart';
import '../media/preview_focus.dart';

Finder get _subject => find.byType(StratumMediaPreview);
Finder get _surface => find.byType(MediaPreviewSurface);
Finder get _bar => find.byType(MediaPreviewBar);
Finder get _viewer => find.byType(MediaViewer);
Finder get _close => find.byType(MediaCloseButton);
Finder get _indicator =>
    find.descendant(of: _bar, matching: find.byType(LinearProgressIndicator));
Finder get _endless => find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint && widget.painter is IndeterminateBarPainter,
);

const _broken = MediaViewerItem.image(BrokenPicture());
const _cannotPreview = 'Cannot preview';

/// The narrowest round width that holds the longest word of the cannot-preview
/// text in the wide test font.
const double _phraseWidth = 120;

MediaViewerItem _file(String name, [String content = 'x']) =>
    MediaViewerItem.file(
      MediaViewerFile.bytes(Uint8List.fromList(content.codeUnits), name: name),
    );

/// One item of each look: picture, clip, audio, text, and file.
Future<List<MediaViewerItem>> _everyKind(WidgetTester tester) async {
  final picture = ReadyPicture(await pictureOf(tester));
  return [
    MediaViewerItem.image(picture),
    MediaViewerItem.video(picture),
    _file('song.mp3'),
    _file('notes.txt', 'first line\nsecond line'),
    _file('report.pdf'),
  ];
}

Widget _app(Widget home, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      builder: (context, child) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: Directionality(
        textDirection: direction,
        child: Scaffold(body: Center(child: home)),
      ),
    );

Widget _sized(Widget child) => SizedBox(width: 100, child: child);

/// Draws [preview] at [width] and lets the picture report its phase. It never
/// settles, since a bar with no end and a shimmer run for good.
Future<void> _pump(
  WidgetTester tester,
  Widget preview, {
  TextDirection direction = TextDirection.ltr,
  double width = 100,
}) async {
  await tester.pumpWidget(
    _app(
      SizedBox(width: width, child: preview),
      direction: direction,
    ),
  );
  await tester.pump();
  await tester.pump();
}

StratumThemeData get _light => defaultThemeSet.light;

int _tints(WidgetTester tester) => tester
    .widgetList<ColoredBox>(
      find.descendant(of: _surface, matching: find.byType(ColoredBox)),
    )
    .where(
      (box) =>
          box.color == _light.color.state.hover ||
          box.color == _light.color.state.press,
    )
    .length;

void main() {
  testWidgets('a picture still decoding shows its blurred preview and no bar', (
    tester,
  ) async {
    final small = ReadyPicture(await pictureOf(tester));
    await _pump(
      tester,
      StratumMediaPreview(
        item: MediaViewerItem.image(PendingPicture(), preview: small),
        fileName: 'a.png',
      ),
    );

    final blur = tester.widgetList<ImageFiltered>(
      find.descendant(of: _surface, matching: find.byType(ImageFiltered)),
    );
    expect(blur.where((filtered) => filtered.enabled), hasLength(1));
    expectBlurredAlone(tester, _surface);
    expect(_bar, findsNothing);
    expect(find.byType(MiddleEllipsisText), findsNothing);
  });

  testWidgets('a picture still decoding with no preview shows the shimmer', (
    tester,
  ) async {
    await _pump(
      tester,
      StratumMediaPreview(item: MediaViewerItem.image(PendingPicture())),
    );

    expect(find.byType(SkeletonShape), findsOneWidget);
    expect(_bar, findsNothing);
  });

  testWidgets('loading with a progress fills the bar on every kind', (
    tester,
  ) async {
    for (final item in await _everyKind(tester)) {
      await _pump(
        tester,
        StratumMediaPreview(item: item, loading: true, progress: 0.4),
      );

      expect(tester.widget<LinearProgressIndicator>(_indicator).value, 0.4);
      expect(tester.getSize(_indicator), const Size(80, 2));
      expect(
        tester.getBottomLeft(_bar) - tester.getBottomLeft(_subject),
        const Offset(10, -10),
      );
    }
  });

  for (final (given, shown) in [(-1.0, 0.0), (1.5, 1.0)]) {
    testWidgets('a progress of $given fills $shown', (tester) async {
      await _pump(
        tester,
        StratumMediaPreview(
          item: _file('report.pdf'),
          loading: true,
          progress: given,
        ),
      );

      expect(tester.widget<LinearProgressIndicator>(_indicator).value, shown);
    });
  }

  testWidgets('loading with no progress, or NaN, moves a bar with no end', (
    tester,
  ) async {
    for (final progress in [null, double.nan]) {
      await _pump(
        tester,
        StratumMediaPreview(
          item: _file('report.pdf'),
          loading: true,
          progress: progress,
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(_endless, findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('reduced motion: the bar with no end holds a still band', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: themedHost(
          _sized(StratumMediaPreview(item: _file('report.pdf'), loading: true)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_endless, findsNothing);
    expect(
      find.descendant(of: _bar, matching: find.byType(FractionallySizedBox)),
      findsOneWidget,
    );
  });

  testWidgets('a text that loads shows three skeleton rows in place of its '
      'lines', (tester) async {
    await _pump(
      tester,
      StratumMediaPreview(
        item: _file('notes.txt', 'first line'),
        loading: true,
      ),
    );

    expect(find.byType(StratumTextSkeleton), findsNWidgets(3));
    expect(find.textContaining('first line'), findsNothing);
    expect(
      tester.getTopLeft(find.byType(StratumTextSkeleton).first) -
          tester.getTopLeft(_subject),
      const Offset(6, 6),
    );
  });

  testWidgets('a picture that fails shows the cannot-preview text', (
    tester,
  ) async {
    await _pump(
      tester,
      const StratumMediaPreview(item: _broken),
      width: _phraseWidth,
    );

    expect(find.text(_cannotPreview), findsOneWidget);
    expect(_bar, findsNothing);
  });

  testWidgets('a clip keeps its glyph while loading and shows none once '
      'failed', (tester) async {
    final picture = ReadyPicture(await pictureOf(tester));
    await _pump(
      tester,
      StratumMediaPreview(item: MediaViewerItem.video(picture), loading: true),
    );

    expect(
      tester.widget<Icon>(find.byIcon(PhosphorIconsFill.play)).color,
      _light.color.icon.defaults.tertiary,
    );

    await _pump(
      tester,
      const StratumMediaPreview(item: MediaViewerItem.video(BrokenPicture())),
    );

    expect(find.byIcon(PhosphorIconsFill.play), findsNothing);
  });

  testWidgets('loading wins over a failed picture', (tester) async {
    await _pump(
      tester,
      const StratumMediaPreview(item: _broken, loading: true),
    );

    expect(_bar, findsOneWidget);
    expect(find.text(_cannotPreview), findsNothing);
  });

  testWidgets('loading shows no file name', (tester) async {
    for (final item in await _everyKind(tester)) {
      await _pump(
        tester,
        StratumMediaPreview(item: item, fileName: 'a.bin', loading: true),
      );

      expect(find.byType(MiddleEllipsisText), findsNothing);
    }
  });

  testWidgets('a file name sits 6 px above the bottom on every kind', (
    tester,
  ) async {
    for (final item in await _everyKind(tester)) {
      await _pump(tester, StratumMediaPreview(item: item, fileName: 'a.bin'));

      expect(
        tester.getRect(_subject).bottom -
            tester.getRect(find.text('a.bin')).bottom,
        6,
        reason: '$item',
      );
    }
  });

  testWidgets('the lines of a text file stop above its name at every size and '
      'text scale', (tester) async {
    final item = _file('notes.txt', 'Title\n${'line\n' * 40}');
    for (final (width, scale) in [(48.0, 1.0), (100.0, 1.0), (100.0, 2.0)]) {
      await _pump(
        tester,
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: StratumMediaPreview(item: item, fileName: 'a.txt'),
        ),
        width: width,
      );

      expect(
        tester.getRect(find.textContaining('Title')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(MiddleEllipsisText)).top),
        reason: '$width px at text scale $scale',
      );
    }
  });

  testWidgets('the strip behind a name hugs it, and over a text file it '
      'fades the lines above in a box with room', (tester) async {
    final text = _file('notes.txt', 'Title\n${'line\n' * 40}');
    for (final (item, width, height) in [
      (_file('report.pdf'), 100.0, 28.0),
      (_file('report.pdf'), 160.0, 28.0),
      (_broken, 100.0, 28.0),
      (text, 48.0, 22.0),
      (text, 100.0, 52.0),
      (text, 160.0, 52.0),
    ]) {
      await _pump(
        tester,
        StratumMediaPreview(item: item, fileName: 'a.bin'),
        width: width,
      );

      final strip = find.byWidgetPredicate(
        (widget) =>
            widget is ContainerLayout &&
            widget.style?.backgroundGradient != null,
      );
      final box = tester.getRect(_subject);
      expect(
        tester.getRect(strip),
        Rect.fromLTRB(box.left, box.bottom - height, box.right, box.bottom),
        reason: '$item at $width px',
      );
    }
  });

  testWidgets('two failed previews show their own names', (tester) async {
    await tester.pumpWidget(
      themedHost(
        theme: _light,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final name in ['lunch.png', 'dinner.png'])
              _sized(StratumMediaPreview(item: _broken, fileName: name)),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The wide test font leaves no room for the phrase above a name.
    expect(find.byIcon(PhosphorIconsFill.image), findsNWidgets(2));
    final names = find.descendant(
      of: find.byType(MiddleEllipsisText),
      matching: find.byType(Text),
    );
    // The test font is wide, so each name is cut in the middle.
    for (final (index, start) in ['l', 'd'].indexed) {
      final text = tester.widget<Text>(names.at(index));
      expect(text.data, allOf(startsWith(start), endsWith('.png')));
      expect(text.style!.color, _light.color.text.defaults.secondary);
    }
    // 10 above the text, 16 of text, and 6 below it.
    final box = tester.getRect(_subject.first);
    expect(box.bottom - tester.getRect(names.first).top, 22);
    expect(tester.getSize(names.first).height, 16);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).gradient != null,
      ),
      findsNothing,
    );
  });

  testWidgets('a press while loading, decoding, or failed opens nothing', (
    tester,
  ) async {
    var presses = 0;
    final cases = <StratumMediaPreview>[
      StratumMediaPreview(item: _file('a.pdf'), loading: true),
      StratumMediaPreview(item: MediaViewerItem.image(PendingPicture())),
      const StratumMediaPreview(item: _broken),
      StratumMediaPreview(
        item: _file('a.pdf'),
        loading: true,
        onPressed: () => presses++,
      ),
    ];
    for (final preview in cases) {
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, preview);

      await tester.tap(_surface);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(_viewer, findsNothing);
    }
    expect(presses, 0);
  });

  testWidgets('loading, decoding, and failure draw no hover or press tint and '
      'give no tap feedback', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final cases = <StratumMediaPreview>[
      StratumMediaPreview(
        item: _file('a.pdf'),
        loading: true,
        state: FullWidgetState.hovered,
      ),
      StratumMediaPreview(
        item: MediaViewerItem.image(PendingPicture()),
        state: FullWidgetState.hovered,
      ),
      const StratumMediaPreview(item: _broken, state: FullWidgetState.hovered),
    ];
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    for (final preview in cases) {
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, preview);
      await mouse.moveTo(tester.getCenter(_surface));
      await tester.pump(const Duration(milliseconds: 400));
      expect(_tints(tester), 0);

      await mouse.down(tester.getCenter(_surface));
      await tester.pump(const Duration(milliseconds: 400));
      expect(_tints(tester), 0);
      await mouse.up();
      await tester.pump(const Duration(milliseconds: 400));
    }
    await mouse.removePointer();

    expect(calls, isNot(contains('SystemSound.play')));
    expect(calls, isNot(contains('HapticFeedback.vibrate')));
  });

  testWidgets('focus stays on the preview when loading turns on and off', (
    tester,
  ) async {
    final loading = ValueNotifier(false);
    addTearDown(loading.dispose);
    await _pump(
      tester,
      ValueListenableBuilder(
        valueListenable: loading,
        builder: (_, value, _) =>
            StratumMediaPreview(item: _file('a.pdf'), loading: value),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(previewHasFocus(), isTrue);

    for (final value in [true, false]) {
      loading.value = value;
      await tester.pump();
      await tester.pump();

      expect(previewHasFocus(), isTrue);
    }
  });

  testWidgets('a picture that arrives after decoding opens on a press', (
    tester,
  ) async {
    final picture = PendingPicture();
    await _pump(
      tester,
      StratumMediaPreview(item: MediaViewerItem.image(picture)),
    );

    picture.arrive(await pictureOf(tester));
    await tester.pumpAndSettle();
    await tester.tap(_surface);
    await tester.pumpAndSettle();

    expect(_viewer, findsOneWidget);
  });

  testWidgets('an item with no picture starts over from a failed one', (
    tester,
  ) async {
    final item = ValueNotifier<MediaViewerItem>(_broken);
    addTearDown(item.dispose);
    await _pump(
      tester,
      ValueListenableBuilder(
        valueListenable: item,
        builder: (_, value, _) => StratumMediaPreview(item: value),
      ),
    );

    item.value = _file('song.mp3');
    await tester.pumpAndSettle();
    await tester.tap(_surface);
    await tester.pumpAndSettle();

    expect(_viewer, findsOneWidget);
  });

  testWidgets('a copy of the layers drawn outside the preview reports no '
      'phase', (tester) async {
    final phases = <MediaPreviewPhase>[];
    await tester.pumpWidget(
      themedHost(
        _sized(
          MediaPreviewSurface(
            look: MediaPreviewLook.image,
            item: MediaViewerItem.image(PendingPicture()),
            tag: 'a',
            ground: MediaGroundPictureLink(),
            onPhase: phases.add,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(phases, [MediaPreviewPhase.decoding]);

    // What a flight builds: the shared child, with no preview above it.
    final copy = tester.widget<SharedElement>(find.byType(SharedElement)).child;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      themedHost(_sized(AspectRatio(aspectRatio: 1, child: copy))),
    );
    await tester.pump();

    expect(phases, hasLength(1));
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the ${mode.name} bar takes on-picture colors only over '
        'a drawn picture or preview', (tester) async {
      final theme = mode == ThemeMode.light ? _light : defaultThemeSet.dark!;
      final dark = defaultThemeSet.dark!;
      final picture = ReadyPicture(await pictureOf(tester));
      for (final (name, item, onPicture) in [
        ('picture', MediaViewerItem.image(picture), true),
        ('clip', MediaViewerItem.video(picture), true),
        (
          'preview',
          MediaViewerItem.image(PendingPicture(), preview: picture),
          true,
        ),
        (
          'clip preview',
          MediaViewerItem.video(PendingPicture(), preview: picture),
          true,
        ),
        ('broken picture', _broken, false),
        ('broken clip', const MediaViewerItem.video(BrokenPicture()), false),
        ('shimmer', MediaViewerItem.image(PendingPicture()), false),
        ('clip shimmer', MediaViewerItem.video(PendingPicture()), false),
        (
          'pending preview',
          MediaViewerItem.image(PendingPicture(), preview: PendingPicture()),
          false,
        ),
        ('audio', _file('song.mp3'), false),
        ('text', _file('notes.txt'), false),
        ('file', _file('report.pdf'), false),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: _sized(
                  StratumMediaPreview(
                    item: item,
                    loading: true,
                    progress: 0.4,
                    onRemove: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        final bar = tester.widget<LinearProgressIndicator>(_indicator);
        final barTheme = onPicture ? dark : theme;
        expect(
          bar.color,
          barTheme.color.background.defaults.normalInverse,
          reason: name,
        );
        expect(
          bar.backgroundColor,
          barTheme.color.background.control.progress,
          reason: name,
        );
      }
    });
  }

  testWidgets('a blurred picture shows no sharp copy', (tester) async {
    final picture = ReadyPicture(await pictureOf(tester));
    for (final item in [
      MediaViewerItem.image(picture),
      MediaViewerItem.video(picture),
      MediaViewerItem.image(PendingPicture(), preview: picture),
      MediaViewerItem.video(PendingPicture(), preview: picture),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, StratumMediaPreview(item: item, loading: true));

      expectBlurredAlone(tester, _surface);
    }
  });

  for (final (name, next) in [
    ('dropped', null),
    ('replaced by one still loading', PendingPicture()),
  ]) {
    testWidgets('a preview $name while the picture decodes gives the bar the '
        'colors of the shimmer', (tester) async {
      final small = ReadyPicture(await pictureOf(tester));
      final picture = PendingPicture();
      final item = ValueNotifier(
        MediaViewerItem.image(picture, preview: small),
      );
      addTearDown(item.dispose);
      await _pump(
        tester,
        ValueListenableBuilder(
          valueListenable: item,
          builder: (_, value, _) => StratumMediaPreview(
            item: value,
            loading: true,
            progress: 0.4,
            onRemove: () {},
          ),
        ),
      );

      item.value = MediaViewerItem.image(picture, preview: next);
      await tester.pump();
      await tester.pump();

      expect(find.byType(SkeletonShape), findsOneWidget);
      expect(
        tester.widget<LinearProgressIndicator>(_indicator).color,
        _light.color.background.defaults.normalInverse,
      );
    });
  }

  testWidgets('a preview replaced while the picture decodes gives the bar '
      'the colors of a picture once it draws', (tester) async {
    final small = ReadyPicture(await pictureOf(tester));
    final other = ReadyPicture(await pictureOf(tester));
    final picture = PendingPicture();
    final item = ValueNotifier(MediaViewerItem.image(picture, preview: small));
    addTearDown(item.dispose);
    await _pump(
      tester,
      ValueListenableBuilder(
        valueListenable: item,
        builder: (_, value, _) =>
            StratumMediaPreview(item: value, loading: true, progress: 0.4),
      ),
    );

    item.value = MediaViewerItem.image(picture, preview: other);
    await tester.pump();
    await tester.pump();

    expect(
      tester.widget<LinearProgressIndicator>(_indicator).color,
      defaultThemeSet.dark!.color.background.defaults.normalInverse,
    );
  });

  testWidgets('a clip and a picture that decode with no preview draw a sharp '
      'shimmer', (tester) async {
    for (final item in [
      MediaViewerItem.image(PendingPicture()),
      MediaViewerItem.video(PendingPicture()),
      MediaViewerItem.image(PendingPicture(), preview: PendingPicture()),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, StratumMediaPreview(item: item));

      final blurs = tester.widgetList<ImageFiltered>(
        find.ancestor(
          of: find.byType(SkeletonShape),
          matching: find.byType(ImageFiltered),
        ),
      );
      expect(blurs.where((filtered) => filtered.enabled), isEmpty);
    }
  });

  for (final (language, label) in [
    ('en', 'Cannot preview'),
    ('th', 'ไม่สามารถแสดงตัวอย่างได้'),
  ]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('the $language cannot-preview text or its glyph stays clear '
          'of the name at text scale $scale', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: themedHost(
              Localizations(
                locale: Locale(language),
                delegates: const [DefaultWidgetsLocalizations.delegate],
                child: _sized(
                  const StratumMediaPreview(
                    item: _broken,
                    fileName: 'lunch.png',
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        final box = tester.getRect(_surface);
        final phrase = find.text(label);
        final text = tester.getRect(
          phrase.evaluate().isEmpty
              ? find.byIcon(PhosphorIconsFill.image)
              : phrase,
        );
        final name = tester.getRect(
          find.descendant(
            of: find.byType(MiddleEllipsisText),
            matching: find.byType(Text),
          ),
        );
        expect(text.overlaps(name), isFalse, reason: '$text $name');
        expect(text.top, greaterThanOrEqualTo(box.top));
        expect(text.bottom, lessThanOrEqualTo(name.top));
        expect(text.height, greaterThan(0));
      });
    }
  }

  testWidgets('the cannot-preview text with no name stays centered', (
    tester,
  ) async {
    await _pump(
      tester,
      const StratumMediaPreview(item: _broken),
      width: _phraseWidth,
    );

    expect(
      tester.getCenter(find.text(_cannotPreview)),
      tester.getCenter(_surface),
    );
  });

  testWidgets('the cannot-preview text that clears the name is centered at '
      'text scale 1', (tester) async {
    // The test font is wide: a 100 px box has no room for both.
    await tester.pumpWidget(
      _app(
        const SizedBox(
          width: 120,
          child: StratumMediaPreview(item: _broken, fileName: 'lunch.png'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(
      tester.getCenter(find.text(_cannotPreview)),
      tester.getCenter(_surface),
    );
  });

  testWidgets('the skeleton rows of a text stay above the bar at twice the '
      'text size', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(
          _sized(StratumMediaPreview(item: _file('notes.txt'), loading: true)),
        ),
      ),
    );
    await tester.pump();

    final shapes = find.byType(SkeletonShape);
    expect(shapes, findsNWidgets(3));
    for (var index = 0; index < 3; index++) {
      expect(
        tester.getRect(shapes.at(index)).bottom,
        lessThanOrEqualTo(tester.getRect(_bar).top),
      );
    }
  });

  testWidgets('a preview that lands after its picture leaves it shown', (
    tester,
  ) async {
    final picture = PendingPicture();
    final preview = PendingPicture();
    await _pump(
      tester,
      StratumMediaPreview(
        item: MediaViewerItem.image(picture, preview: preview),
      ),
    );

    picture.arrive(await pictureOf(tester));
    await tester.idle();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    preview.arrive(await pictureOf(tester));
    await tester.idle();
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.tap(_surface);
    await tester.pumpAndSettle();

    expect(_viewer, findsOneWidget);
  });

  testWidgets('a new item starts over from a failed one', (tester) async {
    final item = ValueNotifier<MediaViewerItem>(_broken);
    addTearDown(item.dispose);
    await _pump(
      tester,
      ValueListenableBuilder(
        valueListenable: item,
        builder: (_, value, _) => StratumMediaPreview(item: value),
      ),
      width: _phraseWidth,
    );
    expect(find.text(_cannotPreview), findsOneWidget);

    item.value = MediaViewerItem.image(ReadyPicture(await pictureOf(tester)));
    await tester.pumpAndSettle();
    expect(find.text(_cannotPreview), findsNothing);
    await tester.tap(_surface);
    await tester.pumpAndSettle();

    expect(_viewer, findsOneWidget);
  });

  testWidgets('the remove button runs onRemove alone in every state', (
    tester,
  ) async {
    var removed = 0;
    void remove() => removed++;
    final cases = <StratumMediaPreview>[
      StratumMediaPreview(item: _file('a.pdf'), onRemove: remove),
      StratumMediaPreview(
        item: _file('a.pdf'),
        loading: true,
        onRemove: remove,
      ),
      StratumMediaPreview(
        item: MediaViewerItem.image(PendingPicture()),
        onRemove: remove,
      ),
      StratumMediaPreview(item: _broken, onRemove: remove),
    ];
    for (final preview in cases) {
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, preview);
      removed = 0;

      await tester.tap(_close);
      await tester.pump(const Duration(milliseconds: 400));

      expect(removed, 1);
      expect(_viewer, findsNothing);
    }
  });

  testWidgets('the remove button sits at the left corner in right-to-left '
      'text', (tester) async {
    await _pump(
      tester,
      StratumMediaPreview(item: _file('a.pdf'), onRemove: () {}),
      direction: TextDirection.rtl,
    );

    expect(
      tester.getCenter(_close).dx,
      lessThan(tester.getCenter(_subject).dx),
    );
  });

  testWidgets(
    'a touch at the corner removes and never opens',
    (tester) async {
      var removed = 0;
      await _pump(
        tester,
        StratumMediaPreview(item: _file('a.pdf'), onRemove: () => removed++),
      );
      final box = tester.getRect(_surface);

      await tester.tapAt(box.topRight + const Offset(-2, 2));
      await tester.pump(const Duration(milliseconds: 400));

      expect(removed, 1, reason: '$defaultTargetPlatform');
      expect(_viewer, findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );
}
