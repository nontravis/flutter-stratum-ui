import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Color, Size;

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart' show AssetBundle, CachingAssetBundle;
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_art_cache.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_svg/flutter_svg.dart'
    show PictureInfo, SvgStringLoader, svg, vg;
import 'package:flutter_test/flutter_test.dart';

import '../theme_runtime_fakes.dart' show captureDebugPrint;

const _light = StratumIllustrationRoles(
  ink: Color(0xFF112233),
  accent: Color(0xFFD81B60),
  fill: Color(0xFFE3F2FD),
);
const _dark = StratumIllustrationRoles(
  ink: Color(0xFFEEEEEE),
  accent: Color(0xFFF48FB1),
  fill: Color(0xFF1E2A38),
);

const _head30 =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 30 10" width="30" height="10">';

String _rects(List<String> fills) => [
  for (final (i, fill) in fills.indexed)
    '<rect x="${i * 10}" y="0" width="10" height="10"$fill/>',
].join();

final _keysSvg =
    '$_head30${_rects(['', ' fill="#F0F"', ' fill="rgb(0,255,255)"'])}</svg>';

const _head10 = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">';

const _translucentInk = StratumIllustrationRoles(
  ink: Color(0xCC112233),
  accent: Color(0x99D81B60),
  fill: Color(0xFFE3F2FD),
);

const _opacitySvgs = {
  'an element opacity':
      '$_head10<rect width="10" height="10" fill="black" opacity=".5"/></svg>',
  'a fill-opacity':
      '$_head10<rect width="10" height="10" fill="black" fill-opacity=".5"/></svg>',
  'a stroke-opacity':
      '$_head10<rect x="5" y="-5" width="10" height="20" fill="none"'
      ' stroke="#000" stroke-width="10" stroke-opacity=".5"/></svg>',
};

/// A 20 by 30 rect at (5, 5): its fill shows at (15, 15); its stroke, 4 wide,
/// shows alone at (4, 15).
const _fillAndStrokeSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 30 40" width="30"'
    ' height="40"><rect id="card" transform="translate(5 5)" width="20"'
    ' height="30" fill="#000" fill-opacity=".5" style="stroke:#F0F"'
    ' stroke-width="4"/></svg>';

const _stackedPairSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 30 10" width="30"'
    ' height="10"><g opacity=".5"><rect width="10" height="10"'
    ' fill="#000000CC"/></g><rect x="10" width="10" height="10" fill="#F0F"'
    ' fill-opacity=".5" stroke="#0FF" stroke-width="2"/></svg>';

final _pairSvg =
    '$_head30${_rects([' fill="#000000"', ' fill="#FF00FF"', ' fill="#00FFFF"'])}</svg>';

const _head80 =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 40" width="80"'
    ' height="40" fill="none">';

const _defs =
    '<defs><clipPath id="c"><rect width="80" height="20" fill="white"/>'
    ' </clipPath><linearGradient id="lg"><stop offset="0" stop-color="#f80"/>'
    ' <stop offset="1" stop-color="#08f"/></linearGradient><symbol id="s">'
    ' <rect width="8" height="8" fill="#567" opacity=".5"/></symbol><pattern'
    ' id="p" width="4" height="4" patternUnits="userSpaceOnUse"><rect'
    ' width="2" height="2" fill="#a52" fill-opacity=".5"/></pattern></defs>';

