import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_end.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hover_builder.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_ring.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// The label, the box, and the helper text or status message of a form field.
///
/// Wraps each field set the same way, so every field reads the same: an
/// optional [label], the box the [builder] draws, then one status message or
/// the [helperText]. The frame owns the focus ring, drawn inside the box on
/// any focus, by click or by Tab, and takes the disabled state from the
/// disabled component above it.
///
/// A status message is [errorText], [warningText], or [successText], drawn
/// with a glyph beside its text, never by color alone. When more than one is
/// set, the frame shows only the most severe: error, then warning, then
/// success. The message replaces the helper text, and a screen reader hears
/// it once when it appears and reads it with the field.
///
/// The frame forms one screen-reader node holding the [label], the status
/// message or helper text as its hint, and the semantics of the box: keep the
/// box's own semantics out of a container so they join it.
///
/// ## Accessibility
///
/// - The frame adds no Tab stop: focus belongs to the field the box holds
class StratumFieldFrame extends StatefulWidget {
  /// A frame around the box [builder] draws.
  const new({
    super.key,
    this.label,
    this.semanticLabel,
    this.helperText,
    this.errorText,
    this.warningText,
    this.successText,
    this.drawsFocusRing = true,
    this.usesFieldLook = true,
    this.showsFocusLook = false,
    required this.builder,
    this.labelSize,
    this.style = StratumFieldStyle.outline,
    this.size,
  });

  /// The name shown above the box and read as the field's name; null shows
  /// none.
  final String? label;

  /// The name the screen reader reads in place of [label], such as the label
  /// with the field's key names after it; null reads [label].
  final String? semanticLabel;

  /// The hint shown below the box until a status message replaces it.
  final String? helperText;

  /// The error message; null or empty sets none.
  final String? errorText;

  /// The warning message; null or empty sets none.
  final String? warningText;

  /// The success message; null or empty sets none.
  final String? successText;

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

  /// The size step of the field around the frame; a small step rounds the box
  /// by the small radius and sets the label in the 12 point type; a larger one,
  /// or null, uses the medium radius and the 14 point type.
  final WidgetSize? size;

  /// The step whose type sets the label, when it differs from [size]; null
  /// follows [size].
  final WidgetSize? labelSize;

  /// Whether the frame draws the focus ring around the box; false leaves the
  /// ring to the field, which draws it from [StratumFieldFrameState.ringState]
  /// and [StratumFieldFrameState.ringStyle].
  final bool drawsFocusRing;

  /// Whether the box takes the field look of the design: its border outside
  /// the box, except for a shaded box at rest or disabled, and its status
  /// message 2 points below the box; false keeps the border inside and the
  /// message flush, for a box that is no field in the design and that, with
  /// no disabled component above fading it, also draws a disabled fill of its
  /// own.
  final bool usesFieldLook;

  /// Whether the border and the ring show the focused look without the focus,
  /// for a field whose shortcut its keys just ran; a disabled field shows
  /// none. [StratumFieldFrameState.isFocused] still tells the real focus.
  @internal
  final bool showsFocusLook;

  /// Draws the box from the frame's look, inside the focus ring; a media
  /// ground around the field ends at it.
  final Widget Function(BuildContext context, StratumFieldFrameState state)
  builder;

  /// The status message shown: the most severe of the set texts, or null.
  StratumFieldStatus? get status {
    for (final status in StratumFieldStatus.values) {
      if (_textOf(status) != null) return status;
    }
    return null;
  }

  /// The text of [status], or null.
  String? get statusText => status == null ? null : _textOf(status!);

  String? _textOf(StratumFieldStatus status) {
    final text = switch (status) {
      StratumFieldStatus.error => errorText,
      StratumFieldStatus.warning => warningText,
      StratumFieldStatus.success => successText,
    };
    return text == null || text.isEmpty ? null : text;
  }

  @override
  State<StratumFieldFrame> createState() => _StratumFieldFrameState();
}

class _StratumFieldFrameState extends State<StratumFieldFrame> {
  bool _announcePending = false;

