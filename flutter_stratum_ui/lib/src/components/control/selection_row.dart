/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_disabled_opacity.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The inset of a tile's badge from its top and end edges.
const double selectionTileBadgeInset = 6;

/// The side of a tile's badge, the medium control Figma draws there.
const double selectionTileBadgeSide = 16;

/// The height of one line of the 14 px label at the normal text scale.
const double _selectionTileLabelLine = 24;

/// The side of a card's or tile's icon.
const double _selectionIconSide = 24;

/// The smallest side a tile with no icon draws square: the badge row above and
/// below the label, with one label line between them. A smaller side makes the
/// tile grow taller than it is wide. A tile with an icon needs more, which
/// depends on the theme's spacing.
const double selectionTileMinSide =
    2 * (selectionTileBadgeInset + selectionTileBadgeSide) +
    _selectionTileLabelLine;

/// The style and size a group hands every row that leaves its own unset.
///
/// Internal: no barrel exports this file, so it changes with no deprecation.
class SelectionRowDefaults extends InheritedWidget {
  const new({super.key, required super.child, this.style, this.size});

  /// The look of a row that sets none; null leaves each row at the outline
  /// look.
  final StratumFieldStyle? style;

  /// The size of a row that sets none; null leaves each row at the theme's
  /// default size.
  final WidgetSize? size;

  /// The defaults above [context], or null with none; [context] rebuilds when
  /// they change.
  static SelectionRowDefaults? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SelectionRowDefaults>();

  @override
  bool updateShouldNotify(SelectionRowDefaults oldWidget) =>
      style != oldWidget.style || size != oldWidget.size;
}

/// Tells the bare control inside a [SelectionRow] that the row owns the tap
/// surface, and hands it the row's pointer state to draw and its focus node.
///
/// A control that finds none above it builds its own tap surface.
///
/// Internal: no barrel exports this file.
class SelectionRowScope extends InheritedWidget {
  const new({
    super.key,
    required this.hovered,
    required this.pressed,
    required this.focusNode,
    required super.child,
  });

  /// Whether a pointer rests on the row.
  final bool hovered;

  /// Whether the row is pressed.
  final bool pressed;

  /// The focus node of the row's tap surface, which a control that joins a
  /// focus group, such as a radio, registers in place of a node of its own.
  final FocusNode focusNode;

  /// The scope above [context], or null outside a row; [context] rebuilds
  /// when the pointer state changes.
  static SelectionRowScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SelectionRowScope>();

  @override
  bool updateShouldNotify(SelectionRowScope oldWidget) =>
      hovered != oldWidget.hovered ||
      pressed != oldWidget.pressed ||
      focusNode != oldWidget.focusNode;
}

/// When a label and the helper under it draw `space.5xs` apart, as Figma
/// draws them for some families and sizes only.
///
/// Internal: no barrel exports this file.
enum SelectionHelperGap {
  /// Never: the helper touches the label.
  none,

  /// At the large size and above.
  largeAndUp,

  /// At every size.
  always;

  /// The space at [size].
  double of(StratumTheme theme, WidgetSize size) => switch (this) {
    none => 0,
    always => theme.space.xs5,
    largeAndUp => switch (size) {
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => theme.space.xs5,
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small ||
      WidgetSize.medium => 0,
    },
  };
}

/// How a [SelectionRow] draws around its control and text.
///
/// Internal: no barrel exports this file.
enum SelectionSurface {
  /// No fill or border: the control beside the text.
  row,

  /// A filled, bordered box: an optional icon, the text, then the control at
  /// the end.
  card,

  /// A filled, bordered box: the icon over the label, and the control as a
  /// badge in the top end corner, shown only while [SelectionRow.selected].
  tile,

  /// A filled, bordered box like [tile], with the control in the flow above
  /// the icon and label, always shown, and the label muted while the control
  /// is off.
  stackedTile,
}

