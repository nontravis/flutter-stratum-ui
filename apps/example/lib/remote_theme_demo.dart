// The remote theme recipe: starts on theme "ocean" from a kept zip,
// installs theme "sunset" while it runs, and shows a refused zip.
//
//   flutter run -d <device> -t lib/remote_theme_demo.dart
//
// An app downloads each zip and fetches its checksum from its own API;
// this recipe reads the zips from its assets instead, so it needs no
// server, and Stratum UI itself downloads nothing. Each zip was
// packed from the folder beside it by:
//
//   dart run flutter_stratum_ui:stratum_theme pack assets/remote_themes/<id> \
//     --out assets/remote_themes
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:stratum_ui_example/font_licenses.dart';

/// The checksum of `assets/remote_themes/ocean.zip`, as an app's API would
/// serve it.
const oceanChecksum =
    'sha256:'
    'c8033fe94980f33462736c5b62d01fa23702afcde83b1c28f7047fa86cb1d84e';

/// The checksum of `assets/remote_themes/sunset.zip`.
const sunsetChecksum =
    'sha256:'
    '9fd1bab7784f59a0d24307273c7d93c65047516a864afc0e18bcfaa81ae85fe5';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerGoogleFontLicenses();
  runApp(await loadRemoteThemeDemo());
}

/// The remote theme recipe, with ocean preloaded from its kept zip.
Future<Widget> loadRemoteThemeDemo() async {
  final ocean = await rootBundle.load('assets/remote_themes/ocean.zip');
  final sunset = await rootBundle.load('assets/remote_themes/sunset.zip');
  // A kept zip installs at preload; one that fails is skipped and
  // reported, so the app deletes it and downloads it again.
  final controller = await StratumThemeController.preload(
    initialThemeId: 'ocean',
    remoteThemes: [
      StratumRemoteTheme(
        id: 'ocean',
        bytes: ocean.buffer.asUint8List(
          ocean.offsetInBytes,
          ocean.lengthInBytes,
        ),
        checksum: oceanChecksum,
      ),
    ],
    onRemoteThemeError: (id, error) =>
        debugPrint('kept zip $id refused: ${error.code.key}'),
  );
  return RemoteThemeDemoApp(
    controller: controller,
    sunsetZip: sunset.buffer.asUint8List(
      sunset.offsetInBytes,
      sunset.lengthInBytes,
    ),
    ownsController: true,
  );
}

/// The recipe on [controller], which preloaded ocean; [sunsetZip] is the
/// zip "Install sunset" hands over, as if the app had just downloaded it.
class RemoteThemeDemoApp extends StatefulWidget {
  const RemoteThemeDemoApp({
    super.key,
    required this.controller,
    required this.sunsetZip,
    this.ownsController = false,
  });

  final StratumThemeController controller;
  final Uint8List sunsetZip;

  /// Whether the app disposes [controller] when it leaves the tree; the
  /// recipe's own loader builds the controller, so it sets this.
  final bool ownsController;

  @override
  State<RemoteThemeDemoApp> createState() => _RemoteThemeDemoAppState();
}

class _RemoteThemeDemoAppState extends State<RemoteThemeDemoApp> {
  @override
  void dispose() {
    if (widget.ownsController) widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Stratum remote theme recipe',
      color: const Color(0xFF0E7490),
      debugShowCheckedModeBanner: false,
      builder: (context, child) => StratumThemeApplication.controlled(
        controller: widget.controller,
        themeMode: ThemeMode.light,
        child: _RemoteThemePage(
          controller: widget.controller,
          sunsetZip: widget.sunsetZip,
        ),
      ),
    );
  }
}

class _RemoteThemePage extends StatefulWidget {
  const _RemoteThemePage({required this.controller, required this.sunsetZip});

  final StratumThemeController controller;
  final Uint8List sunsetZip;

  @override
  State<_RemoteThemePage> createState() => _RemoteThemePageState();
}

class _RemoteThemePageState extends State<_RemoteThemePage> {
  /// The last refusal as `<code>: <message>`, or null.
  String? _refusal;

  /// Installs sunset from its zip, then shows it: a theme the app
  /// downloaded while it runs.
  Future<void> _installSunset() async {
    await widget.controller.install(
      StratumRemoteTheme(
        id: 'sunset',
        bytes: widget.sunsetZip,
        checksum: sunsetChecksum,
      ),
    );
    // The page left the tree during the install and the controller went with
    // it; the install ended without registering sunset.
    if (!mounted) return;
    await widget.controller.switchTo('sunset');
    if (mounted) setState(() => _refusal = null);
  }

  /// Hands over sunset's bytes with a checksum that does not match them:
  /// the install refuses the zip, and the theme on screen stays.
  Future<void> _installBroken() async {
    try {
      await widget.controller.install(
        StratumRemoteTheme(
          id: 'sunset',
          bytes: widget.sunsetZip,
          checksum: oceanChecksum,
        ),
      );
    } on StratumRemoteThemeException catch (error) {
      if (mounted) {
        setState(() => _refusal = '${error.code.key}: ${error.message}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = StratumTextStyle.body.s16.build(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => ContainerLayout(
        style: const WidgetStyle(padding: EdgeInsets.all(24)),
        child: ColumnLayout(
          scroll: const Scroll(),
          gap: 16,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Theme: ${widget.controller.activeId}', style: text),
            ContainerLayout(
              style: WidgetStyle(
                width: 48,
                height: 48,
                backgroundColor: context.theme.color.brand.normal,
              ),
            ),
            const StratumThemeAssetView.loading(width: 48, height: 48),
            _Button(
              label: 'Install sunset',
              onTap: _installSunset,
              style: text,
            ),
            _Button(
              label: 'Install broken zip',
              onTap: _installBroken,
              style: text,
            ),
            if (_refusal case final refusal?) Text(refusal, style: text),
          ],
        ),
      ),
    );
  }
}

/// A Stratum tap surface with a text label.
class _Button extends StatelessWidget {
  const _Button({
    required this.label,
    required this.onTap,
    required this.style,
  });

  final String label;
  final VoidCallback onTap;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return StratumInkWell(
      onTap: onTap,
      child: ContainerLayout(
        style: const WidgetStyle(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        child: Text(label, style: style),
      ),
    );
  }
}
