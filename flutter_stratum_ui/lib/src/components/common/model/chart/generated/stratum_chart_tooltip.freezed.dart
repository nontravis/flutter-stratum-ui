// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chart_tooltip.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChartTooltip {


/// Create a copy of StratumChartTooltip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartTooltipCopyWith<StratumChartTooltip> get copyWith => _$StratumChartTooltipCopyWithImpl<StratumChartTooltip>(this as StratumChartTooltip, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChartTooltip;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartTooltip&&(identical(other.showDate, _this.showDate) || other.showDate == _this.showDate)&&(identical(other.showChange, _this.showChange) || other.showChange == _this.showChange)&&(identical(other.formatDate, _this.formatDate) || other.formatDate == _this.formatDate)&&(identical(other.formatChange, _this.formatChange) || other.formatChange == _this.formatChange)&&(identical(other.slotBuilder, _this.slotBuilder) || other.slotBuilder == _this.slotBuilder));
}


@override
int get hashCode {
  final _this = this as StratumChartTooltip;
  return Object.hash(runtimeType,_this.showDate,_this.showChange,_this.formatDate,_this.formatChange,_this.slotBuilder);
}

@override
String toString() {
  final _this = this as StratumChartTooltip;
  return 'StratumChartTooltip(showDate: ${_this.showDate}, showChange: ${_this.showChange}, formatDate: ${_this.formatDate}, formatChange: ${_this.formatChange}, slotBuilder: ${_this.slotBuilder})';
}


}

/// @nodoc
abstract mixin class $StratumChartTooltipCopyWith<$Res>  {
  factory $StratumChartTooltipCopyWith(StratumChartTooltip value, $Res Function(StratumChartTooltip) _then) = _$StratumChartTooltipCopyWithImpl;
@useResult
$Res call({
 bool showDate, bool showChange, String Function(DateTime date)? formatDate, String Function(double percent)? formatChange, Widget? Function(BuildContext context, StratumChartHit hit)? slotBuilder
});




}
/// @nodoc
class _$StratumChartTooltipCopyWithImpl<$Res>
    implements $StratumChartTooltipCopyWith<$Res> {
  _$StratumChartTooltipCopyWithImpl(this._self, this._then);

  final StratumChartTooltip _self;
  final $Res Function(StratumChartTooltip) _then;

/// Create a copy of StratumChartTooltip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? showDate = null,Object? showChange = null,Object? formatDate = freezed,Object? formatChange = freezed,Object? slotBuilder = freezed,}) {
  return _then(StratumChartTooltip(
showDate: null == showDate ? _self.showDate : showDate // ignore: cast_nullable_to_non_nullable
as bool,showChange: null == showChange ? _self.showChange : showChange // ignore: cast_nullable_to_non_nullable
as bool,formatDate: freezed == formatDate ? _self.formatDate : formatDate // ignore: cast_nullable_to_non_nullable
as String Function(DateTime date)?,formatChange: freezed == formatChange ? _self.formatChange : formatChange // ignore: cast_nullable_to_non_nullable
as String Function(double percent)?,slotBuilder: freezed == slotBuilder ? _self.slotBuilder : slotBuilder // ignore: cast_nullable_to_non_nullable
as Widget? Function(BuildContext context, StratumChartHit hit)?,
  ));
}

}



// dart format on
