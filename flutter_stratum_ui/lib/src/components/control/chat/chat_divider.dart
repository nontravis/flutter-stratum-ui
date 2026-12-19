import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/date_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_divider/stratum_chat_divider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The space between the badge and each side line in logical px.
const double _gap = 8;

/// Marks where a day starts in a chat thread: a short label in a badge, with
/// a thin line on each side.
///
/// Also called: Day separator, Date divider.
///
/// Words the [day] itself, the same way in every chat: "Today" when [day] is
/// on the same calendar day as [now], "Yesterday" for the day before, and
/// otherwise a short date with the month name, in English or Thai by the
/// locale. Both days read in local time. A [label] replaces that word.
///
/// The row fills the width its parent gives and is 40 px tall at the normal
/// text size; a long label wraps in the badge as the text grows.
///
/// ## Use when
///
/// - Messages in a thread group by day and the reader needs to see where each
///   group starts
///
/// ## Don't use when
///
/// - Separating sections outside a chat thread; use the horizontal divider
///   instead
///
/// ## Accessibility
///
/// - The label is one node in reading order, so a screen reader announces
///   where the day changes; the side lines add no node
/// - The label carries the meaning, never the lines
class StratumChatDivider extends StratumStatelessWidget {
  const new({
    super.key,
    required this.day,
    this.now,
    this.showDivider = true,
    this.label,
    this.customStyle,
  }) : assert(label != '', 'A StratumChatDivider label must not be empty.');

  /// The day the divider starts, read in local time.
  final DateTime day;

  /// The moment "today" and "yesterday" count from; null reads the clock.
  final DateTime? now;

  /// Whether the two side lines show beside the label.
  final bool showDivider;

  /// The label in place of the built-in word or short date; null words the
  /// [day].
  final String? label;

  /// The divider's own colors over the theme's, field by field.
  final StratumChatDividerCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final text = label ?? dayLabelOf(context, day, now: now);
    final line = customStyle?.lineColor;
    return LayoutBuilder(
      builder: (context, constraints) {
        final lines = showDivider && constraints.hasBoundedWidth;
        return RowLayout(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: _gap,
          style: WidgetStyle(
            padding: EdgeInsets.symmetric(vertical: theme.space.xs2),
          ),
          children: [
            if (lines) Expanded(child: _line(line)),
            ContainerLayout(
              style: WidgetStyle(maxWidth: _badgeReach(constraints, lines)),
              child: _badge(text),
            ),
            if (lines) Expanded(child: _line(line)),
          ],
        );
      },
    );
  }

  /// The widest the badge may grow: the row less the two gaps while the
  /// lines show, so the badge sizes first, the lines take what it leaves, and
  /// a long label wraps rather than overflows; null for an unbounded row.
  double? _badgeReach(BoxConstraints constraints, bool lines) {
    if (!constraints.hasBoundedWidth) return null;
    return math.max(
      0,
      lines ? constraints.maxWidth - 2 * _gap : constraints.maxWidth,
    );
  }

  Widget _line(Color? color) => StratumDivider(
    customStyle: color == null ? null : WidgetStyle(backgroundColor: color),
  );

  Widget _badge(String text) => Semantics(
    container: true,
    label: text,
    excludeSemantics: true,
    child: StratumBadge(
      label: text,
      variant: StratumBadgeVariant.outline,
      color: StratumBadgeColor.black,
      size: WidgetSize.large,
      customStyle: customStyle?.labelColor == null
          ? null
          : StratumChipStyle(labelColor: customStyle!.labelColor),
    ),
  );
}
