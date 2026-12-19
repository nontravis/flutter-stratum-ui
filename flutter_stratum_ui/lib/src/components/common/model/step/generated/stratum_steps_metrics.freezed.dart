// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_steps_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumStepsMetrics {

/// The side of the round mark, on both axes.
 double get markSide;/// The thickness of the connector across its line.
 double get connectorThickness;/// The gap between the subtitle, title, and description rows.
 double get textGap;/// The distance from the mark column to the text column when the steps
/// run down the page.
 double get markGap;/// The space above the first text row when the steps run down the page.
 double get textInset;/// The distance from the mark row to the text under it when the steps run
/// across the page.
 double get rowGap;/// The font type of the title.
 FontType get titleType;/// The font size of the title.
 FontSize get titleSize;/// The font type of the description.
 FontType get descriptionType;/// The font size of the description.
 FontSize get descriptionSize;
/// Create a copy of StratumStepsMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumStepsMetricsCopyWith<StratumStepsMetrics> get copyWith => _$StratumStepsMetricsCopyWithImpl<StratumStepsMetrics>(this as StratumStepsMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumStepsMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumStepsMetrics&&(identical(other.markSide, _this.markSide) || other.markSide == _this.markSide)&&(identical(other.connectorThickness, _this.connectorThickness) || other.connectorThickness == _this.connectorThickness)&&(identical(other.textGap, _this.textGap) || other.textGap == _this.textGap)&&(identical(other.markGap, _this.markGap) || other.markGap == _this.markGap)&&(identical(other.textInset, _this.textInset) || other.textInset == _this.textInset)&&(identical(other.rowGap, _this.rowGap) || other.rowGap == _this.rowGap)&&(identical(other.titleType, _this.titleType) || other.titleType == _this.titleType)&&(identical(other.titleSize, _this.titleSize) || other.titleSize == _this.titleSize)&&(identical(other.descriptionType, _this.descriptionType) || other.descriptionType == _this.descriptionType)&&(identical(other.descriptionSize, _this.descriptionSize) || other.descriptionSize == _this.descriptionSize));
}


@override
int get hashCode {
  final _this = this as StratumStepsMetrics;
  return Object.hash(runtimeType,_this.markSide,_this.connectorThickness,_this.textGap,_this.markGap,_this.textInset,_this.rowGap,_this.titleType,_this.titleSize,_this.descriptionType,_this.descriptionSize);
}

@override
String toString() {
  final _this = this as StratumStepsMetrics;
  return 'StratumStepsMetrics(markSide: ${_this.markSide}, connectorThickness: ${_this.connectorThickness}, textGap: ${_this.textGap}, markGap: ${_this.markGap}, textInset: ${_this.textInset}, rowGap: ${_this.rowGap}, titleType: ${_this.titleType}, titleSize: ${_this.titleSize}, descriptionType: ${_this.descriptionType}, descriptionSize: ${_this.descriptionSize})';
}


}

/// @nodoc
abstract mixin class $StratumStepsMetricsCopyWith<$Res>  {
  factory $StratumStepsMetricsCopyWith(StratumStepsMetrics value, $Res Function(StratumStepsMetrics) _then) = _$StratumStepsMetricsCopyWithImpl;
@useResult
$Res call({
 double markSide, double connectorThickness, double textGap, double markGap, double textInset, double rowGap, FontType titleType, FontSize titleSize, FontType descriptionType, FontSize descriptionSize
});




}
/// @nodoc
class _$StratumStepsMetricsCopyWithImpl<$Res>
    implements $StratumStepsMetricsCopyWith<$Res> {
  _$StratumStepsMetricsCopyWithImpl(this._self, this._then);

  final StratumStepsMetrics _self;
  final $Res Function(StratumStepsMetrics) _then;

/// Create a copy of StratumStepsMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? markSide = null,Object? connectorThickness = null,Object? textGap = null,Object? markGap = null,Object? textInset = null,Object? rowGap = null,Object? titleType = null,Object? titleSize = null,Object? descriptionType = null,Object? descriptionSize = null,}) {
  return _then(StratumStepsMetrics(
markSide: null == markSide ? _self.markSide : markSide // ignore: cast_nullable_to_non_nullable
as double,connectorThickness: null == connectorThickness ? _self.connectorThickness : connectorThickness // ignore: cast_nullable_to_non_nullable
as double,textGap: null == textGap ? _self.textGap : textGap // ignore: cast_nullable_to_non_nullable
as double,markGap: null == markGap ? _self.markGap : markGap // ignore: cast_nullable_to_non_nullable
as double,textInset: null == textInset ? _self.textInset : textInset // ignore: cast_nullable_to_non_nullable
as double,rowGap: null == rowGap ? _self.rowGap : rowGap // ignore: cast_nullable_to_non_nullable
as double,titleType: null == titleType ? _self.titleType : titleType // ignore: cast_nullable_to_non_nullable
as FontType,titleSize: null == titleSize ? _self.titleSize : titleSize // ignore: cast_nullable_to_non_nullable
as FontSize,descriptionType: null == descriptionType ? _self.descriptionType : descriptionType // ignore: cast_nullable_to_non_nullable
as FontType,descriptionSize: null == descriptionSize ? _self.descriptionSize : descriptionSize // ignore: cast_nullable_to_non_nullable
as FontSize,
  ));
}

}



