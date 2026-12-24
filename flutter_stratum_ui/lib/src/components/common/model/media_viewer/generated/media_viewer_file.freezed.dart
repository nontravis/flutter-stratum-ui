// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../media_viewer_file.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MediaViewerFile implements DiagnosticableTreeMixin {

 String get name; String? get mimeType; int? get byteSize;
/// Create a copy of MediaViewerFile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaViewerFileCopyWith<MediaViewerFile> get copyWith => _$MediaViewerFileCopyWithImpl<MediaViewerFile>(this as MediaViewerFile, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as MediaViewerFile;
  properties
    ..add(DiagnosticsProperty('type', 'MediaViewerFile'))
    ..add(DiagnosticsProperty('name', _this.name))..add(DiagnosticsProperty('mimeType', _this.mimeType))..add(DiagnosticsProperty('byteSize', _this.byteSize));
}

@override
bool operator ==(Object other) {
  final _this = this as MediaViewerFile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerFile&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType)&&(identical(other.byteSize, _this.byteSize) || other.byteSize == _this.byteSize));
}


@override
int get hashCode {
  final _this = this as MediaViewerFile;
  return Object.hash(runtimeType,_this.name,_this.mimeType,_this.byteSize);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as MediaViewerFile;
  return 'MediaViewerFile(name: ${_this.name}, mimeType: ${_this.mimeType}, byteSize: ${_this.byteSize})';
}


}

/// @nodoc
abstract mixin class $MediaViewerFileCopyWith<$Res>  {
  factory $MediaViewerFileCopyWith(MediaViewerFile value, $Res Function(MediaViewerFile) _then) = _$MediaViewerFileCopyWithImpl;
@useResult
$Res call({
 String name, String? mimeType, int? byteSize
});




}
/// @nodoc
class _$MediaViewerFileCopyWithImpl<$Res>
    implements $MediaViewerFileCopyWith<$Res> {
  _$MediaViewerFileCopyWithImpl(this._self, this._then);

  final MediaViewerFile _self;
  final $Res Function(MediaViewerFile) _then;

/// Create a copy of MediaViewerFile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? mimeType = freezed,Object? byteSize = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,byteSize: freezed == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc


class MediaViewerBytesFile with DiagnosticableTreeMixin implements MediaViewerFile {
  const MediaViewerBytesFile(this.bytes, {required this.name, this.mimeType, this.byteSize});
  

 final  Uint8List bytes;
@override final  String name;
@override final  String? mimeType;
@override final  int? byteSize;

/// Create a copy of MediaViewerFile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaViewerBytesFileCopyWith<MediaViewerBytesFile> get copyWith => _$MediaViewerBytesFileCopyWithImpl<MediaViewerBytesFile>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'MediaViewerFile.bytes'))
    ..add(DiagnosticsProperty('bytes', bytes))..add(DiagnosticsProperty('name', name))..add(DiagnosticsProperty('mimeType', mimeType))..add(DiagnosticsProperty('byteSize', byteSize));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerBytesFile&&const DeepCollectionEquality().equals(other.bytes, bytes)&&(identical(other.name, name) || other.name == name)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.byteSize, byteSize) || other.byteSize == byteSize));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(bytes),name,mimeType,byteSize);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'MediaViewerFile.bytes(bytes: $bytes, name: $name, mimeType: $mimeType, byteSize: $byteSize)';
}


}

/// @nodoc
abstract mixin class $MediaViewerBytesFileCopyWith<$Res> implements $MediaViewerFileCopyWith<$Res> {
  factory $MediaViewerBytesFileCopyWith(MediaViewerBytesFile value, $Res Function(MediaViewerBytesFile) _then) = _$MediaViewerBytesFileCopyWithImpl;
@override @useResult
$Res call({
 Uint8List bytes, String name, String? mimeType, int? byteSize
});




}
/// @nodoc
class _$MediaViewerBytesFileCopyWithImpl<$Res>
    implements $MediaViewerBytesFileCopyWith<$Res> {
  _$MediaViewerBytesFileCopyWithImpl(this._self, this._then);

  final MediaViewerBytesFile _self;
  final $Res Function(MediaViewerBytesFile) _then;

/// Create a copy of MediaViewerFile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bytes = null,Object? name = null,Object? mimeType = freezed,Object? byteSize = freezed,}) {
  return _then(MediaViewerBytesFile(
null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,byteSize: freezed == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class MediaViewerPathFile with DiagnosticableTreeMixin implements MediaViewerFile {
  const MediaViewerPathFile(this.path, {required this.name, this.mimeType, this.byteSize});
  

 final  String path;
@override final  String name;
@override final  String? mimeType;
@override final  int? byteSize;

/// Create a copy of MediaViewerFile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaViewerPathFileCopyWith<MediaViewerPathFile> get copyWith => _$MediaViewerPathFileCopyWithImpl<MediaViewerPathFile>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'MediaViewerFile.path'))
    ..add(DiagnosticsProperty('path', path))..add(DiagnosticsProperty('name', name))..add(DiagnosticsProperty('mimeType', mimeType))..add(DiagnosticsProperty('byteSize', byteSize));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerPathFile&&(identical(other.path, path) || other.path == path)&&(identical(other.name, name) || other.name == name)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.byteSize, byteSize) || other.byteSize == byteSize));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path,name,mimeType,byteSize);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'MediaViewerFile.path(path: $path, name: $name, mimeType: $mimeType, byteSize: $byteSize)';
}


}

