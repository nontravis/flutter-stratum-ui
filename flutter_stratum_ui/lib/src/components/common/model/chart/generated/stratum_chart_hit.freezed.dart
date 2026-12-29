// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chart_hit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChartHit {


/// Create a copy of StratumChartHit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartHitCopyWith<StratumChartHit> get copyWith => _$StratumChartHitCopyWithImpl<StratumChartHit>(this as StratumChartHit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChartHit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartHit&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.label, _this.label) || other.label == _this.label)&&const DeepCollectionEquality().equals(other.values, _this.values));
}


@override
int get hashCode {
  final _this = this as StratumChartHit;
  return Object.hash(runtimeType,_this.place,_this.date,_this.label,const DeepCollectionEquality().hash(_this.values));
}

@override
String toString() {
  final _this = this as StratumChartHit;
  return 'StratumChartHit(place: ${_this.place}, date: ${_this.date}, label: ${_this.label}, values: ${_this.values})';
}


}

/// @nodoc
abstract mixin class $StratumChartHitCopyWith<$Res>  {
  factory $StratumChartHitCopyWith(StratumChartHit value, $Res Function(StratumChartHit) _then) = _$StratumChartHitCopyWithImpl;
@useResult
$Res call({
 StratumChartPlace place, List<StratumChartHitValue> values, DateTime? date, String? label
});


$StratumChartPlaceCopyWith<$Res> get place;

}
/// @nodoc
class _$StratumChartHitCopyWithImpl<$Res>
    implements $StratumChartHitCopyWith<$Res> {
  _$StratumChartHitCopyWithImpl(this._self, this._then);

  final StratumChartHit _self;
  final $Res Function(StratumChartHit) _then;

/// Create a copy of StratumChartHit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? place = null,Object? values = null,Object? date = freezed,Object? label = freezed,}) {
  return _then(StratumChartHit(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as StratumChartPlace,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as List<StratumChartHitValue>,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of StratumChartHit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumChartPlaceCopyWith<$Res> get place {
  
  return $StratumChartPlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}
}



// dart format on
