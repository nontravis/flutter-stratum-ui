/// @docImport 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
library;

import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/callout/stratum_inline_callout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/callout/stratum_inline_callout_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/callout_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_body.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows a one-line tip, hint, or prompt beside the content it is about.
///
/// A null [title] draws no headline, and [showIcon] false draws no icon.
///
/// ## Use when
///
/// - A short nudge sits next to its content, such as finishing a profile
///
/// ## Don't use when
///
/// - The message needs body text or more than two actions; use
///   [StratumCallout] instead
/// - The message reports the status of one row, record, or field; use
///   [StratumInlineAlert] instead
class StratumInlineCallout extends StratumStatelessWidget {
  const new({
    super.key,
    required this.description,
    this.title,
    this.closeLabel,
    this.showIcon = true,
    this.icon,
    this.primaryButton,
    this.secondaryButton,
    this.link,
    this.accent = StratumFeedbackAccent.light,
    super.size,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.onClose,
    this.customStyle,
  }) : assert(description != '', 'A StratumInlineCallout needs a description.'),
       assert(title != '', 'A StratumInlineCallout title must not be empty.'),
       assert(
         closeLabel != '',
         'A StratumInlineCallout closeLabel must not be empty; pass null for '
         'the built-in label.',
       );

  /// The body text, one or two sentences.
  final String description;

  /// The headline, one short phrase; null draws none.
  final String? title;

  /// The close button's spoken name; null reads the built-in "Close" in the
  /// language of the locale. Must not be empty: a debug build asserts.
  final String? closeLabel;

  /// Whether the info icon is drawn before the text.
  final bool showIcon;

  /// Drawn in place of the info glyph, in its box; a screen reader skips it.
  /// Null draws the info glyph.
  final Widget? icon;

  /// The main action, a button that takes the callout's primary look where it
  /// sets none; null draws none.
  final StratumButton? primaryButton;

  /// The lesser action, a button beside the primary one that takes the
  /// secondary look where it sets none; null draws none.
  final StratumButton? secondaryButton;

  /// A link to more, drawn before the buttons; it shows the outside mark unless
  /// it sets one. Null draws none.
  final StratumLinkText? link;

  /// How strongly the callout stands out.
  final StratumFeedbackAccent accent;

  /// Runs when the close button is pressed, after focus has moved to the
  /// next control outside the widget, else the previous one; null draws no
  /// close button. The widget never hides itself: the app removes it.
  final VoidCallback? onClose;

  /// The callout's own colors over the theme's, field by field.
  final StratumInlineCalloutCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final custom = customStyle;
    final look = CalloutLook.of(theme, accent, strongBorder: false).recolored(
      background: custom?.background,
      borderColor: custom?.borderColor,
      text: custom?.textColor,
      icon: custom?.iconColor,
    );
    final box = resolveBoxSize(
      context,
      boxOf: (_) => 0,
      steps: const [WidgetSize.medium],
    );
    final size = resolveDefaultSize(context);
    return MessageBody(
      title: title,
      description: description,
      showIcon: showIcon,
      icon: icon ?? const Icon(PhosphorIconsRegular.info),
      actions: _actionsOf(theme, look, size),
      close: MessageCloseButton.maybe(
        context,
        onClose: onClose,
        label: closeLabel,
        look: look,
        themeMode: themeMode,
      ),
      customWidth: box.width,
      customHeight: box.height,
      style: _styleOf(theme, look, size),
    );
  }

  MessageActionRow? _actionsOf(
    StratumTheme theme,
    MessageLook look,
    WidgetSize size,
  ) => MessageActionRow.maybe(
    primary: primaryButton,
    secondary: secondaryButton,
    link: link,
    primaryStyle: StratumButtonStyle.filledBrand,
    secondaryStyle: accent == StratumFeedbackAccent.strong
        ? StratumButtonStyle.filled
        : StratumButtonStyle.outline,
    order: MessageRowOrder.inline,
    size: size,
    theme: theme,
    themeMode: themeMode,
    secondaryThemeMode: accent == StratumFeedbackAccent.strong
        ? CalloutLook.strongButtonModeOn(look.background)
        : themeMode,
    linkColor: accent == StratumFeedbackAccent.strong ? look.text : null,
  );

  /// The least width the text keeps beside the actions before they move under
  /// it, in logical px; Figma binds it to no token.
  static const double _textLeastWidth = 120;

  /// The two Figma steps: [WidgetSize.medium] and below draw the medium one,
  /// every other size the large one.
  static MessageBodyStyle _styleOf(
    StratumTheme theme,
    MessageLook look,
    WidgetSize size,
  ) {
    final space = theme.space;
    final metrics = StratumInlineCalloutMetrics.of(size);
    if (size <= WidgetSize.medium) {
      return MessageBodyStyle(
        look: look,
        layout: MessageRowOrder.inline,
        minWidth: metrics.minWidth,
        radius: theme.radius.md,
        padding: SpaceDirectional.insetOnly(
          start: space.sm,
          top: space.xs4,
          end: space.xs2,
          bottom: space.xs4,
        ),
        minHeight: space.xl4,
        iconSize: space.lg,
        iconGap: space.xs2,
        textGap: space.xs2,
        title: StratumTextStyle.body.s14.semiBold,
        description: StratumTextStyle.body.s14.regular,
        lineHeight: space.xl3,
        textPadding: space.xs4,
        textLeastWidth: _textLeastWidth,
        actionsGap: space.zero,
        stackedBottomSpace: math.max(0, space.sm - space.xs4),
      );
    }
    return MessageBodyStyle(
      look: look,
      layout: MessageRowOrder.inline,
      minWidth: metrics.minWidth,
      radius: theme.radius.md,
      padding: SpaceDirectional.insetOnly(
        start: space.sm,
        top: space.xs2,
        end: space.sm,
        bottom: space.xs2,
      ),
      minHeight: space.xl5,
      iconSize: space.xl,
      iconGap: space.sm,
      textGap: space.xs2,
      title: StratumTextStyle.body.s14.semiBold,
      description: StratumTextStyle.body.s14.regular,
      lineHeight: space.xl3,
      textPadding: space.xs4,
      textLeastWidth: _textLeastWidth,
      actionsGap: space.xs4,
      stackedBottomSpace: math.max(0, space.sm - space.xs2),
    );
  }
}
