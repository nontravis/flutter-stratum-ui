import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show
        StratumIcons,
        StratumThemeApplication,
        StratumThemeController,
        StratumToastContextExtension,
        StratumToastHost;
import 'package:material_ui/material_ui.dart';

/// Whether the build holds the `names` probe; any other value holds `component`.
///
/// A compile-time constant, so a release build drops the branch it does not
/// pick, and Flutter's font tree shaker never sees the glyphs of that branch.
const _isNamesProbe = String.fromEnvironment('PROBE') == 'names';

/// A release-build probe of the glyphs an app ships.
///
/// Build it once per probe with `--dart-define=PROBE=<probe>`:
/// - `names` places `StratumIcons.star`, `StratumIcons.heartLight`, and
///   `StratumIcons.bellFill`, and shows no package component that draws a
///   glyph; `bellFill` is the one glyph named in one weight alone.
/// - `component` shows a notice and names no glyph.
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
        body: _isNamesProbe ? const _NamedGlyphs() : const _ComponentNotice(),
      ),
    ),
  );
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
