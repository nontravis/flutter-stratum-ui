import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// One large key cap: a modifier's glyph over its word, or a character.
///
/// It stands on its depth and sinks the whole decorated cap by it, dropping
/// its shadow, while [state] is pressed, while [pressesOnKey] is true and
/// its hardware key is down, or while its tap surface is pressed. Not
/// exported: the large shortcut widgets build it.
class LargeShortcutCap extends StratumStatefulWidget {
  const new({
    super.key,
    required this.keyboardKey,
    this.darkKeys = false,
    super.state,
    this.pressesOnKey = false,
    this.onPressed,
    this.semanticLabel,
    this.customStyle,
  });

  /// The modifier keys, each without a label.
  static const _shift = StratumKey.shift();
  static const _control = StratumKey.control();
  static const _option = StratumKey.option();
  static const _command = StratumKey.command();

  /// The key the cap shows and, with [pressesOnKey], follows.
  final StratumKey keyboardKey;

  /// True: a black cap with white text.
  final bool darkKeys;

  /// True: the cap sinks while its hardware key is down. False adds no
  /// keyboard handler.
  final bool pressesOnKey;

  /// Called on a tap, Enter, or Space; null takes no focus and no tap.
  final VoidCallback? onPressed;

  /// The label of the cap's own semantics node; null forms no node, for a
  /// caller that reads several caps as one phrase.
  final String? semanticLabel;

  /// Laid over the cap's theme look; the cap adds its depth margin to any
  /// custom margin and owns its pressed shadow, so it still sinks.
  final WidgetStyle? customStyle;

  @override
  State<LargeShortcutCap> createState() => _LargeShortcutCapState();
}

class _LargeShortcutCapState extends State<LargeShortcutCap> {
  /// Whether the cap's hardware key is down, while the cap follows it.
  bool _keyDown = false;

  /// Whether the cap's tap surface reports a press.
  bool _surfacePressed = false;

  bool get _sinks =>
      widget.state == FullWidgetState.pressed || _keyDown || _surfacePressed;

