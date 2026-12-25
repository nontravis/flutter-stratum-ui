// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_tabs_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumTabsMetrics {

/// The height of a tab at the text scale of 1.
 double get height;/// The least width of a tab, 0 for none; [of] gives one only to an
/// underline tab whose icon position is `start`.
 double get minWidth;/// The space between two tabs of an underline or outline bar; a filled or
/// shaded bar reads its gap from the theme's space tokens instead.
 double get tabGap;/// The space between a tab's label and its close glyph: 2 at small and 0
/// at medium and large in every style, except that an underline tab at
/// medium or large reads its gap from the theme's space tokens instead.
 double get closeGap;/// The side of the box of a tab's icon.
 double get icon;/// The side of the box of a tab's close glyph, padding included.
 double get closeBox;/// The thickness of the line under the selected underline tab.
 double get underlineThickness;/// The width of a vertical bar's column, bar padding included.
 double? get verticalColumnWidth;/// The height of a tab of a vertical bar at the text scale of 1, which
/// replaces `height` there.
 double? get verticalTabHeight;/// The space between two tabs of a vertical bar, which replaces `tabGap`
/// there; null reads the theme's space tokens.
 double? get verticalTabGap;
/// Create a copy of StratumTabsMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTabsMetricsCopyWith<StratumTabsMetrics> get copyWith => _$StratumTabsMetricsCopyWithImpl<StratumTabsMetrics>(this as StratumTabsMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumTabsMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTabsMetrics&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.minWidth, _this.minWidth) || other.minWidth == _this.minWidth)&&(identical(other.tabGap, _this.tabGap) || other.tabGap == _this.tabGap)&&(identical(other.closeGap, _this.closeGap) || other.closeGap == _this.closeGap)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.closeBox, _this.closeBox) || other.closeBox == _this.closeBox)&&(identical(other.underlineThickness, _this.underlineThickness) || other.underlineThickness == _this.underlineThickness)&&(identical(other.verticalColumnWidth, _this.verticalColumnWidth) || other.verticalColumnWidth == _this.verticalColumnWidth)&&(identical(other.verticalTabHeight, _this.verticalTabHeight) || other.verticalTabHeight == _this.verticalTabHeight)&&(identical(other.verticalTabGap, _this.verticalTabGap) || other.verticalTabGap == _this.verticalTabGap));
}


@override
int get hashCode {
  final _this = this as StratumTabsMetrics;
  return Object.hash(runtimeType,_this.height,_this.minWidth,_this.tabGap,_this.closeGap,_this.icon,_this.closeBox,_this.underlineThickness,_this.verticalColumnWidth,_this.verticalTabHeight,_this.verticalTabGap);
}

@override
String toString() {
  final _this = this as StratumTabsMetrics;
  return 'StratumTabsMetrics(height: ${_this.height}, minWidth: ${_this.minWidth}, tabGap: ${_this.tabGap}, closeGap: ${_this.closeGap}, icon: ${_this.icon}, closeBox: ${_this.closeBox}, underlineThickness: ${_this.underlineThickness}, verticalColumnWidth: ${_this.verticalColumnWidth}, verticalTabHeight: ${_this.verticalTabHeight}, verticalTabGap: ${_this.verticalTabGap})';
}


}

