import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderEditable, RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_key_icon.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// One key cap: the look every shortcut widget draws for one key.
///
/// A [StratumShortcutStyle.button] cap stands on its depth and sinks the
/// whole decorated cap by it while pressed: while [state] is pressed, while
/// [pressesOnKey] is true and its hardware key is down, with [modifiers] as
/// [shortcutKeyIsDown] reads them and the cap not dimmed, or while its tap
/// surface is pressed. A [StratumShortcutStyle.subtle] cap never sinks.
/// Not exported: the shortcut widgets build it.
class ShortcutCap extends StratumStatefulWidget {
  const new({
    super.key,
    required this.keyboardKey,
    this.layoutWidth,
    this.layoutHeight,
    this.onColor = false,
    this.modifiers = const [],
    this.pressesOnKey = false,
    this.semanticLabel,
    this.style = StratumShortcutStyle.button,
    super.size,
    super.state,
    this.onPressed,
    this.customStyle,
    required this.metrics,
  });

  /// The key the cap shows and, with [pressesOnKey], follows.
  final StratumKey keyboardKey;

  /// The modifiers of the cap's group: a cap of any other key sinks only
  /// while each of them is down too.
  final List<StratumKey> modifiers;

  final StratumShortcutStyle style;

  /// The lengths the cap draws; the widget that builds it picks the step of
  /// [size] unless the caller passes its own.
  final StratumShortcutMetrics metrics;

  /// The face's width, its text centered; null hugs the text. A key of
  /// several characters wraps its text in it, so the face grows taller; a
  /// character cannot wrap, so the cap stays at least as wide as its widest
  /// character and the side insets.
  final double? layoutWidth;

  /// The cap's whole layout height, face and depth; null draws the step's
  /// own height. The face takes what the depth of [size] leaves.
  final double? layoutHeight;

  /// True: the cap takes the look drawn for a dark or brand surface.
  final bool onColor;

  /// True: a raised cap sinks while its hardware key is down; a subtle cap
  /// ignores it.
  final bool pressesOnKey;

  /// Called on a tap, Enter, or Space; null takes no focus and no tap.
  final VoidCallback? onPressed;

  /// The label of the cap's own semantics node; null forms no node, for a
  /// caller that reads several caps as one phrase.
  final String? semanticLabel;

  /// Laid over the cap's theme look; a raised cap adds its depth margin to
  /// any custom margin and owns its pressed shadow, so it still sinks.
  final WidgetStyle? customStyle;

  /// Whether the cap follows its hardware key: only a raised cap sinks, so
  /// a subtle one adds no keyboard handler.
  bool get _followsKey => pressesOnKey && style == StratumShortcutStyle.button;

  /// Whether the key shows one glyph, which cannot wrap.
  bool get _isSingleGlyph => keyboardKey.glyph().characters.length == 1;

  /// Whether the text wraps in [layoutWidth]: a key of several characters.
  bool get _wraps => layoutWidth != null && !_isSingleGlyph;

  @override
  State<ShortcutCap> createState() => _ShortcutCapState();
}

class _ShortcutCapState extends State<ShortcutCap> {
  /// The line height of the glyph as a multiple of its size: one line as
  /// tall as the glyph, so the cap's face holds it without growing.
  static const double _glyphLineHeight = 1;

  /// Whether the cap's hardware key is down, while the cap follows it.
  bool _keyDown = false;

  /// Whether the cap's tap surface reports a press.
  bool _surfacePressed = false;

  bool get _sinks =>
      widget.style == StratumShortcutStyle.button &&
      (widget.state == FullWidgetState.pressed ||
          _followedKeyDown ||
          _surfacePressed);

