import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_body.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The layout a notice draws in the Figma look: a compact one with any part
/// beside its message, inert or not, or along a screen edge, draws as the
/// inline row.
StratumToastLayout drawnToastLayout({
  required StratumToastLayout layout,
  required StratumToastPlacement placement,
  required String? title,
  required StratumButton? primaryButton,
  required StratumButton? secondaryButton,
  required StratumLinkText? link,
}) {
  final hasParts =
      title != null ||
      primaryButton != null ||
      secondaryButton != null ||
      link != null;
  return layout == StratumToastLayout.compact &&
          (hasParts || placement is StratumToastSolid)
      ? StratumToastLayout.inline
      : layout;
}

/// How a notice handed to a look draws.
extension ToastNoticeShape on StratumToastNotice {
  /// The layout the Figma look draws this notice in.
  StratumToastLayout get drawnLayout => drawnToastLayout(
    layout: layout,
    placement: placement,
    title: title,
    primaryButton: primaryButton,
    secondaryButton: secondaryButton,
    link: link,
  );
}

/// The radius a float notice rests at, before any screen corner: a pill's is
/// half the height of its one-line form, so a wrapped one keeps it. A pill's
/// height follows the padding, height, and least height of the app-wide notice
/// style, [pageSnack], and [customStyle].
double toastRadiusOf(
  BuildContext context, {
  required StratumToastLayout drawn,
  required WidgetSize size,
  required bool isBusy,
  required WidgetStyle? pageSnack,
  required WidgetStyle? customStyle,
}) {
  final theme = context.theme;
  if (drawn != StratumToastLayout.compact) {
    return StratumToastMetrics.radiusOf(theme, drawn, size);
  }
  final lineBox = toastLineBoxOf(theme, drawn);
  final textLine =
      firstLineHeightOf(
        context,
        StratumTextStyle.body.s14.regular.build(context),
      ) +
      2 * toastTextPaddingOf(theme, drawn);
  // The close button sits on the first row, its tap target included.
  final firstRow = isBusy
      ? [
          lineBox,
          StratumModalCloseButtonMetrics.of(WidgetSize.small).side,
          TapTargetSize.currentMinimum.height,
        ].reduce(math.max)
      : lineBox;
  // The first line box centers on that row, so a taller line runs below it.
  final content = math.max(
    firstRow,
    (firstRow - lineBox) / 2 + math.max(lineBox, textLine),
  );
  final style =
      WidgetStyle(
            padding: toastPillPaddingOf(theme, size),
            minHeight: StratumToastMetrics.of(drawn, size).minHeight,
          )
          .merge(
            StratumComponentDefaults.partsOf<WidgetStyle>(
              context,
              StratumToastHost,
            ),
          )
          .merge(pageSnack)
          .merge(customStyle)
          .resolvedIn(context);
  final height = math.max(
    style.minHeight ?? 0,
    style.height ??
        content + (style.padding?.resolve(TextDirection.ltr).vertical ?? 0),
  );
  return math.min(theme.radius.full, height / 2);
}

/// The height of the first line box of an inline row or a pill, which the
/// icon box fills.
double toastLineBoxOf(StratumTheme theme, StratumToastLayout drawn) =>
    drawn == StratumToastLayout.compact ? theme.space.xl : theme.space.xl3;

/// The space above and below the text inside that line box.
double toastTextPaddingOf(StratumTheme theme, StratumToastLayout drawn) =>
    drawn == StratumToastLayout.compact ? theme.space.zero : theme.space.xs4;

/// The Figma padding of the pill at [size].
EdgeInsetsGeometry toastPillPaddingOf(StratumTheme theme, WidgetSize size) {
  final space = theme.space;
  return StratumToastMetrics.isMediumStep(size)
      ? SpaceDirectional.insetOnly(
          start: space.sm,
          top: space.xs2,
          end: space.sm,
          bottom: space.xs2,
        )
      : SpaceDirectional.insetAll(space.sm);
}
