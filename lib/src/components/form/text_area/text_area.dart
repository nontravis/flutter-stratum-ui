import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show BoxParentData, RenderBox, RenderShiftedBox;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_area/stratum_text_area_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A multi-line text field for open-ended prose, such as a comment, a note, or
/// a message.
///
/// Text that overflows the box scrolls inside it under the Stratum scrollbar;
/// the box never grows by itself. The user drags the bottom-end corner to make
/// the box taller, never below 96 px, and a Developer can turn that off with
/// [isResizable]. Enter inserts a line break and never submits a form. The box
/// sits in a [StratumFieldFrame], which draws the [label], the focus ring, and
/// one status message or the [helperText]. `customWidth` sets the width of the
/// whole field and `customHeight` the starting height of the box; a changed
/// `customHeight` replaces a height the user dragged.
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
/// - Tab reaches the field and shows the focus ring, and Tab again leaves it;
///   no key resizes the box, so the text stays reachable by scrolling
/// - The resize corner's hit box is at least 24 x 24 px around its 8 px glyph,
///   and the glyph is hidden from a screen reader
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
    this.isResizable = true,
    this.style = StratumFieldStyle.outline,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onChanged,
  });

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

  /// The hint shown below the box until a status message replaces it.
  final String? helperText;

  /// The error message; the most severe of the three messages is the one
  /// shown.
  final String? errorText;

  /// The warning message.
  final String? warningText;

  /// The success message.
  final String? successText;

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

  /// Whether the user can drag the bottom-end corner to make the box taller.
  final bool isResizable;

  @override
  State<StratumTextArea> createState() => _StratumTextAreaState();
}

class _StratumTextAreaState extends State<StratumTextArea>
    implements TextSelectionGestureDetectorBuilderDelegate {
  static const StratumTextAreaMetrics _metrics =
      StratumTextAreaMetrics.standard;

  @override
  final editableTextKey = GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);
  final _scroll = ScrollController();
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  bool _showsSelectionHandles = false;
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
    _scroll.dispose();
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
    final theme = StratumTheme.of(context);
    final textPadding = EdgeInsetsDirectional.symmetric(
      horizontal: _metrics.horizontalPadding,
      vertical: _metrics.verticalPadding,
    );
    final viewportHeight = boxHeight - 2 * _metrics.verticalPadding;
    return _gestures.buildGestureDetector(
      behavior: HitTestBehavior.translucent,
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        child: StackLayout(
          fit: StackFit.expand,
          children: [
            StratumScrollbar(
              controller: _scroll,
              customHeight: widget.isResizable
                  ? math.max(1, viewportHeight - _metrics.cornerHitSize)
                  : null,
              child: Padding(
                padding: textPadding,
                child: _buildEditor(context, theme),
              ),
            ),
            _buildPlaceholder(context, textPadding),
            if (widget.isResizable) _buildCorner(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildEditor(BuildContext context, StratumTheme theme) {
    final colors = theme.color;
    return EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      scrollController: _scroll,
      // EditableText draws the ambient scrollbar on a multiline field whatever
      // an ancestor chose; the one Stratum bar above is the only one.
      scrollBehavior: ScrollConfiguration.of(context)
          .copyWith(scrollbars: false, overscroll: false),
      style: StratumTextStyle.paragraph.s14.build(context),
      cursorColor: colors.text.defaults.primary,
      backgroundCursorColor: colors.text.defaults.tertiary,
      selectionColor: colors.border.color.brand.withValues(alpha: 0.3),
      selectionControls: textSelectionHandlesOf(Theme.of(context).platform),
      contextMenuBuilder: (context, editableTextState) =>
          AdaptiveTextSelectionToolbar.editableText(
            editableTextState: editableTextState,
          ),
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      maxLines: null,
      expands: true,
      rendererIgnoresPointer: true,
      showSelectionHandles: _showsSelectionHandles,
      onSelectionChanged: _onSelectionChanged,
      onChanged: widget.onChanged,
    );
  }

  /// Whether a selection change by [cause] draws the selection handles: after
  /// a touch or stylus gesture only, as the platform text fields decide.
  bool _selectionHandlesShowFor(SelectionChangedCause? cause) {
    if (!_gestures.shouldShowSelectionToolbar ||
        !_gestures.shouldShowSelectionHandles) {
      return false;
    }
    if (cause == SelectionChangedCause.keyboard) return false;
    if (cause == SelectionChangedCause.longPress ||
        cause == SelectionChangedCause.stylusHandwriting) {
      return true;
    }
    return _controller.text.isNotEmpty;
  }

  void _onSelectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    final shows = _selectionHandlesShowFor(cause);
    if (shows == _showsSelectionHandles) return;
    setState(() => _showsSelectionHandles = shows);
  }

  Widget _buildPlaceholder(
    BuildContext context,
    EdgeInsetsGeometry textPadding,
  ) {
    final placeholder = widget.placeholder;
    if (placeholder == null) return const SizedBox.shrink();
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        if (value.text.isNotEmpty) return const SizedBox.shrink();
        return IgnorePointer(
          child: Semantics(
            hint: placeholder,
            excludeSemantics: true,
            child: Padding(
              padding: textPadding,
              child: Text(
                placeholder,
                style: StratumTextStyle.paragraph.s14.colorSecondary.build(
                  context,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCorner(StratumTheme theme) {
    return PositionedDirectional(
      end: 0,
      bottom: 0,
      child: _ResizeCorner(
        metrics: _metrics,
        color: theme.color.icon.defaults.secondary,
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
    required this.onStart,
    required this.onUpdate,
  });

  final StratumTextAreaMetrics metrics;
  final Color color;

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
    );
  }
}

/// Two diagonal strokes that point at the bottom-end corner.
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
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    final side = size.width;
    canvas
      ..drawLine(Offset(side, 0), Offset(0, side), paint)
      ..drawLine(Offset(side, side / 2), Offset(side / 2, side), paint);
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
