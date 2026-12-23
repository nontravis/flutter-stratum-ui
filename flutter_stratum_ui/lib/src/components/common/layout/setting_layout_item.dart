import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A settings row: a [title] with an optional [description] under it, and a
/// [body] slot for the one control it labels, on a row with side margins and
/// a bottom divider.
///
/// [layout] places the control against the label. The default
/// [SettingLayoutItemLayout.responsive] puts it beside the label while the
/// row's own width, not the window's, leaves room for both, and under the
/// label when it does not; the move happens in one frame. An unbounded width
/// takes the stacked arrangement.
///
/// The control stands at most 400 px wide unless [fillsWidth] is true, and
/// always fills the row under [SettingLayoutItemLayout.vertical]. The title
/// wraps at large text sizes and never ends in an ellipsis.
///
/// A screen reader reads the row as one node: the title, the control's role
/// and value, then the [description]. With [isRequired] a brand asterisk
/// follows the title and the node's label adds [requiredLabel], else the
/// built-in required label.
///
/// The description's default color measures under 4.5:1 in some themes; set
/// `customStyle.description` with a stronger color where that ratio is
/// needed.
///
/// [customStyle] merges over the theme look, so every field it sets wins.
class SettingLayoutItem extends StatelessWidget {
  const new({
    super.key,
    required this.title,
    this.description,
    required this.body,
    this.layout = SettingLayoutItemLayout.responsive,
    this.fillsWidth = false,
    this.isRequired = false,
    this.requiredLabel,
    this.customStyle,
  });

  /// The setting's name; wraps instead of truncating.
  final String title;

  /// What changing the setting does; null draws none.
  final String? description;

  /// The control this row labels.
  final Widget body;

  /// Where the control sits against the label.
  final SettingLayoutItemLayout layout;

  /// Whether the control fills its column instead of stopping at 400 px.
  final bool fillsWidth;

  /// Whether a brand asterisk follows the title and a screen reader says the
  /// required label with it.
  final bool isRequired;

  /// What a screen reader says for a required row; null says the built-in
  /// required label.
  final String? requiredLabel;

  /// The row box and text styles, merged over the theme look.
  final SettingLayoutItemStyle? customStyle;

  // MARK: - Constants

  static const double _labelMinWidth = 200;
  static const double _labelMaxWidth = 280;
  static const double _controlMinWidth = 240;
  static const double _controlMaxWidth = 400;
  static const double _columnGap = 20;
  static const double _stackGap = 8;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final style = _themeStyle(context).merge(customStyle);
    final description = this.description;
    return MergeSemantics(
      child: Semantics(
        label: _semanticLabel(context),
        hint: description,
        child: ContainerLayout(
          style: style.row,
          child: LayoutBuilder(
            builder: (context, constraints) =>
                _arrangement(constraints.maxWidth, _label(style), _control()),
          ),
        ),
      ),
    );
  }

  // MARK: - Helpers

  String _semanticLabel(BuildContext context) {
    if (!isRequired) return title;
    final required = requiredLabel ?? builtInLabelsOf(context).requiredMarker;
    return '$title, $required';
  }

  /// The theme look: the row's margins, padding, and bottom divider, and the
  /// three text styles.
  SettingLayoutItemStyle _themeStyle(BuildContext context) {
    final theme = context.theme;
    return SettingLayoutItemStyle(
      row: WidgetStyle(
        margin: SpaceDirectional.insetSymmetric(
          horizontal: theme.space.pageSpace,
        ),
        padding: SpaceDirectional.insetSymmetric(vertical: theme.space.xl),
        border: Border(
          bottom: BorderSide(color: theme.color.border.defaults.normal),
        ),
      ),
      title: StratumTextStyle.body.s16.medium.colorPrimary.build(context),
      description: StratumTextStyle.body.s14.regular.colorSecondary.build(
        context,
      ),
      requiredMark: StratumTextStyle.body.s16.medium.colorBrandPrimary.build(
        context,
      ),
    );
  }

  /// The title and description, excluded from semantics since the row's own
  /// node carries them.
  Widget _label(SettingLayoutItemStyle style) {
    final description = this.description;
    return ExcludeSemantics(
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(
              text: title,
              style: style.title,
              children: [
                if (isRequired) TextSpan(text: ' *', style: style.requiredMark),
              ],
            ),
          ),
          if (description != null) Text(description, style: style.description),
        ],
      ),
    );
  }

  /// The control, capped and left aligned unless [fillsWidth] or the
  /// vertical layout lets it take its whole column.
  Widget _control() {
    if (fillsWidth || layout == SettingLayoutItemLayout.vertical) return body;
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _controlMaxWidth),
        child: body,
      ),
    );
  }

  /// [label] and [control] side by side or stacked, by [layout] and the
  /// content width [width].
  Widget _arrangement(double width, Widget label, Widget control) {
    final isBounded = width.isFinite;
    final isBeside =
        isBounded &&
        switch (layout) {
          SettingLayoutItemLayout.horizontal => true,
          SettingLayoutItemLayout.vertical => false,
          SettingLayoutItemLayout.responsive =>
            width >= _labelMinWidth + _columnGap + _controlMinWidth,
        };
    if (!isBeside) {
      return ColumnLayout(
        gap: _stackGap,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: isBounded
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        children: [label, control],
      );
    }
    final isHorizontal = layout == SettingLayoutItemLayout.horizontal;
    return RowLayout(
      gap: _columnGap,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isHorizontal)
          Expanded(child: label)
        else
          SizedBox(
            width: clampDouble(width / 3, _labelMinWidth, _labelMaxWidth),
            child: label,
          ),
        Expanded(flex: isHorizontal ? 2 : 1, child: control),
      ],
    );
  }
}
