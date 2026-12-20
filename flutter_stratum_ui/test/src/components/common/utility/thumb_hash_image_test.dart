import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:act_thumbhash/act_thumbhash.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_test/flutter_test.dart';

/// Counts how often the image cache asks a provider to decode.
class _CountingThumbHashImage extends ThumbHashImage {
  const new(super.hash);

  static int decodes = 0;

  @override
  ImageStreamCompleter loadImage(
    ThumbHashImage key,
    ImageDecoderCallback decode,
  ) {
    decodes++;
    return super.loadImage(key, decode);
  }
}

/// Holds its decode until [gate] completes, then hands the decoded image to
/// [decoded] so a test can await the very decode it held.
class _GatedThumbHashImage extends ThumbHashImage {
  new(super.hash);

  final Completer<void> gate = Completer<void>();

  final Completer<ImageInfo> decoded = Completer<ImageInfo>();

  @override
  Future<ImageInfo> decodePreview() async {
    await gate.future;
    final info = await super.decodePreview();
    decoded.complete(info);
    return info;
  }
}

/// The decode callback the cache hands a provider; a ThumbHash provider
/// decodes its own bytes and never calls it.
Future<ui.Codec> _unusedDecode(
  ui.ImmutableBuffer buffer, {
  ui.TargetImageSizeCallback? getTargetSize,
}) => throw StateError('a ThumbHash provider decodes its own bytes');

Future<ui.Image> _resolve(ImageProvider provider) {
  final completer = Completer<ui.Image>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      stream.removeListener(listener);
      completer.complete(info.image);
    },
    onError: (error, stackTrace) {
      stream.removeListener(listener);
      completer.completeError(error, stackTrace);
    },
  );
  stream.addListener(listener);
  return completer.future;
}

Uint8List _hashOf(int width, int height, int Function(int x, int y) alphaAt) {
  final rgba = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      rgba[i] = 220;
      rgba[i + 1] = 90;
      rgba[i + 2] = 40 + x * 10;
      rgba[i + 3] = alphaAt(x, y);
    }
  }
  return ThumbHash.encodeSync(width, height, rgba);
}

