import 'dart:async' show FutureOr, unawaited;

import 'package:desktop_drop/desktop_drop.dart' show XFile;
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/semantics.dart'
    show SemanticsProperties, SemanticsService;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_target.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/drop_zone/stratum_drop_zone_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/exclude_selection.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_ring.dart';
import 'package:flutter_stratum_ui/src/components/form/file_uploader/drop_zone_look.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A wide area that tells the user where to drop files, with a label, an
/// icon, and a helper line.
///
/// The zone fills the width of its parent unless `customWidth` sets one, and
/// hugs its content in height; `customHeight` sets the least height, and
/// the content stays centered in a taller zone. The large step stacks the
/// icon above the text; the small step puts the icon before it, and a size
/// the zone lacks draws the nearest step, the smaller on a tie.
///
/// ## Use when
///
/// - The drop target spans a wide area and the upload list shows elsewhere,
///   such as a table of attachments
///
/// ## Accessibility
///
/// - A disabled zone reads as disabled and keeps its label readable
class StratumDropZone extends StratumStatefulWidget {
  const new({
    super.key,
    this.label,
    this.dragLabel,
    this.showIcon = true,
    this.helperText,
    this.errorText,
    this.primary = false,
    this.style = StratumDropZoneStyle.outline,
    super.size = WidgetSize.large,
    super.customWidth,
    super.customHeight,
    super.state,
    super.disabled,
    this.onPressed,
    this.onFilesDropped,
  }) : assert(
         onFilesDropped == null || onPressed != null,
         'StratumDropZone: onFilesDropped needs onPressed too, so a user who '
         'cannot drag still reaches the file picker.',
       );

  /// The line that tells the user what to do; null shows the built-in line,
  /// "Drop files here or click to upload" in English.
  final String? label;

  /// The line that replaces [label] while the zone is dragged; null shows the
  /// built-in line, "Drop to start uploading" in English.
  final String? dragLabel;

  /// Whether the icon, the arrow or, while dragged, the file, shows above or
  /// before the label.
  final bool showIcon;

  /// The line under the label that names the accepted files, such as "PNG or
  /// JPG, up to 5 MB"; null shows no line.
  final String? helperText;

  /// The line that names the broken rule, such as "File is larger than 5
  /// MB"; set, the zone draws its negative look and a screen reader announces
  /// the text. Null shows no error; a dragged zone hides it.
  final String? errorText;

  /// Whether the zone takes a drop anywhere on the page, over no other zone;
  /// only inside a `FileDropScope`.
  final bool primary;

  /// How the box is filled and bordered.
  final StratumDropZoneStyle style;

  /// Called when the user taps the zone, or presses Enter or Space while it
  /// has focus; the app answers by opening its own file picker. Null makes
  /// the zone no tap target.
  final VoidCallback? onPressed;

  /// Called with the files of a drop on the zone, or, for a [primary] zone,
  /// of a drop anywhere on the page. Null makes the zone take no drop: a
  /// drag shows no dragged look. Set, it needs [onPressed] too, so dragging
  /// is never the only way in; a debug build asserts it and a release build
  /// takes no drop.
  ///
  /// Read the files inside the callback and return the future of the reads:
  /// the operating system may release a dropped file once that future
  /// completes. The zone announces the files once it completes.
  final FutureOr<void> Function(List<XFile> files)? onFilesDropped;

  /// Whether a zone with these callbacks takes a drop.
  ///
  /// A release build skips the constructor assert, so a zone with drops and
  /// no tap takes none, and a user who cannot drag is never left out.
  @visibleForTesting
  static bool takesDrops({
    required bool hasDropCallback,
    required bool hasTapCallback,
  }) => hasDropCallback && hasTapCallback;

  @override
  State<StratumDropZone> createState() => _StratumDropZoneState();
}

class _StratumDropZoneState extends State<StratumDropZone> {
  static const _dashPattern = <double>[6, 3];
  static const _warningMark = '⚠';

  static void _ignoreTap() {}

  /// Hands the files to the app and, once its reads complete, tells a screen
  /// reader how many came.
  Future<void> _handleDrop(List<XFile> files) async {
    await widget.onFilesDropped?.call(files);
    if (!mounted || files.isEmpty) return;
    final text = builtInLabelsOf(context).dropZoneFilesAdded(files.length);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FileDropTarget(
      primary: widget.primary,
      disabled: widget.disabled,
      borderRadius: DropZoneLook.radiusOf(context),
      onFilesDropped:
          StratumDropZone.takesDrops(
            hasDropCallback: widget.onFilesDropped != null,
            hasTapCallback: widget.onPressed != null,
          )
          ? _handleDrop
          : null,
      builder: (context, dragged) => FocusBuilder(
        builder: (context, hasFocus, _) => ListenableBuilder(
          listenable: FocusVisibility.instance,
          builder: (context, _) => _buildSurface(
            context,
            isDragged: dragged || widget.state == FullWidgetState.dragged,
            hasKeyboardFocus:
                hasFocus &&
                FocusVisibility.instance.showsRing(FocusType.focusedVisible),
          ),
        ),
      ),
    );
  }

