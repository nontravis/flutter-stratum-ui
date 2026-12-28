import 'dart:math' show min;
import 'dart:ui' as ui show FlutterView, Image;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        PipelineOwner,
        RenderBox,
        RenderImage,
        RenderObjectWithChildMixin;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/animations/shared_element/drag_to_close.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Starts the flights of [SharedElement]s in the root overlay.
@internal
abstract final class SharedElementFlight {
  /// Flies [destination]'s child between the rects of [source] and
  /// [destination] in [overlay], on its own clock timed by [motion] and
  /// steered by [route]: 0 at [source], 1 at [destination].
  ///
  /// Both elements paint nothing until the flight ends, which it does when
  /// its clock rests or when either element unmounts. With [isFade] it draws
  /// no path: each element fades in place over the same length.
  ///
  /// - [isReverse]: the flight starts at [destination] and ends at [source].
  /// - [gesture]: while true, a finger drives [route], and the flight follows
  ///   its value frame by frame.
  static SharedElementFlightHandle start({
    required OverlayState overlay,
    required Animation<double> route,
    required AnimationStyle motion,
    required bool isReverse,
    required bool isFade,
    ValueListenable<bool>? gesture,
    required SharedElementState source,
    required SharedElementState destination,
  }) => SharedElementFlightHandle._(
    overlay: overlay,
    route: route,
    motion: motion,
    isReverse: isReverse,
    isFade: isFade,
    gesture: gesture,
    source: source,
    destination: destination,
  );
}

/// A running flight, which ends once and leaves no overlay entry behind.
@internal
class SharedElementFlightHandle {
  new _({
    required OverlayState overlay,
    required Animation<double> route,
    required AnimationStyle motion,
    required bool isReverse,
    required bool isFade,
    required ValueListenable<bool>? gesture,
    required SharedElementState source,
    required SharedElementState destination,
  }) : _overlay = overlay,
       _route = route,
       _gesture = gesture,
       _isReverse = isReverse,
       _isFade = isFade,
       _tag = source.tag,
       _view = source.view,
       _isScreen = destination.isScreen,
       _source = source,
       _destination = destination {
    final duration = durationOf(motion);
    _clock = AnimationController(
      vsync: overlay,
      duration: duration,
      reverseDuration: duration,
      value: isReverse ? 1 : 0,
    );
    _progress = _FlightProgress(_clock, curveOf(motion));
    _picture = isFade || _isScreen ? null : _clonePicture();
    _claim(source);
    _claim(destination);
    SharedElementRegistry.instance.beginFlight(_tag, _view);
    _clock.addStatusListener(_onStatus);
    route.addStatusListener(_onRouteStatus);
    gesture?.addListener(_onGesture);
    if (!isFade && !_isScreen) {
      _entry = OverlayEntry(builder: _build);
      overlay.insert(_entry!);
    }
    if (_isScreen) {
      route.addListener(_follow);
      _progress.isLinear = _isFollowing;
      _follow();
    } else if (_isFollowing) {
      _startFollowing();
    } else {
      _steer();
    }
    if (!isReverse) _endWithNoPlace();
  }

  final OverlayState _overlay;
  final Animation<double> _route;
  final ValueListenable<bool>? _gesture;
  late final AnimationController _clock;
  late final _FlightProgress _progress;

  /// The tag the registry holds in flight for this flight, and the view it
  /// flies in.
  final Object _tag;
  final ui.FlutterView? _view;
  OverlayEntry? _entry;
  final SharedElementState _source;
  final SharedElementState _destination;
  bool _isEnded = false;

  /// Whether the flight starts at the destination and ends at the source.
  final bool _isReverse;

  /// Whether the flight fades both elements in place and draws no path.
  final bool _isFade;

  /// Whether the destination is a container page: the flight follows its
  /// route's value, draws no overlay entry, and leaves the page to clip
  /// itself to [progress].
  final bool _isScreen;

  /// Whether the flight only fades.
  bool get isFade => _isFade;

