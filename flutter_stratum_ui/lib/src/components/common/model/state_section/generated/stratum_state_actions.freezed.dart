// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_state_actions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumStateActions {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumStateActions);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumStateActions()';
}


}

/// @nodoc
class $StratumStateActionsCopyWith<$Res>  {
$StratumStateActionsCopyWith(StratumStateActions _, $Res Function(StratumStateActions) __);
}



/// @nodoc


class StratumStateButtons implements StratumStateActions {
  const StratumStateButtons({this.primary, this.secondary, this.tertiary, this.position});
  

 final  StratumFeedbackAction? primary;
 final  StratumFeedbackAction? secondary;
 final  StratumFeedbackAction? tertiary;
/// Null seats the buttons at the center of a centered section, else at
/// the start.
 final  StratumBottomActionsPosition? position;

/// Create a copy of StratumStateActions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumStateButtonsCopyWith<StratumStateButtons> get copyWith => _$StratumStateButtonsCopyWithImpl<StratumStateButtons>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumStateButtons&&(identical(other.primary, primary) || other.primary == primary)&&(identical(other.secondary, secondary) || other.secondary == secondary)&&(identical(other.tertiary, tertiary) || other.tertiary == tertiary)&&(identical(other.position, position) || other.position == position));
}


@override
int get hashCode {
    return Object.hash(runtimeType,primary,secondary,tertiary,position);
}

@override
String toString() {
    return 'StratumStateActions.buttons(primary: $primary, secondary: $secondary, tertiary: $tertiary, position: $position)';
}


}

/// @nodoc
abstract mixin class $StratumStateButtonsCopyWith<$Res> implements $StratumStateActionsCopyWith<$Res> {
  factory $StratumStateButtonsCopyWith(StratumStateButtons value, $Res Function(StratumStateButtons) _then) = _$StratumStateButtonsCopyWithImpl;
@useResult
$Res call({
 StratumFeedbackAction? primary, StratumFeedbackAction? secondary, StratumFeedbackAction? tertiary, StratumBottomActionsPosition? position
});


$StratumFeedbackActionCopyWith<$Res>? get primary;$StratumFeedbackActionCopyWith<$Res>? get secondary;$StratumFeedbackActionCopyWith<$Res>? get tertiary;

}
/// @nodoc
class _$StratumStateButtonsCopyWithImpl<$Res>
    implements $StratumStateButtonsCopyWith<$Res> {
  _$StratumStateButtonsCopyWithImpl(this._self, this._then);

  final StratumStateButtons _self;
  final $Res Function(StratumStateButtons) _then;

/// Create a copy of StratumStateActions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? primary = freezed,Object? secondary = freezed,Object? tertiary = freezed,Object? position = freezed,}) {
  return _then(StratumStateButtons(
primary: freezed == primary ? _self.primary : primary // ignore: cast_nullable_to_non_nullable
as StratumFeedbackAction?,secondary: freezed == secondary ? _self.secondary : secondary // ignore: cast_nullable_to_non_nullable
as StratumFeedbackAction?,tertiary: freezed == tertiary ? _self.tertiary : tertiary // ignore: cast_nullable_to_non_nullable
as StratumFeedbackAction?,position: freezed == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as StratumBottomActionsPosition?,
  ));
}

/// Create a copy of StratumStateActions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumFeedbackActionCopyWith<$Res>? get primary {
    if (_self.primary == null) {
    return null;
  }

  return $StratumFeedbackActionCopyWith<$Res>(_self.primary!, (value) {
    return _then(_self.copyWith(primary: value));
  });
}/// Create a copy of StratumStateActions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumFeedbackActionCopyWith<$Res>? get secondary {
    if (_self.secondary == null) {
    return null;
  }

  return $StratumFeedbackActionCopyWith<$Res>(_self.secondary!, (value) {
    return _then(_self.copyWith(secondary: value));
  });
}/// Create a copy of StratumStateActions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumFeedbackActionCopyWith<$Res>? get tertiary {
    if (_self.tertiary == null) {
    return null;
  }

  return $StratumFeedbackActionCopyWith<$Res>(_self.tertiary!, (value) {
    return _then(_self.copyWith(tertiary: value));
  });
}
}

/// @nodoc


class StratumStateSlot implements StratumStateActions {
  const StratumStateSlot(this.child);
  

 final  Widget child;

/// Create a copy of StratumStateActions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumStateSlotCopyWith<StratumStateSlot> get copyWith => _$StratumStateSlotCopyWithImpl<StratumStateSlot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumStateSlot&&(identical(other.child, child) || other.child == child));
}


@override
int get hashCode {
    return Object.hash(runtimeType,child);
}

@override
String toString() {
    return 'StratumStateActions.slot(child: $child)';
}


}

/// @nodoc
abstract mixin class $StratumStateSlotCopyWith<$Res> implements $StratumStateActionsCopyWith<$Res> {
  factory $StratumStateSlotCopyWith(StratumStateSlot value, $Res Function(StratumStateSlot) _then) = _$StratumStateSlotCopyWithImpl;
@useResult
$Res call({
 Widget child
});




}
/// @nodoc
class _$StratumStateSlotCopyWithImpl<$Res>
    implements $StratumStateSlotCopyWith<$Res> {
  _$StratumStateSlotCopyWithImpl(this._self, this._then);

  final StratumStateSlot _self;
  final $Res Function(StratumStateSlot) _then;

/// Create a copy of StratumStateActions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? child = null,}) {
  return _then(StratumStateSlot(
null == child ? _self.child : child // ignore: cast_nullable_to_non_nullable
as Widget,
  ));
}


}

// dart format on