/// @nodoc
abstract mixin class $StratumTabsMetricsCopyWith<$Res>  {
  factory $StratumTabsMetricsCopyWith(StratumTabsMetrics value, $Res Function(StratumTabsMetrics) _then) = _$StratumTabsMetricsCopyWithImpl;
@useResult
$Res call({
 double height, double minWidth, double tabGap, double closeGap, double icon, double closeBox, double underlineThickness, double? verticalColumnWidth, double? verticalTabHeight, double? verticalTabGap
});




}
/// @nodoc
class _$StratumTabsMetricsCopyWithImpl<$Res>
    implements $StratumTabsMetricsCopyWith<$Res> {
  _$StratumTabsMetricsCopyWithImpl(this._self, this._then);

  final StratumTabsMetrics _self;
  final $Res Function(StratumTabsMetrics) _then;

/// Create a copy of StratumTabsMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? height = null,Object? minWidth = null,Object? tabGap = null,Object? closeGap = null,Object? icon = null,Object? closeBox = null,Object? underlineThickness = null,Object? verticalColumnWidth = freezed,Object? verticalTabHeight = freezed,Object? verticalTabGap = freezed,}) {
  return _then(StratumTabsMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,minWidth: null == minWidth ? _self.minWidth : minWidth // ignore: cast_nullable_to_non_nullable
as double,tabGap: null == tabGap ? _self.tabGap : tabGap // ignore: cast_nullable_to_non_nullable
as double,closeGap: null == closeGap ? _self.closeGap : closeGap // ignore: cast_nullable_to_non_nullable
as double,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as double,closeBox: null == closeBox ? _self.closeBox : closeBox // ignore: cast_nullable_to_non_nullable
as double,underlineThickness: null == underlineThickness ? _self.underlineThickness : underlineThickness // ignore: cast_nullable_to_non_nullable
as double,verticalColumnWidth: freezed == verticalColumnWidth ? _self.verticalColumnWidth : verticalColumnWidth // ignore: cast_nullable_to_non_nullable
as double?,verticalTabHeight: freezed == verticalTabHeight ? _self.verticalTabHeight : verticalTabHeight // ignore: cast_nullable_to_non_nullable
as double?,verticalTabGap: freezed == verticalTabGap ? _self.verticalTabGap : verticalTabGap // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}



/// @nodoc


class _StratumTabsMetrics extends StratumTabsMetrics {
  const _StratumTabsMetrics({required this.height, required this.minWidth, required this.tabGap, required this.closeGap, required this.icon, required this.closeBox, required this.underlineThickness, this.verticalColumnWidth, this.verticalTabHeight, this.verticalTabGap}): super._();
  

/// The height of a tab at the text scale of 1.
@override final  double height;
/// The least width of a tab, 0 for none; [of] gives one only to an
/// underline tab whose icon position is `start`.
@override final  double minWidth;
/// The space between two tabs of an underline or outline bar; a filled or
/// shaded bar reads its gap from the theme's space tokens instead.
@override final  double tabGap;
/// The space between a tab's label and its close glyph: 2 at small and 0
/// at medium and large in every style, except that an underline tab at
/// medium or large reads its gap from the theme's space tokens instead.
@override final  double closeGap;
/// The side of the box of a tab's icon.
@override final  double icon;
/// The side of the box of a tab's close glyph, padding included.
@override final  double closeBox;
/// The thickness of the line under the selected underline tab.
@override final  double underlineThickness;
/// The width of a vertical bar's column, bar padding included.
@override final  double? verticalColumnWidth;
/// The height of a tab of a vertical bar at the text scale of 1, which
/// replaces `height` there.
@override final  double? verticalTabHeight;
/// The space between two tabs of a vertical bar, which replaces `tabGap`
/// there; null reads the theme's space tokens.
@override final  double? verticalTabGap;

/// Create a copy of StratumTabsMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumTabsMetricsCopyWith<_StratumTabsMetrics> get copyWith => __$StratumTabsMetricsCopyWithImpl<_StratumTabsMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumTabsMetrics&&(identical(other.height, height) || other.height == height)&&(identical(other.minWidth, minWidth) || other.minWidth == minWidth)&&(identical(other.tabGap, tabGap) || other.tabGap == tabGap)&&(identical(other.closeGap, closeGap) || other.closeGap == closeGap)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.closeBox, closeBox) || other.closeBox == closeBox)&&(identical(other.underlineThickness, underlineThickness) || other.underlineThickness == underlineThickness)&&(identical(other.verticalColumnWidth, verticalColumnWidth) || other.verticalColumnWidth == verticalColumnWidth)&&(identical(other.verticalTabHeight, verticalTabHeight) || other.verticalTabHeight == verticalTabHeight)&&(identical(other.verticalTabGap, verticalTabGap) || other.verticalTabGap == verticalTabGap));
}


@override
int get hashCode {
    return Object.hash(runtimeType,height,minWidth,tabGap,closeGap,icon,closeBox,underlineThickness,verticalColumnWidth,verticalTabHeight,verticalTabGap);
}

@override
String toString() {
    return 'StratumTabsMetrics(height: $height, minWidth: $minWidth, tabGap: $tabGap, closeGap: $closeGap, icon: $icon, closeBox: $closeBox, underlineThickness: $underlineThickness, verticalColumnWidth: $verticalColumnWidth, verticalTabHeight: $verticalTabHeight, verticalTabGap: $verticalTabGap)';
}


}

/// @nodoc
abstract mixin class _$StratumTabsMetricsCopyWith<$Res> implements $StratumTabsMetricsCopyWith<$Res> {
  factory _$StratumTabsMetricsCopyWith(_StratumTabsMetrics value, $Res Function(_StratumTabsMetrics) _then) = __$StratumTabsMetricsCopyWithImpl;
@override @useResult
$Res call({
 double height, double minWidth, double tabGap, double closeGap, double icon, double closeBox, double underlineThickness, double? verticalColumnWidth, double? verticalTabHeight, double? verticalTabGap
});




}
/// @nodoc
class __$StratumTabsMetricsCopyWithImpl<$Res>
    implements _$StratumTabsMetricsCopyWith<$Res> {
  __$StratumTabsMetricsCopyWithImpl(this._self, this._then);

  final _StratumTabsMetrics _self;
  final $Res Function(_StratumTabsMetrics) _then;

/// Create a copy of StratumTabsMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? height = null,Object? minWidth = null,Object? tabGap = null,Object? closeGap = null,Object? icon = null,Object? closeBox = null,Object? underlineThickness = null,Object? verticalColumnWidth = freezed,Object? verticalTabHeight = freezed,Object? verticalTabGap = freezed,}) {
  return _then(_StratumTabsMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,minWidth: null == minWidth ? _self.minWidth : minWidth // ignore: cast_nullable_to_non_nullable
as double,tabGap: null == tabGap ? _self.tabGap : tabGap // ignore: cast_nullable_to_non_nullable
as double,closeGap: null == closeGap ? _self.closeGap : closeGap // ignore: cast_nullable_to_non_nullable
as double,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as double,closeBox: null == closeBox ? _self.closeBox : closeBox // ignore: cast_nullable_to_non_nullable
as double,underlineThickness: null == underlineThickness ? _self.underlineThickness : underlineThickness // ignore: cast_nullable_to_non_nullable
as double,verticalColumnWidth: freezed == verticalColumnWidth ? _self.verticalColumnWidth : verticalColumnWidth // ignore: cast_nullable_to_non_nullable
as double?,verticalTabHeight: freezed == verticalTabHeight ? _self.verticalTabHeight : verticalTabHeight // ignore: cast_nullable_to_non_nullable
as double?,verticalTabGap: freezed == verticalTabGap ? _self.verticalTabGap : verticalTabGap // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