  /// 0 at the source, 1 at the destination, on the flight's curve.
  Animation<double> get progress => _progress;

  /// The flight's own clock before its curve: the route's value in a screen
  /// flight.
  Animation<double> get clock => _clock;

  /// The curve of the flight's motion level.
  Curve get curve => _progress.curve;

  /// The element the flight starts from, or ends at on a reverse.
  SharedElementState get source => _source;

  /// The box of the overlay whose space the flight's rects use; null while
  /// the overlay is not laid out.
  RenderBox? get overlayBox {
    final box = _overlay.mounted ? _overlay.context.findRenderObject() : null;
    return box is RenderBox && box.hasSize ? box : null;
  }

  /// The copy of the picture the flight starts from, drawn in place of both
  /// elements' children; null flies the children.
  late final ui.Image? _picture;

  /// Whether the flight draws a copy of a decoded picture.
  bool get carriesPicture => _picture != null;

  /// The logical size of [_picture].
  Size? _pictureSize;

  SharedElementState get _begun => _isReverse ? _destination : _source;

  SharedElementState get _ending => _isReverse ? _source : _destination;

  /// Whether a finger drives the route, so the flight takes its value as it
  /// is.
  bool get _isFollowing => _gesture?.value ?? false;

  /// Removes the flight and paints both elements again; does nothing when
  /// already ended.
  void end() {
    if (_isEnded) return;
    _isEnded = true;
    SharedElementRegistry.instance.endFlight(_tag, _view);
    _clock.removeStatusListener(_onStatus);
    _route
      ..removeStatusListener(_onRouteStatus)
      ..removeListener(_follow);
    _gesture?.removeListener(_onGesture);
    _release(_source);
    _release(_destination);
    _entry
      ?..remove()
      ..dispose();
    _clock.dispose();
    _giveUpPicture();
  }

  /// Ends the flight before it moves when the page, which knows the room it
  /// has only once it was laid out, then leaves the destination no place.
  void _endWithNoPlace() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (!_isEnded && !_destination.hasPlace) end();
  });

  /// Runs the clock the way the route runs: forward from a push, back from a
  /// pop, from where the clock is.
  void _steer() {
    switch (_route.status) {
      case AnimationStatus.forward || AnimationStatus.completed:
        _clock.forward();
      case AnimationStatus.reverse || AnimationStatus.dismissed:
        _clock.reverse();
    }
  }

  void _onRouteStatus(AnimationStatus status) {
    if (_isScreen) {
      // The clock only mirrors the route, so the route's rest ends the flight.
      if (!_isFollowing && (status.isCompleted || status.isDismissed)) end();
      return;
    }
    if (_isFollowing) return;
    if (status == AnimationStatus.forward ||
        status == AnimationStatus.reverse) {
      _steer();
    }
  }

  void _onGesture() {
    if (_isEnded) return;
    if (_isFollowing) return _startFollowing();
    if (!_isScreen) _route.removeListener(_follow);
    _progress.release(switch (_route.status) {
      AnimationStatus.forward || AnimationStatus.completed => 1,
      AnimationStatus.reverse || AnimationStatus.dismissed => 0,
    });
    if (!_isScreen) _steer();
    if (_clock.isCompleted || _clock.isDismissed) end();
  }

  void _startFollowing() {
    _progress.isLinear = true;
    if (_isScreen) return _follow();
    _route.addListener(_follow);
    if (_isReverse) {
      _clock.reverse(from: _route.value);
    } else {
      _clock.forward(from: _route.value);
    }
    _follow();
  }

  void _follow() {
    if (!_isEnded) _clock.value = _route.value;
  }

  /// Copies the picture [_begun] shows when [_ending] shows one too, or will.
  ui.Image? _clonePicture() {
    if (_source.flyDestinationAlone || _destination.flyDestinationAlone) {
      return null;
    }
    final size = _begun.decodeSize;
    final ending = _ending;
    final isPicture =
        ending.decodeSize != null ||
        ending.pictureSize != null ||
        ending.isPictureComponent;
    if (size == null || !isPicture) return null;
    _pictureSize = size;
    return _begun.cloneDecode();
  }

  /// Hands the copy to the ending element when its own picture has not
  /// decoded yet, else disposes it once the frame that removes the view has
  /// painted.
  void _giveUpPicture() {
    final picture = _picture;
    final size = _pictureSize;
    if (picture == null || size == null) return;
    if (_ending.hold(picture, size)) return;
    SchedulerBinding.instance.addPostFrameCallback((_) => picture.dispose());
  }

  void _onStatus(AnimationStatus status) {
    if (_isScreen || _isFollowing) return;
    if (status.isCompleted || status.isDismissed) end();
  }

  Widget _build(BuildContext context) {
    final overlay = _overlay.context.findRenderObject();
    if (overlay is! RenderBox) return const SizedBox.shrink();
    return SharedElementFlightView(
      overlay: overlay,
      progress: _progress,
      source: _source,
      destination: _destination,
      picture: _picture,
      pictureSize: _pictureSize,
      isReverse: _isReverse,
    );
  }

  void _claim(SharedElementState element) {
    if (_isScreen) {
      return identical(element, _destination)
          ? element.join(this, fade: _isFade ? _progress : null)
          : _claimSource(element);
    }
    element.flight = this;
    if (!_isFade) {
      element.isHidden = true;
      return;
    }
    element
      ..isHidden = false
      ..flightFade = identical(element, _destination)
          ? _progress
          : ReverseAnimation(_progress);
  }

  /// Takes the source of a container page: it paints nothing while the page
  /// draws it, and stays as it is when the page only fades.
  void _claimSource(SharedElementState element) {
    element.flight = this;
    if (!_isFade) element.isHidden = true;
  }

  void _release(SharedElementState element) => element.release(this);
}

