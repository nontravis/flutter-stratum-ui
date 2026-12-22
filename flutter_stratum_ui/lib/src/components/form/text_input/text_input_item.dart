import 'dart:math';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart'
    show RenderBox, RenderObject, RenderProxyBox;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/text_dropdown_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/box_row.dart'
    show BandCenter, RowPart;
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// One item a text input draws beside its value, at the field's [step].
///
/// Each item keeps its own width while the value narrows, and none grows the
/// box past its step at unscaled text. A [isBanded] item centers its content
/// on the band of the box row above it instead of on the row.
///
/// In a disabled field, every item but a dropdown, which draws its own
/// disabled look, fades once to the theme's disabled opacity, unless a
/// disabled component above already fades the field.
///
/// Internal: no barrel exports this file.
class TextInputItem extends StatelessWidget {
  /// The item before the value.
  const new left(
    StratumTextInputLeftItem this._left, {
    super.key,
    required this.step,
    required this.boxHeight,
    this.isBanded = false,
    this.isNarrowable = false,
    required this.metrics,
  }) : _right = null;

  /// The item after the value.
  const new right(
    StratumTextInputRightItem this._right, {
    super.key,
    required this.step,
    required this.boxHeight,
    this.isBanded = false,
    this.isNarrowable = false,
    required this.metrics,
  }) : _left = null;

  final StratumTextInputLeftItem? _left;
  final StratumTextInputRightItem? _right;
  final WidgetSize step;
  final StratumTextInputMetrics metrics;

  /// The height of the field box, which keeps an acting item's tap area
  /// inside it.
  final double boxHeight;

  /// Whether the content centers on the box row's band, not its height.
  final bool isBanded;

  /// Whether a prefix, suffix, or button item lets the box row cut it to the
  /// room the value leaves, a button no narrower than its tap target, and a
  /// button label wraps over lines, growing the box, instead of holding one;
  /// [rowPart] follows it.
  final bool isNarrowable;

  /// Whether [item], a left or right item, runs an action of its own, whose
  /// presses never reach the field.
  static bool acts(Object item) => switch (item) {
    StratumTextInputLeftIcon(:final onPressed) ||
    StratumTextInputRightIcon(:final onPressed) ||
    StratumTextInputRightButton(:final onPressed) => onPressed != null,
    StratumTextInputLeftDropdown(:final dropdown) ||
    StratumTextInputRightDropdown(
      :final dropdown,
    ) => dropdown is StratumTextDropdown && !dropdown.disabled,
    _ => false,
  };

  /// How the box row gives width to [item], a left or right item.
  static RowPart rowPartOf(Object item) => switch (item) {
    StratumTextInputLeftPrefix() ||
    StratumTextInputRightSuffix() => RowPart.shrinkable,
    StratumTextInputLeftDropdown() ||
    StratumTextInputRightDropdown() => RowPart.bounded,
    _ => RowPart.fixed,
  };

  /// How the box row gives width to this item: a narrowable item, every kind
  /// but an icon, gives up width to the value's reserve, a prefix or suffix
  /// before an item that acts.
  RowPart get rowPart {
    final item = _left ?? _right!;
    if (!isNarrowable) return rowPartOf(item);
    return switch (item) {
      StratumTextInputLeftIcon() ||
      StratumTextInputRightIcon() => RowPart.fixed,
      StratumTextInputLeftPrefix() ||
      StratumTextInputRightSuffix() => RowPart.yielding,
      _ => RowPart.bounded,
    };
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final item = _buildItem(context);
    if (_drawsOwnDisabledLook) return item;
    final fades =
        StratumDisabledScope.of(context) && !StratumDisabled.fadesOf(context);
    // One place in the tree whether or not it fades, so an item keeps its
    // state when the field toggles.
    return Opacity(
      opacity: fades
          ? StratumThemeApplication.of(context).opacity.disabled
          : 1.0,
      child: item,
    );
  }

  bool get _drawsOwnDisabledLook =>
      _left is StratumTextInputLeftDropdown ||
      _right is StratumTextInputRightDropdown;