  @override
  void didUpdateWidget(StratumFieldFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status != oldWidget.status ||
        widget.statusText != oldWidget.statusText) {
      _announceWhenShown();
    }
  }

  /// Announces the status message once after the frame that shows a change
  /// to it, so a burst of changes in one frame speaks only the last; a message
  /// already set when the frame mounts is not announced.
  void _announceWhenShown() {
    if (_announcePending || widget.statusText == null) return;
    _announcePending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _announcePending = false;
      final text = widget.statusText;
      if (!mounted || text == null) return;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          text,
          Directionality.of(context),
        ),
      );
    });
  }

  StratumFieldFrameState _stateOf(
    BuildContext context, {
    required bool focused,
    required bool hovered,
  }) {
    final theme = StratumTheme.of(context);
    final colors = theme.color;
    final disabled = StratumDisabledScope.of(context);
    final status = widget.status;
    final shaded = widget.style == StratumFieldStyle.shaded;
    final fillStatus = disabled ? null : status;
    final fill = _drawsOwnDisabledLook(context)
        ? colors.background.control.inputDisabled
        : switch (fillStatus) {
            StratumFieldStatus.error when !shaded =>
              colors.background.subtle.negative,
            StratumFieldStatus.warning when !shaded =>
              colors.background.subtle.warning,
            StratumFieldStatus.success when !shaded =>
              colors.background.subtle.positive,
            _ when shaded => colors.background.control.inputShaded,
            _ => colors.background.control.inputOutlined,
          };
    final restBorder = shaded
        ? colors.border.control.shaded
        : colors.border.defaults.normal;
    final looksFocused = focused || widget.showsFocusLook;
    final border = disabled
        ? restBorder
        : switch (status) {
            StratumFieldStatus.error => colors.border.color.negative,
            StratumFieldStatus.warning => colors.border.color.warning,
            StratumFieldStatus.success => colors.border.color.positive,
            null when looksFocused => colors.border.defaults.active,
            null when hovered => colors.border.defaults.hover,
            null => restBorder,
          };
    final isFocused = focused && !disabled;
    final isHovered = hovered && !disabled;
    final isShadedRest =
        shaded && (disabled || (status == null && !looksFocused && !hovered));
    return StratumFieldFrameState(
      isFocused: isFocused,
      isHovered: isHovered,
      isDisabled: disabled,
      status: status,
      fill: fill,
      borderColor: border,
      borderWidth: theme.border.md,
      borderAlign: widget.usesFieldLook && !isShadedRest
          ? BorderSide.strokeAlignOutside
          : BorderSide.strokeAlignInside,
      borderRadius: BorderRadius.circular(
        widget.size != null && widget.size! <= WidgetSize.small
            ? theme.radius.sm
            : theme.radius.md,
      ),
      animationStyle: context.reducesMotion
          ? AnimationStyle.noAnimation
          : theme.animation.fast,
      ringState: looksFocused && !disabled
          ? FullWidgetState.focused
          : isHovered
          ? FullWidgetState.hovered
          : FullWidgetState.normal,
      ringStyle: insideFocusRing,
    );
  }

  Widget _box(BuildContext context) {
    return FocusBuilder(
      builder: (context, focused, _) => HoverBuilder(
        builder: (context, hovered, _) {
          final state = _stateOf(context, focused: focused, hovered: hovered);
          // A button in the box lies on the field's fill, not on a picture.
          final box = MediaGroundEnd(child: widget.builder(context, state));
          if (!widget.drawsFocusRing) return box;
          return StratumFocusBorder(
            state: state.ringState,
            borderRadius: state.borderRadius,
            customStyle: state.ringStyle,
            child: box,
          );
        },
      ),
    );
  }

  /// Whether the frame draws a disabled fill of its own: only for a box that
  /// is no field in the design, and only where no disabled component above
  /// fades it. A field keeps its enabled look there.
  bool _drawsOwnDisabledLook(BuildContext context) {
    final disabled = StratumDisabledScope.of(context);
    final faded = StratumDisabled.fadesOf(context);
    return !widget.usesFieldLook && disabled && !faded;
  }

  Widget? _label(BuildContext context) {
    final label = widget.label;
    if (label == null) return null;
    final labelStep = widget.labelSize ?? widget.size;
    final small = labelStep != null && labelStep <= WidgetSize.small;
    final type = small
        ? StratumTextStyle.body.s12.semiBold.colorPrimary
        : StratumTextStyle.body.s14.semiBold.colorPrimary;
    return ExcludeSemantics(child: Text(label, style: type.build(context)));
  }

  Widget? _message(BuildContext context, StratumTheme theme) {
    final status = widget.status;
    if (status == null) {
      final helper = widget.helperText;
      if (helper == null) return null;
      return ExcludeSemantics(
        child: Text(
          helper,
          style: StratumTextStyle.body.s12.colorSecondary.build(context),
        ),
      );
    }
    final colors = theme.color.text.color;
    final ink = switch (status) {
      StratumFieldStatus.error => colors.negative,
      StratumFieldStatus.warning => colors.warning,
      StratumFieldStatus.success => colors.positive,
    };
    final style = StratumTextStyle.body.s12.color(ink).build(context);
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.only(
          top: widget.usesFieldLook ? theme.space.xs5 : 0,
        ),
        child: RowLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: theme.space.xs4,
          children: [
            Text(
              status == StratumFieldStatus.success ? '✓' : '⚠',
              style: style,
            ),
            Flexible(child: Text(widget.statusText!, style: style)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final disabled = StratumDisabledScope.of(context);
    final label = _label(context);
    final message = _message(context, theme);
    return OwnTextLines(
      child: Semantics(
        container: true,
        label: widget.semanticLabel ?? widget.label,
        hint: widget.statusText ?? widget.helperText,
        enabled: !disabled,
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: theme.space.xs4,
          children: [?label, _box(context), ?message],
        ),
      ),
    );
  }
}
