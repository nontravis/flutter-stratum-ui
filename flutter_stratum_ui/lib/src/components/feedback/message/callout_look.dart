import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_look.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The colors and border one callout draws for an accent; the callout and
/// the inline callout share them.
///
/// The strong accent draws on the inverse surface tokens, so a dark theme
/// flips it with no branch here.
abstract final class CalloutLook {
  /// The look for [accent] from the tokens of [theme].
  ///
  /// [strongBorder] false draws no border on the strong accent.
  static MessageLook of(
    StratumTheme theme,
    StratumFeedbackAccent accent, {
    required bool strongBorder,
  }) {
    final c = theme.color;
    final border = c.border.defaults.normal;
    final softText = c.text.defaults.primary;
    final softIcon = c.icon.defaults.primary;
    return switch (accent) {
      StratumFeedbackAccent.light => MessageLook(
        background: c.background.control.popover,
        icon: softIcon,
        text: softText,
        border: Border.all(color: border, width: MessageLook.lightBorderWidth),
      ),
      StratumFeedbackAccent.medium => MessageLook(
        background: c.background.defaults.surface,
        icon: softIcon,
        text: softText,
        border: Border.all(color: border, width: MessageLook.thinBorderWidth),
      ),
      StratumFeedbackAccent.strong => MessageLook(
        background: c.background.defaults.normalInverse,
        icon: c.icon.defaults.primaryInverse,
        text: c.text.defaults.primaryInverse,
        closeIcon: c.icon.defaults.primaryInverse,
        border: strongBorder
            ? Border.all(color: border, width: MessageLook.thinBorderWidth)
            : null,
      ),
    };
  }

  /// The mode a strong callout's secondary button draws in: the brightness of
  /// the [surface] it sits on.
  ///
  /// Figma pins the button dark on the dark strong surface; when the app's
  /// mode turns that surface light, the pin turns with it.
  static ThemeMode strongButtonModeOn(Color surface) =>
      switch (ThemeData.estimateBrightnessForColor(surface)) {
        Brightness.dark => ThemeMode.dark,
        Brightness.light => ThemeMode.light,
      };
}
