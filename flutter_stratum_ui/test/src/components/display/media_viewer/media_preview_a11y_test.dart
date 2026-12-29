import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/rendering.dart' show DebugSemanticsDumpOrder;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/file/middle_ellipsis_text.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/inter_theme.dart';
import '../media/fake_picture.dart';

const _textFloor = 4.5;
const _cannotPreview = 'Cannot preview';

/// The narrowest round width that holds the longest word of the cannot-preview
/// text in the wide test font.
const double _phraseWidth = 120;
const _broken = MediaViewerItem.image(BrokenPicture());

Finder get _surface => find.byType(MediaPreviewSurface);
Finder get _close => find.byType(MediaCloseButton);
Finder get _well =>
    find.ancestor(of: _surface, matching: find.byType(StratumInkWell));

MediaViewerItem _file(String name, [String content = 'x']) =>
    MediaViewerItem.file(
      MediaViewerFile.bytes(Uint8List.fromList(content.codeUnits), name: name),
    );

/// [child] on the page background of [theme], else the light theme.
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  double width = 100,
}) {
  final data = theme ?? defaultThemeSet.light;
  return themedHost(
    ColoredBox(
      color: data.color.background.defaults.normal,
      child: Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: Actions(
          actions: WidgetsApp.defaultActions,
          child: FocusScope(
            autofocus: true,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
    theme: data,
    textDirection: direction,
  );
}

/// Draws [child] and lets its picture report a phase.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  StratumThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  double width = 100,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    _host(child, theme: theme, direction: direction, width: width),
  );
  await tester.pump();
  await tester.pump();
}

/// The WCAG contrast ratio of [text] drawn over [fill].
double _ratio(Color text, Color fill) {
  final top = Color.alphaBlend(text, fill);
  final high = math.max(top.computeLuminance(), fill.computeLuminance());
  final low = math.min(top.computeLuminance(), fill.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

Color _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color!;

Finder get _fade => find.byWidgetPredicate(
  (widget) =>
      widget is ContainerLayout && widget.style?.backgroundGradient != null,
);

List<Color> _fadeColors(WidgetTester tester) =>
    (tester.widget<ContainerLayout>(_fade).style!.backgroundGradient!
            as LinearGradient)
        .colors;

/// The color of the name's fade at [y], or its last stop with no [y].
Color _fadeAt(WidgetTester tester, double? y) {
  final colors = _fadeColors(tester);
  if (y == null) return colors.last;
  final box = tester.getRect(_fade);
  final at = ((y - box.top) / box.height).clamp(0.0, 1.0) * (colors.length - 1);
  final below = math.min(at.floor(), colors.length - 2);
  return Color.lerp(colors[below], colors[below + 1], at - below)!;
}

/// The ratio of each text the preview draws, under [theme]. A name over a
/// picture is measured over a black one and over a white one, at its top edge.
Future<Map<String, double>> _drawnRatios(
  WidgetTester tester,
  StratumThemeData theme,
  ImageProvider picture,
) async {
  final surface = theme.color.background.defaults.surfaceLight;
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);
  final ratios = <String, double>{};

  Future<void> measure(
    String key,
    MediaViewerItem item,
    Color Function(double textTop) fill,
  ) async {
    await _pump(
      tester,
      StratumMediaPreview(item: item, fileName: 'a.bin'),
      theme: theme,
    );
    ratios[key] = _ratio(
      _textColor(tester, 'a.bin'),
      fill(tester.getRect(find.text('a.bin')).top),
    );
  }

  Color overlay(double top, Color under) =>
      Color.alphaBlend(_fadeAt(tester, top), under);
  Color pageEnd() => Color.alphaBlend(_fadeAt(tester, null), surface);

  await measure(
    'image',
    MediaViewerItem.image(picture),
    (top) => overlay(top, black),
  );
  await measure(
    'video',
    MediaViewerItem.video(picture),
    (top) => overlay(top, black),
  );
  await measure(
    'image over white',
    MediaViewerItem.image(picture),
    (top) => overlay(top, white),
  );
  await measure(
    'video over white',
    MediaViewerItem.video(picture),
    (top) => overlay(top, white),
  );
  await measure('audio', _file('song.mp3'), (top) => overlay(top, surface));
  await measure('file', _file('report.pdf'), (_) => pageEnd());
  await measure('text', _file('notes.txt', 'hello'), (_) => pageEnd());
  await measure('failed name', _broken, (_) => surface);
  // With no name the phrase has room to draw.
  await _pump(
    tester,
    const StratumMediaPreview(item: _broken),
    theme: theme,
    width: _phraseWidth,
  );
  ratios['cannot preview'] = _ratio(
    _textColor(tester, _cannotPreview),
    surface,
  );
  // The first lines of a text sit on the surface, above the fade.
  await _pump(
    tester,
    StratumMediaPreview(item: _file('notes.txt', 'hello\nworld')),
    theme: theme,
  );
  final lines = tester.widget<Text>(find.textContaining('world'));
  final spans = (lines.textSpan! as TextSpan).children!.cast<TextSpan>();
  ratios['lines'] = [
    for (final span in spans)
      _ratio(span.style?.color ?? lines.style!.color!, surface),
  ].reduce(math.min);
  return ratios;
}

/// The colors of the outlines [ring] and its child paint.
List<Color> _outlines(WidgetTester tester, Finder ring) {
  final colors = <Color>[];
  expect(
    tester.renderObject(ring),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        colors.add(arguments.whereType<Paint>().single.color);
      }
      return true;
    }),
  );
  return colors;
}

