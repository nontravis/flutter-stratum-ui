// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_sparkline_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumSparklineMetrics {


/// Create a copy of StratumSparklineMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumSparklineMetricsCopyWith<StratumSparklineMetrics> get copyWith => _$StratumSparklineMetricsCopyWithImpl<StratumSparklineMetrics>(this as StratumSparklineMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumSparklineMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumSparklineMetrics&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height));
}


@override
int get hashCode {
  final _this = this as StratumSparklineMetrics;
  return Object.hash(runtimeType,_this.width,_this.height);
}

@override
String toString() {
  final _this = this as StratumSparklineMetrics;
  return 'StratumSparklineMetrics(width: ${_this.width}, height: ${_this.height})';
}


}

/// @nodoc
abstract mixin class $StratumSparklineMetricsCopyWith<$Res>  {
  factory $StratumSparklineMetricsCopyWith(StratumSparklineMetrics value, $Res Function(StratumSparklineMetrics) _then) = _$StratumSparklineMetricsCopyWithImpl;
@useResult
$Res call({
 double width, double height
});




}
/// @nodoc
class _$StratumSparklineMetricsCopyWithImpl<$Res>
    implements $StratumSparklineMetricsCopyWith<$Res> {
  _$StratumSparklineMetricsCopyWithImpl(this._self, this._then);

  final StratumSparklineMetrics _self;
  final $Res Function(StratumSparklineMetrics) _then;

/// Create a copy of StratumSparklineMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = null,Object? height = null,}) {
  return _then(StratumSparklineMetrics(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



// dart format on
