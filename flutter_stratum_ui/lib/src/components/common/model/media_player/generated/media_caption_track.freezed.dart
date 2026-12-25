// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../media_caption_track.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MediaCaptionTrack {

 String get label; Locale get language; List<MediaCaptionCue> get cues;
/// Create a copy of MediaCaptionTrack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaCaptionTrackCopyWith<MediaCaptionTrack> get copyWith => _$MediaCaptionTrackCopyWithImpl<MediaCaptionTrack>(this as MediaCaptionTrack, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MediaCaptionTrack;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaCaptionTrack&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.language, _this.language) || other.language == _this.language)&&const DeepCollectionEquality().equals(other.cues, _this.cues));
}


@override
int get hashCode {
  final _this = this as MediaCaptionTrack;
  return Object.hash(runtimeType,_this.label,_this.language,const DeepCollectionEquality().hash(_this.cues));
}

@override
String toString() {
  final _this = this as MediaCaptionTrack;
  return 'MediaCaptionTrack(label: ${_this.label}, language: ${_this.language}, cues: ${_this.cues})';
}


}

/// @nodoc
abstract mixin class $MediaCaptionTrackCopyWith<$Res>  {
  factory $MediaCaptionTrackCopyWith(MediaCaptionTrack value, $Res Function(MediaCaptionTrack) _then) = _$MediaCaptionTrackCopyWithImpl;
@useResult
$Res call({
 String label, Locale language, List<MediaCaptionCue> cues
});




}
/// @nodoc
class _$MediaCaptionTrackCopyWithImpl<$Res>
    implements $MediaCaptionTrackCopyWith<$Res> {
  _$MediaCaptionTrackCopyWithImpl(this._self, this._then);

  final MediaCaptionTrack _self;
  final $Res Function(MediaCaptionTrack) _then;

/// Create a copy of MediaCaptionTrack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? language = null,Object? cues = null,}) {
  return _then(MediaCaptionTrack(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as Locale,cues: null == cues ? _self.cues : cues // ignore: cast_nullable_to_non_nullable
as List<MediaCaptionCue>,
  ));
}

}



/// @nodoc


class _MediaCaptionTrack extends MediaCaptionTrack {
  const _MediaCaptionTrack({required this.label, required this.language, required  List<MediaCaptionCue> cues}): _cues = cues,super._();
  

@override final  String label;
@override final  Locale language;
 final  List<MediaCaptionCue> _cues;
@override List<MediaCaptionCue> get cues {
  if (_cues is EqualUnmodifiableListView) return _cues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cues);
}


/// Create a copy of MediaCaptionTrack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaCaptionTrackCopyWith<_MediaCaptionTrack> get copyWith => __$MediaCaptionTrackCopyWithImpl<_MediaCaptionTrack>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaCaptionTrack&&(identical(other.label, label) || other.label == label)&&(identical(other.language, language) || other.language == language)&&const DeepCollectionEquality().equals(other.cues, _cues));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,language,const DeepCollectionEquality().hash(_cues));
}

@override
String toString() {
    return 'MediaCaptionTrack(label: $label, language: $language, cues: $cues)';
}


}

/// @nodoc
abstract mixin class _$MediaCaptionTrackCopyWith<$Res> implements $MediaCaptionTrackCopyWith<$Res> {
  factory _$MediaCaptionTrackCopyWith(_MediaCaptionTrack value, $Res Function(_MediaCaptionTrack) _then) = __$MediaCaptionTrackCopyWithImpl;
@override @useResult
$Res call({
 String label, Locale language, List<MediaCaptionCue> cues
});




}
/// @nodoc
class __$MediaCaptionTrackCopyWithImpl<$Res>
    implements _$MediaCaptionTrackCopyWith<$Res> {
  __$MediaCaptionTrackCopyWithImpl(this._self, this._then);

  final _MediaCaptionTrack _self;
  final $Res Function(_MediaCaptionTrack) _then;

/// Create a copy of MediaCaptionTrack
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? language = null,Object? cues = null,}) {
  return _then(_MediaCaptionTrack(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as Locale,cues: null == cues ? _self._cues : cues // ignore: cast_nullable_to_non_nullable
as List<MediaCaptionCue>,
  ));
}


}

// dart format on
