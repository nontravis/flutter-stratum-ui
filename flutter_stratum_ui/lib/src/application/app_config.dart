import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'generated/app_config.freezed.dart';

/// Builds the app from `StratumApplication`'s current [StratumAppConfig].
///
/// Runs again with each new config, so build the router and providers
/// outside it.
typedef StratumAppBuilder = Widget Function(
  BuildContext context,
  StratumAppConfig stratum,
);

/// The values `StratumApplication` hands its [StratumAppBuilder],
/// built again on each `StratumApplication` rebuild and
/// when the active theme, the window size class, the text scale, or the
/// platform locale changes.
@valueModel
class StratumAppConfig with _$StratumAppConfig {
  const new({
    required this.theme,
    required this.darkTheme,
    required this.themeMode,
    required this.builder,
  });

  /// The Material theme of the active data's light set.
  final ThemeData theme;

  /// The Material theme of the active data's dark set, null with none.
  final ThemeData? darkTheme;

  /// The theme mode `StratumApplication.themeMode` passed.
  final ThemeMode themeMode;

  /// Inserts the theme application and the other inner layers of
  /// `StratumApplication`, outer to inner, around its child; an app with a
  /// builder of its own chains it as
  /// `stratum.builder(context, MyWrapper(child: child!))`.
  final TransitionBuilder builder;
}
