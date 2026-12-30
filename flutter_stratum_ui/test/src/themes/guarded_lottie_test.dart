import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_lottie.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' show LottieComposition;

import 'guarded_picture_fixtures.dart';
import 'lottie_fixtures.dart';

const String _path = 'themes/app/loading.json';

/// Serves [files] by key and lists none, so each picture is its own only size.
class _Files extends AssetBundle {
  new(this.files);

  final Map<String, List<int>> files;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage(<String, Object>{})!;
    }
    final file = files[key];
    if (file == null) throw FlutterError('Unable to load asset: "$key".');
    return ByteData.sublistView(Uint8List.fromList(file));
  }
}

Future<LottieComposition> _load(
  List<int> animation, {
  Map<String, List<int>> beside = const {},
}) => GuardedLottie(
  _path,
  bundle: _Files({
    _path: animation,
    for (final MapEntry(:key, :value) in beside.entries)
      'themes/app/$key': value,
  }),
).load();

/// An animation whose assets name [name] [count] times.
List<int> _naming(String name, {int count = 1}) => lottieFile([
  for (var i = 0; i < count; i++) {...lottieImage(name), 'id': 'i$i'},
]);

/// Each place the player finds a picture in, as a load of an animation that
/// holds one there [count] times.
typedef _Place = Future<LottieComposition> Function(
  List<int> picture,
  int count,
);

final Map<String, _Place> _places = {
  'in a data: address': (picture, count) =>
      _load(_naming(dataUri(picture), count: count)),
  'packed in a zip': (picture, count) => _load(
    dotLottie({
      'animations/a.json': _naming('Images/a.png', count: count),
      'images/a.png': picture,
    }),
  ),
  'beside the animation': (picture, count) => _load(
    _naming('images/a.png', count: count),
    beside: {'images/a.png': picture},
  ),
};

/// Starts our header reader takes for a small picture or a sound, or knows
/// nothing of, and Apple's decoder passes over to the picture behind them.
final Map<String, List<int>> _disguises = {
  'nothing': const [],
  'a sound': 'ID3'.codeUnits,
  'a small BMP': [
    ...'BM'.codeUnits, ...List.filled(12, 0), 40, 0, 0, 0, //
    1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
  ],
  'a small BMP of the old kind': [
    ...'BM'.codeUnits, ...List.filled(12, 0), 12, 0, 0, 0, //
    1, 0, 1, 0, 0, 0, 0, 0,
  ],
  'a small BMP of no known kind': [
    ...'BM'.codeUnits, ...List.filled(12, 0), 1, 0, 0, 0, //
    1, 0, 0, 0, 1, 0, 0, 0,
  ],
  'a small JPEG with junk': const [
    0xFF, 0xD8, 0, 0, 0xFF, 0xC0, 0, 11, 8, 0, 1, 0, 1, 1, 1, 0x11, 0, //
  ],
  'a small GIF of no version': [
    ...'GIF8'.codeUnits, 0, 0, 1, 0, 1, 0, 0, 0, 0, //
    0x2C, 0, 0, 0, 0, 1, 0, 1, 0, 0,
  ],
};

/// Apple's own decoder reads the files, so only a run on macOS shows what it
/// takes.
const String _onMac = 'mac-os';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final isRefused = throwsA(isA<PictureRefusedError>());

  for (final MapEntry(key: name, value: place) in _places.entries) {
    group('a picture $name', () {
      test('is drawn within the budget', () async {
        final animation = await place(await realPng(7, 5), 1);

        expect(animation.images.values.single.loadedImage?.width, 7);
      });

      test('over the budget refuses the animation', () async {
        await expectLater(place(hostilePng(10000, 10000), 1), isRefused);
      });

      test('that hides its size from the header reader refuses the animation, '
          'since the decoder that draws it gives the size', () async {
        for (final MapEntry(key: start, value: bytes) in _disguises.entries) {
          await expectLater(
            place(pict(9000, bytes), 1),
            isRefused,
            reason: start,
          );
        }
      }, testOn: _onMac);
    });
  }

  test('the pictures of one animation count together, one that many assets '
      'name once for each', () async {
    const quarter = (width: 4096, height: 4096, x: 0, y: 0);
    final moving = animatedPng([quarter, quarter], canvas: quarter);

    await _places.values.first(hostilePng(4096, 4096), 4);
    for (final place in _places.values) {
      await expectLater(place(hostilePng(4096, 4096), 5), isRefused);
      await expectLater(place(moving, 3), isRefused, reason: 'its frames');
    }
  });

  test('pictures that hide their size count together too', () async {
    final hidden = pict(6000, _disguises['a small BMP']!);

    await expectLater(_places.values.first(hidden, 2), isRefused);
  }, testOn: _onMac);

  test('the packed pictures of a zip count with its others', () async {
    final picture = hostilePng(4096, 4096);
    final animation = dotLottie({
      'animations/a.json': lottieFile([
        for (final (index, name) in [
          'a.png', 'a.png', 'a.png', dataUri(picture), dataUri(picture), //
        ].indexed)
          {...lottieImage(name), 'id': 'i$index'},
      ]),
      'a.png': picture,
    });

    await expectLater(_load(animation), isRefused);
  });

  test('a picture the player falls back to when the packed one does not decode '
      'is held to the budget', () async {
    final animation = dotLottie({
      'animations/a.json': _naming(traversingDataUri(hostilePng(10000, 10000))),
      'big.png': corruptPng(),
    });

    await expectLater(_load(animation), isRefused);
  });

  test('a file that is no picture, or is missing, leaves the rest of the '
      'animation to play', () async {
    final animation = await _load(
      lottieFile([
        for (final (index, name) in [
          'a.mp3', 'missing.png', dataUri(await realPng(7, 5)), //
        ].indexed)
          {...lottieImage(name), 'id': 'i$index'},
      ]),
      beside: {'a.mp3': silentMp3},
    );

    expect(
      [for (final image in animation.images.values) image.loadedImage?.width],
      [null, null, 7],
    );
  });

  test('a rebuild gives an equal provider, so the animation goes on', () {
    final bundle = _Files({});

    expect(
      GuardedLottie(_path, bundle: bundle),
      GuardedLottie(_path, bundle: bundle),
    );
    expect(
      GuardedLottie(_path, bundle: bundle),
      isNot(GuardedLottie(_path, bundle: _Files({}))),
    );
  });
}
