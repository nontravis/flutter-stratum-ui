import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart'
    show resolveScrollBehavior;
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_upload.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_message_input/stratum_chat_message_input_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_area/stratum_text_area_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_size_change.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_tools.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area_editor.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of an attachment chip Figma draws.
const double _chipSide = 100;

/// The least height of the field, which Figma draws as the 40 px text editor.
const double _fieldMinHeight = 40;

/// The width of the field's caret, which Figma does not draw: the 2 px a text
/// field takes by default.
const double _caretWidth = 2;

/// How many lines the field grows to before its text scrolls inside.
const int _maxLines = 5;

/// How many lines of its name a chip with no picture shows.
const int _chipNameLines = 3;

/// The tab stops of the composer, from first to last.
const double _aboveOrder = 0;
const double _fieldOrder = 1;
const double _toolsOrder = 2;
const double _chipsOrder = 3;

/// The composer of a chat thread: a text field that grows with its text, the
/// tools row under it, and the attachment chips under that, all in one box.
///
/// Also called: Chat input, Message composer.
///
/// It takes the width its parent gives and sends nothing itself: [onSend]
/// gets the typed text, and the app puts the message in the thread. The field
/// grows from one line to five, then scrolls inside, and the box takes the
/// text area's border, hover, focus, and disabled looks. The composer clears
/// the field after [onSend] and keeps focus in it. Send runs when the field
/// holds text that is not blank, or [uploads] holds a finished one, and no
/// upload is still on its way. [errorText] draws the error look with its text
/// under the box. The [above] slot sits over the box, where a reply bar goes.
///
/// ## Use when
///
/// - A chat thread lets the user write text and attach files or images
///
/// ## Don't use when
///
/// - The thread is read-only; leave it out or pass [disabled]
/// - The user needs formatted text; use a rich text editor instead
///
/// ## Accessibility
///
/// - Reads the field as a multiline text field named "Message" and the
///   [thread]; [fieldLabel] replaces the name, [placeholder] the hint
/// - Reads each chip as an image named by its file, with Loading after the
///   name while it uploads, and its remove button as "Remove" and the file
/// - Tab moves from the field to the tools, then to the chips; on a hardware
///   keyboard Enter sends, Shift+Enter adds a line, and Esc calls
///   [onCancelled]; a touch keyboard's Enter adds a line
/// - Keeps focus in the field after a send
/// - Announces [errorText] when it appears and draws a glyph with it
/// - Grows the field at once while motion is reduced
/// - Draws no remove button without [onUploadRemoved], and no tool without its
///   callback
class StratumChatMessageInput extends StratumStatefulWidget {
  const new({
    super.key,
    this.controller,
    this.focusNode,
    required this.thread,
    this.uploads = const [],
    this.above,
    this.placeholder,
    this.fieldLabel,
    this.errorText,
    this.attachFileLabel,
    this.takePhotoLabel,
    this.addMediaLabel,
    this.addEmojiLabel,
    this.sendLabel,
    this.stopLabel,
    this.removeUploadLabel,
    this.uploadingLabel,
    this.streaming = false,
    super.disabled,
    this.onSend,
    this.onStopPressed,
    this.onCancelled,
    this.onUploadRemoved,
    this.onAttachFilePressed,
    this.onTakePhotoPressed,
    this.onAddMediaPressed,
    this.onAddEmojiPressed,
    this.customStyle,
  }) : assert(
         placeholder != '',
         'StratumChatMessageInput.placeholder must not be empty.',
       ),
       assert(
         fieldLabel != '',
         'StratumChatMessageInput.fieldLabel must not be empty.',
       ),
       assert(
         errorText != '',
         'StratumChatMessageInput.errorText must not be empty; pass null for '
         'no error.',
       ),
       assert(
         attachFileLabel != '' &&
             takePhotoLabel != '' &&
             addMediaLabel != '' &&
             addEmojiLabel != '' &&
             sendLabel != '' &&
             stopLabel != '',
         'StratumChatMessageInput tool labels must not be empty.',
       );

  /// The text the field holds; null makes the composer keep its own.
  final TextEditingController? controller;

  /// The field's focus; null makes the composer keep its own. The same node
  /// holds focus across a send.
  final FocusNode? focusNode;

  /// The name of the thread the message goes to, which names the field for a
  /// screen reader as "Message" and this name.
  final String thread;

  /// The files attached to the message that is not sent yet, one chip each.
  final List<StratumChatUpload> uploads;

  /// A widget over the field, such as a reply bar; null draws none.
  final Widget? above;

  /// The hint shown while the field is empty; null reads the built-in "Send a
  /// message…". Must not be empty.
  final String? placeholder;

  /// The name of the field for a screen reader; null reads "Message" and the
  /// [thread]. Must not be empty.
  final String? fieldLabel;

  /// The error text shown under the field; non-null draws the error look.
  /// Must not be empty.
  final String? errorText;

