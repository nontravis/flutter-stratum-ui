import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_key_icon.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// Pictures are read at this pixel ratio.
const _ratio = 8.0;

/// Half a logical pixel: how far an ink box may sit from the drawn numbers.
const _tolerance = 0.5;

/// Each key with its ink width and height, and how far its ink is raised,
/// all in em of the glyph size.
const _icons = <(String, StratumKey, double, double, double)>[
  ('command', StratumKey.command(), 0.607, 0.607, 0),
  ('shift', StratumKey.shift(), 0.640, 0.563, 0),
  ('option', StratumKey.option(), 0.581, 0.606, 0),
  ('control', StratumKey.control(), 0.544, 0.357, 0.18),
  ('up arrow', StratumKey.character('↑'), 0.48, 0.60, 0),
  ('down arrow', StratumKey.character('↓'), 0.48, 0.60, 0),
  ('left arrow', StratumKey.character('←'), 0.60, 0.48, 0),
  ('right arrow', StratumKey.character('→'), 0.60, 0.48, 0),
  ('return', StratumKey.character('↵'), 0.60, 0.56, 0),
  ('backspace', StratumKey.character('⌫'), 0.66, 0.50, 0),
];

const _symbols = ['⌘', '⇧', '⌥', '⌃', '↑', '↓', '←', '→', '↵', '⌫'];

/// A flat white face, so only the key's ink is dark.
const _plainFace = WidgetStyle(
  backgroundColor: Color(0xFFFFFFFF),
  backgroundGradient: LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
  ),
  border: Border(),
  dropShadow: [],
);

final GlobalKey<State<StatefulWidget>> _boundary = GlobalKey();

/// The dark pixels of a picture: their box in logical pixels, their mean
/// position, and their count.
typedef _Ink = ({Rect box, Offset mean, int count});

Widget _host(
  Widget child, {
  double textScale = 1,
  bool boldText = false,
  TextDirection direction = TextDirection.ltr,
}) => MediaQuery(
  data: MediaQueryData(
    size: const Size(400, 800),
    textScaler: TextScaler.linear(textScale),
    boldText: boldText,
  ),
  child: themedHost(
    Directionality(
      textDirection: direction,
      child: RepaintBoundary(key: _boundary, child: child),
    ),
  ),
);