  /// The key without its label, which only changes the cap's text.
  StratumKey get _bareKey => widget.keyboardKey.copyWith(label: null);

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    if (widget.pressesOnKey) _listen();
  }

  @override
  void didUpdateWidget(LargeShortcutCap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pressesOnKey != oldWidget.pressesOnKey) {
      if (widget.pressesOnKey) {
        _listen();
      } else {
        PressedKeySource.instance.removeListener(_onKeysChanged);
        _keyDown = false;
      }
    } else if (widget.keyboardKey != oldWidget.keyboardKey) {
      _keyDown = _readKeyDown();
    }
    if (widget.onPressed == null) _surfacePressed = false;
  }

  @override
  void dispose() {
    if (widget.pressesOnKey) {
      PressedKeySource.instance.removeListener(_onKeysChanged);
    }
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    // The tokens of the theme resolveTheme reads, with its space and radius
    // resolved for the window size.
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final size = widget.resolveDefaultSize(context);
    final minWidth = _minWidth(theme, size);
    final isModifier = minWidth != null;
    final label = widget.semanticLabel;
    final hasTapSurface = widget.onPressed != null;
    final face = isModifier
        ? _modifierFace(context, theme)
        : _characterFace(context, theme, size);
    // The root stays a Semantics whether or not the cap has an action, so
    // dropping the action keeps the cap mounted and its box animates back up.
    return Semantics(
      container: label != null && !hasTapSurface,
      label: hasTapSurface ? null : label,
      child: ContainerLayout(
        style: _style(theme, size, minWidth, isModifier: isModifier),
        interaction: hasTapSurface
            ? Interaction(
                onTap: widget.onPressed,
                onHighlightChanged: _onSurfacePressed,
              )
            : null,
        semantics: hasTapSurface && label != null
            ? SemanticsProperties(label: label)
            : null,
        child: label == null ? face : ExcludeSemantics(child: face),
      ),
    );
  }

  /// The glyph over the word; the shift cap aligns them to its start edge
  /// and the other modifiers to their end edge, as a keyboard prints them.
  ///
  /// Figma draws both at 500, a weight the theme's fonts do not load; 600
  /// is the weight they draw instead, so the cap asks for it.
  Widget _modifierFace(BuildContext context, StratumTheme theme) =>
      ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: _bareKey == LargeShortcutCap._shift
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        gap: theme.space.xs2,
        children: [
          Text(
            _bareKey.glyph(),
            style: _color(StratumTextStyle.body.s12.semiBold.mono)
                .build(context),
            maxLines: 1,
            softWrap: false,
          ),
          Text(
            widget.keyboardKey.word(builtInLabelsOf(context)),
            style: _color(StratumTextStyle.body.s12.semiBold).build(context),
            maxLines: 1,
            softWrap: false,
          ),
        ],
      );

  /// The character centered in the cap's minimum face while hugging it, as
  /// an alignment in the style would stretch the cap to its parent.
  Widget _characterFace(
    BuildContext context,
    StratumTheme theme,
    WidgetSize size,
  ) {
    final characterSize = theme.component.largeShortcut.characterSize(size);
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        widget.keyboardKey.glyph(),
        style: _color(StratumTextStyle.body.size(characterSize).regular.mono)
            .build(context),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }

  // MARK: - Key and surface

  void _listen() {
    _keyDown = _readKeyDown();
    PressedKeySource.instance.addListener(_onKeysChanged);
  }

  bool _readKeyDown() =>
      widget.pressesOnKey &&
      widget.keyboardKey.isDownIn(PressedKeySource.instance.value);

  /// Rebuilds only when this cap's own key flips, since the source
  /// notifies on a change to any key.
  void _onKeysChanged() {
    final down = _readKeyDown();
    if (down != _keyDown) setState(() => _keyDown = down);
  }

  void _onSurfacePressed(bool pressed) {
    if (pressed != _surfacePressed) setState(() => _surfacePressed = pressed);
  }

  // MARK: - Look

  /// The cap's drawn minimum width; null for a character cap, which hugs
  /// its character.
  double? _minWidth(StratumTheme theme, WidgetSize size) {
    final ladders = theme.component.largeShortcut;
    return switch (_bareKey) {
      LargeShortcutCap._shift => ladders.shiftMinWidth(size),
      LargeShortcutCap._control => ladders.controlMinWidth(size),
      LargeShortcutCap._option => ladders.optionMinWidth(size),
      LargeShortcutCap._command => ladders.commandMinWidth(size),
      _ => null,
    };
  }

  StratumTextStyle _color(StratumTextStyle text) =>
      widget.darkKeys ? text.colorPrimaryOnColor : text.colorPrimary;

  /// The theme look, then [LargeShortcutCap.customStyle], then the depth
  /// margin on top of any custom margin and the pressed shadow, which the cap
  /// always owns: below the cap at rest, above it pressed.
  WidgetStyle _style(
    StratumTheme theme,
    WidgetSize size,
    double? minWidth, {
    required bool isModifier,
  }) {
    final darkKeys = widget.darkKeys;
    final colors = theme.color;
    final keycap = colors.keycap;
    final depth = theme.component.largeShortcut.depth(size);
    final level = theme.animation.veryFast;
    final look = WidgetStyle(
      padding: SpaceDirectional.insetSymmetric(
        horizontal: isModifier ? theme.space.xs2 : theme.space.lg,
        vertical: theme.space.xs4,
      ),
      minWidth: minWidth,
      minHeight: theme.component.largeShortcut.height(size),
      borderRadius: BorderRadius.circular(theme.radius.md),
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: darkKeys
            ? [keycap.darkTop, keycap.darkBottom]
            : [keycap.lightTop, keycap.lightBottom],
      ),
      border: Border.all(
        color: darkKeys
            ? colors.border.defaults.onColor
            : colors.border.defaults.contrast,
        width: theme.border.sm,
      ),
      dropShadow: [
        BoxShadow(
          color: darkKeys ? keycap.darkShadow : keycap.lightShadow,
          offset: Offset(0, depth),
        ),
      ],
      animationStyle: AnimationStyle(
        duration: level.duration ?? Duration.zero,
        curve: level.curve ?? Curves.easeInOutSine,
      ),
    );
    final styled = look.merge(widget.customStyle);
    final sinks = _sinks;
    final margin = styled.margin ?? EdgeInsets.zero;
    return styled.copyWith(
      margin: margin.add(
        sinks ? EdgeInsets.only(top: depth) : EdgeInsets.only(bottom: depth),
      ),
      dropShadow: sinks ? const [] : styled.dropShadow,
    );
  }
}
