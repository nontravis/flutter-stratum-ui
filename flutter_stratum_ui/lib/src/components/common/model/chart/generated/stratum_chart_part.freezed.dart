// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chart_part.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChartPart {


/// Create a copy of StratumChartPart
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartPartCopyWith<StratumChartPart> get copyWith => _$StratumChartPartCopyWithImpl<StratumChartPart>(this as StratumChartPart, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChartPart;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartPart&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value)&&const DeepCollectionEquality().equals(other.parts, _this.parts));
}


@override
int get hashCode {
  final _this = this as StratumChartPart;
  return Object.hash(runtimeType,_this.label,_this.value,const DeepCollectionEquality().hash(_this.parts));
}

@override
String toString() {
  final _this = this as StratumChartPart;
  return 'StratumChartPart(label: ${_this.label}, value: ${_this.value}, parts: ${_this.parts})';
}


}

/// @nodoc
abstract mixin class $StratumChartPartCopyWith<$Res>  {
  factory $StratumChartPartCopyWith(StratumChartPart value, $Res Function(StratumChartPart) _then) = _$StratumChartPartCopyWithImpl;
@useResult
$Res call({
 String label, num value, List<StratumChartPart> parts
});




}
/// @nodoc
class _$StratumChartPartCopyWithImpl<$Res>
    implements $StratumChartPartCopyWith<$Res> {
  _$StratumChartPartCopyWithImpl(this._self, this._then);

  final StratumChartPart _self;
  final $Res Function(StratumChartPart) _then;

/// Create a copy of StratumChartPart
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,Object? parts = null,}) {
  return _then(StratumChartPart(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as num,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<StratumChartPart>,
  ));
}

}



// dart format on
