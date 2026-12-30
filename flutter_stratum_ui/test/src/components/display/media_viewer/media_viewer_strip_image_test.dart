import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/held_image.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../themes/guarded_picture_fixtures.dart';

void main() {
  testWidgets('a picture of any shape decodes within twice the thumbnail a '
      'side, and one a thumbnail can show whole covers it', (tester) async {
    late ui.TargetImageSize Function(int width, int height) target;
    Future<ui.Codec> decode(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) {
      target = getTargetSize!;
      buffer.dispose();
      throw const Decoded();
    }

    final image = MediaViewerStripImage(
      MemoryImage(corruptPng()),
      box: const Size(84, 56),
    );
    expect(
      await tester.runAsync(() => loadOutcome(image, decode)),
      isA<Decoded>(),
    );

    for (final (size, decoded) in [
      ((600, 400), (84, 56)),
      ((300, 400), (84, 112)),
      ((500000, 64), (168, 1)),
      ((64, 500000), (1, 112)),
      ((40, 20), (40, 20)),
    ]) {
      final got = target(size.$1, size.$2);
      expect((got.width, got.height), decoded, reason: '$size');
    }
  });

  testWidgets('the guard reads held bytes through the shrink of a thumbnail', (
    tester,
  ) async {
    final (decode, calls) = countingDecode();
    final image = GuardedImage(
      MediaViewerStripImage(
        HeldImage(HeldBytes(plainAvif(64, 32))),
        box: const Size(84, 56),
      ),
    );

    final outcome = await tester.runAsync(() => loadOutcome(image, decode));

    expect(calls(), 0);
    expect(outcome, isA<StateError>());
  });

  testWidgets('the guard over the shrink of a thumbnail refuses a picture over '
      'the budget at the decode', (tester) async {
    final image = GuardedImage(
      MediaViewerStripImage(
        BytesImage(hostilePng(16000, 16000)),
        box: const Size(84, 56),
      ),
    );

    final outcome = await tester.runAsync(
      () => loadOutcome(
        image,
        PaintingBinding.instance.instantiateImageCodecWithSize,
      ),
    );

    expect(outcome, isA<StateError>());
  });
}
