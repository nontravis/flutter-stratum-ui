// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chart_place.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChartPlace {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartPlace);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumChartPlace()';
}


}

/// @nodoc
class $StratumChartPlaceCopyWith<$Res>  {
$StratumChartPlaceCopyWith(StratumChartPlace _, $Res Function(StratumChartPlace) __);
}



/// @nodoc


class StratumChartDatePlace implements StratumChartPlace {
  const StratumChartDatePlace(this.date);
  

 final  DateTime date;

/// Create a copy of StratumChartPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartDatePlaceCopyWith<StratumChartDatePlace> get copyWith => _$StratumChartDatePlaceCopyWithImpl<StratumChartDatePlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartDatePlace&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date);
}

@override
String toString() {
    return 'StratumChartPlace.date(date: $date)';
}


}

/// @nodoc
abstract mixin class $StratumChartDatePlaceCopyWith<$Res> implements $StratumChartPlaceCopyWith<$Res> {
  factory $StratumChartDatePlaceCopyWith(StratumChartDatePlace value, $Res Function(StratumChartDatePlace) _then) = _$StratumChartDatePlaceCopyWithImpl;
@useResult
$Res call({
 DateTime date
});




}
/// @nodoc
class _$StratumChartDatePlaceCopyWithImpl<$Res>
    implements $StratumChartDatePlaceCopyWith<$Res> {
  _$StratumChartDatePlaceCopyWithImpl(this._self, this._then);

  final StratumChartDatePlace _self;
  final $Res Function(StratumChartDatePlace) _then;

/// Create a copy of StratumChartPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? date = null,}) {
  return _then(StratumChartDatePlace(
null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class StratumChartBarPlace implements StratumChartPlace {
  const StratumChartBarPlace(this.index);
  

 final  int index;

/// Create a copy of StratumChartPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartBarPlaceCopyWith<StratumChartBarPlace> get copyWith => _$StratumChartBarPlaceCopyWithImpl<StratumChartBarPlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartBarPlace&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,index);
}

@override
String toString() {
    return 'StratumChartPlace.bar(index: $index)';
}


}

/// @nodoc
abstract mixin class $StratumChartBarPlaceCopyWith<$Res> implements $StratumChartPlaceCopyWith<$Res> {
  factory $StratumChartBarPlaceCopyWith(StratumChartBarPlace value, $Res Function(StratumChartBarPlace) _then) = _$StratumChartBarPlaceCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class _$StratumChartBarPlaceCopyWithImpl<$Res>
    implements $StratumChartBarPlaceCopyWith<$Res> {
  _$StratumChartBarPlaceCopyWithImpl(this._self, this._then);

  final StratumChartBarPlace _self;
  final $Res Function(StratumChartBarPlace) _then;

/// Create a copy of StratumChartPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(StratumChartBarPlace(
null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class StratumChartSlicePlace implements StratumChartPlace {
  const StratumChartSlicePlace(this.index, {this.part, this.subpart}): assert(part != null || subpart == null, 'StratumChartPlace.slice needs a part for its subpart.');
  

 final  int index;
 final  int? part;
 final  int? subpart;

/// Create a copy of StratumChartPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartSlicePlaceCopyWith<StratumChartSlicePlace> get copyWith => _$StratumChartSlicePlaceCopyWithImpl<StratumChartSlicePlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartSlicePlace&&(identical(other.index, index) || other.index == index)&&(identical(other.part, part) || other.part == part)&&(identical(other.subpart, subpart) || other.subpart == subpart));
}


@override
int get hashCode {
    return Object.hash(runtimeType,index,part,subpart);
}

@override
String toString() {
    return 'StratumChartPlace.slice(index: $index, part: $part, subpart: $subpart)';
}


}

/// @nodoc
abstract mixin class $StratumChartSlicePlaceCopyWith<$Res> implements $StratumChartPlaceCopyWith<$Res> {
  factory $StratumChartSlicePlaceCopyWith(StratumChartSlicePlace value, $Res Function(StratumChartSlicePlace) _then) = _$StratumChartSlicePlaceCopyWithImpl;
@useResult
$Res call({
 int index, int? part, int? subpart
});




}
/// @nodoc
class _$StratumChartSlicePlaceCopyWithImpl<$Res>
    implements $StratumChartSlicePlaceCopyWith<$Res> {
  _$StratumChartSlicePlaceCopyWithImpl(this._self, this._then);

  final StratumChartSlicePlace _self;
  final $Res Function(StratumChartSlicePlace) _then;

/// Create a copy of StratumChartPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,Object? part = freezed,Object? subpart = freezed,}) {
  return _then(StratumChartSlicePlace(
null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,part: freezed == part ? _self.part : part // ignore: cast_nullable_to_non_nullable
as int?,subpart: freezed == subpart ? _self.subpart : subpart // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class StratumChartSeriesPlace implements StratumChartPlace {
  const StratumChartSeriesPlace(this.index);
  

 final  int index;

/// Create a copy of StratumChartPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartSeriesPlaceCopyWith<StratumChartSeriesPlace> get copyWith => _$StratumChartSeriesPlaceCopyWithImpl<StratumChartSeriesPlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartSeriesPlace&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,index);
}

@override
String toString() {
    return 'StratumChartPlace.series(index: $index)';
}


}

/// @nodoc
abstract mixin class $StratumChartSeriesPlaceCopyWith<$Res> implements $StratumChartPlaceCopyWith<$Res> {
  factory $StratumChartSeriesPlaceCopyWith(StratumChartSeriesPlace value, $Res Function(StratumChartSeriesPlace) _then) = _$StratumChartSeriesPlaceCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class _$StratumChartSeriesPlaceCopyWithImpl<$Res>
    implements $StratumChartSeriesPlaceCopyWith<$Res> {
  _$StratumChartSeriesPlaceCopyWithImpl(this._self, this._then);

  final StratumChartSeriesPlace _self;
  final $Res Function(StratumChartSeriesPlace) _then;

/// Create a copy of StratumChartPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(StratumChartSeriesPlace(
null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
