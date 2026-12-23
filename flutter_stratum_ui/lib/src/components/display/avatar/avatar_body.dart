import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_look.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/ink_well/stratum_ink_well_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_initials.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The hairline border every avatar draws, in logical px.
const double _borderWidth = 1;

/// The outline of an avatar box.
enum AvatarShape {
  /// A circle, for a person.
  circle,

  /// A rounded square, for an organization, team, or bot.
  squared,
}

/// The hovered or pressed look a parent hands every avatar below it that has
/// no tap surface of its own, so a group that is one target darkens all its
/// avatars in the same frame.
///
/// An avatar with its own tap surface keeps its own state; the scope is
/// ignored there. Private to the avatar group, imported by path, never
/// through the barrel.
class AvatarStateScope extends InheritedWidget {
  const new({super.key, required super.child, required this.state});

  /// The look every inert avatar below draws.
  final FullWidgetState state;

  /// The state the nearest scope above [context] holds, null with none;
  /// depends on the scope, so an avatar repaints when it changes.
  static FullWidgetState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AvatarStateScope>()?.state;

  @override
  bool updateShouldNotify(AvatarStateScope oldWidget) =>
      state != oldWidget.state;
}

/// Draws the box that `StratumCircleAvatar` and `StratumSquaredAvatar` share:
/// the picture, else the initials, else the person icon, at a fixed side.
///
/// While the picture loads or after it fails, the initials show on the tint
/// of [badgeColor]; in skeleton mode the whole box is one skeleton shape, with
/// no status ring, status dot, or count badge. The avatar is one screen
/// reader node that reads the name, status, and count phrase: an image, or
/// with [onPressed] a button whose tap area is exactly the box.
/// Internal: no barrel exports this file.
class AvatarBody extends StatelessWidget {
  const new({
    super.key,
    required this.shape,
    required this.step,
    required this.side,
    required this.badgeColor,
    this.name,
    this.initials,
    this.image,
    this.statusRingColor,
    this.statusDotColor,
    this.statusLabel,
    this.badgeCount,
    this.badgeLabel,
    this.isDecorative = false,
    required this.style,
    this.state = FullWidgetState.normal,
    this.onPressed,
    this.customStyle,
    required this.metrics,
    this.counterMetrics,
    this.imageMetrics,
  });

  final AvatarShape shape;

  /// The size step whose parts the avatar draws: text style, icon, ring, dot,
  /// count mark, and radius.
  final WidgetSize step;

  /// The side of the box, the picture, and the skeleton outline.
  final double side;

  /// The lengths of the icon, ring, dot, and count marks.
  final StratumAvatarMetrics metrics;

  final StratumAvatarStyle style;
  final StratumBadgeColor badgeColor;

  final String? name;
  final String? initials;
  final ImageProvider? image;
  final StratumBadgeColor? statusRingColor;
  final ColorEnum? statusDotColor;
  final String? statusLabel;
  final int? badgeCount;
  final String? badgeLabel;

  /// Whether the avatar adds no screen reader node, for a name beside it.
  final bool isDecorative;
  final FullWidgetState state;
  final VoidCallback? onPressed;

  /// The app-wide default and the avatar's own style, already merged: its box
  /// lies over the box's look, its label color over the initials', and its
  /// icon color over the person icon's.
  final StratumChipStyle? customStyle;

  /// The lengths of the corner counter, passed on as its `metrics`.
  final StratumCounterMetrics? counterMetrics;

  /// The lengths of the picture, passed on as the image's `metrics`.
  final StratumMediaMetrics? imageMetrics;