  /// [_keyDown], which a dimmed cap does not show.
  bool get _followedKeyDown => _keyDown && !StratumDisabledScope.of(context);

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    if (widget._followsKey) _listen();
  }

  @override
  void didUpdateWidget(ShortcutCap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget._followsKey != oldWidget._followsKey) {
      if (widget._followsKey) {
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
    if (widget._followsKey) {
      PressedKeySource.instance.removeListener(_onKeysChanged);
    }
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    // The tokens and the theme data come from one lookup, with the radius
    // resolved for the window size.
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final theme = tokens.data;
    final size = widget.resolveDefaultSize(context);
    final metrics = widget.metrics;
    final onPressed = widget.onPressed;
    final label = widget.semanticLabel;
    final hasTapSurface = onPressed != null;
    final glyphSize = metrics.glyph;
    final glyphStyle = _glyphStyle(glyphSize)
        .build(context)
        .copyWith(
          height: _glyphLineHeight,
          leadingDistribution: TextLeadingDistribution.even,
        );
    final textScaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final glyphLine =
        textScaler.scale(glyphStyle.fontSize ?? glyphSize) * _glyphLineHeight;
    final icon = widget.keyboardKey.iconSymbol();
    final widthFloor = widget.layoutWidth == null
        ? null
        : icon != null
        ? ShortcutKeyIcon.inkWidth(context, icon, glyphStyle)
        : shortcutWidestCharacter(
                context,
                widget.keyboardKey.glyph(),
                glyphStyle,
              ) +
              (widget._isSingleGlyph ? 0 : 2 * metrics.inset);
    return Semantics(
      container: label != null && !hasTapSurface,
      label: hasTapSurface ? null : label,
      child: ContainerLayout(
        style: _style(theme, tokens.radius, size, glyphLine, widthFloor),
        interaction: hasTapSurface
            ? Interaction(
                onTap: onPressed,
                onHighlightChanged: _onSurfacePressed,
              )
            : null,
        semantics: hasTapSurface && label != null
            ? SemanticsProperties(label: label)
            : null,
        child: ExcludeSemantics(
          // Centers the glyph in the cap's minimum face while hugging it, as
          // an alignment in the style would stretch the cap to its parent.
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: icon != null
                ? ShortcutKeyIcon(symbol: icon, style: glyphStyle)
                : Text(
                    widget.keyboardKey.glyph(),
                    style: glyphStyle,
                    textAlign: TextAlign.center,
                    maxLines: widget._wraps ? null : 1,
                    softWrap: widget._wraps,
                  ),
          ),
        ),
      ),
    );
  }

  // MARK: - Key and surface

  void _listen() {
    PressedKeySource.instance.addListener(_onKeysChanged);
    _keyDown = _readKeyDown();
  }

  bool _readKeyDown() =>
      widget._followsKey &&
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

  /// Figma draws the glyph at 500, a weight the theme's mono font does not
  /// load; 600 is the weight it draws instead, so the cap asks for it.
  StratumTextStyle _glyphStyle(double glyphSize) {
    final text = StratumTextStyle.body.size(glyphSize).semiBold.mono;
    return widget.onColor ? text.colorPrimaryOnColor : text.colorSecondary;
  }

  /// The theme look, then [ShortcutCap.customStyle], then the layout size,
  /// then the depth margin on top of any custom margin and the pressed
  /// shadow, which the cap always owns. [glyphLine] is the glyph's laid-out
  /// line height, and [widthFloor] the width its widest character and insets
  /// need, given only under a layout width: it floors the width in place of
  /// the square.
  WidgetStyle _style(
    StratumThemeData theme,
    StratumRadiusTokens radius,
    WidgetSize size,
    double glyphLine,
    double? widthFloor,
  ) {
    final metrics = widget.metrics;
    final raised = widget.style == StratumShortcutStyle.button;
    final depth = metrics.depth;
    final layoutHeight = widget.layoutHeight;
    final faceHeight = layoutHeight == null
        ? (raised ? metrics.side : metrics.side + depth)
        : math.max(0.0, raised ? layoutHeight - depth : layoutHeight);
    // One glyph sits centered in a square as wide as the cap's whole box, as
    // Figma draws it, also when the text scale grows the box; more glyphs
    // hug their text inside the side insets and never get narrower than the
    // box is tall.
    final isSingle = widget._isSingleGlyph;
    final boxHeight = math.max(faceHeight, glyphLine) + (raised ? depth : 0);
    final layoutWidth = widget.layoutWidth;
    final look = _look(theme, raised, depth).merge(
      WidgetStyle(
        padding: isSingle
            ? null
            : SpaceDirectional.insetSymmetric(horizontal: metrics.inset),
        minHeight: layoutHeight == null ? faceHeight : null,
        minWidth: layoutWidth == null ? boxHeight : null,
        borderRadius: BorderRadius.circular(_radiusOf(radius, size)),
        animationStyle: _motion(theme.animation.veryFast),
      ),
    );
    final styled = shortcutCustomSize(
      look.merge(widget.customStyle),
      width: layoutWidth,
      widthFloor: widthFloor,
      faceHeight: layoutHeight == null ? null : faceHeight,
    );
    final sinks = _sinks;
    final margin = styled.margin ?? EdgeInsets.zero;
    return styled.copyWith(
      margin: !raised
          ? margin
          : margin.add(
              sinks
                  ? EdgeInsets.only(top: depth)
                  : EdgeInsets.only(bottom: depth),
            ),
      dropShadow: sinks ? const [] : styled.dropShadow,
    );
  }

  /// The theme's `radius.xs` up to the medium step, `radius.sm` from large up.
  static double _radiusOf(StratumRadiusTokens radius, WidgetSize size) =>
      switch (size) {
        WidgetSize.extraTiny => radius.xs,
        WidgetSize.tiny => radius.xs,
        WidgetSize.small => radius.xs,
        WidgetSize.medium => radius.xs,
        WidgetSize.large => radius.sm,
        WidgetSize.huge => radius.sm,
        WidgetSize.extraHuge => radius.sm,
      };

  /// The fill, border, and shadow of the cap's style and surface.
  WidgetStyle _look(StratumThemeData theme, bool raised, double depth) {
    final colors = theme.color;
    final borderWidth = theme.border.sm;
    if (widget.onColor) {
      return WidgetStyle(
        backgroundColor: theme.transparent.white.p12,
        border: Border.all(
          color: raised
              ? colors.border.defaults.onColor
              : colors.border.control.shadedOnColor,
          width: borderWidth,
        ),
        dropShadow: raised
            ? _shadow(colors.transparent.p10Inverse, depth)
            : null,
      );
    }
    if (!raised) {
      return WidgetStyle(
        backgroundColor: colors.button.shaded.normal,
        border: Border.all(
          color: colors.border.control.shaded,
          width: borderWidth,
        ),
      );
    }
    return WidgetStyle(
      backgroundColor: colors.transparent.p6Inverse,
      border: Border.all(
        color: colors.border.defaults.normal,
        width: borderWidth,
      ),
      dropShadow: _shadow(colors.transparent.p10Inverse, depth),
    );
  }

  /// The raised cap's hard shadow, filling its depth below the face.
  static List<BoxShadow> _shadow(Color color, double depth) => [
    BoxShadow(color: color, offset: Offset(0, depth)),
  ];

  /// The theme's level with the package's default curve when it names none.
  static AnimationStyle _motion(AnimationStyle level) => AnimationStyle(
    duration: level.duration ?? Duration.zero,
    curve: level.curve ?? Curves.easeInOutSine,
  );
}

