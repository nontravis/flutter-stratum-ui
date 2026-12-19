import 'dart:math';

import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

/// A copy of the renderer's transform validator, which its package keeps
/// private; a row below proves the copy agrees with the renderer.
final RegExp _rendererTransformPattern = RegExp(r'^( *,?([^(]+)\(([^)]*)\))*$');

/// The start of the error the renderer throws when its validator refuses a
/// transform.
const String _validatorError = 'illegal or unsupported transform';

const String _root =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">';

/// Whether the renderer's validator refuses [value] as the `transform` of a
/// group: any other outcome, a later throw included, means it matched.
bool _rendererRefuses(String value) {
  try {
    parseWithoutOptimizers(
      '$_root<g transform="$value"><rect width="1" height="1"/></g></svg>',
    );
  } on Object catch (error) {
    return error is StateError && error.message.startsWith(_validatorError);
  }
  return false;
}

bool _isUnreadable(String value) =>
    svgTransformFault(value) == SvgTransformFault.unreadable;

/// A copy of the renderer's color number, which its package keeps private.
const String _rendererColorNumber = r'(-?(?:\d*\.?\d+|\d+\.)%?)';

/// The renderer's color number without the form that ends in a dot, which the
/// install refuses.
const String _boundedColorNumber = r'(-?\d*\.?\d+%?)';

/// A copy of the renderer's `rgb` or `hsl` color pattern for [name], over
/// [number]; a row below proves the copy agrees with the renderer.
String _colorPattern(String name, String number) {
  final legacy = '$number\\s*,\\s*$number\\s*,\\s*$number(?:\\s*,\\s*$number)?';
  final modern = '$number\\s+$number\\s+$number(?:\\s*\\/\\s*$number)?';
  return '${name}a?\\(\\s*(?:$legacy|$modern)\\s*\\)';
}

bool _namesRgb(String value) => value.toLowerCase().startsWith('rgb');

/// The renderer's pattern for [value]'s name, unanchored as it reads it.
RegExp _rendererColorMatcher(String value) => RegExp(
  _colorPattern(_namesRgb(value) ? 'rgb' : 'hsl', _rendererColorNumber),
  caseSensitive: false,
);

RegExp _anchoredBoundedMatcher(String name) => RegExp(
  '^${_colorPattern(name, _boundedColorNumber)}\$',
  caseSensitive: false,
);

final RegExp _rgbBoundedMatcher = _anchoredBoundedMatcher('rgb');
final RegExp _hslBoundedMatcher = _anchoredBoundedMatcher('hsl');

/// Whether the renderer's pattern, anchored and over a number that never ends
/// in a dot, matches the whole of [value].
bool _boundedPatternMatches(String value) =>
    (_namesRgb(value) ? _rgbBoundedMatcher : _hslBoundedMatcher).hasMatch(
      value,
    );

/// The recognizer read against the bounded pattern over many values.
final class _ColorDifferential {
  /// Reads every value of [values] with both.
  new(Iterable<String> values) {
    for (final value in values) {
      final isRefused = isSvgColorRefused(value);
      if (!isRefused) passed++;
      if (isRefused == _boundedPatternMatches(value)) mismatches.add(value);
    }
  }

  /// The values the two disagree on.
  final List<String> mismatches = [];

  /// How many values the recognizer passes.
  int passed = 0;
}

/// Whether the renderer reads the color [value] as the `fill` of a rect: it
/// throws an [ArgumentError] when its color pattern finds no match.
bool _rendererReadsColor(String value) {
  try {
    parseWithoutOptimizers(
      '$_root<rect width="1" height="1" fill="$value"/></svg>',
    );
  } on Object catch (error) {
    return !(error is ArgumentError &&
        '${error.message}'.startsWith('Invalid CSS'));
  }
  return true;
}

/// Every string of 1 to [maxLength] code units over [alphabet].
Iterable<String> _allStrings(String alphabet, int maxLength) sync* {
  var level = [''];
  for (var length = 1; length <= maxLength; length++) {
    level = [
      for (final prefix in level)
        for (var i = 0; i < alphabet.length; i++) prefix + alphabet[i],
    ];
    yield* level;
  }
}

/// A value of 1 to [maxTokens] tokens drawn from [tokens] by [random].
String _randomValue(Random random, List<String> tokens, int maxTokens) {
  final count = 1 + random.nextInt(maxTokens);
  return [for (var i = 0; i < count; i++) tokens[random.nextInt(tokens.length)]]
      .join();
}

