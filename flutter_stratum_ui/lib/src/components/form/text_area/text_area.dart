import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/rendering.dart'
    show BoxParentData, RenderBox, RenderShiftedBox;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_area/stratum_text_area_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_caret.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area_editor.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A multi-line text field for open-ended prose, such as a comment, a note, or
/// a message.
///
/// Text that overflows the box scrolls inside it under the Stratum scrollbar;
/// by default the box never grows by itself. The user drags the bottom-end
/// corner to make the box taller, never below 96 px, and a Developer can turn
/// that off with [isResizable]. A Developer who sets [minLines] or
/// [maxLines] makes the box grow with its text instead, from [minLines] lines
/// up to [maxLines] lines, and then the text scrolls inside; such a box draws
/// no resize corner, and `customHeight` is the least height of the box. Enter
/// inserts a line break and never submits a form. The box sits in a
/// [StratumFieldFrame], which draws the [label], the focus ring, and one
/// status message or the [helperText]. `customWidth` sets the width of the
/// whole field and `customHeight` the starting height of the box; a changed
/// `customHeight` replaces a height the user dragged.
///
/// The border paints 1 px outside the box, except a shaded box at rest or
/// disabled, so give a clipping parent, such as a list row or a table cell,
/// 1 px of room on each side.
///
/// ## Use when
///
/// - The length of the answer is unknown or the text may hold line breaks
/// - The field needs a visible label above it and a hint or message below it
///
/// ## Don't use when
///
/// - One short line is enough: use a single-line text field
/// - The text needs formatting such as bold or links
///
/// ## Accessibility
///
/// - A screen reader reads a multiline text field with its [label], its text,
///   and whether it is enabled or focused; the helper text or status message
///   is its hint
/// - A [semanticLabel] names the field for a screen reader when no [label]
///   shows; a shown [label] stays the name
/// - Tab reaches the field and shows the focus ring, and Tab again leaves it;
///   no key resizes the box, so the text stays reachable by scrolling
/// - The resize corner's hit box is at least 24 x 24 px around its 8 px glyph,
///   and the glyph is hidden from a screen reader
/// - A [readOnly] field keeps its focus and text, takes no edit, and reads as
///   read only
/// - A disabled field takes no focus and no pointer input
/// - Ring, fill, and status color changes jump when motion is reduced; the
///   resize drag never animates
class StratumTextArea extends StratumStatefulWidget {
  const new({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.label,
    this.helperText,
    this.errorText,
    this.warningText,
    this.successText,
    this.semanticLabel,
    this.minLines,
    this.maxLines,
    this.readOnly = false,
    this.isResizable = true,
    this.selectionActionsBuilder,
    this.contextMenuBuilder,
    this.style = StratumFieldStyle.outline,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onChanged,
  }) : assert(minLines == null || minLines > 0, _lineCountMessage),
       assert(maxLines == null || maxLines > 0, _lineCountMessage),
       assert(
         minLines == null || maxLines == null || minLines <= maxLines,
         'StratumTextArea.minLines must not exceed maxLines.',
       ),
       assert(
         semanticLabel != '',
         'StratumTextArea.semanticLabel must not be empty; pass null for none.',
       );

  /// The text the field holds; null makes the field keep its own.
  final TextEditingController? controller;

  /// The field's focus; null makes the field keep its own.
  final FocusNode? focusNode;

  /// Called with the whole text each time the user changes it.
  final ValueChanged<String>? onChanged;

  /// A description of the content, shown while the text is empty; write it as
  /// a noun phrase under 60 characters.
  final String? placeholder;

  /// The name shown above the box and read as the field's name; null shows
  /// none.
  final String? label;

  /// The name a screen reader reads for the field when [label] is null, so a
  /// field with no visible label still has a name; a [label] that shows stays
  /// the name. Must not be empty.
  final String? semanticLabel;

  /// The hint shown below the box until a status message replaces it.
  final String? helperText;

  /// The error message; the most severe of the three messages is the one
  /// shown.
  final String? errorText;

  /// The warning message.
  final String? warningText;

  /// The success message.
  final String? successText;

  /// How many lines tall the box starts and stays at least; null with a
  /// [maxLines] starts at one line. Setting it makes the box grow with its
  /// text. Must be at least 1 and no more than [maxLines].
  final int? minLines;

  /// How many lines tall the box grows with its text before the text scrolls
  /// inside; null with a [minLines] grows without limit. Setting it makes the
  /// box grow with its text. Must be at least 1.
  final int? maxLines;

  /// Whether the text is fixed: the field keeps its focus and text, takes no
  /// edit, shows no caret, and a screen reader reads it as read only.
  final bool readOnly;

  @override
  bool get dimsWhenDisabled => false;

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

  /// Whether the user can drag the bottom-end corner to make the box taller;
  /// a box that grows with its text, through [minLines] or [maxLines], never
  /// shows the corner.
  final bool isResizable;