  /// The names of the tools row controls; null reads the built-in names. Must
  /// not be empty.
  final String? attachFileLabel;
  final String? takePhotoLabel;
  final String? addMediaLabel;
  final String? addEmojiLabel;
  final String? sendLabel;
  final String? stopLabel;

  /// The name of a chip's remove button, given the file name; null reads
  /// "Remove" and the name.
  final String Function(String name)? removeUploadLabel;

  /// The name of a chip while its file uploads, given the file name; null
  /// reads the name, then "Loading".
  final String Function(String name)? uploadingLabel;

  /// Whether a response streams; true with [onStopPressed] set swaps send for
  /// stop, and Enter sends nothing.
  final bool streaming;

  /// Called with the text as typed when the user sends by the send button or
  /// by Enter; never while the text is blank with no finished chip, while an
  /// upload is on its way, or while streaming with [onStopPressed] set. Null
  /// leaves send disabled.
  final ValueChanged<String>? onSend;

  /// Called when stop is pressed while [streaming]; null keeps send.
  final VoidCallback? onStopPressed;

  /// Called on Esc in the field; null leaves Esc to the field.
  final VoidCallback? onCancelled;

  /// Called with the upload whose remove button is pressed; null draws no
  /// remove button.
  final ValueChanged<StratumChatUpload>? onUploadRemoved;

  /// Called when the file tool is pressed; null hides the tool.
  final VoidCallback? onAttachFilePressed;

  /// Called when the camera tool is pressed; null hides the tool.
  final VoidCallback? onTakePhotoPressed;

  /// Called when the media tool is pressed; null hides the tool.
  final VoidCallback? onAddMediaPressed;

  /// Called when the emoji tool is pressed; null hides the tool.
  final VoidCallback? onAddEmojiPressed;

  /// This composer's own look over the theme's; null draws the theme's.
  final StratumChatMessageInputCustomStyle? customStyle;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  State<StratumChatMessageInput> createState() =>
      _StratumChatMessageInputState();
}

