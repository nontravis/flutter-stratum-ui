// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_floated_audio_player_custom_style.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumFloatedAudioPlayerCustomStyle {

/// The fill of the bar.
 Color? get background;/// The color of the title, the time, and the button glyphs, except the
/// filled play button's, whose glyph sits on its own fill.
 Color? get foreground;/// The color of the bar's border.
 Color? get border;/// The corner radius of the bar.
 BorderRadiusGeometry? get borderRadius;/// The look of the scrubber's and the volume's tracks.
 StratumTrackCustomStyle? get track;/// The look of the icon buttons.
 StratumIconButtonCustomStyle? get button;/// The back button's glyph, such as one of another weight.
 IconData? get backIcon;/// The next button's glyph, such as one of another weight.
 IconData? get nextIcon;
/// Create a copy of StratumFloatedAudioPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumFloatedAudioPlayerCustomStyleCopyWith<StratumFloatedAudioPlayerCustomStyle> get copyWith => _$StratumFloatedAudioPlayerCustomStyleCopyWithImpl<StratumFloatedAudioPlayerCustomStyle>(this as StratumFloatedAudioPlayerCustomStyle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumFloatedAudioPlayerCustomStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumFloatedAudioPlayerCustomStyle&&(identical(other.background, _this.background) || other.background == _this.background)&&(identical(other.foreground, _this.foreground) || other.foreground == _this.foreground)&&(identical(other.border, _this.border) || other.border == _this.border)&&(identical(other.borderRadius, _this.borderRadius) || other.borderRadius == _this.borderRadius)&&(identical(other.track, _this.track) || other.track == _this.track)&&(identical(other.button, _this.button) || other.button == _this.button)&&(identical(other.backIcon, _this.backIcon) || other.backIcon == _this.backIcon)&&(identical(other.nextIcon, _this.nextIcon) || other.nextIcon == _this.nextIcon));
}


@override
int get hashCode {
  final _this = this as StratumFloatedAudioPlayerCustomStyle;
  return Object.hash(runtimeType,_this.background,_this.foreground,_this.border,_this.borderRadius,_this.track,_this.button,_this.backIcon,_this.nextIcon);
}

@override
String toString() {
  final _this = this as StratumFloatedAudioPlayerCustomStyle;
  return 'StratumFloatedAudioPlayerCustomStyle(background: ${_this.background}, foreground: ${_this.foreground}, border: ${_this.border}, borderRadius: ${_this.borderRadius}, track: ${_this.track}, button: ${_this.button}, backIcon: ${_this.backIcon}, nextIcon: ${_this.nextIcon})';
}


}

/// @nodoc
abstract mixin class $StratumFloatedAudioPlayerCustomStyleCopyWith<$Res>  {
  factory $StratumFloatedAudioPlayerCustomStyleCopyWith(StratumFloatedAudioPlayerCustomStyle value, $Res Function(StratumFloatedAudioPlayerCustomStyle) _then) = _$StratumFloatedAudioPlayerCustomStyleCopyWithImpl;
@useResult
$Res call({
 Color? background, Color? foreground, Color? border, BorderRadiusGeometry? borderRadius, StratumTrackCustomStyle? track, StratumIconButtonCustomStyle? button, IconData? backIcon, IconData? nextIcon
});


$StratumTrackCustomStyleCopyWith<$Res>? get track;$StratumIconButtonCustomStyleCopyWith<$Res>? get button;

}
/// @nodoc
class _$StratumFloatedAudioPlayerCustomStyleCopyWithImpl<$Res>
    implements $StratumFloatedAudioPlayerCustomStyleCopyWith<$Res> {
  _$StratumFloatedAudioPlayerCustomStyleCopyWithImpl(this._self, this._then);

  final StratumFloatedAudioPlayerCustomStyle _self;
  final $Res Function(StratumFloatedAudioPlayerCustomStyle) _then;

/// Create a copy of StratumFloatedAudioPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? background = freezed,Object? foreground = freezed,Object? border = freezed,Object? borderRadius = freezed,Object? track = freezed,Object? button = freezed,Object? backIcon = freezed,Object? nextIcon = freezed,}) {
  return _then(StratumFloatedAudioPlayerCustomStyle(
background: freezed == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as Color?,foreground: freezed == foreground ? _self.foreground : foreground // ignore: cast_nullable_to_non_nullable
as Color?,border: freezed == border ? _self.border : border // ignore: cast_nullable_to_non_nullable
as Color?,borderRadius: freezed == borderRadius ? _self.borderRadius : borderRadius // ignore: cast_nullable_to_non_nullable
as BorderRadiusGeometry?,track: freezed == track ? _self.track : track // ignore: cast_nullable_to_non_nullable
as StratumTrackCustomStyle?,button: freezed == button ? _self.button : button // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,backIcon: freezed == backIcon ? _self.backIcon : backIcon // ignore: cast_nullable_to_non_nullable
as IconData?,nextIcon: freezed == nextIcon ? _self.nextIcon : nextIcon // ignore: cast_nullable_to_non_nullable
as IconData?,
  ));
}
/// Create a copy of StratumFloatedAudioPlayerCustomStyle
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
}/// Create a copy of StratumFloatedAudioPlayerCustomStyle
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