/// Structures with no key color, each drawn the way the rewrite changes it.
const _keyFreeSvgs = {
  'a fill-opacity': '<path d="M0 0h10v10H0z" fill="#369" fill-opacity=".4"/>',
  'a transformed stroke-opacity':
      '<rect x="12" y="2" width="8" height="8" stroke="#a30"'
      ' stroke-opacity=".5" stroke-width="2" transform="translate(1 1)"/>',
  'a style paint under a group opacity':
      '<g opacity=".5"><circle cx="30" cy="5" r="4"'
      ' style="fill:#184;fill-opacity:.7"/></g>',
  'a gradient fill-opacity':
      '<rect x="40" width="10" height="10" fill="url(#lg)" fill-opacity=".6"/>',
  'a use of a symbol': '<use href="#s" x="52" y="0"/>',
  'a clip-path group':
      '<g clip-path="url(#c)"><path d="M0 0h10v30H0z" fill="#369"/></g>',
  'group paints on a split shape':
      '<g fill="#842" stroke="#248" stroke-width="2"><rect x="2" y="20"'
      ' width="10" height="10"/><rect x="20" y="20" width="10" height="10"'
      ' fill-opacity=".5"/></g>',
  'an inherit value':
      '<g fill="#369"><rect width="10" height="10" fill="inherit"'
      ' fill-opacity=".5"/></g>',
  'a zero opacity':
      '<rect width="10" height="10" fill="#369" opacity="0"/><rect x="12"'
      ' width="10" height="10" fill="#369" fill-opacity="0" stroke="#a30"/>',
  'a pattern fill':
      '<rect x="60" y="20" width="16" height="16" fill="url(#p)"/>',
  'a text under a group fill':
      '<g fill="#842"><text x="40" y="35" font-size="8" opacity=".5">Hi</text>'
      ' </g>',
};

/// A structure holding the ink key, and the alpha it paints at (5, 5) under
/// an ink of alpha 0.8.
final class _Stacking {
  const new(this.svg, this.alpha);

  final String svg;
  final double alpha;
}

const _keyedSvgs = {
  'a group paint': _Stacking(
    '<g fill="#000"><rect width="10" height="10" fill-opacity=".5"/></g>',
    0.4,
  ),
  'a style paint': _Stacking(
    '<rect width="10" height="10" style="fill:#000;fill-opacity:.5"/>',
    0.4,
  ),
  'an inherit value': _Stacking(
    '<g fill-opacity=".5"><rect width="10" height="10" fill="#000"'
    ' fill-opacity="inherit"/></g>',
    0.4,
  ),
  'a group currentColor': _Stacking(
    '<g fill="currentColor"><rect width="10" height="10" opacity=".5"/></g>',
    0.4,
  ),
  'a zero opacity': _Stacking(
    '<rect width="10" height="10" fill="#000" opacity="0"/>',
    0,
  ),
  'a use of a symbol': _Stacking(
    '<defs><symbol id="s"><rect width="10" height="10" opacity=".5"/>'
    ' </symbol></defs><use href="#s" fill="#000"/>',
    0.4,
  ),
  'a pattern with no fill': _Stacking(
    '<defs><pattern id="p" width="10" height="10"'
    ' patternUnits="userSpaceOnUse"><rect width="10" height="10"/></pattern>'
    ' </defs><rect width="10" height="10" fill="url(#p)"/>',
    0.8,
  ),
};

final _hostileSvgs = {
  'a paint longer than any real one':
      '$_head10<g fill="url(#${'a' * 1000})"><rect width="10" height="10"/>'
      ' </g></svg>',
  'a paint pushed onto many shapes':
      '$_head10<g fill="url(#${'a' * 60})" stroke="url(#${'b' * 60})">'
      '${'<path d="M0 0h1"/>' * 3000}</g></svg>',
};

class _CountingBundle extends CachingAssetBundle {
  new(this._files, {this.gate});

  final Map<String, String> _files;

  /// Holds every load until it completes, when set.
  final Future<void>? gate;
  final loads = <String>[];

