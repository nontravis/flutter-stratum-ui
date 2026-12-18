// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_icon_content.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumIconContent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumIconContent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumIconContent()';
}


}

/// @nodoc
class $StratumIconContentCopyWith<$Res>  {
$StratumIconContentCopyWith(StratumIconContent _, $Res Function(StratumIconContent) __);
}



/// @nodoc


class StratumIconGlyph implements StratumIconContent {
  const StratumIconGlyph(this.icon, {this.filled});
  

 final  IconData icon;
 final  IconData? filled;

/// Create a copy of StratumIconContent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumIconGlyphCopyWith<StratumIconGlyph> get copyWith => _$StratumIconGlyphCopyWithImpl<StratumIconGlyph>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumIconGlyph&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.filled, filled) || other.filled == filled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,icon,filled);
}

@override
String toString() {
    return 'StratumIconContent.icon(icon: $icon, filled: $filled)';
}


}

/// @nodoc
abstract mixin class $StratumIconGlyphCopyWith<$Res> implements $StratumIconContentCopyWith<$Res> {
  factory $StratumIconGlyphCopyWith(StratumIconGlyph value, $Res Function(StratumIconGlyph) _then) = _$StratumIconGlyphCopyWithImpl;
@useResult
$Res call({
 IconData icon, IconData? filled
});




}
/// @nodoc
class _$StratumIconGlyphCopyWithImpl<$Res>
    implements $StratumIconGlyphCopyWith<$Res> {
  _$StratumIconGlyphCopyWithImpl(this._self, this._then);

  final StratumIconGlyph _self;
  final $Res Function(StratumIconGlyph) _then;

/// Create a copy of StratumIconContent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? icon = null,Object? filled = freezed,}) {
  return _then(StratumIconGlyph(
null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as IconData,filled: freezed == filled ? _self.filled : filled // ignore: cast_nullable_to_non_nullable
as IconData?,
  ));
}


}

/// @nodoc


class StratumIconEmoji implements StratumIconContent {
  const StratumIconEmoji(this.emoji): assert(emoji != '', 'StratumIconContent.emoji must not be empty.');
  

 final  String emoji;

/// Create a copy of StratumIconContent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumIconEmojiCopyWith<StratumIconEmoji> get copyWith => _$StratumIconEmojiCopyWithImpl<StratumIconEmoji>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumIconEmoji&&(identical(other.emoji, emoji) || other.emoji == emoji));
}


@override
int get hashCode {
    return Object.hash(runtimeType,emoji);
}

@override
String toString() {
    return 'StratumIconContent.emoji(emoji: $emoji)';
}


}

/// @nodoc
abstract mixin class $StratumIconEmojiCopyWith<$Res> implements $StratumIconContentCopyWith<$Res> {
  factory $StratumIconEmojiCopyWith(StratumIconEmoji value, $Res Function(StratumIconEmoji) _then) = _$StratumIconEmojiCopyWithImpl;
@useResult
$Res call({
 String emoji
});




}
/// @nodoc
class _$StratumIconEmojiCopyWithImpl<$Res>
    implements $StratumIconEmojiCopyWith<$Res> {
  _$StratumIconEmojiCopyWithImpl(this._self, this._then);

  final StratumIconEmoji _self;
  final $Res Function(StratumIconEmoji) _then;

/// Create a copy of StratumIconContent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? emoji = null,}) {
  return _then(StratumIconEmoji(
null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StratumIconAvatar implements StratumIconContent {
  const StratumIconAvatar({required this.initials, this.color = StratumBadgeColor.blue}): assert(initials != '', 'StratumIconContent.avatar initials must not be empty.');
  

 final  String initials;
@JsonKey() final  StratumBadgeColor color;

/// Create a copy of StratumIconContent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumIconAvatarCopyWith<StratumIconAvatar> get copyWith => _$StratumIconAvatarCopyWithImpl<StratumIconAvatar>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumIconAvatar&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.color, color) || other.color == color));
}


@override
int get hashCode {
    return Object.hash(runtimeType,initials,color);
}

@override
String toString() {
    return 'StratumIconContent.avatar(initials: $initials, color: $color)';
}


}

/// @nodoc
abstract mixin class $StratumIconAvatarCopyWith<$Res> implements $StratumIconContentCopyWith<$Res> {
  factory $StratumIconAvatarCopyWith(StratumIconAvatar value, $Res Function(StratumIconAvatar) _then) = _$StratumIconAvatarCopyWithImpl;
@useResult
$Res call({
 String initials, StratumBadgeColor color
});




}
/// @nodoc
class _$StratumIconAvatarCopyWithImpl<$Res>
    implements $StratumIconAvatarCopyWith<$Res> {
  _$StratumIconAvatarCopyWithImpl(this._self, this._then);

  final StratumIconAvatar _self;
  final $Res Function(StratumIconAvatar) _then;

/// Create a copy of StratumIconContent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? initials = null,Object? color = null,}) {
  return _then(StratumIconAvatar(
initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as StratumBadgeColor,
  ));
}


}

// dart format on
