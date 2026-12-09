import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml_events.dart';

import 'support/svg_reference_variants.dart';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

/// An svg root holding [depth] - 1 nested groups, [depth] elements deep.
String _svgNested(int depth) =>
    '<svg>${'<g>' * (depth - 1)}${'</g>' * (depth - 1)}</svg>';

/// A file whose group of [paths] paths is used [uses] times.
String _fanOut(int paths, int uses) =>
    '<svg><defs><g id="a">${'<path d="M0 0"/>' * paths}</g></defs>'
    '${'<use href="#a"/>' * uses}</svg>';

/// A file of a root and [children] self-closing paths, no reference.
String _flat(int children) => '<svg>${'<path d="M0 0"/>' * children}</svg>';

/// A frame of [paths] paths under [clips] nested groups, each clipped by one
/// rect, as a design tool exports a clipped frame.
String _clippedFrame(int paths, int clips) {
  final levels = [for (var i = 0; i < clips; i++) i];
  final defs = levels.map((i) => '<clipPath id="c$i"><rect/></clipPath>');
  final opens = levels.map((i) => '<g clip-path="url(#c$i)">');
  return '<svg><defs>${defs.join()}</defs>${opens.join()}'
      '${'<path d="M0 0h1v1z"/>' * paths}${'</g>' * clips}</svg>';
}

/// A file over the expansion cap whose body ends with [extra], then [after].
String _overCapWith(String extra, {String after = ''}) =>
    '<svg><defs><g id="a">${'<path d="M0 0"/>' * 100}</g></defs>'
    '${'<use href="#a"/>' * 100}$extra</svg>$after';

