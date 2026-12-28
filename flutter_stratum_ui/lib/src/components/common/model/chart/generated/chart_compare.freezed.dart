// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../chart_compare.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChartCompare {


/// Create a copy of ChartCompare
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChartCompareCopyWith<ChartCompare> get copyWith => _$ChartCompareCopyWithImpl<ChartCompare>(this as ChartCompare, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChartCompare;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChartCompare&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.minY, _this.minY) || other.minY == _this.minY)&&(identical(other.maxY, _this.maxY) || other.maxY == _this.maxY)&&(identical(other.percent, _this.percent) || other.percent == _this.percent)&&const DeepCollectionEquality().equals(other.lines, _this.lines));
}


@override
int get hashCode {
  final _this = this as ChartCompare;
  return Object.hash(runtimeType,_this.position,_this.value,_this.start,_this.minY,_this.maxY,_this.percent,const DeepCollectionEquality().hash(_this.lines));
}

@override
String toString() {
  final _this = this as ChartCompare;
  return 'ChartCompare(position: ${_this.position}, value: ${_this.value}, start: ${_this.start}, minY: ${_this.minY}, maxY: ${_this.maxY}, percent: ${_this.percent}, lines: ${_this.lines})';
}


}

/// @nodoc
abstract mixin class $ChartCompareCopyWith<$Res>  {
  factory $ChartCompareCopyWith(ChartCompare value, $Res Function(ChartCompare) _then) = _$ChartCompareCopyWithImpl;
@useResult
$Res call({
 double position, double value, double start, double minY, double maxY, double percent, List<List<Offset>> lines
});




}
/// @nodoc
class _$ChartCompareCopyWithImpl<$Res>
    implements $ChartCompareCopyWith<$Res> {
  _$ChartCompareCopyWithImpl(this._self, this._then);

  final ChartCompare _self;
  final $Res Function(ChartCompare) _then;

/// Create a copy of ChartCompare
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? position = null,Object? value = null,Object? start = null,Object? minY = null,Object? maxY = null,Object? percent = null,Object? lines = null,}) {
  return _then(ChartCompare(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as double,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as double,minY: null == minY ? _self.minY : minY // ignore: cast_nullable_to_non_nullable
as double,maxY: null == maxY ? _self.maxY : maxY // ignore: cast_nullable_to_non_nullable
as double,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as double,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<List<Offset>>,
  ));
}

}



// dart format on
