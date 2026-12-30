// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../media_viewer_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MediaViewerItem {

 ImageProvider<Object>? get preview; String? get caption; String? get title; String? get subtitle; String? get semanticLabel; Object? get tag; Size? get pictureSize; MediaViewerFile? get file;
/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaViewerItemCopyWith<MediaViewerItem> get copyWith => _$MediaViewerItemCopyWithImpl<MediaViewerItem>(this as MediaViewerItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MediaViewerItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerItem&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.caption, _this.caption) || other.caption == _this.caption)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.semanticLabel, _this.semanticLabel) || other.semanticLabel == _this.semanticLabel)&&const DeepCollectionEquality().equals(other.tag, _this.tag)&&(identical(other.pictureSize, _this.pictureSize) || other.pictureSize == _this.pictureSize)&&(identical(other.file, _this.file) || other.file == _this.file));
}


@override
int get hashCode {
  final _this = this as MediaViewerItem;
  return Object.hash(runtimeType,_this.preview,_this.caption,_this.title,_this.subtitle,_this.semanticLabel,const DeepCollectionEquality().hash(_this.tag),_this.pictureSize,_this.file);
}

@override
String toString() {
  final _this = this as MediaViewerItem;
  return 'MediaViewerItem(preview: ${_this.preview}, caption: ${_this.caption}, title: ${_this.title}, subtitle: ${_this.subtitle}, semanticLabel: ${_this.semanticLabel}, tag: ${_this.tag}, pictureSize: ${_this.pictureSize}, file: ${_this.file})';
}


}

/// @nodoc
abstract mixin class $MediaViewerItemCopyWith<$Res>  {
  factory $MediaViewerItemCopyWith(MediaViewerItem value, $Res Function(MediaViewerItem) _then) = _$MediaViewerItemCopyWithImpl;
@useResult
$Res call({
 ImageProvider<Object>? preview, String? caption, String? title, String? subtitle, String? semanticLabel, Object? tag, Size? pictureSize, MediaViewerFile file
});


$MediaViewerFileCopyWith<$Res>? get file;

}
/// @nodoc
class _$MediaViewerItemCopyWithImpl<$Res>
    implements $MediaViewerItemCopyWith<$Res> {
  _$MediaViewerItemCopyWithImpl(this._self, this._then);

  final MediaViewerItem _self;
  final $Res Function(MediaViewerItem) _then;

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? preview = freezed,Object? caption = freezed,Object? title = freezed,Object? subtitle = freezed,Object? semanticLabel = freezed,Object? tag = freezed,Object? pictureSize = freezed,Object? file = null,}) {
  return _then(_self.copyWith(
preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,semanticLabel: freezed == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag ,pictureSize: freezed == pictureSize ? _self.pictureSize : pictureSize // ignore: cast_nullable_to_non_nullable
as Size?,file: null == file ? _self.file! : file // ignore: cast_nullable_to_non_nullable
as MediaViewerFile,
  ));
}
/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaViewerFileCopyWith<$Res>? get file {
    if (_self.file == null) {
    return null;
  }

  return $MediaViewerFileCopyWith<$Res>(_self.file!, (value) {
    return _then(_self.copyWith(file: value));
  });
}
}



/// @nodoc


class _MediaViewerImage extends MediaViewerItem {
  const _MediaViewerImage(this.image, {this.preview, this.caption, this.title, this.subtitle, this.semanticLabel, this.tag, this.pictureSize, this.file}): super._();
  

 final  ImageProvider<Object> image;
@override final  ImageProvider<Object>? preview;
@override final  String? caption;
@override final  String? title;
@override final  String? subtitle;
@override final  String? semanticLabel;
@override final  Object? tag;
@override final  Size? pictureSize;
@override final  MediaViewerFile? file;

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaViewerImageCopyWith<_MediaViewerImage> get copyWith => __$MediaViewerImageCopyWithImpl<_MediaViewerImage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaViewerImage&&(identical(other.image, image) || other.image == image)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.caption, caption) || other.caption == caption)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.semanticLabel, semanticLabel) || other.semanticLabel == semanticLabel)&&const DeepCollectionEquality().equals(other.tag, tag)&&(identical(other.pictureSize, pictureSize) || other.pictureSize == pictureSize)&&(identical(other.file, file) || other.file == file));
}


