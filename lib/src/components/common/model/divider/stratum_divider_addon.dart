import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_caption_place.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_divider_addon.freezed.dart';

/// Something a divider shows on its line.
@valueModel
sealed class StratumDividerAddon with _$StratumDividerAddon {
  /// A [text] caption at [place], with the line on its open sides.
  const factory caption(
    String text, {
    @Default(StratumDividerCaptionPlace.center)
    StratumDividerCaptionPlace place,
  }) = StratumDividerCaption;

  /// The caller's [child] at the center, unwrapped, with the line on both
  /// sides; it keeps its own size, tap, and label.
  const factory slot(Widget child) = StratumDividerSlot;
}