/// The flight's clock eased by [curve], or the clock itself while
/// [isLinear], so the flight stays under a finger. When the finger lets go,
/// the gap between the two values closes as the clock runs to its end, so the
/// flight never steps.
class _FlightProgress extends Animation<double>
    with AnimationWithParentMixin<double> {
  new(this.parent, this.curve);

  @override
  final Animation<double> parent;

  final Curve curve;

  /// Whether the flight takes the clock's value as it is.
  bool isLinear = false;

  double _gap = 0;
  double _from = 0;
  double _to = 0;

  /// Leaves the finger with the clock at its value, bound for [to].
  void release(double to) {
    isLinear = false;
    _from = parent.value;
    _to = to;
    _gap = _from - curve.transform(_from);
  }

  @override
  double get value {
    if (isLinear) return parent.value;
    final eased = curve.transform(parent.value);
    final span = (_from - _to).abs();
    if (_gap == 0 || span == 0) return eased;
    final left = ((parent.value - _to).abs() / span).clamp(0.0, 1.0);
    return eased + _gap * left;
  }
}

/// What the flight's overlay entry builds: a morphing clip at the rect
/// between the two elements at the route's progress, holding the picture
/// both sides share, the children of both sides faded one into the other, or
/// the destination's child alone.
@visibleForTesting
@internal
class SharedElementFlightView extends StatefulWidget {
  const new({
    super.key,
    required this.overlay,
    required this.progress,
    required this.source,
    required this.destination,
    this.picture,
    this.pictureSize,
    this.isReverse = false,
  });

  /// The box of the overlay the flight draws in, whose space the rects use.
  final RenderBox overlay;

  /// 0 at [source], 1 at [destination].
  final Animation<double> progress;

  final SharedElementState source;

  final SharedElementState destination;

  /// The decoded picture the flight starts from, which its handle owns; null
  /// draws the children instead.
  final ui.Image? picture;

  /// The logical size of [picture].
  final Size? pictureSize;

  /// Whether [progress] runs from [destination] back to [source].
  final bool isReverse;

  @override
  State<SharedElementFlightView> createState() =>
      _SharedElementFlightViewState();
}

