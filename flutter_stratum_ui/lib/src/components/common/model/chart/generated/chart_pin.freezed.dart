// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../chart_pin.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChartPin {


/// Create a copy of ChartPin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChartPinCopyWith<ChartPin> get copyWith => _$ChartPinCopyWithImpl<ChartPin>(this as ChartPin, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChartPin;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChartPin&&(identical(other.line, _this.line) || other.line == _this.line)&&(identical(other.point, _this.point) || other.point == _this.point)&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as ChartPin;
  return Object.hash(runtimeType,_this.line,_this.point,_this.label);
}

@override
String toString() {
  final _this = this as ChartPin;
  return 'ChartPin(line: ${_this.line}, point: ${_this.point}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $ChartPinCopyWith<$Res>  {
  factory $ChartPinCopyWith(ChartPin value, $Res Function(ChartPin) _then) = _$ChartPinCopyWithImpl;
@useResult
$Res call({
 int line, int point, StratumChartPointLabel label
});


$StratumChartPointLabelCopyWith<$Res> get label;

}
/// @nodoc
class _$ChartPinCopyWithImpl<$Res>
    implements $ChartPinCopyWith<$Res> {
  _$ChartPinCopyWithImpl(this._self, this._then);

  final ChartPin _self;
  final $Res Function(ChartPin) _then;

/// Create a copy of ChartPin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? line = null,Object? point = null,Object? label = null,}) {
  return _then(ChartPin(
line: null == line ? _self.line : line // ignore: cast_nullable_to_non_nullable
as int,point: null == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as StratumChartPointLabel,
  ));
}
/// Create a copy of ChartPin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumChartPointLabelCopyWith<$Res> get label {
  
  return $StratumChartPointLabelCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}
}



// dart format on
