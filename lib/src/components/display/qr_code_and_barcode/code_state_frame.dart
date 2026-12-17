import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Internal. The look a code takes, in the order the states win.
enum CodeLook { loading, error, expired, code }

/// Internal. Picks the look when several states apply: loading wins over
/// error, error over expired, and expired over the plain code.
CodeLook codeLookOf({
  required bool loading,
  required bool fits,
  required bool expired,
}) {
  if (loading) return CodeLook.loading;
  if (!fits) return CodeLook.error;
  if (expired) return CodeLook.expired;
  return CodeLook.code;
}

/// Internal. Frames a code's glyph in the loading, error, and expired looks
/// both code widgets share, and crossfades between them.
///
/// The box is [glyphSize], shrunk with its aspect ratio kept into a parent
/// with less room, and grows taller when a state's content does not fit; the
/// content never shrinks. With [fillWidth] it is as wide as the parent and
/// [glyphSize] high instead. A state's icon, text, and Refresh button draw
/// under the light theme mode, since they sit on the code's white card.
///
/// A screen reader meets one image node named [label], then [shownText] in
/// the code look or the state's text in the error and expired looks; the
/// glyph and the state text add no node of their own, and the Refresh button
/// stays its own node. A look that turns to expired announces the expired text
/// once.
class CodeStateFrame extends StatelessWidget {
  const new({
    super.key,
    required this.glyph,
    required this.glyphSize,
    required this.look,
    required this.label,
    this.shownText,
    this.fillWidth = false,
    this.placeholderSizer,
    this.expiredText,
    this.refreshLabel,
    this.errorText,
    this.onRefreshPressed,
  });

  /// The drawn code, shown in the code look and dimmed in the expired look.
  final Widget glyph;

  /// The glyph's size and the aspect ratio it keeps in a parent with less room;
  /// with [fillWidth], the width where the parent sets none and the height of
  /// the error box and the skeleton.
  final Size glyphSize;

  /// Which look the frame shows.
  final CodeLook look;

  /// What a screen reader reads for the code: the app's label, else the
  /// built-in one.
  final String label;

  /// The text a barcode shows under its bars, read after [label] in the code
  /// look; null reads the label alone.
  final String? shownText;

  /// Fills the parent's width and keeps the height, in place of scaling the
  /// box by its aspect ratio; the glyph sets its own height in the code and
  /// expired looks. The parent's width must come from a constraint the frame
  /// can read, so no layout pass measures the box.
  final bool fillWidth;

  /// An invisible copy of the glyph's layout that sets the height of the
  /// skeleton and the error box, so a glyph taller than [glyphSize] keeps its
  /// height through the looks; null sizes them by [glyphSize].
  final Widget? placeholderSizer;

  /// Replaces the built-in expired text; null reads the built-in one.
  final String? expiredText;

  /// Replaces the built-in Refresh label; null reads the built-in one.
  final String? refreshLabel;

  /// Replaces the built-in error text; null reads the built-in one.
  final String? errorText;