  Widget _buildItem(BuildContext context) {
    final left = _left;
    if (left != null) {
      return switch (left) {
        StratumTextInputLeftIcon(
          :final icon,
          :final semanticLabel,
          :final onPressed,
        ) =>
          _buildIcon(
            context,
            icon,
            semanticLabel,
            onPressed,
            metrics.leftIconPadding,
          ),
        StratumTextInputLeftPrefix(:final text) => _narrowed(
          Padding(
            padding: EdgeInsetsDirectional.only(end: metrics.affixPadding),
            child: _buildAffix(context, text, isPrefix: true),
          ),
        ),
        StratumTextInputLeftDropdown(:final dropdown) => _buildDropdown(
          context,
          dropdown,
        ),
      };
    }
    return switch (_right!) {
      StratumTextInputRightIcon(
        :final icon,
        :final semanticLabel,
        :final onPressed,
      ) =>
        _buildIcon(
          context,
          icon,
          semanticLabel,
          onPressed,
          metrics.rightIconPadding,
        ),
      StratumTextInputRightSuffix(:final text) => _narrowed(
        _buildAffix(context, text, isPrefix: false),
      ),
      StratumTextInputRightButton(:final label, :final onPressed) =>
        _buildButton(context, label, onPressed),
      StratumTextInputRightDropdown(:final dropdown) => _buildDropdown(
        context,
        dropdown,
      ),
    };
  }

  // MARK: - Parts

  /// [item], reporting no narrowest width when the item is narrowable.
  Widget _narrowed(Widget item) =>
      isNarrowable ? MinWidthFloor(child: item) : item;

  /// A decorative glyph, or a ghost icon button when [onPressed] is set; both
  /// draw the same glyph rect. The button shows [semanticLabel] as its tooltip.
  Widget _buildIcon(
    BuildContext context,
    IconData icon,
    String? semanticLabel,
    VoidCallback? onPressed,
    EdgeInsetsDirectional padding,
  ) {
    final color = StratumTheme.of(context).color.icon.defaults.secondary;
    final side = metrics.iconSize;
    final fitted = _paddedWithin(padding, side);
    if (onPressed == null) {
      return _centered(
        Padding(
          padding: fitted,
          child: ExcludeSemantics(
            child: Icon(icon, size: side, color: color),
          ),
        ),
      );
    }
    // The button's frame is the whole padded item, so the tap target and the
    // read node span it; the tight box keeps the platform tap minimum from
    // growing the field.
    return _centered(
      FieldTarget(
        step: step,
        boxHeight: boxHeight,
        child: SizedBox(
          width: side + fitted.horizontal,
          height: side + fitted.vertical,
          child: StratumIconButton(
            icon: icon,
            semanticLabel: semanticLabel!,
            style: StratumButtonStyle.ghost,
            size: step,
            onPressed: onPressed,
            customStyle: StratumIconButtonCustomStyle(
              side: side + fitted.vertical,
              glyphSide: side,
              padding: fitted,
              foreground: color,
            ),
          ),
        ),
      ),
    );
  }

  /// [child] at its own width, centered on the row's height, or on its band
  /// when the item is banded.
  Widget _centered(Widget child) => isBanded
      ? BandCenter(child: child)
      : Center(widthFactor: 1, child: child);

  /// [padding] with its top and bottom cut to what leaves [content] inside
  /// the field box, so a box under the step's height is not grown by the item.
  EdgeInsetsDirectional _paddedWithin(
    EdgeInsetsDirectional padding,
    double content,
  ) {
    final room = max(0.0, (boxHeight - content) / 2);
    return EdgeInsetsDirectional.fromSTEB(
      padding.start,
      min(padding.top, room),
      padding.end,
      min(padding.bottom, room),
    );
  }