/// A preview of [file] named `a.bin`, [width] wide, in an app of [mode] and
/// [highContrast].
Future<void> _pumpInApp(
  WidgetTester tester,
  String file, {
  required ThemeMode mode,
  required StratumHighContrastMode highContrast,
  double width = 100,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: mode,
      highContrast: highContrast,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: width,
            child: StratumMediaPreview(item: _file(file), fileName: 'a.bin'),
          ),
        ),
      ),
    ),
  );
}

bool _hasFocus(Finder control) => find
    .descendant(
      of: control,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Focus &&
            widget.focusNode == FocusManager.instance.primaryFocus,
      ),
    )
    .evaluate()
    .isNotEmpty;

void main() {
  testWidgets('contrast and labels: the texts hold the floor but for the Figma '
      'look, and every target is labeled', (tester) async {
    final handle = tester.ensureSemantics();
    final picture = ReadyPicture(await pictureOf(tester));
    await _pump(
      tester,
      StratumMediaPreview(item: _file('report.pdf'), onRemove: () {}),
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    final ratios = await _drawnRatios(tester, defaultThemeSet.light, picture);

    for (final key in ['image', 'video', 'lines']) {
      expect(ratios[key], greaterThanOrEqualTo(_textFloor), reason: key);
    }
    // figma look: text.default.tertiary on background.default.surface-light
    expect(ratios['cannot preview'], closeTo(1.83, 0.05));
    // figma look: text.default.primary-on-color on transparent.black fade
    // over a white picture
    expect(ratios['image over white'], closeTo(1.83, 0.05));
    expect(ratios['video over white'], closeTo(1.83, 0.05));
    // figma look: text.default.primary-on-color on transparent.black fade
    expect(ratios['audio'], closeTo(1.93, 0.05));
    // figma look: text.default.secondary on transparent.100
    expect(ratios['file'], closeTo(3.98, 0.05));
    expect(ratios['text'], closeTo(3.98, 0.05));
    // figma look: text.default.secondary on background.default.surface-light
    expect(ratios['failed name'], closeTo(3.94, 0.05));
    handle.dispose();
  });

  testWidgets('contrast in every theme: the texts hold the floor but for the '
      'Figma look', (tester) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final picture = ReadyPicture(await pictureOf(tester));
    final kept = {
      'light cannot preview',
      'light audio',
      'light file',
      'light text',
      'light failed name',
      'dark cannot preview',
      for (final theme in ['light', 'dark', 'light high', 'dark high'])
        for (final kind in ['image', 'video']) '$theme $kind over white',
    };
    final measured = <String, double>{};
    for (final (name, theme) in [
      ('light', defaultThemeSet.light),
      ('dark', defaultThemeSet.dark),
      ('light high', defaultThemeSet.highContrastLight),
      ('dark high', defaultThemeSet.highContrastDark),
    ]) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(highContrast: name.endsWith('high'));
      final ratios = await _drawnRatios(tester, theme!, picture);
      for (final MapEntry(:key, :value) in ratios.entries) {
        measured['$name $key'] = value;
      }
    }
    printOnFailure('$measured');
    for (final MapEntry(:key, :value) in measured.entries) {
      if (kept.contains(key)) continue;
      expect(value, greaterThanOrEqualTo(_textFloor), reason: key);
    }
    // figma look: text.default.primary-on-color on transparent.black fade
    // over a white picture
    for (final theme in ['light', 'dark', 'light high', 'dark high']) {
      for (final kind in ['image', 'video']) {
        final key = '$theme $kind over white';
        expect(measured[key], closeTo(1.83, 0.05), reason: key);
      }
    }
    // figma look: text.default.tertiary on background.default.surface-light
    expect(measured['dark cannot preview'], closeTo(2.19, 0.05));
  });

  testWidgets('contrast in every theme: an audio name takes a file name color '
      'on its own short fade only in light under high contrast', (
    tester,
  ) async {
    Future<(Color, List<Color>, Rect)> drawn(
      String file,
      ThemeMode mode,
      StratumHighContrastMode highContrast,
    ) async {
      await _pumpInApp(tester, file, mode: mode, highContrast: highContrast);
      return (
        _textColor(tester, 'a.bin'),
        _fadeColors(tester),
        tester.getRect(_fade),
      );
    }

    const on = StratumHighContrastMode.on;
    const off = StratumHighContrastMode.off;
    final fileName = await drawn('report.pdf', ThemeMode.light, on);
    final audioName = await drawn('song.mp3', ThemeMode.light, on);
    final plainName = await drawn('song.mp3', ThemeMode.light, off);
    expect(audioName.$1, fileName.$1);
    expect(audioName.$2.first.a, 0);
    expect(audioName.$2.last, fileName.$2.last);
    expect(audioName.$3, plainName.$3);

    for (final (mode, highContrast) in [
      (ThemeMode.dark, on),
      (ThemeMode.light, off),
      (ThemeMode.dark, off),
    ]) {
      final (text, fade, _) = await drawn('song.mp3', mode, highContrast);
      final reason = '$mode $highContrast';
      expect(text, const Color(0xFFFFFFFF), reason: reason);
      expect(
        fade.last.withValues(alpha: 1),
        const Color(0xFF000000),
        reason: reason,
      );
    }
  });

  testWidgets('contrast in every theme: the music glyph of a named audio file '
      'holds 3:1 in light under high contrast', (tester) async {
    final theme = defaultThemeSet.highContrastLight!;
    for (final side in [100.0, 160.0, 240.0, 400.0]) {
      await _pumpInApp(
        tester,
        'song.mp3',
        mode: ThemeMode.light,
        highContrast: StratumHighContrastMode.on,
        width: side,
      );

      // The glyph's foot lies deepest in the fade, which covers it and the
      // surface alike.
      final foot = tester.getRect(
        find.byIcon(PhosphorIconsFill.musicNotesSimple),
      );
      final veil = _fadeAt(tester, foot.bottom);
      final ground = Color.alphaBlend(
        veil,
        theme.color.background.defaults.surfaceLight,
      );
      final glyph = Color.alphaBlend(veil, theme.color.icon.defaults.tertiary);
      expect(_ratio(glyph, ground), greaterThanOrEqualTo(3), reason: '$side');
    }
  });

  testWidgets('keyboard and focus: the preview and the remove button paint a '
      'ring when focused and none idle', (tester) async {
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await _pump(
      tester,
      StratumMediaPreview(item: _file('a.pdf'), onRemove: () {}),
    );
    final rings = [
      find.descendant(of: _well, matching: find.byType(StratumFocusBorder)),
      find.descendant(of: _close, matching: find.byType(StratumFocusBorder)),
    ];

    double strongest(Finder ring) => _outlines(
      tester,
      ring.first,
    ).fold(0, (most, color) => math.max(most, color.a));
    final idle = [for (final ring in rings) strongest(ring)];

    for (final focused in [0, 1]) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      for (final (index, ring) in rings.indexed) {
        expect(
          strongest(ring),
          index == focused ? greaterThan(idle[index]) : idle[index],
          reason: 'focus $focused, ring $index',
        );
      }
    }
  });

  testWidgets('keyboard and focus: Tab reaches the preview, then the remove '
      'button, in both text directions', (tester) async {
    for (final direction in TextDirection.values) {
      await _pump(
        tester,
        StratumMediaPreview(item: _file('a.pdf'), onRemove: () {}),
        direction: direction,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocus(_well), isTrue, reason: '$direction');

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocus(_close), isTrue, reason: '$direction');
    }
  });

  for (final (source, app, platform) in [
    ('app', true, false),
    ('platform', false, true),
  ]) {
    testWidgets('reduced motion: with $source reduced motion the loading look '
        'moves nothing', (tester) async {
      if (platform) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(
            StratumMediaPreview(item: _file('a.pdf'), loading: true),
          ),
        ),
      );
      final bar = tester.getRect(find.byType(MediaPreviewBar));
      await tester.pumpAndSettle();

      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.getRect(find.byType(MediaPreviewBar)), bar);
    });
  }

  testWidgets('text scale: a name, a text, and a failed preview at twice the '
      'size overflow nothing', (tester) async {
    for (final preview in [
      StratumMediaPreview(
        item: _file('notes.txt', 'first\nsecond'),
        fileName: 'notes.txt',
      ),
      StratumMediaPreview(item: _file('notes.txt', 'first'), loading: true),
      const StratumMediaPreview(item: _broken, fileName: 'lunch.png'),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(preview),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'target size: the preview and the remove button meet the platform size',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        StratumMediaPreview(item: _file('a.pdf'), onRemove: () {}),
      );

      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      // The web minimum is 24 px whatever the platform.
      final minimum = switch (defaultTargetPlatform) {
        TargetPlatform.iOS when !kIsWeb => 44.0,
        TargetPlatform.android when !kIsWeb => 48.0,
        _ => 24.0,
      };
      final target = tester.getSemantics(find.bySemanticsLabel('Remove a.pdf'));
      expect(target.rect.width, greaterThanOrEqualTo(minimum));
      expect(target.rect.height, greaterThanOrEqualTo(minimum));
      handle.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'target size: a center tap opens a small preview with a remove button, and '
    'a corner tap removes',
    (tester) async {
      final handle = tester.ensureSemantics();
      final minimum = switch (defaultTargetPlatform) {
        TargetPlatform.iOS when !kIsWeb => 44.0,
        TargetPlatform.android when !kIsWeb => 48.0,
        _ => 24.0,
      };
      // Each box, and whether it has room for the platform's target.
      for (final (size, isRoomy) in [
        (const Size(48, 48), false),
        (const Size(64, 64), false),
        (const Size(100, 100), true),
        (const Size(100, 56), true),
        (const Size(120, 64), true),
        (const Size(56, 100), true),
      ]) {
        for (final direction in TextDirection.values) {
          var opened = 0;
          var removed = 0;
          await _pump(
            tester,
            Center(
              child: StratumMediaPreview(
                item: _file('a.pdf'),
                customWidth: size.width,
                customHeight: size.height,
                onPressed: () => opened++,
                onRemove: () => removed++,
              ),
            ),
            direction: direction,
            width: 120,
          );
          final box = tester.getRect(_surface);
          // Inside the drawn button at every size: it sits up to 8 px in.
          final corner = direction == TextDirection.ltr
              ? box.topRight + const Offset(-16, 16)
              : box.topLeft + const Offset(16, 16);
          final reason = '$size $direction';
          expect(box.size, size, reason: reason);

          await tester.tapAt(box.center);
          await tester.pump(const Duration(milliseconds: 400));
          expect((opened, removed), (1, 0), reason: reason);

          await tester.tapAt(corner);
          await tester.pump(const Duration(milliseconds: 400));
          expect((opened, removed), (1, 1), reason: reason);

          final target = tester
              .getSemantics(find.bySemanticsLabel('Remove a.pdf'))
              .rect
              .size;
          if (isRoomy) {
            expect(target, Size.square(minimum), reason: reason);
          } else {
            expect(
              target.shortestSide,
              greaterThanOrEqualTo(24),
              reason: reason,
            );
          }
        }
      }
      handle.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('text scale: a failed preview draws its whole text or the broken '
      'picture glyph, and its name keeps the words', (tester) async {
    final handle = tester.ensureSemantics();
    await registerInter(tester);
    for (final (size, scale, name, spacing, isWhole) in [
      (const Size(100, 100), 1.0, null, null, true),
      (const Size(100, 100), 1.0, 'lunch.png', null, true),
      (const Size(100, 100), 2.0, null, null, false),
      (const Size(100, 100), 1.0, null, 12.0, false),
      (const Size(48, 120), 1.0, null, null, false),
      (const Size(64, 64), 1.0, 'lunch.png', null, false),
      (const Size(48, 48), 2.0, 'lunch.png', null, false),
      (const Size(32, 32), 1.0, 'lunch.png', null, false),
      (const Size(32, 32), 2.0, null, null, false),
      (const Size(12, 12), 1.0, null, null, false),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            textScaler: TextScaler.linear(scale),
            letterSpacingOverride: spacing,
          ),
          child: _host(
            Center(
              child: StratumMediaPreview(
                item: _broken,
                semanticLabel: 'Lunch',
                fileName: name,
                customWidth: size.width,
                customHeight: size.height,
              ),
            ),
            theme: inInter(defaultThemeSet.light),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final reason = '$size at $scale, spacing $spacing, name $name';
      final text = find.text(_cannotPreview);
      final glyph = find.byIcon(PhosphorIconsFill.image);
      expect(text, isWhole ? findsOneWidget : findsNothing, reason: reason);
      expect(glyph, isWhole ? findsNothing : findsOneWidget, reason: reason);
      final drawn = tester.getRect(isWhole ? text : glyph);
      final box = tester.getRect(_surface);
      expect(box.expandToInclude(drawn), box, reason: reason);
      if (!isWhole) {
        expect(
          drawn.shortestSide,
          greaterThanOrEqualTo(math.min(16, size.shortestSide)),
          reason: reason,
        );
      }
      expect(
        find.bySemanticsLabel('Open picture, Lunch, $_cannotPreview'),
        findsOneWidget,
        reason: reason,
      );
    }
    handle.dispose();
  });

  testWidgets('text scale: a failed box too small for the name draws the glyph '
      'alone, centered', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const Center(
        child: StratumMediaPreview(
          item: _broken,
          fileName: 'lunch.png',
          customWidth: 32,
          customHeight: 32,
        ),
      ),
    );

    expect(find.byType(MiddleEllipsisText), findsNothing);
    expect(
      tester.getCenter(find.byIcon(PhosphorIconsFill.image)),
      tester.getCenter(_surface),
    );
    expect(
      find.bySemanticsLabel('Open picture, lunch.png, Cannot preview'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('screen reader: a button that opens, disabled while loading or '
      'failed', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (preview, label) in [
      (
        StratumMediaPreview(item: _file('report.pdf'), loading: true),
        'Open file, report.pdf, Loading',
      ),
      (
        StratumMediaPreview(
          item: _file('report.pdf'),
          loading: true,
          progress: 0.4,
        ),
        'Open file, report.pdf, Loading, 40%',
      ),
      (
        const StratumMediaPreview(item: _broken, semanticLabel: 'Lunch'),
        'Open picture, Lunch, Cannot preview',
      ),
      (
        StratumMediaPreview(
          item: _file('report.pdf'),
          loading: true,
          progress: 0.4,
          loadingLabel: 'Sending',
        ),
        'Open file, report.pdf, Sending, 40%',
      ),
      (
        StratumMediaPreview(
          item: _file('report.pdf'),
          loading: true,
          openLabel: 'See it',
        ),
        'See it, Loading',
      ),
      (
        const StratumMediaPreview(
          item: _broken,
          semanticLabel: 'Lunch',
          cannotPreviewLabel: 'No view',
        ),
        'Open picture, Lunch, No view',
      ),
      (
        StratumMediaPreview(
          item: MediaViewerItem.image(PendingPicture()),
          semanticLabel: 'Lunch',
          progress: 0.4,
        ),
        'Open picture, Lunch, Loading',
      ),
    ]) {
      await _pump(tester, preview);

      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        matchesSemantics(
          label: label,
          isButton: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
    }
    await _pump(
      tester,
      StratumMediaPreview(
        item: _file('a.pdf'),
        semanticLabel: 'Lunch',
        loading: true,
        opensViewer: false,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Lunch, Loading')),
      matchesSemantics(label: 'Lunch, Loading', isImage: true),
    );
    handle.dispose();
  });

  testWidgets("screen reader: the remove button is the preview's sibling and "
      'its next node', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      StratumMediaPreview(item: _file('report.pdf'), onRemove: () {}),
    );

    final preview = tester.getSemantics(
      find.bySemanticsLabel('Open file, report.pdf'),
    );
    final remove = tester.getSemantics(
      find.bySemanticsLabel('Remove report.pdf'),
    );
    expect(remove.parent, preview.parent);
    final ordered = preview.parent!.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    );
    expect(ordered.indexOf(remove), ordered.indexOf(preview) + 1);
    handle.dispose();
  });

  testWidgets(
    'screen reader: the remove button names the file, else its kind',
    (tester) async {
      final handle = tester.ensureSemantics();
      final picture = ReadyPicture(await pictureOf(tester));
      for (final (item, removeLabel, name) in [
        (_file('report.pdf'), 'Take out', 'Take out'),
        (MediaViewerItem.image(picture), null, 'Remove photo'),
        (MediaViewerItem.video(picture), null, 'Remove video'),
        (_file('\u202E'), null, 'Remove file'),
      ]) {
        await _pump(
          tester,
          StratumMediaPreview(
            item: item,
            removeLabel: removeLabel,
            onRemove: () {},
          ),
        );

        expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
      }
      handle.dispose();
    },
  );

  testWidgets('color-only meaning: a failed preview says so and a loading one '
      'draws its bar under high contrast', (tester) async {
    Widget host(Widget child) => StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      highContrast: StratumHighContrastMode.on,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(width: _phraseWidth, child: child),
        ),
      ),
    );
    await tester.pumpWidget(host(const StratumMediaPreview(item: _broken)));
    await tester.pump();
    await tester.pump();
    expect(find.text(_cannotPreview), findsOneWidget);

    await tester.pumpWidget(
      host(StratumMediaPreview(item: _file('a.pdf'), loading: true)),
    );
    expect(find.byType(MediaPreviewBar), findsOneWidget);
  });

  testWidgets('pointer and drag: the preview opens and the remove button '
      'removes by one tap', (tester) async {
    var opened = 0;
    var removed = 0;
    await _pump(
      tester,
      StratumMediaPreview(
        item: _file('a.pdf'),
        onPressed: () => opened++,
        onRemove: () => removed++,
      ),
    );

    await tester.tap(_surface);
    await tester.tap(_close);
    await tester.pump(const Duration(milliseconds: 400));

    expect((opened, removed), (1, 1));
    expect(find.byType(MediaViewer), findsNothing);
  });

  testWidgets('mouse cursor: the arrow while loading, decoding, and failed, '
      'and the tap cursor on the remove button', (tester) async {
    for (final preview in [
      StratumMediaPreview(item: _file('a.pdf'), loading: true),
      StratumMediaPreview(item: MediaViewerItem.image(PendingPicture())),
      const StratumMediaPreview(item: _broken),
    ]) {
      await _pump(tester, preview);

      // A surface that leaves its cursor to the platform shows the hand on the
      // web, so the arrow is set.
      expect(
        tester.widget<StratumInkWell>(_well).mouseCursor,
        SystemMouseCursors.basic,
      );
      expect(
        await cursorAt(tester, tester.getCenter(_surface)),
        SystemMouseCursors.basic,
      );
    }
    await _pump(
      tester,
      StratumMediaPreview(item: _file('a.pdf'), onRemove: () {}),
    );
    expect(await cursorAt(tester, tester.getCenter(_close)), enabledTapCursor);
  });

  testWidgets('theme look: the failed text follows the theme', (tester) async {
    final colors = <Color>[];
    for (final theme in [defaultThemeSet.light, defaultThemeSet.dark]) {
      await _pump(
        tester,
        const StratumMediaPreview(item: _broken),
        theme: theme,
        width: _phraseWidth,
      );
      colors.add(_textColor(tester, _cannotPreview));
    }

    expect(colors.first, isNot(colors.last));
  });
}
