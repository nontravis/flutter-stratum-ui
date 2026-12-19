import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';

const _minTextContrast = 4.5;

final _cache = Expando<Map<(Color, Color), List<BoxShadow>>>('textShadowOn');

/// Returns `data.shadow.text` when [foreground] at full opacity has a
/// contrast under 4.5:1 against the solid [fill], else an empty list.
///
/// A pair of theme colors (the default) is cached per [data] instance, so a
/// new theme data starts empty. Set [customColor] when [fill] or [foreground]
/// is a color an app supplies, which may be animated or blended: the pair is
/// judged on each call and never cached, and a translucent fill is not solid,
/// so it gets no shadow. Pass the result to
/// `TextStyle.shadows` and `Icon.shadows`.
List<BoxShadow> textShadowOn(
  StratumThemeData data, {
  required Color fill,
  required Color foreground,
  bool customColor = false,
}) {
  final opaque = foreground.withValues(alpha: 1);
  if (customColor) {
    return fill.a < 1 ? const [] : _shadowFor(data, fill, opaque);
  }
  final byPair = _cache[data] ??= {};
  return byPair[(fill, opaque)] ??= _shadowFor(data, fill, opaque);
}

List<BoxShadow> _shadowFor(StratumThemeData data, Color fill, Color opaque) =>
    contrastRatio(opaque, fill) < _minTextContrast
    ? data.shadow.text
    : const [];

/// How many fill and foreground pairs [textShadowOn] holds for [data].
@visibleForTesting
int textShadowCacheSize(StratumThemeData data) => _cache[data]?.length ?? 0;
