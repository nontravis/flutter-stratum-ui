// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_key.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumKey implements DiagnosticableTreeMixin {

 String? get label;
/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumKeyCopyWith<StratumKey> get copyWith => _$StratumKeyCopyWithImpl<StratumKey>(this as StratumKey, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as StratumKey;
  properties
    ..add(DiagnosticsProperty('type', 'StratumKey'))
    ..add(DiagnosticsProperty('label', _this.label));
}

@override
bool operator ==(Object other) {
  final _this = this as StratumKey;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumKey&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as StratumKey;
  return Object.hash(runtimeType,_this.label);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as StratumKey;
  return 'StratumKey(label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $StratumKeyCopyWith<$Res>  {
  factory $StratumKeyCopyWith(StratumKey value, $Res Function(StratumKey) _then) = _$StratumKeyCopyWithImpl;
@useResult
$Res call({
 String? label
});




}
/// @nodoc
class _$StratumKeyCopyWithImpl<$Res>
    implements $StratumKeyCopyWith<$Res> {
  _$StratumKeyCopyWithImpl(this._self, this._then);

  final StratumKey _self;
  final $Res Function(StratumKey) _then;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = freezed,}) {
  return _then(_self.copyWith(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class _ShiftKey extends StratumKey with DiagnosticableTreeMixin {
  const _ShiftKey({this.label}): assert(label == null || label.length > 0, 'label must not be empty'),super._();
  

@override final  String? label;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShiftKeyCopyWith<_ShiftKey> get copyWith => __$ShiftKeyCopyWithImpl<_ShiftKey>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumKey.shift'))
    ..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShiftKey&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumKey.shift(label: $label)';
}


}

/// @nodoc
abstract mixin class _$ShiftKeyCopyWith<$Res> implements $StratumKeyCopyWith<$Res> {
  factory _$ShiftKeyCopyWith(_ShiftKey value, $Res Function(_ShiftKey) _then) = __$ShiftKeyCopyWithImpl;
@override @useResult
$Res call({
 String? label
});




}
/// @nodoc
class __$ShiftKeyCopyWithImpl<$Res>
    implements _$ShiftKeyCopyWith<$Res> {
  __$ShiftKeyCopyWithImpl(this._self, this._then);

  final _ShiftKey _self;
  final $Res Function(_ShiftKey) _then;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = freezed,}) {
  return _then(_ShiftKey(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _ControlKey extends StratumKey with DiagnosticableTreeMixin {
  const _ControlKey({this.label}): assert(label == null || label.length > 0, 'label must not be empty'),super._();
  

@override final  String? label;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ControlKeyCopyWith<_ControlKey> get copyWith => __$ControlKeyCopyWithImpl<_ControlKey>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumKey.control'))
    ..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ControlKey&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumKey.control(label: $label)';
}


}

/// @nodoc
abstract mixin class _$ControlKeyCopyWith<$Res> implements $StratumKeyCopyWith<$Res> {
  factory _$ControlKeyCopyWith(_ControlKey value, $Res Function(_ControlKey) _then) = __$ControlKeyCopyWithImpl;
@override @useResult
$Res call({
 String? label
});




}
/// @nodoc
class __$ControlKeyCopyWithImpl<$Res>
    implements _$ControlKeyCopyWith<$Res> {
  __$ControlKeyCopyWithImpl(this._self, this._then);

  final _ControlKey _self;
  final $Res Function(_ControlKey) _then;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = freezed,}) {
  return _then(_ControlKey(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _OptionKey extends StratumKey with DiagnosticableTreeMixin {
  const _OptionKey({this.label}): assert(label == null || label.length > 0, 'label must not be empty'),super._();
  

@override final  String? label;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OptionKeyCopyWith<_OptionKey> get copyWith => __$OptionKeyCopyWithImpl<_OptionKey>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumKey.option'))
    ..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OptionKey&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumKey.option(label: $label)';
}


}

/// @nodoc
abstract mixin class _$OptionKeyCopyWith<$Res> implements $StratumKeyCopyWith<$Res> {
  factory _$OptionKeyCopyWith(_OptionKey value, $Res Function(_OptionKey) _then) = __$OptionKeyCopyWithImpl;
@override @useResult
$Res call({
 String? label
});




}
/// @nodoc
class __$OptionKeyCopyWithImpl<$Res>
    implements _$OptionKeyCopyWith<$Res> {
  __$OptionKeyCopyWithImpl(this._self, this._then);

  final _OptionKey _self;
  final $Res Function(_OptionKey) _then;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = freezed,}) {
  return _then(_OptionKey(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _CommandKey extends StratumKey with DiagnosticableTreeMixin {
  const _CommandKey({this.label}): assert(label == null || label.length > 0, 'label must not be empty'),super._();
  

@override final  String? label;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommandKeyCopyWith<_CommandKey> get copyWith => __$CommandKeyCopyWithImpl<_CommandKey>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumKey.command'))
    ..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommandKey&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumKey.command(label: $label)';
}


}

/// @nodoc
abstract mixin class _$CommandKeyCopyWith<$Res> implements $StratumKeyCopyWith<$Res> {
  factory _$CommandKeyCopyWith(_CommandKey value, $Res Function(_CommandKey) _then) = __$CommandKeyCopyWithImpl;
@override @useResult
$Res call({
 String? label
});




}
/// @nodoc
class __$CommandKeyCopyWithImpl<$Res>
    implements _$CommandKeyCopyWith<$Res> {
  __$CommandKeyCopyWithImpl(this._self, this._then);

  final _CommandKey _self;
  final $Res Function(_CommandKey) _then;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = freezed,}) {
  return _then(_CommandKey(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _PrimaryKey extends StratumKey with DiagnosticableTreeMixin {
  const _PrimaryKey({this.label}): assert(label == null || label.length > 0, 'label must not be empty'),super._();
  

@override final  String? label;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrimaryKeyCopyWith<_PrimaryKey> get copyWith => __$PrimaryKeyCopyWithImpl<_PrimaryKey>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumKey.primary'))
    ..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrimaryKey&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumKey.primary(label: $label)';
}


}

/// @nodoc
abstract mixin class _$PrimaryKeyCopyWith<$Res> implements $StratumKeyCopyWith<$Res> {
  factory _$PrimaryKeyCopyWith(_PrimaryKey value, $Res Function(_PrimaryKey) _then) = __$PrimaryKeyCopyWithImpl;
@override @useResult
$Res call({
 String? label
});




}
/// @nodoc
class __$PrimaryKeyCopyWithImpl<$Res>
    implements _$PrimaryKeyCopyWith<$Res> {
  __$PrimaryKeyCopyWithImpl(this._self, this._then);

  final _PrimaryKey _self;
  final $Res Function(_PrimaryKey) _then;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = freezed,}) {
  return _then(_PrimaryKey(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _CharacterKey extends StratumKey with DiagnosticableTreeMixin {
  const _CharacterKey(this.character, {this.logicalKey, this.label}): assert(character.length > 0, 'character must not be empty'),assert(label == null || label.length > 0, 'label must not be empty'),super._();
  

 final  String character;
 final  LogicalKeyboardKey? logicalKey;
@override final  String? label;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CharacterKeyCopyWith<_CharacterKey> get copyWith => __$CharacterKeyCopyWithImpl<_CharacterKey>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StratumKey.character'))
    ..add(DiagnosticsProperty('character', character))..add(DiagnosticsProperty('logicalKey', logicalKey))..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CharacterKey&&(identical(other.character, character) || other.character == character)&&(identical(other.logicalKey, logicalKey) || other.logicalKey == logicalKey)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,character,logicalKey,label);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StratumKey.character(character: $character, logicalKey: $logicalKey, label: $label)';
}


}

/// @nodoc
abstract mixin class _$CharacterKeyCopyWith<$Res> implements $StratumKeyCopyWith<$Res> {
  factory _$CharacterKeyCopyWith(_CharacterKey value, $Res Function(_CharacterKey) _then) = __$CharacterKeyCopyWithImpl;
@override @useResult
$Res call({
 String character, LogicalKeyboardKey? logicalKey, String? label
});




}
/// @nodoc
class __$CharacterKeyCopyWithImpl<$Res>
    implements _$CharacterKeyCopyWith<$Res> {
  __$CharacterKeyCopyWithImpl(this._self, this._then);

  final _CharacterKey _self;
  final $Res Function(_CharacterKey) _then;

/// Create a copy of StratumKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? character = null,Object? logicalKey = freezed,Object? label = freezed,}) {
  return _then(_CharacterKey(
null == character ? _self.character : character // ignore: cast_nullable_to_non_nullable
as String,logicalKey: freezed == logicalKey ? _self.logicalKey : logicalKey // ignore: cast_nullable_to_non_nullable
as LogicalKeyboardKey?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
