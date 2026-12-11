import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_type.dart';
import 'package:flutter_stratum_ui/src/themes/font_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';

/// A Google font in one of its two drawings: as the package loads it, or
/// with its vertical metrics patched around the optical center.
typedef GoogleFontKey = ({String name, bool opticalCenter});

/// The weights each Google font of a typography loads in: its weight set.
///
/// The one home of the weight-set rule: the theme controller's Google
/// wait loads each Google font in these weights, and `TypographyResolver`
/// draws each Google font only in them, whether or not a wait ran.
///
/// Deliberately kept out of `lib/src/themes/themes.dart` and every barrel
/// it feeds, as `google_fonts_lookup.dart` is: `resolver.dart`,
/// `theme_controller.dart`, and their tests import this file directly.
abstract final class GoogleFontWeights {
  static final _sets = Expando<Map<GoogleFontKey, Set<FontWeight>>>(
    'GoogleFontWeights sets',
  );

  /// Each Google font [typography] names, by its Google Fonts family name and
  /// optical-center switch, to the weights it loads in: a font a tag names
  /// for a type, as `font` or `mono`, in that type's weight, `table` taking
  /// body's; every tag's `body` font and theme-wide `mono` in every type's
  /// weight.
  ///
  /// App and theme fonts are absent; two font keys of one family and switch
  /// share one set, and two keys that differ in the switch each keep their
  /// own. A type [typography] lacks adds no weight: only a hand-built
  /// typography lacks one, since the parser requires every type but
  /// `table`. Unmodifiable, and computed once per [typography] instance.
  static Map<GoogleFontKey, Set<FontWeight>> of(StratumTypography typography) =>
      _sets[typography] ??= _compute(typography);

  /// [weight] snapped into [weights]: [weight] itself when [weights] holds
  /// it or is empty, else the weight in [weights] nearest to it by absolute
  /// difference, the heavier on a tie.
  static FontWeight snap(FontWeight weight, Set<FontWeight> weights) {
    if (weights.isEmpty || weights.contains(weight)) return weight;
    return weights.reduce((best, candidate) {
      final distance = (candidate.value - weight.value).abs();
      final bestDistance = (best.value - weight.value).abs();
      return distance < bestDistance ||
              (distance == bestDistance && candidate.value > best.value)
          ? candidate
          : best;
    });
  }

  static Map<GoogleFontKey, Set<FontWeight>> _compute(
    StratumTypography typography,
  ) {
    FontWeight? weightOf(FontType type) =>
        typography.types[type == FontType.table ? FontType.body : type]?.weight;
    final every = {for (final type in FontType.values) ?weightOf(type)};
    final weights = <GoogleFontKey, Set<FontWeight>>{};
    void use(String? key, Iterable<FontWeight> typeWeights) {
      final font = key == null ? null : typography.fonts[key];
      if (font == null || font.source != StratumFontSource.google) return;
      final fontKey = (name: font.family, opticalCenter: font.opticalCenter);
      (weights[fontKey] ??= {}).addAll(typeWeights);
    }

    for (final set in typography.families.values) {
      for (final type in FontType.values) {
        final weight = weightOf(type);
        if (set.types[type] case final ref?) {
          use(ref.font, [?weight]);
          use(ref.mono, [?weight]);
        }
        // The resolver draws every tag's body font as a fallback at the
        // requested type's weight (`TypographyResolver`'s fallback list),
        // even for a type the tag never names.
        use(set.types[FontType.body]?.font, [?weight]);
      }
      use(set.mono, every);
    }
    return Map<GoogleFontKey, Set<FontWeight>>.unmodifiable({
      for (final MapEntry(:key, :value) in weights.entries)
        key: Set<FontWeight>.unmodifiable(value),
    });
  }
}
