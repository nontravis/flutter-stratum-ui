import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The width of every thumbnail but the current one, over its height.
const double stripThumbnailAspect = 3 / 4;

/// The room between two thumbnails.
const double stripThumbnailGap = 2;

/// The least width of a thumbnail's tap target on any platform, as the rest
/// of the viewer's controls hold.
const double stripMinTarget = 44;

/// The room on each side of the current thumbnail, beside its gap.
const double stripCurrentRoom = 8;

/// The least the current thumbnail grows to, in times the width of the
/// others, and the width it takes before its picture loads.
const double stripMinGrowth = 1.25;

/// The most the current thumbnail grows to, in times the width of the others,
/// so a wider picture crops.
const double stripMaxGrowth = 2;

/// The least aspect, width over height, the current thumbnail widens to.
const double stripMinAspect = stripMinGrowth * stripThumbnailAspect;

/// The aspect past which a wider picture crops.
const double stripMaxAspect = stripMaxGrowth * stripThumbnailAspect;

/// The box a thumbnail's picture decodes for at a thumbnail [height]: the
/// widest a thumbnail grows, whatever its width now.
Size stripPictureBox(double height) =>
    Size(height * stripThumbnailAspect * stripMaxGrowth, height);

/// Where each thumbnail lies for a fractional position, from the aspect of
/// each picture.
///
/// A thumbnail's width follows its distance from the position alone, and
/// only the two thumbnails around the position differ from the others, so
/// every offset, index, and total here is a closed form of the position: no
/// layout feeds back into it and no work grows with the item count. The
/// thumbnails shift to either side of the position's middle, so a scroll
/// offset of one slot per item always centers it, whatever the widths.
class MediaViewerStripGeometry {
  const new({
    required this.count,
    required this.aspectOf,
    required this.height,
    required this.minCell,
    this.spread = 1,
  });

  final int count;
  final double Function(int index) aspectOf;

  /// The height of every thumbnail.
  final double height;

  /// The least width a thumbnail's place takes, so its tap target holds the
  /// platform's minimum.
  final double minCell;

  /// From 0 to 1, how far the current thumbnail widens and takes its room;
  /// 0 draws every thumbnail at one width.
  final double spread;

  /// The width of every thumbnail but the current one.
  double get thumbnailWidth => height * stripThumbnailAspect;

  /// The place of every thumbnail but the current one, and so the scroll
  /// offset between two neighbors.
  double get slot => math.max(thumbnailWidth + stripThumbnailGap, minCell);

  double get _maxWidening =>
      thumbnailWidth * (stripMaxGrowth - 1) + 2 * stripCurrentRoom;

  double _closeness(int index, double position) =>
      spread * (1 - math.min(1, (position - index).abs()));

  /// The width of the picture at [index], by how near the position is.
  double widthAt(int index, double position) => lerpDouble(
    thumbnailWidth,
    height * clampDouble(aspectOf(index), stripMinAspect, stripMaxAspect),
    _closeness(index, position),
  )!;

  /// The place of the thumbnail at [index], with its picture centered in it.
  double extentAt(int index, double position) =>
      widthAt(index, position) +
      (slot - thumbnailWidth) +
      2 * stripCurrentRoom * _closeness(index, position);

  /// Whether every thumbnail shows in a strip [viewport] wide at any
  /// position, so the strip has nothing further to scroll to.
  bool fits(double viewport) => count * slot + _maxWidening <= viewport;

  /// The room before the first thumbnail, so it can reach the middle.
  double leadingRoomAt(double viewport) =>
      math.max(0, viewport / 2 - slot / 2 - _maxWidening / 2);

  /// The room after the last thumbnail, so it can reach the middle.
  double trailingRoomAt(double viewport) =>
      math.max(0, viewport / 2 - slot / 2);

  /// The length of all the thumbnails together.
  double totalAt(double position) {
    final first = position.floor();
    return count * slot +
        _widening(first, position) +
        _widening(first + 1, position) +
        _shiftAt(position);
  }

  /// Where the thumbnail at [index] starts, along the thumbnails.
  double layoutOffsetOf(int index, double position) =>
      _packedOffsetOf(index, position) + _shiftAt(position);

  /// The index of the thumbnail that holds [offset], along the thumbnails.
  int indexAt(double offset, double position) {
    if (count == 0) return 0;
    final reach = _maxWidening + _maxWidening / 2;
    var index = ((offset - reach) / slot).floor().clamp(0, count - 1);
    while (index + 1 < count && layoutOffsetOf(index + 1, position) <= offset) {
      index++;
    }
    return index;
  }

