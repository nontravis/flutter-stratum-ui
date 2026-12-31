@TestOn('browser')
library;

import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/held_image.dart';
import 'package:flutter_test/flutter_test.dart';

import 'guarded_picture_fixtures.dart';

/// [bytes] as the app's own picture and as held file bytes.
Map<String, ImageProvider> _sources(Uint8List bytes) => {
  'memory picture': MemoryImage(bytes),
  'file': HeldImage(HeldBytes(bytes)),
};

void main() {
  testWidgets('in a browser, a file and a memory picture within the budget '
      'draw', (tester) async {
    Future<ui.Codec> browserDecode(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) => ui.instantiateImageCodecFromBuffer(buffer);
    final png = (await tester.runAsync(() => realPng(64, 48)))!;

    for (final MapEntry(:key, :value) in _sources(png).entries) {
      final outcome = await tester.runAsync(
        () => loadOutcome(GuardedImage(value), browserDecode),
      );

      expect(outcome, isNull, reason: key);
    }
  });

  test('in a browser, a file and a memory picture over the budget never reach '
      'the decoder', () async {
    for (final bytes in [hostilePng(16000, 16000), plainHeic(16384, 16384)]) {
      for (final MapEntry(:key, :value) in _sources(bytes).entries) {
        final (decode, calls) = countingDecode();

        final outcome = await loadOutcome(GuardedImage(value), decode);

        expect(calls(), 0, reason: key);
        expect(outcome, isA<StateError>(), reason: key);
      }
    }
  });

  test('in a browser, an AVIF file never reaches the decoder and an AVIF '
      'memory picture does', () async {
    final outcomes = <String, Object?>{};
    for (final MapEntry(:key, :value) in _sources(plainAvif(64, 32)).entries) {
      final (decode, _) = countingDecode();
      outcomes[key] = await loadOutcome(GuardedImage(value), decode);
    }

    expect(outcomes['file'], isA<StateError>());
    expect(outcomes['memory picture'], isA<Decoded>());
  });

  test('in a browser, a memory picture of no known format passes to the '
      'decoder', () async {
    final (decode, calls) = countingDecode();
    final bytes = Uint8List.fromList('not a picture'.codeUnits);

    final outcome = await loadOutcome(GuardedImage(MemoryImage(bytes)), decode);

    expect(calls(), 1);
    expect(outcome, isA<Decoded>());
  });
}
