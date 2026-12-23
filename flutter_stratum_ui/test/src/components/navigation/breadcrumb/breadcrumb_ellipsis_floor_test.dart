import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_label.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/font_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _fixture = 'test/fixtures/fonts/Inter-Regular.ttf';
const _family = 'InterEllipsisFloor';
const _names = ['Home', 'Shop', 'Shoes', 'Sneakers'];
const _middles = ['Shop', 'Shoes'];

/// Registers the Inter fixture under [family], off the web, where the
/// fixture file can be read; on the web the test font stays.
///
/// A loaded font stays for every later test file of the shard, so the family
/// is one no theme names.
Future<void> _registerInter(
  WidgetTester tester, {
  String family = _family,
}) async {
  if (kIsWeb) return;
  await tester.runAsync(() async {
    final bytes = File(_fixture).readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
  });
}

/// [theme] with each font that is Inter drawn in [_family].
StratumThemeData _inFloorFont(StratumThemeData theme) {
  final typography = theme.typography;
  final fonts = {
    for (final MapEntry(:key, :value) in typography.fonts.entries)
      key: value.family == 'Inter'
          ? value.copyWith(family: _family, source: StratumFontSource.app)
          : value,
  };
  expect(
    fonts.values.any((font) => font.family == _family),
    isTrue,
    reason:
        'No theme font is Inter, so the test would fall back to the test '
        'font and pass without the real glyphs.',
  );
  return theme.copyWith(typography: typography.copyWith(fonts: fonts));
}

/// The pixels of [image] with any alpha inside [rect].
int _inkIn(ui.Image image, ByteData bytes, Rect rect) {
  var count = 0;
  for (var y = rect.top.floor(); y < rect.bottom.ceil(); y++) {
    for (var x = rect.left.floor(); x < rect.right.ceil(); x++) {
      if (x < 0 || y < 0 || x >= image.width || y >= image.height) continue;
      if (bytes.getUint8((y * image.width + x) * 4 + 3) > 0) count++;
    }
  }
  return count;
}

/// The painted pixels of a boundary: [image] and its straight RGBA [bytes].
class _Capture {
  const new(this.image, this.bytes);

  final ui.Image image;
  final ByteData bytes;

  void _each(Rect rect, void Function(int x, int y, int offset) visit) {
    for (var y = rect.top.floor(); y < rect.bottom.ceil(); y++) {
      for (var x = rect.left.floor(); x < rect.right.ceil(); x++) {
        if (x < 0 || y < 0 || x >= image.width || y >= image.height) continue;
        visit(x, y, (y * image.width + x) * 4);
      }
    }
  }

  /// The bounds of the pixels with any alpha inside [rect]; null for none.
  Rect? inkBounds(Rect rect) {
    Rect? bounds;
    _each(rect, (x, y, offset) {
      if (bytes.getUint8(offset + 3) == 0) return;
      final pixel = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
      bounds = bounds?.expandToInclude(pixel) ?? pixel;
    });
    return bounds;
  }

  /// The color of the most opaque pixel inside [rect]; null for no ink.
  Color? strongestInk(Rect rect) {
    Color? strongest;
    var alpha = 0;
    _each(rect, (x, y, offset) {
      final a = bytes.getUint8(offset + 3);
      if (a <= alpha) return;
      alpha = a;
      strongest = Color.fromARGB(
        a,
        bytes.getUint8(offset),
        bytes.getUint8(offset + 1),
        bytes.getUint8(offset + 2),
      );
    });
    return strongest;
  }
}

Future<_Capture> _capture(WidgetTester tester, GlobalKey boundary) async {
  final image = (await tester.runAsync(
    () => (tester.renderObject(find.byKey(boundary)) as RenderRepaintBoundary)
        .toImage(),
  ))!;
  addTearDown(image.dispose);
  final bytes = await tester.runAsync(image.toByteData);
  return _Capture(image, bytes!);
}

/// Whether the red, green, and blue of [a] and [b] differ by at most 2 each.
bool _sameInk(Color a, Color b) =>
    (a.r - b.r).abs() * 255 <= 2 &&
    (a.g - b.g).abs() * 255 <= 2 &&
    (a.b - b.b).abs() * 255 <= 2;

Future<void> _pumpTrail(
  WidgetTester tester,
  GlobalKey boundary, {
  required double width,
  required double scale,
  StratumThemeData? theme,
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
    child: themedHost(
      theme: _inFloorFont(theme ?? fakeTheme),
      RepaintBoundary(
        key: boundary,
        child: SizedBox(
          width: width,
          child: StratumBreadcrumb(
            size: WidgetSize.small,
            separator: const StratumBreadcrumbSeparator.slash(),
            items: [
              for (final name in _names.take(_names.length - 1))
                StratumBreadcrumbItem(label: name, onPressed: () {}),
              StratumBreadcrumbItem(label: _names.last),
            ],
          ),
        ),
      ),
    ),
  ),
);

