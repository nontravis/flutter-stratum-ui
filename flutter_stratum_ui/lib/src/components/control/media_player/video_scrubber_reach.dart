import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:meta/meta.dart';

/// Gives the scrubber of a bar the platform's minimum target above and below
/// its rail, over the picture too, where the target that a track grows by
/// itself gives way to whatever else is hit. A button of the bar keeps its own
/// target.
///
/// It takes the box of the whole bar, which holds that target, and finds the
/// scrubber by the [VideoScrubberMark] around it.
///
/// Internal: no barrel exports this file.
@internal
class VideoScrubberReach extends SingleChildRenderObjectWidget {
  const new({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScrubberReach();
}

/// Marks the [child] scrubber for the [VideoScrubberReach] above it, and tells
/// it whether the clip has a length to seek in.
///
/// Internal: no barrel exports this file.
@internal
class VideoScrubberMark extends StatelessWidget {
  const new({super.key, required this.controller, required this.child});

  // MARK: - Properties

  final MediaPlaybackController controller;
  final Widget child;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => MediaValuePart<bool>(
    controller: controller,
    select: (value) => (value.duration ?? Duration.zero) > Duration.zero,
    builder: (context, hasLength) => _Mark(takes: hasLength, child: child),
  );
}

class _Mark extends SingleChildRenderObjectWidget {
  const new({required this.takes, super.child});

  final bool takes;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMark(takes: takes);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderMark renderObject,
  ) => renderObject.takes = takes;
}

class _RenderMark extends RenderProxyBox {
  new({required this.takes});

  bool takes;
}

class _RenderScrubberReach extends RenderProxyBox {
  /// Keeps a projected point inside its box, whose far edges do not hold it.
  static const double _edgeInset = 0.001;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final target = size.contains(position) ? _targetOf(position) : null;
    if (target == null) return super.hitTest(result, position: position);
    final box = _boxOf(target);
    final projected = Offset(
      position.dx.clamp(box.left, math.max(box.left, box.right - _edgeInset)),
      position.dy.clamp(box.top, math.max(box.top, box.bottom - _edgeInset)),
    );
    final shift = projected - position;
    return result.addWithRawTransform(
      transform: Matrix4.translationValues(shift.dx, shift.dy, 0),
      position: position,
      hitTest: (result, position) => super.hitTest(result, position: position),
    );
  }

  /// The surface that takes [position] from outside its box: a button whose
  /// grown target holds it, else the scrubber. Null leaves the hit as it is,
  /// as on a box itself.
  RenderTapTargetPadding? _targetOf(Offset position) {
    RenderTapTargetPadding? scrubber;
    final buttons = <RenderTapTargetPadding>[];
    void find(RenderObject node, _RenderMark? mark) {
      if (node is RenderTapTargetPadding) {
        if (!node.hasSize) return;
        if (mark == null) {
          buttons.add(node);
        } else if (mark.takes) {
          scrubber = node;
        }
        return;
      }
      final within = node is _RenderMark ? node : mark;
      node.visitChildren((child) => find(child, within));
    }

    visitChildren((child) => find(child, null));
    final track = scrubber;
    // A press on the rail stays the track's, under a button's grown target too.
    if (track == null || _boxOf(track).contains(position)) return null;
    RenderTapTargetPadding? nearest;
    for (final button in buttons) {
      if (!_rectOf(button, button.grownRect).contains(position)) continue;
      if (nearest == null ||
          _distance(button, position) < _distance(nearest, position)) {
        nearest = button;
      }
    }
    if (nearest != null) return nearest;
    return _rectOf(track, track.grownRect).contains(position) ? track : null;
  }

  Rect _boxOf(RenderBox box) => _rectOf(box, Offset.zero & box.size);

  /// How far [position] lies from the box, 0 inside it.
  double _distance(RenderBox box, Offset position) {
    final rect = _boxOf(box);
    final x = math.max(
      0.0,
      math.max(rect.left - position.dx, position.dx - rect.right),
    );
    final y = math.max(
      0.0,
      math.max(rect.top - position.dy, position.dy - rect.bottom),
    );
    return Offset(x, y).distance;
  }

  Rect _rectOf(RenderBox box, Rect rect) =>
      MatrixUtils.transformRect(box.getTransformTo(this), rect);
}
