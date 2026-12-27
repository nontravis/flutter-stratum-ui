// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_tree_view_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumTreeViewMetrics {

/// The height of a row at the text scale of 1.
 double get rowHeight;/// The width of the level space of a top-level row.
 double get levelSpaceBase;/// The width each level of depth adds to the level space.
 double get levelSpaceStep;/// The side of the box of a row's icon. A tree that shows its expand
/// button on hover draws the icon in the button's slot, which is then at
/// least this wide.
 double get icon;/// The side of the expand button's caret.
 double get chevron;/// The box of the slot at the start of a row, which centers the expand
/// button, whose fill may reach past it; its height is the content line
/// every other slot of the row shares. A tree with icons that shows the
/// button on hover widens it to [icon].
 Size get chevronSlotSize;/// The side of the box of a loading row's spinner, centered in a slot as
/// tall as the chevron slot.
 double get spinner;
/// Create a copy of StratumTreeViewMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTreeViewMetricsCopyWith<StratumTreeViewMetrics> get copyWith => _$StratumTreeViewMetricsCopyWithImpl<StratumTreeViewMetrics>(this as StratumTreeViewMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumTreeViewMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTreeViewMetrics&&(identical(other.rowHeight, _this.rowHeight) || other.rowHeight == _this.rowHeight)&&(identical(other.levelSpaceBase, _this.levelSpaceBase) || other.levelSpaceBase == _this.levelSpaceBase)&&(identical(other.levelSpaceStep, _this.levelSpaceStep) || other.levelSpaceStep == _this.levelSpaceStep)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.chevron, _this.chevron) || other.chevron == _this.chevron)&&(identical(other.chevronSlotSize, _this.chevronSlotSize) || other.chevronSlotSize == _this.chevronSlotSize)&&(identical(other.spinner, _this.spinner) || other.spinner == _this.spinner));
}


@override
int get hashCode {
  final _this = this as StratumTreeViewMetrics;
  return Object.hash(runtimeType,_this.rowHeight,_this.levelSpaceBase,_this.levelSpaceStep,_this.icon,_this.chevron,_this.chevronSlotSize,_this.spinner);
}

@override
String toString() {
  final _this = this as StratumTreeViewMetrics;
  return 'StratumTreeViewMetrics(rowHeight: ${_this.rowHeight}, levelSpaceBase: ${_this.levelSpaceBase}, levelSpaceStep: ${_this.levelSpaceStep}, icon: ${_this.icon}, chevron: ${_this.chevron}, chevronSlotSize: ${_this.chevronSlotSize}, spinner: ${_this.spinner})';
}


}

