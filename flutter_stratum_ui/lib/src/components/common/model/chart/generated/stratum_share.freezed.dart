// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_share.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumShare {


/// Create a copy of StratumShare
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumShareCopyWith<StratumShare> get copyWith => _$StratumShareCopyWithImpl<StratumShare>(this as StratumShare, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumShare;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShare&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.color, _this.color) || other.color == _this.color)&&const DeepCollectionEquality().equals(other.parts, _this.parts));
}


@override
int get hashCode {
  final _this = this as StratumShare;
  return Object.hash(runtimeType,_this.label,_this.value,_this.color,const DeepCollectionEquality().hash(_this.parts));
}

@override
String toString() {
  final _this = this as StratumShare;
  return 'StratumShare(label: ${_this.label}, value: ${_this.value}, color: ${_this.color}, parts: ${_this.parts})';
}


}

/// @nodoc
abstract mixin class $StratumShareCopyWith<$Res>  {
  factory $StratumShareCopyWith(StratumShare value, $Res Function(StratumShare) _then) = _$StratumShareCopyWithImpl;
@useResult
$Res call({
 String label, num value, ColorEnum color, List<StratumChartPart> parts
});




}
/// @nodoc
class _$StratumShareCopyWithImpl<$Res>
    implements $StratumShareCopyWith<$Res> {
  _$StratumShareCopyWithImpl(this._self, this._then);

  final StratumShare _self;
  final $Res Function(StratumShare) _then;

/// Create a copy of StratumShare
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,Object? color = null,Object? parts = null,}) {
  return _then(StratumShare(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as num,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as ColorEnum,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<StratumChartPart>,
  ));
}

}



// dart format on
