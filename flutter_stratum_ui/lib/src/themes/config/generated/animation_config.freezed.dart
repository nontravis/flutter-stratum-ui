// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../animation_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumAnimationConfig {

/// Level name to forward duration: the levels of `animation.duration`
/// other than `default` and `transition`.
 Map<String, Duration> get durations;/// `animation.duration.default`, a key of [durations].
 String get defaultLevel;/// `animation.duration.transition`, a key of [durations]: the level a
/// page transition takes when its caller sets no duration.
 String get transitionLevel;/// `animation.reverseDuration` as a ratio: 0.64 for `64%`.
 double get reverseRatio;/// `animation.curve`: `standard`, `enter`, `exit`, and the chat roles
/// `chat`, `emphasizedOut`, `overshoot`, and `change`.
 Map<String, StratumCurve> get curves;/// `animation.spring`: `swipeSnap`, `swipeFill`, and `pageSnap`. A config
/// built by hand that sets none holds the package default's three springs.
 Map<String, StratumSpringConfig> get springs;/// `animation.transition`: window size name to page transition type
/// name, one for each of `watch`, `mobile`, `tablet`, `desktop`, and
/// `big-desktop`. A config built by hand that sets none names
/// `platform` for all five, as the package default does.
 Map<String, String> get transitions;/// `animation.presence`: a name of `ShowTransition`.
 String get presence;/// `animation.swap`: a name of `SwapTransition`.
 String get swap;
/// Create a copy of StratumAnimationConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumAnimationConfigCopyWith<StratumAnimationConfig> get copyWith => _$StratumAnimationConfigCopyWithImpl<StratumAnimationConfig>(this as StratumAnimationConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumAnimationConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumAnimationConfig&&const DeepCollectionEquality().equals(other.durations, _this.durations)&&(identical(other.defaultLevel, _this.defaultLevel) || other.defaultLevel == _this.defaultLevel)&&(identical(other.transitionLevel, _this.transitionLevel) || other.transitionLevel == _this.transitionLevel)&&(identical(other.reverseRatio, _this.reverseRatio) || other.reverseRatio == _this.reverseRatio)&&const DeepCollectionEquality().equals(other.curves, _this.curves)&&const DeepCollectionEquality().equals(other.springs, _this.springs)&&const DeepCollectionEquality().equals(other.transitions, _this.transitions)&&(identical(other.presence, _this.presence) || other.presence == _this.presence)&&(identical(other.swap, _this.swap) || other.swap == _this.swap));
}


@override
int get hashCode {
  final _this = this as StratumAnimationConfig;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.durations),_this.defaultLevel,_this.transitionLevel,_this.reverseRatio,const DeepCollectionEquality().hash(_this.curves),const DeepCollectionEquality().hash(_this.springs),const DeepCollectionEquality().hash(_this.transitions),_this.presence,_this.swap);
}

@override
String toString() {
  final _this = this as StratumAnimationConfig;
  return 'StratumAnimationConfig(durations: ${_this.durations}, defaultLevel: ${_this.defaultLevel}, transitionLevel: ${_this.transitionLevel}, reverseRatio: ${_this.reverseRatio}, curves: ${_this.curves}, springs: ${_this.springs}, transitions: ${_this.transitions}, presence: ${_this.presence}, swap: ${_this.swap})';
}


}

