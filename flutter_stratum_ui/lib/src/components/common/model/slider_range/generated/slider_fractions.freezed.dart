// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../slider_fractions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SliderFractions {


/// Create a copy of SliderFractions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SliderFractionsCopyWith<SliderFractions> get copyWith => _$SliderFractionsCopyWithImpl<SliderFractions>(this as SliderFractions, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SliderFractions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SliderFractions&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}


@override
int get hashCode {
  final _this = this as SliderFractions;
  return Object.hash(runtimeType,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as SliderFractions;
  return 'SliderFractions(start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $SliderFractionsCopyWith<$Res>  {
  factory $SliderFractionsCopyWith(SliderFractions value, $Res Function(SliderFractions) _then) = _$SliderFractionsCopyWithImpl;
@useResult
$Res call({
 double start, double end
});




}
/// @nodoc
class _$SliderFractionsCopyWithImpl<$Res>
    implements $SliderFractionsCopyWith<$Res> {
  _$SliderFractionsCopyWithImpl(this._self, this._then);

  final SliderFractions _self;
  final $Res Function(SliderFractions) _then;

/// Create a copy of SliderFractions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,}) {
  return _then(SliderFractions(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as double,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



// dart format on