  /// Rewrites the actions of the select tooltip after the app-wide callback;
  /// null opens them as they are.
  final SelectTooltipActionsBuilder? selectionActionsBuilder;

  /// Builds the whole toolbar over a selection; null opens the select
  /// tooltip.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  @override
  State<StratumTextArea> createState() => _StratumTextAreaState();
}

const String _lineCountMessage =
    'StratumTextArea.minLines and maxLines must each be null or at least 1.';

class _StratumTextAreaState extends State<StratumTextArea> {
  static const StratumTextAreaMetrics _metrics =
      StratumTextAreaMetrics.standard;

  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  late double _height = _startHeight;
  Matrix4 _dragToLocal = Matrix4.identity();
  double _dragStartLocal = 0;
  double _dragStartHeight = 0;

  /// The tallest the box grows in the drag under way: the room the parent
  /// leaves, so the corner stays inside the parent's bounds where it takes
  /// hits.
  double _dragMaxHeight = double.infinity;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  bool get _grows => widget.minLines != null || widget.maxLines != null;

  double get _startHeight =>
      math.max(widget.customHeight ?? _metrics.minHeight, _metrics.minHeight);

  @override
  void didUpdateWidget(StratumTextArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.customHeight != oldWidget.customHeight) _height = _startHeight;
    final dropped = oldWidget.controller;
    if (dropped != null && widget.controller == null) {
      final own = _ownController;
      if (own == null) {
        _ownController = TextEditingController.fromValue(dropped.value);
      } else {
        own.value = dropped.value;
      }
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _KeepHeight(
      child: SizedBox(
        width: widget.customWidth ?? _metrics.width,
        child: StratumFieldFrame(
          label: widget.label,
          helperText: widget.helperText,
          errorText: widget.errorText,
          warningText: widget.warningText,
          successText: widget.successText,
          style: widget.style,
          builder: _buildBox,
        ),
      ),
    );
  }

