import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/renderer_filter_work.dart';
import 'support/svg_hang_variants.dart';

void main() {
  final passing = svgHangVariants().where((variant) => variant.rule == null);

  for (final variant in passing) {
    test('the filter work count is never below the renderer trace: '
        '${variant.name}', () {
      final counts = svgFilterCounts(variant.svg);
      final traces = rendererFilterWork(variant.svg);

      expect(traces, hasLength(counts.length));
      for (var i = 0; i < counts.length; i++) {
        final count = counts[i];
        final trace = traces[i];
        if (trace == null) continue;
        expect(trace.primitives, lessThanOrEqualTo(count.primitives));
        expect(
          trace.work,
          lessThanOrEqualTo((2 * count.primitives + 1) * count.layers),
        );
      }
    });
  }

  test('the renderer trace skips a filter holding a primitive it does not '
      'support, and traces one of supported primitives only', () {
    RendererFilterWork? traceOf(String prefix) => rendererFilterWork(
      passing.firstWhere((variant) => variant.name.startsWith(prefix)).svg,
    ).single;

    expect(traceOf('a Figma drop shadow'), isNull);
    expect(traceOf('a Google sign-in'), isNull);
    expect(traceOf('an MDN drop shadow')?.primitives, 3);
    expect(traceOf('two shadows and a glow')?.work, greaterThan(0));
  });
}
