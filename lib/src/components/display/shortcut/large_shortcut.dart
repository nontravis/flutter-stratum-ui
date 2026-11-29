import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// Shows a keyboard shortcut as large key caps, for moments when learning
/// the shortcut is the main point.
///
/// Each modifier cap shows its glyph above its word, such as "command"; a
/// character cap shows its character. [showBackground] draws the plate
/// behind the caps, and [darkKeys] draws black caps with white text. With
/// [pressesOnKey] each cap sinks while its hardware key is down.
///
/// ## Use when
///
/// - An onboarding step, empty state, or feature callout introduces a
///   shortcut
/// - A shortcut reference panel lists combinations for users to memorize
///
/// ## Don't use when
///
/// - The combination sits beside an action label, as in a menu item or
///   table cell; use [StratumShortcutGroup] instead
/// - One key cap is needed to build your own layout; use [StratumShortcut]
///   instead
///
/// ## Content
///
/// - Keep the combination to five keys or fewer, so it stays readable at a
///   glance
/// - Pair it with text that names the action, such as "Search everything"
///
/// ## Accessibility
///
/// - Reads one phrase of the key names joined by spaces, such as
///   "Command K"; [semanticLabel] replaces it, and a key's own label
///   replaces its name; the pressed look is never announced
/// - The caps are display-only: they take no focus and no tap
/// - Never handles a key event: the app's shortcuts and a focused field get
///   every key while the caps listen
class StratumLargeShortcut extends StratumStatefulWidget {
  const new({
    super.key,
    required this.keys,
    this.showBackground = true,
    this.darkKeys = false,
    this.pressesOnKey = false,
    this.semanticLabel,
    this.customStyle,
  });

  /// The keys, one cap each, in reading order; must not be empty.
  final List<StratumKey> keys;

  /// True, the default: the plate is drawn behind the caps.
  final bool showBackground;

  /// True: black caps with white text; the app's theme mode never picks
  /// this look.
  final bool darkKeys;

  /// True: each cap sinks while its hardware key is down. False, the
  /// default, adds no keyboard handler.
  final bool pressesOnKey;

  /// What a screen reader reads in place of the joined key names.
  final String? semanticLabel;

  /// Laid over the plate, or over the bare row of caps without
  /// [showBackground]; the caps keep the theme look.
  final WidgetStyle? customStyle;

  @override
  State<StratumLargeShortcut> createState() => _StratumLargeShortcutState();
}