class _SharedElementFlightViewState extends State<SharedElementFlightView>
    with SingleTickerProviderStateMixin {
  late final Widget? _destinationContent = widget.destination.flightChild;
  late final Widget? _sourceContent = widget.source.flightChild;

  /// The path of the last frame both elements could be measured in.
  SharedElementFlightPath? _path;

  /// Fades the real decode in over the shared picture once it lands.
  late final AnimationController _blend = AnimationController(vsync: this);
  late final Listenable _tick = Listenable.merge([widget.progress, _blend]);
  Curve _blendCurve = Curves.easeInOutSine;

  /// A copy of the real decode, once it landed during the flight; this
  /// state owns it.
  ui.Image? _landed;

  /// The logical size of the real decode, once known.
  Size? _realSize;

  /// The picture's rect when the real decode landed, in the clip's own unit
  /// space, eased from there to the real rect by the flight's end.
  Rect? _carry;
  double _carryAt = 0;
  double _carryEnd = 1;

  /// The element that ends the flight, whose decode may land late.
  SharedElementState get _ending =>
      widget.isReverse ? widget.source : widget.destination;

  SharedElementState get _begun =>
      widget.isReverse ? widget.destination : widget.source;

  @override
  void initState() {
    super.initState();
    if (widget.picture != null) _realSize = _ending.decodeSize;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation =
        StratumThemeApplication.maybeOf(context)?.animation ??
        StratumAnimation.packageDefault;
    _blend.duration = durationOf(animation.fast);
    _blendCurve = curveOf(animation.fast);
  }

  @override
  void dispose() {
    _blend.dispose();
    _landed?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _tick,
    child: _children(),
    builder: (context, child) {
      final path = _pathNow();
      if (path == null) return const SizedBox.shrink();
      final progress = widget.progress.value;
      final clip = path.clipAt(progress);
      return _FlightPlacement(
        rect: clip,
        overlay: widget.overlay,
        source: widget.source,
        destination: widget.destination,
        progress: widget.progress,
        child: ClipRRect(
          borderRadius: path.cornersAt(progress),
          child: widget.picture == null
              ? child
              : _picture(path, progress, clip),
        ),
      );
    },
  );

  /// The children a flight with no shared picture draws: both faded one into
  /// the other, or the destination alone when it is flagged or has no
  /// source child.
  Widget? _children() {
    if (widget.picture != null) return null;
    final destination = _destinationContent;
    if (destination == null) return null;
    final flown = ExcludeSemantics(child: ExcludeFocus(child: destination));
    final source = _sourceContent;
    if (widget.source.flyDestinationAlone ||
        widget.destination.flyDestinationAlone ||
        source == null) {
      return flown;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: ReverseAnimation(widget.progress),
          child: ExcludeSemantics(child: ExcludeFocus(child: source)),
        ),
        FadeTransition(opacity: widget.progress, child: flown),
      ],
    );
  }

  /// The shared picture re-cropped into [clip]'s frame, the real decode
  /// fading in over it once it landed.
  Widget _picture(SharedElementFlightPath path, double progress, Rect clip) {
    final shown = _pictureRect(path, progress);
    final landed = _landed;
    return OverflowBox(
      alignment: Alignment.topLeft,
      minWidth: shown.width,
      maxWidth: shown.width,
      minHeight: shown.height,
      maxHeight: shown.height,
      child: Transform.translate(
        offset: shown.topLeft - clip.topLeft,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RawImage(
              image: widget.picture,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
            if (landed != null)
              Opacity(
                opacity: _blendCurve.transform(_blend.value),
                child: RawImage(
                  image: landed,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                ),
              ),
          ],
        ),
      ),
    );
  }

  SharedElementFlightPath? _pathNow() {
    final from = widget.source.rectIn(widget.overlay);
    final to = widget.destination.rectIn(widget.overlay);
    if (from == null || to == null) return _path;
    _landIfReady(from, to);
    return _path = _between(from, to);
  }

  SharedElementFlightPath _between(Rect from, Rect to) {
    final startSize = widget.pictureSize;
    final endingSize = _ending.pictureSize ?? _realSize ?? startSize;
    final begunSize = _begun.pictureSize ?? startSize;
    return SharedElementFlightPath.between(
      opener: from,
      openerFit: widget.source.fit,
      openerAlignment: widget.source.alignment,
      openerCorners: widget.source.borderRadius,
      viewer: to,
      viewerFit: widget.destination.fit,
      viewerAlignment: widget.destination.alignment,
      viewerCorners: widget.destination.borderRadius,
      pictureSize: widget.isReverse ? begunSize : endingSize,
      openerPictureSize: widget.isReverse ? endingSize : begunSize,
    );
  }

  /// Takes the real decode once the picture component under the ending
  /// element reports it, aiming the picture at its real rect from the rect it
  /// draws now. A failed load leaves the copy flying.
  void _landIfReady(Rect from, Rect to) {
    if (widget.picture == null || _landed != null || _realSize != null) {
      return;
    }
    final size = _ending.landedSize;
    if (size == null) return;
    final copy = _ending.cloneDecode();
    if (copy == null) return;
    final progress = widget.progress.value;
    if (_ending.pictureSize == null) {
      final before = _between(from, to);
      _carry = _inUnits(
        _pictureRect(before, progress),
        before.clipAt(progress),
      );
      _carryAt = progress;
      _carryEnd = _flightEnd();
    }
    _realSize = size;
    _landed = copy;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.reducesMotion) {
        _blend.value = 1;
      } else {
        _blend.forward();
      }
    });
  }

  /// The progress value the flight runs toward now.
  double _flightEnd() => switch (widget.progress.status) {
    AnimationStatus.forward || AnimationStatus.completed => 1.0,
    AnimationStatus.reverse || AnimationStatus.dismissed => 0.0,
  };

  /// The picture's rect at [progress]: on [path], or, once a decode of no
  /// known size landed, eased from the rect it had then to the real rect at
  /// the flight's end, both measured against the moving clip. A flight that
  /// turns round carries the picture on from where it is toward the other
  /// end.
  Rect _pictureRect(SharedElementFlightPath path, double progress) {
    if (_carry == null) return path.pictureAt(progress);
    final end = _flightEnd();
    if (end != _carryEnd) {
      final here = _carried(path, progress, _carryEnd);
      _carry = _inUnits(here, path.clipAt(progress)) ?? _carry;
      _carryAt = progress;
      _carryEnd = end;
    }
    return _carried(path, progress, end);
  }

  Rect _carried(SharedElementFlightPath path, double progress, double end) {
    final carry = _carry;
    final target = _inUnits(path.pictureAt(end), path.clipAt(end));
    if (carry == null || target == null) return path.pictureAt(progress);
    final span = end - _carryAt;
    final eased = span == 0 ? 1.0 : ((progress - _carryAt) / span).clamp(0, 1);
    return _inClip(
      Rect.lerp(carry, target, eased.toDouble())!,
      path.clipAt(progress),
    );
  }

  /// [rect] as fractions of [clip]'s box; null for an empty clip.
  Rect? _inUnits(Rect rect, Rect clip) => clip.isEmpty
      ? null
      : Rect.fromLTRB(
          (rect.left - clip.left) / clip.width,
          (rect.top - clip.top) / clip.height,
          (rect.right - clip.left) / clip.width,
          (rect.bottom - clip.top) / clip.height,
        );

  Rect _inClip(Rect units, Rect clip) => Rect.fromLTRB(
    clip.left + units.left * clip.width,
    clip.top + units.top * clip.height,
    clip.left + units.right * clip.width,
    clip.top + units.bottom * clip.height,
  );
}