  @override
  Future<ByteData> load(String key) async {
    loads.add(key);
    await gate;
    final text = _files[key];
    if (text == null) throw FlutterError('Unable to load asset: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }
}

Future<List<int>> _pixel(PictureInfo info, int x, int y) async {
  final bytes = await _bytes(info);
  final offset = (y * info.size.width.ceil() + x) * 4;
  return bytes.sublist(offset, offset + 4);
}

Future<List<int>> _bytes(PictureInfo info) async {
  final image = await info.picture.toImage(
    info.size.width.ceil(),
    info.size.height.ceil(),
  );
  final data = (await image.toByteData())!;
  image.dispose();
  return data.buffer.asUint8List();
}

List<int> _rgb(Color color) => [
  (color.r * 255).round(),
  (color.g * 255).round(),
  (color.b * 255).round(),
];

Future<void> _prepare(
  WidgetTester tester,
  AssetBundle bundle,
  List<({String key, StratumIllustrationRoles? roles})> art,
) async {
  await tester.runAsync(() => IllustrationArtCache.prepare(bundle, art));
}

void main() {
  tearDown(IllustrationArtCache.reset);

  testWidgets('a parsed single file paints its keys in the role colors', (
    tester,
  ) async {
    final bundle = _CountingBundle({'keys.svg': _keysSvg});
    await _prepare(tester, bundle, [(key: 'keys.svg', roles: _light)]);

    final info = IllustrationArtCache.art('keys.svg', _light)!;
    final pixels = (await tester.runAsync(
      () => Future.wait([
        _pixel(info, 5, 5),
        _pixel(info, 15, 5),
        _pixel(info, 25, 5),
      ]),
    ))!;

    expect(pixels[0].take(3), _rgb(_light.ink));
    expect(pixels[1].take(3), _rgb(_light.accent));
    expect(pixels[2].take(3), _rgb(_light.fill));
  });

  testWidgets('a pair file parses unmapped', (tester) async {
    final bundle = _CountingBundle({'pair.svg': _pairSvg});
    await _prepare(tester, bundle, [(key: 'pair.svg', roles: null)]);

    final info = IllustrationArtCache.art('pair.svg', null)!;
    final pixels = (await tester.runAsync(
      () => Future.wait([
        _pixel(info, 5, 5),
        _pixel(info, 15, 5),
        _pixel(info, 25, 5),
      ]),
    ))!;

    expect(pixels[0].take(3), [0, 0, 0]);
    expect(pixels[1].take(3), [255, 0, 255]);
    expect(pixels[2].take(3), [0, 255, 255]);
  });

  for (final MapEntry(key: opacity, value: text) in _opacitySvgs.entries) {
    testWidgets('$opacity stacks on the mapped alpha', (tester) async {
      final bundle = _CountingBundle({'opacity.svg': text});
      await _prepare(tester, bundle, [
        (key: 'opacity.svg', roles: _translucentInk),
      ]);

      final info = IllustrationArtCache.art('opacity.svg', _translucentInk)!;
      final pixel = (await tester.runAsync(() => _pixel(info, 5, 5)))!;

      expect(pixel[3], closeTo(0.8 * 0.5 * 255, 2));
    });
  }

  testWidgets('a fill-opacity on a stroked shape leaves the stroke alpha', (
    tester,
  ) async {
    final bundle = _CountingBundle({'card.svg': _fillAndStrokeSvg});
    await _prepare(tester, bundle, [(key: 'card.svg', roles: _translucentInk)]);

    final info = IllustrationArtCache.art('card.svg', _translucentInk)!;
    final pixels = (await tester.runAsync(
      () => Future.wait([_pixel(info, 15, 15), _pixel(info, 4, 15)]),
    ))!;

    expect(pixels[0][3], closeTo(0.8 * 0.5 * 255, 2));
    expect(pixels[1][3], closeTo(0.6 * 255, 2));
  });

  testWidgets('a translucent ink leaves the other keys opaque', (tester) async {
    final bundle = _CountingBundle({'keys.svg': _keysSvg});
    await _prepare(tester, bundle, [(key: 'keys.svg', roles: _translucentInk)]);

    final info = IllustrationArtCache.art('keys.svg', _translucentInk)!;
    final pixels = (await tester.runAsync(
      () => Future.wait([_pixel(info, 5, 5), _pixel(info, 25, 5)]),
    ))!;

    expect(pixels[0][3], closeTo(0.8 * 255, 2));
    expect(pixels[1][3], 255);
  });

  for (final MapEntry(key: structure, value: body) in _keyFreeSvgs.entries) {
    testWidgets('$structure with no key paints as flutter_svg paints it', (
      tester,
    ) async {
      final text = '$_head80$body$_defs</svg>';
      final bundle = _CountingBundle({'art.svg': text});
      await _prepare(tester, bundle, [
        (key: 'art.svg', roles: _translucentInk),
      ]);

      final mapped = IllustrationArtCache.art('art.svg', _translucentInk)!;
      final bytes = (await tester.runAsync(() async {
        final plain = await vg.loadPicture(SvgStringLoader(text), null);
        final images = await Future.wait([_bytes(mapped), _bytes(plain)]);
        plain.picture.dispose();
        return images;
      }))!;

      expect(bytes[0], bytes[1]);
    });
  }

  for (final MapEntry(key: structure, value: stacking) in _keyedSvgs.entries) {
    testWidgets('$structure with the ink key stacks its alpha', (tester) async {
      final bundle = _CountingBundle({
        'art.svg': '$_head10${stacking.svg}</svg>',
      });
      await _prepare(tester, bundle, [
        (key: 'art.svg', roles: _translucentInk),
      ]);

      final info = IllustrationArtCache.art('art.svg', _translucentInk)!;
      final pixel = (await tester.runAsync(() => _pixel(info, 5, 5)))!;

      expect(pixel[3], closeTo(stacking.alpha * 255, 2));
    });
  }

  for (final MapEntry(key: input, value: text) in _hostileSvgs.entries) {
    testWidgets('$input is marked failed', (tester) async {
      captureDebugPrint();
      final bundle = _CountingBundle({'hostile.svg': text});
      await _prepare(tester, bundle, [
        (key: 'hostile.svg', roles: _translucentInk),
      ]);

      expect(
        IllustrationArtCache.failed('hostile.svg', _translucentInk),
        isTrue,
      );
    });
  }

  testWidgets('a pair file paints as flutter_svg paints it', (tester) async {
    final bundle = _CountingBundle({'pair.svg': _stackedPairSvg});
    await _prepare(tester, bundle, [(key: 'pair.svg', roles: null)]);

    final cached = IllustrationArtCache.art('pair.svg', null)!;
    final bytes = (await tester.runAsync(() async {
      final plain = await vg.loadPicture(
        const SvgStringLoader(_stackedPairSvg),
        null,
      );
      final images = await Future.wait([_bytes(cached), _bytes(plain)]);
      plain.picture.dispose();
      return images;
    }))!;

    expect(bytes[0], bytes[1]);
  });

  testWidgets('a broken SVG is marked failed and prepare completes', (
    tester,
  ) async {
    captureDebugPrint();
    final bundle = _CountingBundle({'broken.svg': 'not an svg'});
    final art = [
      (key: 'broken.svg', roles: _light as StratumIllustrationRoles?),
    ];

    await _prepare(tester, bundle, art);

    expect(IllustrationArtCache.failed('broken.svg', _light), isTrue);
    expect(IllustrationArtCache.art('broken.svg', _light), isNull);

    await _prepare(tester, bundle, art);
    expect(bundle.loads, ['broken.svg']);

    IllustrationArtCache.retainOnly({});
    expect(IllustrationArtCache.failed('broken.svg', _light), isFalse);
    await _prepare(tester, bundle, art);
    expect(bundle.loads, ['broken.svg', 'broken.svg']);
  });

  testWidgets('a missing file is marked failed and prepare completes', (
    tester,
  ) async {
    captureDebugPrint();
    await _prepare(tester, _CountingBundle({}), [
      (key: 'missing.svg', roles: _light),
    ]);

    expect(IllustrationArtCache.failed('missing.svg', _light), isTrue);
  });

  testWidgets('a miss in one role set leaves the art of the other role sets '
      'of the file', (tester) async {
    captureDebugPrint();
    final bundle = _CountingBundle({'keys.svg': _keysSvg});
    await _prepare(tester, bundle, [(key: 'keys.svg', roles: _light)]);

    await _prepare(tester, _CountingBundle({}), [
      (key: 'keys.svg', roles: _dark),
    ]);

    expect(IllustrationArtCache.failed('keys.svg', _dark), isTrue);
    expect(IllustrationArtCache.failed('keys.svg', _light), isFalse);
    expect(IllustrationArtCache.art('keys.svg', _light), isNotNull);
    expect(IllustrationArtCache.art('keys.svg', _dark), isNull);
  });

  testWidgets('size is known by file for every role set', (tester) async {
    final bundle = _CountingBundle({'keys.svg': _keysSvg});
    await _prepare(tester, bundle, [(key: 'keys.svg', roles: _light)]);

    expect(IllustrationArtCache.sizeOf('keys.svg'), const Size(30, 10));
    expect(IllustrationArtCache.sizeOf('other.svg'), isNull);
  });

  testWidgets('one file named twice parses once per role set', (tester) async {
    final bundle = _CountingBundle({'keys.svg': _keysSvg});
    final art = [
      (key: 'keys.svg', roles: _light as StratumIllustrationRoles?),
      (key: 'keys.svg', roles: _light),
      (key: 'keys.svg', roles: _dark),
    ];

    await _prepare(tester, bundle, art);
    final light = IllustrationArtCache.art('keys.svg', _light);
    final dark = IllustrationArtCache.art('keys.svg', _dark);
    await _prepare(tester, bundle, art);

    expect(light, isNotNull);
    expect(dark, isNotNull);
    expect(light, isNot(same(dark)));
    expect(IllustrationArtCache.art('keys.svg', _light), same(light));
    expect(IllustrationArtCache.art('keys.svg', _dark), same(dark));
    expect(bundle.loads, ['keys.svg']);
  });

  testWidgets('a pair whose halves name one file parses it once', (
    tester,
  ) async {
    final bundle = _CountingBundle({'same.svg': _pairSvg});

    await _prepare(tester, bundle, [
      (key: 'same.svg', roles: null),
      (key: 'same.svg', roles: null),
    ]);

    expect(IllustrationArtCache.art('same.svg', null), isNotNull);
    expect(bundle.loads, ['same.svg']);
  });

  testWidgets('a path with spaces and non-ASCII characters parses', (
    tester,
  ) async {
    const key = 'art/ภาพ café 图 mark.svg';
    final bundle = _CountingBundle({key: _keysSvg});

    await _prepare(tester, bundle, [(key: key, roles: _light)]);

    expect(IllustrationArtCache.art(key, _light), isNotNull);
    expect(IllustrationArtCache.sizeOf(key), const Size(30, 10));
  });

  testWidgets('prepare parses at most filesInFlight files at once', (
    tester,
  ) async {
    final keys = [for (var i = 0; i < 6; i++) '$i.svg'];
    late final _CountingBundle bundle;

    await tester.runAsync(() async {
      // Made here, not in the fake-async zone, so completing it runs its
      // listeners on real time.
      final gate = Completer<void>();
      bundle = _CountingBundle({
        for (final key in keys) key: _keysSvg,
      }, gate: gate.future);
      final prepared = IllustrationArtCache.prepare(bundle, [
        for (final key in keys) (key: key, roles: _light),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(bundle.loads, hasLength(IllustrationArtCache.filesInFlight));
      gate.complete();
      await prepared;
    });

    expect(bundle.loads, hasLength(keys.length));
    expect(IllustrationArtCache.art('5.svg', _light), isNotNull);
  });

  testWidgets('overlapping prepare calls parse at most filesInFlight files '
      'at once', (tester) async {
    final batches = [
      for (var call = 0; call < 3; call++)
        [for (var i = 0; i < 6; i++) '$call-$i.svg'],
    ];
    late final _CountingBundle bundle;

    await tester.runAsync(() async {
      final gate = Completer<void>();
      bundle = _CountingBundle({
        for (final keys in batches)
          for (final key in keys) key: _keysSvg,
      }, gate: gate.future);
      final prepared = [
        for (final keys in batches)
          IllustrationArtCache.prepare(bundle, [
            for (final key in keys) (key: key, roles: _light),
          ]),
      ];
      await Future<void>.delayed(Duration.zero);
      expect(bundle.loads, hasLength(IllustrationArtCache.filesInFlight));
      gate.complete();
      await Future.wait(prepared);
    });

    expect(bundle.loads, hasLength(18));
    expect(IllustrationArtCache.art('2-5.svg', _light), isNotNull);
  });

  testWidgets('an entry that two overlapping prepare calls name parses once', (
    tester,
  ) async {
    late final _CountingBundle bundle;

    await tester.runAsync(() async {
      final gate = Completer<void>();
      bundle = _CountingBundle({'keys.svg': _keysSvg}, gate: gate.future);
      final first = IllustrationArtCache.prepare(bundle, [
        (key: 'keys.svg', roles: _light),
      ]);
      final second = IllustrationArtCache.prepare(bundle, [
        (key: 'keys.svg', roles: _light),
      ]);
      gate.complete();
      await Future.wait([first, second]);
    });

    expect(bundle.loads, ['keys.svg']);
    expect(IllustrationArtCache.art('keys.svg', _light), isNotNull);
  });

  testWidgets('a retainOnly during prepare drops the evicted art', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final gate = Completer<void>();
      final bundle = _CountingBundle({
        'a.svg': _keysSvg,
        'b.svg': _keysSvg,
      }, gate: gate.future);
      final prepared = IllustrationArtCache.prepare(bundle, [
        (key: 'a.svg', roles: _light),
        (key: 'b.svg', roles: _light),
      ]);
      IllustrationArtCache.retainOnly({(key: 'a.svg', roles: _light)});
      gate.complete();
      await prepared;
    });

    expect(IllustrationArtCache.art('a.svg', _light), isNotNull);
    expect(IllustrationArtCache.art('b.svg', _light), isNull);
    expect(IllustrationArtCache.sizeOf('b.svg'), isNull);
  });

  testWidgets("prepare leaves flutter_svg's cache as it found it", (
    tester,
  ) async {
    final before = svg.cache.count;
    final bundle = _CountingBundle({'keys.svg': _keysSvg});

    await _prepare(tester, bundle, [
      (key: 'keys.svg', roles: _light),
      (key: 'keys.svg', roles: _dark),
      (key: 'keys.svg', roles: null),
    ]);

    expect(svg.cache.count, before);
  });

  testWidgets('retainOnly disposes art of other keys', (tester) async {
    final bundle = _CountingBundle({'a.svg': _keysSvg, 'b.svg': _keysSvg});
    await _prepare(tester, bundle, [
      (key: 'a.svg', roles: _light),
      (key: 'b.svg', roles: _light),
    ]);
    final dropped = IllustrationArtCache.art('b.svg', _light)!;

    IllustrationArtCache.retainOnly({(key: 'a.svg', roles: _light)});

    expect(IllustrationArtCache.art('a.svg', _light), isNotNull);
    expect(IllustrationArtCache.art('b.svg', _light), isNull);
    expect(IllustrationArtCache.sizeOf('b.svg'), isNull);
    expect(() => dropped.picture.toImage(1, 1), throwsA(anything));
  });

  testWidgets('retainOnly disposes the art of a role set it does not keep and '
      'keeps the file size', (tester) async {
    final bundle = _CountingBundle({'a.svg': _keysSvg});
    await _prepare(tester, bundle, [
      (key: 'a.svg', roles: _light),
      (key: 'a.svg', roles: _dark),
    ]);
    final dropped = IllustrationArtCache.art('a.svg', _dark)!;
    final kept = IllustrationArtCache.art('a.svg', _light);

    IllustrationArtCache.retainOnly({(key: 'a.svg', roles: _light)});

    expect(IllustrationArtCache.art('a.svg', _light), same(kept));
    expect(IllustrationArtCache.art('a.svg', _dark), isNull);
    expect(IllustrationArtCache.sizeOf('a.svg'), const Size(30, 10));
    expect(() => dropped.picture.toImage(1, 1), throwsA(anything));
  });

  testWidgets('retainOnly clears the failure mark of a role set it does not '
      'keep', (tester) async {
    captureDebugPrint();
    await _prepare(tester, _CountingBundle({}), [
      (key: 'a.svg', roles: _light),
      (key: 'a.svg', roles: _dark),
    ]);

    IllustrationArtCache.retainOnly({(key: 'a.svg', roles: _light)});

    expect(IllustrationArtCache.failed('a.svg', _light), isTrue);
    expect(IllustrationArtCache.failed('a.svg', _dark), isFalse);
  });
}
