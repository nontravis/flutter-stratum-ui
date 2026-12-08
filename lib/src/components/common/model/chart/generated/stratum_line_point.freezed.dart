// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_line_point.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumLinePoint {


/// Create a copy of StratumLinePoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumLinePointCopyWith<StratumLinePoint> get copyWith => _$StratumLinePointCopyWithImpl<StratumLinePoint>(this as StratumLinePoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumLinePoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumLinePoint&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.value, _this.value) || other.value == _this.value));
}


@override
int get hashCode {
  final _this = this as StratumLinePoint;
  return Object.hash(runtimeType,_this.date,_this.value);
}

@override
String toString() {
  final _this = this as StratumLinePoint;
  return 'StratumLinePoint(date: ${_this.date}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $StratumLinePointCopyWith<$Res>  {
  factory $StratumLinePointCopyWith(StratumLinePoint value, $Res Function(StratumLinePoint) _then) = _$StratumLinePointCopyWithImpl;
@useResult
$Res call({
 DateTime date, num value
});




}
/// @nodoc
class _$StratumLinePointCopyWithImpl<$Res>
    implements $StratumLinePointCopyWith<$Res> {
  _$StratumLinePointCopyWithImpl(this._self, this._then);

  final StratumLinePoint _self;
  final $Res Function(StratumLinePoint) _then;

/// Create a copy of StratumLinePoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? value = null,}) {
  return _then(StratumLinePoint(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}



// dart format on
