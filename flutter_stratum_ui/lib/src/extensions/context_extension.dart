import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/extensions/reduce_motion_scope.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

extension StratumThemeContextExtension on BuildContext {
  /// The theme of the nearest mode a component was given, else of the app's
  /// mode.
  StratumTheme get theme => StratumTheme.of(this);

  /// Whether the app or the platform asks for less motion at this context.
  ///
  /// A [ReduceMotionScope] set to true above this context asks first; one set
  /// to false changes nothing. `disableAnimations` and `reduceMotion` come from
  /// the nearest [MediaQuery], so an app or a test that sets them reaches every
  /// caller and a platform change rebuilds it, else from the view's dispatcher;
  /// the platform's `reduceMotion` counts even when a [MediaQuery] says false.
  bool get reducesMotion {
    final features = View.of(this).platformDispatcher.accessibilityFeatures;
    final disable =
        MediaQuery.maybeDisableAnimationsOf(this) ?? features.disableAnimations;
    final reduce =
        (MediaQuery.maybeReduceMotionOf(this) ?? false) ||
        features.reduceMotion;
    return (ReduceMotionScope.maybeOf(this) ?? false) || disable || reduce;
  }

  /// The theme of [mode], else of the nearest mode a component was given, else
  /// of the app's mode.
  StratumTheme getTheme([ThemeMode? mode]) =>
      StratumTheme.of(this, themeMode: mode);

  /// The theme data of [mode], else of the nearest mode a component was given,
  /// else of the app's mode, from the nearest [StratumThemeApplication].
  ///
  /// Throws a [FlutterError] that names [StratumThemeApplication] when
  /// none is above this context.
  StratumThemeData themeData([ThemeMode? mode]) =>
      StratumThemeApplication.of(this, themeMode: mode);

  /// The default widget size of the theme [themeData] reads for [mode], for
  /// the current window size; throws like [themeData], and like
  /// `WindowSizeScope.of` when the size varies per window size and no scope is
  /// above.
  WidgetSize defaultWidgetSize([ThemeMode? mode]) =>
      StratumTheme.of(this, themeMode: mode).defaultWidgetSize;

  /// The window size class of the nearest `WindowSizeScope` or component given
  /// a `windowSize`; throws the scope's error, which says how to wrap the app,
  /// when neither is above.
  WindowSize get windowSize => deviceWindow.windowSize;

  void clearFocus() => FocusScope.of(this).unfocus();

  void requestScopeFocus() => FocusScope.of(this).requestScopeFocus();

  void requestFocus([FocusNode? node]) =>
      FocusScope.of(this).requestFocus(node);
}
