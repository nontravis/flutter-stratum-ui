// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chart_point_label.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChartPointLabel {


/// Create a copy of StratumChartPointLabel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartPointLabelCopyWith<StratumChartPointLabel> get copyWith => _$StratumChartPointLabelCopyWithImpl<StratumChartPointLabel>(this as StratumChartPointLabel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChartPointLabel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartPointLabel&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.color, _this.color) || other.color == _this.color));
}


@override
int get hashCode {
  final _this = this as StratumChartPointLabel;
  return Object.hash(runtimeType,_this.text,_this.color);
}

@override
String toString() {
  final _this = this as StratumChartPointLabel;
  return 'StratumChartPointLabel(text: ${_this.text}, color: ${_this.color})';
}


}

/// @nodoc
abstract mixin class $StratumChartPointLabelCopyWith<$Res>  {
  factory $StratumChartPointLabelCopyWith(StratumChartPointLabel value, $Res Function(StratumChartPointLabel) _then) = _$StratumChartPointLabelCopyWithImpl;
@useResult
$Res call({
 String text, StratumTrendColor color
});




}
/// @nodoc
class _$StratumChartPointLabelCopyWithImpl<$Res>
    implements $StratumChartPointLabelCopyWith<$Res> {
  _$StratumChartPointLabelCopyWithImpl(this._self, this._then);

  final StratumChartPointLabel _self;
  final $Res Function(StratumChartPointLabel) _then;

/// Create a copy of StratumChartPointLabel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? color = null,}) {
  return _then(StratumChartPointLabel(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as StratumTrendColor,
  ));
}

}



// dart format on
