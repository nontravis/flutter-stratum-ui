// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_inline_audio_player_custom_style.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumInlineAudioPlayerCustomStyle {

/// The fill of the player's box.
 Color? get background;/// The color of the time and the button glyphs.
 Color? get foreground;/// The color of the box's border.
 Color? get border;/// The corner radius of the box.
 BorderRadiusGeometry? get borderRadius;/// The look of the scrubber's track.
 StratumTrackCustomStyle? get track;/// The look of the play and volume buttons; the Retry button keeps its own.
 StratumIconButtonCustomStyle? get button;
/// Create a copy of StratumInlineAudioPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumInlineAudioPlayerCustomStyleCopyWith<StratumInlineAudioPlayerCustomStyle> get copyWith => _$StratumInlineAudioPlayerCustomStyleCopyWithImpl<StratumInlineAudioPlayerCustomStyle>(this as StratumInlineAudioPlayerCustomStyle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumInlineAudioPlayerCustomStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumInlineAudioPlayerCustomStyle&&(identical(other.background, _this.background) || other.background == _this.background)&&(identical(other.foreground, _this.foreground) || other.foreground == _this.foreground)&&(identical(other.border, _this.border) || other.border == _this.border)&&(identical(other.borderRadius, _this.borderRadius) || other.borderRadius == _this.borderRadius)&&(identical(other.track, _this.track) || other.track == _this.track)&&(identical(other.button, _this.button) || other.button == _this.button));
}


@override
int get hashCode {
  final _this = this as StratumInlineAudioPlayerCustomStyle;
  return Object.hash(runtimeType,_this.background,_this.foreground,_this.border,_this.borderRadius,_this.track,_this.button);
}

@override
String toString() {
  final _this = this as StratumInlineAudioPlayerCustomStyle;
  return 'StratumInlineAudioPlayerCustomStyle(background: ${_this.background}, foreground: ${_this.foreground}, border: ${_this.border}, borderRadius: ${_this.borderRadius}, track: ${_this.track}, button: ${_this.button})';
}


}

/// @nodoc
abstract mixin class $StratumInlineAudioPlayerCustomStyleCopyWith<$Res>  {
  factory $StratumInlineAudioPlayerCustomStyleCopyWith(StratumInlineAudioPlayerCustomStyle value, $Res Function(StratumInlineAudioPlayerCustomStyle) _then) = _$StratumInlineAudioPlayerCustomStyleCopyWithImpl;
@useResult
$Res call({
 Color? background, Color? foreground, Color? border, BorderRadiusGeometry? borderRadius, StratumTrackCustomStyle? track, StratumIconButtonCustomStyle? button
});


$StratumTrackCustomStyleCopyWith<$Res>? get track;$StratumIconButtonCustomStyleCopyWith<$Res>? get button;

}
/// @nodoc
class _$StratumInlineAudioPlayerCustomStyleCopyWithImpl<$Res>
    implements $StratumInlineAudioPlayerCustomStyleCopyWith<$Res> {
  _$StratumInlineAudioPlayerCustomStyleCopyWithImpl(this._self, this._then);

  final StratumInlineAudioPlayerCustomStyle _self;
  final $Res Function(StratumInlineAudioPlayerCustomStyle) _then;

/// Create a copy of StratumInlineAudioPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? background = freezed,Object? foreground = freezed,Object? border = freezed,Object? borderRadius = freezed,Object? track = freezed,Object? button = freezed,}) {
  return _then(StratumInlineAudioPlayerCustomStyle(
background: freezed == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as Color?,foreground: freezed == foreground ? _self.foreground : foreground // ignore: cast_nullable_to_non_nullable
as Color?,border: freezed == border ? _self.border : border // ignore: cast_nullable_to_non_nullable
as Color?,borderRadius: freezed == borderRadius ? _self.borderRadius : borderRadius // ignore: cast_nullable_to_non_nullable
as BorderRadiusGeometry?,track: freezed == track ? _self.track : track // ignore: cast_nullable_to_non_nullable
as StratumTrackCustomStyle?,button: freezed == button ? _self.button : button // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,
  ));
}
/// Create a copy of StratumInlineAudioPlayerCustomStyle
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
}/// Create a copy of StratumInlineAudioPlayerCustomStyle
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


