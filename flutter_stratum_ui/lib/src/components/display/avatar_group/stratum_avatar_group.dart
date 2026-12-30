import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_member.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_overflow_button/stratum_avatar_overflow_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_body.dart'
    show AvatarStateScope;
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/avatar_overflow_button.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The least side of a part's own tap area, and of a one-target row's; a
/// larger area would cover the next row.
const _minimumTarget = 24.0;

/// The members a row with no `maxAvatars` shows in a parent of unbounded
/// width in a release build, and mounts with no window to measure.
const _unboundedMaxAvatars = 5;

/// Shows people who share one item, such as assignees, as an overlapping row
/// of circle avatars with a button counting the rest.
///
/// The row shows the first [members] that fit its parent's width in one run,
/// at most [maxAvatars] of them when it is set; the overflow button counts
/// every member it hides, in the same frame the members change. With
/// [maxAvatars] unset the row fills its parent's width, so a parent of
/// unbounded width fails a debug assertion and, in a release build, lays the
/// row out the width of five members and the overflow button: fewer show
/// when the window holds fewer, and six when there are exactly six, since six
/// take that same width. Each avatar and the button sit in a ring of the
/// theme's page background color, and each later one paints over the one
/// before.
///
/// A [customHeight] sets the row's height: the inner parts keep the largest
/// step that fits it, and the avatars and the overflow button take what
/// their rings leave. A [customWidth] sets the box the row cuts its members
/// to.
///
/// ## Use when
///
/// - Two or more people share a task, document, or meeting
/// - Showing who is active in a shared file or workspace
///
/// ## Don't use when
///
/// - Only one person is shown; use [StratumCircleAvatar] instead
/// - The viewer must scan each person by name or rank
///
/// ## Accessibility
///
/// - The group reads as one node named by [label], else "{n} people"
/// - Each shown avatar reads its member's name, as a circle avatar does
/// - The overflow button reads [overflowLabel], else "Show {n} more people"
/// - Where a member's own tap area would fall under 24 px, as at extra tiny,
///   tiny, and small, a group [onPressed] makes the whole row one button
///   named by the group's name
/// - A disabled group dims each avatar and the overflow button once,
///   takes no press and no focus, and reads each avatar as disabled
class StratumAvatarGroup extends StratumStatelessWidget {
  const new({
    super.key,
    required this.members,
    this.total,
    this.maxAvatars,
    this.showOverflow = true,
    this.label,
    this.overflowLabel,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onPressed,
    this.customStyle,
    this.metrics,
  }) : assert(
         maxAvatars == null || maxAvatars >= 1,
         'maxAvatars is at least 1: a group shows at least one avatar',
       ),
       assert(
         total == null || total >= members.length,
         'total is at least the number of members: it counts the people in '
         'the group, members included',
       ),
       assert(
         label != '',
         'label is null or non-empty: pass null for the built-in name.',
       ),
       assert(
         overflowLabel != '',
         'overflowLabel is null or non-empty: pass null for the built-in '
         'name.',
       );

  /// The people to draw, in reading order.
  final List<StratumAvatarGroupMember> members;

  /// The number of people in the group, [members] included; null counts
  /// [members] alone.
  final int? total;

  /// The most avatars the row shows; fewer show when the width runs out.
  /// Null shows as many as the parent's width holds, so the row fills it,
  /// and builds only the members the window's width holds.
  final int? maxAvatars;

  /// Whether the overflow button shows; false still reads the hidden count
  /// to a screen reader.
  final bool showOverflow;

  /// The group's name, such as "5 assignees"; null reads the built-in
  /// "{n} people", counting [total], else [members].
  final String? label;

  /// The overflow button's name, such as "Show 9 more people"; null reads
  /// the built-in name.
  final String? overflowLabel;

  /// Opens the full list of people from the overflow button; null leaves the
  /// button as plain text that takes no press and no focus. Where a member's
  /// own tap area would fall under 24 px, as at extra tiny, tiny, and small,
  /// it makes the whole row one button named by the group's name.
  final VoidCallback? onPressed;

