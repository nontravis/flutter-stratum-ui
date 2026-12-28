import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:material_ui/material_ui.dart';

/// How many sigmas past an edge a blur still reads.
const double _reachInSigmas = 3;

/// The places of the copies around the center one, in its own widths and
/// heights.
const List<Offset> _neighbors = [
  Offset(-1, -1),
  Offset(0, -1),
  Offset(1, -1),
  Offset(-1, 0),
  Offset(1, 0),
  Offset(-1, 1),
  Offset(0, 1),
  Offset(1, 1),
];

/// [child], blurred by [filter] while [enabled] and solid to its edges.
///
/// Turning the blur on and off keeps the state of [child].
class EdgeMirroredBlur extends StatelessWidget {
  const new({
    super.key,
    required this.filter,
    required this.child,
    this.enabled = true,
  });

  final ImageBlurFilter filter;

  /// Whether the blur shows.
  final bool enabled;

  /// What draws nine times while [enabled], so it must hold no global key.
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    clipBehavior: enabled ? Clip.hardEdge : Clip.none,
    child: ImageFiltered(
      enabled: enabled,
      imageFilter: filter.blur,
      child: ClipRect(
        clipper: _ReachClipper(
          Size(filter.sigmaX, filter.sigmaY) * _reachInSigmas,
        ),
        clipBehavior: enabled ? Clip.hardEdge : Clip.none,
        child: StackLayout(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            // Mirrored copies give the blur real pixels past each edge.
            for (final place in _neighbors)
              if (enabled) _mirrored(place) else const SizedBox.shrink(),
            // Last, so a walk for the drawn picture ends on the copy that
            // stays.
            child,
          ],
        ),
      ),
    ),
  );

  Widget _mirrored(Offset place) => Positioned.fill(
    child: FractionalTranslation(
      translation: place,
      child: Transform.flip(
        flipX: place.dx != 0,
        flipY: place.dy != 0,
        child: child,
      ),
    ),
  );
}

/// Clips to the box grown by [reach] on each side.
class _ReachClipper extends CustomClipper<Rect> {
  const new(this.reach);

  final Size reach;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -reach.width,
    -reach.height,
    size.width + reach.width,
    size.height + reach.height,
  );

  @override
  bool shouldReclip(_ReachClipper oldClipper) => oldClipper.reach != reach;
}
