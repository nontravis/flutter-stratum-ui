import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumTopNavigationActions` constructor param, the
/// `argsType` of its stories.
class TopNavigationActionsKnobs {
  const TopNavigationActionsKnobs({
    required this.searchButton,
    required this.sortButton,
    required this.filterButton,
    this.right = SlotPreset.slot,
    required this.moreButton,
    required this.closeButton,
    this.showSubMenu = false,
    this.disabled = false,
    this.themeMode,
  });

  final Preset<StratumIconButton> searchButton;
  final Preset<StratumSortButton> sortButton;
  final Preset<StratumFilterButton> filterButton;
  final SlotPreset right;
  final Preset<StratumIconButton> moreButton;
  final Preset<StratumCloseButton> closeButton;
  final bool showSubMenu;
  final bool disabled;
  final ThemeMode? themeMode;
}
