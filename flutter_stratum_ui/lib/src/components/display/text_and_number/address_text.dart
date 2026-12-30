import 'dart:async';

import 'package:flutter/rendering.dart'
    show MouseTracker, RenderProxyBox, RendererBinding;
import 'package:flutter/semantics.dart'
    show SemanticsProperties, SemanticsService;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/address_text/stratum_address_text_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_host_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hover_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/address_text_cut.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/cut_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/overflow_tooltip.dart'
    show OverflowNotice;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The share of the primary text color the prefix, "…", and the middle keep.
const double _lightOpacity = 0.6;

const int _defaultEdgeLength = 4;

const String _emptyTextMessage =
    'StratumAddressText draws no empty text; pass null in place of it.';

/// How long the word after a copy shows, and the check with it.
const Duration _noticeDuration = Duration(milliseconds: 1500);

/// Shows a long code on one line, its first and last characters strong so
/// people can check it by its ends, and copies the whole code on a press.
///
/// Also called: Wallet address, Account number, Hash.
///
/// A cut code shows whole in a tooltip on a pointer rest, a long press, and
/// keyboard focus, and joins no text selection. The same tooltip shows
/// "Copied" or "Copy failed" for 1.5 s after a press. It needs an `Overlay`
/// above, as an app's `MaterialApp` gives.
///
/// ## Use when
///
/// - People compare a code, such as a wallet address before a transfer
///
/// ## Don't use when
///
/// - The value is an amount
/// - The value is source code or a command
///
/// ## Accessibility
///
/// - Reads [name], then the whole code character by character, however little
///   of it shows, as a button with the action "Copy" and [name]; a code with
///   [copiesOnPress] false reads as plain text
/// - Is one Tab stop with its button; Enter or Space copies
/// - Announces "Copied" or "Copy failed", and focus does not move
/// - Takes the platform's least target size in the layout, so codes in close
///   rows share no target
/// - Shows and hides the copy button at once under reduced motion
class StratumAddressText extends StratumStatefulWidget {
  const new(
    this.code, {
    super.key,
    this.layout = StratumAddressTextLayout.short,
    this.fontSize = FontSize.s16,
    this.prefix,
    this.startLength = _defaultEdgeLength,
    this.endLength = _defaultEdgeLength,
    this.showCopyButton = false,
    this.copiesOnPress = true,
    this.name,
    this.copyLabel,
    this.copiedLabel,
    this.copyFailedLabel,
    super.themeMode,
    this.onCopied,
    this.onCopyFailed,
    this.customStyle,
  }) : assert(code != '', 'StratumAddressText needs a code; it is empty.'),
       assert(prefix != '', _emptyTextMessage),
       assert(name != '', _emptyTextMessage),
       assert(copyLabel != '', _emptyTextMessage),
       assert(copiedLabel != '', _emptyTextMessage),
       assert(copyFailedLabel != '', _emptyTextMessage),
       assert(
         fontSize == FontSize.s10 ||
             fontSize == FontSize.s12 ||
             fontSize == FontSize.s14 ||
             fontSize == FontSize.s16,
         'StratumAddressText draws the sizes s10, s12, s14, and s16 only.',
       ),
       assert(startLength >= 0, 'startLength must be 0 or more.'),
       assert(endLength >= 1, 'endLength must be 1 or more.');

  /// The whole code, which a copy takes as given.
  final String code;

  final StratumAddressTextLayout layout;

  /// One of `s10`, `s12`, `s14`, and `s16`.
  final FontSize fontSize;

  /// The part drawn light in front, such as "0x"; not drawn when [code] does
  /// not start with it.
  final String? prefix;

  /// How many characters after [prefix] are strong; 0 draws no strong start.
  final int startLength;

  /// How many characters at the end are strong and never cut, 1 at least.
  final int endLength;

  /// Whether a button that copies stands after the code.
  ///
  /// While a mouse is connected it keeps its place and shows on hover, on
  /// keyboard focus, and after a copy. With no mouse it takes no place, unless
  /// [copiesOnPress] is false: then it always shows.
  final bool showCopyButton;

