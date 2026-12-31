import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart'
    show shortcutCustomSize, shortcutKeyIsDown, shortcutWidestCharacter;
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_key_icon.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// One large key cap: a modifier's glyph over its word, or a character.
///
/// It stands on its depth and sinks the whole decorated cap by it, dropping
/// its shadow, while [state] is pressed, while [pressesOnKey] is true and
/// its hardware key is down, with [modifiers] as [shortcutKeyIsDown] reads
/// them and the cap not dimmed, or while its tap surface is pressed. Not
/// exported: the large shortcut widgets build it.
class LargeShortcutCap extends StratumStatefulWidget {
  const new({
    super.key,
    required this.keyboardKey,
    this.darkKeys = false,
    this.layoutWidth,
    this.layoutHeight,
    this.modifiers = const [],
    this.pressesOnKey = false,
    this.semanticLabel,
    super.state,
    this.onPressed,
    this.customStyle,
    required this.metrics,
  });

  /// The modifier keys, each without a label.
  static const _shift = StratumKey.shift();
  static const _control = StratumKey.control();
  static const _option = StratumKey.option();
  static const _command = StratumKey.command();

  /// The key the cap shows and, with [pressesOnKey], follows.
  final StratumKey keyboardKey;

  /// The modifiers of the cap's group: a cap of any other key sinks only
  /// while each of them is down too.
  final List<StratumKey> modifiers;

  /// The lengths the cap draws.
  final StratumLargeShortcutMetrics metrics;

  /// True: a black cap with white text.
  final bool darkKeys;

  /// The face's width in place of the key's drawn width; null draws the
  /// drawn width. A word, or a character key of several characters, wraps in
  /// it so the face grows taller; a character cannot wrap, so the cap stays
  /// at least as wide as its widest character and the side insets.
  final double? layoutWidth;

  /// The cap's whole layout height, face and depth; null draws the theme's
  /// own height.
  final double? layoutHeight;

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
      widget.state == FullWidgetState.pressed ||
      _followedKeyDown ||
      _surfacePressed;

  /// [_keyDown], which a dimmed cap does not show.
  bool get _followedKeyDown => _keyDown && !StratumDisabledScope.of(context);

  /// The key on this platform without its label, which only changes the
  /// cap's text.
  StratumKey get _bareKey => widget.keyboardKey
      .resolvedFor(defaultTargetPlatform)
      .copyWith(label: null);