  /// The scroll offset that centers [position] in a strip [viewport] wide,
  /// held between its ends.
  double offsetAt(double position, double viewport) {
    final room = leadingRoomAt(viewport);
    final place = clampDouble(position, 0, math.max(0, count - 1).toDouble());
    return clampDouble(
      room + _middleAt(place) - viewport / 2,
      0,
      math.max(0, totalAt(place) + room + trailingRoomAt(viewport) - viewport),
    );
  }

  /// The position at the middle of a strip [viewport] wide scrolled to
  /// [offset]; the inverse of [offsetAt] inside the ends.
  double positionAt(double offset, double viewport) {
    final room = leadingRoomAt(viewport);
    final place =
        (offset + viewport / 2 - room - _maxWidening / 2 - slot / 2) / slot;
    return clampDouble(place, 0, math.max(0, count - 1).toDouble());
  }

  /// The place along the thumbnails, with the leading room left out, that
  /// [position] centers on: one slot per item, whatever the widths.
  double _middleAt(double position) =>
      position * slot + slot / 2 + _maxWidening / 2;

  /// How far the thumbnails shift so [position] lies at [_middleAt].
  double _shiftAt(double position) => _middleAt(position) - _centerAt(position);

  /// The middle of the thumbnail at [position], between those of the two
  /// thumbnails it lies between, before the thumbnails shift.
  double _centerAt(double position) {
    final first = position.floor().clamp(0, count - 1);
    final next = math.min(first + 1, count - 1);
    return lerpDouble(
      _centerOf(first, position),
      _centerOf(next, position),
      clampDouble(position - first, 0, 1),
    )!;
  }

  double _centerOf(int index, double position) =>
      _packedOffsetOf(index, position) + extentAt(index, position) / 2;

  /// Where the thumbnail at [index] starts when the thumbnails pack from the
  /// start.
  double _packedOffsetOf(int index, double position) {
    final first = position.floor();
    return index * slot +
        (first < index ? _widening(first, position) : 0) +
        (first + 1 < index ? _widening(first + 1, position) : 0);
  }

  double _widening(int index, double position) =>
      index >= 0 && index < count ? extentAt(index, position) - slot : 0;
}

/// A sliver of thumbnails placed by [geometry] at [position], with no scan
/// of the items before the one asked for.
class MediaViewerStripSliver extends SliverMultiBoxAdaptorWidget {
  const new({
    super.key,
    required super.delegate,
    required this.geometry,
    required this.position,
  });

  final MediaViewerStripGeometry geometry;
  final double position;

  @override
  SliverMultiBoxAdaptorElement createElement() =>
      SliverMultiBoxAdaptorElement(this);

  @override
  RenderMediaViewerStripSliver createRenderObject(BuildContext context) =>
      RenderMediaViewerStripSliver(
        childManager: context as SliverMultiBoxAdaptorElement,
        geometry: geometry,
        position: position,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMediaViewerStripSliver renderObject,
  ) {
    renderObject
      ..stripGeometry = geometry
      ..position = position;
  }
}

/// The render object of [MediaViewerStripSliver].
class RenderMediaViewerStripSliver extends RenderSliverFixedExtentBoxAdaptor {
  new({
    required super.childManager,
    required MediaViewerStripGeometry geometry,
    required double position,
  }) : _geometry = geometry,
       _position = position;

  MediaViewerStripGeometry _geometry;
  double _position;

  set stripGeometry(MediaViewerStripGeometry value) {
    _geometry = value;
    markNeedsLayout();
  }

  set position(double value) {
    if (value == _position) return;
    _position = value;
    markNeedsLayout();
  }

  @override
  double? get itemExtent => null;

  @override
  ItemExtentBuilder? get itemExtentBuilder => _extentOf;

  double? _extentOf(int index, SliverLayoutDimensions dimensions) =>
      _geometry.extentAt(index, _position);

  @override
  double indexToLayoutOffset(double itemExtent, int index) =>
      _geometry.layoutOffsetOf(index, _position);

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset, double itemExtent) =>
      _geometry.indexAt(scrollOffset, _position);

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset, double itemExtent) =>
      _geometry.indexAt(scrollOffset, _position);

  @override
  double computeMaxScrollOffset(
    SliverConstraints constraints,
    double itemExtent,
  ) => _geometry.totalAt(_position);

  @override
  double estimateMaxScrollOffset(
    SliverConstraints constraints, {
    int? firstIndex,
    int? lastIndex,
    double? leadingScrollOffset,
    double? trailingScrollOffset,
  }) => _geometry.totalAt(_position);
}
