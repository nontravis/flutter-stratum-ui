import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show
        StratumArtwork,
        StratumArtworkImage,
        StratumBankLogos,
        StratumCircleFlags,
        StratumRectangleFlags,
        StratumThemeApplication,
        StratumThemeController;
// The first-frame probe needs the internal loader to watch the placeholder, which the public widget hides.
// ignore: implementation_imports
import 'package:flutter_stratum_ui/src/components/display/icon_logo/constant_bytes_loader.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_graphics/vector_graphics.dart';

const _probe = String.fromEnvironment('PROBE');

// Compile-time switches, so a release build drops the branches the build does
// not pick, and the compiler never sees the artwork those branches name.
const _isOneFlag = _probe == 'one_flag';
const _isBanksOnly = _probe == 'banks_only';
const _isCircleLookup = _probe == 'circle_lookup';
const _isRectangleLookup = _probe == 'rectangle_lookup';
const _isBankLookup = _probe == 'bank_lookup';
const _isCircleList = _probe == 'circle_list';
const _isRectangleList = _probe == 'rectangle_list';
const _isBankList = _probe == 'bank_list';

/// A release-build probe of the artwork an app ships.
///
/// Build it once per probe with `--dart-define=PROBE=<probe>`:
/// - `one_flag` names `StratumCircleFlags.thailand` and uses no lookup or list.
/// - `banks_only` names `StratumBankLogos.baac` and no flag.
/// - `circle_lookup`, `rectangle_lookup`, `bank_lookup` call the set's `byCode`
///   with a code known only at run time.
/// - `circle_list`, `rectangle_list`, `bank_list` read the set's `all` at a
///   run-time index.
/// - `first_frame` mounts one flag after the first frame and prints
///   `first-frame: drawn` when the picture shows in the frame that mounts it,
///   `first-frame: placeholder` when a placeholder shows first.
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
      home: Scaffold(body: Center(child: _pickedProbe())),
    ),
  );
}

Widget _pickedProbe() => _isOneFlag
    ? const StratumArtworkImage(StratumCircleFlags.thailand)
    : _isBanksOnly
    ? const StratumArtworkImage(StratumBankLogos.baac)
    : _isCircleLookup
    ? _artworkOrEmpty(StratumCircleFlags.byCode(_runtimeCode('TH')))
    : _isRectangleLookup
    ? _artworkOrEmpty(StratumRectangleFlags.byCode(_runtimeCode('TH')))
    : _isBankLookup
    ? _artworkOrEmpty(StratumBankLogos.byCode(_runtimeCode('014')))
    : _isCircleList
    ? StratumArtworkImage(_runtimeItem(StratumCircleFlags.all))
    : _isRectangleList
    ? StratumArtworkImage(_runtimeItem(StratumRectangleFlags.all))
    : _isBankList
    ? StratumArtworkImage(_runtimeItem(StratumBankLogos.all))
    : const _FirstFrameProbe();

// A value the compiler cannot fold, so a lookup or a list keeps every entry.
String _runtimeCode(String code) =>
    DateTime.now().millisecondsSinceEpoch > 0 ? code : '';

StratumArtwork _runtimeItem(List<StratumArtwork> items) =>
    items[DateTime.now().millisecondsSinceEpoch % items.length];

Widget _artworkOrEmpty(StratumArtwork? artwork) =>
    artwork == null ? const SizedBox.shrink() : StratumArtworkImage(artwork);

/// Pumps a first frame with no artwork, mounts one flag in a post-frame
/// callback, and prints whether the picture drew in the frame that mounted it.
class _FirstFrameProbe extends StatefulWidget {
  const _FirstFrameProbe();

  @override
  State<_FirstFrameProbe> createState() => _FirstFrameProbeState();
}

class _FirstFrameProbeState extends State<_FirstFrameProbe> {
  var _isMounted = false;
  var _hasPlaceholder = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _isMounted = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        debugPrint(
          _hasPlaceholder ? 'first-frame: placeholder' : 'first-frame: drawn',
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isMounted) return const SizedBox.shrink();
    return VectorGraphic(
      loader: const ConstantBytesLoader(StratumCircleFlags.thailand),
      width: 24,
      height: 24,
      placeholderBuilder: (context) {
        _hasPlaceholder = true;
        return const SizedBox.shrink();
      },
    );
  }
}
