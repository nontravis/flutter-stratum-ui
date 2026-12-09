// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_social_brand.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumSocialBrand {

/// The provider's name, shown untranslated.
 String get name;/// The mark layers of the filled style; pass a list you never mutate.
 List<StratumBrandMarkLayer> get filledMark;/// The mark layers of the outline style; pass a list you never mutate.
 List<StratumBrandMarkLayer> get outlineMark;/// The mark layers of the shaded style; pass a list you never mutate.
 List<StratumBrandMarkLayer> get shadedMark;/// The fill of the filled style; null takes the theme's filled button
/// fill.
 Color? get filledBackground;/// The label color of the filled style; null takes the theme's filled
/// button label color.
 Color? get filledForeground;/// The theme tier the filled style lays over its fill while hovered or
/// pressed; a record that leaves both filled colors null ignores it.
 StratumBrandHoverTone get filledHoverTone;
/// Create a copy of StratumSocialBrand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumSocialBrandCopyWith<StratumSocialBrand> get copyWith => _$StratumSocialBrandCopyWithImpl<StratumSocialBrand>(this as StratumSocialBrand, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumSocialBrand;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumSocialBrand&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.filledMark, _this.filledMark)&&const DeepCollectionEquality().equals(other.outlineMark, _this.outlineMark)&&const DeepCollectionEquality().equals(other.shadedMark, _this.shadedMark)&&(identical(other.filledBackground, _this.filledBackground) || other.filledBackground == _this.filledBackground)&&(identical(other.filledForeground, _this.filledForeground) || other.filledForeground == _this.filledForeground)&&(identical(other.filledHoverTone, _this.filledHoverTone) || other.filledHoverTone == _this.filledHoverTone));
}


@override
int get hashCode {
  final _this = this as StratumSocialBrand;
  return Object.hash(runtimeType,_this.name,const DeepCollectionEquality().hash(_this.filledMark),const DeepCollectionEquality().hash(_this.outlineMark),const DeepCollectionEquality().hash(_this.shadedMark),_this.filledBackground,_this.filledForeground,_this.filledHoverTone);
}

@override
String toString() {
  final _this = this as StratumSocialBrand;
  return 'StratumSocialBrand(name: ${_this.name}, filledMark: ${_this.filledMark}, outlineMark: ${_this.outlineMark}, shadedMark: ${_this.shadedMark}, filledBackground: ${_this.filledBackground}, filledForeground: ${_this.filledForeground}, filledHoverTone: ${_this.filledHoverTone})';
}


}

/// @nodoc
abstract mixin class $StratumSocialBrandCopyWith<$Res>  {
  factory $StratumSocialBrandCopyWith(StratumSocialBrand value, $Res Function(StratumSocialBrand) _then) = _$StratumSocialBrandCopyWithImpl;
@useResult
$Res call({
 String name, List<StratumBrandMarkLayer> filledMark, List<StratumBrandMarkLayer> outlineMark, List<StratumBrandMarkLayer> shadedMark, Color? filledBackground, Color? filledForeground, StratumBrandHoverTone filledHoverTone
});




}
/// @nodoc
class _$StratumSocialBrandCopyWithImpl<$Res>
    implements $StratumSocialBrandCopyWith<$Res> {
  _$StratumSocialBrandCopyWithImpl(this._self, this._then);

  final StratumSocialBrand _self;
  final $Res Function(StratumSocialBrand) _then;

/// Create a copy of StratumSocialBrand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? filledMark = null,Object? outlineMark = null,Object? shadedMark = null,Object? filledBackground = freezed,Object? filledForeground = freezed,Object? filledHoverTone = null,}) {
  return _then(StratumSocialBrand(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,filledMark: null == filledMark ? _self.filledMark : filledMark // ignore: cast_nullable_to_non_nullable
as List<StratumBrandMarkLayer>,outlineMark: null == outlineMark ? _self.outlineMark : outlineMark // ignore: cast_nullable_to_non_nullable
as List<StratumBrandMarkLayer>,shadedMark: null == shadedMark ? _self.shadedMark : shadedMark // ignore: cast_nullable_to_non_nullable
as List<StratumBrandMarkLayer>,filledBackground: freezed == filledBackground ? _self.filledBackground : filledBackground // ignore: cast_nullable_to_non_nullable
as Color?,filledForeground: freezed == filledForeground ? _self.filledForeground : filledForeground // ignore: cast_nullable_to_non_nullable
as Color?,filledHoverTone: null == filledHoverTone ? _self.filledHoverTone : filledHoverTone // ignore: cast_nullable_to_non_nullable
as StratumBrandHoverTone,
  ));
}

}



/// @nodoc


