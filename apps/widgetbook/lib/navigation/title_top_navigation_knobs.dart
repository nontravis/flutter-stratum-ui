import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumTitleTopNavigation` constructor param, the `argsType`
/// of its stories, then the `back` and `forward` helpers that switch the two
/// callbacks.
class TitleTopNavigationKnobs {
  const TitleTopNavigationKnobs({
    this.backLabel,
    this.forwardLabel,
    required this.breadcrumbs,
    this.icon = SlotPreset.none,
    required this.title,
    required this.badge,
    this.infoButton = SlotPreset.none,
    this.center = SlotPreset.slot,
    required this.actions,
    required this.minimizeButton,
    this.position = StratumTopNavigationPosition.normal,
    this.align = StratumTopNavigationAlign.start,
    this.fullWidth = false,
    this.primary = true,
    this.windowSize,
    this.themeMode,
    this.back = false,
    this.forward = false,
  });

  /// The name of the back control; empty reads the built-in Back label.
  final String? backLabel;

  /// The name of the forward control; empty reads the built-in Next label.
  final String? forwardLabel;
  final Preset<StratumBreadcrumb> breadcrumbs;
  final SlotPreset icon;
  final Preset<String> title;
  final Preset<StratumBadge> badge;
  final SlotPreset infoButton;
  final SlotPreset center;
  final Preset<StratumTopNavigationActions> actions;
  final Preset<StratumIconButton> minimizeButton;
  final StratumTopNavigationPosition position;
  final StratumTopNavigationAlign align;
  final bool fullWidth;
  final bool primary;

  /// The window the bar draws for; empty follows the stage's window.
  final WindowSize? windowSize;
  final ThemeMode? themeMode;

  /// Whether the bar gets an `onBack` callback, which draws the Back control.
  final bool back;

  /// Whether the bar gets an `onForward` callback, which enables forward.
  final bool forward;
}