  /// Whether the key shows one character, which cannot wrap.
  bool get _isSingleGlyph => widget.keyboardKey.glyph().characters.length == 1;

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
    } else {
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
    final minWidth = _minWidth();
    final isModifier = minWidth != null;
    final label = widget.semanticLabel;
    final hasTapSurface = widget.onPressed != null;
    final face = isModifier
        ? _modifierFace(context, theme)
        : _characterFace(context);
    // The root stays a Semantics whether or not the cap has an action, so
    // dropping the action keeps the cap mounted and its box animates back up.
    return Semantics(
      container: label != null && !hasTapSurface,
      label: hasTapSurface ? null : label,
      child: ContainerLayout(
        style: _style(
          theme,
          minWidth,
          _glyphFloor(context, theme, isModifier: isModifier),
          isModifier: isModifier,
        ),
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
  Widget _modifierFace(BuildContext context, StratumTheme theme) {
    final isShift = _bareKey == LargeShortcutCap._shift;
    final wraps = widget.layoutWidth != null;
    final word = widget.keyboardKey.word(builtInLabelsOf(context));
    final wordSymbol = StratumKey.iconSymbolOf(word);
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isShift
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      gap: theme.space.xs2,
      children: [
        ShortcutKeyIcon(
          symbol: _bareKey.glyph(),
          style: _modifierGlyphStyle(context),
        ),
        if (wordSymbol != null)
          ShortcutKeyIcon(symbol: wordSymbol, style: _wordStyle(context))
        else
          Text(
            word,
            style: _wordStyle(context),
            textAlign: isShift ? TextAlign.start : TextAlign.end,
            maxLines: wraps ? null : 1,
            softWrap: wraps,
          ),
      ],
    );
  }

  /// The character centered in the cap's minimum face while hugging it, as
  /// an alignment in the style would stretch the cap to its parent.
  Widget _characterFace(BuildContext context) {
    final wraps = widget.layoutWidth != null && !_isSingleGlyph;
    final icon = widget.keyboardKey.iconSymbol();
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: icon != null
          ? ShortcutKeyIcon(symbol: icon, style: _characterStyle(context))
          : Text(
              widget.keyboardKey.glyph(),
              style: _characterStyle(context),
              textAlign: TextAlign.center,
              maxLines: wraps ? null : 1,
              softWrap: wraps,
            ),
    );
  }

  // MARK: - Key and surface

  void _listen() {
    PressedKeySource.instance.addListener(_onKeysChanged);
    _keyDown = _readKeyDown();
  }

  bool _readKeyDown() =>
      widget.pressesOnKey &&
      shortcutKeyIsDown(widget.keyboardKey, widget.modifiers);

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
  double? _minWidth() {
    final metrics = widget.metrics;
    return switch (_bareKey) {
      LargeShortcutCap._shift => metrics.shiftMinWidth,
      LargeShortcutCap._control => metrics.controlMinWidth,
      LargeShortcutCap._option => metrics.optionMinWidth,
      LargeShortcutCap._command => metrics.commandMinWidth,
      _ => null,
    };
  }

  StratumTextStyle _color(StratumTextStyle text) =>
      widget.darkKeys ? text.colorPrimaryOnColor : text.colorPrimary;

  TextStyle _modifierGlyphStyle(BuildContext context) =>
      _color(StratumTextStyle.body.s12.semiBold.mono).build(context);

  TextStyle _characterStyle(BuildContext context) => _color(
    StratumTextStyle.body.size(widget.metrics.characterSize).regular.mono,
  ).build(context);

  TextStyle _wordStyle(BuildContext context) =>
      _color(StratumTextStyle.body.s12.semiBold).build(context);

  /// The width the widest character of the cap's text needs inside its side
  /// insets, since a character cannot wrap: the modifier's glyph or word, or
  /// the character key's text. Null without a layout width.
  double? _glyphFloor(
    BuildContext context,
    StratumTheme theme, {
    required bool isModifier,
  }) {
    if (widget.layoutWidth == null) return null;
    if (isModifier) {
      final word = widget.keyboardKey.word(builtInLabelsOf(context));
      final wordSymbol = StratumKey.iconSymbolOf(word);
      return math.max(
            ShortcutKeyIcon.inkWidth(
              context,
              _bareKey.glyph(),
              _modifierGlyphStyle(context),
            ),
            wordSymbol != null
                ? ShortcutKeyIcon.inkWidth(
                    context,
                    wordSymbol,
                    _wordStyle(context),
                  )
                : shortcutWidestCharacter(context, word, _wordStyle(context)),
          ) +
          2 * theme.space.xs2;
    }
    final icon = widget.keyboardKey.iconSymbol();
    final character = icon != null
        ? ShortcutKeyIcon.inkWidth(context, icon, _characterStyle(context))
        : shortcutWidestCharacter(
            context,
            widget.keyboardKey.glyph(),
            _characterStyle(context),
          );
    return character + 2 * theme.space.lg;
  }

  /// The theme look, then [LargeShortcutCap.customStyle], then the layout
  /// size, then the depth margin on top of any custom margin and the pressed
  /// shadow, which the cap always owns: below the cap at rest, above it
  /// pressed. [glyphFloor] is the least width under a layout width.
  WidgetStyle _style(
    StratumTheme theme,
    double? minWidth,
    double? glyphFloor, {
    required bool isModifier,
  }) {
    final darkKeys = widget.darkKeys;
    final colors = theme.color;
    final keycap = colors.keycap;
    final depth = widget.metrics.depth;
    final layoutHeight = widget.layoutHeight;
    final faceHeight = layoutHeight == null
        ? widget.metrics.height
        : math.max(0.0, layoutHeight - depth);
    final level = theme.animation.veryFast;
    // A layout width replaces the drawn minimum width; the glyph, which
    // cannot wrap, floors it.
    final layoutWidth = widget.layoutWidth;
    final look = WidgetStyle(
      padding: SpaceDirectional.insetSymmetric(
        horizontal: isModifier ? theme.space.xs2 : theme.space.lg,
        vertical: theme.space.xs4,
      ),
      minWidth: layoutWidth == null ? minWidth : null,
      minHeight: layoutHeight == null ? faceHeight : null,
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
    final styled = shortcutCustomSize(
      look.merge(widget.customStyle),
      width: layoutWidth,
      widthFloor: glyphFloor,
      faceHeight: layoutHeight == null ? null : faceHeight,
    );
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
