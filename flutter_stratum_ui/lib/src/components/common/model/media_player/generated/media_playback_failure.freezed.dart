// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../media_playback_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MediaPlaybackFailure {

/// Whether another load can help; a player offers Retry only then.
 bool get canRetry;
/// Create a copy of MediaPlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaPlaybackFailureCopyWith<MediaPlaybackFailure> get copyWith => _$MediaPlaybackFailureCopyWithImpl<MediaPlaybackFailure>(this as MediaPlaybackFailure, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MediaPlaybackFailure;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaPlaybackFailure&&(identical(other.canRetry, _this.canRetry) || other.canRetry == _this.canRetry));
}


@override
int get hashCode {
  final _this = this as MediaPlaybackFailure;
  return Object.hash(runtimeType,_this.canRetry);
}

@override
String toString() {
  final _this = this as MediaPlaybackFailure;
  return 'MediaPlaybackFailure(canRetry: ${_this.canRetry})';
}


}

/// @nodoc
abstract mixin class $MediaPlaybackFailureCopyWith<$Res>  {
  factory $MediaPlaybackFailureCopyWith(MediaPlaybackFailure value, $Res Function(MediaPlaybackFailure) _then) = _$MediaPlaybackFailureCopyWithImpl;
@useResult
$Res call({
 bool canRetry
});




}
/// @nodoc
class _$MediaPlaybackFailureCopyWithImpl<$Res>
    implements $MediaPlaybackFailureCopyWith<$Res> {
  _$MediaPlaybackFailureCopyWithImpl(this._self, this._then);

  final MediaPlaybackFailure _self;
  final $Res Function(MediaPlaybackFailure) _then;

/// Create a copy of MediaPlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canRetry = null,}) {
  return _then(MediaPlaybackFailure(
canRetry: null == canRetry ? _self.canRetry : canRetry // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _MediaPlaybackFailure implements MediaPlaybackFailure {
  const _MediaPlaybackFailure({required this.canRetry});
  

/// Whether another load can help; a player offers Retry only then.
@override final  bool canRetry;

/// Create a copy of MediaPlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaPlaybackFailureCopyWith<_MediaPlaybackFailure> get copyWith => __$MediaPlaybackFailureCopyWithImpl<_MediaPlaybackFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaPlaybackFailure&&(identical(other.canRetry, canRetry) || other.canRetry == canRetry));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canRetry);
}

@override
String toString() {
    return 'MediaPlaybackFailure(canRetry: $canRetry)';
}


}

/// @nodoc
abstract mixin class _$MediaPlaybackFailureCopyWith<$Res> implements $MediaPlaybackFailureCopyWith<$Res> {
  factory _$MediaPlaybackFailureCopyWith(_MediaPlaybackFailure value, $Res Function(_MediaPlaybackFailure) _then) = __$MediaPlaybackFailureCopyWithImpl;
@override @useResult
$Res call({
 bool canRetry
});




}
/// @nodoc
class __$MediaPlaybackFailureCopyWithImpl<$Res>
    implements _$MediaPlaybackFailureCopyWith<$Res> {
  __$MediaPlaybackFailureCopyWithImpl(this._self, this._then);

  final _MediaPlaybackFailure _self;
  final $Res Function(_MediaPlaybackFailure) _then;

/// Create a copy of MediaPlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canRetry = null,}) {
  return _then(_MediaPlaybackFailure(
canRetry: null == canRetry ? _self.canRetry : canRetry // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
