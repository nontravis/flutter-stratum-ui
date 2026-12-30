// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../chart_pins.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChartPins {


/// Create a copy of ChartPins
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChartPinsCopyWith<ChartPins> get copyWith => _$ChartPinsCopyWithImpl<ChartPins>(this as ChartPins, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChartPins;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChartPins&&const DeepCollectionEquality().equals(other.pins, _this.pins)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.minY, _this.minY) || other.minY == _this.minY)&&(identical(other.maxY, _this.maxY) || other.maxY == _this.maxY));
}


@override
int get hashCode {
  final _this = this as ChartPins;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.pins),const DeepCollectionEquality().hash(_this.lines),_this.minY,_this.maxY);
}

@override
String toString() {
  final _this = this as ChartPins;
  return 'ChartPins(pins: ${_this.pins}, lines: ${_this.lines}, minY: ${_this.minY}, maxY: ${_this.maxY})';
}


}

/// @nodoc
abstract mixin class $ChartPinsCopyWith<$Res>  {
  factory $ChartPinsCopyWith(ChartPins value, $Res Function(ChartPins) _then) = _$ChartPinsCopyWithImpl;
@useResult
$Res call({
 List<ChartPin> pins, List<List<Offset>> lines, double minY, double maxY
});




}
/// @nodoc
class _$ChartPinsCopyWithImpl<$Res>
    implements $ChartPinsCopyWith<$Res> {
  _$ChartPinsCopyWithImpl(this._self, this._then);

  final ChartPins _self;
  final $Res Function(ChartPins) _then;

/// Create a copy of ChartPins
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pins = null,Object? lines = null,Object? minY = null,Object? maxY = null,}) {
  return _then(ChartPins(
pins: null == pins ? _self.pins : pins // ignore: cast_nullable_to_non_nullable
as List<ChartPin>,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<List<Offset>>,minY: null == minY ? _self.minY : minY // ignore: cast_nullable_to_non_nullable
as double,maxY: null == maxY ? _self.maxY : maxY // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



// dart format on