/// @nodoc


class _StratumStepsMetrics extends StratumStepsMetrics {
  const _StratumStepsMetrics({required this.markSide, required this.connectorThickness, required this.textGap, required this.markGap, required this.textInset, required this.rowGap, required this.titleType, required this.titleSize, required this.descriptionType, required this.descriptionSize}): super._();
  

/// The side of the round mark, on both axes.
@override final  double markSide;
/// The thickness of the connector across its line.
@override final  double connectorThickness;
/// The gap between the subtitle, title, and description rows.
@override final  double textGap;
/// The distance from the mark column to the text column when the steps
/// run down the page.
@override final  double markGap;
/// The space above the first text row when the steps run down the page.
@override final  double textInset;
/// The distance from the mark row to the text under it when the steps run
/// across the page.
@override final  double rowGap;
/// The font type of the title.
@override final  FontType titleType;
/// The font size of the title.
@override final  FontSize titleSize;
/// The font type of the description.
@override final  FontType descriptionType;
/// The font size of the description.
@override final  FontSize descriptionSize;

/// Create a copy of StratumStepsMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumStepsMetricsCopyWith<_StratumStepsMetrics> get copyWith => __$StratumStepsMetricsCopyWithImpl<_StratumStepsMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumStepsMetrics&&(identical(other.markSide, markSide) || other.markSide == markSide)&&(identical(other.connectorThickness, connectorThickness) || other.connectorThickness == connectorThickness)&&(identical(other.textGap, textGap) || other.textGap == textGap)&&(identical(other.markGap, markGap) || other.markGap == markGap)&&(identical(other.textInset, textInset) || other.textInset == textInset)&&(identical(other.rowGap, rowGap) || other.rowGap == rowGap)&&(identical(other.titleType, titleType) || other.titleType == titleType)&&(identical(other.titleSize, titleSize) || other.titleSize == titleSize)&&(identical(other.descriptionType, descriptionType) || other.descriptionType == descriptionType)&&(identical(other.descriptionSize, descriptionSize) || other.descriptionSize == descriptionSize));
}


@override
int get hashCode {
    return Object.hash(runtimeType,markSide,connectorThickness,textGap,markGap,textInset,rowGap,titleType,titleSize,descriptionType,descriptionSize);
}

@override
String toString() {
    return 'StratumStepsMetrics(markSide: $markSide, connectorThickness: $connectorThickness, textGap: $textGap, markGap: $markGap, textInset: $textInset, rowGap: $rowGap, titleType: $titleType, titleSize: $titleSize, descriptionType: $descriptionType, descriptionSize: $descriptionSize)';
}


}

/// @nodoc
abstract mixin class _$StratumStepsMetricsCopyWith<$Res> implements $StratumStepsMetricsCopyWith<$Res> {
  factory _$StratumStepsMetricsCopyWith(_StratumStepsMetrics value, $Res Function(_StratumStepsMetrics) _then) = __$StratumStepsMetricsCopyWithImpl;
@override @useResult
$Res call({
 double markSide, double connectorThickness, double textGap, double markGap, double textInset, double rowGap, FontType titleType, FontSize titleSize, FontType descriptionType, FontSize descriptionSize
});




}
/// @nodoc
class __$StratumStepsMetricsCopyWithImpl<$Res>
    implements _$StratumStepsMetricsCopyWith<$Res> {
  __$StratumStepsMetricsCopyWithImpl(this._self, this._then);

  final _StratumStepsMetrics _self;
  final $Res Function(_StratumStepsMetrics) _then;

/// Create a copy of StratumStepsMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? markSide = null,Object? connectorThickness = null,Object? textGap = null,Object? markGap = null,Object? textInset = null,Object? rowGap = null,Object? titleType = null,Object? titleSize = null,Object? descriptionType = null,Object? descriptionSize = null,}) {
  return _then(_StratumStepsMetrics(
markSide: null == markSide ? _self.markSide : markSide // ignore: cast_nullable_to_non_nullable
as double,connectorThickness: null == connectorThickness ? _self.connectorThickness : connectorThickness // ignore: cast_nullable_to_non_nullable
as double,textGap: null == textGap ? _self.textGap : textGap // ignore: cast_nullable_to_non_nullable
as double,markGap: null == markGap ? _self.markGap : markGap // ignore: cast_nullable_to_non_nullable
as double,textInset: null == textInset ? _self.textInset : textInset // ignore: cast_nullable_to_non_nullable
as double,rowGap: null == rowGap ? _self.rowGap : rowGap // ignore: cast_nullable_to_non_nullable
as double,titleType: null == titleType ? _self.titleType : titleType // ignore: cast_nullable_to_non_nullable
as FontType,titleSize: null == titleSize ? _self.titleSize : titleSize // ignore: cast_nullable_to_non_nullable
as FontSize,descriptionType: null == descriptionType ? _self.descriptionType : descriptionType // ignore: cast_nullable_to_non_nullable
as FontType,descriptionSize: null == descriptionSize ? _self.descriptionSize : descriptionSize // ignore: cast_nullable_to_non_nullable
as FontSize,
  ));
}


}

// dart format on
