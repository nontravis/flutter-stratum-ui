import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

/// An svg root holding [depth] - 1 nested groups, [depth] elements deep.
String _svgNested(int depth) =>
    '<svg>${'<g>' * (depth - 1)}${'</g>' * (depth - 1)}</svg>';

void main() {
  group('checkSvgFile', () {
    final refused = <(String, String, String)>[
      (
        'a file past the size cap',
        '<svg>${' ' * maxSvgBytes}</svg>',
        '128 KiB',
      ),
      ('a file nested past the depth cap', _svgNested(65), '64'),
      (
        'tags that do not match, which hide nesting from the depth count',
        '<svg>${'<g></x>' * 100}</svg>',
        'do not match',
      ),
      ('stray end tags before the root', '</x></x><svg></svg>', 'do not match'),
      ('an image element', '<svg><image href="#a"/></svg>', '<image>'),
      ('a script element', '<svg><script>x</script></svg>', '<script>'),
      ('a style element', '<svg><style>x</style></svg>', '<style>'),
      ('a prefixed script element', '<svg><svg:script/></svg>', '<script>'),
      (
        'an href to a web address',
        '<svg><use href="https://example.com/a.svg#a"/></svg>',
        'href',
      ),
      (
        'an xlink:href to another file',
        '<svg><use xlink:href="other.svg#a"/></svg>',
        'href',
      ),
      (
        'an href to a local file',
        '<svg><use href="file:///etc/hosts"/></svg>',
        'href',
      ),
    ];

    for (final (label, text, rule) in refused) {
      test('each install rule refuses its file and names the rule: '
          '$label', () async {
        final failure = await checkSvgFile('art/mark.svg', _bytes(text));

        expect(failure, isNotNull);
        expect(failure!.code, StratumRemoteThemeErrorCode.unsafeSvg);
        expect(failure.path, 'art/mark.svg');
        expect(failure.message, contains(rule));
        expect(failure.message, contains('art/mark.svg'));
      });
    }

    test(
      'a file one byte past the size cap is refused with its measured size',
      () async {
        final text = '<svg>${' ' * (maxSvgBytes - 10)}</svg>';
        expect(text.length, maxSvgBytes + 1);
        final failure = await checkSvgFile('images/splash.svg', _bytes(text));
        expect(failure?.code, StratumRemoteThemeErrorCode.unsafeSvg);
        expect(failure?.measured, 131073);
        expect(failure?.message, contains('128 KiB'));
        expect(failure?.message, contains('"images/splash.svg"'));
      },
    );

    test('a file with an internal href passes', () async {
      const text =
          '<svg><defs><path id="a" d="M0 0"/></defs> '
          '<use href="#a"/><use xlink:href="#a"/></svg>';

      expect(await checkSvgFile('art/mark.svg', _bytes(text)), isNull);
    });

    test('a file at the size and depth caps passes', () async {
      final atDepth = _svgNested(64);
      final atSize = '<svg>${' ' * (maxSvgBytes - 11)}</svg>';

      expect(await checkSvgFile('art/a.svg', _bytes(atDepth)), isNull);
      expect(maxSvgBytes, 131072);
      expect(atSize.length, maxSvgBytes);
      expect(await checkSvgFile('art/b.svg', _bytes(atSize)), isNull);
    });

    test('an element name inside a comment or CDATA passes', () async {
      const text =
          '<svg><!-- <image href="https://example.com/a.png"/> --> '
          '<desc><![CDATA[<script>x</script><style/>]]></desc></svg>';

      expect(await checkSvgFile('art/mark.svg', _bytes(text)), isNull);
    });

    test('a file the renderer cannot read passes the rules', () async {
      final notUtf8 = Uint8List.fromList([0xFF, 0xFE, 0x3C]);

      expect(await checkSvgFile('art/a.svg', _bytes('<svg <')), isNull);
      expect(await checkSvgFile('art/b.svg', notUtf8), isNull);
    });

    test(
      'a file with an invalid utf-8 byte is still held to the rules',
      () async {
        final bytes = Uint8List.fromList([
          ...utf8.encode('<svg>'),
          0xFF,
          ...utf8.encode('<script/></svg>'),
        ]);

        final failure = await checkSvgFile('art/a.svg', bytes);

        expect(failure?.code, StratumRemoteThemeErrorCode.unsafeSvg);
      },
    );

    test('a file that never closes its tags is refused', () async {
      final failure = await checkSvgFile('art/a.svg', _bytes('<svg><g>'));

      expect(failure?.code, StratumRemoteThemeErrorCode.unsafeSvg);
    });

    test(
      'a check gives the event loop back once its slice budget runs out',
      () async {
        final text = '<svg>${'<g/>' * 30000}</svg>';
        expect(text.length, lessThanOrEqualTo(maxSvgBytes));
        var timerFired = false;
        Timer.run(() => timerFired = true);
        var firedBeforeDone = false;

        final check = checkSvgFile(
          'art/a.svg',
          _bytes(text),
          sliceBudget: Duration.zero,
        );
        unawaited(check.then((_) => firedBeforeDone = timerFired));
        await check;

        expect(firedBeforeDone, isTrue);
      },
    );
  });

  group('checkSvgFiles', () {
    test('one path named 512 times is checked once', () async {
      final entries = {'art/a.svg': _bytes('<svg/>')};
      var checks = 0;

      final failure = await checkSvgFiles(
        List.filled(512, 'art/a.svg'),
        entries,
        check: (path, bytes) async {
          checks++;
          return null;
        },
      );

      expect(failure, isNull);
      expect(checks, 1);
    });

    test('distinct paths are checked in ascending path order', () async {
      final entries = {
        'a/z.svg': _bytes('<svg/>'),
        'a/b.svg': _bytes('<svg/>'),
      };
      final seen = <String>[];

      await checkSvgFiles(
        ['a/z.svg', 'a/b.svg', 'a/z.svg'],
        entries,
        check: (path, bytes) async {
          seen.add(path);
          return null;
        },
      );

      expect(seen, ['a/b.svg', 'a/z.svg']);
    });

    test('the first failure ends the run', () async {
      final entries = {
        'art/a.svg': _bytes('<svg><image href="#a"/></svg>'),
        'art/b.svg': _bytes('<svg><script/></svg>'),
      };

      final failure = await checkSvgFiles(['art/b.svg', 'art/a.svg'], entries);

      expect(failure?.path, 'art/a.svg');
    });
  });
}
