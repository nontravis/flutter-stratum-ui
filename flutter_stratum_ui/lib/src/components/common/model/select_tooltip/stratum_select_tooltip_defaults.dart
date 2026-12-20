import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_select_tooltip_defaults.freezed.dart';

/// Rewrites the working [actions] of a select tooltip into the ones it opens.
typedef SelectTooltipActionsBuilder = List<StratumSelectTooltipItem> Function(
  BuildContext context,
  List<StratumSelectTooltipItem> actions,
);

/// The app-wide defaults of the select tooltip.
///
/// Registered under `StratumSelectTooltip` in `componentPartDefaults`.
@valueModel
abstract class StratumSelectTooltipDefaults
    with _$StratumSelectTooltipDefaults {
  const factory({
    /// Adds, removes, or reorders the actions before the tooltip opens; null
    /// opens the working actions as they are.
    SelectTooltipActionsBuilder? actionsBuilder,
  }) = _StratumSelectTooltipDefaults;
}
