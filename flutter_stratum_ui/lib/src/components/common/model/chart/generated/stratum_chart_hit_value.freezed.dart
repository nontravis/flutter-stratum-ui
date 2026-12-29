// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chart_hit_value.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChartHitValue {


/// Create a copy of StratumChartHitValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartHitValueCopyWith<StratumChartHitValue> get copyWith => _$StratumChartHitValueCopyWithImpl<StratumChartHitValue>(this as StratumChartHitValue, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChartHitValue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartHitValue&&(identical(other.seriesIndex, _this.seriesIndex) || other.seriesIndex == _this.seriesIndex)&&(identical(other.seriesLabel, _this.seriesLabel) || other.seriesLabel == _this.seriesLabel)&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.change, _this.change) || other.change == _this.change)&&(identical(other.share, _this.share) || other.share == _this.share));
}


@override
int get hashCode {
  final _this = this as StratumChartHitValue;
  return Object.hash(runtimeType,_this.seriesIndex,_this.seriesLabel,_this.index,_this.value,_this.color,_this.change,_this.share);
}

@override
String toString() {
  final _this = this as StratumChartHitValue;
  return 'StratumChartHitValue(seriesIndex: ${_this.seriesIndex}, seriesLabel: ${_this.seriesLabel}, index: ${_this.index}, value: ${_this.value}, color: ${_this.color}, change: ${_this.change}, share: ${_this.share})';
}


}

/// @nodoc
abstract mixin class $StratumChartHitValueCopyWith<$Res>  {
  factory $StratumChartHitValueCopyWith(StratumChartHitValue value, $Res Function(StratumChartHitValue) _then) = _$StratumChartHitValueCopyWithImpl;
@useResult
$Res call({
 int seriesIndex, int index, num value, ColorEnum color, String? seriesLabel, double? change, double? share
});




}
/// @nodoc
class _$StratumChartHitValueCopyWithImpl<$Res>
    implements $StratumChartHitValueCopyWith<$Res> {
  _$StratumChartHitValueCopyWithImpl(this._self, this._then);

  final StratumChartHitValue _self;
  final $Res Function(StratumChartHitValue) _then;

/// Create a copy of StratumChartHitValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seriesIndex = null,Object? index = null,Object? value = null,Object? color = null,Object? seriesLabel = freezed,Object? change = freezed,Object? share = freezed,}) {
  return _then(StratumChartHitValue(
seriesIndex: null == seriesIndex ? _self.seriesIndex : seriesIndex // ignore: cast_nullable_to_non_nullable
as int,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as num,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as ColorEnum,seriesLabel: freezed == seriesLabel ? _self.seriesLabel : seriesLabel // ignore: cast_nullable_to_non_nullable
as String?,change: freezed == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as double?,share: freezed == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}



// dart format on
