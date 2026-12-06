// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_line_series.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumLineSeries {


/// Create a copy of StratumLineSeries
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumLineSeriesCopyWith<StratumLineSeries> get copyWith => _$StratumLineSeriesCopyWithImpl<StratumLineSeries>(this as StratumLineSeries, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumLineSeries;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumLineSeries&&const DeepCollectionEquality().equals(other.points, _this.points)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.showArea, _this.showArea) || other.showArea == _this.showArea)&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as StratumLineSeries;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.points),_this.color,_this.showArea,_this.label);
}

@override
String toString() {
  final _this = this as StratumLineSeries;
  return 'StratumLineSeries(points: ${_this.points}, color: ${_this.color}, showArea: ${_this.showArea}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $StratumLineSeriesCopyWith<$Res>  {
  factory $StratumLineSeriesCopyWith(StratumLineSeries value, $Res Function(StratumLineSeries) _then) = _$StratumLineSeriesCopyWithImpl;
@useResult
$Res call({
 List<StratumLinePoint> points, ColorEnum color, bool showArea, String? label
});




}
/// @nodoc
class _$StratumLineSeriesCopyWithImpl<$Res>
    implements $StratumLineSeriesCopyWith<$Res> {
  _$StratumLineSeriesCopyWithImpl(this._self, this._then);

  final StratumLineSeries _self;
  final $Res Function(StratumLineSeries) _then;

/// Create a copy of StratumLineSeries
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? points = null,Object? color = null,Object? showArea = null,Object? label = freezed,}) {
  return _then(StratumLineSeries(
points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<StratumLinePoint>,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as ColorEnum,showArea: null == showArea ? _self.showArea : showArea // ignore: cast_nullable_to_non_nullable
as bool,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



// dart format on
