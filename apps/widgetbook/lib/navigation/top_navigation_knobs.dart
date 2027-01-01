import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumTopNavigation` constructor param, the `argsType` of
/// its stories, then the `brand` helper.
///
/// `brand` set to anything but `none` builds `StratumTopNavigation.brand`,
/// which takes no `left` and no `align`.
class TopNavigationKnobs {
  const TopNavigationKnobs({
    this.left = SlotPreset.slot,
    this.center = SlotPreset.slot,
    this.right = SlotPreset.slot,
    required this.minimizeButton,
    this.align = StratumTopNavigationAlign.start,
    this.fullWidth = false,
    this.primary = true,
    this.windowSize,
    this.themeMode,
    this.brand = SlotPreset.none,
  });

  final SlotPreset left;
  final SlotPreset center;
  final SlotPreset right;
  final Preset<StratumIconButton> minimizeButton;

  /// Changes the bar only on a phone.
  final StratumTopNavigationAlign align;
  final bool fullWidth;
  final bool primary;

  /// The window the bar draws for; empty follows the stage's window.
  final WindowSize? windowSize;
  final ThemeMode? themeMode;

  /// The brand part, which picks the constructor.
  final SlotPreset brand;
}
