// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_shortcut_override.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumShortcutOverride implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumShortcutOverride'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShortcutOverride);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumShortcutOverride()';
}


}

/// @nodoc
class $StratumShortcutOverrideCopyWith<$Res>  {
$StratumShortcutOverrideCopyWith(StratumShortcutOverride _, $Res Function(StratumShortcutOverride) __);
}



/// @nodoc


class StratumShortcutOverrideKeys extends StratumShortcutOverride with DiagnosticableTreeMixin {
   StratumShortcutOverrideKeys( List<StratumKey> keys): assert(keys.isNotEmpty, 'keys must not be empty'),assert(keys.where((key) => !key.isModifier).length == 1, 'keys must hold exactly one key other than the modifiers'),_keys = keys,super._();
  

 final  List<StratumKey> _keys;
 List<StratumKey> get keys {
  if (_keys is EqualUnmodifiableListView) return _keys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keys);
}


/// Create a copy of StratumShortcutOverride
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumShortcutOverrideKeysCopyWith<StratumShortcutOverrideKeys> get copyWith => _$StratumShortcutOverrideKeysCopyWithImpl<StratumShortcutOverrideKeys>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumShortcutOverride.keys'))
    ..add(DiagnosticsProperty('keys', keys));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShortcutOverrideKeys&&const DeepCollectionEquality().equals(other.keys, _keys));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_keys));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumShortcutOverride.keys(keys: $keys)';
}


}

/// @nodoc
abstract mixin class $StratumShortcutOverrideKeysCopyWith<$Res> implements $StratumShortcutOverrideCopyWith<$Res> {
  factory $StratumShortcutOverrideKeysCopyWith(StratumShortcutOverrideKeys value, $Res Function(StratumShortcutOverrideKeys) _then) = _$StratumShortcutOverrideKeysCopyWithImpl;
@useResult
$Res call({
 List<StratumKey> keys
});




}
/// @nodoc
class _$StratumShortcutOverrideKeysCopyWithImpl<$Res>
    implements $StratumShortcutOverrideKeysCopyWith<$Res> {
  _$StratumShortcutOverrideKeysCopyWithImpl(this._self, this._then);

  final StratumShortcutOverrideKeys _self;
  final $Res Function(StratumShortcutOverrideKeys) _then;

/// Create a copy of StratumShortcutOverride
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? keys = null,}) {
  return _then(StratumShortcutOverrideKeys(
null == keys ? _self._keys : keys // ignore: cast_nullable_to_non_nullable
as List<StratumKey>,
  ));
}


}

/// @nodoc


class StratumShortcutOverridePlatforms extends StratumShortcutOverride with DiagnosticableTreeMixin {
   StratumShortcutOverridePlatforms( Map<TargetPlatform, List<StratumKey>> keys): assert(keys.values.every((keys) => keys.isNotEmpty), 'keys must not be empty'),assert(keys.values.every((keys) => keys.where((key) => !key.isModifier).length == 1), 'keys must hold exactly one key other than the modifiers'),_keys = keys,super._();
  

 final  Map<TargetPlatform, List<StratumKey>> _keys;
 Map<TargetPlatform, List<StratumKey>> get keys {
  if (_keys is EqualUnmodifiableMapView) return _keys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_keys);
}


/// Create a copy of StratumShortcutOverride
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumShortcutOverridePlatformsCopyWith<StratumShortcutOverridePlatforms> get copyWith => _$StratumShortcutOverridePlatformsCopyWithImpl<StratumShortcutOverridePlatforms>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumShortcutOverride.platforms'))
    ..add(DiagnosticsProperty('keys', keys));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShortcutOverridePlatforms&&const DeepCollectionEquality().equals(other.keys, _keys));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_keys));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumShortcutOverride.platforms(keys: $keys)';
}


}

/// @nodoc
abstract mixin class $StratumShortcutOverridePlatformsCopyWith<$Res> implements $StratumShortcutOverrideCopyWith<$Res> {
  factory $StratumShortcutOverridePlatformsCopyWith(StratumShortcutOverridePlatforms value, $Res Function(StratumShortcutOverridePlatforms) _then) = _$StratumShortcutOverridePlatformsCopyWithImpl;
@useResult
$Res call({
 Map<TargetPlatform, List<StratumKey>> keys
});




}
/// @nodoc
class _$StratumShortcutOverridePlatformsCopyWithImpl<$Res>
    implements $StratumShortcutOverridePlatformsCopyWith<$Res> {
  _$StratumShortcutOverridePlatformsCopyWithImpl(this._self, this._then);

  final StratumShortcutOverridePlatforms _self;
  final $Res Function(StratumShortcutOverridePlatforms) _then;

/// Create a copy of StratumShortcutOverride
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? keys = null,}) {
  return _then(StratumShortcutOverridePlatforms(
null == keys ? _self._keys : keys // ignore: cast_nullable_to_non_nullable
as Map<TargetPlatform, List<StratumKey>>,
  ));
}


}

/// @nodoc


class StratumShortcutOverrideOff extends StratumShortcutOverride with DiagnosticableTreeMixin {
  const StratumShortcutOverrideOff(): super._();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumShortcutOverride.off'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShortcutOverrideOff);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumShortcutOverride.off()';
}


}




// dart format on
