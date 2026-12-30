// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../media_caption_cue.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MediaCaptionCue {

 Duration get start; Duration get end; String get text;
/// Create a copy of MediaCaptionCue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaCaptionCueCopyWith<MediaCaptionCue> get copyWith => _$MediaCaptionCueCopyWithImpl<MediaCaptionCue>(this as MediaCaptionCue, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MediaCaptionCue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaCaptionCue&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.text, _this.text) || other.text == _this.text));
}


@override
int get hashCode {
  final _this = this as MediaCaptionCue;
  return Object.hash(runtimeType,_this.start,_this.end,_this.text);
}

@override
String toString() {
  final _this = this as MediaCaptionCue;
  return 'MediaCaptionCue(start: ${_this.start}, end: ${_this.end}, text: ${_this.text})';
}


}

/// @nodoc
abstract mixin class $MediaCaptionCueCopyWith<$Res>  {
  factory $MediaCaptionCueCopyWith(MediaCaptionCue value, $Res Function(MediaCaptionCue) _then) = _$MediaCaptionCueCopyWithImpl;
@useResult
$Res call({
 Duration start, Duration end, String text
});




}
/// @nodoc
class _$MediaCaptionCueCopyWithImpl<$Res>
    implements $MediaCaptionCueCopyWith<$Res> {
  _$MediaCaptionCueCopyWithImpl(this._self, this._then);

  final MediaCaptionCue _self;
  final $Res Function(MediaCaptionCue) _then;

/// Create a copy of MediaCaptionCue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,Object? text = null,}) {
  return _then(MediaCaptionCue(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Duration,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as Duration,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _MediaCaptionCue implements MediaCaptionCue {
  const _MediaCaptionCue({required this.start, required this.end, required this.text});
  

@override final  Duration start;
@override final  Duration end;
@override final  String text;

/// Create a copy of MediaCaptionCue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaCaptionCueCopyWith<_MediaCaptionCue> get copyWith => __$MediaCaptionCueCopyWithImpl<_MediaCaptionCue>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaCaptionCue&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,start,end,text);
}

@override
String toString() {
    return 'MediaCaptionCue(start: $start, end: $end, text: $text)';
}


}

/// @nodoc
abstract mixin class _$MediaCaptionCueCopyWith<$Res> implements $MediaCaptionCueCopyWith<$Res> {
  factory _$MediaCaptionCueCopyWith(_MediaCaptionCue value, $Res Function(_MediaCaptionCue) _then) = __$MediaCaptionCueCopyWithImpl;
@override @useResult
$Res call({
 Duration start, Duration end, String text
});




}
/// @nodoc
class __$MediaCaptionCueCopyWithImpl<$Res>
    implements _$MediaCaptionCueCopyWith<$Res> {
  __$MediaCaptionCueCopyWithImpl(this._self, this._then);

  final _MediaCaptionCue _self;
  final $Res Function(_MediaCaptionCue) _then;

/// Create a copy of MediaCaptionCue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,Object? text = null,}) {
  return _then(_MediaCaptionCue(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Duration,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as Duration,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