  /// The one text dropdown an item takes, drawn at the field's step; one that
  /// sets its own size, or any other widget, does not build.
  Widget _buildDropdown(BuildContext context, Widget dropdown) {
    assert(
      dropdown is StratumTextDropdown,
      'A dropdown item takes a StratumTextDropdown.',
    );
    assert(
      (dropdown as StratumTextDropdown).size == null,
      'A StratumTextDropdown in an item takes the field step and sets no size.',
    );
    // The cap keeps the trigger inside the box while it still grows with its
    // scaled text line.
    final dropdownMetrics = StratumDropdownMetrics.of(step);
    return _centered(
      ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight:
              min(dropdownMetrics.height, boxHeight) +
              _dropdownGrowth(context, dropdownMetrics),
        ),
        child: FieldTarget(
          step: step,
          boxHeight: boxHeight,
          reaches: !(dropdown as StratumTextDropdown).disabled,
          child: TextDropdownSizeScope(
            size: step,
            tapTargetSize: TapTargetSize.shrinkWrap,
            child: dropdown,
          ),
        ),
      ),
    );
  }

  /// How much taller the dropdown trigger's content draws at the text scale
  /// than unscaled.
  double _dropdownGrowth(
    BuildContext context,
    StratumDropdownMetrics dropdownMetrics,
  ) {
    final line = dropdownMetrics.textStyle.build(context);
    final fontSize = line.fontSize!;
    final scaled = MediaQuery.textScalerOf(context).scale(fontSize);
    final unscaledContent = max(
      dropdownMetrics.iconSize,
      fontSize * line.height!,
    );
    final scaledContent = max(dropdownMetrics.iconSize, scaled * line.height!);
    return scaledContent - unscaledContent;
  }

  /// A prefix or suffix [text] on the Figma surface, with the divider on the
  /// side that faces the value and the box's corners on the other.
  Widget _buildAffix(
    BuildContext context,
    String text, {
    required bool isPrefix,
  }) {
    final theme = StratumTheme.of(context);
    final colors = theme.color;
    final divider = BorderSide(
      color: colors.border.defaults.normal,
      width: metrics.dividerWidth,
    );
    final corner = Radius.circular(
      step == WidgetSize.small ? theme.radius.sm : theme.radius.md,
    );
    final textStyle = isPrefix
        ? metrics.prefixTextStyle
        : metrics.suffixTextStyle;
    // The divider faces the value: the end side of a prefix, the start side
    // of a suffix.
    final dividerOnRight =
        isPrefix == (Directionality.of(context) == TextDirection.ltr);
    // A border on one side cannot take a radius, so an outer box clips the
    // surface to the field's corners.
    return ContainerLayout(
      style: WidgetStyle(
        borderRadius: isPrefix
            ? BorderRadiusDirectional.horizontal(start: corner)
            : BorderRadiusDirectional.horizontal(end: corner),
        clipBehavior: Clip.antiAlias,
      ),
      child: ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: metrics.affixPadding,
          ),
          alignment: isBanded ? null : Alignment.center,
          backgroundColor: colors.background.defaults.surfaceLight,
          border: dividerOnRight
              ? Border(right: divider)
              : Border(left: divider),
        ),
        child: _affixText(
          context,
          text,
          textStyle,
          colors.text.defaults.secondary,
        ),
      ),
    );
  }

  /// The affix [text], centered on the surface, or on the band of the box row
  /// when the item is banded.
  Widget _affixText(
    BuildContext context,
    String text,
    StratumTextStyle style,
    Color color,
  ) {
    final label = Text(
      text,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style.build(context).copyWith(color: color),
    );
    return isBanded ? BandCenter(shrinksWidth: false, child: label) : label;
  }

  /// The Figma right button. Its layout keeps the drawn height, grown only
  /// by the label's scaled line, so the platform tap minimum never grows the
  /// box; the tap still lands on the drawn button.
  Widget _buildButton(
    BuildContext context,
    String label,
    VoidCallback? onPressed,
  ) {
    final radius = StratumTheme.of(context).radius;
    final inset = min(
      metrics.buttonPadding,
      max(0.0, (boxHeight - minFieldHeight) / 2),
    );
    final buttonHeight = min(metrics.buttonHeight, boxHeight - 2 * inset);
    final target = FieldTarget(
      step: step,
      boxHeight: boxHeight,
      reaches: onPressed != null,
      child: StratumButton(
        label: label,
        style: StratumButtonStyle.shaded,
        size: metrics.buttonSize,
        onPressed: onPressed,
        customStyle: StratumButtonCustomStyle(
          height: buttonHeight,
          padding: metrics.buttonContentPadding,
          borderRadius: BorderRadius.circular(
            step == WidgetSize.large ? radius.sm : radius.xs,
          ),
        ),
      ),
    );
    return _centered(
      Padding(
        padding: EdgeInsets.all(inset),
        // A narrowable button keeps the one-line cap and grows only by the
        // lines its label wraps onto; it narrows no further than its tap
        // target, so it stays one to press.
        child: isNarrowable
            ? _CapOneLine(
                maxHeight: buttonHeight + _labelGrowth(context),
                child: MinWidthFloor(
                  floor: fieldTargetExtent(
                    step: step,
                    platform: defaultTargetPlatform,
                    boxHeight: boxHeight,
                  ),
                  child: target,
                ),
              )
            : ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: buttonHeight + _labelGrowth(context),
                ),
                child: target,
              ),
      ),
    );
  }

  /// How much taller the button's label line draws at the text scale than
  /// unscaled.
  double _labelGrowth(BuildContext context) {
    final label = StratumTextStyle.body
        .size(StratumButtonMetrics.of(metrics.buttonSize).labelSize.value)
        .semiBold
        .build(context);
    final fontSize = label.fontSize!;
    final scaled = MediaQuery.textScalerOf(context).scale(fontSize);
    return max(0, (scaled - fontSize) * label.height!);
  }
}

