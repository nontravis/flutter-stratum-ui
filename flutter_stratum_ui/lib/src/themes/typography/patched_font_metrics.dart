import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';

/// The metrics of each registered optical-center family, which plain Google
/// faces are registered, and the choice between a patched face and its plain
/// copy for one paragraph.
///
/// Kept out of every barrel, like `GoogleFontsLookup`: the loader records,
/// the resolver reads.
abstract final class PatchedFontMetrics {
  /// The most, in logical pixels, baseline rounding may lift text in a
  /// patched face before the plain face draws it instead.
  static const maxBaselineRise = 0.3;

  /// Float error in the rise, so a rise of exactly [maxBaselineRise] keeps
  /// the patched face.
  static const _riseSlack = 1e-9;

  static final _byFamily = <String, FontVerticalMetrics>{};
  static final _plainFamilies = <String>{};
  static final _changes = _Changes();
  static var _generation = 0;

  /// Moves on every change, so a cache of earlier choices can tell it is
  /// stale.
  static int get generation => _generation;

  /// Tells its listeners after each new metrics or plain face, so text
  /// resolved earlier can pick its face again.
  static Listenable get changes => _changes;

  @visibleForTesting
  static FontVerticalMetrics? of(String family) => _byFamily[family];

  static void record(String family, FontVerticalMetrics metrics) {
    _byFamily[family] = metrics;
    _changed();
  }

  /// Notes that the plain Google face [family], or an optical-center one the
  /// patch could not read, is registered with the engine, so text can draw in
  /// it.
  static void recordPlain(String family) {
    if (_plainFamilies.add(family)) _changed();
  }

  static bool isPlainRegistered(String family) =>
      _plainFamilies.contains(family);

  /// Whether text in the patched [family] draws more than [maxBaselineRise]
  /// above where its metrics place it; false while its metrics are unknown
  /// or its units per em are 0.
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
    // Units per em of 0 make the rise NaN, which compares false, so the
    // patched face stays.
    if (metrics == null) return false;
    final baselineBelowCenter =
        (metrics.ascender + metrics.descender) *
        fontSize /
        metrics.unitsPerEm /
        2;
    final baseline = lineBox / 2 + baselineBelowCenter;
    final painted = (baseline + 0.5).floorToDouble();
    return baseline - painted > maxBaselineRise + _riseSlack;
  }

  @visibleForTesting
  static void clear() {
    _byFamily.clear();
    _plainFamilies.clear();
    _generation++;
  }

  static void _changed() {
    _generation++;
    _changes.notify();
  }
}

class _Changes extends ChangeNotifier {
  void notify() => notifyListeners();
}
