import 'dart:math' as math;

import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_shadow.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A label size that stands for the text size when it asks whether the
/// platform enlarges text.
const _probeFontSize = 14.0;

/// The one row Badge, Tag, and StatusIndicator draw: a [leading] slot, the
/// [label], a [trailing] slot, and, with [onRemove], a close button, in a box
/// with the focus ring around it.
///
/// Not exported, and no component of its own: it extends no component base.
/// The close button is the row's one Tab stop; the ring wraps the whole row
/// while it holds focus. The close button's hit area reaches past a short
/// chip's edges; the component that holds the row returns a
/// `CloseHitRedirect` from the base's `wrapOutside`, since every box above
/// the row rejects a point outside its own size.
///
/// With [maxLines] null, the label ends in an ellipsis on one line at the
/// unscaled text size and wraps onto as many lines as it needs once the
/// platform enlarges text, the box then growing past its `height`; with
/// [maxLines] set, that limit and its ellipsis hold at every text scale.
/// A [customWidth] sets the box width with the content centered and wraps the
/// label inside it the same way, whatever the text scale.
/// The screen reader always reads the full label.
class ChipRow extends StatefulWidget {
  const new({
    super.key,
    required this.label,
    required this.labelStyle,
    this.leading,
    this.trailing,
    this.maxLines,
    this.removeLabel,
    this.box = const WidgetStyle(),
    this.slotsWidth = 0,
    this.labelColor,
    this.iconColor,
    this.shadowFill,
    this.gap = 0,
    this.labelPaddingStart = 0,
    this.labelPaddingEnd = 0,
    this.closeBox,
    this.closeGlyphInset,
    this.closeTrimmedTargetWidth,
    required this.size,
    this.customWidth,
    this.customHeight,
    this.onRemove,
    this.customStyle,
    this.closeButtonMetrics,
  });

  /// The size step of the chip: it picks the close button's glyph and box
  /// when [closeButtonMetrics] is null.
  final WidgetSize size;

  /// The text, shown in [labelStyle].
  final String label;

  /// The font of [label], without its color or shadows.
  final StratumTextStyle labelStyle;

  /// Shown at the start, before [label].
  final Widget? leading;

  /// Shown after [label], before the close button.
  final Widget? trailing;

  /// The label's line limit; null follows the text scale.
  final int? maxLines;

  /// Called by the close button; null shows no close button.
  final VoidCallback? onRemove;

  /// The close button's name; null reads the built-in "Remove {label}".
  final String? removeLabel;

  /// The chip's box before [customStyle]: fill, border, radius, padding, and
  /// height.
  final WidgetStyle box;

  /// The width the chip draws, with the content centered and the label
  /// wrapping inside it; never less than the parts that cannot wrap (the
  /// padding, [leading], [trailing], the gaps, the close button) plus the
  /// label's widest grapheme. Null draws the width the content gives.
  final double? customWidth;

  /// The least height the chip draws, in place of [box]'s height; the chip
  /// grows past it with its content. Null draws [box]'s height.
  final double? customHeight;

  /// The width [leading] and [trailing] take together, with their own
  /// padding; it sets how narrow a [customWidth] can draw.
  final double slotsWidth;

  /// The label's color; null is the theme's primary text color.
  final Color? labelColor;

  /// The color of the close glyph; null is the label's color.
  final Color? iconColor;

  /// The solid fill under the label, the glyph, and [leading]'s icon: when the
  /// label's color has a contrast under 4.5:1 against it, the label and the
  /// glyph take the theme's text shadow. Null, for a light fill or none, adds
  /// no shadow. A fill that [customStyle]'s box sets is judged uncached, and
  /// a translucent one adds no shadow.
  final Color? shadowFill;

  /// The space between the slots, the label, and the close button.
  final double gap;

  /// The space before the label, past the gap to the slot before it.
  final double labelPaddingStart;

  /// The space after the label, past the gap to the slot after it.
  final double labelPaddingEnd;

  /// The side of the close button's box; null is [closeButtonMetrics]'s box.
  final double? closeBox;

