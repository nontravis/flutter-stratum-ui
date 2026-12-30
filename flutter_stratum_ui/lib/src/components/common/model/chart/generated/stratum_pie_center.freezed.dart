// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_pie_center.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumPieCenter {


/// Create a copy of StratumPieCenter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumPieCenterCopyWith<StratumPieCenter> get copyWith => _$StratumPieCenterCopyWithImpl<StratumPieCenter>(this as StratumPieCenter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumPieCenter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumPieCenter&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.showPercent, _this.showPercent) || other.showPercent == _this.showPercent)&&(identical(other.slotBuilder, _this.slotBuilder) || other.slotBuilder == _this.slotBuilder));
}


@override
int get hashCode {
  final _this = this as StratumPieCenter;
  return Object.hash(runtimeType,_this.size,_this.label,_this.value,_this.showPercent,_this.slotBuilder);
}

@override
String toString() {
  final _this = this as StratumPieCenter;
  return 'StratumPieCenter(size: ${_this.size}, label: ${_this.label}, value: ${_this.value}, showPercent: ${_this.showPercent}, slotBuilder: ${_this.slotBuilder})';
}


}

/// @nodoc
abstract mixin class $StratumPieCenterCopyWith<$Res>  {
  factory $StratumPieCenterCopyWith(StratumPieCenter value, $Res Function(StratumPieCenter) _then) = _$StratumPieCenterCopyWithImpl;
@useResult
$Res call({
 WidgetSize? size, String? label, num? value, bool showPercent, Widget? Function(BuildContext context, StratumChartHit? hit)? slotBuilder
});




}
/// @nodoc
class _$StratumPieCenterCopyWithImpl<$Res>
    implements $StratumPieCenterCopyWith<$Res> {
  _$StratumPieCenterCopyWithImpl(this._self, this._then);

  final StratumPieCenter _self;
  final $Res Function(StratumPieCenter) _then;

/// Create a copy of StratumPieCenter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? size = freezed,Object? label = freezed,Object? value = freezed,Object? showPercent = null,Object? slotBuilder = freezed,}) {
  return _then(StratumPieCenter(
size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as WidgetSize?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as num?,showPercent: null == showPercent ? _self.showPercent : showPercent // ignore: cast_nullable_to_non_nullable
as bool,slotBuilder: freezed == slotBuilder ? _self.slotBuilder : slotBuilder // ignore: cast_nullable_to_non_nullable
as Widget? Function(BuildContext context, StratumChartHit? hit)?,
  ));
}

}



// dart format on
