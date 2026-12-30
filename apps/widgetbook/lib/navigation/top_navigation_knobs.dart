import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumTopNavigation` constructor param, the `argsType` of
/// its stories, then the `back` and `forward` helpers that switch the two
/// callbacks.
///
/// Each part a look does not draw is left out of the bar, so the bar never
/// reports a dropped part; `position` is the one that follows the look: a
/// mobile bar and a desktop base or brand bar draw the normal position, and a
/// desktop search bar draws the right side.
class TopNavigationKnobs {
  const TopNavigationKnobs({
    this.left = SlotPreset.slot,
    this.center = SlotPreset.slot,
    this.right = SlotPreset.slot,
    required this.title,
    this.icon = SlotPreset.none,
    this.brand = SlotPreset.none,
    required this.searchField,
    required this.badge,
    required this.breadcrumbs,
    required this.sortButton,
    required this.filterButton,
    required this.closeButton,
    required this.minimizeButton,
    this.searchButton = SlotPreset.none,
    this.infoButton = SlotPreset.none,
    this.moreButton = SlotPreset.none,
    this.showSubMenu = false,
    this.primary = true,
    this.backLabel,
    this.forwardLabel,
    this.position = StratumTopNavigationPosition.normal,
    this.align = StratumTopNavigationAlign.start,
    this.fullWidth = false,
    this.windowSize,
    this.type = StratumTopNavigationType.base,
    this.themeMode,
    this.back = false,
    this.forward = false,
  });

  final SlotPreset left;
  final SlotPreset center;
  final SlotPreset right;
  final Preset<String> title;
  final SlotPreset icon;
  final SlotPreset brand;
  final Preset<StratumTextInput> searchField;
  final Preset<StratumBadge> badge;
  final Preset<StratumBreadcrumb> breadcrumbs;
  final Preset<StratumSortButton> sortButton;
  final Preset<StratumFilterButton> filterButton;
  final Preset<StratumCloseButton> closeButton;
  final Preset<StratumIconButton> minimizeButton;
  final SlotPreset searchButton;
  final SlotPreset infoButton;
  final SlotPreset moreButton;
  final bool showSubMenu;
  final bool primary;

  /// The name of the back control; empty reads the built-in Back label.
  final String? backLabel;

  /// The name of the forward control; empty reads the built-in Next label.
  final String? forwardLabel;

  /// Changes the bar only on the desktop title look; every other look draws
  /// the one position its design has.
  final StratumTopNavigationPosition position;

  /// Changes the bar only on a phone's base and title looks.
  final StratumTopNavigationAlign align;
  final bool fullWidth;

  /// The window the bar draws for; empty follows the stage's window.
  final WindowSize? windowSize;
  final StratumTopNavigationType type;
  final ThemeMode? themeMode;

  /// Whether the bar gets an `onBack` callback, which draws the Back control.
  final bool back;

  /// Whether the bar gets an `onForward` callback, which enables forward.
  final bool forward;
}
