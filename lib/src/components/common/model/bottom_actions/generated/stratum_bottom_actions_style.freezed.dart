// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_bottom_actions_style.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumBottomActionsStyle {

/// Replaces the bar's padding on every side, top included.
 EdgeInsetsGeometry? get padding;/// The gap in px between actions on a row of a horizontal bar.
 double? get spacing;/// The gap in px between the rows of a wrapped horizontal bar.
 double? get runSpacing;/// The gap in px between the actions of a vertical bar.
 double? get verticalSpacing;/// The greatest width in px of a vertical bar's column.
 double? get maxVerticalWidth;
/// Create a copy of StratumBottomActionsStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumBottomActionsStyleCopyWith<StratumBottomActionsStyle> get copyWith => _$StratumBottomActionsStyleCopyWithImpl<StratumBottomActionsStyle>(this as StratumBottomActionsStyle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumBottomActionsStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumBottomActionsStyle&&(identical(other.padding, _this.padding) || other.padding == _this.padding)&&(identical(other.spacing, _this.spacing) || other.spacing == _this.spacing)&&(identical(other.runSpacing, _this.runSpacing) || other.runSpacing == _this.runSpacing)&&(identical(other.verticalSpacing, _this.verticalSpacing) || other.verticalSpacing == _this.verticalSpacing)&&(identical(other.maxVerticalWidth, _this.maxVerticalWidth) || other.maxVerticalWidth == _this.maxVerticalWidth));
}


@override
int get hashCode {
  final _this = this as StratumBottomActionsStyle;
  return Object.hash(runtimeType,_this.padding,_this.spacing,_this.runSpacing,_this.verticalSpacing,_this.maxVerticalWidth);
}

@override
String toString() {
  final _this = this as StratumBottomActionsStyle;
  return 'StratumBottomActionsStyle(padding: ${_this.padding}, spacing: ${_this.spacing}, runSpacing: ${_this.runSpacing}, verticalSpacing: ${_this.verticalSpacing}, maxVerticalWidth: ${_this.maxVerticalWidth})';
}


}

