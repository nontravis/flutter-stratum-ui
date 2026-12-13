// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chat_reaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChatReaction {

/// The emoji, such as a thumbs up.
 String get emoji;/// How many people reacted with [emoji].
 int get count;/// Whether the current user is one of them.
 bool get mine;
/// Create a copy of StratumChatReaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChatReactionCopyWith<StratumChatReaction> get copyWith => _$StratumChatReactionCopyWithImpl<StratumChatReaction>(this as StratumChatReaction, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChatReaction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChatReaction&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.mine, _this.mine) || other.mine == _this.mine));
}


@override
int get hashCode {
  final _this = this as StratumChatReaction;
  return Object.hash(runtimeType,_this.emoji,_this.count,_this.mine);
}

@override
String toString() {
  final _this = this as StratumChatReaction;
  return 'StratumChatReaction(emoji: ${_this.emoji}, count: ${_this.count}, mine: ${_this.mine})';
}


}

/// @nodoc
abstract mixin class $StratumChatReactionCopyWith<$Res>  {
  factory $StratumChatReactionCopyWith(StratumChatReaction value, $Res Function(StratumChatReaction) _then) = _$StratumChatReactionCopyWithImpl;
@useResult
$Res call({
 String emoji, int count, bool mine
});




}
/// @nodoc
class _$StratumChatReactionCopyWithImpl<$Res>
    implements $StratumChatReactionCopyWith<$Res> {
  _$StratumChatReactionCopyWithImpl(this._self, this._then);

  final StratumChatReaction _self;
  final $Res Function(StratumChatReaction) _then;

/// Create a copy of StratumChatReaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? emoji = null,Object? count = null,Object? mine = null,}) {
  return _then(StratumChatReaction(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _StratumChatReaction implements StratumChatReaction {
  const _StratumChatReaction({required this.emoji, required this.count, this.mine = false});
  

/// The emoji, such as a thumbs up.
@override final  String emoji;
/// How many people reacted with [emoji].
@override final  int count;
/// Whether the current user is one of them.
@override@JsonKey() final  bool mine;

/// Create a copy of StratumChatReaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumChatReactionCopyWith<_StratumChatReaction> get copyWith => __$StratumChatReactionCopyWithImpl<_StratumChatReaction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumChatReaction&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.count, count) || other.count == count)&&(identical(other.mine, mine) || other.mine == mine));
}


@override
int get hashCode {
    return Object.hash(runtimeType,emoji,count,mine);
}

@override
String toString() {
    return 'StratumChatReaction(emoji: $emoji, count: $count, mine: $mine)';
}


}

/// @nodoc
abstract mixin class _$StratumChatReactionCopyWith<$Res> implements $StratumChatReactionCopyWith<$Res> {
  factory _$StratumChatReactionCopyWith(_StratumChatReaction value, $Res Function(_StratumChatReaction) _then) = __$StratumChatReactionCopyWithImpl;
@override @useResult
$Res call({
 String emoji, int count, bool mine
});




}
/// @nodoc
class __$StratumChatReactionCopyWithImpl<$Res>
    implements _$StratumChatReactionCopyWith<$Res> {
  __$StratumChatReactionCopyWithImpl(this._self, this._then);

  final _StratumChatReaction _self;
  final $Res Function(_StratumChatReaction) _then;

/// Create a copy of StratumChatReaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? emoji = null,Object? count = null,Object? mine = null,}) {
  return _then(_StratumChatReaction(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
