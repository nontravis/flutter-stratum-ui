import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `PageLayout` constructor param, the `argsType` of its
/// stories; each slot param is a [SlotPreset].
class PageLayoutKnobs {
  const PageLayoutKnobs({
    this.header = SlotPreset.slot,
    this.left = SlotPreset.slot,
    this.mainTop = SlotPreset.slot,
    this.top = SlotPreset.slot,
    this.tab = SlotPreset.slot,
    this.body = SlotPreset.slot,
    this.bottom = SlotPreset.slot,
    this.right = SlotPreset.slot,
    this.footer = SlotPreset.slot,
    this.snack = SlotPreset.slot,
    required this.safeArea,
    this.resizeToAvoidKeyboard = true,
    this.loading = false,
    required this.loadingBuilder,
    required this.loadingLabel,
    this.showLoadingLabel = true,
    this.loadingInverse = false,
    required this.spinnerMetrics,
    required this.controller,
    required this.leftSide,
    required this.rightSide,
    this.inlinePanesFrom = WindowSize.tablet,
    this.rightAsOverlay = false,
    this.minCenterWidth = 320,
    required this.leftDividerBuilder,
    required this.rightDividerBuilder,
    this.edgeSwipe = true,
    this.onDrawerChanged = true,
    required this.customStyle,
    required this.systemStyle,
    required this.setting,
  });

  final SlotPreset header;
  final SlotPreset left;
  final SlotPreset mainTop;
  final SlotPreset top;
  final SlotPreset tab;
  final SlotPreset body;
  final SlotPreset bottom;
  final SlotPreset right;
  final SlotPreset footer;
  final SlotPreset snack;
  final RequiredPreset<PageSafeArea> safeArea;
  final bool resizeToAvoidKeyboard;
  final bool loading;
  final Preset<WidgetBuilder> loadingBuilder;
  final Preset<String> loadingLabel;
  final bool showLoadingLabel;
  final bool loadingInverse;
  final Preset<StratumSpinnerMetrics> spinnerMetrics;
  final Preset<PageLayoutController> controller;
  final RequiredPreset<PageSide> leftSide;
  final RequiredPreset<PageSide> rightSide;

  /// The smallest window size whose panes sit inline, the one choice the
  /// playground offers for `inlinePanes`.
  final WindowSize inlinePanesFrom;
  final bool rightAsOverlay;
  final double minCenterWidth;
  final Preset<SplitDividerBuilder> leftDividerBuilder;
  final Preset<SplitDividerBuilder> rightDividerBuilder;
  final bool edgeSwipe;

  /// Whether the page reports each drawer change.
  final bool onDrawerChanged;
  final Preset<PageLayoutStyle> customStyle;
  final Preset<SystemStyle> systemStyle;
  final Preset<WidgetSettingKey> setting;
}
