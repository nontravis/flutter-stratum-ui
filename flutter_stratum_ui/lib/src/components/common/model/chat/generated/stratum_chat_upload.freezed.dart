// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chat_upload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChatUpload {

/// What tells this upload from the others in the same composer.
 String get id;/// The file name, which names the chip for a screen reader.
 String get name;/// The picture the chip shows; null shows the file's name under an icon.
 ImageProvider<Object>? get preview;/// Whether the file is still on its way; send stays off until every upload
/// ends.
 bool get uploading;
/// Create a copy of StratumChatUpload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChatUploadCopyWith<StratumChatUpload> get copyWith => _$StratumChatUploadCopyWithImpl<StratumChatUpload>(this as StratumChatUpload, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChatUpload;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChatUpload&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.uploading, _this.uploading) || other.uploading == _this.uploading));
}


@override
int get hashCode {
  final _this = this as StratumChatUpload;
  return Object.hash(runtimeType,_this.id,_this.name,_this.preview,_this.uploading);
}

@override
String toString() {
  final _this = this as StratumChatUpload;
  return 'StratumChatUpload(id: ${_this.id}, name: ${_this.name}, preview: ${_this.preview}, uploading: ${_this.uploading})';
}


}

/// @nodoc
abstract mixin class $StratumChatUploadCopyWith<$Res>  {
  factory $StratumChatUploadCopyWith(StratumChatUpload value, $Res Function(StratumChatUpload) _then) = _$StratumChatUploadCopyWithImpl;
@useResult
$Res call({
 String id, String name, ImageProvider<Object>? preview, bool uploading
});




}
/// @nodoc
class _$StratumChatUploadCopyWithImpl<$Res>
    implements $StratumChatUploadCopyWith<$Res> {
  _$StratumChatUploadCopyWithImpl(this._self, this._then);

  final StratumChatUpload _self;
  final $Res Function(StratumChatUpload) _then;

/// Create a copy of StratumChatUpload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? preview = freezed,Object? uploading = null,}) {
  return _then(StratumChatUpload(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,uploading: null == uploading ? _self.uploading : uploading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _StratumChatUpload implements StratumChatUpload {
  const _StratumChatUpload({required this.id, required this.name, this.preview, this.uploading = false});
  

/// What tells this upload from the others in the same composer.
@override final  String id;
/// The file name, which names the chip for a screen reader.
@override final  String name;
/// The picture the chip shows; null shows the file's name under an icon.
@override final  ImageProvider<Object>? preview;
/// Whether the file is still on its way; send stays off until every upload
/// ends.
@override@JsonKey() final  bool uploading;

/// Create a copy of StratumChatUpload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumChatUploadCopyWith<_StratumChatUpload> get copyWith => __$StratumChatUploadCopyWithImpl<_StratumChatUpload>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumChatUpload&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.uploading, uploading) || other.uploading == uploading));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,preview,uploading);
}

@override
String toString() {
    return 'StratumChatUpload(id: $id, name: $name, preview: $preview, uploading: $uploading)';
}


}

/// @nodoc
abstract mixin class _$StratumChatUploadCopyWith<$Res> implements $StratumChatUploadCopyWith<$Res> {
  factory _$StratumChatUploadCopyWith(_StratumChatUpload value, $Res Function(_StratumChatUpload) _then) = __$StratumChatUploadCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, ImageProvider<Object>? preview, bool uploading
});




}
/// @nodoc
class __$StratumChatUploadCopyWithImpl<$Res>
    implements _$StratumChatUploadCopyWith<$Res> {
  __$StratumChatUploadCopyWithImpl(this._self, this._then);

  final _StratumChatUpload _self;
  final $Res Function(_StratumChatUpload) _then;

/// Create a copy of StratumChatUpload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? preview = freezed,Object? uploading = null,}) {
  return _then(_StratumChatUpload(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,uploading: null == uploading ? _self.uploading : uploading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