void main() {
  final opaqueHash = _hashOf(8, 8, (x, y) => 255);

  tearDown(() {
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  group('ThumbHashImage', () {
    test('two providers over equal bytes are equal with one hash code', () {
      final a = ThumbHashImage(Uint8List.fromList(opaqueHash));
      final b = ThumbHashImage(Uint8List.fromList(opaqueHash));
      final other = ThumbHashImage(_hashOf(8, 8, (x, y) => x * 30));

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(other));
    });

    testWidgets('a valid hash resolves to an image of the decoded size', (
      tester,
    ) async {
      final expected = ThumbHash.decodeSync(opaqueHash);

      final image = (await tester.runAsync(
        () => _resolve(ThumbHashImage(opaqueHash)),
      ))!;

      expect(image.width, expected.width);
      expect(image.height, expected.height);
    });

    testWidgets('a ThumbHash preview draws on the frame it mounts', (
      tester,
    ) async {
      final provider = ThumbHashImage.tryParse(
        base64Encode(_hashOf(8, 8, (x, y) => 255)),
      )!;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Image(image: ResizeImage(provider, width: 64)),
        ),
      );

      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
    });

    testWidgets('a hash with alpha reaches the image premultiplied', (
      tester,
    ) async {
      final hash = _hashOf(8, 8, (x, y) => 40 + x * 25);
      final decoded = ThumbHash.decodeSync(hash);

      final bytes = (await tester.runAsync(() async {
        final image = await _resolve(ThumbHashImage(hash));
        return image.toByteData(format: ui.ImageByteFormat.rawRgba);
      }))!.buffer.asUint8List();

      expect(bytes.length, decoded.rgba.length);
      var sawTranslucent = false;
      for (var i = 0; i < bytes.length; i += 4) {
        final alpha = decoded.rgba[i + 3];
        sawTranslucent = sawTranslucent || alpha < 255;
        for (var c = 0; c < 3; c++) {
          final premultiplied = decoded.rgba[i + c] * alpha / 255;
          expect(bytes[i + c], closeTo(premultiplied, 2));
        }
        expect(bytes[i + 3], alpha);
      }
      expect(sawTranslucent, isTrue);
    });

    group('tryParse', () {
      test('returns null for null, empty, and a non-base64 string', () {
        expect(ThumbHashImage.tryParse(null), isNull);
        expect(ThumbHashImage.tryParse(''), isNull);
        expect(ThumbHashImage.tryParse('not base64 !!'), isNull);
      });

      test('returns null for base64 whose bytes no ThumbHash decodes', () {
        final truncated = opaqueHash.sublist(0, opaqueHash.length - 1);

        expect(ThumbHashImage.tryParse(base64Encode([1, 2, 3])), isNull);
        expect(ThumbHashImage.tryParse(base64Encode(truncated)), isNull);
      });

      testWidgets('one hash string decodes once, however often it parses and '
          'loads', (tester) async {
        // A hash no other test parses, so no earlier parse is remembered.
        final text = base64Encode(_hashOf(8, 8, (x, y) => 17 + x * y));
        final decode = ThumbHashImage.decodeHash;
        addTearDown(() => ThumbHashImage.decodeHash = decode);
        var decodes = 0;
        ThumbHashImage.decodeHash = (hash) {
          decodes++;
          return decode(hash);
        };

        final first = ThumbHashImage.tryParse(text);
        final second = ThumbHashImage.tryParse(text);
        await tester.runAsync(() => _resolve(second!));

        expect(first, isNotNull);
        expect(second, first);
        expect(decodes, 1);
      });

      test('returns a provider over the decoded bytes of a base64 hash', () {
        final parsed = ThumbHashImage.tryParse(base64Encode(opaqueHash));

        expect(parsed, ThumbHashImage(opaqueHash));
      });

      test('accepts unpadded and URL-safe base64', () {
        // A hash whose base64 needs padding and holds a URL-safe character.
        final bytes =
            [
              for (var alpha = 0; alpha < 256; alpha++)
                _hashOf(4, 4, (x, y) => alpha),
            ].firstWhere(
              (hash) =>
                  hash.length % 3 != 0 &&
                  base64UrlEncode(hash).contains(RegExp('[-_]')),
            );
        final unpadded = base64Encode(bytes).replaceAll('=', '');
        final urlSafe = base64UrlEncode(bytes);

        expect(unpadded, isNot(endsWith('=')));
        expect(urlSafe, contains(RegExp('[-_]')));
        expect(ThumbHashImage.tryParse(unpadded), ThumbHashImage(bytes));
        expect(ThumbHashImage.tryParse(urlSafe), ThumbHashImage(bytes));
      });
    });

    testWidgets('an undecodable hash reports an error and throws nothing', (
      tester,
    ) async {
      final provider = ThumbHashImage(Uint8List.fromList([1, 2, 3]));

      Object? error;
      unawaited(
        _resolve(provider).then<void>((_) {}, onError: (Object e) => error = e),
      );
      await tester.pump();

      expect(error, isA<ArgumentError>());
      expect(tester.takeException(), isNull);
    });

    testWidgets('a preview that lands after its stream is disposed is dropped '
        'and freed', (tester) async {
      final errors = <Object>[];
      late ImageInfo dropped;

      // The provider and its gates are built inside the real-async zone: a
      // completer made in the test zone never wakes its awaiter there.
      await tester.runAsync<void>(
        () async => runZonedGuarded(() async {
          final provider = _GatedThumbHashImage(opaqueHash);
          final completer = provider.loadImage(provider, _unusedDecode);
          final listener = ImageStreamListener((_, _) {});
          completer
            ..addListener(listener)
            ..removeListener(listener);
          provider.gate.complete();
          dropped = await provider.decoded.future;
          await pumpEventQueue();
        }, (error, stackTrace) => errors.add(error)),
      );

      expect(errors, isEmpty);
      expect(dropped.image.debugDisposed, isTrue);
    });

    testWidgets('20 widgets with one hash decode it once', (tester) async {
      _CountingThumbHashImage.decodes = 0;
      await tester.runAsync(
        () => Future.wait(
          List.generate(
            20,
            (_) => _resolve(_CountingThumbHashImage(opaqueHash)),
          ),
        ),
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            children: List.generate(
              20,
              (_) => Image(image: _CountingThumbHashImage(opaqueHash)),
            ),
          ),
        ),
      );

      expect(_CountingThumbHashImage.decodes, 1);
      expect(imageCache.liveImageCount, 1);
    });
  });
}
