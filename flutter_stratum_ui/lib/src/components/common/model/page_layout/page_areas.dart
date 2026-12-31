import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/page_areas.freezed.dart';

/// The page areas a notice places itself against, in global coordinates.
@valueModel
class PageAreas with _$PageAreas {
  const new({
    this.headerBottom,
    this.body,
    this.footerTop,
    this.bottomTop,
    this.left,
    this.snack,
    this.keepClear,
  });

  /// The header slot's global bottom; null with no header.
  final double? headerBottom;

  /// The body slot's global rect.
  final Rect? body;

  /// The footer slot's global top; null with no footer.
  final double? footerTop;

  /// The floating bottom slot's global rest top, gap below it left out;
  /// null with no bottom, and until its show motion ends.
  final double? bottomTop;

  /// The inline `left` pane's global rect; null below the drawer cut.
  final Rect? left;

  /// The page's resolved `PageLayoutStyle.snack`.
  final WidgetStyle? snack;

  /// The global rect of a part away from the page's edges that a bottom notice
  /// must not lie over; null with none.
  final Rect? keepClear;
}