  /// The close button's glyph and box in place of its step's; null draws the
  /// step.
  final StratumBadgeCloseButtonMetrics? closeButtonMetrics;

  /// The space the close glyph is centered inside, in [closeBox]; null centers
  /// it in the box.
  final EdgeInsetsGeometry? closeGlyphInset;

  /// The side of the close button's least tap area; null keeps the close
  /// button's own 24 px.
  final double? closeTrimmedTargetWidth;

  /// The chip's own style over the defaults above, field by field.
  final StratumChipStyle? customStyle;

  @override
  State<ChipRow> createState() => _ChipRowState();
}

class _ChipRowState extends State<ChipRow> {
  bool _focused = false;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _syncVisibilityListener();
  }

  @override
  void dispose() {
    if (_listening) {
      FocusVisibility.instance.removeListener(_handleVisibilityChange);
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(ChipRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncVisibilityListener();
    // The close button, the only focus holder, leaves with `onRemove`, and a
    // node that goes away reports no focus change.
    if (widget.onRemove == null) _focused = false;
  }

  /// Listens to the focus-ring visibility only while a close button can take
  /// focus.
  void _syncVisibilityListener() {
    final wanted = widget.onRemove != null;
    if (wanted == _listening) return;
    _listening = wanted;
    final visibility = FocusVisibility.instance;
    if (wanted) {
      visibility.addListener(_handleVisibilityChange);
    } else {
      visibility.removeListener(_handleVisibilityChange);
    }
  }

  void _handleVisibilityChange() {
    if (_focused) setState(() {});
  }

  void _handleFocusChange(bool focused) {
    if (focused != _focused) setState(() => _focused = focused);
  }

  /// The ring shows for keyboard focus only, as the tap surface's does.
  bool get _ringShown =>
      _focused && FocusVisibility.instance.showsRing(FocusType.focusedVisible);

  @override
  Widget build(BuildContext context) {
    final widget = this.widget;
    final theme = context.themeData();
    final custom = widget.customStyle;
    final defaultColor = widget.labelColor ?? theme.color.text.defaults.primary;
    final labelColor = custom?.labelColor ?? defaultColor;
    final iconColor = custom?.iconColor ?? widget.iconColor ?? defaultColor;
    final fill = widget.shadowFill;
    final customFill = custom?.box?.backgroundColor != null;
    final customLabel = customFill || custom?.labelColor != null;
    final customIcon = customFill || custom?.iconColor != null;
    final scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final enlarged = scaler.scale(_probeFontSize) > _probeFontSize;
    final merged = widget.box.merge(custom?.box).resolvedIn(context);
    final styleBox = custom?.box?.resolvedIn(context);
    final height = styleBox?.height == null ? widget.customHeight : null;
    final width = styleBox?.width == null ? widget.customWidth : null;
    final grows = enlarged || width != null;
    final box = _withCustomSize(
      _boxOf(merged, enlarged: grows),
      width: width == null
          ? null
          : math.max(width, _fixedPartsWidth(context, merged, scaler)),
      height: height,
    );
    final onRemove = widget.onRemove;
    return StratumFocusBorder(
      state: _ringShown ? FullWidgetState.focused : FullWidgetState.normal,
      borderRadius: box.borderRadius,
      child: ContainerLayout(
        style: box,
        child: RowLayout(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: width == null
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: widget.gap,
          children: [
            ?widget.leading,
            Flexible(
              child: ContainerLayout(
                style: WidgetStyle(
                  padding: SpaceDirectional.insetOnly(
                    start: widget.labelPaddingStart,
                    end: widget.labelPaddingEnd,
                  ),
                ),
                child: _label(
                  context,
                  theme,
                  color: labelColor,
                  fill: fill,
                  customColor: customLabel,
                  wraps: grows,
                  centered: width != null,
                ),
              ),
            ),
            ?widget.trailing,
            if (onRemove != null)
              StratumBadgeCloseButton(
                size: widget.size,
                onPressed: onRemove,
                semanticsLabel:
                    widget.removeLabel ??
                    builtInLabelsOf(context).removeItemLabel(widget.label),
                glyphColor: iconColor,
                glyphShadows: fill == null
                    ? const []
                    : textShadowOn(
                        theme,
                        fill: fill,
                        foreground: iconColor,
                        customColor: customIcon,
                      ),
                onFocusChange: _handleFocusChange,
                metrics: widget.closeButtonMetrics,
                box: widget.closeBox,
                glyphInset: widget.closeGlyphInset,
                trimmedTargetWidth: widget.closeTrimmedTargetWidth,
              ),
          ],
        ),
      ),
    );
  }

  /// [box] with its fixed height turned into a minimum once the platform
  /// enlarges text, so a wrapped label never overflows the chip.
  WidgetStyle _boxOf(WidgetStyle box, {required bool enlarged}) {
    final height = box.height;
    if (!enlarged || height == null) return box;
    return box.copyWith(
      height: null,
      minHeight: math.max(height, box.minHeight ?? 0),
    );
  }

  /// [box], the merged style, with [width] as its width and [height] as its
  /// least height on each axis set, and that axis's min and max dropped: the
  /// instance bounds already clamp a custom size, so they never replace it.
  WidgetStyle _withCustomSize(
    WidgetStyle box, {
    required double? width,
    required double? height,
  }) {
    if (width == null && height == null) return box;
    return box.copyWith(
      width: width ?? box.width,
      minWidth: width == null ? box.minWidth : null,
      maxWidth: width == null ? box.maxWidth : null,
      height: height == null ? box.height : null,
      minHeight: height ?? box.minHeight,
      maxHeight: height == null ? box.maxHeight : null,
    );
  }

  /// The least width the chip draws at: what cannot wrap, which is the
  /// padding of [styled], the slots, the gaps, the close button, and the
  /// label's widest grapheme as drawn.
  double _fixedPartsWidth(
    BuildContext context,
    WidgetStyle styled,
    TextScaler scaler,
  ) {
    final widget = this.widget;
    final direction = Directionality.of(context);
    final padding =
        styled.resolvedIn(context).padding?.resolve(direction).horizontal ?? 0;
    final onRemove = widget.onRemove;
    final close = onRemove == null
        ? 0.0
        : widget.closeBox ??
              (widget.closeButtonMetrics ??
                      StratumBadgeCloseButtonMetrics.of(widget.size))
                  .box;
    final parts =
        1 +
        (widget.leading == null ? 0 : 1) +
        (widget.trailing == null ? 0 : 1) +
        (onRemove == null ? 0 : 1);
    return padding +
        widget.slotsWidth +
        widget.labelPaddingStart +
        widget.labelPaddingEnd +
        (parts - 1) * widget.gap +
        close +
        _widestGrapheme(context, direction, scaler).ceilToDouble();
  }

  /// The width of the label's widest grapheme in the style its [Text] draws,
  /// bold under the platform's Bold Text: a grapheme cannot wrap, so the
  /// label area never goes below it.
  double _widestGrapheme(
    BuildContext context,
    TextDirection direction,
    TextScaler scaler,
  ) {
    var style = DefaultTextStyle.of(context).style
        .merge(widget.labelStyle.colorPrimary.build(context));
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(textDirection: direction, textScaler: scaler);
    var widest = 0.0;
    for (final grapheme in widget.label.characters) {
      painter
        ..text = TextSpan(text: grapheme, style: style)
        ..layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    return widest;
  }

  Widget _label(
    BuildContext context,
    StratumThemeData theme, {
    required Color color,
    required Color? fill,
    required bool customColor,
    required bool wraps,
    required bool centered,
  }) {
    final widget = this.widget;
    final maxLines = widget.maxLines;
    final limited = maxLines != null || !wraps;
    var style = widget.labelStyle.color(color);
    if (fill != null) {
      style = style.shadows(
        textShadowOn(
          theme,
          fill: fill,
          foreground: color,
          customColor: customColor,
        ),
      );
    }
    return Text(
      widget.label,
      style: style.build(context),
      textAlign: centered ? TextAlign.center : null,
      maxLines: maxLines ?? (wraps ? null : 1),
      overflow: limited ? TextOverflow.ellipsis : TextOverflow.clip,
    );
  }
}