  /// The ring width and overlap this group draws in place of its step's; null
  /// draws the step.
  final StratumAvatarGroupMetrics? metrics;

  /// The look this group draws in place of the app-wide group style, then the
  /// theme's; a field left null keeps the lower layer's.
  final StratumAvatarGroupStyle? customStyle;

  /// The steps the group draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.tiny,
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
    WidgetSize.extraHuge,
  ];

  /// Whether the whole row is one target: extra tiny, tiny, and small always
  /// are, and so is any size whose part [side], or the strip of it the next
  /// ringed box leaves uncovered, is under the minimum target.
  static bool _isOneTarget(
    WidgetSize size,
    double side,
    StratumAvatarGroupMetrics step,
  ) {
    final isSmallStep = switch (size) {
      WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => true,
      WidgetSize.medium ||
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => false,
    };
    return isSmallStep ||
        math.min(side, side + step.ringWidth + step.gap) < _minimumTarget;
  }

  /// A disabled group dims through its members and its overflow button, one
  /// dim each; the group's own fade would dim them twice.
  @override
  bool get dimsWhenDisabled => false;

  int get _headcount =>
      avatarGroupHeadcount(total: total, memberCount: members.length);

  bool get _isEmpty => _headcount == 0;

  @override
  bool get contributesSemantics => !_isEmpty;

  /// The most members whose overlapped row fits [width], where each ringed
  /// box is [box] wide and the next one adds [box] plus the negative [gap];
  /// the slack the wrap's cut allows keeps a width of exactly n boxes at n.
  static int _countFitting(double width, double box, double gap) {
    final step = box + gap;
    if (step <= 0) return _unboundedMaxAvatars;
    return math.max(
      0,
      ((width - box) / step + precisionErrorTolerance).floor() + 1,
    );
  }

  /// The members a row with no [maxAvatars] mounts: as many as [width]
  /// holds, the overflow button's ringed [buttonBox] held back when the
  /// headcount passes them; five when [width] is unbounded.
  ///
  /// [width] is the window's, or a narrower custom width, so no layout pass
  /// is needed and the row still answers intrinsic queries; the wrap's cut
  /// trims it to the parent.
  int _fillLimit(
    double width, {
    required double box,
    required double buttonBox,
    required double gap,
  }) {
    if (!width.isFinite) return _unboundedMaxAvatars;
    final fit = _countFitting(width, box, gap);
    if (!showOverflow || _headcount <= fit) return fit;
    return _countFitting(width - buttonBox - gap, box, gap);
  }

  @override
  Widget build(BuildContext context) {
    if (_isEmpty) return Space.shrink;
    final fit = resolveBoxSize(
      context,
      boxOf: (step) =>
          StratumAvatarMetrics.of(step).side + 2 * _metricsOf(step).ringWidth,
      steps: _steps,
    );
    final size = fit.step;
    final step = _metricsOf(size);
    final height = fit.height;
    assert(
      height == null || height > 2 * step.ringWidth,
      'customHeight must be above twice the ring width (${step.ringWidth}), '
      'so an avatar fits inside its ring.',
    );
    final side = height == null ? null : height - 2 * step.ringWidth;
    final partSide = side ?? StratumAvatarMetrics.of(size).side;
    final isOneTarget = _isOneTarget(size, partSide, step);
    final box = partSide + 2 * step.ringWidth;
    final buttonBox =
        (side ?? StratumAvatarOverflowButtonMetrics.of(size).side) +
        2 * step.ringWidth;
    final limit =
        maxAvatars ??
        _fillLimit(
          math.min(
            fit.width ?? double.infinity,
            MediaQuery.maybeSizeOf(context)?.width ?? double.infinity,
          ),
          box: box,
          buttonBox: buttonBox,
          gap: step.gap,
        );
    // Five members and the button, or five members and the hidden count,
    // which takes back the overlap before it.
    final unboundedWidth =
        box +
        (_unboundedMaxAvatars - 1) * (box + step.gap) +
        (showOverflow ? step.gap + buttonBox : 0);
    final style = _styleOf(context);
    final name = label ?? builtInLabelsOf(context).avatarGroupLabel(_headcount);
    final groupPress = onPressed;
    if (isOneTarget && groupPress != null) {
      // Built once: a hover, press, or focus change reaches the parts through
      // the scope, so it builds no new row.
      final row = ExcludeSemantics(
        child: _row(
          context,
          size,
          step,
          side,
          style,
          limit,
          unboundedWidth,
          isOneTarget: true,
        ),
      );
      // One button names the row, so its parts add no node of their own.
      final surface = ContainerLayout(
        style: WidgetStyle(
          borderRadius: BorderRadius.circular(
            StratumTheme.of(context).radius.full,
          ),
        ),
        interaction: Interaction(
          onTap: groupPress,
          // The padding around the surface sets the tap area, not the platform.
          tapTargetSize: TapTargetSize.shrinkWrap,
          // The parts paint the look the row's state calls for.
          disabledPressAnimation: true,
          excludeFromSemantics: true,
        ),
        builder: (context, interaction) {
          return AvatarStateScope(state: _partStateOf(interaction), child: row);
        },
      );
      // The padding sits outside the focus ring, so the ring hugs the row
      // while the tap area reaches the floor, at the leading edge.
      return _widthBox(
        fit.width,
        Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          // The node sits inside the Align, so it covers the padded target, not
          // a tight parent's whole width.
          child: Semantics(
            container: true,
            button: true,
            enabled: !disabled,
            label: name,
            onTap: disabled ? null : groupPress,
            child: TapTargetPadding(
              minSize: const Size.square(_minimumTarget),
              child: MediaRingScope(child: surface),
            ),
          ),
        ),
      );
    }
    return Semantics(
      // A disabled group's base node already is a container: this label
      // joins it, so a screen reader reads one node, not two.
      container: !disabled,
      label: name,
      child: _widthBox(
        fit.width,
        _row(
          context,
          size,
          step,
          side,
          style,
          limit,
          unboundedWidth,
          isOneTarget: isOneTarget,
        ),
      ),
    );
  }

  /// The [metrics] override, else the step of [size].
  StratumAvatarGroupMetrics _metricsOf(WidgetSize size) =>
      metrics ?? StratumAvatarGroupMetrics.of(size);

  /// [child] in a box [width] wide when a custom width sets one.
  static Widget _widthBox(double? width, Widget child) => width == null
      ? child
      : ContainerLayout(
          style: WidgetStyle(width: width),
          child: child,
        );

  /// The app-wide group style registered under this type in
  /// `componentPartDefaults`, with [customStyle] laid over it; the group reads
  /// no entry of the styles map, so one registered there throws in a debug
  /// build.
  StratumAvatarGroupStyle? _styleOf(BuildContext context) {
    assert(
      debugCheckNoComponentStyle(
        context,
        StratumAvatarGroup,
        StratumAvatarGroupStyle,
      ),
      'unreachable: debugCheckNoComponentStyle either returns true or throws',
    );
    final appWide = StratumComponentDefaults.partsOf<StratumAvatarGroupStyle>(
      context,
      StratumAvatarGroup,
    );
    return appWide?.merge(customStyle) ?? customStyle;
  }

  /// The one look every part of a one-target row draws: the row's press or
  /// hover, else the normal look.
  static FullWidgetState _partStateOf(InteractionState interaction) =>
      interaction.pressed
      ? FullWidgetState.pressed
      : interaction.hovered
      ? FullWidgetState.hovered
      : FullWidgetState.normal;

  /// The members and the overflow button in one run, each part [side] wide,
  /// else its step's; a one-target row's parts take their look from an
  /// [AvatarStateScope] above. With no [maxAvatars], a parent of unbounded
  /// width lays the row out [unboundedWidth] wide.
  Widget _row(
    BuildContext context,
    WidgetSize size,
    StratumAvatarGroupMetrics step,
    double? side,
    StratumAvatarGroupStyle? style,
    int limit,
    double unboundedWidth, {
    required bool isOneTarget,
  }) {
    final shown = members.take(limit).toList();
    final row = WrapLayout(
      maxRuns: 1,
      gap: step.gap,
      extraHiddenCount: _headcount - shown.length,
      overflowBuilder: (context, hiddenCount) {
        if (!showOverflow) {
          return _HiddenCount(
            label:
                overflowLabel ??
                builtInLabelsOf(context).avatarGroupOverflowLabel(hiddenCount),
            width: -step.gap,
            height:
                (side ?? StratumAvatarMetrics.of(size).side) +
                2 * step.ringWidth,
          );
        }
        // Outside the ringed box, whose opaque fill ends the ground.
        return MediaRingScope(
          child: _RingedBox(
            ringWidth: step.ringWidth,
            child: StratumAvatarOverflowButton(
              hiddenCount: hiddenCount,
              size: size,
              disabled: disabled,
              label: overflowLabel,
              onPressed: isOneTarget ? null : onPressed,
              metrics: side == null
                  ? null
                  : StratumAvatarOverflowButtonMetrics.of(size)
                        .copyWith(side: side),
              textColor: style?.overflowTextColor,
            ),
          ),
        );
      },
      children: [
        for (final member in shown)
          _RingedBox(
            ringWidth: step.ringWidth,
            child: StratumCircleAvatar(
              name: member.name,
              initials: member.initials,
              image: member.image,
              style: member.style,
              color: member.color,
              size: size,
              customSize: side,
              disabled: disabled,
              onPressed: isOneTarget ? null : member.onPressed,
            ),
          ),
      ],
    );
    if (maxAvatars != null) return row;
    return _UnboundedWidthFallback(width: unboundedWidth, child: row);
  }
}

