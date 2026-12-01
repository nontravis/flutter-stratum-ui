import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart'
    show debugCheckNoComponentStyle;

/// The chip style of [component]: the app-wide default registered under it
/// in `componentPartDefaults`, then [custom] over it, field by field.
///
/// Badge, Counter, Tag, StatusIndicator, and the avatars take a
/// [StratumChipStyle], so none reads the styles map; one registered under
/// [component] throws in a debug build.
StratumChipStyle? chipStyleOf(
  BuildContext context,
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
  return appWide?.merge(custom) ?? custom;
}
