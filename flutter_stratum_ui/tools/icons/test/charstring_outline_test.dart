import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:icon_font_generator/icon_font_generator.dart';
import 'package:stratum_icons_tool/duotone.dart';
import 'package:test/test.dart';

import 'font_reader.dart';

/// Glyph files the stock encoder 4.1.0 draws wrong: its charstring merge pass
/// drops a line (sparkle, fast-forward, eyedropper) or a curve's start delta
/// (invoice), which shifts every later point of the contour.
const _glyphFiles = [
  'invoice-regular',
  'sparkle-regular',
  'fast-forward-bold',
  'eyedropper-bold',
];

// The seven icon fonts: family, the weight whose files feed it, and whether it
// holds the duotone back layer.
const _families = [
  ('thin', 'thin', false),
  ('light', 'light', false),
  ('regular', 'regular', false),
  ('bold', 'bold', false),
  ('fill', 'fill', false),
  ('duotone', 'duotone', false),
  ('duotone back', 'duotone', true),
];

// The unit-per-em of the icon fonts: emit.dart encodes with normalize: false,
// which scales a glyph to the em.
const _unitsPerEm = 1000;

typedef _Point = math.Point<int>;

/// The path points of [charString], one list per contour, in drawing order.
///
/// Reads a Type 2 charstring with the path operators the encoder emits.
List<List<_Point>> _decode(Uint8List charString) {
  final contours = <List<_Point>>[];
  final stack = <num>[];
  var x = 0;
  var y = 0;

  void add(int dx, int dy) {
    x += dx;
    y += dy;
    contours.last.add(_Point(x, y));
  }

  void move(int dx, int dy) {
    x += dx;
    y += dy;
    contours.add([_Point(x, y)]);
  }

  // A moveto may carry the advance width in front of its operands.
  List<int> operands(int count) {
    final values = [for (final v in stack) v.toInt()];
    return values.sublist(values.length - count);
  }

  var i = 0;
  while (i < charString.length) {
    final b = charString[i++];
    if (b >= 32) {
      if (b <= 246) {
        stack.add(b - 139);
      } else if (b <= 250) {
        stack.add((b - 247) * 256 + charString[i++] + 108);
      } else if (b <= 254) {
        stack.add(-(b - 251) * 256 - charString[i++] - 108);
      } else {
        final fixed = ByteData.sublistView(charString).getInt32(i);
        i += 4;
        stack.add(fixed / 0x10000);
      }
      continue;
    }
    if (b == 28) {
      stack.add(ByteData.sublistView(charString).getInt16(i));
      i += 2;
      continue;
    }
    final args = [for (final v in stack) v.toInt()];
    switch (b) {
      case 21:
        final [dx, dy] = operands(2);
        move(dx, dy);
      case 22:
        move(operands(1).single, 0);
      case 4:
        move(0, operands(1).single);
      case 5:
        for (var k = 0; k < args.length; k += 2) {
          add(args[k], args[k + 1]);
        }
      case 6 || 7:
        var horizontal = b == 6;
        for (final d in args) {
          horizontal ? add(d, 0) : add(0, d);
          horizontal = !horizontal;
        }
      case 8:
        for (var k = 0; k < args.length; k += 6) {
          for (var p = 0; p < 6; p += 2) {
            add(args[k + p], args[k + p + 1]);
          }
        }
      case 27 || 26:
        final horizontal = b == 27;
        var k = 0;
        var lead = 0;
        if (args.length.isOdd) lead = args[k++];
        for (; k < args.length; k += 4) {
          final (a, bx, by, c) = (
            args[k],
            args[k + 1],
            args[k + 2],
            args[k + 3],
          );
          if (horizontal) {
            add(a, lead);
            add(bx, by);
            add(c, 0);
          } else {
            add(lead, a);
            add(bx, by);
            add(0, c);
          }
          lead = 0;
        }
      case 14:
        break;
      default:
        throw StateError('Charstring operator $b is not decoded.');
    }
    stack.clear();
  }
  return contours;
}

