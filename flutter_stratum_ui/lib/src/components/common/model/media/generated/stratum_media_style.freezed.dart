// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_media_style.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumMediaStyle {

/// The fill behind the picture, the placeholder, and the loading look.
 Color? get background;/// The corner radius of the box.
 BorderRadiusGeometry? get borderRadius;/// The color of the placeholder icon.
 Color? get iconColor;/// The placeholder icon's width and height in logical px.
 double? get iconSize;/// The text style of the placeholder label.
 TextStyle? get labelStyle;/// The space between the placeholder icon and its label in logical px.
 double? get gap;/// The distance from the box's top-end corner to the close button in
/// logical px.
 double? get closeInset;/// The close button's own look, laid over the one it takes from the
/// picture under it; each field left null keeps that one. An opaque
/// background with no foreground draws an on-color X. A color set here
/// answers for its own contrast.
 StratumIconButtonCustomStyle? get closeButton;
/// Create a copy of StratumMediaStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMediaStyleCopyWith<StratumMediaStyle> get copyWith => _$StratumMediaStyleCopyWithImpl<StratumMediaStyle>(this as StratumMediaStyle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumMediaStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMediaStyle&&(identical(other.background, _this.background) || other.background == _this.background)&&(identical(other.borderRadius, _this.borderRadius) || other.borderRadius == _this.borderRadius)&&(identical(other.iconColor, _this.iconColor) || other.iconColor == _this.iconColor)&&(identical(other.iconSize, _this.iconSize) || other.iconSize == _this.iconSize)&&(identical(other.labelStyle, _this.labelStyle) || other.labelStyle == _this.labelStyle)&&(identical(other.gap, _this.gap) || other.gap == _this.gap)&&(identical(other.closeInset, _this.closeInset) || other.closeInset == _this.closeInset)&&(identical(other.closeButton, _this.closeButton) || other.closeButton == _this.closeButton));
}


@override
int get hashCode {
  final _this = this as StratumMediaStyle;
  return Object.hash(runtimeType,_this.background,_this.borderRadius,_this.iconColor,_this.iconSize,_this.labelStyle,_this.gap,_this.closeInset,_this.closeButton);
}

@override
String toString() {
  final _this = this as StratumMediaStyle;
  return 'StratumMediaStyle(background: ${_this.background}, borderRadius: ${_this.borderRadius}, iconColor: ${_this.iconColor}, iconSize: ${_this.iconSize}, labelStyle: ${_this.labelStyle}, gap: ${_this.gap}, closeInset: ${_this.closeInset}, closeButton: ${_this.closeButton})';
}


}

/// @nodoc
abstract mixin class $StratumMediaStyleCopyWith<$Res>  {
  factory $StratumMediaStyleCopyWith(StratumMediaStyle value, $Res Function(StratumMediaStyle) _then) = _$StratumMediaStyleCopyWithImpl;
@useResult
$Res call({
 Color? background, BorderRadiusGeometry? borderRadius, Color? iconColor, double? iconSize, TextStyle? labelStyle, double? gap, double? closeInset, StratumIconButtonCustomStyle? closeButton
});


$StratumIconButtonCustomStyleCopyWith<$Res>? get closeButton;

}
/// @nodoc
class _$StratumMediaStyleCopyWithImpl<$Res>
    implements $StratumMediaStyleCopyWith<$Res> {
  _$StratumMediaStyleCopyWithImpl(this._self, this._then);

  final StratumMediaStyle _self;
  final $Res Function(StratumMediaStyle) _then;

/// Create a copy of StratumMediaStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? background = freezed,Object? borderRadius = freezed,Object? iconColor = freezed,Object? iconSize = freezed,Object? labelStyle = freezed,Object? gap = freezed,Object? closeInset = freezed,Object? closeButton = freezed,}) {
  return _then(StratumMediaStyle(
background: freezed == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as Color?,borderRadius: freezed == borderRadius ? _self.borderRadius : borderRadius // ignore: cast_nullable_to_non_nullable
as BorderRadiusGeometry?,iconColor: freezed == iconColor ? _self.iconColor : iconColor // ignore: cast_nullable_to_non_nullable
as Color?,iconSize: freezed == iconSize ? _self.iconSize : iconSize // ignore: cast_nullable_to_non_nullable
as double?,labelStyle: freezed == labelStyle ? _self.labelStyle : labelStyle // ignore: cast_nullable_to_non_nullable
as TextStyle?,gap: freezed == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double?,closeInset: freezed == closeInset ? _self.closeInset : closeInset // ignore: cast_nullable_to_non_nullable
as double?,closeButton: freezed == closeButton ? _self.closeButton : closeButton // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,
  ));
}
/// Create a copy of StratumMediaStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconButtonCustomStyleCopyWith<$Res>? get closeButton {
    if (_self.closeButton == null) {
    return null;
  }

  return $StratumIconButtonCustomStyleCopyWith<$Res>(_self.closeButton!, (value) {
    return _then(_self.copyWith(closeButton: value));
  });
}
}



