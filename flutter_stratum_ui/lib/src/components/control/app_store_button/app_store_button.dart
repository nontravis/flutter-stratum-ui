/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/app_store_button/stratum_app_store_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_app_store.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_logo/stratum_artwork.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/brand_artwork.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/generated/stratum_store_badges.g.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Opens an app's listing in a store, drawing the store's download badge.
///
/// Draws the Figma AppStoreButton: the badge of one [StratumAppStore] in the
/// brand look or the outline look, at the three heights (40, 48, and 56)
/// [StratumAppStoreButtonMetrics] holds. The width follows the artwork's
/// aspect at the drawn height, so a [customHeight] scales the badge and never
/// stretches it. The artwork never changes on hover or press; keyboard focus
/// draws the focus ring outside the badge and the pointer shows the hand
/// cursor. A tap, Enter, or Space runs [onPressed] through the tap surface of
/// [StratumInkWell], which grows the target to the platform minimum around
/// the drawn badge; the button opens no link itself. A tight parent width
/// centers the badge and never stretches it.
///
/// ## Use when
///
/// - A page footer, onboarding screen, or marketing page sends people to the
///   app's listing in a store
///
/// ## Don't use when
///
/// - The action is not a store link; use [StratumButton] instead
/// - The badge must show a state such as busy; this button draws none
///
/// ## Accessibility
///
/// - Reads as one link node named by [semanticLabel], else the badge's own
///   words, in every app language
/// - Hides the artwork from the screen reader so the name is read once
/// - With a null [onPressed], reads as disabled and runs nothing
/// - Takes the keyboard focus ring and a Tab stop from the tap surface
/// - Draws nothing that moves, so reduced motion changes nothing
class StratumAppStoreButton extends StratumStatelessWidget {
  const new({
    super.key,
    required this.store,
    this.semanticLabel,
    this.style = StratumAppStoreBadgeStyle.brand,
    super.size,
    super.customHeight,
    bool disabled = false,
    super.themeMode,
    required this.onPressed,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumAppStoreButton.semanticLabel must not be empty; pass null '
         "to name the link by the badge's words.",
       ),
       super(disabled: disabled || onPressed == null);

  /// The store whose badge the button draws.
  final StratumAppStore store;

  /// What a screen reader reads as the link's name in place of the badge's
  /// words; null reads the words. Must not be empty: a debug build asserts.
  final String? semanticLabel;

  /// The look of the badge: the store's own colors or the theme's outline.
  final StratumAppStoreBadgeStyle style;

  /// Runs on a tap, Enter, or Space; null disables the button.
  final VoidCallback? onPressed;

  /// This badge's own height over the step's; null draws the step. A
  /// [customHeight] wins over its height.
  final StratumAppStoreButtonMetrics? metrics;

  @override
  Widget build(BuildContext context) {
    final tokens = StratumTheme.of(context, themeMode: themeMode);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumAppStoreButtonMetrics.of(step).height,
      steps: const [WidgetSize.medium, WidgetSize.large, WidgetSize.huge],
    );
    final height =
        fit.height ??
        (metrics ?? StratumAppStoreButtonMetrics.of(fit.step)).height;
    final width = height * _aspectOf(store);
    final radius = BorderRadius.circular(tokens.radius.md);
    final brand = style == StratumAppStoreBadgeStyle.brand;
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: MediaRingScope(
        child: StratumInkWell(
          onTap: disabled ? null : onPressed,
          disabled: disabled,
          borderRadius: radius,
          disabledPressAnimation: true,
          mouseCursor: SystemMouseCursors.click,
          themeMode: themeMode,
          semantics: SemanticsProperties(
            link: true,
            label:
                semanticLabel ?? _badgeLabel(builtInLabelsOf(context), store),
            // The surface reports the enabled state only with a callback set.
            enabled: disabled ? false : null,
          ),
          child: StackLayout(
            style: WidgetStyle(width: width, height: height),
            clipBehavior: Clip.none,
            children: [
              BrandArtwork(
                layers: _layersOf(store, style, tokens),
                width: width,
                height: height,
              ),
              Positioned.fill(
                child: ContainerLayout(
                  style: WidgetStyle(
                    borderRadius: radius,
                    border: Border.all(
                      color: brand
                          ? tokens.color.border.defaults.inverse
                          : tokens.color.icon.defaults.primary,
                      width: tokens.border.md,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The width over the height of the badge of [store], from the Figma set at
/// its medium height of 40 px.
double _aspectOf(StratumAppStore store) =>
    switch (store) {
      StratumAppStore.googlePlay => 135,
      StratumAppStore.appStore => 120,
      StratumAppStore.macAppStore => 156,
      StratumAppStore.galaxyStore => 147,
      StratumAppStore.appGallery => 133,
    } /
    40;

String _badgeLabel(StratumLabels labels, StratumAppStore store) =>
    switch (store) {
      StratumAppStore.googlePlay => labels.googlePlayBadgeLabel,
      StratumAppStore.appStore => labels.appStoreBadgeLabel,
      StratumAppStore.macAppStore => labels.macAppStoreBadgeLabel,
      StratumAppStore.galaxyStore => labels.galaxyStoreBadgeLabel,
      StratumAppStore.appGallery => labels.appGalleryBadgeLabel,
    };

/// The artwork layers of the badge, bottom first: the plate and the words
/// follow theme tokens, and a fixed layer, such as a store's own icon, keeps
/// its colors.
List<BrandArtworkLayer> _layersOf(
  StratumAppStore store,
  StratumAppStoreBadgeStyle style,
  StratumTheme tokens,
) {
  final colors = tokens.color;
  final (plate, fixed, words) = _artworkOf(store, style);
  final (plateTint, wordsTint) = switch (style) {
    StratumAppStoreBadgeStyle.brand => (
      colors.background.defaults.normalInverse,
      colors.background.defaults.normal,
    ),
    StratumAppStoreBadgeStyle.outline => (
      colors.background.control.input,
      colors.icon.defaults.primary,
    ),
  };
  return [
    (artwork: plate, tint: plateTint),
    if (fixed != null) (artwork: fixed, tint: null),
    (artwork: words, tint: wordsTint),
  ];
}

(StratumArtwork, StratumArtwork?, StratumArtwork) _artworkOf(
  StratumAppStore store,
  StratumAppStoreBadgeStyle style,
) => switch ((store, style)) {
  (StratumAppStore.googlePlay, StratumAppStoreBadgeStyle.brand) => (
    StratumStoreBadges.googlePlayBrandPlate,
    StratumStoreBadges.googlePlayBrandFixed,
    StratumStoreBadges.googlePlayBrandPrimary,
  ),
  (StratumAppStore.googlePlay, StratumAppStoreBadgeStyle.outline) => (
    StratumStoreBadges.googlePlayOutlinePlate,
    null,
    StratumStoreBadges.googlePlayOutlinePrimary,
  ),
  (StratumAppStore.appStore, StratumAppStoreBadgeStyle.brand) => (
    StratumStoreBadges.appstoreBrandPlate,
    null,
    StratumStoreBadges.appstoreBrandPrimary,
  ),
  (StratumAppStore.appStore, StratumAppStoreBadgeStyle.outline) => (
    StratumStoreBadges.appstoreOutlinePlate,
    null,
    StratumStoreBadges.appstoreOutlinePrimary,
  ),
  (StratumAppStore.macAppStore, StratumAppStoreBadgeStyle.brand) => (
    StratumStoreBadges.macAppstoreBrandPlate,
    null,
    StratumStoreBadges.macAppstoreBrandPrimary,
  ),
  (StratumAppStore.macAppStore, StratumAppStoreBadgeStyle.outline) => (
    StratumStoreBadges.macAppstoreOutlinePlate,
    null,
    StratumStoreBadges.macAppstoreOutlinePrimary,
  ),
  (StratumAppStore.galaxyStore, StratumAppStoreBadgeStyle.brand) => (
    StratumStoreBadges.galaxyStoreBrandPlate,
    StratumStoreBadges.galaxyStoreBrandFixed,
    StratumStoreBadges.galaxyStoreBrandPrimary,
  ),
  (StratumAppStore.galaxyStore, StratumAppStoreBadgeStyle.outline) => (
    StratumStoreBadges.galaxyStoreOutlinePlate,
    null,
    StratumStoreBadges.galaxyStoreOutlinePrimary,
  ),
  (StratumAppStore.appGallery, StratumAppStoreBadgeStyle.brand) => (
    StratumStoreBadges.appgalleryBrandPlate,
    StratumStoreBadges.appgalleryBrandFixed,
    StratumStoreBadges.appgalleryBrandPrimary,
  ),
  (StratumAppStore.appGallery, StratumAppStoreBadgeStyle.outline) => (
    StratumStoreBadges.appgalleryOutlinePlate,
    null,
    StratumStoreBadges.appgalleryOutlinePrimary,
  ),
};