  @override
  Widget build(BuildContext context) {
    // Checked here, not in the const constructors, which cannot trim.
    assert(
      isDecorative ||
          (statusRingColor == null && statusDotColor == null) ||
          (statusLabel?.trim().isNotEmpty ?? false),
      'A status ring or dot needs a statusLabel with a non-blank character: '
      'color alone never carries the status. A decorative avatar adds no '
      'node and needs none.',
    );
    final theme = StratumTheme.of(context);
    final radius = switch (shape) {
      AvatarShape.circle => theme.radius.full,
      AvatarShape.squared => _squaredRadiusOf(theme.radius),
    };
    final label = _label(context);
    final isSkeleton = SkeletonModeScope.isActive(context);
    final box = isSkeleton
        ? ContainerLayout(
            style: WidgetStyle(width: side, height: side),
            child: SkeletonShape(radius: radius),
          )
        : AvatarMarks(
            isCircle: shape == AvatarShape.circle,
            step: step,
            side: side,
            metrics: metrics,
            statusRingColor: statusRingColor,
            statusDotColor: statusDotColor,
            badgeCount: badgeCount,
            counterMetrics: counterMetrics,
            child: _box(context, theme, radius: radius, label: label),
          );
    // The Align loosens a tight parent, which would otherwise stretch the box
    // off its side, and shrinks to the box when the parent is loose.
    return SharedElementLook(
      borderRadius: BorderRadius.circular(radius),
      fit: BoxFit.cover,
      showsPicture:
          style == StratumAvatarStyle.image && image != null && !isSkeleton,
      carriesNestedPicture: true,
      child: _node(
        Align(widthFactor: 1, heightFactor: 1, child: box),
        label: label,
        isPressable: onPressed != null && !isSkeleton,
      ),
    );
  }

  /// Wraps [body] in the avatar's one screen reader node, read as an image;
  /// a pressable avatar's tap surface holds that node as a button instead.
  /// With [isDecorative], in no node.
  Widget _node(
    Widget body, {
    required String label,
    required bool isPressable,
  }) {
    if (isDecorative) {
      return ExcludeSemantics(child: body);
    }
    if (isPressable) return body;
    return Semantics(
      container: true,
      image: true,
      label: label,
      child: ExcludeSemantics(child: body),
    );
  }

  /// The name, the status words, and the count phrase, such as
  /// "Jane Cooper, online, 6 new"; the phrase reads the full count. An avatar
  /// with a null or blank name reads the built-in label in its place.
  String _label(BuildContext context) {
    final count = badgeCount ?? 0;
    final given = name;
    // Only a null or all-blank name falls back; an empty one passes through.
    final hasName = given != null && (given.isEmpty || given.trim().isNotEmpty);
    return [
          if (hasName) name else builtInLabelsOf(context).avatarLabel,
          statusLabel,
          if (count > 0)
            badgeLabel ?? builtInLabelsOf(context).avatarNewCountLabel(count),
        ].nonNulls
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(', ');
  }

  /// The filled box: the picture over the initials, or the initials or the
  /// person icon alone; with [onPressed], also the tap surface, which reads
  /// [label] as a button.
  Widget _box(
    BuildContext context,
    StratumTheme theme, {
    required double radius,
    required String label,
  }) {
    final colors = theme.color;
    final shown = _shownInitials();
    final picture = style == StratumAvatarStyle.image ? image : null;
    final filled = style == StratumAvatarStyle.filled && shown.isNotEmpty;
    final look = filled ? _filledLook(colors) : _subtleLook(colors);
    final borderRadius = BorderRadius.circular(radius);
    final defaults = WidgetStyle(
      width: side,
      height: side,
      backgroundColor: picture == null ? look.fill : null,
      border: Border.all(
        color: style == StratumAvatarStyle.image
            ? colors.border.control.shaded
            : look.border,
        width: _borderWidth,
      ),
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      // A tap surface would fade the box over the theme's fast level; a new
      // size, style, or color jumps, as on an avatar with no tap.
      animationStyle: AnimationStyle.noAnimation,
    );
    // Over a picture the face carries the tint itself: it leaves the tree
    // once the picture shows, so the tint never sits under the picture.
    final face = ContainerLayout(
      style: WidgetStyle(
        alignment: Alignment.center,
        backgroundColor: picture == null ? null : look.fill,
      ),
      child: shown.isEmpty
          ? Icon(
              PhosphorIconsRegular.person,
              size: metrics.icon,
              color: customStyle?.iconColor ?? look.foreground,
            )
          : Text(
              shown,
              style: _initialsStyle(theme, look).build(context),
              textScaler: TextScaler.noScaling,
              maxLines: 1,
              softWrap: false,
            ),
    );
    final content = picture == null
        ? face
        : StratumImage.decorative(
            // A new picture builds a new image, so the last picture never
            // shows under the new name while this one loads.
            key: ValueKey(picture),
            image: picture,
            placeholder: face,
            metrics: imageMetrics,
            // See-through parts of a picture show what lies behind the
            // avatar, the same for every color.
            customStyle: StratumMediaStyle(
              background: Colors.transparent,
              borderRadius: borderRadius,
            ),
          );
    final boxStyle = defaults.merge(customStyle?.box);
    final onPressed = this.onPressed;
    if (onPressed == null) {
      return ContainerLayout(
        style: boxStyle,
        child: _heldLook(context, theme, isFilled: filled, content: content),
      );
    }
    return _pressable(
      context,
      theme,
      onPressed: onPressed,
      boxStyle: boxStyle,
      label: label,
      isFilled: filled,
      content: content,
    );
  }

