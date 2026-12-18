import 'dart:math';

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
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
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
    required this.metrics,
  }) : _right = null;

  /// The item after the value.
  const new right(
    StratumTextInputRightItem this._right, {
    super.key,
    required this.step,
    required this.boxHeight,
    this.isBanded = false,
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
        StratumTextInputLeftPrefix(:final text) => Padding(
          padding: EdgeInsetsDirectional.only(end: metrics.affixPadding),
          child: _buildAffix(context, text, isPrefix: true),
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
      StratumTextInputRightSuffix(:final text) => _buildAffix(
        context,
        text,
        isPrefix: false,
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
    return _centered(
      Padding(
        padding: EdgeInsets.all(inset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: buttonHeight + _labelGrowth(context),
          ),
          child: FieldTarget(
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
          ),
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