/// Reports [floor] as the narrowest width of [child], or the child's natural
/// width when that is less, so a prefix, suffix, button, or one-line text
/// that a box row cuts can shrink to the room it is given instead of holding
/// its whole line, which a one-line paragraph reports as its narrowest.
@internal
class MinWidthFloor extends SingleChildRenderObjectWidget {
  const new({super.key, this.floor = 0, required super.child});

  final double floor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderMinWidthFloor(floor);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMinWidthFloor renderObject,
  ) => renderObject.floor = floor;
}

/// The render object of [MinWidthFloor].
@internal
class RenderMinWidthFloor extends RenderProxyBox {
  new(this._floor);

  double _floor;

  set floor(double value) {
    if (value == _floor) return;
    _floor = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      min(_floor, super.computeMaxIntrinsicWidth(height));
}

/// Caps [child] at [maxHeight] while its content holds one line, and lets it
/// grow by the height of every further line its content wraps onto.
class _CapOneLine extends SingleChildRenderObjectWidget {
  const new({required this.maxHeight, required super.child});

  final double maxHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCapOneLine(maxHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCapOneLine renderObject,
  ) => renderObject.maxHeight = maxHeight;
}

class _RenderCapOneLine extends RenderProxyBox {
  new(this._maxHeight);

  double _maxHeight;

  set maxHeight(double value) {
    if (value == _maxHeight) return;
    _maxHeight = value;
    markNeedsLayout();
  }

  /// The cap at [width]: [_maxHeight] plus the height the child gains over its
  /// one-line height at that width.
  double _capAt(RenderBox child, double width) {
    final oneLine = child.getMaxIntrinsicHeight(double.infinity);
    final wrapped = child.getMaxIntrinsicHeight(width);
    return _maxHeight + max(0.0, wrapped - oneLine);
  }

  BoxConstraints _capped(
    RenderBox child,
    BoxConstraints constraints,
  ) => constraints.copyWith(
    maxHeight: min(constraints.maxHeight, _capAt(child, constraints.maxWidth)),
    minHeight: min(constraints.minHeight, _capAt(child, constraints.maxWidth)),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      min(super.computeMinIntrinsicHeight(width), _capAt(child!, width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      min(super.computeMaxIntrinsicHeight(width), _capAt(child!, width));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child!.getDryLayout(_capped(child!, constraints));

  @override
  void performLayout() {
    child!.layout(_capped(child!, constraints), parentUsesSize: true);
    size = child!.size;
  }
}