/// A mobile window, where the theme adds no window scale to text.
void _useMobileWindow(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<(int, int, ByteData)> _picture(WidgetTester tester) async {
  final render = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  return (await tester.runAsync(() async {
    final image = await render.toImage(pixelRatio: _ratio);
    final data = await image.toByteData();
    final size = (image.width, image.height);
    image.dispose();
    return (size.$1, size.$2, data!);
  }))!;
}

/// The dark, opaque pixels above [below], in logical pixels from the
/// picture's top left.
Future<_Ink> _ink(WidgetTester tester, {double below = double.infinity}) async {
  final (width, height, data) = await _picture(tester);
  var left = width;
  var top = height;
  var right = -1;
  var bottom = -1;
  var count = 0;
  var sumX = 0.0;
  var sumY = 0.0;
  for (var y = 0; y < math.min(height, below * _ratio); y++) {
    for (var x = 0; x < width; x++) {
      final at = (y * width + x) * 4;
      if (data.getUint8(at + 3) < 128 || data.getUint8(at) >= 128) continue;
      left = math.min(left, x);
      top = math.min(top, y);
      right = math.max(right, x);
      bottom = math.max(bottom, y);
      sumX += x + 0.5;
      sumY += y + 0.5;
      count++;
    }
  }
  expect(count, greaterThan(0), reason: 'no ink in the picture');
  return (
    box: Rect.fromLTRB(
      left / _ratio,
      top / _ratio,
      (right + 1) / _ratio,
      (bottom + 1) / _ratio,
    ),
    mean: Offset(sumX / count / _ratio, sumY / count / _ratio),
    count: count,
  );
}

void _expectBox(Rect ink, Rect drawn) {
  expect(ink.left, moreOrLessEquals(drawn.left, epsilon: _tolerance));
  expect(ink.top, moreOrLessEquals(drawn.top, epsilon: _tolerance));
  expect(ink.right, moreOrLessEquals(drawn.right, epsilon: _tolerance));
  expect(ink.bottom, moreOrLessEquals(drawn.bottom, epsilon: _tolerance));
}

Widget _cap(StratumKey key, {WidgetSize size = WidgetSize.large}) =>
    StratumShortcut(keyboardKey: key, size: size, customStyle: _plainFace);

List<String> _iconSymbols(WidgetTester tester) => [
  for (final icon in tester.widgetList<ShortcutKeyIcon>(
    find.byType(ShortcutKeyIcon),
  ))
    icon.symbol,
];

void _expectNoSymbolText() {
  for (final symbol in _symbols) {
    expect(find.text(symbol), findsNothing);
  }
}

RenderObject _painter(WidgetTester tester) => tester.renderObject(
  find.descendant(
    of: find.byType(StratumShortcut),
    matching: find.byType(CustomPaint),
  ),
);

void main() {
  group('a key icon', () {
    for (final (name, key, width, height, raise) in _icons) {
      for (final (size, side, em) in [
        (WidgetSize.small, 14.0, 12.0),
        (WidgetSize.medium, 18.0, 14.0),
        (WidgetSize.large, 22.0, 16.0),
      ]) {
        testWidgets('$name is drawn, not typed, in its drawn box on a '
            '${size.name} cap', (tester) async {
          _useMobileWindow(tester);
          await tester.pumpWidget(_host(_cap(key, size: size)));

          final ink = await _ink(tester);

          _expectNoSymbolText();
          _expectBox(
            ink.box,
            Rect.fromCenter(
              center: Offset((side + 2) / 2, side / 2 - raise * em),
              width: width * em,
              height: height * em,
            ),
          );
        });
      }

      testWidgets('$name leaves the cap as large as a letter does', (
        tester,
      ) async {
        _useMobileWindow(tester);
        for (final size in [
          WidgetSize.small,
          WidgetSize.medium,
          WidgetSize.large,
        ]) {
          for (final scale in [1.0, 2.0]) {
            await tester.pumpWidget(
              _host(
                _cap(const StratumKey.character('K'), size: size),
                textScale: scale,
              ),
            );
            await tester.pumpAndSettle();
            final letter = tester.getSize(find.byType(StratumShortcut));
            await tester.pumpWidget(
              _host(_cap(key, size: size), textScale: scale),
            );
            await tester.pumpAndSettle();

            expect(tester.getSize(find.byType(StratumShortcut)), letter);
          }
        }
      });
    }

    for (final (name, symbol, toward) in [
      ('up', '↑', const Offset(0, -1)),
      ('down', '↓', const Offset(0, 1)),
      ('left', '←', const Offset(-1, 0)),
      ('right', '→', const Offset(1, 0)),
    ]) {
      testWidgets('the $name arrow points $name, in right to left too', (
        tester,
      ) async {
        _useMobileWindow(tester);
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            _host(_cap(StratumKey.character(symbol)), direction: direction),
          );

          final ink = await _ink(tester);

          final lean = ink.mean - ink.box.center;
          expect(
            lean.dx * toward.dx + lean.dy * toward.dy,
            greaterThan(0.5),
            reason: direction.name,
          );
        }
      });
    }

    testWidgets('takes the glyph color and draws one path, so a see-through '
        'color never doubles', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumShortcut(keyboardKey: StratumKey.command())),
      );

      expect(
        _painter(tester),
        paints..path(
          color: fakeTextColors[FontColor.secondary],
          style: PaintingStyle.stroke,
        ),
      );
      expect(_painter(tester), paintsExactlyCountTimes(#drawPath, 1));
    });

    testWidgets('takes the on-color glyph color on a dark surface', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const StratumShortcutGroup(keys: [StratumKey.shift()], onColor: true),
        ),
      );

      expect(
        tester.renderObject(
          find.descendant(
            of: find.byType(StratumShortcutGroup),
            matching: find.byType(CustomPaint),
          ),
        ),
        paints..path(color: fakeTextColors[FontColor.primaryOnColor]),
      );
    });

    testWidgets('grows with the text scale', (tester) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(
        _host(_cap(const StratumKey.command()), textScale: 2),
      );

      final ink = await _ink(tester);

      expect(ink.box.width, moreOrLessEquals(0.607 * 32, epsilon: _tolerance));
      expect(ink.box.height, moreOrLessEquals(0.607 * 32, epsilon: _tolerance));
    });

    testWidgets('has a heavier stroke under the system Bold Text', (
      tester,
    ) async {
      _useMobileWindow(tester);
      Future<_Ink> draw({required bool boldText}) async {
        await tester.pumpWidget(
          _host(
            _cap(const StratumKey.character('←')),
            textScale: 2,
            boldText: boldText,
          ),
        );
        await tester.pumpAndSettle();
        return _ink(tester);
      }

      final regular = await draw(boldText: false);
      final bold = await draw(boldText: true);

      expect(bold.count / regular.count, inInclusiveRange(1.15, 1.35));
    });

    for (final (name, key, text) in const [
      ('a label', StratumKey.command(label: 'Cmd'), 'Cmd'),
      ('a labeled arrow', StratumKey.character('↑', label: 'Up'), 'Up'),
      ('Esc', StratumKey.character('Esc'), 'Esc'),
      ('Return', StratumKey.character('Return'), 'Return'),
      ('Enter', StratumKey.character('Enter'), 'Enter'),
      ('a letter', StratumKey.character('K'), 'K'),
    ]) {
      testWidgets('$name stays text', (tester) async {
        await tester.pumpWidget(themedHost(StratumShortcut(keyboardKey: key)));

        expect(find.text(text), findsOneWidget);
      });
    }
  });

  group('a symbol given as text', () {
    for (final (name, key) in const [
      ('typed as a character', StratumKey.character('⌘')),
      ('given as a label', StratumKey.control(label: '⌘')),
    ]) {
      testWidgets('$name draws the icon', (tester) async {
        await tester.pumpWidget(themedHost(StratumShortcut(keyboardKey: key)));

        _expectNoSymbolText();
        expect(_iconSymbols(tester), ['⌘']);
      });
    }

    testWidgets('given as the word of a large cap draws the icon under the '
        "key's own", (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumLargeShortcut(
            keyboardKey: StratumKey.control(label: '⌘'),
          ),
        ),
      );

      _expectNoSymbolText();
      expect(_iconSymbols(tester), ['⌃', '⌘']);
    });
  });

  group('a large cap icon', () {
    for (final (name, key, word, width, height, atStart) in const [
      ('shift', StratumKey.shift(), 'shift', 0.640, 0.563, true),
      ('command', StratumKey.command(), 'command', 0.607, 0.607, false),
    ]) {
      testWidgets('$name sits over its word at the '
          '${atStart ? 'start' : 'end'} edge', (tester) async {
        _useMobileWindow(tester);
        await tester.pumpWidget(
          _host(
            StratumLargeShortcut(keyboardKey: key, customStyle: _plainFace),
          ),
        );
        final origin = tester.getTopLeft(find.byKey(_boundary));
        final label = tester.getRect(find.text(word)).shift(-origin);

        final ink = await _ink(tester, below: label.top);

        _expectNoSymbolText();
        expect(
          ink.box.width,
          moreOrLessEquals(width * 12, epsilon: _tolerance),
        );
        expect(
          ink.box.height,
          moreOrLessEquals(height * 12, epsilon: _tolerance),
        );
        // The test font's character is one em wide, and the icon sits in the
        // middle of that cell.
        expect(
          ink.box.center.dx,
          moreOrLessEquals(
            atStart ? label.left + 6 : label.right - 6,
            epsilon: _tolerance,
          ),
        );
      });
    }

    testWidgets('an arrow draws at the size of its character, in the middle '
        'of the face', (tester) async {
      _useMobileWindow(tester);
      await tester.pumpWidget(
        _host(
          const StratumLargeShortcut(
            keyboardKey: StratumKey.character('K'),
            customStyle: _plainFace,
          ),
        ),
      );
      final em = tester.widget<Text>(find.text('K')).style!.fontSize!;
      final letterHeight = tester.getSize(find.byKey(_boundary)).height;
      await tester.pumpWidget(
        _host(
          const StratumLargeShortcut(
            keyboardKey: StratumKey.character('←'),
            customStyle: _plainFace,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byKey(_boundary));

      final ink = await _ink(tester);

      _expectNoSymbolText();
      expect(size.height, letterHeight);
      _expectBox(
        ink.box,
        Rect.fromCenter(
          center: Offset(size.width / 2, (size.height - 4) / 2),
          width: 0.60 * em,
          height: 0.48 * em,
        ),
      );
    });
  });
}