/// Whether the cap of [key] is down among the keys held now: a modifier on
/// its key alone, any other key only with each of [modifiers] down too, so
/// typing a shortcut's letter moves no cap of a modified group. A key a
/// focused text field took counts as not down, until it goes up.
///
/// Not exported: the cap widgets follow their key by it.
bool shortcutKeyIsDown(StratumKey key, List<StratumKey> modifiers) {
  final source = PressedKeySource.instance;
  final down = source.keysOutsideFields;
  return key.isHeldBy(down, source.typedOutsideFields) &&
      (key.isModifier || modifiers.every((m) => m.isDownIn(down)));
}

/// The width of the widest character of [text] in [style] under [context]'s
/// text scale and default text style: the least width a [Text] holds it in,
/// since a character cannot wrap.
///
/// Not exported: the cap widgets floor a custom width by it.
double shortcutWidestCharacter(
  BuildContext context,
  String text,
  TextStyle style,
) {
  // Bold Text draws the glyph bold, as a Text does, so the floor holds it.
  final merged = DefaultTextStyle.of(context).style
      .merge(style)
      .merge(
        MediaQuery.boldTextOf(context)
            ? const TextStyle(fontWeight: FontWeight.bold)
            : null,
      );
  final direction = Directionality.of(context);
  final scaler = MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
  var widest = 0.0;
  for (final character in text.characters) {
    final painter = TextPainter(
      text: TextSpan(text: character, style: merged),
      textDirection: direction,
      textScaler: scaler,
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  return widest;
}

/// [style] with a cap's layout size laid over it, in the base and in every
/// window override: [width] unless [style] sets its own width, its min width
/// raised to [widthFloor], and its min height raised to [faceHeight] unless
/// [style] sets its own height. A null value lays nothing on its field.
///
/// Not exported: the cap widgets lay their layout size over the instance
/// style with it, so an instance min or max bounds the custom size without
/// dropping it, and nothing narrows the cap below what its glyph needs.
WidgetStyle shortcutCustomSize(
  WidgetStyle style, {
  double? width,
  double? widthFloor,
  double? faceHeight,
}) {
  final minWidth = style.minWidth;
  final minHeight = style.minHeight;
  return style.copyWith(
    width: style.width ?? width,
    minWidth: widthFloor == null
        ? minWidth
        : math.max(minWidth ?? 0, widthFloor),
    minHeight: faceHeight == null || style.height != null
        ? minHeight
        : math.max(minHeight ?? 0, faceHeight),
    windowOverrides: style.windowOverrides?.map(
      (size, override) => MapEntry(
        size,
        shortcutCustomSize(
          override,
          width: width,
          widthFloor: widthFloor,
          faceHeight: faceHeight,
        ),
      ),
    ),
  );
}

/// [face] with its min and max height raised by [depth], in the base and in
/// every window override: the bounds of a cap's layout height, when the
/// instance style bounds only its face.
///
/// Not exported: the single cap widgets bound their custom height with it.
WidgetStyle? shortcutLayoutBounds(WidgetStyle? face, double depth) {
  if (face == null || depth == 0) return face;
  final minHeight = face.minHeight;
  final maxHeight = face.maxHeight;
  return face.copyWith(
    minHeight: minHeight == null ? null : minHeight + depth,
    maxHeight: maxHeight == null ? null : maxHeight + depth,
    windowOverrides: face.windowOverrides?.map(
      (size, override) =>
          MapEntry(size, shortcutLayoutBounds(override, depth)!),
    ),
  );
}

/// Lets a shortcut grow with the text scale exactly once.
///
/// Inline in a paragraph, which already scales each inline widget by its
/// text scale, [child] reads no text scale of its own; elsewhere it reads
/// the nearest [MediaQuery]'s. Not exported: the shortcut widgets wrap
/// their caps in it.
class ShortcutTextScale extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final hasMediaQuery = MediaQuery.maybeTextScalerOf(context) != null;
    if (!hasMediaQuery || !_isInline(context)) return child;
    return MediaQuery.withNoTextScaling(child: child);
  }

  /// Whether a paragraph lays [context] out inline before a [MediaQuery]
  /// sets its text scale: a [MediaQuery] nearer than the paragraph means
  /// the caller set the scale inside the span itself.
  static bool _isInline(BuildContext context) {
    var isInline = false;
    context.visitAncestorElements((ancestor) {
      if (ancestor.widget is MediaQuery) return false;
      final renderObject = ancestor is RenderObjectElement
          ? ancestor.renderObject
          : null;
      isInline =
          renderObject is RenderParagraph || renderObject is RenderEditable;
      return !isInline;
    });
    return isInline;
  }
}
