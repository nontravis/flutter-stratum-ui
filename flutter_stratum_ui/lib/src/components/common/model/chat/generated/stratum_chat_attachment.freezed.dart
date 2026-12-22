// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chat_attachment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChatAttachment {

/// What tells this attachment from the others of the same message.
 String get id;/// The file name of the picture, such as `beach.jpg`.
 String? get name;
/// Create a copy of StratumChatAttachment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChatAttachmentCopyWith<StratumChatAttachment> get copyWith => _$StratumChatAttachmentCopyWithImpl<StratumChatAttachment>(this as StratumChatAttachment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChatAttachment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChatAttachment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}


@override
int get hashCode {
  final _this = this as StratumChatAttachment;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as StratumChatAttachment;
  return 'StratumChatAttachment(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $StratumChatAttachmentCopyWith<$Res>  {
  factory $StratumChatAttachmentCopyWith(StratumChatAttachment value, $Res Function(StratumChatAttachment) _then) = _$StratumChatAttachmentCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$StratumChatAttachmentCopyWithImpl<$Res>
    implements $StratumChatAttachmentCopyWith<$Res> {
  _$StratumChatAttachmentCopyWithImpl(this._self, this._then);

  final StratumChatAttachment _self;
  final $Res Function(StratumChatAttachment) _then;

/// Create a copy of StratumChatAttachment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name! : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class StratumChatAttachmentMedia extends StratumChatAttachment {
  const StratumChatAttachmentMedia({required this.id, required this.image, required this.aspectRatio, this.caption, this.name, this.tag}): assert(aspectRatio > 0 && aspectRatio < double.infinity, 'StratumChatAttachment.media aspectRatio must be finite and above 0.'),super._();
  

/// What tells this attachment from the others of the same message.
@override final  String id;
/// The picture to draw. Build the provider once and keep it: one without
/// value equality, such as a fresh `MemoryImage` on each build, makes the
/// chat list update every message on each rebuild.
 final  ImageProvider<Object> image;
/// The width of the picture divided by its height. A single picture keeps
/// its box from this ratio before it loads, and a wrong ratio crops the
/// picture rather than overflowing; two or more pictures show as equal
/// squares and ignore it.
 final  double aspectRatio;
/// The words that describe the picture; null gives none.
 final  String? caption;
/// The file name of the picture, such as `beach.jpg`.
@override final  String? name;
/// The shared element tag that pairs this picture with the same picture on
/// a pushed page, such as the media viewer; null joins no flight. The tag
/// must be unique among the pictures the screen shows.
 final  Object? tag;

/// Create a copy of StratumChatAttachment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChatAttachmentMediaCopyWith<StratumChatAttachmentMedia> get copyWith => _$StratumChatAttachmentMediaCopyWithImpl<StratumChatAttachmentMedia>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChatAttachmentMedia&&(identical(other.id, id) || other.id == id)&&(identical(other.image, image) || other.image == image)&&(identical(other.aspectRatio, aspectRatio) || other.aspectRatio == aspectRatio)&&(identical(other.caption, caption) || other.caption == caption)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.tag, tag));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,image,aspectRatio,caption,name,const DeepCollectionEquality().hash(tag));
}

@override
String toString() {
    return 'StratumChatAttachment.media(id: $id, image: $image, aspectRatio: $aspectRatio, caption: $caption, name: $name, tag: $tag)';
}


}

/// @nodoc
abstract mixin class $StratumChatAttachmentMediaCopyWith<$Res> implements $StratumChatAttachmentCopyWith<$Res> {
  factory $StratumChatAttachmentMediaCopyWith(StratumChatAttachmentMedia value, $Res Function(StratumChatAttachmentMedia) _then) = _$StratumChatAttachmentMediaCopyWithImpl;
@override @useResult
$Res call({
 String id, ImageProvider<Object> image, double aspectRatio, String? caption, String? name, Object? tag
});




}
/// @nodoc
class _$StratumChatAttachmentMediaCopyWithImpl<$Res>
    implements $StratumChatAttachmentMediaCopyWith<$Res> {
  _$StratumChatAttachmentMediaCopyWithImpl(this._self, this._then);

  final StratumChatAttachmentMedia _self;
  final $Res Function(StratumChatAttachmentMedia) _then;

/// Create a copy of StratumChatAttachment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? image = null,Object? aspectRatio = null,Object? caption = freezed,Object? name = freezed,Object? tag = freezed,}) {
  return _then(StratumChatAttachmentMedia(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>,aspectRatio: null == aspectRatio ? _self.aspectRatio : aspectRatio // ignore: cast_nullable_to_non_nullable
as double,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag ,
  ));
}


}

/// @nodoc


class StratumChatAttachmentFile extends StratumChatAttachment {
  const StratumChatAttachmentFile({required this.id, required this.name, this.kind}): super._();
  

/// What tells this attachment from the others of the same message.
@override final  String id;
/// The file name with its extension, such as `Report.pdf`. The list shows
/// it whole and a screen reader reads it first.
@override final  String name;
/// The family of the file when its extension names none; null reads the
/// plain file word.
 final  StratumFileKind? kind;

/// Create a copy of StratumChatAttachment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChatAttachmentFileCopyWith<StratumChatAttachmentFile> get copyWith => _$StratumChatAttachmentFileCopyWithImpl<StratumChatAttachmentFile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChatAttachmentFile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,kind);
}

@override
String toString() {
    return 'StratumChatAttachment.file(id: $id, name: $name, kind: $kind)';
}


}

/// @nodoc
abstract mixin class $StratumChatAttachmentFileCopyWith<$Res> implements $StratumChatAttachmentCopyWith<$Res> {
  factory $StratumChatAttachmentFileCopyWith(StratumChatAttachmentFile value, $Res Function(StratumChatAttachmentFile) _then) = _$StratumChatAttachmentFileCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, StratumFileKind? kind
});




}
/// @nodoc
class _$StratumChatAttachmentFileCopyWithImpl<$Res>
    implements $StratumChatAttachmentFileCopyWith<$Res> {
  _$StratumChatAttachmentFileCopyWithImpl(this._self, this._then);

  final StratumChatAttachmentFile _self;
  final $Res Function(StratumChatAttachmentFile) _then;

/// Create a copy of StratumChatAttachment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = freezed,}) {
  return _then(StratumChatAttachmentFile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as StratumFileKind?,
  ));
}


}

// dart format on
