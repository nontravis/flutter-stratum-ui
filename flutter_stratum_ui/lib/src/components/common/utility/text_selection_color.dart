import 'dart:ui' show Color;

import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';

const double _highlightOpacity = 0.3;

/// The highlight behind selected text in a component that owns its selection,
/// such as a form field.
///
/// Internal: no barrel exports this file.
Color textSelectionColorOf(StratumColorTokens colors) =>
    colors.border.color.brand.withValues(alpha: _highlightOpacity);
