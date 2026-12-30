import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/file/middle_ellipsis_text.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const _longName = 'a-very-long-quarterly-report.pdf';

Finder get _subject => find.byType(StratumMediaPreview);

MediaViewerFile _file(String name, [String content = 'x']) =>
    MediaViewerFile.bytes(Uint8List.fromList(content.codeUnits), name: name);

MediaViewerItem _fileItem(String name, [String content = 'x']) =>
    MediaViewerItem.file(_file(name, content));

const _broken = MediaViewerItem.image(BrokenPicture());

/// A picture at rest: a failed one draws no tint and no glyph.
Future<ReadyPicture> _ready(WidgetTester tester) async =>
    ReadyPicture(await pictureOf(tester));

Widget _previewIn(
  double width,
  StratumMediaPreview preview, {
  StratumThemeData? theme,
}) => themedHost(
  SizedBox(width: width, child: preview),
  theme: theme,
);

String _drawnName(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find.byType(MiddleEllipsisText),
        matching: find.byType(Text),
      ),
    )
    .data!;

Gradient? _fadeOf(WidgetTester tester) => tester
    .widgetList<ContainerLayout>(
      find.descendant(of: _subject, matching: find.byType(ContainerLayout)),
    )
    .map((layout) => layout.style?.backgroundGradient)
    .nonNulls
    .singleOrNull;

Finder _tinted(Color color) => find.byWidgetPredicate(
  (widget) => widget is ColoredBox && widget.color == color,
);

/// The place of the one widget [finder] matches in the preview's paint order.
int _paintOrderOf(WidgetTester tester, Finder finder) => find
    .descendant(of: _subject, matching: find.byWidgetPredicate((_) => true))
    .evaluate()
    .toList()
    .indexOf(tester.element(finder));