class _StratumLargeShortcutState extends State<StratumLargeShortcut> {
  /// Whether each key's hardware key is down, in [StratumLargeShortcut.keys]
  /// order, while [StratumLargeShortcut.pressesOnKey] is true.
  List<bool> _keysDown = const [];

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    if (widget.pressesOnKey) _listen();
  }

  @override
  void didUpdateWidget(StratumLargeShortcut oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pressesOnKey != oldWidget.pressesOnKey) {
      if (widget.pressesOnKey) {
        _listen();
      } else {
        PressedKeySource.instance.removeListener(_onKeysChanged);
        _keysDown = const [];
      }
    } else if (!listEquals(widget.keys, oldWidget.keys)) {
      _keysDown = _readKeysDown();
    }
  }

  @override
  void dispose() {
    if (widget.pressesOnKey) {
      PressedKeySource.instance.removeListener(_onKeysChanged);
    }
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final keys = widget.keys;
    assert(keys.isNotEmpty, 'StratumLargeShortcut needs at least one key.');
    if (keys.isEmpty) return const ContainerLayout();
    // The tokens of the theme resolveTheme reads, with its space and radius
    // resolved for the window size.
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final size = widget.resolveDefaultSize(context);
    final labels = builtInLabelsOf(context);
    return Semantics(
      container: true,
      label:
          widget.semanticLabel ??
          keys.map((key) => key.spokenName(labels)).join(' '),
      child: ExcludeSemantics(
        child: ShortcutTextScale(
          child: ContainerLayout(
            style: widget.resolveStyle(
              context,
              widget.showBackground ? _plate(theme, size) : const WidgetStyle(),
              widget.customStyle,
            ),
            // Caps that do not fit the width wrap onto the next line, as
            // text does, rather than shrink below their drawn size.
            child: WrapLayout(
              gap: theme.space.xs2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (index, key) in keys.indexed)
                  _LargeCap(
                    keyboardKey: key,
                    theme: theme,
                    size: size,
                    isDown: index < _keysDown.length && _keysDown[index],
                    darkKeys: widget.darkKeys,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The plate's theme look: insets as drawn around the caps, less the
  /// caps' depth below them, which their own margin already holds; none
  /// below when the depth exceeds the inset.
  WidgetStyle _plate(StratumTheme theme, WidgetSize size) {
    final side = theme.space.xs2;
    final vertical = theme.space.xs;
    final depth = theme.component.largeShortcut.depth(size);
    return WidgetStyle(
      padding: SpaceDirectional.insetOnly(
        start: side,
        top: vertical,
        end: side,
        bottom: math.max(0, vertical - depth),
      ),
      backgroundColor: theme.color.background.defaults.surfaceLight,
      border: Border.all(
        color: theme.color.border.defaults.normal,
        width: theme.border.sm,
      ),
      borderRadius: BorderRadius.circular(theme.radius.xl),
    );
  }

  // MARK: - Keys

  void _listen() {
    _keysDown = _readKeysDown();
    PressedKeySource.instance.addListener(_onKeysChanged);
  }

  List<bool> _readKeysDown() {
    if (!widget.pressesOnKey) return const [];
    final down = PressedKeySource.instance.value;
    return [for (final key in widget.keys) key.isDownIn(down)];
  }

  /// Rebuilds only when one of this shortcut's own keys flips, since the
  /// source notifies on a change to any key.
  void _onKeysChanged() {
    final keysDown = _readKeysDown();
    if (!listEquals(keysDown, _keysDown)) {
      setState(() => _keysDown = keysDown);
    }
  }
}

/// One large key cap: a modifier's glyph over its word, or a character.
///
/// It stands on its depth and, while [isDown], sinks the whole decorated
/// cap by it and drops its shadow.
class _LargeCap extends StatelessWidget {
  const new({
    required this.keyboardKey,
    required this.theme,
    required this.size,
    required this.isDown,
    required this.darkKeys,
  });

  /// The modifier keys, each without a label.
  static const _shift = StratumKey.shift();
  static const _control = StratumKey.control();
  static const _option = StratumKey.option();
  static const _command = StratumKey.command();

  final StratumKey keyboardKey;
  final StratumTheme theme;
  final WidgetSize size;
  final bool isDown;
  final bool darkKeys;

  /// The key without its label, which only changes the cap's text.
  StratumKey get _bareKey => keyboardKey.copyWith(label: null);

  /// The cap's drawn minimum width; null for a character cap, which hugs
  /// its character.
  double? get _minWidth {
    final ladders = theme.component.largeShortcut;
    return switch (_bareKey) {
      _shift => ladders.shiftMinWidth(size),
      _control => ladders.controlMinWidth(size),
      _option => ladders.optionMinWidth(size),
      _command => ladders.commandMinWidth(size),
      _ => null,
    };
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final minWidth = _minWidth;
    final isModifier = minWidth != null;
    return ContainerLayout(
      style: _style(minWidth, isModifier: isModifier),
      child: isModifier ? _modifierFace(context) : _characterFace(context),
    );
  }

  /// The glyph over the word; the shift cap aligns them to its start edge
  /// and the other modifiers to their end edge, as a keyboard prints them.
  ///
  /// Figma draws both at 500, a weight the theme's fonts do not load; 600
  /// is the weight they draw instead, so the cap asks for it.
  Widget _modifierFace(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: _bareKey == _shift
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.end,
    gap: theme.space.xs2,
    children: [
      Text(
        _bareKey.glyph(),
        style: _color(StratumTextStyle.body.s12.semiBold.mono).build(context),
        maxLines: 1,
        softWrap: false,
      ),
      Text(
        keyboardKey.word(builtInLabelsOf(context)),
        style: _color(StratumTextStyle.body.s12.semiBold).build(context),
        maxLines: 1,
        softWrap: false,
      ),
    ],
  );

  /// The character centered in the cap's minimum face while hugging it, as
  /// an alignment in the style would stretch the cap to its parent.
  Widget _characterFace(BuildContext context) {
    final characterSize = theme.component.largeShortcut.characterSize(size);
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        keyboardKey.glyph(),
        style: _color(StratumTextStyle.body.size(characterSize).regular.mono)
            .build(context),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }

  // MARK: - Look

  StratumTextStyle _color(StratumTextStyle text) =>
      darkKeys ? text.colorPrimaryOnColor : text.colorPrimary;

  /// The gradient, stroke, and shadow of the light or dark scheme, with the
  /// depth as margin outside them: below the cap at rest, above it pressed.
  WidgetStyle _style(double? minWidth, {required bool isModifier}) {
    final colors = theme.color;
    final keycap = colors.keycap;
    final depth = theme.component.largeShortcut.depth(size);
    final level = theme.animation.veryFast;
    return WidgetStyle(
      margin: isDown
          ? EdgeInsets.only(top: depth)
          : EdgeInsets.only(bottom: depth),
      padding: SpaceDirectional.insetSymmetric(
        horizontal: isModifier ? theme.space.xs2 : theme.space.lg,
        vertical: theme.space.xs4,
      ),
      minWidth: minWidth,
      minHeight: theme.component.largeShortcut.height(size),
      borderRadius: BorderRadius.circular(theme.radius.md),
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: darkKeys
            ? [keycap.darkTop, keycap.darkBottom]
            : [keycap.lightTop, keycap.lightBottom],
      ),
      border: Border.all(
        color: darkKeys
            ? colors.border.defaults.onColor
            : colors.border.defaults.contrast,
        width: theme.border.sm,
      ),
      dropShadow: isDown
          ? const []
          : [
              BoxShadow(
                color: darkKeys ? keycap.darkShadow : keycap.lightShadow,
                offset: Offset(0, depth),
              ),
            ],
      animationStyle: AnimationStyle(
        duration: level.duration ?? Duration.zero,
        curve: level.curve ?? Curves.easeInOutSine,
      ),
    );
  }
}