@override
int get hashCode {
    return Object.hash(runtimeType,image,preview,caption,title,subtitle,semanticLabel,const DeepCollectionEquality().hash(tag),pictureSize,file);
}

@override
String toString() {
    return 'MediaViewerItem.image(image: $image, preview: $preview, caption: $caption, title: $title, subtitle: $subtitle, semanticLabel: $semanticLabel, tag: $tag, pictureSize: $pictureSize, file: $file)';
}


}

/// @nodoc
abstract mixin class _$MediaViewerImageCopyWith<$Res> implements $MediaViewerItemCopyWith<$Res> {
  factory _$MediaViewerImageCopyWith(_MediaViewerImage value, $Res Function(_MediaViewerImage) _then) = __$MediaViewerImageCopyWithImpl;
@override @useResult
$Res call({
 ImageProvider<Object> image, ImageProvider<Object>? preview, String? caption, String? title, String? subtitle, String? semanticLabel, Object? tag, Size? pictureSize, MediaViewerFile? file
});


@override $MediaViewerFileCopyWith<$Res>? get file;

}
/// @nodoc
class __$MediaViewerImageCopyWithImpl<$Res>
    implements _$MediaViewerImageCopyWith<$Res> {
  __$MediaViewerImageCopyWithImpl(this._self, this._then);

  final _MediaViewerImage _self;
  final $Res Function(_MediaViewerImage) _then;

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? image = null,Object? preview = freezed,Object? caption = freezed,Object? title = freezed,Object? subtitle = freezed,Object? semanticLabel = freezed,Object? tag = freezed,Object? pictureSize = freezed,Object? file = freezed,}) {
  return _then(_MediaViewerImage(
null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,semanticLabel: freezed == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag ,pictureSize: freezed == pictureSize ? _self.pictureSize : pictureSize // ignore: cast_nullable_to_non_nullable
as Size?,file: freezed == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as MediaViewerFile?,
  ));
}

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaViewerFileCopyWith<$Res>? get file {
    if (_self.file == null) {
    return null;
  }

  return $MediaViewerFileCopyWith<$Res>(_self.file!, (value) {
    return _then(_self.copyWith(file: value));
  });
}
}

/// @nodoc


class _MediaViewerVideo extends MediaViewerItem {
  const _MediaViewerVideo(this.poster, {this.preview, this.caption, this.title, this.subtitle, this.semanticLabel, this.tag, this.pictureSize, this.file, this.source,  List<MediaCaptionTrack> captionTracks = const <MediaCaptionTrack>[], this.initialCaptionTrack}): _captionTracks = captionTracks,super._();
  

 final  ImageProvider<Object> poster;
@override final  ImageProvider<Object>? preview;
@override final  String? caption;
@override final  String? title;
@override final  String? subtitle;
@override final  String? semanticLabel;
@override final  Object? tag;
@override final  Size? pictureSize;
@override final  MediaViewerFile? file;
 final  MediaSource? source;
 final  List<MediaCaptionTrack> _captionTracks;
@JsonKey() List<MediaCaptionTrack> get captionTracks {
  if (_captionTracks is EqualUnmodifiableListView) return _captionTracks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_captionTracks);
}

 final  MediaCaptionTrack? initialCaptionTrack;

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaViewerVideoCopyWith<_MediaViewerVideo> get copyWith => __$MediaViewerVideoCopyWithImpl<_MediaViewerVideo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaViewerVideo&&(identical(other.poster, poster) || other.poster == poster)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.caption, caption) || other.caption == caption)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.semanticLabel, semanticLabel) || other.semanticLabel == semanticLabel)&&const DeepCollectionEquality().equals(other.tag, tag)&&(identical(other.pictureSize, pictureSize) || other.pictureSize == pictureSize)&&(identical(other.file, file) || other.file == file)&&(identical(other.source, source) || other.source == source)&&const DeepCollectionEquality().equals(other.captionTracks, _captionTracks)&&(identical(other.initialCaptionTrack, initialCaptionTrack) || other.initialCaptionTrack == initialCaptionTrack));
}


@override
int get hashCode {
    return Object.hash(runtimeType,poster,preview,caption,title,subtitle,semanticLabel,const DeepCollectionEquality().hash(tag),pictureSize,file,source,const DeepCollectionEquality().hash(_captionTracks),initialCaptionTrack);
}