/// @nodoc
abstract mixin class $StratumBottomActionsStyleCopyWith<$Res>  {
  factory $StratumBottomActionsStyleCopyWith(StratumBottomActionsStyle value, $Res Function(StratumBottomActionsStyle) _then) = _$StratumBottomActionsStyleCopyWithImpl;
@useResult
$Res call({
 EdgeInsetsGeometry? padding, double? spacing, double? runSpacing, double? verticalSpacing, double? maxVerticalWidth
});




}
/// @nodoc
class _$StratumBottomActionsStyleCopyWithImpl<$Res>
    implements $StratumBottomActionsStyleCopyWith<$Res> {
  _$StratumBottomActionsStyleCopyWithImpl(this._self, this._then);

  final StratumBottomActionsStyle _self;
  final $Res Function(StratumBottomActionsStyle) _then;

/// Create a copy of StratumBottomActionsStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? padding = freezed,Object? spacing = freezed,Object? runSpacing = freezed,Object? verticalSpacing = freezed,Object? maxVerticalWidth = freezed,}) {
  return _then(StratumBottomActionsStyle(
padding: freezed == padding ? _self.padding : padding // ignore: cast_nullable_to_non_nullable
as EdgeInsetsGeometry?,spacing: freezed == spacing ? _self.spacing : spacing // ignore: cast_nullable_to_non_nullable
as double?,runSpacing: freezed == runSpacing ? _self.runSpacing : runSpacing // ignore: cast_nullable_to_non_nullable
as double?,verticalSpacing: freezed == verticalSpacing ? _self.verticalSpacing : verticalSpacing // ignore: cast_nullable_to_non_nullable
as double?,maxVerticalWidth: freezed == maxVerticalWidth ? _self.maxVerticalWidth : maxVerticalWidth // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}



/// @nodoc


class _StratumBottomActionsStyle implements StratumBottomActionsStyle {
  const _StratumBottomActionsStyle({this.padding, this.spacing, this.runSpacing, this.verticalSpacing, this.maxVerticalWidth}): assert(spacing == null || (spacing >= 0 && spacing < double.infinity), 'spacing must be null or a finite, non-negative number of logical pixels'),assert(runSpacing == null || (runSpacing >= 0 && runSpacing < double.infinity), 'runSpacing must be null or a finite, non-negative number of logical pixels'),assert(verticalSpacing == null || (verticalSpacing >= 0 && verticalSpacing < double.infinity), 'verticalSpacing must be null or a finite, non-negative number of logical pixels'),assert(maxVerticalWidth == null || (maxVerticalWidth > 0 && maxVerticalWidth < double.infinity), 'maxVerticalWidth must be null or a finite, positive number of logical pixels');
  

/// Replaces the bar's padding on every side, top included.
@override final  EdgeInsetsGeometry? padding;
/// The gap in px between actions on a row of a horizontal bar.
@override final  double? spacing;
/// The gap in px between the rows of a wrapped horizontal bar.
@override final  double? runSpacing;
/// The gap in px between the actions of a vertical bar.
@override final  double? verticalSpacing;
/// The greatest width in px of a vertical bar's column.
@override final  double? maxVerticalWidth;

/// Create a copy of StratumBottomActionsStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumBottomActionsStyleCopyWith<_StratumBottomActionsStyle> get copyWith => __$StratumBottomActionsStyleCopyWithImpl<_StratumBottomActionsStyle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumBottomActionsStyle&&(identical(other.padding, padding) || other.padding == padding)&&(identical(other.spacing, spacing) || other.spacing == spacing)&&(identical(other.runSpacing, runSpacing) || other.runSpacing == runSpacing)&&(identical(other.verticalSpacing, verticalSpacing) || other.verticalSpacing == verticalSpacing)&&(identical(other.maxVerticalWidth, maxVerticalWidth) || other.maxVerticalWidth == maxVerticalWidth));
}


@override
int get hashCode {
    return Object.hash(runtimeType,padding,spacing,runSpacing,verticalSpacing,maxVerticalWidth);
}

@override
String toString() {
    return 'StratumBottomActionsStyle(padding: $padding, spacing: $spacing, runSpacing: $runSpacing, verticalSpacing: $verticalSpacing, maxVerticalWidth: $maxVerticalWidth)';
}


}

/// @nodoc
abstract mixin class _$StratumBottomActionsStyleCopyWith<$Res> implements $StratumBottomActionsStyleCopyWith<$Res> {
  factory _$StratumBottomActionsStyleCopyWith(_StratumBottomActionsStyle value, $Res Function(_StratumBottomActionsStyle) _then) = __$StratumBottomActionsStyleCopyWithImpl;
@override @useResult
$Res call({
 EdgeInsetsGeometry? padding, double? spacing, double? runSpacing, double? verticalSpacing, double? maxVerticalWidth
});




}
/// @nodoc
class __$StratumBottomActionsStyleCopyWithImpl<$Res>
    implements _$StratumBottomActionsStyleCopyWith<$Res> {
  __$StratumBottomActionsStyleCopyWithImpl(this._self, this._then);

  final _StratumBottomActionsStyle _self;
  final $Res Function(_StratumBottomActionsStyle) _then;

/// Create a copy of StratumBottomActionsStyle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? padding = freezed,Object? spacing = freezed,Object? runSpacing = freezed,Object? verticalSpacing = freezed,Object? maxVerticalWidth = freezed,}) {
  return _then(_StratumBottomActionsStyle(
padding: freezed == padding ? _self.padding : padding // ignore: cast_nullable_to_non_nullable
as EdgeInsetsGeometry?,spacing: freezed == spacing ? _self.spacing : spacing // ignore: cast_nullable_to_non_nullable
as double?,runSpacing: freezed == runSpacing ? _self.runSpacing : runSpacing // ignore: cast_nullable_to_non_nullable
as double?,verticalSpacing: freezed == verticalSpacing ? _self.verticalSpacing : verticalSpacing // ignore: cast_nullable_to_non_nullable
as double?,maxVerticalWidth: freezed == maxVerticalWidth ? _self.maxVerticalWidth : maxVerticalWidth // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