class _StratumChatMessageInputState extends State<StratumChatMessageInput> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  final GlobalKey _editorKey = GlobalKey();

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  bool get _stopping => widget.streaming && widget.onStopPressed != null;

  bool get _uploading => widget.uploads.any((upload) => upload.uploading);

  bool get _hasFinishedUpload =>
      widget.uploads.any((upload) => !upload.uploading);

  /// Whether a message can go now: text that is not blank, or a finished chip,
  /// and no upload on its way.
  bool get _canSend =>
      !_uploading && (_controller.text.trim().isNotEmpty || _hasFinishedUpload);

  @override
  void didUpdateWidget(StratumChatMessageInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final dropped = oldWidget.controller;
    if (dropped != null && widget.controller == null) {
      final own = _ownController;
      if (own == null) {
        _ownController = TextEditingController.fromValue(dropped.value);
      } else {
        own.value = dropped.value;
      }
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _abovePanel(context, theme),
          LayoutBuilder(
            builder: (context, constraints) => SizedBox(
              width: constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : StratumTextAreaMetrics.standard.width,
              child: StratumFieldFrame(
                errorText: widget.errorText,
                drawsFocusRing: false,
                usesFieldLook: false,
                builder: (context, state) =>
                    _box(context, theme, labels, state),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _send() {
    final onSend = widget.onSend;
    if (onSend == null || _stopping || !_canSend) return;
    onSend(_controller.text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  /// Enter sends on a hardware keyboard; a touch keyboard's Enter reaches the
  /// field as text input and adds a line. Shift or another modifier with Enter
  /// and Enter while the input method composes are left to the field.
  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) return _onEscape(event);
    final isEnter =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    if (!isEnter || _hasModifier || _controller.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) _send();
    return KeyEventResult.handled;
  }

  KeyEventResult _onEscape(KeyEvent event) {
    final onCancelled = widget.onCancelled;
    if (onCancelled == null || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    onCancelled();
    return KeyEventResult.handled;
  }

  bool get _hasModifier {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed;
  }

  String _fieldName(StratumLabels labels) =>
      widget.fieldLabel ?? labels.messageFieldLabel(widget.thread);

  /// The one box of the composer: editor, tools, and chips, on the frame's
  /// border, hover, focus, and disabled looks. An error keeps the outlined
  /// fill; its text shows under the box. Only focus draws the inside ring;
  /// hover changes the border color alone.
  Widget _box(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
    StratumFieldFrameState state,
  ) {
    final fill = state.isDisabled
        ? state.fill
        : theme.color.background.control.inputOutlined;
    return StratumFocusBorder(
      state: state.isFocused ? FullWidgetState.focused : FullWidgetState.normal,
      borderRadius: state.borderRadius,
      customStyle: state.ringStyle,
      child: ContainerLayout(
        style: state.boxStyle.copyWith(
          backgroundColor: fill,
          clipBehavior: Clip.hardEdge,
        ),
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(context, theme, labels),
            _tools(),
            if (widget.uploads.isNotEmpty) _chips(theme, labels),
          ],
        ),
      ),
    );
  }

  /// The [StratumChatMessageInput.above] slot. Its height moves on the
  /// theme's panel motion as the panel opens and closes, so the field under it
  /// slides with it; the gap to the field belongs to the panel, so an empty
  /// slot takes no room.
  Widget _abovePanel(BuildContext context, StratumTheme theme) {
    final motion = conversationMotion(
      context,
      ConversationMoment.panelAboveComposer,
    );
    final panel = widget.above == null
        ? const SizedBox.shrink()
        : Padding(
            padding: EdgeInsetsDirectional.only(bottom: theme.space.xs4),
            child: FocusTraversalOrder(
              order: const NumericFocusOrder(_aboveOrder),
              child: widget.above!,
            ),
          );
    return ChatSizeChange(motion: motion, child: panel);
  }

  Widget _field(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
  ) {
    final motion = conversationMotion(context, ConversationMoment.composerGrow);
    final editor = ConstrainedBox(
      key: _editorKey,
      constraints: const BoxConstraints(minHeight: _fieldMinHeight),
      child: StratumTextAreaEditor(
        controller: _controller,
        focusNode: _focusNode,
        textStyle: StratumTextStyle.paragraph.s16.colorPrimary,
        placeholder: widget.placeholder ?? labels.messagePlaceholder,
        semanticLabel: _fieldName(labels),
        minLines: 1,
        maxLines: _maxLines,
        contentAlignment: AlignmentDirectional.centerStart,
        cursorWidth: _caretWidth,
        textPadding: EdgeInsetsDirectional.fromSTEB(
          theme.space.md,
          theme.space.xs3,
          theme.space.md,
          theme.space.zero,
        ),
      ),
    );
    return FocusTraversalOrder(
      order: const NumericFocusOrder(_fieldOrder),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKeyEvent,
        child: ChatSizeChange(motion: motion, child: editor),
      ),
    );
  }

  Widget _tools() {
    return FocusTraversalOrder(
      order: const NumericFocusOrder(_toolsOrder),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _controller,
        builder: (context, value, _) => StratumChatTools(
          canSend: _canSend,
          streaming: widget.streaming,
          attachFileLabel: widget.attachFileLabel,
          takePhotoLabel: widget.takePhotoLabel,
          addMediaLabel: widget.addMediaLabel,
          addEmojiLabel: widget.addEmojiLabel,
          sendLabel: widget.sendLabel,
          stopLabel: widget.stopLabel,
          disabled: widget.disabled,
          onAttachFilePressed: widget.onAttachFilePressed,
          onTakePhotoPressed: widget.onTakePhotoPressed,
          onAddMediaPressed: widget.onAddMediaPressed,
          onAddEmojiPressed: widget.onAddEmojiPressed,
          onSendPressed: widget.onSend == null ? null : _send,
          onStopPressed: widget.onStopPressed,
          customStyle: widget.customStyle?.tools,
        ),
      ),
    );
  }

  Widget _chips(StratumTheme theme, StratumLabels labels) {
    final side = widget.customStyle?.chipSide ?? _chipSide;
    return FocusTraversalOrder(
      order: const NumericFocusOrder(_chipsOrder),
      child: RowLayout(
        scroll: const Scroll(direction: Axis.horizontal),
        gap: theme.space.xs2,
        style: WidgetStyle(
          padding: clearOfBuiltScrollbar(
            context,
            EdgeInsetsDirectional.fromSTEB(
              theme.space.sm,
              theme.space.xs2,
              theme.space.sm,
              theme.space.xs,
            ),
            resolveScrollBehavior(context),
            axis: Axis.horizontal,
          ),
        ),
        children: [
          for (final upload in widget.uploads)
            KeyedSubtree(
              key: ValueKey(upload.id),
              child: _chip(upload, side, labels),
            ),
        ],
      ),
    );
  }

  Widget _chip(StratumChatUpload upload, double side, StratumLabels labels) {
    final onRemove = widget.disabled ? null : widget.onUploadRemoved;
    return SizedBox.square(
      dimension: side,
      child: StratumImage(
        image: upload.preview,
        semanticLabel: upload.uploading
            ? (widget.uploadingLabel ??
                  (name) => '$name, ${labels.loadingLabel}')(upload.name)
            : upload.name,
        loading: upload.uploading,
        placeholder: upload.preview == null && !upload.uploading
            ? _NamePlate(upload.name)
            : null,
        removeLabel: (widget.removeUploadLabel ?? labels.removeItemLabel)(
          upload.name,
        ),
        onRemove: onRemove == null ? null : () => onRemove(upload),
      ),
    );
  }
}

/// The file name a chip with no picture shows in place of one.
class _NamePlate extends StatelessWidget {
  const new(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.space.xs2),
        child: Text(
          name,
          maxLines: _chipNameLines,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: StratumTextStyle.body.s12.colorSecondary.build(context),
        ),
      ),
    );
  }
}
