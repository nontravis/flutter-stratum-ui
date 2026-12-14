// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../theme_asset.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumThemeAsset {


/// Create a copy of StratumThemeAsset
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumThemeAssetCopyWith<StratumThemeAsset> get copyWith => _$StratumThemeAssetCopyWithImpl<StratumThemeAsset>(this as StratumThemeAsset, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumThemeAsset;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumThemeAsset&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.path, _this.path) || other.path == _this.path));
}


@override
int get hashCode {
  final _this = this as StratumThemeAsset;
  return Object.hash(runtimeType,_this.kind,_this.path);
}



}

/// @nodoc
abstract mixin class $StratumThemeAssetCopyWith<$Res>  {
  factory $StratumThemeAssetCopyWith(StratumThemeAsset value, $Res Function(StratumThemeAsset) _then) = _$StratumThemeAssetCopyWithImpl;
@useResult
$Res call({
 StratumAssetKind kind, String path
});




}
/// @nodoc
class _$StratumThemeAssetCopyWithImpl<$Res>
    implements $StratumThemeAssetCopyWith<$Res> {
  _$StratumThemeAssetCopyWithImpl(this._self, this._then);

  final StratumThemeAsset _self;
  final $Res Function(StratumThemeAsset) _then;

/// Create a copy of StratumThemeAsset
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? path = null,}) {
  return _then(StratumThemeAsset(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as StratumAssetKind,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc
mixin _$StratumThemeAssetSlot {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumThemeAssetSlot);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumThemeAssetSlot()';
}


}

/// @nodoc
class $StratumThemeAssetSlotCopyWith<$Res>  {
$StratumThemeAssetSlotCopyWith(StratumThemeAssetSlot _, $Res Function(StratumThemeAssetSlot) __);
}



/// @nodoc


class StratumSingleThemeAssetSlot extends StratumThemeAssetSlot {
  const StratumSingleThemeAssetSlot(this.asset): super._();
  

 final  StratumThemeAsset asset;

/// Create a copy of StratumThemeAssetSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumSingleThemeAssetSlotCopyWith<StratumSingleThemeAssetSlot> get copyWith => _$StratumSingleThemeAssetSlotCopyWithImpl<StratumSingleThemeAssetSlot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumSingleThemeAssetSlot&&(identical(other.asset, asset) || other.asset == asset));
}


@override
int get hashCode {
    return Object.hash(runtimeType,asset);
}

@override
String toString() {
    return 'StratumThemeAssetSlot.single(asset: $asset)';
}


}

/// @nodoc
abstract mixin class $StratumSingleThemeAssetSlotCopyWith<$Res> implements $StratumThemeAssetSlotCopyWith<$Res> {
  factory $StratumSingleThemeAssetSlotCopyWith(StratumSingleThemeAssetSlot value, $Res Function(StratumSingleThemeAssetSlot) _then) = _$StratumSingleThemeAssetSlotCopyWithImpl;
@useResult
$Res call({
 StratumThemeAsset asset
});


$StratumThemeAssetCopyWith<$Res> get asset;

}
/// @nodoc
class _$StratumSingleThemeAssetSlotCopyWithImpl<$Res>
    implements $StratumSingleThemeAssetSlotCopyWith<$Res> {
  _$StratumSingleThemeAssetSlotCopyWithImpl(this._self, this._then);

  final StratumSingleThemeAssetSlot _self;
  final $Res Function(StratumSingleThemeAssetSlot) _then;

/// Create a copy of StratumThemeAssetSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? asset = null,}) {
  return _then(StratumSingleThemeAssetSlot(
null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as StratumThemeAsset,
  ));
}

/// Create a copy of StratumThemeAssetSlot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumThemeAssetCopyWith<$Res> get asset {
  
  return $StratumThemeAssetCopyWith<$Res>(_self.asset, (value) {
    return _then(_self.copyWith(asset: value));
  });
}
}

/// @nodoc


class StratumPairThemeAssetSlot extends StratumThemeAssetSlot {
  const StratumPairThemeAssetSlot({required this.light, required this.dark}): super._();
  

 final  StratumThemeAsset light;
 final  StratumThemeAsset dark;

/// Create a copy of StratumThemeAssetSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumPairThemeAssetSlotCopyWith<StratumPairThemeAssetSlot> get copyWith => _$StratumPairThemeAssetSlotCopyWithImpl<StratumPairThemeAssetSlot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumPairThemeAssetSlot&&(identical(other.light, light) || other.light == light)&&(identical(other.dark, dark) || other.dark == dark));
}


@override
int get hashCode {
    return Object.hash(runtimeType,light,dark);
}

@override
String toString() {
    return 'StratumThemeAssetSlot.pair(light: $light, dark: $dark)';
}


}

/// @nodoc
abstract mixin class $StratumPairThemeAssetSlotCopyWith<$Res> implements $StratumThemeAssetSlotCopyWith<$Res> {
  factory $StratumPairThemeAssetSlotCopyWith(StratumPairThemeAssetSlot value, $Res Function(StratumPairThemeAssetSlot) _then) = _$StratumPairThemeAssetSlotCopyWithImpl;
@useResult
$Res call({
 StratumThemeAsset light, StratumThemeAsset dark
});


$StratumThemeAssetCopyWith<$Res> get light;$StratumThemeAssetCopyWith<$Res> get dark;

}
/// @nodoc
class _$StratumPairThemeAssetSlotCopyWithImpl<$Res>
    implements $StratumPairThemeAssetSlotCopyWith<$Res> {
  _$StratumPairThemeAssetSlotCopyWithImpl(this._self, this._then);

  final StratumPairThemeAssetSlot _self;
  final $Res Function(StratumPairThemeAssetSlot) _then;

/// Create a copy of StratumThemeAssetSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? light = null,Object? dark = null,}) {
  return _then(StratumPairThemeAssetSlot(
light: null == light ? _self.light : light // ignore: cast_nullable_to_non_nullable
as StratumThemeAsset,dark: null == dark ? _self.dark : dark // ignore: cast_nullable_to_non_nullable
as StratumThemeAsset,
  ));
}

/// Create a copy of StratumThemeAssetSlot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumThemeAssetCopyWith<$Res> get light {
  
  return $StratumThemeAssetCopyWith<$Res>(_self.light, (value) {
    return _then(_self.copyWith(light: value));
  });
}/// Create a copy of StratumThemeAssetSlot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumThemeAssetCopyWith<$Res> get dark {
  
  return $StratumThemeAssetCopyWith<$Res>(_self.dark, (value) {
    return _then(_self.copyWith(dark: value));
  });
}
}

// dart format on