  /// [content] under the overlay of the state an [AvatarStateScope] above
  /// holds, fading and jumping as a pressable avatar's does; [content] alone
  /// with no scope.
  Widget _heldLook(
    BuildContext context,
    StratumTheme theme, {
    required bool isFilled,
    required Widget content,
  }) {
    final held = AvatarStateScope.maybeOf(context);
    if (held == null) return content;
    return ContainerLayout(
      style: WidgetStyle(
        foregroundColor: _overlay(
          theme.color.state,
          const InteractionState(),
          isFilled: isFilled,
          shown: held,
        ),
        animationStyle: context.reducesMotion
            ? AnimationStyle.noAnimation
            : theme.animation.fast,
      ),
      child: content,
    );
  }

  /// [content] in the box as a tap surface that reads [label] as a button,
  /// under the overlay of the avatar's look, which fades on the theme's
  /// `fast` level and jumps under reduced motion.
  Widget _pressable(
    BuildContext context,
    StratumTheme theme, {
    required VoidCallback onPressed,
    required WidgetStyle boxStyle,
    required String label,
    required bool isFilled,
    required Widget content,
  }) {
    return ContainerLayout(
      style: boxStyle,
      interaction: Interaction(
        onTap: onPressed,
        // The tap area is the box itself at every size, never grown.
        tapTargetSize: TapTargetSize.shrinkWrap,
        // The avatar paints the overlay its own look calls for.
        disabledPressAnimation: true,
        customStyle: _focusPastStatusRing(context, theme),
      ),
      semantics: label.isEmpty ? null : SemanticsProperties(label: label),
      builder: (context, interaction) => ContainerLayout(
        style: WidgetStyle(
          foregroundColor: _overlay(
            theme.color.state,
            interaction,
            isFilled: isFilled,
          ),
          animationStyle: context.reducesMotion
              ? AnimationStyle.noAnimation
              : theme.animation.fast,
        ),
        child: ExcludeSemantics(child: content),
      ),
    );
  }

  /// Moves the focus ring out past the status ring by the status ring's gap
  /// and width, so the status ring never paints over it; null with no ring.
  StratumInkWellStyle? _focusPastStatusRing(
    BuildContext context,
    StratumTheme theme,
  ) {
    if (statusRingColor == null) return null;
    final gap =
        _appFocusGap(context, theme) + metrics.ringGap + metrics.ringWidth;
    return StratumInkWellStyle(
      focus: StratumFocusBorderStyle(gap: WidgetStatePropertyAll(gap)),
    );
  }

  /// The focused outside gap the app-wide focus styles set, else the theme's.
  double _appFocusGap(BuildContext context, StratumTheme theme) {
    final appWide = focusStyleOver(
      StratumComponentDefaults.partsOf<StratumFocusBorderStyle>(
        context,
        StratumFocusBorder,
      ),
      StratumComponentDefaults.partsOf<StratumInkWellStyle>(
        context,
        StratumInkWell,
      )?.focus,
    );
    return appWide?.gap?.resolve(const {WidgetState.focused}) ??
        theme.focus.outsideGap;
  }

  /// The hover or press overlay over the box: the pointer's press or hover,
  /// else [shown], else the [state] prop's; none while disabled or at rest.
  ///
  /// A filled look takes the theme's plain overlay, a white subtle look the
  /// light reverse overlay for a dark or colored surface, and every other
  /// look the light overlay.
  Color? _overlay(
    StratumColorStateTokens s,
    InteractionState interaction, {
    required bool isFilled,
    FullWidgetState? shown,
  }) {
    if (interaction.disabled) return null;
    final look = interaction.pressed
        ? FullWidgetState.pressed
        : interaction.hovered
        ? FullWidgetState.hovered
        : shown ?? state;
    final isPressed = look == FullWidgetState.pressed;
    if (!isPressed && look != FullWidgetState.hovered) return null;
    if (isFilled) return isPressed ? s.press : s.hover;
    final isReverse =
        style != StratumAvatarStyle.image &&
        badgeColor == StratumBadgeColor.white;
    if (isReverse) return isPressed ? s.pressReverseLight : s.hoverReverseLight;
    return isPressed ? s.pressLight : s.hoverLight;
  }