  Widget _buildBox(BuildContext context, StratumFieldFrameState state) {
    if (_grows) {
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.customHeight ?? 0),
        child: FieldCursorRegion(
          child: ContainerLayout(
            style: state.boxStyle,
            child: LayoutBuilder(
              builder: (context, constraints) => ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.minHeight),
                child: _buildContent(context, double.infinity),
              ),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: _height,
      child: FieldCursorRegion(
        child: ContainerLayout(
          style: state.boxStyle,
          child: LayoutBuilder(
            builder: (context, constraints) =>
                _buildContent(context, constraints.maxHeight),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, double boxHeight) {
    final hasCorner = widget.isResizable && !_grows;
    // The frame draws the disabled box; the parts the field draws itself
    // take the disabled look here, unless an ancestor already fades them.
    final isDimmed =
        StratumDisabledScope.of(context) && !StratumDisabled.fadesOf(context);
    final text = StratumTextStyle.paragraph.s14;
    return StratumTextAreaEditor(
      controller: _controller,
      focusNode: _focusNode,
      placeholder: widget.placeholder,
      semanticLabel: widget.label == null ? widget.semanticLabel : null,
      cursorHeight: fieldCaretHeight(context, text.build(context).fontSize!),
      textStyle: isDimmed ? text.colorTertiary : text,
      placeholderStyle: isDimmed ? text.colorTertiary : null,
      minLines: widget.minLines,
      maxLines: _grows ? widget.maxLines : null,
      expands: !_grows,
      readOnly: widget.readOnly,
      selectionActionsBuilder: widget.selectionActionsBuilder,
      contextMenuBuilder: widget.contextMenuBuilder,
      scrollbarHeight: hasCorner
          ? _scrollbarHeightAboveCorner(context, boxHeight)
          : null,
      corner: hasCorner
          ? _buildCorner(StratumTheme.of(context), isDimmed: isDimmed)
          : null,
      onChanged: widget.onChanged,
    );
  }

  /// The length of a bar that starts at the top of a box [boxHeight] tall and
  /// ends where the resize corner starts; a custom bar ends higher, by the
  /// vertical padding of the text.
  double _scrollbarHeightAboveCorner(BuildContext context, double boxHeight) {
    final gap = scrollbarLookOf(context) == StratumScrollbarLook.custom
        ? 2 * _metrics.verticalPadding
        : 0;
    return math.max(1, boxHeight - _metrics.cornerHitSize - gap);
  }

  Widget _buildCorner(StratumTheme theme, {required bool isDimmed}) {
    return PositionedDirectional(
      end: 0,
      bottom: 0,
      child: _ResizeCorner(
        metrics: _metrics,
        color: theme.color.icon.defaults.secondary,
        opacity: isDimmed ? theme.data.opacity.disabled : 1,
        onStart: _startResize,
        onUpdate: _resize,
      ),
    );
  }

  /// Starts a resize at the global [pointer], measured in the corner's own
  /// coordinates as they stand now, so a scaling ancestor never changes how
  /// far the box follows the pointer.
  void _startResize(BuildContext corner, Offset pointer) {
    final box = corner.findRenderObject()! as RenderBox;
    _dragToLocal =
        Matrix4.tryInvert(box.getTransformTo(null)) ?? Matrix4.identity();
    _dragStartLocal = _localDy(pointer);
    _dragStartHeight = _height;
    _dragMaxHeight = _roomOf(corner);
  }

  /// The tallest box the parent leaves room for, or the current height when
  /// the box already outgrows it; unbounded in a scroll view.
  double _roomOf(BuildContext corner) {
    final keep = corner.findAncestorRenderObjectOfType<_RenderKeepHeight>();
    final frame = keep?.child;
    if (keep == null || frame == null || !keep.constraints.hasBoundedHeight) {
      return double.infinity;
    }
    final around = frame.size.height - _height;
    return math.max(_height, keep.constraints.maxHeight - around);
  }

  void _resize(Offset pointer) {
    final height = math.min(
      _dragMaxHeight,
      math.max(
        _metrics.minHeight,
        _dragStartHeight + _localDy(pointer) - _dragStartLocal,
      ),
    );
    if (height != _height) setState(() => _height = height);
  }

  double _localDy(Offset global) =>
      MatrixUtils.transformPoint(_dragToLocal, global).dy;
}

/// The bottom-end corner the user drags to make the box taller: a hit box
/// around a painted glyph, hidden from a screen reader.
class _ResizeCorner extends StatelessWidget {
  const new({
    required this.metrics,
    required this.color,
    required this.opacity,
    required this.onStart,
    required this.onUpdate,
  });

  final StratumTextAreaMetrics metrics;
  final Color color;

  /// The opacity of the glyph; below 1 while the field is disabled.
  final double opacity;

  /// Called with this corner's context and the pointer's global position when
  /// a drag starts.
  final void Function(BuildContext corner, Offset pointer) onStart;

  /// Called with the pointer's global position as a drag moves.
  final ValueChanged<Offset> onUpdate;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeUpDown,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        dragStartBehavior: DragStartBehavior.down,
        onVerticalDragStart: (details) =>
            onStart(context, details.globalPosition),
        onVerticalDragUpdate: (details) => onUpdate(details.globalPosition),
        child: SizedBox.square(
          dimension: metrics.cornerHitSize,
          child: Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: Padding(
              padding: EdgeInsetsDirectional.all(metrics.cornerInset),
              child: Opacity(
                opacity: opacity,
                child: CustomPaint(
                  size: Size.square(metrics.cornerGlyphSize),
                  painter: _CornerGlyphPainter(
                    color: color,
                    textDirection: Directionality.of(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The side of the design's resize glyph, which its bar points sit in.
const double _glyphUnit = 8;

/// The corners of the two filled bars of the design's resize glyph, in a box
/// of [_glyphUnit] points.
const List<List<Offset>> _glyphBars = [
  [
    Offset(7.0727, 0.1591),
    Offset(7.8409, 0.1591),
    Offset(7.8409, 0.9273),
    Offset(0.9273, 7.8409),
    Offset(0.1591, 7.8409),
    Offset(0.1591, 7.0727),
  ],
  [
    Offset(6.8073, 4.5052),
    Offset(7.5755, 4.5052),
    Offset(7.5755, 5.2734),
    Offset(5.2710, 7.5779),
    Offset(4.5028, 7.5779),
    Offset(4.5028, 6.8097),
  ],
];

/// Two diagonal bars that point at the bottom-end corner.
class _CornerGlyphPainter extends CustomPainter {
  const new({required this.color, required this.textDirection});

  final Color color;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (textDirection == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final paint = Paint()..color = color;
    final unit = size.width / _glyphUnit;
    for (final bar in _glyphBars) {
      final path = Path()..moveTo(bar.first.dx * unit, bar.first.dy * unit);
      for (final point in bar.skip(1)) {
        path.lineTo(point.dx * unit, point.dy * unit);
      }
      canvas.drawPath(path..close(), paint);
    }
  }

  @override
  bool shouldRepaint(_CornerGlyphPainter oldDelegate) =>
      color != oldDelegate.color || textDirection != oldDelegate.textDirection;
}

/// Lays out its child with no upper height limit and takes the height the
/// parent allows, so a parent that offers less than the child needs leaves the
/// child at its own height, drawn past the parent's edge, with no overflow
/// error.
class _KeepHeight extends SingleChildRenderObjectWidget {
  const new({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderKeepHeight();
}

class _RenderKeepHeight extends RenderShiftedBox {
  new() : super(null);

  BoxConstraints _unboundedHeight(BoxConstraints constraints) =>
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      child.getDryLayout(_unboundedHeight(constraints)),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_unboundedHeight(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset.zero;
    size = constraints.constrain(child.size);
  }
}
