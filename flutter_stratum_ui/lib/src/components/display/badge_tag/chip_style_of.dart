import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The chip style of [component]: the app-wide default registered under it
/// in `componentPartDefaults`, then [custom] over it, field by field.
///
/// Badge, Counter, Tag, StatusIndicator, and the avatars take a
/// [StratumChipStyle], so none reads the styles map; one registered under
/// [component] throws in a debug build.
///
/// Each valid `customWidth` and `customHeight` of [owner] sits between the
/// two: the app-wide box loses that axis's size fields through
/// `withoutCustomSizeFields`, and [custom]'s own box size still wins over
/// both.
StratumChipStyle? chipStyleOf(
  BuildContext context,
  StratumWidgetProps owner,
  Type component,
  StratumChipStyle? custom,
) {
  assert(
    debugCheckNoComponentStyle(context, component, StratumChipStyle),
    'unreachable: debugCheckNoComponentStyle either returns true or throws',
  );
  final appWide = StratumComponentDefaults.partsOf<StratumChipStyle>(
    context,
    component,
  );
  final base = appWide?.copyWith(
    box: owner.withoutCustomSizeFields(appWide.box),
  );
  return base?.merge(custom) ?? custom;
}
