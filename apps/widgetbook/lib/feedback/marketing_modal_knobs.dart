import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumMarketingModal` constructor param, the `argsType` of
/// its stories. The modal takes one graphic, so media wins over the
/// illustration, and the illustration over the icon.
class MarketingModalKnobs {
  const MarketingModalKnobs({
    required this.title,
    required this.description,
    this.content = SlotPreset.none,
    this.icon = SlotPreset.none,
    this.illustration = SlotPreset.none,
    required this.media,
    this.position = StratumMarketingModalPosition.start,
    required this.primaryButton,
    required this.secondaryButton,
    required this.tertiaryButton,
    required this.textInput,
    this.actions = SlotPreset.none,
    this.actionsPosition,
    this.showClose = true,
    required this.closeButtonStyle,
    this.layoutSize,
    this.themeMode,
    required this.customStyle,
  });

  final RequiredPreset<String> title;
  final RequiredPreset<String> description;
  final SlotPreset content;
  final SlotPreset icon;
  final SlotPreset illustration;
  final Preset<Widget> media;
  final StratumMarketingModalPosition position;
  final Preset<StratumButton> primaryButton;
  final Preset<StratumButton> secondaryButton;
  final Preset<StratumButton> tertiaryButton;
  final Preset<StratumTextInput> textInput;
  final SlotPreset actions;
  final StratumBottomActionsPosition? actionsPosition;
  final bool showClose;
  final Preset<StratumModalCloseButtonCustomStyle> closeButtonStyle;
  final ModalLayoutSize? layoutSize;
  final ThemeMode? themeMode;
  final Preset<ModalLayoutCustomStyle> customStyle;
}
