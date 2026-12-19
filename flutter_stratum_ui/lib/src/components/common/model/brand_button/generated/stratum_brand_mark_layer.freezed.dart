// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_brand_mark_layer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumBrandMarkLayer {

/// The compiled artwork of the layer.
 StratumArtwork get artwork;/// Whether the layer paints in the button's foreground color.
 bool get followsForeground;
/// Create a copy of StratumBrandMarkLayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumBrandMarkLayerCopyWith<StratumBrandMarkLayer> get copyWith => _$StratumBrandMarkLayerCopyWithImpl<StratumBrandMarkLayer>(this as StratumBrandMarkLayer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumBrandMarkLayer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumBrandMarkLayer&&(identical(other.artwork, _this.artwork) || other.artwork == _this.artwork)&&(identical(other.followsForeground, _this.followsForeground) || other.followsForeground == _this.followsForeground));
}


@override
int get hashCode {
  final _this = this as StratumBrandMarkLayer;
  return Object.hash(runtimeType,_this.artwork,_this.followsForeground);
}

@override
String toString() {
  final _this = this as StratumBrandMarkLayer;
  return 'StratumBrandMarkLayer(artwork: ${_this.artwork}, followsForeground: ${_this.followsForeground})';
}


}

/// @nodoc
abstract mixin class $StratumBrandMarkLayerCopyWith<$Res>  {
  factory $StratumBrandMarkLayerCopyWith(StratumBrandMarkLayer value, $Res Function(StratumBrandMarkLayer) _then) = _$StratumBrandMarkLayerCopyWithImpl;
@useResult
$Res call({
 StratumArtwork artwork, bool followsForeground
});


$StratumArtworkCopyWith<$Res> get artwork;

}
/// @nodoc
class _$StratumBrandMarkLayerCopyWithImpl<$Res>
    implements $StratumBrandMarkLayerCopyWith<$Res> {
  _$StratumBrandMarkLayerCopyWithImpl(this._self, this._then);

  final StratumBrandMarkLayer _self;
  final $Res Function(StratumBrandMarkLayer) _then;

/// Create a copy of StratumBrandMarkLayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? artwork = null,Object? followsForeground = null,}) {
  return _then(StratumBrandMarkLayer(
artwork: null == artwork ? _self.artwork : artwork // ignore: cast_nullable_to_non_nullable
as StratumArtwork,followsForeground: null == followsForeground ? _self.followsForeground : followsForeground // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of StratumBrandMarkLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumArtworkCopyWith<$Res> get artwork {
  
  return $StratumArtworkCopyWith<$Res>(_self.artwork, (value) {
    return _then(_self.copyWith(artwork: value));
  });
}
}



/// @nodoc


class _StratumBrandMarkLayer implements StratumBrandMarkLayer {
  const _StratumBrandMarkLayer({required this.artwork, required this.followsForeground});
  

/// The compiled artwork of the layer.
@override final  StratumArtwork artwork;
/// Whether the layer paints in the button's foreground color.
@override final  bool followsForeground;

/// Create a copy of StratumBrandMarkLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumBrandMarkLayerCopyWith<_StratumBrandMarkLayer> get copyWith => __$StratumBrandMarkLayerCopyWithImpl<_StratumBrandMarkLayer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumBrandMarkLayer&&(identical(other.artwork, artwork) || other.artwork == artwork)&&(identical(other.followsForeground, followsForeground) || other.followsForeground == followsForeground));
}


@override
int get hashCode {
    return Object.hash(runtimeType,artwork,followsForeground);
}

@override
String toString() {
    return 'StratumBrandMarkLayer(artwork: $artwork, followsForeground: $followsForeground)';
}


}

/// @nodoc
abstract mixin class _$StratumBrandMarkLayerCopyWith<$Res> implements $StratumBrandMarkLayerCopyWith<$Res> {
  factory _$StratumBrandMarkLayerCopyWith(_StratumBrandMarkLayer value, $Res Function(_StratumBrandMarkLayer) _then) = __$StratumBrandMarkLayerCopyWithImpl;
@override @useResult
$Res call({
 StratumArtwork artwork, bool followsForeground
});


@override $StratumArtworkCopyWith<$Res> get artwork;

}
/// @nodoc
class __$StratumBrandMarkLayerCopyWithImpl<$Res>
    implements _$StratumBrandMarkLayerCopyWith<$Res> {
  __$StratumBrandMarkLayerCopyWithImpl(this._self, this._then);

  final _StratumBrandMarkLayer _self;
  final $Res Function(_StratumBrandMarkLayer) _then;

/// Create a copy of StratumBrandMarkLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? artwork = null,Object? followsForeground = null,}) {
  return _then(_StratumBrandMarkLayer(
artwork: null == artwork ? _self.artwork : artwork // ignore: cast_nullable_to_non_nullable
as StratumArtwork,followsForeground: null == followsForeground ? _self.followsForeground : followsForeground // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of StratumBrandMarkLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumArtworkCopyWith<$Res> get artwork {
  
  return $StratumArtworkCopyWith<$Res>(_self.artwork, (value) {
    return _then(_self.copyWith(artwork: value));
  });
}
}

// dart format on