/// Lays [child] out at [rect] and paints it at the live rect between
/// [source] and [destination] in [overlay]'s space.
///
/// [rect] is read at build, so it can trail a frame behind a moving element;
/// the paint corrects the position and the scale to the live rect.
class _FlightPlacement extends SingleChildRenderObjectWidget {
  const new({
    required this.rect,
    required this.overlay,
    required this.source,
    required this.destination,
    required this.progress,
    super.child,
  });

  final Rect rect;
  final RenderBox overlay;
  final SharedElementState source;
  final SharedElementState destination;
  final Animation<double> progress;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFlightPlacement(rect, overlay, source, destination, progress);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFlightPlacement renderObject,
  ) {
    renderObject
      ..rect = rect
      ..overlay = overlay
      ..source = source
      ..destination = destination
      ..progress = progress;
  }
}

class _RenderFlightPlacement extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  new(this._rect, this.overlay, this.source, this.destination, this._progress);

  Rect _rect;
  RenderBox overlay;
  SharedElementState source;
  SharedElementState destination;
  Animation<double> _progress;

  set rect(Rect value) {
    if (value == _rect) return;
    _rect = value;
    markNeedsLayout();
  }

  set progress(Animation<double> value) {
    if (value == _progress) return;
    if (attached) {
      _progress.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _progress = value;
    markNeedsPaint();
  }

  /// From the child's laid-out box to the live rect, read at paint; null
  /// when the child has no area.
  Matrix4? get _transform {
    if (_rect.isEmpty) return null;
    final from = source.rectIn(overlay);
    final to = destination.rectIn(overlay);
    final live = from == null || to == null
        ? _rect
        : Rect.lerp(from, to, _progress.value)!;
    final origin = MatrixUtils.transformPoint(
      getTransformTo(overlay),
      Offset.zero,
    );
    final shift = live.topLeft - origin;
    return Matrix4.translationValues(shift.dx, shift.dy, 0)..scaleByDouble(
      live.width / _rect.width,
      live.height / _rect.height,
      1,
      1,
    );
  }

  @override
  bool get sizedByParent => true;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _progress.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    child?.layout(BoxConstraints.tight(_rect.size));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    final transform = _transform;
    if (child == null || transform == null) return;
    context.pushTransform(
      needsCompositing,
      offset,
      transform,
      (context, offset) => context.paintChild(child, offset),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final shift = _transform;
    if (shift == null) {
      transform.setZero();
    } else {
      transform.multiply(shift);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;
}

/// The share of an open, by the route's clock, in which a container page
/// fades in over the source's content.
const double _pageFadeWindow = 0.25;

/// What a container page builds: [child] clipped to the rect that grows from
/// the source to the page, with the source's own content drawn under it while
/// the page fades in. With no [flight] the page draws whole, faded by
/// [opacity].
///
/// The page stays where the route put it, so a flight never builds it twice.
@visibleForTesting
@internal
class SharedElementScreenView extends StatefulWidget {
  const new({
    super.key,
    required this.destination,
    required this.flight,
    required this.opacity,
    required this.child,
  });

  /// The element standing for the page.
  final SharedElementState destination;

  /// The flight that grows the clip; null draws the page whole.
  final SharedElementFlightHandle? flight;

  /// The page's opacity when no [flight] grows it.
  final Animation<double> opacity;

  final Widget child;

  /// Whether a flight grows the clip now.
  bool get isGrowing => flight != null;

  @override
  State<SharedElementScreenView> createState() =>
      _SharedElementScreenViewState();
}

class _SharedElementScreenViewState extends State<SharedElementScreenView> {
  /// The flight whose source content and fade window this state holds.
  SharedElementFlightHandle? _owner;
  Widget? _sourceContent;
  Animation<double>? _window;

  /// The last clip both rects could be measured for.
  _Growth? _last;

  /// What a drag holds of the page, which a close flight tethers to itself.
  DragToClosePose? _pose;

  @override
  void initState() {
    super.initState();
    _pose = DragToCloseScope.poseOf(context);
    _takeFlight();
  }

  @override
  void didUpdateWidget(SharedElementScreenView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _takeFlight();
  }

  @override
  void dispose() {
    _pose?.tether = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final flight = widget.flight;
    return ListenableBuilder(
      listenable: flight?.progress ?? kAlwaysCompleteAnimation,
      child: widget.child,
      builder: (context, page) {
        final growth = flight == null ? null : _growthOf(flight);
        return ClipRRect(
          clipper: _GrowthClipper(growth?.clip),
          clipBehavior: growth == null ? Clip.none : Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              _sourceLayer(flight, growth),
              FadeTransition(
                opacity: flight == null ? widget.opacity : _window!,
                alwaysIncludeSemantics: true,
                child: page,
              ),
            ],
          ),
        );
      },
    );
  }

  void _takeFlight() {
    final flight = widget.flight;
    if (identical(flight, _owner)) return;
    _owner = flight;
    _pose?.tether = flight?.progress;
    _last = null;
    _sourceContent = flight?.source.flightChild;
    _window = flight?.clock.drive(
      CurveTween(curve: Interval(0, _pageFadeWindow, curve: flight.curve)),
    );
  }

  /// The source's content at its own size, anchored to the clip's corner,
  /// while the page still fades in over it.
  Widget _sourceLayer(SharedElementFlightHandle? flight, _Growth? growth) {
    final content = _sourceContent;
    if (flight == null ||
        growth == null ||
        content == null ||
        flight.clock.value >= _pageFadeWindow) {
      return const SizedBox.shrink();
    }
    return Positioned(
      left: growth.clip.left,
      top: growth.clip.top,
      width: growth.sourceSize.width,
      height: growth.sourceSize.height,
      child: IgnorePointer(
        child: ExcludeSemantics(child: ExcludeFocus(child: content)),
      ),
    );
  }

  /// The page's rect in [overlay], where a drag left it: a close flight starts
  /// from there.
  Rect? _pageRect(RenderBox overlay) {
    final rect = widget.destination.rectIn(overlay);
    final pose = _pose;
    return rect == null || pose == null ? rect : pose.apply(rect);
  }

  /// The clip at the flight's progress in this view's own space, between the
  /// source's rect and the page's; the last one when either is not measurable.
  _Growth? _growthOf(SharedElementFlightHandle flight) {
    final overlay = flight.overlayBox;
    final box = widget.destination.renderBox;
    final from = overlay == null ? null : flight.source.rectIn(overlay);
    final to = overlay == null ? null : _pageRect(overlay);
    if (overlay == null || box == null || from == null || to == null) {
      return _last;
    }
    final path = SharedElementFlightPath.between(
      opener: from,
      openerFit: BoxFit.cover,
      openerAlignment: Alignment.center,
      openerCorners: flight.source.borderRadius,
      viewer: to,
      viewerFit: BoxFit.cover,
      viewerCorners: widget.destination.borderRadius,
      pictureSize: null,
    );
    final progress = flight.progress.value;
    final local = MatrixUtils.transformRect(
      overlay.getTransformTo(box),
      path.clipAt(progress),
    );
    return _last = _Growth(path.cornersAt(progress).toRRect(local), from.size);
  }
}

