import 'dart:async' show unawaited;

import 'package:flutter/semantics.dart' show Assertiveness, SemanticsService;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_status/stratum_chat_status_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of the spinner and of the box each check sits in, and the height
/// of the other looks that are not failed, in logical px.
const double _glyphSide = 16;

/// The space between the start edge of a check's box and the check itself, in
/// logical px.
const double _checkInset = 4;

/// The icon size whose check paints 8.25 px wide, the width of the design's
/// sent check; the Phosphor check paints 0.78 of its size.
const double _checkSize = 10.5;

/// The width the sent check paints at [_checkSize], in logical px.
const double _checkWidth = 8.25;

/// The icon size whose pair of checks paints 11.75 px wide, the width of the
/// design's read checks; the Phosphor checks paint 0.94 of their size.
const double _checksSize = 12.5;

/// The width the read checks paint at [_checksSize], in logical px.
const double _checksWidth = 11.75;

/// The space between Retry and the discard button in logical px.
const double _gap = 8;

/// Shows how far a sent message has got: sending, sent, read, or failed with
/// Retry and discard.
///
/// Also called: Delivery status, Send status.
///
/// Sits under a sent message's bubble, never under a received one. Sending
/// draws a spinner, sent one check, and read two checks in the
/// secondary icon color. Failed draws a Retry button and a discard icon
/// button in the destructive style, each only when its callback is set, so
/// none is a dead control; a failed status with neither callback draws a
/// failure icon. The status follows what the app passes in [status]: the app
/// resends or removes the message, then changes it. A change between looks
/// swaps the glyph over the theme's status tick motion, and at once while
/// motion is reduced.
///
/// ## Use when
///
/// - A message the user sent must show whether it is sending, sent, read, or
///   failed
/// - A failed message needs a one-tap retry or discard
///
/// ## Don't use when
///
/// - The message was received, or a system actor sent it
///
/// ## Accessibility
///
/// - Sending, sent, and read read as the text [statusLabel], else the
///   built-in word in English or Thai; sent and read differ by one check
///   against two, never by color alone
/// - A change into failed announces [failedAnnouncement], else "Message not
///   sent. Retry", once and assertively; a rebuild that stays failed, and a
///   status that starts failed, announce nothing; inside a chat view the view
///   announces it, so this status stays silent
/// - Retry and discard are buttons named [retryLabel] and [discardLabel], else
///   the built-in words; Tab moves from Retry to discard, and Enter or Space
///   presses the focused one
/// - Under high contrast the checks draw at full strength; a [customStyle]
///   `checkColor` replaces the check color for a contrast exception
class StratumChatStatus extends StratumStatefulWidget {
  const new({
    super.key,
    required this.status,
    this.statusLabel,
    this.retryLabel,
    this.discardLabel,
    this.failedAnnouncement,
    this.onRetryPressed,
    this.onDiscardPressed,
    this.customStyle,
  }) : assert(
         statusLabel != '',
         'StratumChatStatus.statusLabel must not be empty.',
       ),
       assert(
         retryLabel != '',
         'StratumChatStatus.retryLabel must not be empty.',
       ),
       assert(
         discardLabel != '',
         'StratumChatStatus.discardLabel must not be empty.',
       ),
       assert(
         failedAnnouncement != '',
         'StratumChatStatus.failedAnnouncement must not be empty.',
       );

  /// How far the message has got.
  final StratumChatSendStatus status;

  /// The words a screen reader reads for sending, sent, and read, in place of
  /// the built-in word; null reads the built-in word. Must not be empty.
  final String? statusLabel;

  /// The text of the Retry button; null reads the built-in text. Must not be
  /// empty.
  final String? retryLabel;

  /// The name of the discard button; null reads the built-in name. Must not
  /// be empty.
  final String? discardLabel;

  /// The words announced when the status turns failed; null reads the
  /// built-in text. Must not be empty.
  final String? failedAnnouncement;

  /// Called when Retry is pressed; null shows no Retry button.
  final VoidCallback? onRetryPressed;

  /// Called when the discard button is pressed; null shows no discard button.
  final VoidCallback? onDiscardPressed;

  /// The status's own colors over the theme's, field by field.
  final StratumChatStatusCustomStyle? customStyle;

  @override
  State<StratumChatStatus> createState() => _StratumChatStatusState();
}

class _StratumChatStatusState extends State<StratumChatStatus> {
  @override
  void didUpdateWidget(StratumChatStatus oldWidget) {
    super.didUpdateWidget(oldWidget);
    final turnedFailed =
        widget.status == StratumChatSendStatus.failed &&
        oldWidget.status != StratumChatSendStatus.failed;
    if (turnedFailed && !ChatViewScope.isIn(context)) _announceFailure();
  }