/// Lays a row with no `maxAvatars` out [width] wide in a parent of unbounded
/// width, after a debug assertion names the cause; a bounded parent passes
/// through, and so does every intrinsic query.
class _UnboundedWidthFallback extends SingleChildRenderObjectWidget {
  const new({required this.width, required super.child});

  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUnboundedWidthFallback(width);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderUnboundedWidthFallback renderObject,
  ) {
    renderObject.width = width;
  }
}

class _RenderUnboundedWidthFallback extends RenderProxyBox {
  new(this._width);

  double _width;
  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints
      : constraints.copyWith(maxWidth: math.max(constraints.minWidth, _width));

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(
        child?.getDryLayout(_childConstraints(constraints)) ?? Size.zero,
      );

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) => child?.getDryBaseline(_childConstraints(constraints), baseline);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
    } else {
      child.layout(_childConstraints(constraints), parentUsesSize: true);
      size = constraints.constrain(child.size);
    }
    // Asserted after the layout, so the row a release build shows is the
    // one a debug build paints under the error.
    assert(
      constraints.hasBoundedWidth,
      'maxAvatars is unset in a parent of unbounded width, so the row cannot '
      'tell how many members fit: set maxAvatars or give the group a bounded '
      'width. A release build lays the row out the width of '
      '$_unboundedMaxAvatars members and the overflow button.',
    );
  }
}

/// The hidden count of a group that shows no overflow button: it paints
/// nothing and reads [label] as its own node.
///
/// Its [width] is the overlap the negative gap before it takes back, so the
/// row keeps the extent of the members shown. Its [height] is the members'
/// own, so the row keeps its height and a screen reader reaches the node on
/// the members' line, after the last one; a node of no height sorts apart
/// from them and drops out of the reading order.
class _HiddenCount extends StatelessWidget {
  const new({required this.label, required this.width, required this.height});

  final String label;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      child: ContainerLayout(
        style: WidgetStyle(width: width, height: height),
      ),
    );
  }
}

/// The ring of the theme's page background color around one avatar or the
/// overflow button, which parts it from the one it overlaps.
class _RingedBox extends StatelessWidget {
  const new({required this.ringWidth, required this.child});

  final double ringWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    return ContainerLayout(
      style: WidgetStyle(
        padding: SpaceDirectional.insetAll(ringWidth),
        backgroundColor: theme.color.background.defaults.normal,
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      child: child,
    );
  }
}
