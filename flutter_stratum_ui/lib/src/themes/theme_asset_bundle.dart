import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';

/// The bundle that serves a theme's files: the controller's overlay bundle,
/// which serves a zip-installed theme's files from memory and hands every
/// other path to the bundle `preload` read; null when no controller is above
/// [context], so the widget tree's own bundle serves them.
///
/// Internal: not exported. Every view of a theme file calls it, so a zip's
/// files and a bundled theme's files resolve one way, through the bundle
/// that parsed the theme.
AssetBundle? themeAssetBundleOf(BuildContext context) =>
    StratumThemeController.maybeOf(context)?.remoteBundle;