  void _announceFailure() {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        _failureText(builtInLabelsOf(context)),
        Directionality.of(context),
        assertiveness: Assertiveness.assertive,
      ),
    );
  }

  /// The failure text: the app's own words, else "Message not sent. Retry"
  /// when an action is set, else the plain failed word, so the text never
  /// names an action the status lacks.
  String _failureText(StratumLabels labels) {
    final hasAction =
        widget.onRetryPressed != null || widget.onDiscardPressed != null;
    return widget.failedAnnouncement ??
        (hasAction ? labels.sendFailedAnnouncement : labels.failedLabel);
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final motion = conversationMotion(context, ConversationMoment.statusTick);
    return AnimatedSwitcher(
      duration: motion.duration,
      reverseDuration: motion.reverseDuration,
      switchInCurve: motion.curve,
      switchOutCurve: motion.reverseCurve,
      transitionBuilder: _fade,
      layoutBuilder: _stack,
      child: KeyedSubtree(
        key: ValueKey(widget.status),
        child: switch (widget.status) {
          StratumChatSendStatus.sending => _stateNode(
            widget.statusLabel ?? labels.sendingStatus,
            const StratumSpinnerIndeterminate(customSize: _glyphSide),
          ),
          StratumChatSendStatus.sent => _stateNode(
            widget.statusLabel ?? labels.sentStatus,
            _check(
              context,
              theme,
              PhosphorIconsRegular.check,
              _checkSize,
              _checkWidth,
            ),
          ),
          StratumChatSendStatus.read => _stateNode(
            widget.statusLabel ?? labels.readStatus,
            _check(
              context,
              theme,
              PhosphorIconsRegular.checks,
              _checksSize,
              _checksWidth,
            ),
          ),
          StratumChatSendStatus.failed => _failed(theme, labels),
        },
      ),
    );
  }

  Widget _fade(Widget child, Animation<double> animation) => FadeTransition(
    opacity: animation,
    alwaysIncludeSemantics: true,
    child: child,
  );

  /// Stacks the looks at the start edge, with the ones that leave out of the
  /// semantics tree, deaf to taps, and out of focus, so a screen reader reads
  /// one status and a fading Retry takes no press or key.
  Widget _stack(Widget? current, List<Widget> previous) => Stack(
    alignment: AlignmentDirectional.centerStart,
    children: [
      for (final leaving in previous)
        ExcludeSemantics(
          key: leaving.key,
          child: ExcludeFocus(child: IgnorePointer(child: leaving)),
        ),
      ?current,
    ],
  );

  /// [glyph] as one node a screen reader reads as [label].
  Widget _stateNode(String label, Widget glyph) => Semantics(
    container: true,
    label: label,
    excludeSemantics: true,
    child: glyph,
  );

  /// [icon] at [size] in the status's box, its glyph, [glyphWidth] wide,
  /// starting [_checkInset] in from the start edge.
  Widget _check(
    BuildContext context,
    StratumTheme theme,
    IconData icon,
    double size,
    double glyphWidth,
  ) {
    final secondary = theme.color.icon.defaults.secondary;
    final sideBearing = (size - glyphWidth) / 2;
    return SizedBox.square(
      dimension: _glyphSide,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: _checkInset - sideBearing),
          child: Icon(
            icon,
            size: size,
            color:
                widget.customStyle?.checkColor ??
                (StratumThemeApplication.isHighContrast(context)
                    ? theme.color.icon.defaults.primary
                    : secondary),
          ),
        ),
      ),
    );
  }

  Widget _failed(StratumTheme theme, StratumLabels labels) {
    final onRetry = widget.onRetryPressed;
    final onDiscard = widget.onDiscardPressed;
    if (onRetry == null && onDiscard == null) {
      return _stateNode(
        _failureText(labels),
        Icon(
          PhosphorIconsRegular.xCircle,
          size: _glyphSide,
          color:
              widget.customStyle?.failureIconColor ??
              theme.color.icon.color.negative,
        ),
      );
    }
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: _gap,
      style: WidgetStyle(
        padding: EdgeInsetsDirectional.only(start: theme.space.xs2),
      ),
      children: [
        if (onRetry != null)
          StratumButton(
            label: widget.retryLabel ?? labels.retryLabel,
            style: StratumButtonStyle.destructive,
            size: WidgetSize.small,
            onPressed: onRetry,
          ),
        if (onDiscard != null)
          StratumIconButton(
            icon: PhosphorIconsRegular.trash,
            semanticLabel: widget.discardLabel ?? labels.discardLabel,
            style: StratumButtonStyle.destructive,
            size: WidgetSize.small,
            onPressed: onDiscard,
          ),
      ],
    );
  }
}
