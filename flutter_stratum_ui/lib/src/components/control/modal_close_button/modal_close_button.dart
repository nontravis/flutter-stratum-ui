/// @docImport 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
library;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_close_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Closes the modal dialog it sits in from the dialog's header, so a user can
/// leave without finishing the task.
///
/// Draws the Figma ModalCloseButton: a bare box in the small (28 px) or the
/// medium (36 px) step, with one look and no style. The glyph keeps the
/// secondary icon color at rest and takes the primary one when hovered, on a
/// light fill, and pressed, on a darker one. The glyph is the X on iOS and
/// Android, and the "ESC" text on macOS, Windows, and Linux, by the host
/// platform, a browser included, unless [showEscHint] is false, which draws the
/// X everywhere. A tap, Enter, or Space runs [onPressed]; the
/// dialog owns Escape, so the "ESC" text is a hint with no key binding.
///
/// Inside a [MediaGround], the button takes the look of the picture under it;
/// a [customStyle] color wins, and an opaque background there takes none of the
/// look.
///
/// ## Use when
///
/// - A modal dialog with a visible header needs an explicit close control in
///   its corner
///
/// ## Don't use when
///
/// - The surface is a bottom sheet or an overlay with no header; use
///   [StratumCloseButton] instead
/// - The action returns to a previous step; use
///   [StratumBackButton] instead
/// - The dialog must force a decision and cannot be dismissed; show no close
///   control
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one button node, with its
///   enabled, disabled, and focused states; name the dialog when dialogs can
///   stack, such as "Close settings"
/// - Hides the "ESC" text from a screen reader, which hears only the name
/// - Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
///   or a long press, even while disabled; [tooltip] replaces the text, and an
///   empty one shows none
/// - Keeps its drawn size and the "ESC" text at any text scale
/// - Binds no key: the dialog returns focus to the control that opened it
/// - Honors reduced motion by jumping the hover and press change
class StratumModalCloseButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.semanticLabel,
    this.escLabel,
    this.tooltip,
    this.showEscHint = true,
    super.size,
    double? customSize,
    super.state,
    super.disabled,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumModalCloseButton.semanticLabel must not be empty.',
       ),
       assert(
         escLabel != '',
         'StratumModalCloseButton.escLabel must not be empty; pass null for '
         'the built-in text.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The dialog it closes, read by a screen reader as the button's name. Must
  /// not be empty: a debug build asserts.
  final String semanticLabel;

  /// The text drawn in place of the built-in "ESC" where the host platform
  /// shows the hint; null draws the built-in text. Never read by a screen
  /// reader. Must not be empty: a debug build asserts.
  final String? escLabel;

  /// The text the tooltip shows in place of [semanticLabel], read after the
  /// name; null shows the name, and an empty text turns the tooltip off.
  final String? tooltip;

  /// Whether the "ESC" hint may draw where the host platform has an Escape
  /// key; false draws the X on every platform. Pass false on a surface that
  /// binds no Escape.
  final bool showEscHint;

  /// Runs on a tap, Enter, or Space; null leaves the button inert.
  final VoidCallback? onPressed;

  /// This button's own side, glyph side, padding, radius, and colors, over
  /// the theme's; null draws the Figma look.
  final StratumModalCloseButtonCustomStyle? customStyle;

  /// This button's own side, glyph side, and padding, over the step's; null
  /// draws the step. A custom size sets the box over it, and a [customStyle]
  /// value wins over both.
  final StratumModalCloseButtonMetrics? metrics;

  @override
  State<StratumModalCloseButton> createState() =>
      _StratumModalCloseButtonState();
}

class _StratumModalCloseButtonState extends State<StratumModalCloseButton> {
  /// The steps [StratumModalCloseButtonMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [WidgetSize.small, WidgetSize.medium];

  /// The "ESC" font size as a share of the glyph side.
  static const double _hintFontShare = 0.5;

  /// Whether the host platform has an Escape key and the host allows the hint.
  bool get _showsHint =>
      widget.showEscHint &&
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => true,
        TargetPlatform.iOS ||
        TargetPlatform.android ||
        TargetPlatform.fuchsia => false,
      };

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: widget.themeMode);
    final close = ModalCloseLook(tokens);
    final style = widget.customStyle;
    final StratumButtonLook look = (
      // Transparent, not null: a null fill makes the frame draw the ghost
      // look's backdrop blur, which this set does not draw.
      fill: Colors.transparent,
      border: null,
      foreground: close.rest,
      hoverFill: close.hoverFill,
      pressFill: close.pressFill,
      hoverBevel: const [],
      busyFill: null,
    );
    return IconButtonFrame(
      host: widget,
      steps: _steps,
      metricsOf: (step) =>
          _frameMetrics(StratumModalCloseButtonMetrics.of(step)),
      metrics: widget.metrics == null ? null : _frameMetrics(widget.metrics!),
      semanticLabel: widget.semanticLabel,
      tooltip: widget.tooltip,
      look: look,
      isShaded: false,
      restForeground: close.rest,
      activeForeground: close.active,
      borderRadius: close.borderRadius,
      content: _content,
      onPressed: widget.onPressed,
      customStyle: style == null
          ? null
          : StratumIconButtonCustomStyle(
              side: style.side,
              glyphSide: style.glyphSide,
              padding: style.padding,
              borderRadius: style.borderRadius,
              background: style.background,
              foreground: style.foreground,
              borderColor: style.borderColor,
            ),
    );
  }

  /// The glyph or the hint, `glyphSide` square, in [foreground].
  Widget _content(BuildContext context, Color foreground, double glyphSide) {
    if (!_showsHint) {
      return Icon(PhosphorIconsRegular.x, size: glyphSide, color: foreground);
    }
    final text = widget.escLabel ?? builtInLabelsOf(context).escHintLabel;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: glyphSide,
        child: FittedBox(
          child: Text(
            text,
            style: StratumTextStyle.body
                .size(glyphSide * _hintFontShare)
                .semiBold
                .color(foreground)
                .textScaler(TextScaler.noScaling)
                .build(context),
            textScaler: TextScaler.noScaling,
            maxLines: 1,
            softWrap: false,
          ),
        ),
      ),
    );
  }

  StratumIconButtonMetrics _frameMetrics(StratumModalCloseButtonMetrics m) =>
      StratumIconButtonMetrics(
        side: m.side,
        glyphSide: m.glyphSide,
        padding: m.padding,
      );
}
