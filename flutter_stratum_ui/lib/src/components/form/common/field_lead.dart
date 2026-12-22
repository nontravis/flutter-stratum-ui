import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// The Icon step of the lead of a field that draws at [fieldStep].
///
/// The large, huge, and extra huge fields resolve to the large size, which
/// takes the medium step; medium takes small; small, tiny, and extra tiny take
/// tiny.
///
/// Internal: no barrel exports this file.
WidgetSize fieldLeadStep(WidgetSize fieldStep) => switch (fieldStep) {
  WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => .medium,
  WidgetSize.medium => .small,
  WidgetSize.small || WidgetSize.tiny || WidgetSize.extraTiny => .tiny,
};

/// The side of the lead of a field that draws at [fieldStep], in logical px.
///
/// Internal: no barrel exports this file.
double fieldLeadSide(WidgetSize fieldStep) =>
    StratumIconMetrics.of(fieldLeadStep(fieldStep)).side;

/// The decorative icon a field draws before its text, sized to the field.
///
/// A ghost glyph takes the secondary icon color; every other lead keeps its
/// Icon colors. [opacity] below 1 fades the lead as a part of the field.
///
/// Internal: no barrel exports this file.
class FieldLead extends StatelessWidget {
  const new({
    super.key,
    required this.content,
    required this.fieldStep,
    this.opacity = 1,
    required this.style,
  });

  /// What the lead shows.
  final StratumIconContent content;

  /// The size the field draws at.
  final WidgetSize fieldStep;

  /// The share of the lead's color that shows, from 0 to 1.
  final double opacity;

  /// How the lead draws its box.
  final StratumIconStyle style;

  @override
  Widget build(BuildContext context) {
    final isGhostGlyph =
        content is StratumIconGlyph && style == StratumIconStyle.ghost;
    final icon = StratumIcon.decorative(
      content: content,
      style: style,
      size: fieldLeadStep(fieldStep),
      customStyle: isGhostGlyph
          ? StratumIconCustomStyle(
              foreground: StratumTheme.of(context)
                  .color
                  .icon
                  .defaults
                  .secondary,
            )
          : null,
    );
    return opacity < 1 ? Opacity(opacity: opacity, child: icon) : icon;
  }
}