@override
String toString() {
    return 'MediaViewerItem.video(poster: $poster, preview: $preview, caption: $caption, title: $title, subtitle: $subtitle, semanticLabel: $semanticLabel, tag: $tag, pictureSize: $pictureSize, file: $file, source: $source, captionTracks: $captionTracks, initialCaptionTrack: $initialCaptionTrack)';
}


}

/// @nodoc
abstract mixin class _$MediaViewerVideoCopyWith<$Res> implements $MediaViewerItemCopyWith<$Res> {
  factory _$MediaViewerVideoCopyWith(_MediaViewerVideo value, $Res Function(_MediaViewerVideo) _then) = __$MediaViewerVideoCopyWithImpl;
@override @useResult
$Res call({
 ImageProvider<Object> poster, ImageProvider<Object>? preview, String? caption, String? title, String? subtitle, String? semanticLabel, Object? tag, Size? pictureSize, MediaViewerFile? file, MediaSource? source, List<MediaCaptionTrack> captionTracks, MediaCaptionTrack? initialCaptionTrack
});


@override $MediaViewerFileCopyWith<$Res>? get file;$MediaSourceCopyWith<$Res>? get source;$MediaCaptionTrackCopyWith<$Res>? get initialCaptionTrack;

}
/// @nodoc
class __$MediaViewerVideoCopyWithImpl<$Res>
    implements _$MediaViewerVideoCopyWith<$Res> {
  __$MediaViewerVideoCopyWithImpl(this._self, this._then);

  final _MediaViewerVideo _self;
  final $Res Function(_MediaViewerVideo) _then;

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? poster = null,Object? preview = freezed,Object? caption = freezed,Object? title = freezed,Object? subtitle = freezed,Object? semanticLabel = freezed,Object? tag = freezed,Object? pictureSize = freezed,Object? file = freezed,Object? source = freezed,Object? captionTracks = null,Object? initialCaptionTrack = freezed,}) {
  return _then(_MediaViewerVideo(
null == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,semanticLabel: freezed == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag ,pictureSize: freezed == pictureSize ? _self.pictureSize : pictureSize // ignore: cast_nullable_to_non_nullable
as Size?,file: freezed == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as MediaViewerFile?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as MediaSource?,captionTracks: null == captionTracks ? _self._captionTracks : captionTracks // ignore: cast_nullable_to_non_nullable
as List<MediaCaptionTrack>,initialCaptionTrack: freezed == initialCaptionTrack ? _self.initialCaptionTrack : initialCaptionTrack // ignore: cast_nullable_to_non_nullable
as MediaCaptionTrack?,
  ));
}

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaViewerFileCopyWith<$Res>? get file {
    if (_self.file == null) {
    return null;
  }

  return $MediaViewerFileCopyWith<$Res>(_self.file!, (value) {
    return _then(_self.copyWith(file: value));
  });
}/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaSourceCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $MediaSourceCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaCaptionTrackCopyWith<$Res>? get initialCaptionTrack {
    if (_self.initialCaptionTrack == null) {
    return null;
  }

  return $MediaCaptionTrackCopyWith<$Res>(_self.initialCaptionTrack!, (value) {
    return _then(_self.copyWith(initialCaptionTrack: value));
  });
}
}

/// @nodoc


class _MediaViewerFileItem extends MediaViewerItem {
  const _MediaViewerFileItem(this.file, {this.cover, this.preview, this.caption, this.title, this.subtitle, this.semanticLabel, this.tag, this.pictureSize, this.source,  List<MediaCaptionTrack> captionTracks = const <MediaCaptionTrack>[], this.initialCaptionTrack}): _captionTracks = captionTracks,super._();
  

@override final  MediaViewerFile file;
 final  ImageProvider<Object>? cover;
@override final  ImageProvider<Object>? preview;
@override final  String? caption;
@override final  String? title;
@override final  String? subtitle;
@override final  String? semanticLabel;
@override final  Object? tag;
@override final  Size? pictureSize;
 final  MediaSource? source;
 final  List<MediaCaptionTrack> _captionTracks;
@JsonKey() List<MediaCaptionTrack> get captionTracks {
  if (_captionTracks is EqualUnmodifiableListView) return _captionTracks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_captionTracks);
}

 final  MediaCaptionTrack? initialCaptionTrack;

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaViewerFileItemCopyWith<_MediaViewerFileItem> get copyWith => __$MediaViewerFileItemCopyWithImpl<_MediaViewerFileItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaViewerFileItem&&(identical(other.file, file) || other.file == file)&&(identical(other.cover, cover) || other.cover == cover)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.caption, caption) || other.caption == caption)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.semanticLabel, semanticLabel) || other.semanticLabel == semanticLabel)&&const DeepCollectionEquality().equals(other.tag, tag)&&(identical(other.pictureSize, pictureSize) || other.pictureSize == pictureSize)&&(identical(other.source, source) || other.source == source)&&const DeepCollectionEquality().equals(other.captionTracks, _captionTracks)&&(identical(other.initialCaptionTrack, initialCaptionTrack) || other.initialCaptionTrack == initialCaptionTrack));
}


