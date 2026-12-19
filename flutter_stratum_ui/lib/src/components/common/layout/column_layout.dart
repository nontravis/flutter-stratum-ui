/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/box_layout.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/layout/flex_layout.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A column on [FlexLayout]: style, interaction, semantics, and scrolling
/// come from [BoxLayout].
///
/// A height or max height in `style` forces [MainAxisSize.max], so the
/// column fills the height it is given. `gap` becomes [Flex.spacing].
class ColumnLayout extends FlexLayout {
  const new({
    super.key,
    super.ratio,
    super.rotate,
    super.transform,
    super.transformAlignment,
    super.keepAlive,
    super.repaintBoundary,
    super.semantics,
    super.interaction,
    super.scroll,
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.textBaseline,
    super.crossAxisIntrinsic,
    super.gap,
    super.focusGroup,
    required super.children,
    super.style,
    super.onEndAnimate,
  }) : super(direction: Axis.vertical);
}
