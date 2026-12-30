import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        RenderBox,
        RenderBoxContainerDefaultsMixin,
        RenderObject,
        RenderObjectVisitor;
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_drag_scope.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_between_bars.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_extents.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_side_buttons.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_swipe.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The height and width of an audio item's cover, and the height of the file
/// mark in its place, in logical px, where the window has the room.
@internal
const double mediaViewerCoverSize = 200;

/// The least that size gives way to over the player, and the most it takes
/// beside it.
const double _leastCoverSize = 96;

/// An audio item that plays: its [cover] over the inline player, centered
/// between the viewer's bars, where both stay as the bars hide.
///
/// In a short window the cover shrinks, then goes to the start side of the
/// player, then leaves, so the player stands whole between the bars. A player
/// at the height of the side buttons stands between them too.
@internal
class MediaViewerAudioPage extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.name,
    required this.labels,
    required this.cover,
    required this.isInView,
    required this.hasSideButtons,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;

  /// What the player is called; empty for an item the app gives no name.
  final String name;

  final MediaPlayerLabels? labels;

  /// The cover, or the file mark, which fills the box it gets.
  final Widget cover;

  final bool isInView;

  /// Whether the viewer shows its previous and next buttons.
  final bool hasSideButtons;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final space = StratumTheme.of(context).space;
    final viewer = context.findAncestorStateOfType<MediaViewerState>();
    return MediaViewerBetweenBars.fitted(
      isInView: isInView,
      builder: (context, {required room, required middle}) => Padding(
        padding: EdgeInsets.symmetric(horizontal: space.lg),
        child: _CoverAndPlayer(
          room: room,
          middle: middle,
          sideReach: hasSideButtons
              ? math.max(0, MediaViewerSideButtons.reachOf(context) - space.lg)
              : 0,
          margin: space.sm,
          gap: space.md,
          textDirection: Directionality.of(context),
          children: [
            ExcludeSemantics(child: cover),
            MediaViewerPlayerExtent(
              reach: viewer?.playerReach,
              isInView: isInView,
              child: TrackDragScope(
                onDrag: MediaViewerSwipeArea.of(context)?.holdFor,
                child: StratumInlineAudioPlayer(
                  controller: controller,
                  // The page's group speaks for the player, which takes no
                  // empty name.
                  semanticLabel: name.isEmpty ? ' ' : name,
                  labels: labels,
                  style: StratumFieldStyle.outline,
                  size: WidgetSize.small,
                  themeMode: ThemeMode.dark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A square cover and a player, the two [children], fitted to the height
/// [room]: the cover over the player, beside it where that is too tall, and
/// the player alone where neither fits.
class _CoverAndPlayer extends MultiChildRenderObjectWidget {
  const new({
    required this.room,
    required this.middle,
    required this.sideReach,
    required this.margin,
    required this.gap,
    required this.textDirection,
    required super.children,
  });

  final double room;

  /// The middle of the side buttons, from the top of [room].
  final double middle;

  /// How far a side button reaches in from each side; 0 for none.
  final double sideReach;

  /// What a cover over the player leaves free above and below the two, until
  /// it is at its least size.
  final double margin;

  final double gap;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCoverAndPlayer(this);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderCoverAndPlayer renderObject,
  ) => renderObject.fit = this;
}

class _CoverParentData extends ContainerBoxParentData<RenderBox>;

class _RenderCoverAndPlayer extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CoverParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CoverParentData> {
  new(this._fit);

  /// The widget, which gives the lengths to fit.
  _CoverAndPlayer _fit;

  /// Whether the cover has a place; one with none is laid out all the same, so
  /// that it has a size, and is neither painted, hit, nor read.
  bool _showsCover = true;

  set fit(_CoverAndPlayer value) {
    final old = _fit;
    _fit = value;
    if (value.room == old.room &&
        value.middle == old.middle &&
        value.sideReach == old.sideReach &&
        value.margin == old.margin &&
        value.gap == old.gap &&
        value.textDirection == old.textDirection) {
      return;
    }
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CoverParentData) {
      child.parentData = _CoverParentData();
    }
  }

  @override
  void performLayout() {
    final widest = math.min(
      constraints.maxWidth,
      StratumInlineAudioPlayerMetrics.of(WidgetSize.small).width,
    );
    final between = math.max(0.0, constraints.maxWidth - _fit.sideReach * 2);
    var player = _layOutPlayer(widest);
    if (widest > between && !(_fitsUnderCover(player) && _isClear(player))) {
      player = _layOutPlayer(between);
    }
    final isOver = _fitsUnderCover(player);
    final besideSide = math.max(
      math.min(_leastCoverSize, _fit.room),
      player.height,
    );
    final isBeside =
        !isOver &&
        player.height <= _fit.room &&
        besideSide + _fit.gap + player.width <= between;
    _showCover(isOver || isBeside);
    if (isOver) {
      _layOutOver(player);
    } else if (isBeside) {
      _layOutBeside(player, besideSide);
    } else {
      firstChild!.layout(
        BoxConstraints.tight(const Size.square(_leastCoverSize)),
      );
      size = constraints.constrain(player);
      _place(lastChild!, Offset.zero);
    }
  }

  Size _layOutPlayer(double width) {
    lastChild!.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
    return lastChild!.size;
  }

  bool _fitsUnderCover(Size player) =>
      _fit.room - _fit.gap - player.height >= _leastCoverSize;

  /// The side of a cover over [player].
  double _sideOver(Size player) => clampDouble(
    _fit.room - _fit.margin * 2 - _fit.gap - player.height,
    _leastCoverSize,
    mediaViewerCoverSize,
  );

  /// Whether [player], under its cover, lies above or below the side buttons.
  bool _isClear(Size player) {
    final height = _sideOver(player) + _fit.gap + player.height;
    final bottom = (_fit.room + height) / 2;
    const reach = MediaViewerSideButtons.targetSize / 2;
    return bottom <= _fit.middle - reach ||
        bottom - player.height >= _fit.middle + reach;
  }

  void _showCover(bool showsCover) {
    if (showsCover == _showsCover) return;
    _showsCover = showsCover;
    markNeedsSemanticsUpdate();
  }

  void _layOutOver(Size player) {
    final side = _sideOver(player);
    final playerTop = side + _fit.gap;
    firstChild!.layout(BoxConstraints.tight(Size.square(side)));
    size = constraints.constrain(
      Size(math.max(side, player.width), playerTop + player.height),
    );
    _place(firstChild!, Offset((size.width - side) / 2, 0));
    _place(lastChild!, Offset((size.width - player.width) / 2, playerTop));
  }

  void _layOutBeside(Size player, double side) {
    firstChild!.layout(BoxConstraints.tight(Size.square(side)));
    size = constraints.constrain(Size(side + _fit.gap + player.width, side));
    final (coverLeft, playerLeft) = switch (_fit.textDirection) {
      TextDirection.ltr => (0.0, side + _fit.gap),
      TextDirection.rtl => (player.width + _fit.gap, 0.0),
    };
    _place(firstChild!, Offset(coverLeft, 0));
    _place(lastChild!, Offset(playerLeft, (side - player.height) / 2));
  }

  void _place(RenderBox child, Offset offset) =>
      (child.parentData! as _CoverParentData).offset = offset;

  @override
  bool paintsChild(RenderBox child) => _showsCover || child == lastChild;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_showsCover) visitor(firstChild!);
    visitor(lastChild!);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_showsCover) return defaultPaint(context, offset);
    context.paintChild(lastChild!, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _showsCover
      ? defaultHitTestChildren(result, position: position)
      : lastChild!.hitTest(result, position: position);
}