@override
int get hashCode {
    return Object.hash(runtimeType,file,cover,preview,caption,title,subtitle,semanticLabel,const DeepCollectionEquality().hash(tag),pictureSize,source,const DeepCollectionEquality().hash(_captionTracks),initialCaptionTrack);
}

@override
String toString() {
    return 'MediaViewerItem.file(file: $file, cover: $cover, preview: $preview, caption: $caption, title: $title, subtitle: $subtitle, semanticLabel: $semanticLabel, tag: $tag, pictureSize: $pictureSize, source: $source, captionTracks: $captionTracks, initialCaptionTrack: $initialCaptionTrack)';
}


}

/// @nodoc
abstract mixin class _$MediaViewerFileItemCopyWith<$Res> implements $MediaViewerItemCopyWith<$Res> {
  factory _$MediaViewerFileItemCopyWith(_MediaViewerFileItem value, $Res Function(_MediaViewerFileItem) _then) = __$MediaViewerFileItemCopyWithImpl;
@override @useResult
$Res call({
 MediaViewerFile file, ImageProvider<Object>? cover, ImageProvider<Object>? preview, String? caption, String? title, String? subtitle, String? semanticLabel, Object? tag, Size? pictureSize, MediaSource? source, List<MediaCaptionTrack> captionTracks, MediaCaptionTrack? initialCaptionTrack
});


@override $MediaViewerFileCopyWith<$Res> get file;$MediaSourceCopyWith<$Res>? get source;$MediaCaptionTrackCopyWith<$Res>? get initialCaptionTrack;

}
/// @nodoc
class __$MediaViewerFileItemCopyWithImpl<$Res>
    implements _$MediaViewerFileItemCopyWith<$Res> {
  __$MediaViewerFileItemCopyWithImpl(this._self, this._then);

  final _MediaViewerFileItem _self;
  final $Res Function(_MediaViewerFileItem) _then;

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? file = null,Object? cover = freezed,Object? preview = freezed,Object? caption = freezed,Object? title = freezed,Object? subtitle = freezed,Object? semanticLabel = freezed,Object? tag = freezed,Object? pictureSize = freezed,Object? source = freezed,Object? captionTracks = null,Object? initialCaptionTrack = freezed,}) {
  return _then(_MediaViewerFileItem(
null == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as MediaViewerFile,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,semanticLabel: freezed == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag ,pictureSize: freezed == pictureSize ? _self.pictureSize : pictureSize // ignore: cast_nullable_to_non_nullable
as Size?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as MediaSource?,captionTracks: null == captionTracks ? _self._captionTracks : captionTracks // ignore: cast_nullable_to_non_nullable
as List<MediaCaptionTrack>,initialCaptionTrack: freezed == initialCaptionTrack ? _self.initialCaptionTrack : initialCaptionTrack // ignore: cast_nullable_to_non_nullable
as MediaCaptionTrack?,
  ));
}

/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaViewerFileCopyWith<$Res> get file {
  
  return $MediaViewerFileCopyWith<$Res>(_self.file, (value) {
    return _then(_self.copyWith(file: value));
  });
}/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaSourceCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $MediaSourceCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of MediaViewerItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaCaptionTrackCopyWith<$Res>? get initialCaptionTrack {
    if (_self.initialCaptionTrack == null) {
    return null;
  }

  return $MediaCaptionTrackCopyWith<$Res>(_self.initialCaptionTrack!, (value) {
    return _then(_self.copyWith(initialCaptionTrack: value));
  });
}
}

// dart format on