/// The clip of a container page at one frame, and the size of the source
/// whose content it still shows.
class _Growth {
  const new(this.clip, this.sourceSize);

  final RRect clip;
  final Size sourceSize;
}

/// Clips to [clip], or to the whole box when it is null.
class _GrowthClipper extends CustomClipper<RRect> {
  const new(this.clip);

  final RRect? clip;

  @override
  RRect getClip(Size size) =>
      clip ?? RRect.fromRectXY(Offset.zero & size, 0, 0);

  @override
  bool shouldReclip(_GrowthClipper oldClipper) => oldClipper.clip != clip;
}

/// The clip, picture, and corners of a flight, in the overlay's space.
@internal
@immutable
class SharedElementFlightPath {
  const new({
    required this.openerClip,
    required this.openerPicture,
    required this.openerCorners,
    required this.viewerClip,
    required this.viewerPicture,
    required this.viewerCorners,
  });

  /// Places the picture in [opener] by [openerFit] and in [viewer] by
  /// [viewerFit]; with no [pictureSize] the picture fills each rect.
  ///
  /// - [openerPictureSize]: the opener's own image in logical px; null sizes
  ///   it by [pictureSize].
  factory between({
    required Rect opener,
    required BoxFit openerFit,
    required Alignment openerAlignment,
    required BorderRadius openerCorners,
    required Rect viewer,
    required BoxFit viewerFit,
    Alignment viewerAlignment = Alignment.center,
    required BorderRadius viewerCorners,
    required Size? pictureSize,
    Size? openerPictureSize,
  }) {
    if (pictureSize == null) {
      return SharedElementFlightPath(
        openerClip: opener,
        openerPicture: opener,
        openerCorners: _fitted(openerCorners, opener),
        viewerClip: viewer,
        viewerPicture: viewer,
        viewerCorners: _fitted(viewerCorners, viewer),
      );
    }
    return SharedElementFlightPath(
      openerClip: opener,
      openerPicture: place(
        openerPictureSize ?? pictureSize,
        opener,
        openerFit,
        openerAlignment,
      ),
      openerCorners: _fitted(openerCorners, opener),
      viewerClip: viewer,
      viewerPicture: place(pictureSize, viewer, viewerFit, viewerAlignment),
      viewerCorners: _fitted(viewerCorners, viewer),
    );
  }