class _StratumInlineAudioPlayerCustomStyle implements StratumInlineAudioPlayerCustomStyle {
  const _StratumInlineAudioPlayerCustomStyle({this.background, this.foreground, this.border, this.borderRadius, this.track, this.button});
  

/// The fill of the player's box.
@override final  Color? background;
/// The color of the time and the button glyphs.
@override final  Color? foreground;
/// The color of the box's border.
@override final  Color? border;
/// The corner radius of the box.
@override final  BorderRadiusGeometry? borderRadius;
/// The look of the scrubber's track.
@override final  StratumTrackCustomStyle? track;
/// The look of the play and volume buttons; the Retry button keeps its own.
@override final  StratumIconButtonCustomStyle? button;

/// Create a copy of StratumInlineAudioPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumInlineAudioPlayerCustomStyleCopyWith<_StratumInlineAudioPlayerCustomStyle> get copyWith => __$StratumInlineAudioPlayerCustomStyleCopyWithImpl<_StratumInlineAudioPlayerCustomStyle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumInlineAudioPlayerCustomStyle&&(identical(other.background, background) || other.background == background)&&(identical(other.foreground, foreground) || other.foreground == foreground)&&(identical(other.border, border) || other.border == border)&&(identical(other.borderRadius, borderRadius) || other.borderRadius == borderRadius)&&(identical(other.track, track) || other.track == track)&&(identical(other.button, button) || other.button == button));
}


@override
int get hashCode {
    return Object.hash(runtimeType,background,foreground,border,borderRadius,track,button);
}

@override
String toString() {
    return 'StratumInlineAudioPlayerCustomStyle(background: $background, foreground: $foreground, border: $border, borderRadius: $borderRadius, track: $track, button: $button)';
}


}

/// @nodoc
abstract mixin class _$StratumInlineAudioPlayerCustomStyleCopyWith<$Res> implements $StratumInlineAudioPlayerCustomStyleCopyWith<$Res> {
  factory _$StratumInlineAudioPlayerCustomStyleCopyWith(_StratumInlineAudioPlayerCustomStyle value, $Res Function(_StratumInlineAudioPlayerCustomStyle) _then) = __$StratumInlineAudioPlayerCustomStyleCopyWithImpl;
@override @useResult
$Res call({
 Color? background, Color? foreground, Color? border, BorderRadiusGeometry? borderRadius, StratumTrackCustomStyle? track, StratumIconButtonCustomStyle? button
});


@override $StratumTrackCustomStyleCopyWith<$Res>? get track;@override $StratumIconButtonCustomStyleCopyWith<$Res>? get button;

}
/// @nodoc
class __$StratumInlineAudioPlayerCustomStyleCopyWithImpl<$Res>
    implements _$StratumInlineAudioPlayerCustomStyleCopyWith<$Res> {
  __$StratumInlineAudioPlayerCustomStyleCopyWithImpl(this._self, this._then);

  final _StratumInlineAudioPlayerCustomStyle _self;
  final $Res Function(_StratumInlineAudioPlayerCustomStyle) _then;

/// Create a copy of StratumInlineAudioPlayerCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? background = freezed,Object? foreground = freezed,Object? border = freezed,Object? borderRadius = freezed,Object? track = freezed,Object? button = freezed,}) {
  return _then(_StratumInlineAudioPlayerCustomStyle(
background: freezed == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as Color?,foreground: freezed == foreground ? _self.foreground : foreground // ignore: cast_nullable_to_non_nullable
as Color?,border: freezed == border ? _self.border : border // ignore: cast_nullable_to_non_nullable
as Color?,borderRadius: freezed == borderRadius ? _self.borderRadius : borderRadius // ignore: cast_nullable_to_non_nullable
as BorderRadiusGeometry?,track: freezed == track ? _self.track : track // ignore: cast_nullable_to_non_nullable
as StratumTrackCustomStyle?,button: freezed == button ? _self.button : button // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,
  ));
}

/// Create a copy of StratumInlineAudioPlayerCustomStyle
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
}/// Create a copy of StratumInlineAudioPlayerCustomStyle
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
