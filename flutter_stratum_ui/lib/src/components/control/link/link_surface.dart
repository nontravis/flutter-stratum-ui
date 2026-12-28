import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_underline.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/media_plate_ink.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The opacity of the underline in the idle, hovered, and pressed looks.
const double _idleUnderline = 0.2;
const double _hoveredUnderline = 0.6;
const double _pressedUnderline = 1;

/// How much thicker a hovered or pressed underline draws in a media plate,
/// where its opacity says nothing: it is whole in every state.
const double _plateThickening = 2;

/// The colors of one look of a link, and whether its underline draws thick.
typedef _Look = ({Color text, Color underline, bool isThick});

/// The one link surface under `StratumLinkText` and the inline links of
/// running text: it draws a link's words, underline, and outside-link icon,
/// and owns its press, focus, Space, disabled, and hover rules.
///
/// Package-internal: no barrel exports this file.
///
/// A null [inlineStyle] draws the standalone look sized by [size]. A
/// non-null one takes that style's font, size, and weight, wraps the words
/// inside the link's own box, and keeps the layout size of the words
/// instead of growing to the platform tap target.
class LinkSurface extends StatefulWidget {
  const new({
    super.key,
    required this.text,
    required this.isExternal,
    this.externalLabel,
    this.semanticLabel,
    this.underlined = true,
    this.inlineStyle,
    this.width,
    this.forcedState = FullWidgetState.normal,
    this.style,
    this.size = WidgetSize.medium,
    this.themeMode,
    required this.onPressed,
    this.metrics,
  });

  /// The words of the link.
  final String text;

  /// Runs on a tap, a click, or Enter; null disables the link.
  final VoidCallback? onPressed;

  /// Whether the link shows the outside-link icon and reads the external
  /// label after its text.
  final bool isExternal;

  /// What a screen reader reads after the text of an external link; null
  /// stands for the built-in label.
  final String? externalLabel;

  /// What a screen reader reads in place of [text]; null reads [text]. An
  /// external link still adds the external label after it.
  final String? semanticLabel;

  /// Whether the words carry an underline in every state.
  final bool underlined;

  /// The surrounding text's style; null draws the standalone look.
  final TextStyle? inlineStyle;

  /// The width the words and icon take, wrapping the words inside it; null
  /// takes the width of the words. The tap target still grows to the
  /// platform minimum around it.
  final double? width;

  /// The size a standalone link draws; it reads [metrics] for it.
  final WidgetSize size;

  /// This link's own text size and icon side; null draws [size]'s.
  final StratumLinkTextMetrics? metrics;

  /// This link's own colors, over the theme's.
  final StratumLinkTextStyle? style;

  /// The state the link shows until the pointer's own value of it changes.
  final FullWidgetState forcedState;

  /// The theme mode of the link's colors; null follows the app's.
  final ThemeMode? themeMode;

  @override
  State<LinkSurface> createState() => _LinkSurfaceState();
}

class _LinkSurfaceState extends State<LinkSurface> {
  late final FocusNode _node = FocusNode(
    debugLabel: 'LinkSurface',
    onKeyEvent: (_, event) => linkSpaceKey(context, event),
  );
  late final WidgetStatesController _states = WidgetStatesController(
    _forcedStates,
  );

  bool get _isInline => widget.inlineStyle != null;

  Set<WidgetState> get _forcedStates => {
    if (widget.forcedState == FullWidgetState.hovered) WidgetState.hovered,
    if (widget.forcedState == FullWidgetState.pressed) WidgetState.pressed,
  };

