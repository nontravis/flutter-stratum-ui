/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:meta/meta.dart';

/// The theme values the close button of a [ModalLayout] and
/// [StratumModalCloseButton] both draw.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalCloseLook {
  new(StratumTheme theme)
    : rest = theme.color.icon.defaults.secondary,
      active = theme.color.icon.defaults.primary,
      hoverFill = theme.color.state.hoverLight,
      pressFill = theme.color.state.pressLight,
      borderRadius = BorderRadius.circular(theme.radius.md);

  /// The glyph's color at rest.
  final Color rest;

  /// The glyph's color while hovered or pressed.
  final Color active;

  final Color hoverFill;
  final Color pressFill;
  final BorderRadius borderRadius;
}