/// @nodoc


class _StratumMediaStyle implements StratumMediaStyle {
  const _StratumMediaStyle({this.background, this.borderRadius, this.iconColor, this.iconSize, this.labelStyle, this.gap, this.closeInset, this.closeButton});
  

/// The fill behind the picture, the placeholder, and the loading look.
@override final  Color? background;
/// The corner radius of the box.
@override final  BorderRadiusGeometry? borderRadius;
/// The color of the placeholder icon.
@override final  Color? iconColor;
/// The placeholder icon's width and height in logical px.
@override final  double? iconSize;
/// The text style of the placeholder label.
@override final  TextStyle? labelStyle;
/// The space between the placeholder icon and its label in logical px.
@override final  double? gap;
/// The distance from the box's top-end corner to the close button in
/// logical px.
@override final  double? closeInset;
/// The close button's own look, laid over the one it takes from the
/// picture under it; each field left null keeps that one. An opaque
/// background with no foreground draws an on-color X. A color set here
/// answers for its own contrast.
@override final  StratumIconButtonCustomStyle? closeButton;

/// Create a copy of StratumMediaStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumMediaStyleCopyWith<_StratumMediaStyle> get copyWith => __$StratumMediaStyleCopyWithImpl<_StratumMediaStyle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumMediaStyle&&(identical(other.background, background) || other.background == background)&&(identical(other.borderRadius, borderRadius) || other.borderRadius == borderRadius)&&(identical(other.iconColor, iconColor) || other.iconColor == iconColor)&&(identical(other.iconSize, iconSize) || other.iconSize == iconSize)&&(identical(other.labelStyle, labelStyle) || other.labelStyle == labelStyle)&&(identical(other.gap, gap) || other.gap == gap)&&(identical(other.closeInset, closeInset) || other.closeInset == closeInset)&&(identical(other.closeButton, closeButton) || other.closeButton == closeButton));
}


@override
int get hashCode {
    return Object.hash(runtimeType,background,borderRadius,iconColor,iconSize,labelStyle,gap,closeInset,closeButton);
}

@override
String toString() {
    return 'StratumMediaStyle(background: $background, borderRadius: $borderRadius, iconColor: $iconColor, iconSize: $iconSize, labelStyle: $labelStyle, gap: $gap, closeInset: $closeInset, closeButton: $closeButton)';
}


}

/// @nodoc
abstract mixin class _$StratumMediaStyleCopyWith<$Res> implements $StratumMediaStyleCopyWith<$Res> {
  factory _$StratumMediaStyleCopyWith(_StratumMediaStyle value, $Res Function(_StratumMediaStyle) _then) = __$StratumMediaStyleCopyWithImpl;
@override @useResult
$Res call({
 Color? background, BorderRadiusGeometry? borderRadius, Color? iconColor, double? iconSize, TextStyle? labelStyle, double? gap, double? closeInset, StratumIconButtonCustomStyle? closeButton
});


@override $StratumIconButtonCustomStyleCopyWith<$Res>? get closeButton;

}
/// @nodoc
class __$StratumMediaStyleCopyWithImpl<$Res>
    implements _$StratumMediaStyleCopyWith<$Res> {
  __$StratumMediaStyleCopyWithImpl(this._self, this._then);

  final _StratumMediaStyle _self;
  final $Res Function(_StratumMediaStyle) _then;

/// Create a copy of StratumMediaStyle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? background = freezed,Object? borderRadius = freezed,Object? iconColor = freezed,Object? iconSize = freezed,Object? labelStyle = freezed,Object? gap = freezed,Object? closeInset = freezed,Object? closeButton = freezed,}) {
  return _then(_StratumMediaStyle(
background: freezed == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as Color?,borderRadius: freezed == borderRadius ? _self.borderRadius : borderRadius // ignore: cast_nullable_to_non_nullable
as BorderRadiusGeometry?,iconColor: freezed == iconColor ? _self.iconColor : iconColor // ignore: cast_nullable_to_non_nullable
as Color?,iconSize: freezed == iconSize ? _self.iconSize : iconSize // ignore: cast_nullable_to_non_nullable
as double?,labelStyle: freezed == labelStyle ? _self.labelStyle : labelStyle // ignore: cast_nullable_to_non_nullable
as TextStyle?,gap: freezed == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double?,closeInset: freezed == closeInset ? _self.closeInset : closeInset // ignore: cast_nullable_to_non_nullable
as double?,closeButton: freezed == closeButton ? _self.closeButton : closeButton // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,
  ));
}

/// Create a copy of StratumMediaStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconButtonCustomStyleCopyWith<$Res>? get closeButton {
    if (_self.closeButton == null) {
    return null;
  }

  return $StratumIconButtonCustomStyleCopyWith<$Res>(_self.closeButton!, (value) {
    return _then(_self.copyWith(closeButton: value));
  });
}
}

// dart format on
