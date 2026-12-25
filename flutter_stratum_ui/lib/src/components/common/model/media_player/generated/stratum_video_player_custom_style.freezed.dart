// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_video_player_custom_style.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumVideoPlayerCustomStyle {

/// The color behind the controls: the floating bar's fill, and the opaque
/// end of the faded style's gradient, which still fades out above it.
 Color? get controlsBackground;/// The color of the time and the button glyphs.
 Color? get foreground;/// The color of the player's border.
 Color? get border;/// The corner radius of the player.
 BorderRadiusGeometry? get borderRadius;/// The look of the scrubber's track.
 StratumTrackCustomStyle? get track;/// The look of the icon buttons.
 StratumIconButtonCustomStyle? get button;/// The fill behind a caption.
 Color? get captionBackground;/// The text style of a caption.
 TextStyle? get captionStyle;
/// Create a copy of StratumVideoPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumVideoPlayerCustomStyleCopyWith<StratumVideoPlayerCustomStyle> get copyWith => _$StratumVideoPlayerCustomStyleCopyWithImpl<StratumVideoPlayerCustomStyle>(this as StratumVideoPlayerCustomStyle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumVideoPlayerCustomStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumVideoPlayerCustomStyle&&(identical(other.controlsBackground, _this.controlsBackground) || other.controlsBackground == _this.controlsBackground)&&(identical(other.foreground, _this.foreground) || other.foreground == _this.foreground)&&(identical(other.border, _this.border) || other.border == _this.border)&&(identical(other.borderRadius, _this.borderRadius) || other.borderRadius == _this.borderRadius)&&(identical(other.track, _this.track) || other.track == _this.track)&&(identical(other.button, _this.button) || other.button == _this.button)&&(identical(other.captionBackground, _this.captionBackground) || other.captionBackground == _this.captionBackground)&&(identical(other.captionStyle, _this.captionStyle) || other.captionStyle == _this.captionStyle));
}


@override
int get hashCode {
  final _this = this as StratumVideoPlayerCustomStyle;
  return Object.hash(runtimeType,_this.controlsBackground,_this.foreground,_this.border,_this.borderRadius,_this.track,_this.button,_this.captionBackground,_this.captionStyle);
}

@override
String toString() {
  final _this = this as StratumVideoPlayerCustomStyle;
  return 'StratumVideoPlayerCustomStyle(controlsBackground: ${_this.controlsBackground}, foreground: ${_this.foreground}, border: ${_this.border}, borderRadius: ${_this.borderRadius}, track: ${_this.track}, button: ${_this.button}, captionBackground: ${_this.captionBackground}, captionStyle: ${_this.captionStyle})';
}


}

/// @nodoc
abstract mixin class $StratumVideoPlayerCustomStyleCopyWith<$Res>  {
  factory $StratumVideoPlayerCustomStyleCopyWith(StratumVideoPlayerCustomStyle value, $Res Function(StratumVideoPlayerCustomStyle) _then) = _$StratumVideoPlayerCustomStyleCopyWithImpl;
@useResult
$Res call({
 Color? controlsBackground, Color? foreground, Color? border, BorderRadiusGeometry? borderRadius, StratumTrackCustomStyle? track, StratumIconButtonCustomStyle? button, Color? captionBackground, TextStyle? captionStyle
});


$StratumTrackCustomStyleCopyWith<$Res>? get track;$StratumIconButtonCustomStyleCopyWith<$Res>? get button;

}
/// @nodoc
class _$StratumVideoPlayerCustomStyleCopyWithImpl<$Res>
    implements $StratumVideoPlayerCustomStyleCopyWith<$Res> {
  _$StratumVideoPlayerCustomStyleCopyWithImpl(this._self, this._then);

  final StratumVideoPlayerCustomStyle _self;
  final $Res Function(StratumVideoPlayerCustomStyle) _then;

/// Create a copy of StratumVideoPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? controlsBackground = freezed,Object? foreground = freezed,Object? border = freezed,Object? borderRadius = freezed,Object? track = freezed,Object? button = freezed,Object? captionBackground = freezed,Object? captionStyle = freezed,}) {
  return _then(StratumVideoPlayerCustomStyle(
controlsBackground: freezed == controlsBackground ? _self.controlsBackground : controlsBackground // ignore: cast_nullable_to_non_nullable
as Color?,foreground: freezed == foreground ? _self.foreground : foreground // ignore: cast_nullable_to_non_nullable
as Color?,border: freezed == border ? _self.border : border // ignore: cast_nullable_to_non_nullable
as Color?,borderRadius: freezed == borderRadius ? _self.borderRadius : borderRadius // ignore: cast_nullable_to_non_nullable
as BorderRadiusGeometry?,track: freezed == track ? _self.track : track // ignore: cast_nullable_to_non_nullable
as StratumTrackCustomStyle?,button: freezed == button ? _self.button : button // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,captionBackground: freezed == captionBackground ? _self.captionBackground : captionBackground // ignore: cast_nullable_to_non_nullable
as Color?,captionStyle: freezed == captionStyle ? _self.captionStyle : captionStyle // ignore: cast_nullable_to_non_nullable
as TextStyle?,
  ));
}
/// Create a copy of StratumVideoPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTrackCustomStyleCopyWith<$Res>? get track {
    if (_self.track == null) {
    return null;
  }

  return $StratumTrackCustomStyleCopyWith<$Res>(_self.track!, (value) {
    return _then(_self.copyWith(track: value));
  });
}/// Create a copy of StratumVideoPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconButtonCustomStyleCopyWith<$Res>? get button {
    if (_self.button == null) {
    return null;
  }

  return $StratumIconButtonCustomStyleCopyWith<$Res>(_self.button!, (value) {
    return _then(_self.copyWith(button: value));
  });
}
}



