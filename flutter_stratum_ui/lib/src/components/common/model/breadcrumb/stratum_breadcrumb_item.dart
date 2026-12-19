import 'dart:ui' show VoidCallback;

import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_breadcrumb_item.freezed.dart';

/// One section of a breadcrumb.
///
/// [icon] draws before the label, sized and colored by the breadcrumb; a
/// [disabled] section dims. The last item is the page shown, so its
/// [onPressed] and [disabled] are ignored.
@valueModel
abstract class StratumBreadcrumbItem with _$StratumBreadcrumbItem {
  /// Creates a section that shows [label].
  @Assert('label.length > 0', 'StratumBreadcrumbItem.label must not be empty')
  const factory({
    required String label,
    VoidCallback? onPressed,
    Widget? icon,
    @Default(false) bool disabled,
  }) = _StratumBreadcrumbItem;
}
