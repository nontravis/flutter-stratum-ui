import 'package:cached_network_image/cached_network_image.dart'
    show CachedNetworkImageProvider;
import 'package:flutter_cache_manager/flutter_cache_manager.dart'
    show
        CacheManager,
        Config,
        FileService,
        FileServiceResponse,
        FileSystem,
        NonStoringObjectProvider;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
// ignore_for_file: implementation_imports
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/parse_values.dart';
import 'package:flutter_stratum_ui/src/themes/theme_parse.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_stratum_ui/testing.dart';
import 'package:flutter_test/flutter_test.dart' show setUp, tearDown;
import 'package:stratum_ui_widgetbook/shell/catalog_focus_mode.dart';

/// A picture store that holds nothing and answers every download with a
/// failure, so a catalog page that shows a web picture starts no platform
/// plugin and reaches no network; the shipped store asks `path_provider` for
/// a folder, which a test has no plugin for.
CacheManager _offlinePictureStore() => CacheManager(
  Config(
    'catalog_test_pictures',
    repo: NonStoringObjectProvider(),
    fileSystem: const _NoFiles(),
    fileService: _OfflineFiles(),
  ),
);

/// A file system that is never asked for a file, since nothing downloads.
class _NoFiles implements FileSystem {
  const new();

  @override
  Future<Never> createFile(String name) =>
      Future.error(StateError('the offline store saves no file'));
}

/// A file service whose every download fails.
class _OfflineFiles extends FileService {
  @override
  Future<FileServiceResponse> get(String url, {Map<String, String>? headers}) =>
      Future.error(Exception('the catalog tests are offline'));
}

/// Runs every catalog test with a Google Fonts family lookup that answers
/// the bare family name and starts no fetch, so no test reaches the
/// network; mirrored from the package's own test config. A web picture goes
/// through [_offlinePictureStore] too; each test file runs in its own isolate,
/// so the swap needs no restore.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  useInertFileDropBridge();
  CachedNetworkImageProvider.defaultCacheManager = _offlinePictureStore();
  GoogleFontsLookup.family = (
    name, {
    required weight,
    required style,
    required opticalCenter,
  }) => name;
  ThemeParse.run = (base, layers) async => parseThemeValues(
    base: base,
    layers: layers,
    googleFontExists: (name) => GoogleFontsLookup.exists(name),
  );
  // A test that runs the catalog's main installs the focus mode on the rule
  // it saw; drop both, or a later file's install stays on a disposed rule.
  setUp(() {
    CatalogFocusMode.uninstall();
    FocusVisibility.resetForTesting();
  });
  // The root bundle caches each asset's future process-wide; one first read
  // in a test's fake zone would hang a later real-zone read of that asset.
  tearDown(rootBundle.clear);
  await testMain();
}
