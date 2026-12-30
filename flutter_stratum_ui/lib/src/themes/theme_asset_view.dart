import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_lottie.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_bundle.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart' show LottieBuilder;
import 'package:material_ui/material_ui.dart' hide Badge;

enum _Slot { splashScreen, loading, logo }

/// Shows an asset slot of the active theme by its kind: an image, an SVG, or
/// a Lottie animation.
///
/// Reads `StratumTheme.of(context).assets`, so a theme switch shows the new
/// theme's asset. A slot reads through the controller's overlay bundle: a
/// zip slot from its zip, every other slot from the bundle `preload` read.
/// With no controller above, it reads from [DefaultAssetBundle]. Under
/// reduced motion a Lottie asset holds a still frame, and an animated GIF or
/// WebP pauses on its first frame too, by the same `context.reducesMotion`
/// rule.
///
/// A raster slot sizes its decode from the box it is laid out in, so it
/// cannot answer an intrinsic size query: keep it out of `IntrinsicWidth` and
/// `IntrinsicHeight`.
class StratumThemeAssetView extends StatelessWidget {
  /// The `loading` slot.
  const new loading({
    super.key,
    this.placeholder = const SizedBox.shrink(),
    this.width,
    this.height,
    this.fit,
  }) : _slot = _Slot.loading;

  /// The `splash-screen` slot.
  const new splashScreen({
    super.key,
    this.placeholder = const SizedBox.shrink(),
    this.width,
    this.height,
    this.fit,
  }) : _slot = _Slot.splashScreen;

  /// The `logo` slot.
  const new logo({
    super.key,
    this.placeholder = const SizedBox.shrink(),
    this.width,
    this.height,
    this.fit,
  }) : _slot = _Slot.logo;

  final _Slot _slot;

  /// Shown when the slot is empty or its file fails to load.
  final Widget placeholder;
  final double? width;
  final double? height;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    final assets = StratumTheme.of(context).assets;
    final asset = switch (_slot) {
      _Slot.splashScreen => assets.splashScreen,
      _Slot.loading => assets.loading,
      _Slot.logo => assets.logo,
    };
    if (asset == null) return placeholder;
    final bundle = themeAssetBundleOf(context);
    return switch (asset.kind) {
      StratumAssetKind.image => TickerMode(
        // Flutter's Image already pauses an animated GIF or WebP when
        // MediaQueryData.disableAnimations is true; TickerMode.of(context)
        // folds in the platform's reduce-motion flag too, the half
        // context.reducesMotion adds.
        enabled: !context.reducesMotion,
        child: _rasterAsset(AssetImage(asset.path, bundle: bundle)),
      ),
      StratumAssetKind.svg => SvgPicture.asset(
        asset.path,
        bundle: bundle,
        width: width,
        height: height,
        fit: fit ?? BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
      StratumAssetKind.lottie => LottieBuilder(
        lottie: GuardedLottie(asset.path, bundle: bundle),
        width: width,
        height: height,
        fit: fit,
        animate: !context.reducesMotion,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    };
  }

  /// Draws [provider] through [CoverPicture]: decoded at the size it draws,
  /// on the same ladder under every fit, and kept on screen across a resize or
  /// a theme switch while the next decode lands.
  ///
  /// The size is the laid-out box, which [width] and [height] set when the
  /// parent allows; a box bounded on one side decodes that side, and only a
  /// box with no bound decodes at the file's own size.
  Widget _rasterAsset(ImageProvider provider) => SizedBox(
    width: width,
    height: height,
    child: CoverPicture(
      image: provider,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => placeholder,
    ),
  );
}