  @override
  void didUpdateWidget(LinkSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final (forced, state) in [
      (FullWidgetState.hovered, WidgetState.hovered),
      (FullWidgetState.pressed, WidgetState.pressed),
    ]) {
      final was = oldWidget.forcedState == forced;
      final now = widget.forcedState == forced;
      if (was != now) _states.update(state, now);
    }
  }

  @override
  void dispose() {
    _states.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themeMode == null
        ? StratumTheme.of(context)
        : StratumTheme.of(context, themeMode: widget.themeMode);
    final colors = theme.color;
    final metrics = widget.metrics ?? StratumLinkTextMetrics.of(widget.size);
    final motion = theme.data.animation.fast;
    final duration = durationOf(motion);
    final curve = curveOf(motion);
    final wordsStyle = _wordsStyle(context, metrics);
    final ink = MediaPlateInk.maybeOf(context);
    // The ink fades and flips by itself; a second tween would trail it.
    final colorDuration = ink == null ? duration : Duration.zero;
    final disabled = StratumDisabledScope.of(context);
    return StratumInkWell(
      onTap: widget.onPressed,
      disabled: widget.onPressed == null,
      // Desktop apps keep the hand cursor for links only, so a link asks for
      // it on every platform; buttons keep Flutter's platform default.
      mouseCursor: WidgetStateMouseCursor.clickable,
      statesController: _states,
      focusNode: _node,
      tapTargetSize: _isInline
          ? TapTargetSize.shrinkWrap
          : TapTargetSize.platform,
      disabledPressAnimation: true,
      themeMode: widget.themeMode,
      semantics: SemanticsProperties(
        link: true,
        label: _label(context),
        // The surface reports the enabled state only with a callback set.
        enabled: widget.onPressed == null ? false : null,
      ),
      child: _inWidth(
        ExcludeSemantics(
          child: ListenableBuilder(
            listenable: _states,
            builder: (context, _) {
              final look = _look(
                _states.value,
                colors,
                ink: ink,
                disabled: disabled,
              );
              // Runs over the duration in a plate too: no ink drives it.
              return TweenAnimationBuilder<double>(
                tween: Tween(end: look.isThick ? _plateThickening : 1),
                duration: duration,
                curve: curve,
                builder: (context, thickening, _) =>
                    TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: look.text),
                      duration: colorDuration,
                      curve: curve,
                      builder: (context, text, _) =>
                          TweenAnimationBuilder<Color?>(
                            tween: ColorTween(end: look.underline),
                            duration: colorDuration,
                            curve: curve,
                            builder: (context, underline, _) => LinkUnderline(
                              key: linkUnderlineKey,
                              color: widget.underlined ? underline : null,
                              thickening: thickening,
                              child: _content(
                                theme: theme,
                                metrics: metrics,
                                iconColor: text,
                                // The box around draws the underline.
                                words: wordsStyle.copyWith(
                                  color: text,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                    ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// The words and, for an external link, the outside-link icon.
  ///
  /// The last word and the icon form one unit in the text flow, so the icon
  /// never starts a line alone and follows the last line the words wrap onto.
  Widget _content({
    required StratumTheme theme,
    required StratumLinkTextMetrics metrics,
    required TextStyle words,
    required Color? iconColor,
  }) {
    if (!widget.isExternal) return _underlinedWords(widget.text, words);
    final text = widget.text.trimRight();
    final cut = text.lastIndexOf(RegExp(r'\s')) + 1;
    final tail = _ExternalTail(
      lastWord: text.substring(cut),
      words: words,
      gap: theme.space.xs5,
      iconSize: metrics.iconSize,
      iconColor: iconColor,
    );
    if (cut == 0) return tail;
    return MetaData(
      metaData: LinkUnderlinePart.words,
      child: Text.rich(
        style: words,
        TextSpan(
          children: [
            TextSpan(text: text.substring(0, cut)),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              // The paragraph scales a placeholder by the text scale when it
              // paints, so the unit reads no scale of its own.
              child: MediaQuery.withNoTextScaling(child: tail),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inWidth(Widget child) {
    final width = widget.width;
    if (width == null) return child;
    return ContainerLayout(
      style: WidgetStyle(width: width),
      child: child,
    );
  }

  /// What a screen reader reads: the words, then the external label on its
  /// own line for an external link.
  String _label(BuildContext context) {
    final words = widget.semanticLabel ?? widget.text;
    if (!widget.isExternal) return words;
    final external =
        widget.externalLabel ?? builtInLabelsOf(context).externalLinkLabel;
    return '$words\n$external';
  }

  /// A disabled link keeps the idle underline, whatever state is forced.
  ///
  /// [ink] is the content color of the media plate around the link: it stands
  /// in for the link color, and its underline is whole.
  _Look _look(
    Set<WidgetState> states,
    StratumColorTokens colors, {
    required Color? ink,
    required bool disabled,
  }) {
    final custom = widget.style?.color;
    // Named, so the color tween holds no instance of the plate's own, which
    // turns into the color around the plate once the plate's color ends.
    final text = MediaPlateInk.named(custom ?? ink ?? colors.text.color.blue);
    final isPressed = !disabled && states.contains(WidgetState.pressed);
    final isHovered = !disabled && states.contains(WidgetState.hovered);
    final double opacity;
    if (ink != null || isPressed) {
      opacity = _pressedUnderline;
    } else {
      opacity = isHovered ? _hoveredUnderline : _idleUnderline;
    }
    return (
      text: text,
      underline:
          widget.style?.underlineColor ??
          text.withValues(alpha: text.a * opacity),
      isThick: ink != null && (isPressed || isHovered),
    );
  }

  TextStyle _wordsStyle(BuildContext context, StratumLinkTextMetrics metrics) =>
      widget.inlineStyle ??
      StratumTextStyle.body
          .size(metrics.textSize.value)
          .colorPrimary
          .build(context);
}

/// Keeps Space from pressing a link: the ink well treats it as an activation
/// key, and its handler sits above the link's focus node, so pass this as that
/// node's `onKeyEvent`. It runs the first enabled
/// intent the ambient shortcuts bind to Space besides activation, so a
/// web page scrolls a page, and otherwise stops the key, so a platform
/// whose Space only activates leaves the page still.
KeyEventResult linkSpaceKey(BuildContext context, KeyEvent event) {
  if (event.logicalKey != LogicalKeyboardKey.space) {
    return KeyEventResult.ignored;
  }
  if (event is KeyUpEvent) return KeyEventResult.skipRemainingHandlers;
  for (final intent in _spaceIntents(context, event)) {
    final run = Actions.handler(context, intent);
    if (run == null) continue;
    run();
    return KeyEventResult.handled;
  }
  return KeyEventResult.skipRemainingHandlers;
}

/// The intents the nearest `Shortcuts` above the link that binds [event]
/// to something besides activation maps it to, in the order they apply.
///
/// Flutter has no `Shortcuts.of`, so this walks the ancestors and asks
/// each `Shortcuts` widget's own map.
List<Intent> _spaceIntents(BuildContext context, KeyEvent event) {
  var found = const <Intent>[];
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is! Shortcuts) return true;
    for (final MapEntry(key: activator, value: intent)
        in widget.shortcuts.entries) {
      if (!activator.accepts(event, HardwareKeyboard.instance)) continue;
      found = _withoutActivation(intent);
      // A binding that only activates falls through to the next one out,
      // as the shortcut manager does when no action takes the key.
      return found.isEmpty;
    }
    return true;
  });
  return found;
}

List<Intent> _withoutActivation(Intent bound) {
  final candidates = switch (bound) {
    PrioritizedIntents(:final orderedIntents) => orderedIntents,
    _ => [bound],
  };
  return [
    for (final intent in candidates)
      if (intent is! ActivateIntent && intent is! ButtonActivateIntent) intent,
  ];
}

/// [words] as text the underline runs under.
Widget _underlinedWords(String words, TextStyle style) => MetaData(
  metaData: LinkUnderlinePart.words,
  child: Text(words, style: style),
);

/// The last word of an external link, the gap, and the outside-link icon, one
/// unit that never breaks across lines.
class _ExternalTail extends StatelessWidget {
  const new({
    required this.lastWord,
    required this.words,
    required this.gap,
    required this.iconSize,
    required this.iconColor,
  });

  final String lastWord;
  final TextStyle words;
  final double gap;
  final double iconSize;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final line = TextPainter(
      text: TextSpan(text: lastWord, style: words),
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout();
    final height = line.height;
    line.dispose();
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      // A last word that wraps leaves the icon on its last line.
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(child: _underlinedWords(lastWord, words)),
        MetaData(
          metaData: LinkUnderlinePart.trailing,
          child: SizedBox(
            width: gap + scaler.scale(iconSize),
            height: height,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Icon(
                PhosphorIconsRegular.arrowSquareOut,
                size: iconSize,
                applyTextScaling: true,
                color: iconColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
