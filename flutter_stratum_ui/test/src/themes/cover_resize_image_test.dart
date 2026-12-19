import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_test/flutter_test.dart';

/// A provider that hands the decode callback it was given to the test and
/// never finishes a picture.
class _Inner extends ImageProvider<_Inner> {
  final List<ImageDecoderCallback> decodes = [];

  @override
  Future<_Inner> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_Inner>(this);

  @override
  ImageStreamCompleter loadImage(_Inner key, ImageDecoderCallback decode) {
    decodes.add(decode);
    return OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
  }
}

/// A provider whose key cannot be made.
class _BrokenKey extends ImageProvider<_BrokenKey> {
  const new();

  @override
  Future<_BrokenKey> obtainKey(ImageConfiguration configuration) =>
      Future<_BrokenKey>.error(StateError('no key'));

  @override
  ImageStreamCompleter loadImage(_BrokenKey key, ImageDecoderCallback decode) =>
      throw StateError('unreachable');
}

/// The size the decode of [provider] asks for a picture of [width] by
/// [height] pixels.
Future<ui.TargetImageSize> _decodeSizeOf(
  CoverResizeImage provider, {
  required int width,
  required int height,
}) async {
  final inner = provider.inner as _Inner;
  final key = await provider.obtainKey(ImageConfiguration.empty);
  ui.TargetImageSizeCallback? ask;
  provider.loadImage(key, (buffer, {getTargetSize}) {
    ask = getTargetSize;
    return Completer<ui.Codec>().future;
  });
  final buffer = await ui.ImmutableBuffer.fromUint8List(Uint8List(4));
  unawaited(inner.decodes.single(buffer, getTargetSize: null));
  return ask!(width, height);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  CoverResizeImage cover(
    Size box, {
    double devicePixelRatio = 1,
    ImageProvider? inner,
  }) => CoverResizeImage(
    inner ?? _Inner(),
    box: box,
    devicePixelRatio: devicePixelRatio,
  );

  test(
    'a wide picture in a square box decodes tall enough to cover it',
    () async {
      final target = await _decodeSizeOf(
        cover(const Size(100, 100), devicePixelRatio: 2),
        width: 4000,
        height: 1000,
      );

      expect(target.height, greaterThanOrEqualTo(200));
      expect(target.width! / target.height!, closeTo(4, 0.05));
    },
  );

  test(
    'a tall picture in a wide box decodes at least as wide as the box',
    () async {
      final target = await _decodeSizeOf(
        cover(const Size(300, 100)),
        width: 1000,
        height: 4000,
      );

      expect(target.width, greaterThanOrEqualTo(300));
      expect(target.width! / target.height!, closeTo(0.25, 0.01));
    },
  );

  test('each decoded side stays within one ladder step and its rounding of '
      'the exact cover size, whatever the box and picture aspects', () async {
    // One 1.125 step, plus a step's rounding up to a whole pixel, at worst
    // one pixel on the 64 pixel first step.
    const bound = 1.125 + 1 / 64;
    for (final dpr in [2.0, 3.0]) {
      for (final box in [
        const Size(37, 33),
        const Size(400, 225),
        const Size(400, 300),
        const Size(400, 267),
        const Size(225, 400),
        const Size(400, 400),
      ]) {
        for (final (width, height) in [
          (4000, (4000 * box.height / box.width).round()),
          (4000, 1000),
          (1000, 4000),
        ]) {
          final target = await _decodeSizeOf(
            cover(box, devicePixelRatio: dpr),
            width: width,
            height: height,
          );
          final exact = math.min(
            1,
            math.max(box.width * dpr / width, box.height * dpr / height),
          );
          final reason = '$box at $dpr, picture $width x $height';

          expect(
            target.width,
            lessThanOrEqualTo(width * exact * bound),
            reason: reason,
          );
          expect(
            target.height,
            lessThanOrEqualTo(height * exact * bound),
            reason: reason,
          );
          expect(target.width, greaterThanOrEqualTo(width * exact - 1));
          expect(target.height, greaterThanOrEqualTo(height * exact - 1));
        }
      }
    }
  });

  test('a picture smaller than the box decodes at its own size', () async {
    final target = await _decodeSizeOf(
      cover(const Size(100, 100), devicePixelRatio: 2),
      width: 50,
      height: 40,
    );

    expect((target.width, target.height), (50, 40));
  });

  test(
    'an empty box still asks for a decode of at least one pixel a side',
    () async {
      final target = await _decodeSizeOf(
        cover(Size.zero),
        width: 800,
        height: 600,
      );

      expect(target.width, greaterThanOrEqualTo(1));
      expect(target.height, greaterThanOrEqualTo(1));
    },
  );

  test('boxes inside one size step of the ladder share one provider and '
      'one key, so a resize inside a step loads nothing again', () async {
    final inner = _Inner();
    final a = cover(const Size(100, 50), devicePixelRatio: 2, inner: inner);
    final b = cover(const Size(103, 51.5), devicePixelRatio: 2, inner: inner);
    final next = cover(const Size(160, 80), devicePixelRatio: 2, inner: inner);

    expect(a, b);
    expect(
      await a.obtainKey(ImageConfiguration.empty),
      await b.obtainKey(ImageConfiguration.empty),
    );
    expect(a, isNot(next));
  });

  test('the box rounds up on a 1.125 ladder from 64 px, never down', () async {
    for (final width in [1.0, 31.0, 32.0, 33.0, 100.0, 333.0, 1000.0]) {
      final provider = cover(Size(width, width), devicePixelRatio: 2);
      final key = await provider.obtainKey(ImageConfiguration.empty);
      final px = width * 2;

      expect(key.widthPx, greaterThanOrEqualTo(px));
      expect(key.widthPx, greaterThanOrEqualTo(64));
      expect(key.widthPx, lessThan(math.max(64, px) * 1.125 + 2));
      expect(key.heightPx, key.widthPx, reason: 'a square box stays square');
    }
  });

  for (final (name, size) in [
    ('an infinite width', const Size(double.infinity, 100)),
    ('an infinite height', const Size(100, double.infinity)),
    ('a side that is not a number', const Size(double.nan, 100)),
  ]) {
    test('$name is refused at once, not stepped for ever', () {
      final provider = cover(size);

      expect(
        () => provider.obtainKey(ImageConfiguration.empty),
        throwsArgumentError,
      );
    }, timeout: const Timeout(Duration(seconds: 30)));
  }

  test('a huge finite box asks for a capped step', () async {
    final provider = cover(const Size(1e30, 1e30));
    final key = await provider.obtainKey(ImageConfiguration.empty);

    expect(key.widthPx, lessThanOrEqualTo(20000));
    expect(key.heightPx, lessThanOrEqualTo(20000));
  });

  test('a box that changes only in height still steps on the ladder', () async {
    final heights = <int>{};
    for (var height = 200.0; height <= 400; height += 400 / 30) {
      final key = await cover(
        Size(300, height),
        devicePixelRatio: 2,
      ).obtainKey(ImageConfiguration.empty);
      expect(key.heightPx, greaterThanOrEqualTo(height * 2));
      heights.add(key.heightPx);
    }

    expect(heights.length, lessThanOrEqualTo(7));
  });

  test('a key that cannot be made reaches the listener as an error', () {
    final provider = cover(const Size(100, 100), inner: const _BrokenKey());

    expect(
      provider.obtainKey(ImageConfiguration.empty),
      throwsA(isA<StateError>()),
    );
  });

  test(
    'providers over the same inner provider and target size are equal',
    () async {
      final inner = _Inner();
      final a = cover(const Size(100, 50), devicePixelRatio: 2, inner: inner);
      final b = cover(const Size(100, 50), devicePixelRatio: 2, inner: inner);
      final other = cover(
        const Size(120, 50),
        devicePixelRatio: 2,
        inner: inner,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(other));
      expect(
        await a.obtainKey(ImageConfiguration.empty),
        await b.obtainKey(ImageConfiguration.empty),
      );
      expect(
        await a.obtainKey(ImageConfiguration.empty),
        isNot(await other.obtainKey(ImageConfiguration.empty)),
      );
    },
  );
}