  /// The tap surface around the box. It is focusable and draws no ring of its
  /// own: the box draws the inside ring from the surface's state.
  Widget _buildSurface(
    BuildContext context, {
    required bool isDragged,
    required bool hasKeyboardFocus,
  }) {
    final labels = builtInLabelsOf(context);
    final restLabel = widget.label ?? labels.dropZoneLabel;
    final dragLabel = widget.dragLabel ?? labels.dropZoneDragLabel;
    final text = isDragged ? dragLabel : restLabel;
    return ContainerLayout(
      style: WidgetStyle(
        width: widget.customWidth ?? double.infinity,
        borderRadius: DropZoneLook.radiusOf(context),
      ),
      interaction: Interaction(
        // A disabled zone builds the surface even with no callback, so it
        // reads as a disabled button and shows the forbidden cursor.
        onTap: widget.onPressed ?? (widget.disabled ? _ignoreTap : null),
        disabled: widget.disabled,
        disabledPressAnimation: true,
        focusType: FocusType.invisible,
      ),
      // One node reads the label and, unless a drag hides it, the helper text
      // as its hint; the visible texts add none.
      semantics: SemanticsProperties(
        label: text,
        hint: isDragged ? null : widget.helperText,
      ),
      builder: (context, surface) => _buildZone(
        context,
        surface,
        restLabel: restLabel,
        dragLabel: dragLabel,
        isDragged: isDragged,
        hasKeyboardFocus: hasKeyboardFocus,
      ),
    );
  }

  Widget _buildZone(
    BuildContext context,
    InteractionState surface, {
    required String restLabel,
    required String dragLabel,
    required bool isDragged,
    required bool hasKeyboardFocus,
  }) {
    final errorText = widget.errorText;
    final isInteractive = !widget.disabled && !isDragged;
    final isPressed =
        isInteractive &&
        (surface.pressed || widget.state == FullWidgetState.pressed);
    final isHovered =
        isInteractive &&
        !isPressed &&
        (surface.hovered || widget.state == FullWidgetState.hovered);
    final look = DropZoneLook.resolve(
      context,
      style: widget.style,
      size: widget.resolveDefaultSize(context),
      isDragged: isDragged,
      isNegative: !isDragged && errorText != null,
      isHovered: isHovered,
      isPressed: isPressed,
    );
    final animation = _animationOf(context);
    final box = ContainerLayout(
      style: WidgetStyle(
        width: widget.customWidth ?? double.infinity,
        minHeight: widget.customHeight,
        padding: look.padding,
        backgroundColor: look.fill,
        borderRadius: look.radius,
        border: look.isDashed
            ? null
            : Border.all(color: look.borderColor, width: look.borderWidth),
        animationStyle: animation,
      ),
      child: _centeredIfTall(
        _buildBothContents(
          look,
          restLabel: restLabel,
          dragLabel: dragLabel,
          errorText: errorText,
          isDragged: isDragged,
        ),
      ),
    );
    return StratumFocusBorder(
      state: _ringStateOf(
        surface,
        hasKeyboardFocus: hasKeyboardFocus,
        isDragged: isDragged,
      ),
      borderRadius: look.radius,
      customStyle: insideFocusRing,
      child: _dashed(look, animation, box),
    );
  }