/// The contours the encoder is given for [glyph], at font scale and truncated
/// to whole units as the encoder does before it takes deltas.
List<List<_Point>> _outlines(GenericGlyph glyph) {
  final scaled = glyph.resize(
    fontHeight: _unitsPerEm,
    ratioX: glyph.metadata.ratioX,
    ratioY: glyph.metadata.ratioY,
  );
  return [
    for (final outline in scaled.outlines)
      [for (final p in outline.pointList) _Point(p.x.toInt(), p.y.toInt())],
  ];
}

/// [points] without a point equal to the one before it: a zero-length line or
/// a flat curve draws nothing, and the encoder may drop it.
List<_Point> _withoutRepeats(List<_Point> points) => [
  for (var i = 0; i < points.length; i++)
    if (i == 0 || points[i] != points[i - 1]) points[i],
];

/// What differs between [got] and [want], or null when they draw alike.
String? _firstDifference(List<List<_Point>> got, List<List<_Point>> want) {
  if (got.length != want.length) {
    return 'contour count ${got.length}, want ${want.length}';
  }
  for (var c = 0; c < want.length; c++) {
    final drawn = _withoutRepeats(got[c]);
    final expected = _withoutRepeats(want[c]);
    if (drawn.length != expected.length) {
      return 'contour $c point count ${drawn.length}, want ${expected.length}';
    }
    for (var p = 0; p < expected.length; p++) {
      if (drawn[p] != expected[p]) {
        return 'contour $c point $p ${drawn[p]}, want ${expected[p]}';
      }
    }
  }
  return null;
}

/// Encodes [svgs] as one font as emit.dart does, and returns one line per
/// glyph whose charstring draws other than its outline.
List<String> _misdrawn(Map<String, String> svgs) {
  final result = svgToOtf(svgMap: svgs, normalize: false, fontName: 'Probe');
  final strings = FontReader(
    OTFWriter().write(result.font).buffer.asUint8List(),
  ).charStrings;
  return [
    for (final (i, name) in svgs.keys.indexed)
      // The glyphs follow .notdef and space.
      if (_firstDifference(
            _decode(strings[2 + i]),
            _outlines(result.glyphList[i]),
          )
          case final difference?)
        '$name: $difference',
  ];
}

/// The SVG of each glyph set of [weight] in svg/, by file name without the
/// weight, as generate.dart reads them. The duotone files split into the back
/// and the front layer.
Map<String, String> _glyphsOf(String weight, {bool back = false}) {
  final suffix = '-$weight.svg';
  final files = [
    for (final file in Directory('svg').listSync().whereType<File>())
      if (file.uri.pathSegments.last.endsWith(suffix)) file,
  ]..sort((a, b) => a.path.compareTo(b.path));
  return {
    for (final file in files)
      file.uri.pathSegments.last.replaceFirst(suffix, ''): switch (weight) {
        'duotone' => () {
          final split = splitDuotone(file.readAsStringSync());
          return back ? split.back : split.front;
        }(),
        _ => file.readAsStringSync(),
      },
  };
}

void main() {
  group('the encoded glyph outline', () {
    for (final file in _glyphFiles) {
      test('equals the outline of $file.svg', () {
        final svg = File('svg/$file.svg').readAsStringSync();

        expect(_misdrawn({file: svg}), isEmpty);
      });
    }

    for (final (family, weight, back) in _families) {
      test('equals the outline of every glyph of $family', () {
        final svgs = _glyphsOf(weight, back: back);
        final misdrawn = _misdrawn(svgs);

        if (misdrawn.isNotEmpty) {
          fail(
            '${misdrawn.length} of ${svgs.length} glyphs of $family differ; '
            'first: ${misdrawn.take(5).join('; ')}',
          );
        }
      });
    }
  });
}
