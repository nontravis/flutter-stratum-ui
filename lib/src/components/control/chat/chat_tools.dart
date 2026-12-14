import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_tools/stratum_chat_tools_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The scale the send and stop buttons grow from while they swap.
const double _morphScaleFrom = 0.5;

/// The control row of a chat message input: file, camera, media, and emoji
/// tools, then the send button.
///
/// Also called: Chat tools, Composer tools.
///
/// A dumb row the composer drives: it reads no field, so [canSend] comes from
/// the composer, which owns the rule for when a message can go. Each tool is
/// an icon button that shows only when its show flag is on and its callback is
/// set, so none is a dead control. The tools sit side by side at the start and
/// send sits at the end edge. Send always shows. It is disabled while
/// [canSend] is false or [onSendPressed] is null, and while [streaming] with
/// [onStopPressed] set it becomes the stop button over the theme's send and
/// stop morph, at once while motion is reduced.
///
/// The row draws its own inset, 8 px at the start and 4 px at the end.
///
/// ## Use when
///
/// - Building the control row of a chat message input
///
/// ## Don't use when
///
/// - Placing a chat input in a product screen; use the chat message input
///   instead
///
/// ## Accessibility
///
/// - Each control is icon-only, so it reads its label as the name of a button:
///   [attachFileLabel], [takePhotoLabel], [addMediaLabel], [addEmojiLabel],
///   [sendLabel], and [stopLabel], else the built-in words in English or Thai
/// - Tab moves across file, camera, media, emoji, and send; Enter or Space
///   presses the focused one
/// - Each control grows to the platform's tap target minimum: 48 by 48 on
///   Android, 44 by 44 on iOS, 24 by 24 on desktop and web
/// - A disabled row fades to half, draws the tools in the primary icon color,
///   reads each control as a disabled button, and runs no callback
/// - Under high contrast every icon draws at full primary strength; a
///   [customStyle] color replaces an icon color for a contrast exception
class StratumChatTools extends StratumStatelessWidget {
  const new({
    super.key,
    this.showFile = true,
    this.showCamera = true,
    this.showMedia = true,
    this.showEmoji = true,
    this.canSend = false,
    this.streaming = false,
    this.attachFileLabel,
    this.takePhotoLabel,
    this.addMediaLabel,
    this.addEmojiLabel,
    this.sendLabel,
    this.stopLabel,
    super.disabled,
    this.onAttachFilePressed,
    this.onTakePhotoPressed,
    this.onAddMediaPressed,
    this.onAddEmojiPressed,
    this.onSendPressed,
    this.onStopPressed,
    this.customStyle,
  }) : assert(
         attachFileLabel != '',
         'StratumChatTools.attachFileLabel must not be empty.',
       ),
       assert(
         takePhotoLabel != '',
         'StratumChatTools.takePhotoLabel must not be empty.',
       ),
       assert(
         addMediaLabel != '',
         'StratumChatTools.addMediaLabel must not be empty.',
       ),
       assert(
         addEmojiLabel != '',
         'StratumChatTools.addEmojiLabel must not be empty.',
       ),
       assert(sendLabel != '', 'StratumChatTools.sendLabel must not be empty.'),
       assert(stopLabel != '', 'StratumChatTools.stopLabel must not be empty.');

  /// Whether the file tool shows, given [onAttachFilePressed] is set.
  final bool showFile;

  /// Whether the camera tool shows, given [onTakePhotoPressed] is set.
  final bool showCamera;

  /// Whether the media tool shows, given [onAddMediaPressed] is set.
  final bool showMedia;

  /// Whether the emoji tool shows, given [onAddEmojiPressed] is set.
  final bool showEmoji;

  /// Whether a message can go now; the composer decides. False disables send.
  final bool canSend;

  /// Whether a response streams; true swaps send for stop.
  final bool streaming;

  /// The name of the file tool; null reads the built-in name. Must not be
  /// empty.
  final String? attachFileLabel;

  /// The name of the camera tool; null reads the built-in name. Must not be
  /// empty.
  final String? takePhotoLabel;

  /// The name of the media tool; null reads the built-in name. Must not be
  /// empty.
  final String? addMediaLabel;

  /// The name of the emoji tool; null reads the built-in name. Must not be
  /// empty.
  final String? addEmojiLabel;

  /// The name of the send button; null reads the built-in name. Must not be
  /// empty.
  final String? sendLabel;

  /// The name of the stop button; null reads the built-in name. Must not be
  /// empty.
  final String? stopLabel;

  /// Called when the file tool is pressed; null hides the tool.
  final VoidCallback? onAttachFilePressed;

  /// Called when the camera tool is pressed; null hides the tool.
  final VoidCallback? onTakePhotoPressed;

  /// Called when the media tool is pressed; null hides the tool.
  final VoidCallback? onAddMediaPressed;

  /// Called when the emoji tool is pressed; null hides the tool.
  final VoidCallback? onAddEmojiPressed;

  /// Called when send is pressed; null leaves send disabled.
  final VoidCallback? onSendPressed;

  /// Called when stop is pressed; null keeps the send button while streaming.
  final VoidCallback? onStopPressed;