  /// Whether a press on the code copies it. False leaves the copy to the
  /// button; with no button either, the code takes no press and no focus.
  final bool copiesOnPress;

  /// What the code is, such as "Wallet address", read before it and named by
  /// the copy action.
  final String? name;

  /// What a screen reader reads as the action, [name] included; null reads the
  /// built-in "Copy", with [name] when given.
  final String? copyLabel;

  /// The word shown and announced after a copy; null takes the built-in one.
  final String? copiedLabel;

  /// The words shown and announced when the clipboard refuses the code; null
  /// takes the built-in ones.
  final String? copyFailedLabel;

  /// Called once the clipboard holds the code.
  final VoidCallback? onCopied;

  /// Called with what the clipboard threw when it refuses the code, as on a web
  /// page without HTTPS.
  final ValueChanged<Object>? onCopyFailed;

  /// The code's own box style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  State<StratumAddressText> createState() => _StratumAddressTextState();
}

class _StratumAddressTextState extends State<StratumAddressText> {
  @override
  Widget build(BuildContext context) => AddressTextBody(
    widget.code,
    layout: widget.layout,
    fontSize: widget.fontSize,
    prefix: widget.prefix,
    startLength: widget.startLength,
    endLength: widget.endLength,
    showCopyButton: widget.showCopyButton,
    copiesOnPress: widget.copiesOnPress,
    name: widget.name,
    copyLabel: widget.copyLabel,
    copiedLabel: widget.copiedLabel,
    copyFailedLabel: widget.copyFailedLabel,
    onCopied: widget.onCopied,
    onCopyFailed: widget.onCopyFailed,
    style: widget.resolveStyle(
      context,
      const WidgetStyle(),
      widget.customStyle,
    ),
  );
}

/// What [StratumAddressText] draws, from any size and lengths.
///
/// It holds no assert, so a test reaches a release build's outcome through it.
@internal
class AddressTextBody extends StatefulWidget {
  const new(
    this.code, {
    super.key,
    this.layout = StratumAddressTextLayout.short,
    this.fontSize = FontSize.s16,
    this.prefix,
    this.startLength = _defaultEdgeLength,
    this.endLength = _defaultEdgeLength,
    this.showCopyButton = false,
    this.copiesOnPress = true,
    this.name,
    this.copyLabel,
    this.copiedLabel,
    this.copyFailedLabel,
    this.isForcedHovered = false,
    this.isForcedCopied = false,
    this.style = const WidgetStyle(),
    this.onCopied,
    this.onCopyFailed,
  });

  final String code;
  final StratumAddressTextLayout layout;
  final FontSize fontSize;
  final String? prefix;
  final int startLength;
  final int endLength;
  final bool showCopyButton;
  final bool copiesOnPress;
  final String? name;
  final String? copyLabel;
  final String? copiedLabel;
  final String? copyFailedLabel;

  /// Draws the look under a mouse, for a picture of it with no pointer there.
  final bool isForcedHovered;

  /// Draws the check of a finished copy, for a picture of it with no press.
  final bool isForcedCopied;

  final VoidCallback? onCopied;
  final ValueChanged<Object>? onCopyFailed;
  final WidgetStyle style;

  @override
  State<AddressTextBody> createState() => _AddressTextBodyState();
}

class _AddressTextBodyState extends State<AddressTextBody> {
  final MouseTracker _mouseTracker = RendererBinding.instance.mouseTracker;

  /// The node of the press surface, or of the button that copies alone.
  final FocusNode _focusNode = FocusNode(debugLabel: 'StratumAddressText');

  /// Kept while its inputs hold, since a new one lays the text out again.
  AddressTextCut? _cut;

  /// Counts the presses and the changes of code, so only the last press on
  /// the code shown gets an answer.
  int _lastCopy = 0;

  /// The word that shows now; null at rest.
  OverflowNotice? _notice;