void main() {
  for (final (name, scale, width) in [
    ('at its text size', 1.0, 120.0),
    ('at twice its text size', 2.0, 260.0),
  ]) {
    testWidgets(
      'a breadcrumb at its least width paints an ellipsis in each middle '
      'label $name',
      (tester) async {
        await _registerInter(tester);
        final boundary = GlobalKey();
        await _pumpTrail(tester, boundary, width: width, scale: scale);
        final origin = tester.getTopLeft(find.byKey(boundary));
        final image = (await tester.runAsync(
          () => (tester.renderObject(
            find.byKey(boundary),
          ) as RenderRepaintBoundary).toImage(),
        ))!;
        addTearDown(image.dispose);
        final bytes = (await tester.runAsync(image.toByteData))!;

        final first = tester.getRect(find.text(_names.first)).shift(-origin);
        expect(
          _inkIn(image, bytes, first),
          greaterThan(0),
          reason: 'the capture holds the first label ink',
        );
        for (final label in _middles) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(label),
          );
          final rect = tester.getRect(find.text(label)).shift(-origin);
          expect(paragraph.didExceedMaxLines, isTrue, reason: label);
          final floor = tester.renderObject<RenderBreadcrumbEllipsisFloor>(
            find.ancestor(
              of: find.text(label),
              matching: find.byType(BreadcrumbEllipsisFloor),
            ),
          );
          expect(floor.isCollapsed, isTrue, reason: label);
          expect(
            _inkIn(image, bytes, rect),
            greaterThan(0),
            reason: '$label label box ${paragraph.size} paints no glyph',
          );
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets('a label painted as a lone ellipsis still reads whole to a '
      'screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    final boundary = GlobalKey();
    await _pumpTrail(tester, boundary, width: 120, scale: 1);

    final floors = tester.renderObjectList<RenderBreadcrumbEllipsisFloor>(
      find.byType(BreadcrumbEllipsisFloor),
    );
    expect(floors.map((floor) => floor.isCollapsed), contains(isTrue));
    for (final label in _middles) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    expect(find.bySemanticsLabel('…'), findsNothing);
    handle.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a label painted as a lone ellipsis sits at the start edge of '
      'its box in right-to-left', (tester) async {
    await _registerInter(tester);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      themedHost(
        textDirection: TextDirection.rtl,
        RepaintBoundary(
          key: boundary,
          child: const SizedBox(
            width: 15,
            child: BreadcrumbLabel(
              label: 'Shop',
              style: TextStyle(
                fontFamily: _family,
                fontSize: 12,
                color: Color(0xFF000000),
              ),
            ),
          ),
        ),
      ),
    );
    final floor = tester.renderObject<RenderBreadcrumbEllipsisFloor>(
      find.byType(BreadcrumbEllipsisFloor),
    );
    expect(floor.isCollapsed, isTrue);

    final capture = await _capture(tester, boundary);
    final ink = capture.inkBounds(Offset.zero & floor.size);
    expect(ink, isNotNull, reason: 'the lone ellipsis paints');
    expect(ink!.right, greaterThanOrEqualTo(floor.size.width - 2));
    expect(ink.left, greaterThanOrEqualTo(2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'a label painted as a lone ellipsis paints it in its own font '
    'once that font registers',
    (tester) async {
      const late = 'InterEllipsisLate';
      final boundary = GlobalKey();
      Future<Rect?> paintedInk() async {
        await tester.pumpWidget(
          themedHost(
            RepaintBoundary(
              key: boundary,
              child: const SizedBox(
                width: 15,
                child: BreadcrumbLabel(
                  label: 'Shop',
                  style: TextStyle(
                    fontFamily: late,
                    fontSize: 12,
                    color: Color(0xFF000000),
                  ),
                ),
              ),
            ),
          ),
        );
        final floor = tester.renderObject<RenderBreadcrumbEllipsisFloor>(
          find.byType(BreadcrumbEllipsisFloor),
        );
        expect(floor.isCollapsed, isTrue);
        final capture = await _capture(tester, boundary);
        return capture.inkBounds(Offset.zero & floor.size);
      }

      final fallback = await paintedInk();
      await _registerInter(tester, family: late);
      await tester.pump();
      final afterRegister = await paintedInk();
      await tester.pumpWidget(const SizedBox());
      final fresh = await paintedInk();

      expect(fresh, isNot(fallback), reason: 'the two fonts paint apart');
      expect(afterRegister, fresh);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    skip: kIsWeb,
  );

  testWidgets('a label painted as a lone ellipsis paints in the label color '
      'and repaints in the new one after a theme change', (tester) async {
    await _registerInter(tester);
    final boundary = GlobalKey();
    final colors = <Color>[];
    for (final theme in [fakeTheme, defaultThemeSet.dark]) {
      await _pumpTrail(tester, boundary, width: 120, scale: 1, theme: theme);
      final label = find.text('Shop');
      final expected = StratumTheme.of(tester.element(label))
          .color
          .text
          .defaults
          .primary;
      final capture = await _capture(tester, boundary);
      final origin = tester.getTopLeft(find.byKey(boundary));
      final ink = capture.strongestInk(tester.getRect(label).shift(-origin));
      expect(ink, isNotNull, reason: 'the lone ellipsis paints');
      expect(_sameInk(ink!, expected), isTrue, reason: '$ink is not $expected');
      colors.add(expected);
    }
    expect(colors.first, isNot(colors.last), reason: 'the themes differ');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
