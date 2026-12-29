// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_pie_slice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumPieSlice {


/// Create a copy of StratumPieSlice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumPieSliceCopyWith<StratumPieSlice> get copyWith => _$StratumPieSliceCopyWithImpl<StratumPieSlice>(this as StratumPieSlice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumPieSlice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumPieSlice&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&const DeepCollectionEquality().equals(other.parts, _this.parts));
}


@override
int get hashCode {
  final _this = this as StratumPieSlice;
  return Object.hash(runtimeType,_this.label,_this.value,_this.color,_this.icon,const DeepCollectionEquality().hash(_this.parts));
}

@override
String toString() {
  final _this = this as StratumPieSlice;
  return 'StratumPieSlice(label: ${_this.label}, value: ${_this.value}, color: ${_this.color}, icon: ${_this.icon}, parts: ${_this.parts})';
}


}

/// @nodoc
abstract mixin class $StratumPieSliceCopyWith<$Res>  {
  factory $StratumPieSliceCopyWith(StratumPieSlice value, $Res Function(StratumPieSlice) _then) = _$StratumPieSliceCopyWithImpl;
@useResult
$Res call({
 String label, num value, ColorEnum color, Widget? icon, List<StratumChartPart> parts
});




}
/// @nodoc
class _$StratumPieSliceCopyWithImpl<$Res>
    implements $StratumPieSliceCopyWith<$Res> {
  _$StratumPieSliceCopyWithImpl(this._self, this._then);

  final StratumPieSlice _self;
  final $Res Function(StratumPieSlice) _then;

/// Create a copy of StratumPieSlice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,Object? color = null,Object? icon = freezed,Object? parts = null,}) {
  return _then(StratumPieSlice(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as num,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as ColorEnum,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as Widget?,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<StratumChartPart>,
  ));
}

}



// dart format on
