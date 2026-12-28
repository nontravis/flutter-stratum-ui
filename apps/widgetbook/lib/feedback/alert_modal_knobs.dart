import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert_modal/stratum_alert_modal_align.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumAlertModal` constructor param, then the helper knob,
/// the `argsType` of its stories.
class AlertModalKnobs {
  const AlertModalKnobs({
    required this.title,
    required this.description,
    this.content = SlotPreset.none,
    this.icon = SlotPreset.none,
    this.illustration = SlotPreset.none,
    this.showGraphic = true,
    this.align = StratumAlertModalAlign.center,
    required this.primaryButton,
    required this.secondaryButton,
    required this.tertiaryButton,
    this.actions = SlotPreset.none,
    required this.loadingLabel,
    this.showLoadingLabel = true,
    this.actionsPosition = StratumBottomActionsPosition.horizontal,
    this.showClose = true,
    this.dismissOnTapOutside = false,
    this.layoutSize = ModalLayoutSize.medium,
    this.feedbackState,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    this.changedText = false,
  });

  final RequiredPreset<String> title;
  final RequiredPreset<String> description;
  final SlotPreset content;
  final SlotPreset icon;
  final SlotPreset illustration;
  final bool showGraphic;
  final StratumAlertModalAlign align;
  final Preset<StratumButton> primaryButton;
  final Preset<StratumButton> secondaryButton;
  final Preset<StratumButton> tertiaryButton;
  final SlotPreset actions;
  final Preset<String> loadingLabel;
  final bool showLoadingLabel;
  final StratumBottomActionsPosition actionsPosition;
  final bool showClose;
  final bool dismissOnTapOutside;
  final ModalLayoutSize layoutSize;
  final FeedbackState? feedbackState;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<ModalLayoutCustomStyle> customStyle;

  /// Swaps the title and description for a failure text, so a screen reader
  /// speaks the new text when [loading] turns off.
  final bool changedText;
}