class _StratumFloatedAudioPlayerCustomStyle implements StratumFloatedAudioPlayerCustomStyle {
  const _StratumFloatedAudioPlayerCustomStyle({this.background, this.foreground, this.border, this.borderRadius, this.track, this.button, this.backIcon, this.nextIcon});
  

/// The fill of the bar.
@override final  Color? background;
/// The color of the title, the time, and the button glyphs, except the
/// filled play button's, whose glyph sits on its own fill.
@override final  Color? foreground;
/// The color of the bar's border.
@override final  Color? border;
/// The corner radius of the bar.
@override final  BorderRadiusGeometry? borderRadius;
/// The look of the scrubber's and the volume's tracks.
@override final  StratumTrackCustomStyle? track;
/// The look of the icon buttons.
@override final  StratumIconButtonCustomStyle? button;
/// The back button's glyph, such as one of another weight.
@override final  IconData? backIcon;
/// The next button's glyph, such as one of another weight.
@override final  IconData? nextIcon;

/// Create a copy of StratumFloatedAudioPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumFloatedAudioPlayerCustomStyleCopyWith<_StratumFloatedAudioPlayerCustomStyle> get copyWith => __$StratumFloatedAudioPlayerCustomStyleCopyWithImpl<_StratumFloatedAudioPlayerCustomStyle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumFloatedAudioPlayerCustomStyle&&(identical(other.background, background) || other.background == background)&&(identical(other.foreground, foreground) || other.foreground == foreground)&&(identical(other.border, border) || other.border == border)&&(identical(other.borderRadius, borderRadius) || other.borderRadius == borderRadius)&&(identical(other.track, track) || other.track == track)&&(identical(other.button, button) || other.button == button)&&(identical(other.backIcon, backIcon) || other.backIcon == backIcon)&&(identical(other.nextIcon, nextIcon) || other.nextIcon == nextIcon));
}


@override
int get hashCode {
    return Object.hash(runtimeType,background,foreground,border,borderRadius,track,button,backIcon,nextIcon);
}

@override
String toString() {
    return 'StratumFloatedAudioPlayerCustomStyle(background: $background, foreground: $foreground, border: $border, borderRadius: $borderRadius, track: $track, button: $button, backIcon: $backIcon, nextIcon: $nextIcon)';
}


}

/// @nodoc
abstract mixin class _$StratumFloatedAudioPlayerCustomStyleCopyWith<$Res> implements $StratumFloatedAudioPlayerCustomStyleCopyWith<$Res> {
  factory _$StratumFloatedAudioPlayerCustomStyleCopyWith(_StratumFloatedAudioPlayerCustomStyle value, $Res Function(_StratumFloatedAudioPlayerCustomStyle) _then) = __$StratumFloatedAudioPlayerCustomStyleCopyWithImpl;
@override @useResult
$Res call({
 Color? background, Color? foreground, Color? border, BorderRadiusGeometry? borderRadius, StratumTrackCustomStyle? track, StratumIconButtonCustomStyle? button, IconData? backIcon, IconData? nextIcon
});


@override $StratumTrackCustomStyleCopyWith<$Res>? get track;@override $StratumIconButtonCustomStyleCopyWith<$Res>? get button;

}
/// @nodoc
class __$StratumFloatedAudioPlayerCustomStyleCopyWithImpl<$Res>
    implements _$StratumFloatedAudioPlayerCustomStyleCopyWith<$Res> {
  __$StratumFloatedAudioPlayerCustomStyleCopyWithImpl(this._self, this._then);

  final _StratumFloatedAudioPlayerCustomStyle _self;
  final $Res Function(_StratumFloatedAudioPlayerCustomStyle) _then;

/// Create a copy of StratumFloatedAudioPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? background = freezed,Object? foreground = freezed,Object? border = freezed,Object? borderRadius = freezed,Object? track = freezed,Object? button = freezed,Object? backIcon = freezed,Object? nextIcon = freezed,}) {
  return _then(_StratumFloatedAudioPlayerCustomStyle(
background: freezed == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as Color?,foreground: freezed == foreground ? _self.foreground : foreground // ignore: cast_nullable_to_non_nullable
as Color?,border: freezed == border ? _self.border : border // ignore: cast_nullable_to_non_nullable
as Color?,borderRadius: freezed == borderRadius ? _self.borderRadius : borderRadius // ignore: cast_nullable_to_non_nullable
as BorderRadiusGeometry?,track: freezed == track ? _self.track : track // ignore: cast_nullable_to_non_nullable
as StratumTrackCustomStyle?,button: freezed == button ? _self.button : button // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,backIcon: freezed == backIcon ? _self.backIcon : backIcon // ignore: cast_nullable_to_non_nullable
as IconData?,nextIcon: freezed == nextIcon ? _self.nextIcon : nextIcon // ignore: cast_nullable_to_non_nullable
as IconData?,
  ));
}

/// Create a copy of StratumFloatedAudioPlayerCustomStyle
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
}/// Create a copy of StratumFloatedAudioPlayerCustomStyle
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
