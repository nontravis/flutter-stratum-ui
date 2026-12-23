import 'dart:ui' show VoidCallback;

import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_breadcrumb_item.freezed.dart';

/// One section of a breadcrumb.
///
/// [icon] draws before the label, sized and colored by the breadcrumb; a
/// [disabled] section dims. The last item is the page shown, so its
/// [onPressed] and [disabled] are ignored, unless the breadcrumb sets
/// `endsAtParent`.
///
/// An item with no [label] draws its [icon] alone and needs a [semanticLabel],
/// the name a screen reader reads for it.
@valueModel
abstract class StratumBreadcrumbItem with _$StratumBreadcrumbItem {
  /// Creates a section that shows [label], or [icon] alone with a
  /// [semanticLabel].
  @Assert(
    '(label != null && label.length > 0) || '
        '(icon != null && semanticLabel != null && semanticLabel.length > 0)',
    'StratumBreadcrumbItem.label must not be empty, or an icon needs a '
        'semanticLabel',
  )
  const factory({
    String? label,
    String? semanticLabel,
    VoidCallback? onPressed,
    Widget? icon,
    @Default(false) bool disabled,
  }) = _StratumBreadcrumbItem;
}
