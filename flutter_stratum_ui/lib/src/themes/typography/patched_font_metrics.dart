import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';

/// The metrics of each registered optical-center family, and the choice
/// between that patched face and its plain copy for one paragraph.
///
/// Kept out of every barrel, like `GoogleFontsLookup`: the loader records,
/// the resolver reads.
abstract final class PatchedFontMetrics {
  /// The most, in logical pixels, baseline rounding may lift text in a
  /// patched face before the plain face draws it instead.
  static const maxBaselineRise = 0.3;

  static final _byFamily = <String, FontVerticalMetrics>{};
  static var _generation = 0;

  /// Moves on every change, so a cache of earlier choices can tell it is
  /// stale.
  static int get generation => _generation;

  static FontVerticalMetrics? of(String family) => _byFamily[family];

  static void record(String family, FontVerticalMetrics metrics) {
    _byFamily[family] = metrics;
    _generation++;
  }

  /// Whether text in the patched [family] draws more than [maxBaselineRise]
  /// above where its metrics place it; false while its metrics are unknown.
  ///
  /// The engine paints a line at its baseline rounded to a whole logical
  /// pixel; under `TextLeadingDistribution.even` that baseline is
  /// `lineBox / 2 + (ascender + descender) * fontSize / unitsPerEm / 2`.
  ///
  /// - [fontSize]: the paragraph's font size, text scale applied.
  /// - [lineBox]: the line height in logical pixels.
  static bool roundsTooHigh(
    String family, {
    required double fontSize,
    required double lineBox,
  }) {
    final metrics = _byFamily[family];
    if (metrics == null || metrics.unitsPerEm == 0) return false;
    final baselineBelowCenter =
        (metrics.ascender + metrics.descender) *
        fontSize /
        metrics.unitsPerEm /
        2;
    final baseline = lineBox / 2 + baselineBelowCenter;
    final painted = (baseline + 0.5).floorToDouble();
    return baseline - painted > maxBaselineRise;
  }

  @visibleForTesting
  static void clear() {
    _byFamily.clear();
    _generation++;
  }
}
