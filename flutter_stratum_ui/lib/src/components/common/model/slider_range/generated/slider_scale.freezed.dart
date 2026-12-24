// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../slider_scale.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SliderScale {


/// Create a copy of SliderScale
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SliderScaleCopyWith<SliderScale> get copyWith => _$SliderScaleCopyWithImpl<SliderScale>(this as SliderScale, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SliderScale;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SliderScale&&(identical(other.min, _this.min) || other.min == _this.min)&&(identical(other.max, _this.max) || other.max == _this.max)&&(identical(other.step, _this.step) || other.step == _this.step));
}


@override
int get hashCode {
  final _this = this as SliderScale;
  return Object.hash(runtimeType,_this.min,_this.max,_this.step);
}

@override
String toString() {
  final _this = this as SliderScale;
  return 'SliderScale(min: ${_this.min}, max: ${_this.max}, step: ${_this.step})';
}


}

/// @nodoc
abstract mixin class $SliderScaleCopyWith<$Res>  {
  factory $SliderScaleCopyWith(SliderScale value, $Res Function(SliderScale) _then) = _$SliderScaleCopyWithImpl;
@useResult
$Res call({
 double min, double max, double? step
});




}
/// @nodoc
class _$SliderScaleCopyWithImpl<$Res>
    implements $SliderScaleCopyWith<$Res> {
  _$SliderScaleCopyWithImpl(this._self, this._then);

  final SliderScale _self;
  final $Res Function(SliderScale) _then;

/// Create a copy of SliderScale
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? min = null,Object? max = null,Object? step = freezed,}) {
  return _then(SliderScale(
min: null == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as double,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as double,step: freezed == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}



// dart format on
