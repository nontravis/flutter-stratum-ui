import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/preset.dart';

/// One field per `StratumSearchTopNavigation` constructor param, the
/// `argsType` of its stories, then the `back` helper that switches `onBack`.
class SearchTopNavigationKnobs {
  const SearchTopNavigationKnobs({
    required this.searchField,
    this.backLabel,
    required this.actions,
    this.position = StratumTopNavigationPosition.normal,
    this.fullWidth = false,
    this.primary = true,
    this.windowSize,
    this.themeMode,
    this.back = false,
  });

  final RequiredPreset<StratumTextInput> searchField;

  /// The name of the back control; empty reads the built-in Back label.
  final String? backLabel;
  final Preset<StratumTopNavigationActions> actions;
  final StratumTopNavigationPosition position;
  final bool fullWidth;
  final bool primary;

  /// The window the bar draws for; empty follows the stage's window.
  final WindowSize? windowSize;
  final ThemeMode? themeMode;

  /// Whether the bar gets an `onBack` callback, which draws the Back control.
  final bool back;
}