  bool _isCopied = false;
  Timer? _noticeTimer;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_rebuild);
    FocusVisibility.instance.addListener(_onFocusVisibility);
    _mouseTracker.addListener(_onMouseConnection);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cut = null;
  }

  @override
  void didUpdateWidget(AddressTextBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isSameCut =
        widget.code == oldWidget.code &&
        widget.layout == oldWidget.layout &&
        widget.fontSize == oldWidget.fontSize &&
        widget.prefix == oldWidget.prefix &&
        widget.startLength == oldWidget.startLength &&
        widget.endLength == oldWidget.endLength;
    if (!isSameCut) _cut = null;
    if (widget.code != oldWidget.code) {
      _lastCopy++;
      _noticeTimer?.cancel();
      _clearNotice();
    }
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _mouseTracker.removeListener(_onMouseConnection);
    FocusVisibility.instance.removeListener(_onFocusVisibility);
    _focusNode.dispose();
    super.dispose();
  }

  /// Whether the button is the only thing that copies.
  bool get _isButtonAlone => widget.showCopyButton && !widget.copiesOnPress;

  /// With no mouse, a tap on the code copies, so the button takes no place.
  bool get _hasButtonPlace =>
      widget.showCopyButton &&
      (_mouseTracker.mouseIsConnected ||
          _isButtonAlone ||
          widget.isForcedHovered);

  bool get _hasKeyboardFocus =>
      _focusNode.hasPrimaryFocus && FocusVisibility.instance.value;

  void _rebuild() => setState(() {});

  void _onFocusVisibility() {
    if (_focusNode.hasFocus) _rebuild();
  }

  void _onMouseConnection() {
    if (widget.showCopyButton) _rebuild();
  }

  Future<void> _copy() async {
    final copy = ++_lastCopy;
    Exception? refusal;
    try {
      await Clipboard.setData(ClipboardData(text: widget.code));
    } on Exception catch (error) {
      refusal = error;
    }
    if (!mounted || copy != _lastCopy) return;
    final labels = builtInLabelsOf(context);
    if (refusal == null) {
      _show(widget.copiedLabel ?? labels.copiedLabel, isCopied: true);
      widget.onCopied?.call();
    } else {
      _show(widget.copyFailedLabel ?? labels.copyFailedLabel, isCopied: false);
      widget.onCopyFailed?.call(refusal);
    }
  }

  /// Shows and announces [text], for its whole time from now on.
  void _show(String text, {required bool isCopied}) {
    setState(() {
      _notice = OverflowNotice(text: text, serial: _lastCopy);
      _isCopied = isCopied;
    });
    _noticeTimer?.cancel();
    _noticeTimer = Timer(_noticeDuration, () => setState(_clearNotice));
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      ),
    );
  }

  void _clearNotice() {
    _notice = null;
    _isCopied = false;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.code.isEmpty) return const SizedBox.shrink();
    final code = _buildCode(context);
    if (!widget.showCopyButton) {
      return _buildBox(context, code: code, isHovered: false);
    }
    return HoverBuilder(
      builder: (context, isHovered, code) => _buildBox(
        context,
        code: code!,
        isHovered: isHovered || widget.isForcedHovered,
      ),
      child: code,
    );
  }

  Widget _buildBox(
    BuildContext context, {
    required Widget code,
    required bool isHovered,
  }) {
    final theme = context.theme;
    final style = widget.style;
    final name = widget.name;
    final labels = builtInLabelsOf(context);
    final action =
        widget.copyLabel ??
        (name == null ? labels.copyLabel : labels.copyItemLabel(name));
    final copies = widget.copiesOnPress;
    return ContainerLayout(
      style: style.borderRadius == null
          ? style.copyWith(borderRadius: BorderRadius.circular(theme.radius.xs))
          : style,
      interaction: copies
          ? Interaction(
              onTap: () => unawaited(_copy()),
              focusNode: _focusNode,
              // Figma draws hover as the button alone.
              disabledPressAnimation: true,
            )
          : null,
      semantics: copies ? SemanticsProperties(hint: action) : null,
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        gap: theme.space.xs4,
        children: [
          Flexible(child: code),
          if (_hasButtonPlace)
            _buildButton(context, action: action, isHovered: isHovered),
        ],
      ),
    );
  }

  Widget _buildCode(BuildContext context) {
    final cut = _cut ??= _cutOf(context);
    final name = widget.name;
    final spelled = widget.code.characters.join(' ');
    final code = CutText(
      // Another code takes no open bubble over.
      key: ValueKey(widget.code),
      text: widget.code,
      most: cut.most,
      spanOf: cut.spanOf,
      tooltipText: cut.wholeText,
      isAlwaysCut: cut.isAlwaysCut,
      // A selection would copy the marks with the code.
      isSelectableWhole: !cut.isMarked,
      isSelectableWhenCut: false,
      textDirection: TextDirection.ltr,
      semanticsLabel: name == null ? spelled : '$name, $spelled',
      notice: _notice,
    );
    if (widget.copiesOnPress) {
      // Selectable text would show the text cursor over the press surface.
      return DefaultSelectionStyle.merge(
        mouseCursor: MouseCursor.defer,
        child: code,
      );
    }
    return TooltipHostFocus(
      hasKeyboardFocus: _hasKeyboardFocus ? true : null,
      child: code,
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required String action,
    required bool isHovered,
  }) {
    final isShown =
        !_mouseTracker.mouseIsConnected ||
        isHovered ||
        _hasKeyboardFocus ||
        _notice != null;
    final fade = context.theme.animation.fast;
    final button = StratumIconButton(
      icon: _isCopied || widget.isForcedCopied
          ? PhosphorIconsLight.check
          : PhosphorIconsLight.copy,
      // As the bubble with the word fades.
      iconFade: AnimationStyle(
        duration: context.reducesMotion ? Duration.zero : overlayFadeInDuration,
        reverseDuration: context.reducesMotion
            ? Duration.zero
            : overlayFadeOutDuration,
        curve: Curves.easeInOutSine,
      ),
      semanticLabel: action,
      tooltip: '',
      style: StratumButtonStyle.ghost,
      size: WidgetSize.tiny,
      tapTargetSize: _isButtonAlone
          ? TapTargetSize.platform
          : TapTargetSize.shrinkWrap,
      focusNode: _isButtonAlone ? _focusNode : null,
      onPressed: _isButtonAlone ? () => unawaited(_copy()) : null,
    );
    return _NoBaseline(
      child: AnimatedOpacity(
        opacity: isShown ? 1 : 0,
        duration: context.reducesMotion ? Duration.zero : fade.duration!,
        curve: fade.curve!,
        alwaysIncludeSemantics: true,
        child: _isButtonAlone
            ? button
            // A picture of the button: the surface around it takes the press.
            : IgnorePointer(child: ExcludeSemantics(child: button)),
      ),
    );
  }

  AddressTextCut _cutOf(BuildContext context) {
    final settled = settledAddressText(
      fontSize: widget.fontSize,
      startLength: widget.startLength,
      endLength: widget.endLength,
    );
    final recipe = StratumTextStyle.body.mono
        .copyWith(fontSize: settled.fontSize)
        .colorPrimary;
    final weight = MediaQuery.boldTextOf(context) ? FontWeight.bold : null;
    final light = recipe.regular.build(context).copyWith(fontWeight: weight);
    final color = light.color;
    return AddressTextCut(
      code: widget.code,
      layout: widget.layout,
      prefix: widget.prefix,
      startLength: settled.startLength,
      endLength: settled.endLength,
      strongStyle: recipe.semiBold.build(context).copyWith(fontWeight: weight),
      lightStyle: light.copyWith(
        color: color?.withValues(alpha: color.a * _lightOpacity),
      ),
    );
  }
}

/// Hides the baseline of [child], an icon's, so a line of text the code stands
/// in aligns to the code.
class _NoBaseline extends SingleChildRenderObjectWidget {
  const new({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNoBaseline();
}

class _RenderNoBaseline extends RenderProxyBox {
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => null;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;
}