/// @nodoc
abstract mixin class $StratumAnimationConfigCopyWith<$Res>  {
  factory $StratumAnimationConfigCopyWith(StratumAnimationConfig value, $Res Function(StratumAnimationConfig) _then) = _$StratumAnimationConfigCopyWithImpl;
@useResult
$Res call({
 Map<String, Duration> durations, String defaultLevel, String transitionLevel, double reverseRatio, Map<String, StratumCurve> curves, Map<String, StratumSpringConfig> springs, Map<String, String> transitions, String presence, String swap
});




}
/// @nodoc
class _$StratumAnimationConfigCopyWithImpl<$Res>
    implements $StratumAnimationConfigCopyWith<$Res> {
  _$StratumAnimationConfigCopyWithImpl(this._self, this._then);

  final StratumAnimationConfig _self;
  final $Res Function(StratumAnimationConfig) _then;

/// Create a copy of StratumAnimationConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? durations = null,Object? defaultLevel = null,Object? transitionLevel = null,Object? reverseRatio = null,Object? curves = null,Object? springs = null,Object? transitions = null,Object? presence = null,Object? swap = null,}) {
  return _then(StratumAnimationConfig(
durations: null == durations ? _self.durations : durations // ignore: cast_nullable_to_non_nullable
as Map<String, Duration>,defaultLevel: null == defaultLevel ? _self.defaultLevel : defaultLevel // ignore: cast_nullable_to_non_nullable
as String,transitionLevel: null == transitionLevel ? _self.transitionLevel : transitionLevel // ignore: cast_nullable_to_non_nullable
as String,reverseRatio: null == reverseRatio ? _self.reverseRatio : reverseRatio // ignore: cast_nullable_to_non_nullable
as double,curves: null == curves ? _self.curves : curves // ignore: cast_nullable_to_non_nullable
as Map<String, StratumCurve>,springs: null == springs ? _self.springs : springs // ignore: cast_nullable_to_non_nullable
as Map<String, StratumSpringConfig>,transitions: null == transitions ? _self.transitions : transitions // ignore: cast_nullable_to_non_nullable
as Map<String, String>,presence: null == presence ? _self.presence : presence // ignore: cast_nullable_to_non_nullable
as String,swap: null == swap ? _self.swap : swap // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _StratumAnimationConfig implements StratumAnimationConfig {
  const _StratumAnimationConfig({required  Map<String, Duration> durations, required this.defaultLevel, this.transitionLevel = 'verySlow', required this.reverseRatio, required  Map<String, StratumCurve> curves,  Map<String, StratumSpringConfig> springs = const <String, StratumSpringConfig>{'swipeSnap' : StratumSpringConfig(stiffness: 1500, dampingRatio: 1, mass: 1), 'swipeFill' : StratumSpringConfig(stiffness: 400, dampingRatio: 0.5, mass: 1), 'pageSnap' : StratumSpringConfig(stiffness: 900, dampingRatio: 1, mass: 1)},  Map<String, String> transitions = const <String, String>{'watch' : 'platform', 'mobile' : 'platform', 'tablet' : 'platform', 'desktop' : 'platform', 'big-desktop' : 'platform'}, this.presence = 'sizeAndFade', this.swap = 'crossFade'}): _durations = durations,_curves = curves,_springs = springs,_transitions = transitions;
  

/// Level name to forward duration: the levels of `animation.duration`
/// other than `default` and `transition`.
 final  Map<String, Duration> _durations;
/// Level name to forward duration: the levels of `animation.duration`
/// other than `default` and `transition`.
@override Map<String, Duration> get durations {
  if (_durations is EqualUnmodifiableMapView) return _durations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_durations);
}

/// `animation.duration.default`, a key of [durations].
@override final  String defaultLevel;
/// `animation.duration.transition`, a key of [durations]: the level a
/// page transition takes when its caller sets no duration.
@override@JsonKey() final  String transitionLevel;
/// `animation.reverseDuration` as a ratio: 0.64 for `64%`.
@override final  double reverseRatio;
/// `animation.curve`: `standard`, `enter`, `exit`, and the chat roles
/// `chat`, `emphasizedOut`, `overshoot`, and `change`.
 final  Map<String, StratumCurve> _curves;
/// `animation.curve`: `standard`, `enter`, `exit`, and the chat roles
/// `chat`, `emphasizedOut`, `overshoot`, and `change`.
@override Map<String, StratumCurve> get curves {
  if (_curves is EqualUnmodifiableMapView) return _curves;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_curves);
}

/// `animation.spring`: `swipeSnap`, `swipeFill`, and `pageSnap`. A config
/// built by hand that sets none holds the package default's three springs.
 final  Map<String, StratumSpringConfig> _springs;
/// `animation.spring`: `swipeSnap`, `swipeFill`, and `pageSnap`. A config
/// built by hand that sets none holds the package default's three springs.
@override@JsonKey() Map<String, StratumSpringConfig> get springs {
  if (_springs is EqualUnmodifiableMapView) return _springs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_springs);
}

/// `animation.transition`: window size name to page transition type
/// name, one for each of `watch`, `mobile`, `tablet`, `desktop`, and
/// `big-desktop`. A config built by hand that sets none names
/// `platform` for all five, as the package default does.
 final  Map<String, String> _transitions;
/// `animation.transition`: window size name to page transition type
/// name, one for each of `watch`, `mobile`, `tablet`, `desktop`, and
/// `big-desktop`. A config built by hand that sets none names
/// `platform` for all five, as the package default does.
@override@JsonKey() Map<String, String> get transitions {
  if (_transitions is EqualUnmodifiableMapView) return _transitions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_transitions);
}