/// Lets a real decode run until the picture draws; it runs off the test clock
/// and takes as long as the machine needs, up to 10 seconds.
Future<ui.Image> _decodedPicture(WidgetTester tester) async {
  ui.Image? drawn() =>
      tester.widgetList<RawImage>(find.byType(RawImage)).firstOrNull?.image;
  for (var step = 0; drawn() == null && step < 500; step++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  return drawn()!;
}

void main() {
  testWidgets('fills the width it is given and takes a square height', (
    tester,
  ) async {
    await tester.pumpWidget(
      _previewIn(200, const StratumMediaPreview(item: _broken)),
    );

    expect(tester.getSize(_subject), const Size(200, 200));
  });

  testWidgets('a ratio gives the height', (tester) async {
    await tester.pumpWidget(
      _previewIn(
        160,
        const StratumMediaPreview(
          item: _broken,
          ratio: StratumMediaRatio.r16x9,
        ),
      ),
    );

    expect(tester.getSize(_subject), const Size(160, 90));
  });

  testWidgets('fills a box with both sides set', (tester) async {
    await tester.pumpWidget(
      themedHost(
        const StratumMediaPreview(
          item: _broken,
          customWidth: 120,
          customHeight: 64,
        ),
      ),
    );

    expect(tester.getSize(_subject), const Size(120, 64));

    await tester.pumpWidget(
      _previewIn(
        200,
        const StratumMediaPreview(item: _broken, customHeight: 64),
      ),
    );

    expect(tester.getSize(_subject), const Size(200, 64));
  });

  testWidgets(
    'draws the play glyph at full opacity at rest, hovered, and pressed',
    (tester) async {
      final picture = await _ready(tester);
      for (final state in [
        FullWidgetState.normal,
        FullWidgetState.hovered,
        FullWidgetState.pressed,
      ]) {
        await tester.pumpWidget(
          _previewIn(
            100,
            StratumMediaPreview(
              item: MediaViewerItem.video(picture),
              state: state,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final glyph = find.byIcon(PhosphorIconsFill.play);
        final theme = StratumTheme.of(tester.element(glyph));
        final color = tester.widget<Icon>(glyph).color!;
        expect(
          color,
          theme.color.icon.defaults.primaryOnColor,
          reason: '$state',
        );
        expect(color.a, 1, reason: '$state');
        expect(
          find.ancestor(of: glyph, matching: find.byType(Opacity)),
          findsNothing,
          reason: '$state',
        );
      }
    },
  );

  testWidgets('a forced hovered or pressed state draws its tint', (
    tester,
  ) async {
    final item = MediaViewerItem.image(await _ready(tester));
    for (final (state, color) in [
      (FullWidgetState.hovered, fakeHover),
      (FullWidgetState.pressed, fakeActive),
    ]) {
      await tester.pumpWidget(
        _previewIn(100, StratumMediaPreview(item: item, state: state)),
      );
      await tester.pumpAndSettle();

      expect(_tinted(color), findsOneWidget, reason: '$state');
    }
  });

  testWidgets('the tint lies under a mark, a glyph, and a text', (
    tester,
  ) async {
    for (final (name, content) in [
      ('report.pdf', find.byType(FileMark)),
      ('song.mp3', find.byIcon(PhosphorIconsFill.musicNotesSimple)),
      ('notes.txt', find.textContaining('x')),
    ]) {
      await tester.pumpWidget(
        _previewIn(
          100,
          StratumMediaPreview(
            item: _fileItem(name),
            state: FullWidgetState.hovered,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final tint = _paintOrderOf(tester, _tinted(fakeHover));
      expect(tint, isNonNegative, reason: name);
      expect(tint, lessThan(_paintOrderOf(tester, content)), reason: name);
    }
  });

  testWidgets('fills a parent that sets both sides', (tester) async {
    await tester.pumpWidget(
      themedHost(
        const SizedBox(
          width: 120,
          height: 64,
          child: StratumMediaPreview(item: _broken),
        ),
      ),
    );

    expect(tester.getSize(_subject), const Size(120, 64));
  });

  testWidgets('a press that outlives the preview throws nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _previewIn(100, const StratumMediaPreview(item: _broken)),
    );
    final finger = await tester.startGesture(tester.getCenter(_subject));
    await tester.pump();

    await tester.pumpWidget(themedHost(const SizedBox.shrink()));
    await finger.up();
    // The tap surface holds a lifted press for the double-tap wait.
    await tester.pump(kDoubleTapTimeout);

    expect(tester.takeException(), isNull);
  });

  testWidgets('theme look: a file mark keeps its label colors in the dark '
      'theme', (tester) async {
    final items = {
      'TXT': MediaViewerItem.file(
        MediaViewerFile.load((_) async => Uint8List(0), name: 'notes.txt'),
      ),
      'PDF': _fileItem('report.pdf'),
    };
    for (final MapEntry(key: label, value: item) in items.entries) {
      final colors = <Color?>[];
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox(
                  width: 100,
                  child: StratumMediaPreview(item: item),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        colors.add(tester.widget<Text>(find.text(label)).style!.color);
      }

      expect(colors.last, colors.first, reason: label);
    }
  });

  for (final (source, app, platform) in [
    ('app', true, false),
    ('platform', false, true),
  ]) {
    testWidgets('reduced motion: with $source reduced motion the hover and '
        'press tint change at once', (tester) async {
      if (platform) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      final item = MediaViewerItem.image(await _ready(tester));
      await tester.pumpWidget(
        themedHost(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: SizedBox(width: 100, child: StratumMediaPreview(item: item)),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);

      await mouse.moveTo(tester.getCenter(_subject));
      await tester.pump();
      expect(_tinted(fakeHover), findsOneWidget);

      await mouse.down(tester.getCenter(_subject));
      await tester.pump();
      expect(_tinted(fakeActive), findsOneWidget);
    });
  }

  testWidgets(
    'draws the music glyph, the PDF mark, and the first lines of a text',
    (tester) async {
      await tester.pumpWidget(
        _previewIn(100, StratumMediaPreview(item: _fileItem('song.mp3'))),
      );
      expect(find.byIcon(PhosphorIconsFill.musicNotesSimple), findsOneWidget);

      await tester.pumpWidget(
        _previewIn(100, StratumMediaPreview(item: _fileItem('report.pdf'))),
      );
      expect(find.byType(FileMark), findsOneWidget);
      expect(find.text('PDF'), findsOneWidget);

      await tester.pumpWidget(
        _previewIn(
          100,
          StratumMediaPreview(
            item: _fileItem('notes.txt', 'Title\n${'line\n' * 40}'),
          ),
        ),
      );
      final text = find.textContaining('Title');
      expect(text, findsOneWidget);
      expect(
        tester.getBottomLeft(text).dy,
        lessThanOrEqualTo(tester.getBottomLeft(_subject).dy),
      );
      expect(tester.widget<Text>(text).maxLines, greaterThan(1));
    },
  );

  testWidgets('shows no name until one is given, then cuts it in the middle', (
    tester,
  ) async {
    await tester.pumpWidget(
      _previewIn(100, StratumMediaPreview(item: _fileItem(_longName))),
    );
    expect(find.byType(MiddleEllipsisText), findsNothing);

    await tester.pumpWidget(
      _previewIn(
        100,
        StratumMediaPreview(item: _fileItem(_longName), fileName: _longName),
      ),
    );

    expect(_drawnName(tester), allOf(contains('…'), endsWith('.pdf')));
  });

  testWidgets('drops hidden direction marks from a shown name', (tester) async {
    await tester.pumpWidget(
      _previewIn(
        200,
        StratumMediaPreview(
          item: _fileItem('a.exe'),
          fileName: 'gpj\u202E.exe',
        ),
      ),
    );

    expect(_drawnName(tester), 'gpj.exe');
  });

  testWidgets('a picture decodes at its box and not at its full size', (
    tester,
  ) async {
    final png = (await tester.runAsync(() async {
      final image = await createTestImage(
        width: 1000,
        height: 1000,
        cache: false,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    }))!;

    await tester.pumpWidget(
      _previewIn(
        100,
        StratumMediaPreview(item: MediaViewerItem.image(MemoryImage(png))),
      ),
    );

    final decoded = await _decodedPicture(tester);
    expect(decoded.width, lessThan(1000));
    expect(decoded.width, greaterThanOrEqualTo(100));
  });

  testWidgets('a new item never keeps the old picture', (tester) async {
    final first = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(
      _previewIn(100, StratumMediaPreview(item: MediaViewerItem.image(first))),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _previewIn(
        100,
        StratumMediaPreview(item: MediaViewerItem.image(PendingPicture())),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is RawImage && widget.image != null,
      ),
      findsNothing,
    );
  });

  testWidgets(
    'theme look: the surface, the glyphs, and the fade of a file name follow '
    'the theme',
    (tester) async {
      final surfaces = <Color?>[];
      final glyphs = <Color?>[];
      for (final data in [defaultThemeSet.light, defaultThemeSet.dark]) {
        await tester.pumpWidget(
          _previewIn(
            100,
            StratumMediaPreview(
              item: _fileItem('song.mp3'),
              fileName: 'song.mp3',
            ),
            theme: data,
          ),
        );
        await tester.pumpAndSettle();
        final glyph = find.byIcon(PhosphorIconsFill.musicNotesSimple);
        glyphs.add(tester.widget<Icon>(glyph).color);

        await tester.pumpWidget(
          _previewIn(
            100,
            StratumMediaPreview(
              item: _fileItem('report.pdf'),
              fileName: 'report.pdf',
            ),
            theme: data,
          ),
        );
        await tester.pumpAndSettle();
        final theme = StratumTheme.of(tester.element(find.byType(FileMark)));
        final fade = _fadeOf(tester)!;
        expect(fade.colors, [
          theme.color.background.defaults.surfaceLight.withValues(alpha: 0),
          theme.color.background.defaults.surfaceLight,
        ]);
        expect(fade.stops, [0, 0.5]);
        surfaces.add(
          tester
              .widget<StackLayout>(
                find
                    .descendant(
                      of: find.byType(MediaPreviewSurface),
                      matching: find.byType(StackLayout),
                    )
                    .first,
              )
              .style
              ?.backgroundColor,
        );
      }

      expect(glyphs.first, isNot(glyphs.last));
      expect(surfaces.first, isNot(surfaces.last));
    },
  );

  testWidgets(
    'text scale: a name and a text at twice the size overflow nothing',
    (tester) async {
      for (final item in [
        _fileItem('notes.txt', 'Title\n${'line\n' * 40}'),
        _fileItem('report.pdf'),
        _broken,
      ]) {
        await tester.pumpWidget(
          themedHost(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: SizedBox(
                width: 100,
                child: StratumMediaPreview(item: item, fileName: _longName),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'screen reader: a preview that does not open reads one image named by its '
    'label, else the item, else the shown name, else the file',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final file = _file('report.pdf');
      final cases = <String, StratumMediaPreview>{
        'Contract': StratumMediaPreview(
          item: MediaViewerItem.file(file, semanticLabel: 'Item'),
          semanticLabel: 'Contract',
          fileName: 'shown.pdf',
          opensViewer: false,
        ),
        'Item': StratumMediaPreview(
          item: MediaViewerItem.file(file, semanticLabel: 'Item'),
          opensViewer: false,
        ),
        'shown.pdf': StratumMediaPreview(
          item: MediaViewerItem.file(file),
          fileName: 'shown.pdf',
          opensViewer: false,
        ),
        'report.pdf': StratumMediaPreview(
          item: MediaViewerItem.file(file),
          opensViewer: false,
        ),
        'holiday.jpg': const StratumMediaPreview(
          item: _broken,
          fileName: 'holiday.jpg',
          opensViewer: false,
        ),
      };

      for (final MapEntry(:key, :value) in cases.entries) {
        await tester.pumpWidget(_previewIn(100, value));

        expect(
          tester.getSemantics(find.byType(MediaPreviewSurface)),
          matchesSemantics(isImage: true, label: key),
          reason: key,
        );
      }
      semantics.dispose();
    },
  );
}