/// @nodoc
abstract mixin class $MediaViewerPathFileCopyWith<$Res> implements $MediaViewerFileCopyWith<$Res> {
  factory $MediaViewerPathFileCopyWith(MediaViewerPathFile value, $Res Function(MediaViewerPathFile) _then) = _$MediaViewerPathFileCopyWithImpl;
@override @useResult
$Res call({
 String path, String name, String? mimeType, int? byteSize
});




}
/// @nodoc
class _$MediaViewerPathFileCopyWithImpl<$Res>
    implements $MediaViewerPathFileCopyWith<$Res> {
  _$MediaViewerPathFileCopyWithImpl(this._self, this._then);

  final MediaViewerPathFile _self;
  final $Res Function(MediaViewerPathFile) _then;

/// Create a copy of MediaViewerFile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? name = null,Object? mimeType = freezed,Object? byteSize = freezed,}) {
  return _then(MediaViewerPathFile(
null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,byteSize: freezed == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class MediaViewerLoadedFile with DiagnosticableTreeMixin implements MediaViewerFile {
  const MediaViewerLoadedFile(this.load, {required this.name, this.mimeType, this.byteSize});
  

 final  Future<Uint8List> Function(ValueChanged<double> onProgress) load;
@override final  String name;
@override final  String? mimeType;
@override final  int? byteSize;

/// Create a copy of MediaViewerFile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaViewerLoadedFileCopyWith<MediaViewerLoadedFile> get copyWith => _$MediaViewerLoadedFileCopyWithImpl<MediaViewerLoadedFile>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'MediaViewerFile.load'))
    ..add(DiagnosticsProperty('load', load))..add(DiagnosticsProperty('name', name))..add(DiagnosticsProperty('mimeType', mimeType))..add(DiagnosticsProperty('byteSize', byteSize));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerLoadedFile&&(identical(other.load, load) || other.load == load)&&(identical(other.name, name) || other.name == name)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.byteSize, byteSize) || other.byteSize == byteSize));
}


@override
int get hashCode {
    return Object.hash(runtimeType,load,name,mimeType,byteSize);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'MediaViewerFile.load(load: $load, name: $name, mimeType: $mimeType, byteSize: $byteSize)';
}


}

/// @nodoc
abstract mixin class $MediaViewerLoadedFileCopyWith<$Res> implements $MediaViewerFileCopyWith<$Res> {
  factory $MediaViewerLoadedFileCopyWith(MediaViewerLoadedFile value, $Res Function(MediaViewerLoadedFile) _then) = _$MediaViewerLoadedFileCopyWithImpl;
@override @useResult
$Res call({
 Future<Uint8List> Function(ValueChanged<double> onProgress) load, String name, String? mimeType, int? byteSize
});




}
/// @nodoc
class _$MediaViewerLoadedFileCopyWithImpl<$Res>
    implements $MediaViewerLoadedFileCopyWith<$Res> {
  _$MediaViewerLoadedFileCopyWithImpl(this._self, this._then);

  final MediaViewerLoadedFile _self;
  final $Res Function(MediaViewerLoadedFile) _then;

/// Create a copy of MediaViewerFile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? load = null,Object? name = null,Object? mimeType = freezed,Object? byteSize = freezed,}) {
  return _then(MediaViewerLoadedFile(
null == load ? _self.load : load // ignore: cast_nullable_to_non_nullable
as Future<Uint8List> Function(ValueChanged<double> onProgress),name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,byteSize: freezed == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
