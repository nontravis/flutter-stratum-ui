import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_avatar_overflow_button_metrics.freezed.dart';

/// The lengths of one avatar overflow button step, in logical px.
///
/// [StratumAvatarOverflowButtonMetrics.of] gives the Figma step of a widget
/// size; a `copyWith` of it passed as one button's `metrics` retunes that
/// button alone. The border width and the corner radius are not here: they
/// follow the theme's tokens. The text color is not either: it is the theme's
/// secondary text color.
@valueModel
abstract class StratumAvatarOverflowButtonMetrics
    with _$StratumAvatarOverflowButtonMetrics {
  const factory({
    /// The side of the circle, the side of the avatars it sits among.
    required double side,

    /// The count's text style, regular weight, before its color.
    required StratumTextStyle textStyle,
  }) = _StratumAvatarOverflowButtonMetrics;

  const new _();

  /// The step of [size]; the undrawn extra tiny size takes the tiny step.
  static StratumAvatarOverflowButtonMetrics of(WidgetSize size) =>
      switch (size) {
        WidgetSize.extraTiny => _tiny,
        WidgetSize.tiny => _tiny,
        WidgetSize.small => _small,
        WidgetSize.medium => _medium,
        WidgetSize.large => _large,
        WidgetSize.huge => _huge,
        WidgetSize.extraHuge => _extraHuge,
      };

  static final _tiny = StratumAvatarOverflowButtonMetrics(
    side: 16,
    textStyle: StratumTextStyle.body.s12.regular,
  );

  static final _small = StratumAvatarOverflowButtonMetrics(
    side: 24,
    textStyle: StratumTextStyle.body.s12.regular,
  );

  static final _medium = StratumAvatarOverflowButtonMetrics(
    side: 32,
    textStyle: StratumTextStyle.body.s14.regular,
  );

  static final _large = StratumAvatarOverflowButtonMetrics(
    side: 48,
    textStyle: StratumTextStyle.body.s14.regular,
  );

  static final _huge = StratumAvatarOverflowButtonMetrics(
    side: 64,
    textStyle: StratumTextStyle.body.s14.regular,
  );

  static final _extraHuge = StratumAvatarOverflowButtonMetrics(
    side: 96,
    textStyle: StratumTextStyle.body.s14.regular,
  );
}
