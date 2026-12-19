// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_shortcut_choice_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumShortcutChoiceResult {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShortcutChoiceResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumShortcutChoiceResult()';
}


}

/// @nodoc
class $StratumShortcutChoiceResultCopyWith<$Res>  {
$StratumShortcutChoiceResultCopyWith(StratumShortcutChoiceResult _, $Res Function(StratumShortcutChoiceResult) __);
}



/// @nodoc


class StratumShortcutChoiceDone implements StratumShortcutChoiceResult {
  const StratumShortcutChoiceDone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShortcutChoiceDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumShortcutChoiceResult.done()';
}


}




/// @nodoc


class StratumShortcutChoiceTaken implements StratumShortcutChoiceResult {
  const StratumShortcutChoiceTaken(this.otherId);
  

 final  String otherId;

/// Create a copy of StratumShortcutChoiceResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumShortcutChoiceTakenCopyWith<StratumShortcutChoiceTaken> get copyWith => _$StratumShortcutChoiceTakenCopyWithImpl<StratumShortcutChoiceTaken>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShortcutChoiceTaken&&(identical(other.otherId, otherId) || other.otherId == otherId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,otherId);
}

@override
String toString() {
    return 'StratumShortcutChoiceResult.taken(otherId: $otherId)';
}


}

/// @nodoc
abstract mixin class $StratumShortcutChoiceTakenCopyWith<$Res> implements $StratumShortcutChoiceResultCopyWith<$Res> {
  factory $StratumShortcutChoiceTakenCopyWith(StratumShortcutChoiceTaken value, $Res Function(StratumShortcutChoiceTaken) _then) = _$StratumShortcutChoiceTakenCopyWithImpl;
@useResult
$Res call({
 String otherId
});




}
/// @nodoc
class _$StratumShortcutChoiceTakenCopyWithImpl<$Res>
    implements $StratumShortcutChoiceTakenCopyWith<$Res> {
  _$StratumShortcutChoiceTakenCopyWithImpl(this._self, this._then);

  final StratumShortcutChoiceTaken _self;
  final $Res Function(StratumShortcutChoiceTaken) _then;

/// Create a copy of StratumShortcutChoiceResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? otherId = null,}) {
  return _then(StratumShortcutChoiceTaken(
null == otherId ? _self.otherId : otherId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StratumShortcutChoiceReserved implements StratumShortcutChoiceResult {
  const StratumShortcutChoiceReserved(this.key);
  

 final  StratumKey key;

/// Create a copy of StratumShortcutChoiceResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumShortcutChoiceReservedCopyWith<StratumShortcutChoiceReserved> get copyWith => _$StratumShortcutChoiceReservedCopyWithImpl<StratumShortcutChoiceReserved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShortcutChoiceReserved&&(identical(other.key, key) || other.key == key));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key);
}

@override
String toString() {
    return 'StratumShortcutChoiceResult.reserved(key: $key)';
}


}

/// @nodoc
abstract mixin class $StratumShortcutChoiceReservedCopyWith<$Res> implements $StratumShortcutChoiceResultCopyWith<$Res> {
  factory $StratumShortcutChoiceReservedCopyWith(StratumShortcutChoiceReserved value, $Res Function(StratumShortcutChoiceReserved) _then) = _$StratumShortcutChoiceReservedCopyWithImpl;
@useResult
$Res call({
 StratumKey key
});


$StratumKeyCopyWith<$Res> get key;

}
/// @nodoc
class _$StratumShortcutChoiceReservedCopyWithImpl<$Res>
    implements $StratumShortcutChoiceReservedCopyWith<$Res> {
  _$StratumShortcutChoiceReservedCopyWithImpl(this._self, this._then);

  final StratumShortcutChoiceReserved _self;
  final $Res Function(StratumShortcutChoiceReserved) _then;

/// Create a copy of StratumShortcutChoiceResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,}) {
  return _then(StratumShortcutChoiceReserved(
null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as StratumKey,
  ));
}

/// Create a copy of StratumShortcutChoiceResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumKeyCopyWith<$Res> get key {
  
  return $StratumKeyCopyWith<$Res>(_self.key, (value) {
    return _then(_self.copyWith(key: value));
  });
}
}

/// @nodoc


class StratumShortcutChoiceInvalid implements StratumShortcutChoiceResult {
  const StratumShortcutChoiceInvalid();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumShortcutChoiceInvalid);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumShortcutChoiceResult.invalid()';
}


}




// dart format on