void main() {
  group('svg transform text', () {
    test(
      'the copied pattern agrees with the renderer on hand-picked values',
      () {
        const values = [
          'translate(1)',
          'translate(1) scale(2)',
          ',scale(2)',
          'translate(1 2 3)',
          'rotate()',
          'translate((1)',
          'translate(1))scale(2)',
          'a(1)x',
          'translate(1)x',
          'translate(1),',
          'a(1) a(1) a(1)x',
          '(1)',
          'a',
          ')(',
        ];

        for (final value in values) {
          expect(
            _rendererTransformPattern.hasMatch(value),
            !_rendererRefuses(value),
            reason: value,
          );
        }
      },
    );

    test('the scanner refuses exactly what the renderer pattern refuses, on '
        'every short value over spaces, commas, parentheses, a name, and a '
        'newline', () {
      final mismatches = [
        for (final value in _allStrings(' ,()a\n', 6))
          if (_isUnreadable(value) == _rendererTransformPattern.hasMatch(value))
            value,
      ];

      expect(mismatches, isEmpty);
    });

    test('the scanner refuses exactly what the renderer pattern refuses, on '
        'seeded random values of transform tokens', () {
      const tokens = [
        'translate',
        'a',
        '1',
        '1e5',
        ' ',
        ',',
        '\t',
        '\n',
        ' ',
        '(',
        ')',
      ];
      final random = Random(20261209);
      final mismatches = [
        for (var i = 0; i < 2000; i++)
          if (_randomValue(random, tokens, 12) case final value
              when _isUnreadable(value) ==
                  _rendererTransformPattern.hasMatch(value))
            value,
      ];

      expect(mismatches, isEmpty);
    });

    test('an empty value takes no rule', () {
      expect(svgTransformFault(''), isNull);
    });

    test('a value of at most the length cap is read by the pattern', () {
      final matching = '${'translate(1)' * 85}a(1)';
      final unmatched = '${'a(1)' * 255}xxxx';

      expect(matching, hasLength(maxSvgTransformLength));
      expect(unmatched, hasLength(maxSvgTransformLength));
      expect(svgTransformFault(matching), isNull);
      expect(svgTransformFault(unmatched), SvgTransformFault.unreadable);
    });

    test(
      'a value past the length cap is too long whether it matches or not',
      () {
        final matching = '${'translate(1)' * 85}ab(1)';
        final unmatched = '${'a(1)' * 256}x';

        expect(matching, hasLength(maxSvgTransformLength + 1));
        expect(unmatched, hasLength(maxSvgTransformLength + 1));
        expect(svgTransformFault(matching), SvgTransformFault.tooLong);
        expect(svgTransformFault(unmatched), SvgTransformFault.tooLong);
      },
    );
  });

  group('svg color text', () {
    const nineteenDigitAlpha = 'rgba(255, 255, 255, 0.30000001192092896)';
    final sixteen = '-${'1' * 14}%';
    final seventeen = '-${'1' * 15}%';
    final sixteenSpaces = ' ' * maxSvgColorPart;
    final seventeenSpaces = ' ' * (maxSvgColorPart + 1);
    final handRows = <(String, bool)>[
      ('rgb(1,2,3)', false),
      ('RGB(1,2,3)', false),
      ('Hsla(1 2 3 / 4)', false),
      ('rgb(3.137207%, 39.99939%, 100%)', false),
      ('rgb($sixteen,0,0)', false),
      ('rgb($seventeen,0,0)', true),
      ('rgb(1,${sixteenSpaces}2,3)', false),
      ('rgb(1,${seventeenSpaces}2,3)', true),
      ('rgb(5.,0,0)', true),
      ('rgb(1\u{A0}2\u{A0}3)', false),
      ('rgb(1\u{85}2\u{85}3)', true),
      ('rgb(1,2,3)x', true),
      ('rgb(x) rgb(1,2,3)', true),
      (nineteenDigitAlpha, true),
    ];

    test(
      'the copied pattern agrees with the renderer on hand-picked values',
      () {
        for (final (value, _) in handRows) {
          expect(
            _rendererColorMatcher(value).hasMatch(value),
            _rendererReadsColor(value),
            reason: value,
          );
        }
      },
    );

    test('a color is refused by its number and whitespace caps, a trailing '
        'dot, or text outside one call', () {
      expect(sixteen, hasLength(maxSvgColorPart));
      expect(seventeen, hasLength(maxSvgColorPart + 1));
      for (final (value, isRefused) in handRows) {
        expect(isSvgColorRefused(value), isRefused, reason: value);
      }
    });

    test('a value that names no rgb or hsl call is never refused', () {
      for (final value in ['#fff', 'url(#g)', 'red', '', 'rg', 'none']) {
        expect(isSvgColorRefused(value), isFalse, reason: value);
      }
    });

    test('the recognizer passes exactly what the anchored renderer pattern '
        'without a trailing-dot number matches, on every short value after '
        'each prefix', () {
      // The last two reach a whole call within a short tail.
      const prefixes = ['rgb(', 'hsla(', 'RGBA(', 'rgb( ', 'rgb(1', 'hsla(1 '];
      final differential = _ColorDifferential(
        prefixes.expand(
          (prefix) =>
              _allStrings('1.-%, /\u{A0})x', 5).map((tail) => '$prefix$tail'),
        ),
      );

      expect(differential.mismatches, isEmpty);
      expect(differential.passed, greaterThan(0));
    });

    test('the recognizer passes exactly what the anchored renderer pattern '
        'without a trailing-dot number matches, on seeded random calls', () {
      const tokens = [
        '1',
        '.5',
        '5.',
        '-1',
        '1%',
        ',',
        ' ',
        '\u{A0}',
        '/',
        ')',
        'x',
      ];
      const names = ['rgb(', 'RGBA(', 'hsl(', 'Hsla('];
      final random = Random(20261209);
      final differential = _ColorDifferential([
        for (var i = 0; i < 20000; i++)
          names[random.nextInt(names.length)] +
              _randomValue(random, tokens, 12),
      ]);

      expect(differential.mismatches, isEmpty);
      expect(differential.passed, greaterThan(0));
    });
  });
}