  /// Runs on Refresh; null draws no button.
  final VoidCallback? onRefreshPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final duration = context.reducesMotion
        ? Duration.zero
        : theme.animation.normal.duration ?? Duration.zero;
    return _ExpiryAnnouncer(
      look: look,
      text: _expiredTextOf(context),
      child: Semantics(
        container: true,
        image: true,
        label: _nameOf(context),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: fillWidth ? double.infinity : glyphSize.width,
          ),
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: Curves.easeInOutSine,
            switchOutCurve: Curves.easeInOutSine,
            transitionBuilder: _fade,
            layoutBuilder: _inertWhileLeaving,
            child: KeyedSubtree(
              key: ValueKey(look),
              child: _lookOf(context, theme),
            ),
          ),
        ),
      ),
    );
  }

  String _expiredTextOf(BuildContext context) =>
      expiredText ?? builtInLabelsOf(context).codeExpiredText;

  String _errorTextOf(BuildContext context) =>
      errorText ?? builtInLabelsOf(context).codeErrorText;

  /// [label], then the text the current look reads after it: [shownText] in
  /// the code look, the state's text in the error look, and both in the
  /// expired look, where the glyph still shows dimmed. A blank [shownText]
  /// adds nothing to the name.
  String _nameOf(BuildContext context) {
    final shown = shownText;
    final spoken = shown != null && shown.trim().isNotEmpty ? shown : null;
    final parts = switch (look) {
      CodeLook.loading => const <String>[],
      CodeLook.code => [?spoken],
      CodeLook.error => [_errorTextOf(context)],
      CodeLook.expired => [?spoken, _expiredTextOf(context)],
    };
    return [label, ...parts].join(', ');
  }

  /// A plain fade. It sets no key, so the switcher's own per-change key keeps
  /// every entry unique, even a look that returns while its last copy fades.
  static Widget _fade(Widget child, Animation<double> animation) =>
      FadeTransition(opacity: animation, child: child);

  /// Stacks the fading looks, and makes a leaving one inert: it takes no tap,
  /// no focus, and no screen-reader node while it fades.
  static Widget _inertWhileLeaving(Widget? current, List<Widget> previous) =>
      Stack(
        alignment: Alignment.center,
        children: [
          for (final leaving in previous)
            IgnorePointer(
              key: leaving.key,
              child: ExcludeFocus(child: ExcludeSemantics(child: leaving)),
            ),
          ?current,
        ],
      );

  /// [child] in the glyph's box: [glyphSize] where the parent has room, else
  /// the largest box of its aspect ratio that fits.
  Widget _glyphBox(Widget child) => fillWidth
      ? _fillingWidth(child)
      : AspectRatio(
          aspectRatio: glyphSize.aspectRatio,
          child: SizedBox.fromSize(size: glyphSize, child: child),
        );

  /// [child] in the glyph's box where the look has no glyph of its own; with
  /// [fillWidth], the box is [placeholderSizer]'s height, else [glyphSize]'s.
  Widget _placeholderBox(Widget child) {
    final sizer = placeholderSizer;
    if (!fillWidth) return _glyphBox(child);
    return _glyphBox(
      sizer == null
          ? SizedBox(height: glyphSize.height, child: child)
          : Stack(
              children: [
                sizer,
                Positioned.fill(child: child),
              ],
            ),
    );
  }

  /// [child] at the parent's width, or at [glyphSize]'s width where the
  /// parent sets none; the width limit is a constraint, so no layout pass
  /// measures the box, which also keeps it valid in an [IntrinsicWidth].
  Widget _fillingWidth(Widget child) => LimitedBox(
    maxWidth: glyphSize.width,
    child: SizedBox(width: double.infinity, child: child),
  );

  /// A state's content: [glyphSize]'s width, or the box's width with
  /// [fillWidth].
  Widget _content({
    required IconData icon,
    required String text,
    String? refreshLabel,
    VoidCallback? onRefreshPressed,
  }) {
    final content = _StateContent(
      width: fillWidth ? null : glyphSize.width,
      icon: icon,
      text: text,
      refreshLabel: refreshLabel,
      onRefreshPressed: onRefreshPressed,
    );
    return fillWidth
        ? LimitedBox(maxWidth: glyphSize.width, child: content)
        : content;
  }

  Widget _lookOf(BuildContext context, StratumTheme theme) {
    return switch (look) {
      CodeLook.loading => _placeholderBox(
        const StratumSquareSkeleton(themeMode: ThemeMode.light),
      ),
      CodeLook.code => _glyphBox(ExcludeSemantics(child: glyph)),
      CodeLook.error => Stack(
        alignment: Alignment.center,
        children: [
          _placeholderBox(const SizedBox.shrink()),
          _content(
            icon: PhosphorIconsRegular.warningCircle,
            text: _errorTextOf(context),
          ),
        ],
      ),
      CodeLook.expired => Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: theme.data.opacity.disabled,
            child: _glyphBox(ExcludeSemantics(child: glyph)),
          ),
          _content(
            icon: PhosphorIconsRegular.clockCountdown,
            text: _expiredTextOf(context),
            refreshLabel:
                refreshLabel ?? builtInLabelsOf(context).codeRefreshLabel,
            onRefreshPressed: onRefreshPressed,
          ),
        ],
      ),
    };
  }
}

/// An icon, a wrapping text, and an optional Refresh button, centered on an
/// opaque light-mode backing and drawn under the light theme mode, so the
/// content never lands on the dimmed modules.
class _StateContent extends StatelessWidget {
  const new({
    required this.width,
    required this.icon,
    required this.text,
    this.refreshLabel,
    this.onRefreshPressed,
  });

  final double? width;
  final IconData icon;
  final String text;
  final String? refreshLabel;
  final VoidCallback? onRefreshPressed;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: ThemeMode.light);
    final space = theme.space;
    final onRefreshPressed = this.onRefreshPressed;
    final refreshLabel = this.refreshLabel;
    return ContainerLayout(
      style: WidgetStyle(
        width: width,
        padding: SpaceDirectional.insetAll(space.xs2),
      ),
      // heightFactor keeps the content its own height in a loose parent,
      // where an Align with no factor fills the whole height.
      child: Align(
        heightFactor: 1,
        child: ContainerLayout(
          style: WidgetStyle(
            padding: SpaceDirectional.insetAll(space.sm),
            backgroundColor: theme.transparent.white.p100,
            borderRadius: BorderRadius.circular(theme.radius.sm),
          ),
          child: ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            gap: space.xs2,
            children: [
              ExcludeSemantics(
                child: Icon(
                  icon,
                  size: space.xl,
                  color: theme.color.icon.defaults.primary,
                ),
              ),
              ExcludeSemantics(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: StratumTextStyle.body.s14.regular.lightTheme.build(
                    context,
                  ),
                ),
              ),
              if (onRefreshPressed != null && refreshLabel != null)
                StratumButton(
                  label: refreshLabel,
                  leadingIcon: PhosphorIconsRegular.arrowClockwise,
                  style: StratumButtonStyle.outline,
                  size: WidgetSize.small,
                  themeMode: ThemeMode.light,
                  onPressed: onRefreshPressed,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Announces [text] to a screen reader once each time [look] turns to
/// expired, never on the first build and never on a rebuild that keeps the
/// look; it adds nothing to the tree.
class _ExpiryAnnouncer extends StatefulWidget {
  const new({required this.look, required this.text, required this.child});

  final CodeLook look;
  final String text;
  final Widget child;

  @override
  State<_ExpiryAnnouncer> createState() => _ExpiryAnnouncerState();
}

class _ExpiryAnnouncerState extends State<_ExpiryAnnouncer> {
  @override
  void didUpdateWidget(_ExpiryAnnouncer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.look == CodeLook.expired && oldWidget.look != CodeLook.expired) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          widget.text,
          Directionality.of(context),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