  /// The row's own icon colors over the theme's, field by field.
  final StratumChatToolsCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final send = _sendOrStop(context, theme, labels);
    return LayoutBuilder(
      builder: (context, constraints) {
        final tools = _tools(context, theme, labels);
        final bounded = constraints.hasBoundedWidth;
        return RowLayout(
          mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: theme.space.xs4,
          style: WidgetStyle(
            padding: EdgeInsetsDirectional.only(
              start: theme.space.xs2,
              end: theme.space.xs4,
            ),
          ),
          children: [
            if (bounded) Expanded(child: tools) else tools,
            send,
          ],
        );
      },
    );
  }

  /// The tools that show, side by side, filling the width the send button
  /// leaves.
  Widget _tools(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
  ) {
    final color = _toolColor(context, theme);
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showFile && onAttachFilePressed != null)
          _tool(
            PhosphorIconsRegular.paperclip,
            attachFileLabel ?? labels.attachFileLabel,
            color,
            onAttachFilePressed,
          ),
        if (showCamera && onTakePhotoPressed != null)
          _tool(
            PhosphorIconsRegular.camera,
            takePhotoLabel ?? labels.takePhotoLabel,
            color,
            onTakePhotoPressed,
          ),
        if (showMedia && onAddMediaPressed != null)
          _tool(
            PhosphorIconsRegular.imageSquare,
            addMediaLabel ?? labels.addMediaLabel,
            color,
            onAddMediaPressed,
          ),
        if (showEmoji && onAddEmojiPressed != null)
          _tool(
            PhosphorIconsRegular.smiley,
            addEmojiLabel ?? labels.addEmojiLabel,
            color,
            onAddEmojiPressed,
          ),
      ],
    );
  }

  Color _toolColor(BuildContext context, StratumTheme theme) {
    final own = customStyle?.toolColor;
    if (own != null) return own;
    final icons = theme.color.icon.defaults;
    if (StratumThemeApplication.isHighContrast(context)) return icons.primary;
    return disabled ? icons.primary : icons.secondary;
  }

  /// The send glyph color: the brand icon color while a message can go, the
  /// tertiary one while it cannot, and the primary one under high contrast.
  Color _sendColor(
    BuildContext context,
    StratumTheme theme, {
    required bool ready,
  }) {
    final own = customStyle?.sendColor;
    if (own != null) return own;
    final icons = theme.color.icon;
    if (StratumThemeApplication.isHighContrast(context)) {
      return icons.defaults.primary;
    }
    return ready ? icons.color.brand : icons.defaults.tertiary;
  }

  /// Stands in for a missing send callback: the button is disabled then, so it
  /// never runs, and a button node still needs a callback to read as a button.
  static void _inert() {}

  /// One icon button of the tools; a disabled row refuses its input.
  Widget _tool(
    IconData icon,
    String label,
    Color color,
    VoidCallback? onPressed,
  ) => StratumIconButton(
    icon: icon,
    semanticLabel: label,
    style: StratumButtonStyle.ghost,
    size: WidgetSize.medium,
    customStyle: StratumIconButtonCustomStyle(foreground: color),
    onPressed: onPressed,
  );

  Widget _sendOrStop(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
  ) {
    final motion = conversationMotion(
      context,
      ConversationMoment.sendStopMorph,
    );
    final stopping = streaming && onStopPressed != null;
    final callback = stopping ? onStopPressed : onSendPressed;
    final ready = stopping || (canSend && callback != null);
    final color = _sendColor(context, theme, ready: ready);
    return _SendSlot(
      streaming: stopping,
      motion: motion,
      child: StratumIconButton(
        key: ValueKey(stopping),
        icon: stopping
            ? PhosphorIconsRegular.stop
            : PhosphorIconsFill.paperPlaneRight,
        semanticLabel: stopping
            ? stopLabel ?? labels.stopLabel
            : sendLabel ?? labels.sendLabel,
        style: StratumButtonStyle.ghost,
        size: WidgetSize.large,
        customStyle: StratumIconButtonCustomStyle(foreground: color),
        disabled: !ready,
        onPressed: callback ?? _inert,
      ),
    );
  }
}

/// The place of the send and stop button: swaps the two over [motion] and
/// hands focus from the one that leaves to the one that arrives when it can
/// take focus; when the arrival is disabled the composer owns focus.
class _SendSlot extends StatefulWidget {
  const new({
    required this.streaming,
    required this.motion,
    required this.child,
  });

  final bool streaming;
  final ConversationMotion motion;

  /// The button for the current [streaming] value, keyed by it.
  final Widget child;

  @override
  State<_SendSlot> createState() => _SendSlotState();
}

class _SendSlotState extends State<_SendSlot> {
  final FocusNode _slot = FocusNode(
    debugLabel: 'StratumChatTools send slot',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void didUpdateWidget(_SendSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final swapped = oldWidget.streaming != widget.streaming;
    if (swapped && _slot.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _slot.traversalDescendants.firstOrNull?.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _slot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = widget.motion;
    return Focus(
      focusNode: _slot,
      child: AnimatedSwitcher(
        duration: motion.duration,
        reverseDuration: motion.reverseDuration,
        switchInCurve: motion.curve,
        switchOutCurve: motion.reverseCurve,
        transitionBuilder: _morph,
        layoutBuilder: _stack,
        child: widget.child,
      ),
    );
  }

  Widget _morph(Widget child, Animation<double> animation) => ScaleTransition(
    scale: Tween<double>(begin: _morphScaleFrom, end: 1).animate(animation),
    child: FadeTransition(
      opacity: animation,
      alwaysIncludeSemantics: true,
      child: child,
    ),
  );

  /// Stacks the buttons at one place, with the ones that leave out of the
  /// semantics tree, deaf to taps, and out of focus, so a screen reader reads
  /// one button and a fading one takes no press or key.
  Widget _stack(Widget? current, List<Widget> previous) => Stack(
    alignment: Alignment.center,
    children: [
      for (final leaving in previous)
        ExcludeSemantics(
          key: leaving.key,
          child: ExcludeFocus(child: IgnorePointer(child: leaving)),
        ),
      ?current,
    ],
  );
}
