import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_breadcrumb_separator.freezed.dart';

/// The mark a breadcrumb draws between two sections.
@valueModel
sealed class StratumBreadcrumbSeparator with _$StratumBreadcrumbSeparator {
  /// A right-pointing caret that points left under right-to-left text.
  const factory arrow() = StratumBreadcrumbArrow;

  /// A slash, in the style of a text separator.
  const factory slash() = StratumBreadcrumbSlash;

  /// The caller's [mark], in the style of a text separator.
  @Assert(
    'mark.length > 0',
    'StratumBreadcrumbSeparator.mark must not be empty',
  )
  const factory text(String mark) = StratumBreadcrumbText;
}
