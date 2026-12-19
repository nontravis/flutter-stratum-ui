import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/side_divider/stratum_side_divider_handle.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The thickness of a handle pill.
const double _pillThickness = 3;

/// The length of the single pill of a centered handle.
const double _centerPillLength = 40;

/// The length of each end pill of a top and bottom handle.
const double _endPillLength = 20;

/// The thickness of the full-length line of the divider handle.
const double _lineThickness = 1;

/// The end of an end pill that rounds, the one away from the seam end.
enum _InnerEnd { top, bottom }

/// The edge between a page's side pane and its main content, with an optional
/// grab handle that shows the pane can be resized. It marks a page-level
/// boundary only, and it paints from the divider state its split computes:
/// the split owns the drag, the keys, the focus ring, the resize cursor, and
/// the slider.
///
/// ## Use when
///
/// - A side panel needs a visible edge, or the user may drag to widen or
///   narrow it
///
/// ## Don't use when
///
/// - Separating rows or fields inside a card or list; use a horizontal or
///   vertical divider instead
class StratumSideDivider extends StatelessWidget {
  const new({
    super.key,
    this.handle = StratumSideDividerHandle.center,
    required this.state,
    this.customStyle,
  });

  /// The layout width a split gives this divider, as Figma draws it.
  static const double thickness = 5;

  /// The look the split's divider is in; `dragging` wins over `hovered`, and
  /// `focused` alone keeps the resting colors.
  final SplitDividerState state;

  /// The pill or line the divider paints.
  final StratumSideDividerHandle handle;

  /// Merged over the style of each painted pill or line, last: its opacity,
  /// width, or height override the handle's show and hide and the pill sizes.
  final WidgetStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final reduced = context.reducesMotion;
    return switch (handle) {
      StratumSideDividerHandle.divider => _line(theme, reduced),
      StratumSideDividerHandle.center ||
      StratumSideDividerHandle.centerHide => ColumnLayout(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [_pill(theme, reduced, _centerPillLength)],
      ),
      StratumSideDividerHandle.topBottom ||
      StratumSideDividerHandle.topBottomHide => ColumnLayout(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _pill(theme, reduced, _endPillLength, innerEnd: _InnerEnd.bottom),
          _pill(theme, reduced, _endPillLength, innerEnd: _InnerEnd.top),
        ],
      ),
    };
  }

  bool get _hides =>
      handle == StratumSideDividerHandle.centerHide ||
      handle == StratumSideDividerHandle.topBottomHide;

  /// [base] under [customStyle], with reduced motion merged last so that no
  /// custom animation style, at any window size, brings a fade back.
  WidgetStyle _styled(WidgetStyle base, bool reduced) {
    final merged = base.merge(customStyle);
    return reduced
        ? merged.merge(
            const WidgetStyle(animationStyle: AnimationStyle.noAnimation),
          )
        : merged;
  }

  /// A pill [length] long, fully rounded; with [innerEnd] set, rounded on that
  /// end only and square on the seam end it touches.
  Widget _pill(
    StratumTheme theme,
    bool reduced,
    double length, {
    _InnerEnd? innerEnd,
  }) {
    final round = Radius.circular(theme.radius.full);
    final tertiary = theme.color.icon.defaults.tertiary;
    final Color color;
    if (state.dragging) {
      color = theme.color.icon.defaults.secondary;
    } else if (state.hovered && !_hides) {
      color = Color.alphaBlend(theme.color.state.hoverStrong, tertiary);
    } else {
      color = tertiary;
    }
    final shown = !_hides || state.hovered || state.dragging || state.focused;
    return ContainerLayout(
      style: _styled(
        WidgetStyle(
          width: _pillThickness,
          height: length,
          backgroundColor: color,
          borderRadius: switch (innerEnd) {
            null => BorderRadius.all(round),
            _InnerEnd.top => BorderRadius.vertical(top: round),
            _InnerEnd.bottom => BorderRadius.vertical(bottom: round),
          },
          opacity: shown ? 1 : 0,
          animationStyle: theme.animation.fast,
        ),
        reduced,
      ),
    );
  }

  Widget _line(StratumTheme theme, bool reduced) {
    final border = theme.color.border.defaults;
    final color = state.dragging
        ? border.active
        : state.hovered
        ? border.hover
        : border.normal;
    return RowLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContainerLayout(
          style: _styled(
            WidgetStyle(
              width: _lineThickness,
              backgroundColor: color,
              animationStyle: theme.animation.fast,
            ),
            reduced,
          ),
        ),
      ],
    );
  }
}