/// @nodoc
abstract mixin class $StratumTreeViewMetricsCopyWith<$Res>  {
  factory $StratumTreeViewMetricsCopyWith(StratumTreeViewMetrics value, $Res Function(StratumTreeViewMetrics) _then) = _$StratumTreeViewMetricsCopyWithImpl;
@useResult
$Res call({
 double rowHeight, double levelSpaceBase, double levelSpaceStep, double icon, double chevron, Size chevronSlotSize, double spinner
});




}
/// @nodoc
class _$StratumTreeViewMetricsCopyWithImpl<$Res>
    implements $StratumTreeViewMetricsCopyWith<$Res> {
  _$StratumTreeViewMetricsCopyWithImpl(this._self, this._then);

  final StratumTreeViewMetrics _self;
  final $Res Function(StratumTreeViewMetrics) _then;

/// Create a copy of StratumTreeViewMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rowHeight = null,Object? levelSpaceBase = null,Object? levelSpaceStep = null,Object? icon = null,Object? chevron = null,Object? chevronSlotSize = null,Object? spinner = null,}) {
  return _then(StratumTreeViewMetrics(
rowHeight: null == rowHeight ? _self.rowHeight : rowHeight // ignore: cast_nullable_to_non_nullable
as double,levelSpaceBase: null == levelSpaceBase ? _self.levelSpaceBase : levelSpaceBase // ignore: cast_nullable_to_non_nullable
as double,levelSpaceStep: null == levelSpaceStep ? _self.levelSpaceStep : levelSpaceStep // ignore: cast_nullable_to_non_nullable
as double,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as double,chevron: null == chevron ? _self.chevron : chevron // ignore: cast_nullable_to_non_nullable
as double,chevronSlotSize: null == chevronSlotSize ? _self.chevronSlotSize : chevronSlotSize // ignore: cast_nullable_to_non_nullable
as Size,spinner: null == spinner ? _self.spinner : spinner // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumTreeViewMetrics extends StratumTreeViewMetrics {
  const _StratumTreeViewMetrics({required this.rowHeight, required this.levelSpaceBase, required this.levelSpaceStep, required this.icon, required this.chevron, required this.chevronSlotSize, required this.spinner}): super._();
  

/// The height of a row at the text scale of 1.
@override final  double rowHeight;
/// The width of the level space of a top-level row.
@override final  double levelSpaceBase;
/// The width each level of depth adds to the level space.
@override final  double levelSpaceStep;
/// The side of the box of a row's icon. A tree that shows its expand
/// button on hover draws the icon in the button's slot, which is then at
/// least this wide.
@override final  double icon;
/// The side of the expand button's caret.
@override final  double chevron;
/// The box of the slot at the start of a row, which centers the expand
/// button, whose fill may reach past it; its height is the content line
/// every other slot of the row shares. A tree with icons that shows the
/// button on hover widens it to [icon].
@override final  Size chevronSlotSize;
/// The side of the box of a loading row's spinner, centered in a slot as
/// tall as the chevron slot.
@override final  double spinner;

/// Create a copy of StratumTreeViewMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumTreeViewMetricsCopyWith<_StratumTreeViewMetrics> get copyWith => __$StratumTreeViewMetricsCopyWithImpl<_StratumTreeViewMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumTreeViewMetrics&&(identical(other.rowHeight, rowHeight) || other.rowHeight == rowHeight)&&(identical(other.levelSpaceBase, levelSpaceBase) || other.levelSpaceBase == levelSpaceBase)&&(identical(other.levelSpaceStep, levelSpaceStep) || other.levelSpaceStep == levelSpaceStep)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.chevron, chevron) || other.chevron == chevron)&&(identical(other.chevronSlotSize, chevronSlotSize) || other.chevronSlotSize == chevronSlotSize)&&(identical(other.spinner, spinner) || other.spinner == spinner));
}


@override
int get hashCode {
    return Object.hash(runtimeType,rowHeight,levelSpaceBase,levelSpaceStep,icon,chevron,chevronSlotSize,spinner);
}

@override
String toString() {
    return 'StratumTreeViewMetrics(rowHeight: $rowHeight, levelSpaceBase: $levelSpaceBase, levelSpaceStep: $levelSpaceStep, icon: $icon, chevron: $chevron, chevronSlotSize: $chevronSlotSize, spinner: $spinner)';
}


}

/// @nodoc
abstract mixin class _$StratumTreeViewMetricsCopyWith<$Res> implements $StratumTreeViewMetricsCopyWith<$Res> {
  factory _$StratumTreeViewMetricsCopyWith(_StratumTreeViewMetrics value, $Res Function(_StratumTreeViewMetrics) _then) = __$StratumTreeViewMetricsCopyWithImpl;
@override @useResult
$Res call({
 double rowHeight, double levelSpaceBase, double levelSpaceStep, double icon, double chevron, Size chevronSlotSize, double spinner
});




}
/// @nodoc
class __$StratumTreeViewMetricsCopyWithImpl<$Res>
    implements _$StratumTreeViewMetricsCopyWith<$Res> {
  __$StratumTreeViewMetricsCopyWithImpl(this._self, this._then);

  final _StratumTreeViewMetrics _self;
  final $Res Function(_StratumTreeViewMetrics) _then;

/// Create a copy of StratumTreeViewMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rowHeight = null,Object? levelSpaceBase = null,Object? levelSpaceStep = null,Object? icon = null,Object? chevron = null,Object? chevronSlotSize = null,Object? spinner = null,}) {
  return _then(_StratumTreeViewMetrics(
rowHeight: null == rowHeight ? _self.rowHeight : rowHeight // ignore: cast_nullable_to_non_nullable
as double,levelSpaceBase: null == levelSpaceBase ? _self.levelSpaceBase : levelSpaceBase // ignore: cast_nullable_to_non_nullable
as double,levelSpaceStep: null == levelSpaceStep ? _self.levelSpaceStep : levelSpaceStep // ignore: cast_nullable_to_non_nullable
as double,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as double,chevron: null == chevron ? _self.chevron : chevron // ignore: cast_nullable_to_non_nullable
as double,chevronSlotSize: null == chevronSlotSize ? _self.chevronSlotSize : chevronSlotSize // ignore: cast_nullable_to_non_nullable
as Size,spinner: null == spinner ? _self.spinner : spinner // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