/// The one row layout of the labeled selection sets: a bare control, a label,
/// and optional helper and error lines, as one tap target.
///
/// The row owns the single [StratumInkWell], so a tap anywhere on it, or Space
/// or Enter on its one focus stop, calls [onTap]. The control [controlBuilder]
/// builds draws no tap surface of its own and takes its hover and press from
/// the row. The label reads once, as the name the control's semantics node
/// carries; the row's node adds the helper and error text after it.
///
/// A [SelectionSurface.row] or [SelectionSurface.card] with [showSplit] set
/// owns two tap surfaces instead, one on either side of the divider: the
/// control side calls [onTap], the content side calls [onContentPressed]; each
/// takes its own focus stop, hover and press look, and semantics node.
///
/// Internal: no barrel exports this file, so it changes with no deprecation.
class SelectionRow extends StatefulWidget {
  const new({
    super.key,
    required this.controlBuilder,
    required this.label,
    this.helperText,
    this.errorText,
    this.helperGap = SelectionHelperGap.none,
    this.showSplit = false,
    this.controlAtEnd = false,
    this.busy = false,
    this.wideMediumGap = false,
    this.surface = SelectionSurface.row,
    this.tileSide,
    this.icon,
    this.selected = false,
    this.negative = false,
    this.selectedBorder = true,
    this.surfaceMotion = StratumMotionLevel.micro,
    this.style,
    this.size,
    this.state = FullWidgetState.normal,
    this.themeMode,
    required this.onTap,
    this.onContentPressed,
  });

  /// Builds the bare control at the resolved [style] and [size]; it must read
  /// its name from the same label.
  final Widget Function(
    BuildContext context,
    StratumFieldStyle style,
    WidgetSize size,
  )
  controlBuilder;

  /// The option in words.
  final String label;

  /// The hint under the label; null shows no line.
  final String? helperText;

  /// The error under the helper; null shows no line.
  final String? errorText;

  /// The space between the label and the helper.
  final SelectionHelperGap helperGap;

  /// Whether a vertical line separates the control from the text. On a
  /// [SelectionSurface.row] or [SelectionSurface.card] it also makes the two
  /// sides two targets, so [onContentPressed] must be set.
  final bool showSplit;

  /// Whether the control sits at the end of the row, after the text.
  final bool controlAtEnd;

  /// Whether the row keeps its focus stop and look but refuses a tap, Enter,
  /// or Space and shows the forbidden cursor, as a loading toggle does.
  final bool busy;

  /// Whether the medium size puts `space.xs` between the control and the text,
  /// as the toggle's wider track does, in place of `space.2xs`.
  final bool wideMediumGap;

  /// What draws around the control and text.
  final SelectionSurface surface;

  /// The side of a tile in px; null, or a value that is not finite and above
  /// 0, draws the Figma side.
  final double? tileSide;

  /// The glyph of a [SelectionSurface.card] or [SelectionSurface.tile]; null
  /// shows none.
  final Widget? icon;

  /// Whether the option is on, which a card or tile draws as its thicker
  /// border and its icon and badge.
  final bool selected;

  /// Whether a card or tile draws its negative look.
  final bool negative;

  /// Whether [selected] thickens the border of a card or tile in its brand
  /// color; false keeps the plain border, so only the negative look thickens
  /// it, as a toggle card and tile draw.
  final bool selectedBorder;

  /// The duration level of a card or tile's fill and border change and of a
  /// tile's badge fade.
  final StratumMotionLevel surfaceMotion;

  /// The look of the control and text; null takes the nearest group's, else
  /// the Figma default.
  final StratumFieldStyle? style;

  /// The size; null takes the nearest group's, else the theme's default size.
  final WidgetSize? size;

  /// A hovered or pressed state to draw a card or tile in, as a preview; the
  /// pointer's own hover and press show without it.
  final FullWidgetState state;

  /// The theme mode of the row's own parts; null follows the app's.
  final ThemeMode? themeMode;

  /// Called on a tap, Enter, or Space; null leaves the row read-only.
  final VoidCallback? onTap;

  /// Called on a tap, Enter, or Space on the content side of a split row or
  /// card, which holds the icon, label, and helper; unused unless it is
  /// split.
  final VoidCallback? onContentPressed;

  @override
  State<SelectionRow> createState() => _SelectionRowState();
}

/// The look a card or tile draws; the first match of the state wins.
enum _Face { disabled, negative, pressed, hovered, normal }

class _SelectionRowState extends State<SelectionRow> {
  /// The side of a tile as Figma draws it.
  static const double _figmaTileSide = 96;

