import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:meta/meta.dart';

/// What a failed media player shows in place of its controls: the message and,
/// where a new try can help, a button with the Retry word, which goes under the
/// message where both do not fit one line; else a warning mark, then the
/// message.
///
/// Internal: no barrel exports this file.
@internal
class MediaFailureLine extends StatelessWidget {
  const new({
    super.key,
    required this.message,
    required this.messageStyle,
    required this.retryLabel,
    required this.onRetry,
    required this.size,
    required this.gap,
  });

  // MARK: - Properties

  final String message;

  /// The style of the message; its color also paints the warning mark.
  final TextStyle messageStyle;

  final String retryLabel;

  /// Loads the clip again; null where that can not help.
  final Future<void> Function()? onRetry;

  /// The step of the player's buttons, which keeps its drawn height.
  final WidgetSize size;

  final double gap;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    // Android reads the failure from the live region of the player.
    final text = ExcludeSemantics(
      excluding: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
      child: Text(message, style: messageStyle),
    );
    if (retry == null) {
      final metrics = StratumIconButtonMetrics.of(size);
      return RowLayout(
        gap: gap,
        children: [
          ContainerLayout(
            style: WidgetStyle(
              width: metrics.side,
              height: metrics.side,
              alignment: Alignment.center,
            ),
            child: Icon(
              PhosphorIconsFill.warningCircle,
              size: metrics.glyphSide,
              color: messageStyle.color,
            ),
          ),
          Expanded(child: text),
        ],
      );
    }
    final space = StratumTheme.of(context).space.xs2;
    // The box keeps its drawn height, and the hit area still grows.
    return ButtonBarScope(
      tapTargetSize: TapTargetSize.hitOnly,
      child: WrapLayout(
        gap: space,
        runAlignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsetsDirectional.only(start: space),
            ),
            child: text,
          ),
          StratumButton(
            label: retryLabel,
            size: size,
            onPressed: () => unawaited(retry()),
          ),
        ],
      ),
    );
  }
}
