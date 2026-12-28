// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../media_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MediaSource {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaSource);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $MediaSourceCopyWith<$Res>  {
$MediaSourceCopyWith(MediaSource _, $Res Function(MediaSource) __);
}



/// @nodoc


class MediaNetworkSource extends MediaSource {
  const MediaNetworkSource(this.uri, { Map<String, String> headers = const <String, String>{}, this.isLive = false}): _headers = headers,super._();
  

 final  Uri uri;
 final  Map<String, String> _headers;
@JsonKey() Map<String, String> get headers {
  if (_headers is EqualUnmodifiableMapView) return _headers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_headers);
}

@JsonKey() final  bool isLive;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaNetworkSourceCopyWith<MediaNetworkSource> get copyWith => _$MediaNetworkSourceCopyWithImpl<MediaNetworkSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaNetworkSource&&(identical(other.uri, uri) || other.uri == uri)&&const DeepCollectionEquality().equals(other.headers, _headers)&&(identical(other.isLive, isLive) || other.isLive == isLive));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uri,const DeepCollectionEquality().hash(_headers),isLive);
}



}

/// @nodoc
abstract mixin class $MediaNetworkSourceCopyWith<$Res> implements $MediaSourceCopyWith<$Res> {
  factory $MediaNetworkSourceCopyWith(MediaNetworkSource value, $Res Function(MediaNetworkSource) _then) = _$MediaNetworkSourceCopyWithImpl;
@useResult
$Res call({
 Uri uri, Map<String, String> headers, bool isLive
});




}
/// @nodoc
class _$MediaNetworkSourceCopyWithImpl<$Res>
    implements $MediaNetworkSourceCopyWith<$Res> {
  _$MediaNetworkSourceCopyWithImpl(this._self, this._then);

  final MediaNetworkSource _self;
  final $Res Function(MediaNetworkSource) _then;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? uri = null,Object? headers = null,Object? isLive = null,}) {
  return _then(MediaNetworkSource(
null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as Uri,headers: null == headers ? _self._headers : headers // ignore: cast_nullable_to_non_nullable
as Map<String, String>,isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class MediaFileSource extends MediaSource {
  const MediaFileSource(this.path): super._();
  

 final  String path;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaFileSourceCopyWith<MediaFileSource> get copyWith => _$MediaFileSourceCopyWithImpl<MediaFileSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaFileSource&&(identical(other.path, path) || other.path == path));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path);
}



}

/// @nodoc
abstract mixin class $MediaFileSourceCopyWith<$Res> implements $MediaSourceCopyWith<$Res> {
  factory $MediaFileSourceCopyWith(MediaFileSource value, $Res Function(MediaFileSource) _then) = _$MediaFileSourceCopyWithImpl;
@useResult
$Res call({
 String path
});




}
/// @nodoc
class _$MediaFileSourceCopyWithImpl<$Res>
    implements $MediaFileSourceCopyWith<$Res> {
  _$MediaFileSourceCopyWithImpl(this._self, this._then);

  final MediaFileSource _self;
  final $Res Function(MediaFileSource) _then;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? path = null,}) {
  return _then(MediaFileSource(
null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class MediaAssetSource extends MediaSource {
  const MediaAssetSource(this.name, {this.package}): super._();
  

 final  String name;
 final  String? package;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaAssetSourceCopyWith<MediaAssetSource> get copyWith => _$MediaAssetSourceCopyWithImpl<MediaAssetSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaAssetSource&&(identical(other.name, name) || other.name == name)&&(identical(other.package, package) || other.package == package));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,package);
}



}

/// @nodoc
abstract mixin class $MediaAssetSourceCopyWith<$Res> implements $MediaSourceCopyWith<$Res> {
  factory $MediaAssetSourceCopyWith(MediaAssetSource value, $Res Function(MediaAssetSource) _then) = _$MediaAssetSourceCopyWithImpl;
@useResult
$Res call({
 String name, String? package
});




}
/// @nodoc
class _$MediaAssetSourceCopyWithImpl<$Res>
    implements $MediaAssetSourceCopyWith<$Res> {
  _$MediaAssetSourceCopyWithImpl(this._self, this._then);

  final MediaAssetSource _self;
  final $Res Function(MediaAssetSource) _then;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? package = freezed,}) {
  return _then(MediaAssetSource(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,package: freezed == package ? _self.package : package // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class MediaBytesSource extends MediaSource {
  const MediaBytesSource(this.bytes, {required this.mimeType}): super._();
  

 final  Uint8List bytes;
 final  String mimeType;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaBytesSourceCopyWith<MediaBytesSource> get copyWith => _$MediaBytesSourceCopyWithImpl<MediaBytesSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaBytesSource&&const DeepCollectionEquality().equals(other.bytes, bytes)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(bytes),mimeType);
}



}

/// @nodoc
abstract mixin class $MediaBytesSourceCopyWith<$Res> implements $MediaSourceCopyWith<$Res> {
  factory $MediaBytesSourceCopyWith(MediaBytesSource value, $Res Function(MediaBytesSource) _then) = _$MediaBytesSourceCopyWithImpl;
@useResult
$Res call({
 Uint8List bytes, String mimeType
});




}
/// @nodoc
class _$MediaBytesSourceCopyWithImpl<$Res>
    implements $MediaBytesSourceCopyWith<$Res> {
  _$MediaBytesSourceCopyWithImpl(this._self, this._then);

  final MediaBytesSource _self;
  final $Res Function(MediaBytesSource) _then;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? bytes = null,Object? mimeType = null,}) {
  return _then(MediaBytesSource(
null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