  /// The opener's visible rect, which clips the picture at the start.
  final Rect openerClip;

  /// The whole picture's rect as the opener draws it, crop included.
  final Rect openerPicture;

  /// The opener's corner radius.
  final BorderRadius openerCorners;

  /// The viewer's visible rect, which clips the picture at the end.
  final Rect viewerClip;

  /// The whole picture's rect as the viewer draws it, crop included.
  final Rect viewerPicture;

  /// The viewer's corner radius.
  final BorderRadius viewerCorners;

  /// The clip at [progress].
  Rect clipAt(double progress) => Rect.lerp(openerClip, viewerClip, progress)!;

  /// The whole picture at [progress].
  Rect pictureAt(double progress) =>
      Rect.lerp(openerPicture, viewerPicture, progress)!;

  /// The clip's corner radius at [progress].
  BorderRadius cornersAt(double progress) =>
      BorderRadius.lerp(openerCorners, viewerCorners, progress)!;

  /// [corners] with each radius held to half of [clip]'s shortest side, as
  /// the clip draws them, so a lerp starts from what shows.
  static BorderRadius _fitted(BorderRadius corners, Rect clip) {
    final limit = clip.shortestSide / 2;
    Radius held(Radius radius) =>
        Radius.elliptical(min(radius.x, limit), min(radius.y, limit));
    return BorderRadius.only(
      topLeft: held(corners.topLeft),
      topRight: held(corners.topRight),
      bottomLeft: held(corners.bottomLeft),
      bottomRight: held(corners.bottomRight),
    );
  }

