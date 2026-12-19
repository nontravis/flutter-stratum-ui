// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_divider_addon.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumDividerAddon {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumDividerAddon);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumDividerAddon()';
}


}

/// @nodoc
class $StratumDividerAddonCopyWith<$Res>  {
$StratumDividerAddonCopyWith(StratumDividerAddon _, $Res Function(StratumDividerAddon) __);
}



/// @nodoc


class StratumDividerCaption implements StratumDividerAddon {
  const StratumDividerCaption(this.text, {this.place = StratumDividerCaptionPlace.center});
  

 final  String text;
@JsonKey() final  StratumDividerCaptionPlace place;

/// Create a copy of StratumDividerAddon
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumDividerCaptionCopyWith<StratumDividerCaption> get copyWith => _$StratumDividerCaptionCopyWithImpl<StratumDividerCaption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumDividerCaption&&(identical(other.text, text) || other.text == text)&&(identical(other.place, place) || other.place == place));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,place);
}

@override
String toString() {
    return 'StratumDividerAddon.caption(text: $text, place: $place)';
}


}

/// @nodoc
abstract mixin class $StratumDividerCaptionCopyWith<$Res> implements $StratumDividerAddonCopyWith<$Res> {
  factory $StratumDividerCaptionCopyWith(StratumDividerCaption value, $Res Function(StratumDividerCaption) _then) = _$StratumDividerCaptionCopyWithImpl;
@useResult
$Res call({
 String text, StratumDividerCaptionPlace place
});




}
/// @nodoc
class _$StratumDividerCaptionCopyWithImpl<$Res>
    implements $StratumDividerCaptionCopyWith<$Res> {
  _$StratumDividerCaptionCopyWithImpl(this._self, this._then);

  final StratumDividerCaption _self;
  final $Res Function(StratumDividerCaption) _then;

/// Create a copy of StratumDividerAddon
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,Object? place = null,}) {
  return _then(StratumDividerCaption(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as StratumDividerCaptionPlace,
  ));
}


}

/// @nodoc


class StratumDividerSlot implements StratumDividerAddon {
  const StratumDividerSlot(this.child);
  

 final  Widget child;

/// Create a copy of StratumDividerAddon
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumDividerSlotCopyWith<StratumDividerSlot> get copyWith => _$StratumDividerSlotCopyWithImpl<StratumDividerSlot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumDividerSlot&&(identical(other.child, child) || other.child == child));
}


@override
int get hashCode {
    return Object.hash(runtimeType,child);
}

@override
String toString() {
    return 'StratumDividerAddon.slot(child: $child)';
}


}

/// @nodoc
abstract mixin class $StratumDividerSlotCopyWith<$Res> implements $StratumDividerAddonCopyWith<$Res> {
  factory $StratumDividerSlotCopyWith(StratumDividerSlot value, $Res Function(StratumDividerSlot) _then) = _$StratumDividerSlotCopyWithImpl;
@useResult
$Res call({
 Widget child
});




}
/// @nodoc
class _$StratumDividerSlotCopyWithImpl<$Res>
    implements $StratumDividerSlotCopyWith<$Res> {
  _$StratumDividerSlotCopyWithImpl(this._self, this._then);

  final StratumDividerSlot _self;
  final $Res Function(StratumDividerSlot) _then;

/// Create a copy of StratumDividerAddon
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? child = null,}) {
  return _then(StratumDividerSlot(
null == child ? _self.child : child // ignore: cast_nullable_to_non_nullable
as Widget,
  ));
}


}

// dart format on