class _StratumSocialBrand extends StratumSocialBrand {
  const _StratumSocialBrand({required this.name, required  List<StratumBrandMarkLayer> filledMark, required  List<StratumBrandMarkLayer> outlineMark, required  List<StratumBrandMarkLayer> shadedMark, this.filledBackground, this.filledForeground, this.filledHoverTone = StratumBrandHoverTone.plain}): assert(name != "", 'StratumSocialBrand.name must not be empty'),_filledMark = filledMark,_outlineMark = outlineMark,_shadedMark = shadedMark,super._();
  

/// The provider's name, shown untranslated.
@override final  String name;
/// The mark layers of the filled style; pass a list you never mutate.
 final  List<StratumBrandMarkLayer> _filledMark;
/// The mark layers of the filled style; pass a list you never mutate.
@override List<StratumBrandMarkLayer> get filledMark {
  if (_filledMark is EqualUnmodifiableListView) return _filledMark;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filledMark);
}

/// The mark layers of the outline style; pass a list you never mutate.
 final  List<StratumBrandMarkLayer> _outlineMark;
/// The mark layers of the outline style; pass a list you never mutate.
@override List<StratumBrandMarkLayer> get outlineMark {
  if (_outlineMark is EqualUnmodifiableListView) return _outlineMark;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outlineMark);
}

/// The mark layers of the shaded style; pass a list you never mutate.
 final  List<StratumBrandMarkLayer> _shadedMark;
/// The mark layers of the shaded style; pass a list you never mutate.
@override List<StratumBrandMarkLayer> get shadedMark {
  if (_shadedMark is EqualUnmodifiableListView) return _shadedMark;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shadedMark);
}

/// The fill of the filled style; null takes the theme's filled button
/// fill.
@override final  Color? filledBackground;
/// The label color of the filled style; null takes the theme's filled
/// button label color.
@override final  Color? filledForeground;
/// The theme tier the filled style lays over its fill while hovered or
/// pressed; a record that leaves both filled colors null ignores it.
@override@JsonKey() final  StratumBrandHoverTone filledHoverTone;

/// Create a copy of StratumSocialBrand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumSocialBrandCopyWith<_StratumSocialBrand> get copyWith => __$StratumSocialBrandCopyWithImpl<_StratumSocialBrand>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumSocialBrand&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.filledMark, _filledMark)&&const DeepCollectionEquality().equals(other.outlineMark, _outlineMark)&&const DeepCollectionEquality().equals(other.shadedMark, _shadedMark)&&(identical(other.filledBackground, filledBackground) || other.filledBackground == filledBackground)&&(identical(other.filledForeground, filledForeground) || other.filledForeground == filledForeground)&&(identical(other.filledHoverTone, filledHoverTone) || other.filledHoverTone == filledHoverTone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_filledMark),const DeepCollectionEquality().hash(_outlineMark),const DeepCollectionEquality().hash(_shadedMark),filledBackground,filledForeground,filledHoverTone);
}

@override
String toString() {
    return 'StratumSocialBrand(name: $name, filledMark: $filledMark, outlineMark: $outlineMark, shadedMark: $shadedMark, filledBackground: $filledBackground, filledForeground: $filledForeground, filledHoverTone: $filledHoverTone)';
}


}

/// @nodoc
abstract mixin class _$StratumSocialBrandCopyWith<$Res> implements $StratumSocialBrandCopyWith<$Res> {
  factory _$StratumSocialBrandCopyWith(_StratumSocialBrand value, $Res Function(_StratumSocialBrand) _then) = __$StratumSocialBrandCopyWithImpl;
@override @useResult
$Res call({
 String name, List<StratumBrandMarkLayer> filledMark, List<StratumBrandMarkLayer> outlineMark, List<StratumBrandMarkLayer> shadedMark, Color? filledBackground, Color? filledForeground, StratumBrandHoverTone filledHoverTone
});




}
/// @nodoc
class __$StratumSocialBrandCopyWithImpl<$Res>
    implements _$StratumSocialBrandCopyWith<$Res> {
  __$StratumSocialBrandCopyWithImpl(this._self, this._then);

  final _StratumSocialBrand _self;
  final $Res Function(_StratumSocialBrand) _then;

/// Create a copy of StratumSocialBrand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? filledMark = null,Object? outlineMark = null,Object? shadedMark = null,Object? filledBackground = freezed,Object? filledForeground = freezed,Object? filledHoverTone = null,}) {
  return _then(_StratumSocialBrand(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,filledMark: null == filledMark ? _self._filledMark : filledMark // ignore: cast_nullable_to_non_nullable
as List<StratumBrandMarkLayer>,outlineMark: null == outlineMark ? _self._outlineMark : outlineMark // ignore: cast_nullable_to_non_nullable
as List<StratumBrandMarkLayer>,shadedMark: null == shadedMark ? _self._shadedMark : shadedMark // ignore: cast_nullable_to_non_nullable
as List<StratumBrandMarkLayer>,filledBackground: freezed == filledBackground ? _self.filledBackground : filledBackground // ignore: cast_nullable_to_non_nullable
as Color?,filledForeground: freezed == filledForeground ? _self.filledForeground : filledForeground // ignore: cast_nullable_to_non_nullable
as Color?,filledHoverTone: null == filledHoverTone ? _self.filledHoverTone : filledHoverTone // ignore: cast_nullable_to_non_nullable
as StratumBrandHoverTone,
  ));
}


}

// dart format on
