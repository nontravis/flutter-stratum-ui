import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_convert.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_install_check.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_bundle.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:flutter_stratum_ui/src/themes/theme_parse.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';

/// One install that passed steps 1 to 10, ready to register.
final class RemoteInstall {
  const new({
    required this.id,
    required this.generation,
    required this.config,
    required this.entries,
  });

  final String id;

  /// This install's generation for [id], 1 for the first install of the run.
  final int generation;

  /// The theme read merged over the package default and the app's
  /// `default`.
  final StratumThemeConfig config;

  /// Every file under the theme root, by its path relative to that root.
  final Map<String, Uint8List> entries;

  /// The overlay folder, `stratum-remote/<id>/<generation>`.
  String get folder => RemoteThemeBundle.folderOf(id, generation);

  /// The parse source id, `<id>@<generation>`, which every theme font
  /// family of this install carries as its prefix.
  String get sourceId => remoteSourceIdOf(id, generation);
}

/// Runs install steps 1 to 10 on a theme zip; the controller runs
/// step 11, the register. Internal: not exported.
abstract final class RemoteThemeInstaller {
  /// The last generation of each id, process-wide, because font
  /// registrations and engine fonts are process-wide.
  static final _generations = <String, int>{};

  /// Runs the install check (steps 1 to 10), then the convert; the
  /// controller runs step 11, the register.
  /// Throws [StratumRemoteThemeException] at the first failed step and
  /// changes nothing it does not own.
  static Future<RemoteInstall> prepare(
    StratumRemoteTheme theme, {
    required StratumThemeSource packageDefault,
    StratumThemeSource? appDefault,
  }) async {
    final check = await checkRemoteInstall(
      theme,
      packageDefault: packageDefault,
      appDefault: appDefault,
      parseValues: ThemeParse.run,
      nextGeneration: () =>
          _generations[theme.id] = (_generations[theme.id] ?? 0) + 1,
    );
    return RemoteInstall(
      id: theme.id,
      generation: check.generation,
      config: convertThemeConfig(check.values),
      entries: check.entries,
    );
  }

  /// Builds the theme set of [config] of the remote theme [id].
  ///
  /// An argument the set refuses, such as an illustration role that names a
  /// color its color set lacks, fails as `themeFormat` with a null
  /// `formatException`, instead of reaching the app uncaught. Every remote
  /// theme builds its set here, where it is used: an install that shows on
  /// screen, a switch, and the start theme at preload.
  static StratumThemeSet buildThemes(String id, StratumThemeConfig config) {
    try {
      return setBuilder(config);
      // The set builder throws ArgumentError for a set alias a color set
      // lacks; a remote file's gap there is the zip's fault, not a bug.
      // ignore: avoid_catching_errors
    } on ArgumentError catch (error) {
      final value = error.invalidValue;
      throw StratumRemoteThemeException(
        code: StratumRemoteThemeErrorCode.themeFormat,
        id: id,
        message:
            'the theme file cannot build its theme data: ${error.message}'
            '${value == null ? '' : ' (${escapeZipText('$value')})'}',
      );
    }
  }

  /// Builds a theme set from a config; a test replaces it to fail one build.
  @visibleForTesting
  static StratumThemeSet Function(StratumThemeConfig config) setBuilder =
      StratumThemeSet.fromConfig;

  /// Forgets every generation and restores [setBuilder].
  @visibleForTesting
  static void reset() {
    _generations.clear();
    setBuilder = StratumThemeSet.fromConfig;
  }
}