void main() {
  group('checkSvgFile', () {
    const expansionRule = 'expands to more than 5,800 elements';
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
      for (final name in ['clipPath', 'symbol', 'mask'])
        (
          'a self-closing $name element',
          '<svg><use href="#s"/><$name id="s"/><path/></svg>',
          'has a self-closing <$name> element',
        ),
      (
        'a self-closing nested svg element',
        '<svg><g><svg/></g><path/></svg>',
        'has a self-closing <svg> element',
      ),
      (
        'an element after a self-closing root svg',
        '<svg id="r"/><path/><use href="#r"/>',
        'has an element after the root element',
      ),
      (
        'an element after the root svg closes',
        '<svg></svg><path/>',
        'has an element after the root element',
      ),
      (
        'a self-closing clipPath that keeps a text open for later runs',
        '<svg><text><clipPath id="c"/></text>${'x<!---->' * 30}</svg>',
        'has a self-closing <clipPath> element',
      ),
      ('a group of 100 paths used 100 times', _fanOut(100, 100), expansionRule),
      (
        'a clip of 100 paths of alternating clip rules over 100 paths',
        '<svg><clipPath id="c">'
            '${'<path/><path clip-rule="evenodd"/>' * 50}</clipPath>'
            '<g clip-path="url(#c)">${'<path/>' * 100}</g></svg>',
        expansionRule,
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

    test(
      'a clipPath, symbol, mask, or nested svg that closes passes',
      () async {
        const text =
            '<svg><clipPath id="c"></clipPath><symbol id="s"><path/></symbol> '
            '<mask id="m"></mask><svg></svg></svg>';

        expect(await checkSvgFile('art/mark.svg', _bytes(text)), isNull);
      },
    );

    test('a file that expands to exactly the cap passes', () async {
      final text = _flat(maxSvgExpandedElements - 1);
      expect(svgExpandedElementCount(text), maxSvgExpandedElements);

      expect(await checkSvgFile('art/mark.svg', _bytes(text)), isNull);
    });

    test('a flat file past the cap with no reference is refused', () async {
      final text = _flat(maxSvgExpandedElements);
      expect(svgExpandedElementCount(text), maxSvgExpandedElements + 1);

      final failure = await checkSvgFile('art/mark.svg', _bytes(text));

      expect(failure?.code, StratumRemoteThemeErrorCode.unsafeSvg);
      expect(failure?.message, contains('expands to more than 5,800 elements'));
    });

    test('the flat file at the size cap passes', () async {
      final variant = svgReferenceVariants().singleWhere(
        (variant) => variant.name == 'flat file at the size cap',
      );
      expect(utf8.encode(variant.svg).length, lessThanOrEqualTo(maxSvgBytes));

      expect(await checkSvgFile('art/mark.svg', _bytes(variant.svg)), isNull);
    });

    final overCapAndBroken = <(String, String, String)>[
      ('nesting past the depth cap', _overCapWith(_svgNested(65)), '64'),
      ('a script element', _overCapWith('<script>x</script>'), '<script>'),
      (
        'an outside href',
        _overCapWith('<use href="https://example.com/a.svg#a"/>'),
        'href',
      ),
      ('tags that do not match', _overCapWith('<g></x>'), 'do not match'),
      (
        'a self-closing container',
        _overCapWith('<mask id="m"/>'),
        'has a self-closing <mask> element',
      ),
      (
        'an element after the root element',
        _overCapWith('', after: '<path/>'),
        'has an element after the root element',
      ),
    ];

    for (final (label, text, rule) in overCapAndBroken) {
      test('a file over the cap that also breaks another rule reports that '
          'rule: $label', () async {
        final failure = await checkSvgFile('art/mark.svg', _bytes(text));

        expect(failure?.code, StratumRemoteThemeErrorCode.unsafeSvg);
        expect(failure?.message, contains(rule));
        expect(failure?.message, isNot(contains('expands to more than')));
      });
    }

    test('the expansion rule names the cap with a thousands comma', () async {
      final cap = maxSvgExpandedElements.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );

      final failure = await checkSvgFile(
        'art/mark.svg',
        _bytes(_fanOut(100, 100)),
      );

      expect(failure?.message, contains('expands to more than $cap elements'));
    });

    test('an expansion failure carries no measured size', () async {
      final expansion = await checkSvgFile(
        'art/mark.svg',
        _bytes(_fanOut(100, 100)),
      );
      final oversize = await checkSvgFile(
        'art/big.svg',
        _bytes('<svg>${' ' * maxSvgBytes}</svg>'),
      );

      expect(expansion?.code, StratumRemoteThemeErrorCode.unsafeSvg);
      expect(expansion?.measured, isNull);
      expect(oversize?.measured, maxSvgBytes + 11);
    });

    for (final (paths, clips) in [(2000, 1), (700, 2), (300, 3)]) {
      test('a frame of $paths paths under $clips nested clips of one rect '
          'passes', () async {
        final text = _clippedFrame(paths, clips);

        expect(await checkSvgFile('art/frame.svg', _bytes(text)), isNull);
      });
    }

    test(
      'a file that starts with a byte order mark is held to the rules',
      () async {
        const byteOrderMark = [0xEF, 0xBB, 0xBF];
        Uint8List marked(String text) =>
            Uint8List.fromList([...byteOrderMark, ...utf8.encode(text)]);

        final failure = await checkSvgFile(
          'art/a.svg',
          marked(_fanOut(100, 100)),
        );

        expect(failure?.message, contains(expansionRule));
        expect(
          await checkSvgFile('art/b.svg', marked(_fanOut(10, 10))),
          isNull,
        );
      },
    );

    test('a lone self-closing root svg passes', () async {
      const text = '<svg width="4" height="4"/>';

      expect(await checkSvgFile('art/mark.svg', _bytes(text)), isNull);
    });

    test('a long run after url( is read in linear time', () async {
      final runs = [
        '<svg><path fill="url(${' ' * 100000}x)"/></svg>',
        '<svg><path fill="url(\'${' ' * 100000}x)"/></svg>',
        '<svg><path fill="${'url(#' * 20000}"/></svg>',
      ];
      final watch = Stopwatch()..start();

      for (final text in runs) {
        expect(text.length, lessThanOrEqualTo(maxSvgBytes));
        expect(await checkSvgFile('art/a.svg', _bytes(text)), isNull);
      }

      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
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

    test(
      'a check gives the event loop back while it resolves a short file',
      () async {
        final text =
            '<svg><defs><g id="a">${'<path/>' * 150}</g></defs>'
            '${'<use href="#a"/>' * 30}</svg>';
        expect(parseEvents(text).length, lessThan(svgEventsPerClockCheck));
        var timerFired = false;
        Timer.run(() => timerFired = true);
        var firedBeforeDone = false;

        final check = checkSvgFile(
          'art/a.svg',
          _bytes(text),
          sliceBudget: Duration.zero,
        );
        unawaited(check.then((_) => firedBeforeDone = timerFired));

        expect(await check, isNull);
        expect(firedBeforeDone, isTrue);
      },
    );
  });

  group('svg expansion count', () {
    String svg(String inner) => '<svg>$inner</svg>';
    const mixedPair = '<path/><path clip-rule="evenodd"/>';

    final counted = <(String, String, int)>[
      (
        'an element counts once at its own position',
        svg('<g><path/><path/></g>'),
        4,
      ),
      for (final name in ['defs', 'symbol', 'clipPath', 'mask', 'pattern'])
        (
          'an element inside a $name counts zero',
          svg('<$name><path/><g><path/></g></$name>'),
          2,
        ),
      (
        'a use by href adds the element it names',
        svg('<defs><path id="a"/></defs><use href="#a"/>'),
        4,
      ),
      (
        'a use by xlink:href adds the element it names',
        svg('<defs><path id="a"/></defs><use xlink:href="#a"/>'),
        4,
      ),
      (
        'a use adds the whole element it names, children included',
        svg('<defs><g id="a"><path/><path/></g></defs><use href="#a"/>'),
        6,
      ),
      (
        'a use of a symbol adds the content of the symbol',
        svg('<symbol id="a"><path/><path/></symbol><use href="#a"/>'),
        6,
      ),
      (
        'a clip-path url of mixed clip rules multiplies the element by the '
            'clip it names',
        svg('<clipPath id="c">$mixedPair</clipPath><g clip-path="url(#c)"/>'),
        6,
      ),
      (
        'a clip-path of mixed clip rules multiplies what the element draws by '
            'the clip size',
        svg(
          '<clipPath id="c"><path/><path/>$mixedPair</clipPath> '
          '<g clip-path="url(#c)"><path/><path/><path/></g>',
        ),
        26,
      ),
      (
        'a clip-path of mixed clip rules on a use multiplies the use expansion',
        svg(
          '<defs><path id="a"/></defs><clipPath id="c">$mixedPair</clipPath> '
          '<use href="#a" clip-path="url(#c)"/>',
        ),
        11,
      ),
      (
        'a clip-path of mixed clip rules on the element a use names '
            'multiplies each copy',
        svg(
          '<clipPath id="c">$mixedPair</clipPath> '
          '<defs><g id="a" clip-path="url(#c)"><path/></g></defs> '
          '<use href="#a"/>',
        ),
        12,
      ),
      (
        'a clip-path of mixed clip rules on a child of the element a use '
            'names multiplies it',
        svg(
          '<clipPath id="c">$mixedPair</clipPath> '
          '<defs><g id="a"><g clip-path="url(#c)"><path/></g></g></defs> '
          '<use href="#a"/>',
        ),
        13,
      ),
      (
        'a use inside a clip inside a use expands at every level',
        svg(
          '<defs><g id="p">$mixedPair</g> '
          '<g id="a"><g clip-path="url(#c)"><path/></g></g></defs> '
          '<clipPath id="c"><use href="#p"/><use href="#p"/></clipPath> '
          '<use href="#a"/><use href="#a"/>',
        ),
        47,
      ),
      (
        'a clip expands a use afresh while the same use is expanding',
        svg(
          '<defs><g id="a"><path clip-rule="evenodd"/> '
          '<g clip-path="url(#c)"><path/></g></g></defs> '
          '<clipPath id="c"><use href="#a"/></clipPath><use href="#a"/>',
        ),
        20,
      ),
      (
        'a clip counts every shape under its clipPath, defs included',
        svg(
          '<clipPath id="c"><defs><path/><path/>$mixedPair</defs></clipPath> '
          '<g clip-path="url(#c)"><path/></g>',
        ),
        18,
      ),
      (
        'a clip-path names a clipPath whose id is empty by url(#)',
        svg(
          '<clipPath id="">$mixedPair</clipPath> '
          '<g clip-path="url(#)"><path/></g>',
        ),
        10,
      ),
      (
        'a mask on a clipped element is added outside the clip',
        svg(
          '<clipPath id="c">$mixedPair</clipPath><mask id="m"><path/></mask> '
          '<g clip-path="url(#c)" mask="url(#m)"><path/></g>',
        ),
        13,
      ),
      (
        'a clip whose shapes share one clip rule adds its shapes',
        svg(
          '<clipPath id="c"><path/><path/><path/><path/></clipPath> '
          '<g clip-path="url(#c)"><path/><path/><path/></g>',
        ),
        11,
      ),
      (
        'a clip whose shapes are all evenodd adds its shapes',
        svg(
          '<clipPath id="c">${'<path clip-rule="evenodd"/>' * 4}</clipPath> '
          '<g clip-path="url(#c)"><path/><path/><path/></g>',
        ),
        11,
      ),
      (
        'a clip adds its shapes to each copy a use makes',
        svg(
          '<clipPath id="c"><rect/></clipPath> '
          '<defs><g id="a" clip-path="url(#c)"><path/><path/></g></defs> '
          '<use href="#a"/><use href="#a"/>',
        ),
        15,
      ),
      (
        'nested clips of one clip rule each add their shapes',
        svg(
          '<clipPath id="c"><rect/></clipPath> '
          '<g clip-path="url(#c)"><g clip-path="url(#c)"><path/><path/></g></g>',
        ),
        10,
      ),
      (
        'a clip with no shape adds its own size',
        svg(
          '<clipPath id="c"></clipPath> '
          '<g clip-path="url(#c)"><path/><path/><path/></g>',
        ),
        7,
      ),
      (
        'a clip-rule on a clipPath or a group in it is not read for its '
            'shapes',
        svg(
          '<clipPath id="c" clip-rule="evenodd"><g clip-rule="evenodd"> '
          '<path/></g><path clip-rule="nonzero"/></clipPath> '
          '<g clip-path="url(#c)"><path/><path/><path/></g>',
        ),
        10,
      ),
      (
        'a clip-rule other than evenodd reads as nonzero',
        svg(
          '<clipPath id="c"><path clip-rule="nonzero"/> '
          '<path clip-rule="EvenOdd"/><path clip-rule="inherit"/><path/> '
          '</clipPath><g clip-path="url(#c)"><path/><path/><path/></g>',
        ),
        11,
      ),
      (
        'a clip-rule in a style value mixes the rules',
        svg(
          '<clipPath id="c"><path/><path style="fill:red; clip-rule: evenodd"/> '
          '</clipPath><g clip-path="url(#c)"><path/><path/><path/></g>',
        ),
        18,
      ),
      (
        'the last clip-rule a shape declares is its rule',
        svg(
          '<clipPath id="c"><path/> '
          '<path clip-rule="evenodd" style="clip-rule:nonzero"/></clipPath> '
          '<clipPath id="d"><path/> '
          '<path style="clip-rule:nonzero" clip-rule="evenodd"/></clipPath> '
          '<g clip-path="url(#c)"><path/><path/><path/></g> '
          '<g clip-path="url(#d)"><path/><path/><path/></g>',
        ),
        26,
      ),
      (
        'a use inside a clip brings the clip rules of the shapes it names',
        svg(
          '<defs><path id="e" clip-rule="evenodd"/></defs> '
          '<clipPath id="c"><path/><use href="#e"/></clipPath> '
          '<g clip-path="url(#c)"><path/><path/><path/></g>',
        ),
        23,
      ),
      (
        'a filter multiplies what the element draws by its merge inputs',
        svg(
          '<defs><filter id="f"><feMerge>${'<feMergeNode/>' * 3}</feMerge> '
          '</filter></defs><g filter="url(#f)"><path/><path/></g>',
        ),
        16,
      ),
      (
        'a filter of merges of merges multiplies their inputs',
        svg(
          '<defs><filter id="f"><feMerge result="a"><feMergeNode/> '
          '<feMergeNode/></feMerge><feMerge><feMergeNode in="a"/> '
          '<feMergeNode in="a"/></feMerge></filter></defs> '
          '<path filter="url(#f)"/>',
        ),
        13,
      ),
      (
        'filters on nested groups multiply',
        svg(
          '<defs><filter id="f"><feMerge><feMergeNode/><feMergeNode/> '
          '</feMerge></filter></defs> '
          '<g filter="url(#f)"><g filter="url(#f)"><path/></g></g>',
        ),
        24,
      ),
      (
        'a filter on a use multiplies the use expansion',
        svg(
          '<defs><filter id="f"><feMerge><feMergeNode/><feMergeNode/> '
          '</feMerge></filter><g id="a"><path/><path/></g></defs> '
          '<use href="#a" filter="url(#f)"/>',
        ),
        14,
      ),
      (
        'a filter names a filter whose id is empty by url(#)',
        svg(
          '<defs><filter id=""><feMerge><feMergeNode/><feMergeNode/> '
          '</feMerge></filter></defs><path filter="url(#)"/>',
        ),
        8,
      ),
      (
        'each run of text inside text and tspan counts once',
        svg('<text>ab<tspan>c</tspan>d</text>'),
        6,
      ),
      (
        'cdata runs split by a comment count once each',
        svg('<text><![CDATA[a]]><!-- c --><![CDATA[b]]></text>'),
        4,
      ),
      ('character data outside text counts zero', svg('abc<g>def</g>'), 2),
      (
        'the text of a referenced group counts at each reference',
        svg(
          '<defs><g id="a"><text>x<!---->y</text></g></defs> <use href="#a"/>',
        ),
        7,
      ),
      (
        'a mask url adds the mask it names',
        svg('<mask id="m"><rect/></mask><g mask="url(#m)"/>'),
        5,
      ),
      (
        'a mask on the element a use names is added to each copy',
        svg(
          '<mask id="m"><path/></mask> '
          '<defs><g id="a" mask="url(#m)"><path/></g></defs><use href="#a"/>',
        ),
        8,
      ),
      (
        'a fill url adds the pattern it names',
        svg('<pattern id="p"><rect/></pattern><rect fill="url(#p)"/>'),
        5,
      ),
      (
        'a pattern on the element a use names is added to each copy',
        svg(
          '<pattern id="p"><path/></pattern> '
          '<defs><g id="a" fill="url(#p)"><path/></g></defs><use href="#a"/>',
        ),
        8,
      ),
      (
        'a pattern on a child of the element a use names is added to it',
        svg(
          '<pattern id="p"><path/></pattern> '
          '<defs><g id="a"><g fill="url(#p)"><path/></g></g></defs> '
          '<use href="#a"/>',
        ),
        9,
      ),
      (
        'a url inside a style value adds the element it names',
        svg(
          '<pattern id="p"><rect/></pattern> '
          '<g style="stroke:none; fill: url( \'#p\' )"/>',
        ),
        5,
      ),
      (
        'two urls to one id on one element add it once',
        svg(
          '<pattern id="p"><rect/></pattern> '
          '<rect fill="url(#p)" stroke="url(#p)"/>',
        ),
        5,
      ),
      (
        'two urls to different ids on one element add both',
        svg(
          '<pattern id="p"><rect/></pattern><pattern id="q"><rect/></pattern> '
          '<rect fill="url(#p)" stroke="url(#q)"/>',
        ),
        8,
      ),
      (
        'an id held by several elements counts the largest',
        svg(
          '<defs><path id="a"/><g id="a"><path/><path/></g><path id="a"/> '
          '</defs><use href="#a"/>',
        ),
        6,
      ),
      (
        'a use holding both hrefs counts the larger one',
        svg(
          '<defs><path id="a"/><g id="b"><path/><path/></g></defs> '
          '<use href="#a" xlink:href="#b"/>',
        ),
        6,
      ),
      (
        'a use holding both hrefs counts the larger one, either order',
        svg(
          '<defs><path id="a"/><g id="b"><path/><path/></g></defs> '
          '<use xlink:href="#b" href="#a"/>',
        ),
        6,
      ),
      ('an id the file lacks counts zero', svg('<use href="#nope"/>'), 2),
      ('an empty href id counts zero', svg('<use href="#"/>'), 2),
      ('an empty url id counts zero', svg('<g fill="url(#)"/>'), 2),
      (
        'a use before the id it names counts as after it',
        svg('<use href="#a"/><defs><path id="a"/></defs>'),
        4,
      ),
      (
        'a use after the id it names counts as before it',
        svg('<defs><path id="a"/></defs><use href="#a"/>'),
        4,
      ),
      (
        'a positional use of its own group expands the group once',
        svg('<g id="a"><use href="#a"/></g>'),
        5,
      ),
      (
        'a child met again through a reference expands once more',
        svg(
          '<defs><g id="e"><g id="f"><path/><use href="#e"/></g></g></defs>'
          ' <use href="#f"/>',
        ),
        10,
      ),
      (
        'a mask that uses itself cuts only the use met again in a use',
        svg('<mask id="m"><path/><use href="#m"/></mask> <g mask="url(#m)"/>'),
        9,
      ),
      (
        'a use whose style holds the href adds the element it names',
        svg('<defs><g id="a"><path/></g></defs> <use style="href:#a"/>'),
        5,
      ),
      (
        'an element whose style holds the id can be named',
        svg('<defs><g style="id:a"><path/></g></defs> <use href="#a"/>'),
        5,
      ),
      (
        'an id padded with spaces is named without them',
        svg('<defs><g id=" a "><path/></g></defs> <use href="#a"/>'),
        5,
      ),
      (
        'an id holding a space is named by the whole url value',
        svg('<defs><g id="a b"><path/></g></defs> <g mask="url(#a b)"/>'),
        5,
      ),
      for (final (name, space) in [
        ('a tab', '\t'),
        ('a line feed', '\n'),
        ('a no-break space', '\u00A0'),
        ('an en quad', '\u2000'),
        ('a hair space', '\u200A'),
        ('a line separator', '\u2028'),
        ('an ideographic space', '\u3000'),
        ('a zero-width no-break space', '\uFEFF'),
      ]) ...[
        (
          'a url padded with $name still names its id',
          svg(
            '<pattern id="p"><rect/></pattern> '
            '<rect fill="url($space#p$space)"/>',
          ),
          5,
        ),
        (
          'an id holding $name is named by the whole url value',
          svg(
            '<defs><g id="a${space}b"><path/></g></defs> '
            '<g mask="url(#a${space}b)"/>',
          ),
          5,
        ),
      ],
      (
        'a url quoted with double quotes names its id',
        svg('<pattern id="p"><rect/></pattern> <rect fill=\'url("#p")\'/>'),
        5,
      ),
      (
        'an id holding a closing paren is named by the whole url value',
        svg('<defs><g id="a)"><path/></g></defs> <g mask="url(#a))"/>'),
        5,
      ),
      (
        'an id of inherit is no id, so a reference to null names it',
        '<svg id="r"><defs id="d"><g id="inherit"><path id="p"/></g></defs> '
            '<use id="u" href="#null"/></svg>',
        5,
      ),
      (
        'a style id of inherit is no id, so a reference to null names it',
        '<svg id="r"><defs id="d"><g style="id:inherit:x"><path id="p"/></g> '
            '</defs><use id="u" href="#null"/></svg>',
        5,
      ),
      (
        'a two-element cycle counts the reference met again as zero',
        svg(
          '<defs><g id="a"><use href="#b"/></g><g id="b"><use href="#a"/></g> '
          '</defs><use href="#a"/>',
        ),
        7,
      ),
      (
        'a value computed inside a live cycle cut is not reused',
        svg(
          '<defs><g id="a"><use href="#b"/></g><g id="b"><use href="#a"/></g> '
          '</defs><use href="#a"/><use href="#b"/>',
        ),
        12,
      ),
      (
        'a cycle of fan-out that re-expands per entry stays exact',
        svg(
          '<defs><g id="a">${'<use href="#b"/>' * 9}</g> '
          '<g id="b">${'<use href="#c"/>' * 9}</g> '
          '<g id="c">${'<use href="#d"/>' * 9}</g> '
          '<g id="d"><use href="#a"/></g></defs><use href="#a"/>',
        ),
        2371,
      ),
    ];

    for (final (label, text, expected) in counted) {
      test('the expanded count is exact: $label', () {
        expect(svgExpandedElementCount(text), expected);
      });
    }

    test('a text of 6,000 runs in a referenced group passes the cap', () {
      final text = svg(
        '<defs><g id="a"><text>${'x<!---->' * 6000}</text></g></defs> '
        '<use href="#a"/>',
      );

      expect(svgExpandedElementCount(text), maxSvgExpandedElements + 1);
    });

    test('a clip of 100 paths of alternating clip rules over 100 paths '
        'passes the cap', () {
      final text = svg(
        '<clipPath id="c">${'<path/><path clip-rule="evenodd"/>' * 50} '
        '</clipPath> '
        '<g clip-path="url(#c)">${'<path/>' * 100}</g>',
      );

      expect(svgExpandedElementCount(text), maxSvgExpandedElements + 1);
    });

    test('a reference to null names the elements that hold no id', () {
      final text = svg('${'<path/>' * 500}${'<use href="#null"/>' * 30}');

      expect(svgExpandedElementCount(text), maxSvgExpandedElements + 1);
    });

    test('a 2,000-link reference chain resolves without recursion', () {
      final links = StringBuffer('<path id="u0"/>');
      for (var i = 1; i < 2000; i++) {
        links.write('<use id="u$i" href="#u${i - 1}"/>');
      }
      final text = svg('<defs>$links</defs><use href="#u1999"/>');

      expect(svgExpandedElementCount(text), 2003);
    });

    test('9 levels of 9-fold fan-out stop at the cap plus one', () {
      final levels = StringBuffer('<path id="l0"/>');
      for (var level = 1; level <= 9; level++) {
        levels.write(
          '<g id="l$level">${'<use href="#l${level - 1}"/>' * 9}</g>',
        );
      }
      final text = svg('<defs>$levels</defs><use href="#l9"/>');

      expect(svgExpandedElementCount(text), maxSvgExpandedElements + 1);
      expect(svgExpandedElementCount(text, cap: 10), 11);
    });

    test('a cycle that doubles its walk per link ends at the cap plus one', () {
      const links = 40;
      final ids = StringBuffer();
      for (var i = 0; i < links; i++) {
        final next = (i + 1) % links;
        ids.write('<g id="n$i"><use href="#n$next"/></g>' * 2);
      }
      final text = svg('<defs>$ids</defs><use href="#n0"/>');

      expect(svgExpandedElementCount(text), maxSvgExpandedElements + 1);
    });

    test('duplicate filter refs in a cycle cost no more than one ref', () {
      const levels = 20;
      final defs = StringBuffer(
        '<g id="y0"><g filter="${'url(#a)' * 17000}"><use href="#t"/></g></g>',
      );
      for (var i = 1; i <= levels; i++) {
        defs.write('<g id="y$i"><use href="#y${i - 1}"/></g>' * 2);
      }
      final text = svg(
        '<defs>$defs<g id="t"><use href="#y$levels"/></g></defs> '
        '<use href="#t"/>',
      );
      expect(text.length, lessThanOrEqualTo(maxSvgBytes));
      const cap = 1 << 18;
      final watch = Stopwatch()..start();

      expect(svgExpandedElementCount(text, cap: cap), cap + 1);
      expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
    });

    test('a flat file of exactly the cap stays at the cap', () {
      String flat(int elements) => svg('<g/>' * (elements - 1));

      expect(
        svgExpandedElementCount(flat(maxSvgExpandedElements)),
        maxSvgExpandedElements,
      );
      expect(
        svgExpandedElementCount(flat(maxSvgExpandedElements + 1)),
        maxSvgExpandedElements + 1,
      );
    });

    test(
      'the resolution gives the event loop back on its slice budget',
      () async {
        final text = svg(
          '<defs><path id="a"/></defs>${'<use href="#a"/>' * 6000}',
        );
        expect(text.length, lessThanOrEqualTo(maxSvgBytes));
        final counter = SvgExpansionCounter();
        parseEvents(text).forEach(counter.feed);
        var timerFired = false;
        Timer.run(() => timerFired = true);

        final total = await resolveSvgExpansion(
          counter,
          sliceBudget: Duration.zero,
          cap: 1 << 20,
        );

        expect(timerFired, isTrue);
        expect(total, 12002);
      },
    );

    test('the resolution goes on with the slice clock it is given', () async {
      final text = svg(
        '<defs><path id="a"/></defs>${'<use href="#a"/>' * 600}',
      );
      final counter = SvgExpansionCounter();
      parseEvents(text).forEach(counter.feed);
      const budget = Duration(milliseconds: 20);
      final slice = Stopwatch()..start();
      while (slice.elapsed <= budget) {}
      var timerFired = false;
      Timer.run(() => timerFired = true);

      final total = await resolveSvgExpansion(
        counter,
        sliceBudget: budget,
        slice: slice,
      );

      expect(timerFired, isTrue);
      expect(total, 1202);
    });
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