/// `animation.presence`: a name of `ShowTransition`.
@override@JsonKey() final  String presence;
/// `animation.swap`: a name of `SwapTransition`.
@override@JsonKey() final  String swap;

/// Create a copy of StratumAnimationConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumAnimationConfigCopyWith<_StratumAnimationConfig> get copyWith => __$StratumAnimationConfigCopyWithImpl<_StratumAnimationConfig>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumAnimationConfig&&const DeepCollectionEquality().equals(other.durations, _durations)&&(identical(other.defaultLevel, defaultLevel) || other.defaultLevel == defaultLevel)&&(identical(other.transitionLevel, transitionLevel) || other.transitionLevel == transitionLevel)&&(identical(other.reverseRatio, reverseRatio) || other.reverseRatio == reverseRatio)&&const DeepCollectionEquality().equals(other.curves, _curves)&&const DeepCollectionEquality().equals(other.springs, _springs)&&const DeepCollectionEquality().equals(other.transitions, _transitions)&&(identical(other.presence, presence) || other.presence == presence)&&(identical(other.swap, swap) || other.swap == swap));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_durations),defaultLevel,transitionLevel,reverseRatio,const DeepCollectionEquality().hash(_curves),const DeepCollectionEquality().hash(_springs),const DeepCollectionEquality().hash(_transitions),presence,swap);
}

@override
String toString() {
    return 'StratumAnimationConfig(durations: $durations, defaultLevel: $defaultLevel, transitionLevel: $transitionLevel, reverseRatio: $reverseRatio, curves: $curves, springs: $springs, transitions: $transitions, presence: $presence, swap: $swap)';
}


}

