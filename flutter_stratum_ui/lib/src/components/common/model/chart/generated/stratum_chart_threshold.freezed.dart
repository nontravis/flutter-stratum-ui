// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chart_threshold.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChartThreshold {


/// Create a copy of StratumChartThreshold
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartThresholdCopyWith<StratumChartThreshold> get copyWith => _$StratumChartThresholdCopyWithImpl<StratumChartThreshold>(this as StratumChartThreshold, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChartThreshold;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartThreshold&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.color, _this.color) || other.color == _this.color));
}


@override
int get hashCode {
  final _this = this as StratumChartThreshold;
  return Object.hash(runtimeType,_this.value,_this.label,_this.color);
}

@override
String toString() {
  final _this = this as StratumChartThreshold;
  return 'StratumChartThreshold(value: ${_this.value}, label: ${_this.label}, color: ${_this.color})';
}


}

/// @nodoc
abstract mixin class $StratumChartThresholdCopyWith<$Res>  {
  factory $StratumChartThresholdCopyWith(StratumChartThreshold value, $Res Function(StratumChartThreshold) _then) = _$StratumChartThresholdCopyWithImpl;
@useResult
$Res call({
 num value, String? label, StratumChartThresholdColor color
});




}
/// @nodoc
class _$StratumChartThresholdCopyWithImpl<$Res>
    implements $StratumChartThresholdCopyWith<$Res> {
  _$StratumChartThresholdCopyWithImpl(this._self, this._then);

  final StratumChartThreshold _self;
  final $Res Function(StratumChartThreshold) _then;

/// Create a copy of StratumChartThreshold
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? label = freezed,Object? color = null,}) {
  return _then(StratumChartThreshold(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as num,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as StratumChartThresholdColor,
  ));
}

}



// dart format on