  /// The width of the border of a selected card or tile and of a negative
  /// tile, which Figma leaves unbound to a token.
  static const double _selectedBorderWidth = 2;

  final FocusNode _focusNode = FocusNode(debugLabel: 'SelectionRow');

  /// The focus stop of a split row or card's content side.
  final FocusNode _contentFocusNode = FocusNode(
    debugLabel: 'SelectionRow content',
  );

  bool _hovered = false;
  bool _pressed = false;

  /// What [_firstLineHeight] was measured for, null before the first build.
  (TextStyle, TextScaler, TextDirection)? _measuredFor;

  double _measuredHeight = 0;

  /// Takes the tap of a busy row, which keeps its focus stop but does nothing.
  static void _ignoreTap() {}

  /// Records the pointer's hover and press, and rebuilds only on a change.
  void _track({bool? hovered, bool? pressed}) {
    final nextHovered = hovered ?? _hovered;
    final nextPressed = pressed ?? _pressed;
    if (nextHovered == _hovered && nextPressed == _pressed) return;
    setState(() {
      _hovered = nextHovered;
      _pressed = nextPressed;
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    assert(
      !_isTile || (_customSide ?? double.infinity) >= _minSide(theme),
      'A tile with an icon needs a customSize of at least '
      '${_minSide(theme)}: a smaller tile cannot hold its parts and one label '
      'line and grows taller than it is wide.',
    );
    final defaults = SelectionRowDefaults.maybeOf(context);
    final style = widget.style ?? defaults?.style ?? StratumFieldStyle.outline;
    final size = widget.size ?? defaults?.size ?? theme.defaultWidgetSize;
    final split = _isSplit;
    final controlBlocked =
        widget.onTap == null || StratumDisabledScope.of(context);
    final blocked = split ? StratumDisabledScope.of(context) : controlBlocked;
    final onTap = widget.onTap == null || !widget.busy
        ? widget.onTap
        : _ignoreTap;
    final dims = blocked && !StratumDisabled.fadesOf(context);
    final isRow = widget.surface == SelectionSurface.row;
    final weighted = _labelRecipe(size)
        .weight(isRow ? FontWeight.w500 : FontWeight.w600);
    final labelStyle = _recipe(
      _mutesLabel(dims) ? weighted.colorSecondary : weighted.colorPrimary,
    ).build(context);
    final face = _faceOf(dims);
    final animation = context.reducesMotion
        ? AnimationStyle.noAnimation
        : theme.animation[widget.surfaceMotion];
    final control = widget.controlBuilder(context, style, size);
    final box = ContainerLayout(
      style: isRow
          ? WidgetStyle(borderRadius: BorderRadius.circular(theme.radius.md))
          : _surfaceStyle(theme, style, face, animation),
      interaction: split ? null : _controlInteraction(onTap, overlay: false),
      semantics: split ? null : SemanticsProperties(button: false, hint: _hint),
      child: switch (widget.surface) {
        SelectionSurface.row || SelectionSurface.card when split => _splitBody(
          context,
          theme,
          size,
          labelStyle,
          dims,
          _controlSlot(context, labelStyle, control),
          _icon(theme, style, face),
          onTap,
        ),
        SelectionSurface.row || SelectionSurface.card => _rowBody(
          context,
          theme,
          size,
          labelStyle,
          dims,
          _controlSlot(context, labelStyle, control),
          _icon(theme, style, face),
        ),
        SelectionSurface.tile => _tileBody(
          theme,
          labelStyle,
          dims,
          animation,
          control,
          _icon(theme, style, face),
        ),
        SelectionSurface.stackedTile => _stackedTileBody(
          theme,
          labelStyle,
          dims,
          control,
          _icon(theme, style, face),
        ),
      },
    );
    return _isTile
        ? Align(
            alignment: AlignmentDirectional.topStart,
            widthFactor: 1,
            heightFactor: 1,
            child: box,
          )
        : box;
  }

  /// The control and the text in one row, for a row or card with one target; a
  /// card puts its [icon] before them.
  Widget _rowBody(
    BuildContext context,
    StratumTheme theme,
    WidgetSize size,
    TextStyle labelStyle,
    bool dims,
    Widget control,
    Widget? icon,
  ) {
    final text = Expanded(child: _text(context, theme, labelStyle, dims, size));
    final children = [control, text];
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: _gapOf(theme, size),
      children: [?icon, ...widget.controlAtEnd ? children.reversed : children],
    );
  }

  /// The control side's tap surface: the row's own focus node, the forbidden
  /// cursor while the control cannot take a tap, and the pointer look of
  /// [_track]. With [overlay] the surface draws its own hover and press
  /// overlay, which a split card's side does while it can take a tap.
  Interaction _controlInteraction(
    VoidCallback? onTap, {
    required bool overlay,
  }) {
    final inert = widget.onTap == null || widget.busy;
    return Interaction(
      onTap: onTap,
      disabledPressAnimation: !overlay || inert,
      mouseCursor: inert ? SystemMouseCursors.forbidden : null,
      focusNode: _focusNode,
      themeMode: widget.themeMode,
      onHover: (hovered) => _track(hovered: hovered),
      onHighlightChanged: (pressed) => _track(pressed: pressed),
    );
  }

  /// The two targets of a split row or card on either side of the divider: the
  /// icon and text, a button that calls [SelectionRow.onContentPressed], and
  /// the control, which keeps the row's node and calls [onTap]. Each side owns
  /// its padding, so its overlay and focus ring reach the surface's edge.
  Widget _splitBody(
    BuildContext context,
    StratumTheme theme,
    WidgetSize size,
    TextStyle labelStyle,
    bool dims,
    Widget control,
    Widget? icon,
    VoidCallback? onTap,
  ) {
    final isCard = widget.surface == SelectionSurface.card;
    final inset = isCard ? theme.space.sm : 0.0;
    final gap = _gapOf(theme, size);
    final contentSide = ContainerLayout(
      style: _sideStyle(
        theme,
        outerAtStart: widget.controlAtEnd,
        inner: gap,
        vertical: inset,
        outer: isCard ? theme.space.md : 0,
      ),
      interaction: Interaction(
        onTap: widget.onContentPressed,
        focusNode: _contentFocusNode,
        themeMode: widget.themeMode,
      ),
      semantics: SemanticsProperties(
        label: widget.label,
        hint: _hint,
        button: true,
      ),
      child: RowLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: gap,
        children: [
          ?icon,
          Expanded(child: _text(context, theme, labelStyle, dims, size)),
        ],
      ),
    );
    final controlSide = ContainerLayout(
      style: _sideStyle(
        theme,
        outerAtStart: !widget.controlAtEnd,
        inner: gap,
        vertical: inset,
        outer: isCard ? theme.space.md : 0,
      ),
      interaction: _controlInteraction(onTap, overlay: true),
      semantics: SemanticsProperties(button: false, hint: _hint),
      child: control,
    );
    final divider = _divider(theme, inset: inset + theme.space.xs4);
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      crossAxisIntrinsic: true,
      children: widget.controlAtEnd
          ? [Expanded(child: contentSide), divider, controlSide]
          : [controlSide, divider, Expanded(child: contentSide)],
    );
  }

  /// The padding and corners of one side of a split row or card: [outer] on
  /// the outer edge, [inner] on the divider's, [vertical] above and below,
  /// with the corner radius on the outer edge only.
  WidgetStyle _sideStyle(
    StratumTheme theme, {
    required bool outerAtStart,
    required double outer,
    required double inner,
    required double vertical,
  }) {
    final radius = Radius.circular(theme.radius.md);
    return WidgetStyle(
      padding: EdgeInsetsDirectional.only(
        start: outerAtStart ? outer : inner,
        end: outerAtStart ? inner : outer,
        top: vertical,
        bottom: vertical,
      ),
      borderRadius: BorderRadiusDirectional.horizontal(
        start: outerAtStart ? radius : Radius.zero,
        end: outerAtStart ? Radius.zero : radius,
      ),
    );
  }

  /// The icon over the label, centered and kept below and above the badge's
  /// rows, with the control as a badge in the top end corner that shows only
  /// while the tile is selected. The badge
  /// stays in the tree and the semantics when hidden, so the node still reads
  /// the label and the unchecked state.
  Widget _tileBody(
    StratumTheme theme,
    TextStyle labelStyle,
    bool dims,
    AnimationStyle animation,
    Widget control,
    Widget? icon,
  ) => StackLayout(
    alignment: AlignmentDirectional.center,
    children: [
      ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsets.symmetric(
            horizontal: theme.space.xs2,
            vertical: selectionTileBadgeInset + selectionTileBadgeSide,
          ),
        ),
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: theme.space.xs4,
          children: [
            ?icon,
            _labelLine(labelStyle, dims, align: TextAlign.center),
          ],
        ),
      ),
      PositionedDirectional(
        top: selectionTileBadgeInset,
        end: selectionTileBadgeInset,
        child: AnimatedOpacity(
          opacity: widget.selected ? 1 : 0,
          duration: animation.duration ?? Duration.zero,
          curve: animation.curve ?? Curves.easeInOutSine,
          alwaysIncludeSemantics: true,
          child: _scoped(control),
        ),
      ),
    ],
  );

  /// The control above the icon and label in one centered column, which grows
  /// with wrapped text; the tile's top inset is the small one Figma draws and
  /// its bottom has none.
  Widget _stackedTileBody(
    StratumTheme theme,
    TextStyle labelStyle,
    bool dims,
    Widget control,
    Widget? icon,
  ) => StackLayout(
    alignment: AlignmentDirectional.center,
    children: [
      ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsetsDirectional.only(
            top: theme.space.xs4,
            start: theme.space.xs2,
            end: theme.space.xs2,
          ),
        ),
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: theme.space.xs2,
          children: [
            _scoped(control),
            ?icon,
            _labelLine(labelStyle, dims, align: TextAlign.center),
          ],
        ),
      ),
    ],
  );

  /// Whether the label reads muted: a stacked tile's, while the control is off
  /// and the tile is not blocked.
  bool _mutesLabel(bool dims) =>
      widget.surface == SelectionSurface.stackedTile &&
      !widget.selected &&
      !dims;

  /// The look a card or tile draws; the first match of the state wins. A split
  /// card draws no pointer look of its own: each side draws its own.
  _Face _faceOf(bool dims) {
    if (dims) return _Face.disabled;
    if (widget.negative) return _Face.negative;
    final pointer = !_isSplit;
    if ((pointer && _pressed) || widget.state == FullWidgetState.pressed) {
      return _Face.pressed;
    }
    if ((pointer && _hovered) || widget.state == FullWidgetState.hovered) {
      return _Face.hovered;
    }
    return _Face.normal;
  }

  /// The box of a card or tile: its fill, border, corners, and, for a card,
  /// its padding, which a split card leaves to its two sides; a tile is as
  /// wide as its side and as tall, growing taller only for its text.
  WidgetStyle _surfaceStyle(
    StratumTheme theme,
    StratumFieldStyle style,
    _Face face,
    AnimationStyle animation,
  ) {
    final isTile = _isTile;
    final side = _side;
    return WidgetStyle(
      borderRadius: BorderRadius.circular(theme.radius.md),
      backgroundColor: _surfaceFill(theme.color, style, face),
      border: _surfaceBorder(theme, style, face),
      padding: isTile || _isSplit
          ? null
          : EdgeInsetsDirectional.symmetric(
              horizontal: theme.space.md,
              vertical: theme.space.sm,
            ),
      width: isTile ? side : null,
      minHeight: isTile ? side : null,
      animationStyle: animation,
    );
  }

  /// The side of a tile: [SelectionRow.tileSide] when valid, else Figma's.
  double get _side => _customSide ?? _figmaTileSide;

  /// [SelectionRow.tileSide] when it is finite and above 0, else null.
  double? get _customSide {
    final side = widget.tileSide;
    return side != null && side.isFinite && side > 0 ? side : null;
  }

  /// The smallest side the tile draws square: the height of its content at the
  /// normal text scale, which spans the icon and the spaces the layout reads
  /// from [theme]; a tile with no icon needs [selectionTileMinSide].
  double _minSide(StratumTheme theme) {
    if (widget.icon == null) return selectionTileMinSide;
    return switch (widget.surface) {
      SelectionSurface.stackedTile =>
        theme.space.xs4 +
            selectionTileBadgeSide +
            theme.space.xs2 +
            _selectionIconSide +
            theme.space.xs2 +
            _selectionTileLabelLine,
      SelectionSurface.row || SelectionSurface.card || SelectionSurface.tile =>
        selectionTileMinSide + _selectionIconSide + theme.space.xs4,
    };
  }

  /// The fill of a card or tile in [face]: the input fill of the outline look,
  /// or the shaded surface with a hover or press tint.
  Color _surfaceFill(
    StratumColorTokens color,
    StratumFieldStyle style,
    _Face face,
  ) {
    if (style == StratumFieldStyle.outline) {
      return color.background.control.input;
    }
    final base = color.background.defaults.surfaceLight;
    return switch (face) {
      _Face.pressed => Color.alphaBlend(color.state.pressLight, base),
      _Face.hovered => Color.alphaBlend(color.state.hoverLight, base),
      _Face.disabled || _Face.negative || _Face.normal => base,
    };
  }

  /// The border of a card or tile in [face]. A disabled one draws the plain
  /// border; a selected one the thicker border in its brand, black, or negative
  /// color, unless [SelectionRow.selectedBorder] is off, which leaves only the
  /// negative look thick; an unselected tile the thicker negative border, while
  /// an unselected card keeps the plain one.
  Border _surfaceBorder(
    StratumTheme theme,
    StratumFieldStyle style,
    _Face face,
  ) {
    final color = theme.color;
    final outline = style == StratumFieldStyle.outline;
    final negative = face == _Face.negative;
    final thick =
        (widget.selected && (widget.selectedBorder || negative)) ||
        (negative && _isTile);
    if (face != _Face.disabled && thick) {
      return Border.all(
        color: negative
            ? color.border.color.negative
            : outline
            ? switch (face) {
                _Face.pressed => color.button.primary.active,
                _Face.hovered => color.button.primary.hover,
                _ => color.button.primary.normal,
              }
            : color.border.color.black,
        width: _selectedBorderWidth,
      );
    }
    final plain = outline && face != _Face.disabled
        ? switch (face) {
            _Face.hovered => color.border.defaults.hover,
            _Face.pressed => color.border.defaults.active,
            _ => color.border.defaults.normal,
          }
        : color.border.defaults.normal;
    return Border.all(
      color: plain,
      width: outline ? theme.border.md : theme.border.sm,
    );
  }

  bool get _isTile =>
      widget.surface == SelectionSurface.tile ||
      widget.surface == SelectionSurface.stackedTile;

  /// Whether the row or card has two targets.
  bool get _isSplit =>
      widget.showSplit &&
      (widget.surface == SelectionSurface.card ||
          widget.surface == SelectionSurface.row);

  /// The icon at its Figma size in the token of its look, out of the
  /// semantics tree and dimmed while blocked; null with none.
  Widget? _icon(StratumTheme theme, StratumFieldStyle style, _Face face) {
    final icon = widget.icon;
    if (icon == null || widget.surface == SelectionSurface.row) return null;
    final tokens = theme.color.icon.defaults;
    final color = widget.selected && face != _Face.disabled
        ? tokens.primary
        : style == StratumFieldStyle.outline
        ? tokens.tertiary
        : tokens.secondary;
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ExcludeSemantics(
        child: ContainerLayout(
          style: WidgetStyle(
            width: _selectionIconSide,
            height: _selectionIconSide,
            opacity: face == _Face.disabled
                ? selectionBlockedIconOpacity
                : null,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: color, size: _selectionIconSide),
            child: icon,
          ),
        ),
      ),
    );
  }

  /// The helper then the error, as the hint a screen reader reads after the
  /// label; null with neither.
  String? get _hint {
    final lines = [widget.helperText, widget.errorText].nonNulls;
    return lines.isEmpty ? null : lines.join('\n');
  }

  /// [recipe] in the row's own theme mode, else the app's.
  StratumTextStyle _recipe(StratumTextStyle recipe) {
    final mode = widget.themeMode;
    return mode == null ? recipe : recipe.themeMode(mode);
  }

  /// The label's text recipe at [size], before its weight.
  StratumTextStyle _labelRecipe(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => StratumTextStyle.body.s12,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => StratumTextStyle.body.s14,
  };

  /// The space between the control and the text at [size].
  double _gapOf(StratumTheme theme, WidgetSize size) {
    if (widget.surface == SelectionSurface.card) return theme.space.sm;
    return _rowGapOf(theme, size);
  }

  double _rowGapOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.sm,
    WidgetSize.medium when widget.wideMediumGap => theme.space.xs,
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => theme.space.xs2,
  };

  /// The height of one line of [labelStyle] under the text scaler above
  /// [context], measured again only when the style, the scaler, or the text
  /// direction changes, not on each hover or press rebuild.
  double _firstLineHeight(BuildContext context, TextStyle labelStyle) {
    final key = (
      labelStyle,
      MediaQuery.textScalerOf(context),
      Directionality.of(context),
    );
    if (key == _measuredFor) return _measuredHeight;
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: labelStyle),
      textDirection: key.$3,
      textScaler: key.$2,
    )..layout();
    _measuredHeight = painter.height;
    _measuredFor = key;
    painter.dispose();
    return _measuredHeight;
  }

  /// [control] centered on the label's first line, which grows with the text
  /// scale while the control keeps its drawn size. Only [control] sits under
  /// the [SelectionRowScope], so a widget in any other part of the row keeps
  /// its own tap surface.
  Widget _controlSlot(
    BuildContext context,
    TextStyle labelStyle,
    Widget control,
  ) {
    final firstLine = _firstLineHeight(context, labelStyle);
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ContainerLayout(
        style: WidgetStyle(minHeight: firstLine),
        child: Center(widthFactor: 1, heightFactor: 1, child: _scoped(control)),
      ),
    );
  }

  /// [control] under the row's pointer state and focus node.
  Widget _scoped(Widget control) => SelectionRowScope(
    hovered: _hovered,
    pressed: _pressed,
    focusNode: _focusNode,
    child: control,
  );

  /// The vertical line between the control and the text, [inset] short of the
  /// row's height at both ends.
  Widget _divider(StratumTheme theme, {required double inset}) =>
      ContainerLayout(
        style: WidgetStyle(padding: EdgeInsets.symmetric(vertical: inset)),
        child: StratumDivider(
          axis: Axis.vertical,
          customStyle: WidgetStyle(
            backgroundColor: theme.color.border.defaults.normal,
          ),
        ),
      );

  /// The label, helper, and error, out of the semantics tree: the control's
  /// node reads the label, and the row's node reads the helper and error.
  Widget _text(
    BuildContext context,
    StratumTheme theme,
    TextStyle labelStyle,
    bool dims,
    WidgetSize size,
  ) {
    final helper = widget.helperText;
    final error = widget.errorText;
    return ContainerLayout(
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: theme.space.xs5,
        children: [
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            gap: widget.helperGap.of(theme, size),
            children: [
              _labelLine(labelStyle, dims),
              if (helper != null)
                OwnTextLines(
                  child: ContainerLayout(
                    style: WidgetStyle(
                      opacity: dims ? selectionBlockedHelperOpacity : null,
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        helper,
                        style: _recipe(StratumTextStyle.body.s12.colorSecondary)
                            .build(context),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (error != null) OwnTextLines(child: _error(context, theme, error)),
        ],
      ),
    );
  }

  /// The label, out of the semantics tree and dimmed while blocked.
  Widget _labelLine(TextStyle labelStyle, bool dims, {TextAlign? align}) =>
      ContainerLayout(
        style: WidgetStyle(opacity: dims ? selectionBlockedLabelOpacity : null),
        child: ExcludeSemantics(
          child: Text(widget.label, style: labelStyle, textAlign: align),
        ),
      );

  /// The error line: a warning glyph beside the text, never color alone.
  Widget _error(BuildContext context, StratumTheme theme, String error) {
    final style = _recipe(
      StratumTextStyle.body.s12.color(theme.color.text.color.negative),
    ).build(context);
    return ExcludeSemantics(
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: theme.space.xs4,
        children: [
          Text('⚠', style: style),
          Flexible(child: Text(error, style: style)),
        ],
      ),
    );
  }
}
