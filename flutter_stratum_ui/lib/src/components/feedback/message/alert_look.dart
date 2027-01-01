import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The colors and glyph an alert draws for a kind and an accent; the alert
/// and the inline alert share them.
abstract final class AlertLook {
  /// The look for [kind] and [accent] from the tokens of [theme].
  ///
  /// A warning on the strong accent is the one exception: its solid
  /// background is light in every mode, so its content takes the light
  /// theme's colors, read from [context], and no shadow.
  static MessageLook of(
    BuildContext context,
    StratumTheme theme,
    FeedbackState kind,
    StratumFeedbackAccent accent,
  ) {
    final c = theme.color;
    final softText = c.text.defaults.primary;
    return switch (accent) {
      StratumFeedbackAccent.light => MessageLook(
        background: c.background.control.popover,
        icon: _iconColor(c, kind),
        text: softText,
        border: Border.all(
          color: c.border.defaults.normal,
          width: MessageLook.lightBorderWidth,
        ),
      ),
      StratumFeedbackAccent.medium => MessageLook(
        background: _pick(
          kind,
          info: c.background.subtle.blue,
          negative: c.background.subtle.negative,
          warning: c.background.subtle.warning,
          positive: c.background.subtle.positive,
        ),
        icon: _iconColor(c, kind),
        text: softText,
        border: Border.all(
          color: _pick(
            kind,
            info: c.border.subtle.blue,
            negative: c.border.subtle.negative,
            warning: c.border.subtle.warning,
            positive: c.border.subtle.positive,
          ),
          width: MessageLook.thinBorderWidth,
        ),
      ),
      StratumFeedbackAccent.strong => switch (kind) {
        FeedbackState.warning => _lightContentOn(
          context,
          c.background.color.warning,
        ),
        FeedbackState.info => _onColor(theme, c.background.color.blue),
        FeedbackState.negative => _onColor(theme, c.background.color.negative),
        FeedbackState.positive => _onColor(theme, c.background.color.positive),
      },
    };
  }

  static MessageLook _lightContentOn(BuildContext context, Color background) {
    final light = StratumTheme.of(context, themeMode: ThemeMode.light).color;
    return MessageLook(
      background: background,
      icon: light.icon.defaults.primary,
      text: light.text.defaults.primary,
      contentMode: ThemeMode.light,
    );
  }

  static MessageLook _onColor(StratumTheme theme, Color background) {
    final c = theme.color;
    return MessageLook(
      background: background,
      icon: c.icon.defaults.primaryOnColor,
      text: c.text.defaults.primaryOnColor,
      textShadows: theme.shadow.text,
      closeIcon: c.icon.defaults.primaryOnColor,
    );
  }

  /// The icon Figma draws for [kind], each kind its own shape.
  static IconData glyphOf(FeedbackState kind) => switch (kind) {
    FeedbackState.info => PhosphorIconsFill.info,
    FeedbackState.negative => PhosphorIconsFill.warning,
    FeedbackState.warning => PhosphorIconsFill.warningDiamond,
    FeedbackState.positive => PhosphorIconsFill.checkCircle,
  };

  static Color _iconColor(StratumColorTokens c, FeedbackState kind) => _pick(
    kind,
    info: c.icon.color.blue,
    negative: c.icon.color.negative,
    warning: c.icon.color.warning,
    positive: c.icon.color.positive,
  );

  static Color _pick(
    FeedbackState kind, {
    required Color info,
    required Color negative,
    required Color warning,
    required Color positive,
  }) => switch (kind) {
    FeedbackState.info => info,
    FeedbackState.negative => negative,
    FeedbackState.warning => warning,
    FeedbackState.positive => positive,
  };
}
