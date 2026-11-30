import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show
        StratumIcons,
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

/// A release-build probe of the glyphs an app ships.
///
/// Build it once per probe with `--dart-define=PROBE=<probe>`:
/// - `names` places `StratumIcons.star`, `StratumIcons.heartLight`, and
///   `StratumIcons.bellFill`, and shows no package component that draws a
///   glyph; `bellFill` is the one glyph named in one weight alone.
/// - `media` shows one image with a close button and one video, and names no
///   glyph.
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
          Icon(StratumIcons.star),
          Icon(StratumIcons.heartLight),
          Icon(StratumIcons.bellFill),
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
