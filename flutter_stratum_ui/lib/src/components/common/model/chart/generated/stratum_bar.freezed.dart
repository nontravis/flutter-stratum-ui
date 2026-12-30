// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_bar.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumBar {


/// Create a copy of StratumBar
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumBarCopyWith<StratumBar> get copyWith => _$StratumBarCopyWithImpl<StratumBar>(this as StratumBar, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumBar;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumBar&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.downValue, _this.downValue) || other.downValue == _this.downValue)&&(identical(other.downColor, _this.downColor) || other.downColor == _this.downColor));
}


@override
int get hashCode {
  final _this = this as StratumBar;
  return Object.hash(runtimeType,_this.label,_this.value,_this.color,_this.downValue,_this.downColor);
}

@override
String toString() {
  final _this = this as StratumBar;
  return 'StratumBar(label: ${_this.label}, value: ${_this.value}, color: ${_this.color}, downValue: ${_this.downValue}, downColor: ${_this.downColor})';
}


}

/// @nodoc
abstract mixin class $StratumBarCopyWith<$Res>  {
  factory $StratumBarCopyWith(StratumBar value, $Res Function(StratumBar) _then) = _$StratumBarCopyWithImpl;
@useResult
$Res call({
 String label, num value, ColorEnum? color, num? downValue, ColorEnum? downColor
});




}
/// @nodoc
class _$StratumBarCopyWithImpl<$Res>
    implements $StratumBarCopyWith<$Res> {
  _$StratumBarCopyWithImpl(this._self, this._then);

  final StratumBar _self;
  final $Res Function(StratumBar) _then;

/// Create a copy of StratumBar
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,Object? color = freezed,Object? downValue = freezed,Object? downColor = freezed,}) {
  return _then(StratumBar(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as num,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as ColorEnum?,downValue: freezed == downValue ? _self.downValue : downValue // ignore: cast_nullable_to_non_nullable
as num?,downColor: freezed == downColor ? _self.downColor : downColor // ignore: cast_nullable_to_non_nullable
as ColorEnum?,
  ));
}

}



// dart format on