/// @nodoc


class _StratumVideoPlayerCustomStyle implements StratumVideoPlayerCustomStyle {
  const _StratumVideoPlayerCustomStyle({this.controlsBackground, this.foreground, this.border, this.borderRadius, this.track, this.button, this.captionBackground, this.captionStyle});
  

/// The color behind the controls: the floating bar's fill, and the opaque
/// end of the faded style's gradient, which still fades out above it.
@override final  Color? controlsBackground;
/// The color of the time and the button glyphs.
@override final  Color? foreground;
/// The color of the player's border.
@override final  Color? border;
/// The corner radius of the player.
@override final  BorderRadiusGeometry? borderRadius;
/// The look of the scrubber's track.
@override final  StratumTrackCustomStyle? track;
/// The look of the icon buttons.
@override final  StratumIconButtonCustomStyle? button;
/// The fill behind a caption.
@override final  Color? captionBackground;
/// The text style of a caption.
@override final  TextStyle? captionStyle;

/// Create a copy of StratumVideoPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumVideoPlayerCustomStyleCopyWith<_StratumVideoPlayerCustomStyle> get copyWith => __$StratumVideoPlayerCustomStyleCopyWithImpl<_StratumVideoPlayerCustomStyle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumVideoPlayerCustomStyle&&(identical(other.controlsBackground, controlsBackground) || other.controlsBackground == controlsBackground)&&(identical(other.foreground, foreground) || other.foreground == foreground)&&(identical(other.border, border) || other.border == border)&&(identical(other.borderRadius, borderRadius) || other.borderRadius == borderRadius)&&(identical(other.track, track) || other.track == track)&&(identical(other.button, button) || other.button == button)&&(identical(other.captionBackground, captionBackground) || other.captionBackground == captionBackground)&&(identical(other.captionStyle, captionStyle) || other.captionStyle == captionStyle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,controlsBackground,foreground,border,borderRadius,track,button,captionBackground,captionStyle);
}

@override
String toString() {
    return 'StratumVideoPlayerCustomStyle(controlsBackground: $controlsBackground, foreground: $foreground, border: $border, borderRadius: $borderRadius, track: $track, button: $button, captionBackground: $captionBackground, captionStyle: $captionStyle)';
}


}

/// @nodoc
abstract mixin class _$StratumVideoPlayerCustomStyleCopyWith<$Res> implements $StratumVideoPlayerCustomStyleCopyWith<$Res> {
  factory _$StratumVideoPlayerCustomStyleCopyWith(_StratumVideoPlayerCustomStyle value, $Res Function(_StratumVideoPlayerCustomStyle) _then) = __$StratumVideoPlayerCustomStyleCopyWithImpl;
@override @useResult
$Res call({
 Color? controlsBackground, Color? foreground, Color? border, BorderRadiusGeometry? borderRadius, StratumTrackCustomStyle? track, StratumIconButtonCustomStyle? button, Color? captionBackground, TextStyle? captionStyle
});


@override $StratumTrackCustomStyleCopyWith<$Res>? get track;@override $StratumIconButtonCustomStyleCopyWith<$Res>? get button;

}
/// @nodoc
class __$StratumVideoPlayerCustomStyleCopyWithImpl<$Res>
    implements _$StratumVideoPlayerCustomStyleCopyWith<$Res> {
  __$StratumVideoPlayerCustomStyleCopyWithImpl(this._self, this._then);

  final _StratumVideoPlayerCustomStyle _self;
  final $Res Function(_StratumVideoPlayerCustomStyle) _then;

/// Create a copy of StratumVideoPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? controlsBackground = freezed,Object? foreground = freezed,Object? border = freezed,Object? borderRadius = freezed,Object? track = freezed,Object? button = freezed,Object? captionBackground = freezed,Object? captionStyle = freezed,}) {
  return _then(_StratumVideoPlayerCustomStyle(
controlsBackground: freezed == controlsBackground ? _self.controlsBackground : controlsBackground // ignore: cast_nullable_to_non_nullable
as Color?,foreground: freezed == foreground ? _self.foreground : foreground // ignore: cast_nullable_to_non_nullable
as Color?,border: freezed == border ? _self.border : border // ignore: cast_nullable_to_non_nullable
as Color?,borderRadius: freezed == borderRadius ? _self.borderRadius : borderRadius // ignore: cast_nullable_to_non_nullable
as BorderRadiusGeometry?,track: freezed == track ? _self.track : track // ignore: cast_nullable_to_non_nullable
as StratumTrackCustomStyle?,button: freezed == button ? _self.button : button // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,captionBackground: freezed == captionBackground ? _self.captionBackground : captionBackground // ignore: cast_nullable_to_non_nullable
as Color?,captionStyle: freezed == captionStyle ? _self.captionStyle : captionStyle // ignore: cast_nullable_to_non_nullable
as TextStyle?,
  ));
}

/// Create a copy of StratumVideoPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTrackCustomStyleCopyWith<$Res>? get track {
    if (_self.track == null) {
    return null;
  }

  return $StratumTrackCustomStyleCopyWith<$Res>(_self.track!, (value) {
    return _then(_self.copyWith(track: value));
  });
}/// Create a copy of StratumVideoPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconButtonCustomStyleCopyWith<$Res>? get button {
    if (_self.button == null) {
    return null;
  }

  return $StratumIconButtonCustomStyleCopyWith<$Res>(_self.button!, (value) {
    return _then(_self.copyWith(button: value));
  });
}
}

// dart format on
