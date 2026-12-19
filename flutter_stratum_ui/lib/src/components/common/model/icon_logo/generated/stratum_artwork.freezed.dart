// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_artwork.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumArtwork {


/// Create a copy of StratumArtwork
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumArtworkCopyWith<StratumArtwork> get copyWith => _$StratumArtworkCopyWithImpl<StratumArtwork>(this as StratumArtwork, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumArtwork;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumArtwork&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.thaiName, _this.thaiName) || other.thaiName == _this.thaiName)&&(identical(other.englishName, _this.englishName) || other.englishName == _this.englishName)&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as StratumArtwork;
  return Object.hash(runtimeType,_this.name,_this.code,_this.thaiName,_this.englishName,_this.data);
}



}

/// @nodoc
abstract mixin class $StratumArtworkCopyWith<$Res>  {
  factory $StratumArtworkCopyWith(StratumArtwork value, $Res Function(StratumArtwork) _then) = _$StratumArtworkCopyWithImpl;
@useResult
$Res call({
 String name, String thaiName, String englishName, String data, String? code
});




}
/// @nodoc
class _$StratumArtworkCopyWithImpl<$Res>
    implements $StratumArtworkCopyWith<$Res> {
  _$StratumArtworkCopyWithImpl(this._self, this._then);

  final StratumArtwork _self;
  final $Res Function(StratumArtwork) _then;

/// Create a copy of StratumArtwork
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? thaiName = null,Object? englishName = null,Object? data = null,Object? code = freezed,}) {
  return _then(StratumArtwork(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,thaiName: null == thaiName ? _self.thaiName : thaiName // ignore: cast_nullable_to_non_nullable
as String,englishName: null == englishName ? _self.englishName : englishName // ignore: cast_nullable_to_non_nullable
as String,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



// dart format on