  /// The given [initials], else the ones taken from [name]; empty when
  /// neither has a letter.
  String _shownInitials() {
    if (initials == '') return '';
    final given = initials?.trim() ?? '';
    if (given.isNotEmpty) return given;
    return avatarInitials(name ?? '', single: step <= WidgetSize.tiny);
  }

  /// The corner radius of a squared box: the theme's `radius.xs` at the tiny
  /// step, `radius.sm` at small, and `radius.md` from medium up.
  double _squaredRadiusOf(StratumRadiusTokens radius) => switch (step) {
    WidgetSize.extraTiny || WidgetSize.tiny => radius.xs,
    WidgetSize.small => radius.sm,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => radius.md,
  };

  /// The semi-bold text style Figma binds: header 36, 24, and 18 at the extra
  /// huge, huge, and large steps, body 14 at medium, and body 10 below; it
  /// never scales with the system text size.
  StratumTextStyle _initialsStyle(StratumTheme theme, _AvatarLook look) {
    final named = switch (step) {
      WidgetSize.extraHuge => StratumTextStyle.header.s36,
      WidgetSize.huge => StratumTextStyle.header.s24,
      WidgetSize.large => StratumTextStyle.header.s18,
      WidgetSize.medium => StratumTextStyle.body.s14,
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => StratumTextStyle.body.s10,
    };
    final style = named.semiBold
        .color(customStyle?.labelColor ?? look.foreground)
        .textScaler(TextScaler.noScaling);
    return look.shadowed ? style.shadows(theme.shadow.text) : style;
  }

  _AvatarLook _subtleLook(StratumColorTokens c) {
    final hue = badgeColor.hue;
    if (hue == null) {
      return badgeColor == StratumBadgeColor.black
          ? _AvatarLook(
              fill: c.button.shaded.normal,
              foreground: c.text.defaults.primary,
              border: c.border.control.shaded,
            )
          : _AvatarLook(
              fill: c.background.subtle.white,
              foreground: c.text.defaults.primaryOnColor,
              border: c.border.control.shadedOnColor,
            );
    }
    return _AvatarLook(
      fill: _subtleFill(c.background.subtle, hue),
      foreground: hue == ColorEnum.gray
          ? c.text.defaults.secondary
          : c.text.color[hue] ?? c.text.defaults.primary,
      border: c.border.control.shaded,
    );
  }

  _AvatarLook _filledLook(StratumColorTokens c) {
    final hue = badgeColor.hue;
    if (hue == null) {
      final black = badgeColor == StratumBadgeColor.black;
      return _AvatarLook(
        fill: black
            ? c.background.defaults.normalInverse
            : c.background.defaults.normal,
        foreground: black
            ? c.text.defaults.primaryInverse
            : c.text.defaults.primary,
        border: c.border.control.solid,
      );
    }
    return _AvatarLook(
      fill: c.background.color[hue] ?? c.background.color.brand,
      foreground: c.text.defaults.primaryOnColor,
      border: c.border.control.solid,
      shadowed: true,
    );
  }
}

/// What one style and color paint; [shadowed] draws the theme's text shadow.
class _AvatarLook {
  const new({
    required this.fill,
    required this.foreground,
    required this.border,
    this.shadowed = false,
  });

  final Color fill;
  final Color foreground;
  final Color border;
  final bool shadowed;
}

Color _subtleFill(StratumColorBackgroundSubtleTokens t, ColorEnum hue) =>
    switch (hue) {
      ColorEnum.gray => t.gray,
      ColorEnum.brand => t.brand,
      ColorEnum.blue => t.blue,
      ColorEnum.red => t.negative,
      ColorEnum.green => t.positive,
      ColorEnum.amber => t.warning,
      ColorEnum.violet => t.violet,
      ColorEnum.teal => t.teal,
      ColorEnum.orange => t.orange,
      ColorEnum.yellow => t.yellow,
      ColorEnum.lime => t.lime,
      ColorEnum.emerald => t.emerald,
      ColorEnum.cyan => t.cyan,
      ColorEnum.sky => t.sky,
      ColorEnum.indigo => t.indigo,
      ColorEnum.purple => t.purple,
      ColorEnum.fuchsia => t.fuchsia,
      ColorEnum.pink => t.pink,
      ColorEnum.rose => t.rose,
    };
