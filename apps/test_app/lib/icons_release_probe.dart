import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show
        PhosphorIconsDuotone,
        PhosphorIconsFill,
        PhosphorIconsLight,
        PhosphorIconsRegular,
        StratumDuotoneIcon,
        StratumImage,
        StratumThemeApplication,
        StratumThemeController,
        StratumToastContextExtension,
        StratumToastHost,
        StratumVideo;
import 'package:material_ui/material_ui.dart';

/// The probe this build holds, read from `--dart-define=PROBE=<probe>`.
///
/// A compile-time constant, so a release build drops the branches it does not
/// pick, and Flutter's font tree shaker never sees the glyphs of those branches.
/// A `switch` on the probe string is not folded by the release compiler, so every
/// mode's glyphs ship; keep the const-bool ternary in `main`.
const _probe = String.fromEnvironment('PROBE');
const _isNamesProbe = _probe == 'names';
const _isMediaProbe = _probe == 'media';
const _isDuotoneProbe = _probe == 'duotone';
const _isFrontOnlyProbe = _probe == 'frontonly';

/// A release-build probe of the glyphs an app ships.
///
/// Build it once per probe with `--dart-define=PROBE=<probe>`:
/// - `names` places `PhosphorIconsRegular.star`, `PhosphorIconsLight.heart`, and
///   `PhosphorIconsFill.bell`, and shows no package component that draws a
///   glyph; the fill `bell` is the one glyph named in one weight alone.
/// - `media` shows one image with a close button and one video, and names no
///   glyph.
/// - `duotone` places `PhosphorIconsDuotone.bell` alone.
/// - `frontonly` places `PhosphorIconsDuotone.wifiNone` alone, a glyph whose
///   back layer is empty.
/// - any other value, `component`, shows a notice and names no glyph.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // No wait for Google fonts: the probe must not depend on the network.
  final themeController = await StratumThemeController.preload(
    googleFontsTimeout: Duration.zero,
  );
  runApp(
    MaterialApp(
      builder: (context, child) => StratumThemeApplication.controlled(
        controller: themeController,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: Scaffold(
        body: _isNamesProbe
            ? const _NamedGlyphs()
            : _isMediaProbe
            ? const _MediaPlaceholders()
            : _isDuotoneProbe
            ? const Center(child: StratumDuotoneIcon(PhosphorIconsDuotone.bell))
            : _isFrontOnlyProbe
            ? const Center(
                child: StratumDuotoneIcon(PhosphorIconsDuotone.wifiNone),
              )
            : const _ComponentNotice(),
      ),
    ),
  );
}

class _MediaPlaceholders extends StatelessWidget {
  const _MediaPlaceholders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 120,
            child: StratumImage(
              image: null,
              semanticLabel: 'Probe image',
              onRemove: () {},
            ),
          ),
          const SizedBox(
            width: 120,
            child: StratumVideo(semanticLabel: 'Probe video'),
          ),
        ],
      ),
    );
  }
}

class _NamedGlyphs extends StatelessWidget {
  const _NamedGlyphs();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIconsRegular.star),
          Icon(PhosphorIconsLight.heart),
          Icon(PhosphorIconsFill.bell),
        ],
      ),
    );
  }
}

class _ComponentNotice extends StatelessWidget {
  const _ComponentNotice();

  @override
  Widget build(BuildContext context) {
    return StratumToastHost(child: const _NoticeSource());
  }
}

class _NoticeSource extends StatefulWidget {
  const _NoticeSource();

  @override
  State<_NoticeSource> createState() => _NoticeSourceState();
}

class _NoticeSourceState extends State<_NoticeSource> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.showToast(message: 'Saved');
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