  /// The whole picture of [size] drawn in [box] by [fit], the part a crop
  /// hides included; an empty box or picture places it as the box.
  static Rect place(Size size, Rect box, BoxFit fit, Alignment alignment) {
    if (box.isEmpty || size.isEmpty) return box;
    final fitted = applyBoxFit(fit, size, box.size);
    final scale = fitted.destination.width / fitted.source.width;
    return alignment.inscribe(size * scale, box);
  }
}

/// How many times [pictureIn] has walked a render subtree.
@visibleForTesting
int pictureInWalks = 0;

/// The last-painted decoded picture under [root] laid out at [size], so a
/// preview stacked under it, or a smaller image inside, loses; the subtree
/// of [skip] is not searched.
@internal
RenderImage? pictureIn(RenderObject root, Size size, {RenderObject? skip}) {
  pictureInWalks++;
  RenderImage? found;
  void visit(RenderObject node) {
    if (identical(node, skip)) return;
    if (node is RenderImage &&
        node.image != null &&
        node.hasSize &&
        node.size == size) {
      found = node;
    }
    node.visitChildren(visit);
  }

  visit(root);
  return found;
}

@internal
Rect boxRectIn(RenderBox box, RenderBox ancestor) => MatrixUtils.transformRect(
  box.getTransformTo(ancestor),
  Offset.zero & box.size,
);
