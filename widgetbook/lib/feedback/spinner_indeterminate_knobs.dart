import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// One field per `StratumSpinnerIndeterminate` constructor param, the
/// `argsType` of its stories.
///
/// `fill` is no constructor param: true builds the `.fill()` arc, which takes
/// the shorter side of the stage and ignores `size` and `customSize`.
class SpinnerIndeterminateKnobs {
  const SpinnerIndeterminateKnobs({
    this.size = WidgetSize.medium,
    this.themeMode,
    this.colored = false,
    this.customSize,
    this.fill = false,
  });

  final WidgetSize? size;
  final ThemeMode? themeMode;
  final bool colored;
  final double? customSize;
  final bool fill;
}
