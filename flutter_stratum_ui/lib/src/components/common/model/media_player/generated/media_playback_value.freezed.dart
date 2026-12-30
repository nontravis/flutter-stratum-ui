// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../media_playback_value.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MediaPlaybackValue {

 MediaPlaybackPhase get phase;/// Whether the clip was asked to play: true from the call of `play` on,
/// also while it loads or buffers, and false at a pause, a refused play,
/// an end, and a failure.
 bool get isPlaying;/// Whether playback waits for more of the clip.
 bool get isBuffering;/// Whether the clip played to its end; [position] may be back at zero.
 bool get isEnded; Duration get position;/// The length of the clip; null while it is not known, and always while
/// [isLive].
 Duration? get duration;/// Whether the clip is a live stream, which takes no seek and ends only
/// where the engine says so.
 bool get isLive;/// From 0 to 1, kept while [isMuted].
 double get volume; bool get isMuted;/// The playback rate, where 1 is the normal speed.
 double get speed;/// The captions that are on; null when they are off.
 MediaCaptionTrack? get captionTrack;/// Set while [phase] is [MediaPlaybackPhase.failed], else null.
 MediaPlaybackFailure? get failure;
/// Create a copy of MediaPlaybackValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaPlaybackValueCopyWith<MediaPlaybackValue> get copyWith => _$MediaPlaybackValueCopyWithImpl<MediaPlaybackValue>(this as MediaPlaybackValue, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MediaPlaybackValue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaPlaybackValue&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.isPlaying, _this.isPlaying) || other.isPlaying == _this.isPlaying)&&(identical(other.isBuffering, _this.isBuffering) || other.isBuffering == _this.isBuffering)&&(identical(other.isEnded, _this.isEnded) || other.isEnded == _this.isEnded)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.isLive, _this.isLive) || other.isLive == _this.isLive)&&(identical(other.volume, _this.volume) || other.volume == _this.volume)&&(identical(other.isMuted, _this.isMuted) || other.isMuted == _this.isMuted)&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.captionTrack, _this.captionTrack) || other.captionTrack == _this.captionTrack)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as MediaPlaybackValue;
  return Object.hash(runtimeType,_this.phase,_this.isPlaying,_this.isBuffering,_this.isEnded,_this.position,_this.duration,_this.isLive,_this.volume,_this.isMuted,_this.speed,_this.captionTrack,_this.failure);
}

@override
String toString() {
  final _this = this as MediaPlaybackValue;
  return 'MediaPlaybackValue(phase: ${_this.phase}, isPlaying: ${_this.isPlaying}, isBuffering: ${_this.isBuffering}, isEnded: ${_this.isEnded}, position: ${_this.position}, duration: ${_this.duration}, isLive: ${_this.isLive}, volume: ${_this.volume}, isMuted: ${_this.isMuted}, speed: ${_this.speed}, captionTrack: ${_this.captionTrack}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $MediaPlaybackValueCopyWith<$Res>  {
  factory $MediaPlaybackValueCopyWith(MediaPlaybackValue value, $Res Function(MediaPlaybackValue) _then) = _$MediaPlaybackValueCopyWithImpl;
@useResult
$Res call({
 MediaPlaybackPhase phase, bool isPlaying, bool isBuffering, bool isEnded, Duration position, Duration? duration, bool isLive, double volume, bool isMuted, double speed, MediaCaptionTrack? captionTrack, MediaPlaybackFailure? failure
});


$MediaCaptionTrackCopyWith<$Res>? get captionTrack;$MediaPlaybackFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$MediaPlaybackValueCopyWithImpl<$Res>
    implements $MediaPlaybackValueCopyWith<$Res> {
  _$MediaPlaybackValueCopyWithImpl(this._self, this._then);

  final MediaPlaybackValue _self;
  final $Res Function(MediaPlaybackValue) _then;

/// Create a copy of MediaPlaybackValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? isPlaying = null,Object? isBuffering = null,Object? isEnded = null,Object? position = null,Object? duration = freezed,Object? isLive = null,Object? volume = null,Object? isMuted = null,Object? speed = null,Object? captionTrack = freezed,Object? failure = freezed,}) {
  return _then(MediaPlaybackValue(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as MediaPlaybackPhase,isPlaying: null == isPlaying ? _self.isPlaying : isPlaying // ignore: cast_nullable_to_non_nullable
as bool,isBuffering: null == isBuffering ? _self.isBuffering : isBuffering // ignore: cast_nullable_to_non_nullable
as bool,isEnded: null == isEnded ? _self.isEnded : isEnded // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,isMuted: null == isMuted ? _self.isMuted : isMuted // ignore: cast_nullable_to_non_nullable
as bool,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,captionTrack: freezed == captionTrack ? _self.captionTrack : captionTrack // ignore: cast_nullable_to_non_nullable
as MediaCaptionTrack?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as MediaPlaybackFailure?,
  ));
}
/// Create a copy of MediaPlaybackValue
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaCaptionTrackCopyWith<$Res>? get captionTrack {
    if (_self.captionTrack == null) {
    return null;
  }

  return $MediaCaptionTrackCopyWith<$Res>(_self.captionTrack!, (value) {
    return _then(_self.copyWith(captionTrack: value));
  });
}/// Create a copy of MediaPlaybackValue
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaPlaybackFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $MediaPlaybackFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}



/// @nodoc


