import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The hairline border every subtle or filled tile draws, in logical px.
const double _borderWidth = 1;

/// The emoji text color: the platform emoji font paints its own palette.
const Color _emojiColor = Color(0xFF000000);

/// The color emoji family the emoji resolves through first, so a symbol the
/// theme's text font also maps, such as the heart, never draws as a flat text
/// glyph. A platform without it takes the next family, then its own fallback.
const String _emojiFamily = 'Apple Color Emoji';

const List<String> _emojiFallback = ['Noto Color Emoji', 'Segoe UI Emoji'];

/// Shows a glyph, an emoji, or a short code in a sized, styled tile.
///
/// It leads a list or menu row, or stands in for a country where a real flag
/// is not wanted. The box keeps the side of its step, or of [customSize],
/// whatever its parent or the text scale.
///
/// ## Use when
///
/// - Leading a list or menu row with a small visual before its label
/// - A glyph needs a tinted or filled tile to stand out, such as a settings
///   category
///
/// ## Don't use when
///
/// - A bare glyph sits next to text; place the glyph alone
///
/// ## Accessibility
///
/// - The glyph is never read on its own; [label] stands for the tile
/// - [StratumIcon.decorative] adds no node, for a row that already names it
/// - The tile takes no tap, focus, or hover; the row that holds it owns them
class StratumIcon extends StratumStatelessWidget {
  const new({
    super.key,
    required this.content,
    required String this.label,
    this.style = StratumIconStyle.ghost,
    super.size,
    this.customSize,
    this.customStyle,
    this.metrics,
  }) : assert(
         label != '',
         'StratumIcon.label must not be empty;'
         ' use StratumIcon.decorative for an unnamed tile.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// Places an icon that adds nothing a screen reader needs, such as the lead
  /// of a row whose label already names it; screen readers skip it.
  const new decorative({
    super.key,
    required this.content,
    this.style = StratumIconStyle.ghost,
    super.size,
    this.customSize,
    this.customStyle,
    this.metrics,
  }) : label = null,
       super(customWidth: customSize, customHeight: customSize);

  /// What the tile shows.
  final StratumIconContent content;

  /// The tile's screen-reader name; null for the decorative form.
  final String? label;

  /// The box: no fill, a brand tint, or a solid brand fill.
  final StratumIconStyle style;

  /// The side in logical px of both axes; null draws the step. The content
  /// takes the largest step that fits it.
  final double? customSize;

  /// This icon's own look over the theme's; avatar content ignores it.
  final StratumIconCustomStyle? customStyle;

  /// This icon's own lengths over the step's; null draws the step.
  final StratumIconMetrics? metrics;

  @override
  bool get contributesSemantics => label != null;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final box = resolveBoxSize(
      context,
      boxOf: (step) => StratumIconMetrics.of(step).side,
      steps: StratumIconMetrics.drawnSteps,
      square: true,
    );
    final size = box.step;
    final step = metrics ?? StratumIconMetrics.of(size);
    final side = box.height ?? step.side;
    // The avatar paints its own look, so its box stays bare under every style.
    final isTile =
        style != StratumIconStyle.ghost &&
        switch (content) {
          StratumIconGlyph() || StratumIconEmoji() => true,
          StratumIconSquareAvatar() || StratumIconCircleAvatar() => false,
        };
    final tile = ContainerLayout(
      style: WidgetStyle(
        width: side,
        height: side,
        alignment: Alignment.center,
        padding: isTile ? EdgeInsetsDirectional.all(step.padding) : null,
        backgroundColor: isTile ? _background(theme) : null,
        border: isTile
            ? Border.all(color: _borderColor(theme), width: _borderWidth)
            : null,
        borderRadius: isTile ? _radius(theme, size) : null,
      ),
      child: switch (content) {
        StratumIconGlyph(:final icon, :final filled) => Icon(
          isTile ? filled ?? icon : icon,
          size: isTile ? step.tileGlyph : side,
          color: _foreground(theme),
        ),
        // An emoji font may draw wider than its size; shrink it into the box
        // rather than overflow the padding and border.
        StratumIconEmoji(:final emoji) => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            emoji,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: _emojiFamily,
              fontFamilyFallback: _emojiFallback,
              fontSize: isTile ? step.tileEmoji : step.ghostEmoji,
              fontWeight: FontWeight.w600,
              height: 1,
              color: _emojiColor,
            ),
          ),
        ),
        StratumIconSquareAvatar(:final initials, :final image, :final color) =>
          StratumSquaredAvatar.decorative(
            initials: _avatarInitials(initials, size),
            image: image,
            style: _avatarStyle(image),
            color: color,
            size: _avatarStep(size),
            metrics: _avatarMetrics(size, side),
          ),
        StratumIconCircleAvatar(:final initials, :final image, :final color) =>
          StratumCircleAvatar.decorative(
            initials: _avatarInitials(initials, size),
            image: image,
            style: _avatarStyle(image),
            color: color,
            size: _avatarStep(size),
            metrics: _avatarMetrics(size, side),
          ),
      },
    );
    final name = label;
    // One node stands for the tile; its glyph, emoji, and initials stay out.
    final node = name == null
        ? ExcludeSemantics(child: tile)
        : Semantics(
            container: true,
            image: true,
            label: name,
            excludeSemantics: true,
            child: tile,
          );
    // The Align loosens a tight parent, which would otherwise stretch the box
    // off its side, and shrinks to the box when the parent is loose; outside
    // the node, so the node still covers exactly the box.
    return Align(widthFactor: 1, heightFactor: 1, child: node);
  }

  /// The avatar step whose initials style Figma draws at the tile step [size];
  /// the tile's side alone sets the box, so an avatar step never has to fit it.
  WidgetSize _avatarStep(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => WidgetSize.tiny,
    WidgetSize.medium => WidgetSize.small,
    WidgetSize.large => WidgetSize.medium,
    WidgetSize.huge => WidgetSize.large,
    WidgetSize.extraHuge => WidgetSize.huge,
  };

  /// The initials an avatar draws at the tile step [size].
  String _avatarInitials(String initials, WidgetSize size) =>
      _cutsInitials(size) ? firstGrapheme(initials) : initials;

  /// The picture when [image] is given, else the initials on the tile style's
  /// fill: solid under filled, tinted under ghost and subtle.
  StratumAvatarStyle _avatarStyle(ImageProvider? image) => switch (image) {
    null when style == StratumIconStyle.filled => StratumAvatarStyle.filled,
    null => StratumAvatarStyle.subtle,
    _ => StratumAvatarStyle.image,
  };

  /// The avatar step's lengths with the tile's [side], which alone sets the
  /// box.
  StratumAvatarMetrics _avatarMetrics(WidgetSize size, double side) =>
      StratumAvatarMetrics.of(_avatarStep(size)).copyWith(side: side);

  /// The first grapheme of [initials]; the empty string stays empty, so a
  /// release build, where the content's assert is stripped, keeps it as given.
  @visibleForTesting
  static String firstGrapheme(String initials) =>
      initials.characters.take(1).toString();

  /// Whether [size] draws the tiny or small step, where an avatar's code is
  /// one grapheme.
  bool _cutsInitials(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => true,
    _ => false,
  };

  /// The tile's fill; a ghost icon has none, whatever [customStyle] holds.
  Color? _background(StratumTheme theme) => switch (style) {
    StratumIconStyle.ghost => null,
    StratumIconStyle.subtle =>
      customStyle?.background ?? theme.color.background.subtle.brand,
    StratumIconStyle.filled =>
      customStyle?.background ?? theme.color.background.color.brand,
  };

  Color _foreground(StratumTheme theme) =>
      customStyle?.foreground ??
      switch (style) {
        StratumIconStyle.ghost => theme.color.icon.defaults.primary,
        StratumIconStyle.subtle => theme.color.text.color.brand,
        StratumIconStyle.filled => theme.color.icon.defaults.primaryOnColor,
      };

  Color _borderColor(StratumTheme theme) =>
      customStyle?.borderColor ?? theme.color.border.control.shaded;

  /// The theme's `radius.xs` at the tiny and small steps, `radius.sm` at
  /// medium and large, `radius.lg` at huge, and `radius.2xl` at extra huge;
  /// extra tiny takes the tiny step's.
  BorderRadiusGeometry _radius(StratumTheme theme, WidgetSize size) =>
      customStyle?.radius ??
      BorderRadius.circular(switch (size) {
        WidgetSize.extraTiny ||
        WidgetSize.tiny ||
        WidgetSize.small => theme.radius.xs,
        WidgetSize.medium || WidgetSize.large => theme.radius.sm,
        WidgetSize.huge => theme.radius.lg,
        WidgetSize.extraHuge => theme.radius.xl2,
      });
}