/// @nodoc
abstract mixin class _$StratumAnimationConfigCopyWith<$Res> implements $StratumAnimationConfigCopyWith<$Res> {
  factory _$StratumAnimationConfigCopyWith(_StratumAnimationConfig value, $Res Function(_StratumAnimationConfig) _then) = __$StratumAnimationConfigCopyWithImpl;
@override @useResult
$Res call({
 Map<String, Duration> durations, String defaultLevel, String transitionLevel, double reverseRatio, Map<String, StratumCurve> curves, Map<String, StratumSpringConfig> springs, Map<String, String> transitions, String presence, String swap
});




}
/// @nodoc
class __$StratumAnimationConfigCopyWithImpl<$Res>
    implements _$StratumAnimationConfigCopyWith<$Res> {
  __$StratumAnimationConfigCopyWithImpl(this._self, this._then);

  final _StratumAnimationConfig _self;
  final $Res Function(_StratumAnimationConfig) _then;

/// Create a copy of StratumAnimationConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? durations = null,Object? defaultLevel = null,Object? transitionLevel = null,Object? reverseRatio = null,Object? curves = null,Object? springs = null,Object? transitions = null,Object? presence = null,Object? swap = null,}) {
  return _then(_StratumAnimationConfig(
durations: null == durations ? _self._durations : durations // ignore: cast_nullable_to_non_nullable
as Map<String, Duration>,defaultLevel: null == defaultLevel ? _self.defaultLevel : defaultLevel // ignore: cast_nullable_to_non_nullable
as String,transitionLevel: null == transitionLevel ? _self.transitionLevel : transitionLevel // ignore: cast_nullable_to_non_nullable
as String,reverseRatio: null == reverseRatio ? _self.reverseRatio : reverseRatio // ignore: cast_nullable_to_non_nullable
as double,curves: null == curves ? _self._curves : curves // ignore: cast_nullable_to_non_nullable
as Map<String, StratumCurve>,springs: null == springs ? _self._springs : springs // ignore: cast_nullable_to_non_nullable
as Map<String, StratumSpringConfig>,transitions: null == transitions ? _self._transitions : transitions // ignore: cast_nullable_to_non_nullable
as Map<String, String>,presence: null == presence ? _self.presence : presence // ignore: cast_nullable_to_non_nullable
as String,swap: null == swap ? _self.swap : swap // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$StratumSpringConfig {


/// Create a copy of StratumSpringConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumSpringConfigCopyWith<StratumSpringConfig> get copyWith => _$StratumSpringConfigCopyWithImpl<StratumSpringConfig>(this as StratumSpringConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumSpringConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumSpringConfig&&(identical(other.stiffness, _this.stiffness) || other.stiffness == _this.stiffness)&&(identical(other.dampingRatio, _this.dampingRatio) || other.dampingRatio == _this.dampingRatio)&&(identical(other.mass, _this.mass) || other.mass == _this.mass));
}


@override
int get hashCode {
  final _this = this as StratumSpringConfig;
  return Object.hash(runtimeType,_this.stiffness,_this.dampingRatio,_this.mass);
}

@override
String toString() {
  final _this = this as StratumSpringConfig;
  return 'StratumSpringConfig(stiffness: ${_this.stiffness}, dampingRatio: ${_this.dampingRatio}, mass: ${_this.mass})';
}


}

/// @nodoc
abstract mixin class $StratumSpringConfigCopyWith<$Res>  {
  factory $StratumSpringConfigCopyWith(StratumSpringConfig value, $Res Function(StratumSpringConfig) _then) = _$StratumSpringConfigCopyWithImpl;
@useResult
$Res call({
 double stiffness, double dampingRatio, double mass
});




}
/// @nodoc
class _$StratumSpringConfigCopyWithImpl<$Res>
    implements $StratumSpringConfigCopyWith<$Res> {
  _$StratumSpringConfigCopyWithImpl(this._self, this._then);

  final StratumSpringConfig _self;
  final $Res Function(StratumSpringConfig) _then;

/// Create a copy of StratumSpringConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stiffness = null,Object? dampingRatio = null,Object? mass = null,}) {
  return _then(StratumSpringConfig(
stiffness: null == stiffness ? _self.stiffness : stiffness // ignore: cast_nullable_to_non_nullable
as double,dampingRatio: null == dampingRatio ? _self.dampingRatio : dampingRatio // ignore: cast_nullable_to_non_nullable
as double,mass: null == mass ? _self.mass : mass // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc
mixin _$StratumNamedCurve {


/// Create a copy of StratumNamedCurve
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumNamedCurveCopyWith<StratumNamedCurve> get copyWith => _$StratumNamedCurveCopyWithImpl<StratumNamedCurve>(this as StratumNamedCurve, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumNamedCurve;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumNamedCurve&&(identical(other.name, _this.name) || other.name == _this.name));
}


@override
int get hashCode {
  final _this = this as StratumNamedCurve;
  return Object.hash(runtimeType,_this.name);
}



}

/// @nodoc
abstract mixin class $StratumNamedCurveCopyWith<$Res>  {
  factory $StratumNamedCurveCopyWith(StratumNamedCurve value, $Res Function(StratumNamedCurve) _then) = _$StratumNamedCurveCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$StratumNamedCurveCopyWithImpl<$Res>
    implements $StratumNamedCurveCopyWith<$Res> {
  _$StratumNamedCurveCopyWithImpl(this._self, this._then);

  final StratumNamedCurve _self;
  final $Res Function(StratumNamedCurve) _then;

/// Create a copy of StratumNamedCurve
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,}) {
  return _then(StratumNamedCurve(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc
mixin _$StratumCubicCurve {


/// Create a copy of StratumCubicCurve
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumCubicCurveCopyWith<StratumCubicCurve> get copyWith => _$StratumCubicCurveCopyWithImpl<StratumCubicCurve>(this as StratumCubicCurve, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumCubicCurve;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumCubicCurve&&(identical(other.a, _this.a) || other.a == _this.a)&&(identical(other.b, _this.b) || other.b == _this.b)&&(identical(other.c, _this.c) || other.c == _this.c)&&(identical(other.d, _this.d) || other.d == _this.d));
}


@override
int get hashCode {
  final _this = this as StratumCubicCurve;
  return Object.hash(runtimeType,_this.a,_this.b,_this.c,_this.d);
}



}

/// @nodoc
abstract mixin class $StratumCubicCurveCopyWith<$Res>  {
  factory $StratumCubicCurveCopyWith(StratumCubicCurve value, $Res Function(StratumCubicCurve) _then) = _$StratumCubicCurveCopyWithImpl;
@useResult
$Res call({
 double a, double b, double c, double d
});




}
/// @nodoc
class _$StratumCubicCurveCopyWithImpl<$Res>
    implements $StratumCubicCurveCopyWith<$Res> {
  _$StratumCubicCurveCopyWithImpl(this._self, this._then);

  final StratumCubicCurve _self;
  final $Res Function(StratumCubicCurve) _then;

/// Create a copy of StratumCubicCurve
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? a = null,Object? b = null,Object? c = null,Object? d = null,}) {
  return _then(StratumCubicCurve(
null == a ? _self.a : a // ignore: cast_nullable_to_non_nullable
as double,null == b ? _self.b : b // ignore: cast_nullable_to_non_nullable
as double,null == c ? _self.c : c // ignore: cast_nullable_to_non_nullable
as double,null == d ? _self.d : d // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



// dart format on
