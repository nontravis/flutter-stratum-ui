import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart';
import 'package:flutter_svg/flutter_svg.dart' show SvgStringLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_graphics_codec/vector_graphics_codec.dart';

import 'support/svg_reference_variants.dart';

/// Counts the draw commands the renderer would replay: paths, vertices, text
/// runs, and images. Layer, clip, mask, and pattern setup are not draws.
class _DrawCounter implements VectorGraphicsCodecListener {
  int draws = 0;

  @override
  void onDrawPath(int pathId, int? paintId, int? patternId) => draws++;

  @override
  void onDrawVertices(
    Float32List vertices,
    Uint16List? indices,
    int? paintId,
  ) => draws++;

  @override
  void onDrawText(int textId, int? fillId, int? strokeId, int? patternId) =>
      draws++;

  @override
  void onDrawImage(
    int imageId,
    double x,
    double y,
    double width,
    double height,
    Float64List? transform,
  ) => draws++;

  @override
  dynamic noSuchMethod(Invocation invocation) {}
}

/// Compiles [svg] as the renderer does; a compile error fails the test.
Future<int> _renderedDraws(String svg) async {
  final counter = _DrawCounter();
  final bytes = await SvgStringLoader(svg).loadBytes(null);
  const VectorGraphicsCodec().decode(bytes, counter);
  return counter.draws;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final variant in svgReferenceVariants()) {
    test('the expansion count is never below what the renderer draws: '
        '${variant.name}', () async {
      final count = svgExpandedElementCount(variant.svg);

      expect(
        count > maxSvgExpandedElements,
        variant.refused,
        reason: 'the file is ${variant.refused ? '' : 'not '}refused',
      );
      if (variant.refused) {
        expect(count, maxSvgExpandedElements + 1);
        return;
      }
      final draws = await _renderedDraws(variant.svg);
      expect(
        draws,
        variant.drawsNothing ? 0 : greaterThan(0),
        reason: 'the file ${variant.drawsNothing ? 'draws nothing' : 'draws'}',
      );
      expect(count, greaterThanOrEqualTo(draws));
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