class _MediaPlaybackValue extends MediaPlaybackValue {
  const _MediaPlaybackValue({this.phase = MediaPlaybackPhase.idle, this.isPlaying = false, this.isBuffering = false, this.isEnded = false, this.position = Duration.zero, this.duration, this.isLive = false, this.volume = 1, this.isMuted = false, this.speed = 1, this.captionTrack, this.failure}): super._();
  

@override@JsonKey() final  MediaPlaybackPhase phase;
/// Whether the clip was asked to play: true from the call of `play` on,
/// also while it loads or buffers, and false at a pause, a refused play,
/// an end, and a failure.
@override@JsonKey() final  bool isPlaying;
/// Whether playback waits for more of the clip.
@override@JsonKey() final  bool isBuffering;
/// Whether the clip played to its end; [position] may be back at zero.
@override@JsonKey() final  bool isEnded;
@override@JsonKey() final  Duration position;
/// The length of the clip; null while it is not known, and always while
/// [isLive].
@override final  Duration? duration;
/// Whether the clip is a live stream, which takes no seek and ends only
/// where the engine says so.
@override@JsonKey() final  bool isLive;
/// From 0 to 1, kept while [isMuted].
@override@JsonKey() final  double volume;
@override@JsonKey() final  bool isMuted;
/// The playback rate, where 1 is the normal speed.
@override@JsonKey() final  double speed;
/// The captions that are on; null when they are off.
@override final  MediaCaptionTrack? captionTrack;
/// Set while [phase] is [MediaPlaybackPhase.failed], else null.
@override final  MediaPlaybackFailure? failure;

/// Create a copy of MediaPlaybackValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaPlaybackValueCopyWith<_MediaPlaybackValue> get copyWith => __$MediaPlaybackValueCopyWithImpl<_MediaPlaybackValue>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaPlaybackValue&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.isPlaying, isPlaying) || other.isPlaying == isPlaying)&&(identical(other.isBuffering, isBuffering) || other.isBuffering == isBuffering)&&(identical(other.isEnded, isEnded) || other.isEnded == isEnded)&&(identical(other.position, position) || other.position == position)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.isLive, isLive) || other.isLive == isLive)&&(identical(other.volume, volume) || other.volume == volume)&&(identical(other.isMuted, isMuted) || other.isMuted == isMuted)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.captionTrack, captionTrack) || other.captionTrack == captionTrack)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,isPlaying,isBuffering,isEnded,position,duration,isLive,volume,isMuted,speed,captionTrack,failure);
}

@override
String toString() {
    return 'MediaPlaybackValue(phase: $phase, isPlaying: $isPlaying, isBuffering: $isBuffering, isEnded: $isEnded, position: $position, duration: $duration, isLive: $isLive, volume: $volume, isMuted: $isMuted, speed: $speed, captionTrack: $captionTrack, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$MediaPlaybackValueCopyWith<$Res> implements $MediaPlaybackValueCopyWith<$Res> {
  factory _$MediaPlaybackValueCopyWith(_MediaPlaybackValue value, $Res Function(_MediaPlaybackValue) _then) = __$MediaPlaybackValueCopyWithImpl;
@override @useResult
$Res call({
 MediaPlaybackPhase phase, bool isPlaying, bool isBuffering, bool isEnded, Duration position, Duration? duration, bool isLive, double volume, bool isMuted, double speed, MediaCaptionTrack? captionTrack, MediaPlaybackFailure? failure
});


@override $MediaCaptionTrackCopyWith<$Res>? get captionTrack;@override $MediaPlaybackFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$MediaPlaybackValueCopyWithImpl<$Res>
    implements _$MediaPlaybackValueCopyWith<$Res> {
  __$MediaPlaybackValueCopyWithImpl(this._self, this._then);

  final _MediaPlaybackValue _self;
  final $Res Function(_MediaPlaybackValue) _then;

/// Create a copy of MediaPlaybackValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? isPlaying = null,Object? isBuffering = null,Object? isEnded = null,Object? position = null,Object? duration = freezed,Object? isLive = null,Object? volume = null,Object? isMuted = null,Object? speed = null,Object? captionTrack = freezed,Object? failure = freezed,}) {
  return _then(_MediaPlaybackValue(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as MediaPlaybackPhase,isPlaying: null == isPlaying ? _self.isPlaying : isPlaying // ignore: cast_nullable_to_non_nullable
as bool,isBuffering: null == isBuffering ? _self.isBuffering : isBuffering // ignore: cast_nullable_to_non_nullable
as bool,isEnded: null == isEnded ? _self.isEnded : isEnded // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,isMuted: null == isMuted ? _self.isMuted : isMuted // ignore: cast_nullable_to_non_nullable
as bool,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,captionTrack: freezed == captionTrack ? _self.captionTrack : captionTrack // ignore: cast_nullable_to_non_nullable
as MediaCaptionTrack?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as MediaPlaybackFailure?,
  ));
}

/// Create a copy of MediaPlaybackValue
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaCaptionTrackCopyWith<$Res>? get captionTrack {
    if (_self.captionTrack == null) {
    return null;
  }

  return $MediaCaptionTrackCopyWith<$Res>(_self.captionTrack!, (value) {
    return _then(_self.copyWith(captionTrack: value));
  });
}/// Create a copy of MediaPlaybackValue
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaPlaybackFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $MediaPlaybackFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