  /// Centers [content] in a zone that `customHeight` makes taller than it; a
  /// column that hugs its content takes the least height and centers there, so
  /// a zone with no custom height stays as it was.
  Widget _centeredIfTall(Widget content) {
    if (widget.customHeight == null) return content;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [content],
    );
  }

  /// The state the focus border part shows: focused for keyboard focus or a
  /// forced focused state, hovered while the zone is hovered, pressed, or
  /// dragged, else normal; a disabled zone draws none.
  FullWidgetState _ringStateOf(
    InteractionState surface, {
    required bool hasKeyboardFocus,
    required bool isDragged,
  }) {
    if (widget.disabled) return FullWidgetState.normal;
    if (hasKeyboardFocus || widget.state == FullWidgetState.focused) {
      return FullWidgetState.focused;
    }
    final isActive =
        isDragged ||
        surface.hovered ||
        surface.pressed ||
        widget.state == FullWidgetState.hovered ||
        widget.state == FullWidgetState.pressed;
    return isActive ? FullWidgetState.hovered : FullWidgetState.normal;
  }

  /// The motion of every color change: the fast duration on the sine ease,
  /// none under reduced motion.
  AnimationStyle _animationOf(BuildContext context) => AnimationStyle(
    duration: context.reducesMotion
        ? Duration.zero
        : StratumTheme.of(context).animation.fast.duration,
    curve: Curves.easeInOutSine,
  );

  /// Paints the dashes over [box], see-through for a solid look, so the box
  /// keeps one place in the tree and fades between the two looks.
  Widget _dashed(DropZoneLook look, AnimationStyle animation, Widget box) {
    final color = look.isDashed
        ? look.borderColor
        : look.borderColor.withValues(alpha: 0);
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: animation.duration!,
      curve: animation.curve!,
      builder: (context, dashColor, box) => DottedBorder(
        options: RoundedRectDottedBorderOptions(
          dashPattern: _dashPattern,
          strokeWidth: look.borderWidth,
          color: dashColor ?? color,
          // Flutter centers a stroke on its path; inset the path by half the
          // stroke so the whole dash sits inside the box, as Figma's inside
          // stroke.
          borderPadding: EdgeInsets.all(look.borderWidth / 2),
          radius: Radius.circular(look.radius.topLeft.x - look.borderWidth / 2),
          padding: EdgeInsets.zero,
        ),
        // The box paints its fill, so the dashes go over it.
        childOnTop: false,
        child: box!,
      ),
      child: box,
    );
  }

  /// Lays the resting content and the drag content over each other in one
  /// stack, so the box keeps the size of the larger whichever shows; the other
  /// keeps its size and paints nothing, and a screen reader meets only the
  /// shown one.
  Widget _buildBothContents(
    DropZoneLook look, {
    required String restLabel,
    required String dragLabel,
    required String? errorText,
    required bool isDragged,
  }) => StackLayout(
    alignment: AlignmentDirectional.center,
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      _hiddenWhen(
        isDragged,
        _buildContent(look, restLabel, errorText: errorText, isDrag: false),
      ),
      _hiddenWhen(
        !isDragged,
        _buildContent(look, dragLabel, errorText: null, isDrag: true),
      ),
    ],
  );

  Widget _hiddenWhen(bool isHidden, Widget content) => ExcludeSelection(
    excluding: isHidden,
    child: Visibility(
      visible: !isHidden,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      child: content,
    ),
  );

  Widget _buildContent(
    DropZoneLook look,
    String text, {
    required String? errorText,
    required bool isDrag,
  }) => look.isStacked
      ? _buildStacked(look, text, errorText, isDrag: isDrag)
      : _buildBeside(look, text, errorText, isDrag: isDrag);

  Widget _buildStacked(
    DropZoneLook look,
    String text,
    String? errorText, {
    required bool isDrag,
  }) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: look.gap,
    children: [
      if (widget.showIcon) Center(child: _buildIcon(look, isDrag: isDrag)),
      _buildText(look, text, errorText, isDrag: isDrag),
    ],
  );

  Widget _buildBeside(
    DropZoneLook look,
    String text,
    String? errorText, {
    required bool isDrag,
  }) => RowLayout(
    crossAxisAlignment: isDrag
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    gap: look.gap,
    children: [
      if (widget.showIcon) _buildIcon(look, isDrag: isDrag),
      Expanded(child: _buildText(look, text, errorText, isDrag: isDrag)),
    ],
  );

  Widget _buildIcon(DropZoneLook look, {required bool isDrag}) => Icon(
    isDrag
        ? PhosphorIconsRegular.fileArrowUp
        : PhosphorIconsRegular.arrowCircleUp,
    size: look.iconSize,
    color: look.iconColor,
  );

  Widget _buildText(
    DropZoneLook look,
    String text,
    String? errorText, {
    required bool isDrag,
  }) {
    final helper = isDrag ? null : widget.helperText;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: look.textGap,
      children: [
        ExcludeSemantics(
          child: Text(text, style: look.labelStyle, textAlign: look.textAlign),
        ),
        if (helper != null)
          OwnTextLines(
            child: ExcludeSemantics(
              child: Text(
                helper,
                style: look.helperStyle,
                textAlign: look.textAlign,
              ),
            ),
          ),
        if (errorText != null)
          OwnTextLines(child: _buildError(look, errorText)),
      ],
    );
  }

  Widget _buildError(DropZoneLook look, String errorText) => Semantics(
    container: true,
    liveRegion: true,
    label: errorText,
    excludeSemantics: true,
    child: RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: look.errorGap,
      children: [
        Text(_warningMark, style: look.errorStyle),
        Flexible(child: Text(errorText, style: look.errorStyle)),
      ],
    ),
  );
}
