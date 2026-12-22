import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/themes/config/escape_text.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_convert.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/font_data.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_art_cache.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_bundle.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_installer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/theme_parse.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_weights.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';

/// A registered theme's parse source id and its folder in the bundle.
typedef _Registered = ({String sourceId, String folder});

/// Thrown by `StratumThemeController.switchTo` for an id that names no
/// registered theme: the error `theme_not_found`.
@immutable
class StratumThemeNotFoundException implements Exception {
  const new(this.id, this.registeredIds);

  /// The id the switch asked for.
  final String id;

  /// Every registered theme id, `default` first.
  final List<String> registeredIds;

  @override
  String toString() =>
      'StratumThemeNotFoundException: no theme "$id"; registered: '
      '${registeredIds.join(', ')}';
}

/// The app's registered themes and the active one.
///
/// [preload] builds it before the first themed frame; hand it to
/// `StratumThemeApplication.controlled`. It holds the choice in memory
/// only: the app saves the id `onThemeChanged` reports and passes it back
/// as `initialThemeId` at the next start.
///
/// It also notifies when a Google font's patched metrics or plain face
/// arrive after a text resolved, since that text may now draw in the other
/// face (`PatchedFontMetrics`).
class StratumThemeController extends ChangeNotifier {
  new _(
    this._bundle,
    this._registry,
    this._packageDefault,
    this._appDefault,
    this._googleFontsTimeout,
    this._onThemeChanged,
  ) {
    if (kFlutterMemoryAllocationsEnabled) {
      ChangeNotifier.maybeDispatchObjectCreation(this);
    }
    PatchedFontMetrics.changes.addListener(notifyListeners);
  }

  /// The parse id of the package default theme file; the app's own
  /// `default` file keeps the id `default`.
  static const _packageDefaultId = 'stratum-default';
  static const _packageDefaultFolder =
      'packages/flutter_stratum_ui/assets/themes/default';
  static final _themeFile = RegExp(r'^assets/themes/([^/]+)/theme\.yaml$');

  final RemoteThemeBundle _bundle;
  final StratumThemeSource _packageDefault;
  final StratumThemeSource? _appDefault;
  final Duration _googleFontsTimeout;
  final ValueChanged<String>? _onThemeChanged;

  /// Each registered id with its parse source id and folder: a bundled
  /// theme reads `assets/themes/<id>`, a theme installed from a zip
  /// `stratum-remote/<id>/<generation>` in [_bundle].
  final Map<String, _Registered> _registry;

  /// Every registered theme id: `default` first, then every other id,
  /// bundled or installed from a zip, in alphabetical order.
  List<String> get themeIds => _themeIds;

  // Assigned again when an install registers an id, so not final.
  late List<String> _themeIds = _sortedIds();

  /// The folder of the theme on screen.
  String _activeFolder = '';

  /// How many loads and swaps in flight read each remote folder.
  final _pins = <String, int>{};

  /// The sequence number of the latest `install` call each id started.
  final _installStarted = <String, int>{};

  /// The sequence number of the latest `install` call each id registered;
  /// a call registers only above it, so an earlier call that finishes
  /// after a later one registered registers nothing, and a later call that
  /// fails never blocks an earlier one.
  final _installRegistered = <String, int>{};

  /// The id the latest `switchTo` call named.
  String? _switchTarget;

  /// The generation of the switch whose load is in flight, else null.
  int? _switchInFlight;

  /// The art entries of each load in flight by generation, kept parsed until
  /// that load ends.
  final _artInFlight = <int, Set<IllustrationArtEntry>>{};

  /// The id of the next install's art load: below 0, so it never meets a
  /// switch generation, and 0 stays the preload's.
  int _installArtId = 0;

  /// The overlay bundle that serves installed zips and hands every other key
  /// to the bundle [preload] read; every view of a theme file reads through
  /// it.
  @internal
  RemoteThemeBundle get remoteBundle => _bundle;

  List<String> _sortedIds() => List.unmodifiable([
    'default',
    ...(_registry.keys.where((id) => id != 'default').toList()..sort()),
  ]);

  late String _activeId;
  late StratumThemeSet _themes;

  /// Counts switches, so a switch that a later one overtook drops its
  /// result.
  int _generation = 0;

  bool _disposed = false;

  /// The id of the active theme.
  String get activeId => _activeId;

  /// The four theme data of the active theme.
  StratumThemeSet get themes => _themes;

  /// The controller of the nearest `StratumThemeApplication.controlled`
  /// above [context], or null when there is none; [context] rebuilds on
  /// every switch.
  ///
  /// Walks past a plain `StratumThemeApplication(themes:)` nested below a
  /// controlled one, so it never hides the controller above it.
  static StratumThemeController? maybeOf(BuildContext context) {
    final nearest = context
        .dependOnInheritedWidgetOfExactType<StratumThemeApplication>();
    if (nearest == null) return null;
    if (nearest.controller != null) return nearest.controller;
    var element = context
        .getElementForInheritedWidgetOfExactType<StratumThemeApplication>();
    while (element != null) {
      InheritedElement? next;
      element.visitAncestorElements((ancestor) {
        next = ancestor
            .getElementForInheritedWidgetOfExactType<StratumThemeApplication>();
        return false;
      });
      if (next == null) return null;
      final controller = (next!.widget as StratumThemeApplication).controller;
      if (controller != null) {
        context.dependOnInheritedElement(next!);
        return controller;
      }
      element = next;
    }
    return null;
  }

  /// The controller of the nearest `StratumThemeApplication.controlled`
  /// above [context]; throws a [FlutterError] when there is none.
  static StratumThemeController of(BuildContext context) {
    final controller = maybeOf(context);
    if (controller == null) {
      throw FlutterError(
        'StratumThemeController.of() called with a context that has no '
        'StratumThemeApplication.controlled above it.',
      );
    }
    return controller;
  }

  /// Switches to the theme [id]: reads it merged over the package default
  /// and the app's `default`, loads its fonts and parses its illustration
  /// art while the current theme stays on screen, then makes it active in
  /// one step and calls `onThemeChanged` with [id]. An illustration file that
  /// fails to load or parse never fails the switch.
  ///
  /// Completes after the new theme is active. Throws
  /// [StratumThemeNotFoundException] for an id that names no registered
  /// theme, `StratumThemeFormatException` for a theme file that fails to
  /// parse, and `StratumRemoteThemeException` (`themeFormat`) for an
  /// installed theme whose theme data cannot be built; each leaves the
  /// active theme as it was. A switch to the
  /// active id changes nothing while the active id's latest install is on
  /// screen; else it lands that install as above with no `onThemeChanged`,
  /// the id being unchanged. When switches overlap
  /// the latest wins: an overtaken switch completes with no error and no
  /// callback, and its theme is dropped. Only the active theme stays
  /// parsed, so a switch back reads its file again; its font files stay
  /// registered.
  Future<void> switchTo(String id) async {
    if (!themeIds.contains(id)) {
      throw StratumThemeNotFoundException(id, themeIds);
    }
    final generation = ++_generation;
    _switchTarget = id;
    if (id == _activeId && _registry[id]!.folder == _activeFolder) return;
    final landing = id == _activeId;
    try {
      await _switch(id, generation);
    } on Object {
      // A failed landing of the active id would only fail again.
      if (!landing) _landRegistered();
      rethrow;
    }
    _landRegistered();
  }

  /// Loads the registered theme of [id] for the switch numbered
  /// [generation] and makes it active, unless a later switch overtook it.
  Future<void> _switch(String id, int generation) async {
    final entry = _registry[id]!;
    _pin(entry.folder);
    _switchInFlight = generation;
    try {
      final themes = await _load(id, entry, generation);
      if (themes == null || _disposed) return;
      final previous = _activeFolder;
      final changed = id != _activeId;
      _themes = themes;
      _activeId = id;
      _activeFolder = entry.folder;
      notifyListeners();
      if (changed) _onThemeChanged?.call(id);
      _release(previous);
    } finally {
      if (_switchInFlight == generation) _switchInFlight = null;
      _unpin(entry.folder);
      _endArtLoad(generation);
    }
  }

  /// Lands the active id's registered generation as a same-id switch when
  /// another generation is on screen and no switch is in flight, so an
  /// install whose swap dropped still reaches the screen.
  void _landRegistered() {
    if (_disposed || _switchInFlight != null) return;
    if (_registry[_activeId]!.folder == _activeFolder) return;
    unawaited(
      switchTo(_activeId).catchError((Object error) {
        _warn('the latest install of "$_activeId" failed to land ($error)');
      }),
    );
  }

  /// Installs a theme zip the app downloaded:
  /// checks the id, the checksum, and the zip, reads the theme over the
  /// package default and the app's `default`, and registers it under its
  /// id, replacing an earlier install of that id or a bundled theme of that
  /// id for the app's run. Then call [switchTo] to show it.
  ///
  /// An install of a non-active id registers with no repaint and no
  /// callback. An install of the active id loads the new theme's fonts,
  /// parses its illustration art, and swaps it in one step, with no
  /// `onThemeChanged`, since the id does not change; the replaced theme's
  /// art is released after the swap. That swap drops when a switch is in
  /// flight or the install is already on screen; the registration stays, and
  /// once no switch is in flight, or at a switch to the same id, the newest
  /// install lands with one repaint and no callback. An install of an id that
  /// the latest switch is still loading acts as a later switch to that id: the
  /// earlier switch is dropped, and the screen lands on the newest install
  /// in one step with one `onThemeChanged`. Of overlapping install calls
  /// for one id, the later-started call that registers wins: an earlier
  /// call that finishes after it registers nothing and completes with no
  /// error, and a later call that fails leaves the earlier one free to
  /// register. Throws
  /// [StratumRemoteThemeException] for a zip it refuses, and leaves every
  /// registered theme and the active theme as they were.
  Future<void> install(StratumRemoteTheme theme) async {
    final call = _installStarted[theme.id] =
        (_installStarted[theme.id] ?? 0) + 1;
    final install = await RemoteThemeInstaller.prepare(
      theme,
      packageDefault: _packageDefault,
      appDefault: _appDefault,
    );
    if (_disposed || call <= (_installRegistered[install.id] ?? 0)) return;
    final themes = install.id == _activeId
        ? RemoteThemeInstaller.buildThemes(install.id, install.config)
        : null;
    _installRegistered[install.id] = call;
    _registerRemote(install);
    if (themes == null) {
      if (_switchInFlight == _generation && _switchTarget == install.id) {
        await switchTo(install.id);
      }
      return;
    }
    _pin(install.folder);
    final artId = --_installArtId;
    _artInFlight[artId] = _artEntries(themes);
    try {
      await Future.wait([
        _registerFontFiles(install.config.typography),
        _waitForGoogleFonts(install.config.typography),
        _prepareIllustrations(themes),
      ]);
      if (_disposed ||
          _installRegistered[install.id] != call ||
          _activeId != install.id ||
          _activeFolder == install.folder ||
          _switchInFlight == _generation) {
        return;
      }
      final previous = _activeFolder;
      _themes = themes;
      _activeFolder = install.folder;
      notifyListeners();
      _release(previous);
    } finally {
      _unpin(install.folder);
      _endArtLoad(artId);
    }
  }

  /// Serves [install]'s entries and registers its id,
  /// replacing the earlier entry of that id, whose folder drops once
  /// nothing uses it.
  void _registerRemote(RemoteInstall install) {
    final previous = _registry[install.id];
    _bundle.add(install.folder, install.entries);
    _registry[install.id] = (
      sourceId: install.sourceId,
      folder: install.folder,
    );
    _themeIds = _sortedIds();
    if (previous != null) _release(previous.folder);
  }

  void _pin(String folder) => _pins[folder] = (_pins[folder] ?? 0) + 1;

  void _unpin(String folder) {
    final left = (_pins[folder] ?? 1) - 1;
    if (left == 0) {
      _pins.remove(folder);
    } else {
      _pins[folder] = left;
    }
    _release(folder);
  }

  /// Drops a remote [folder] from memory once no theme on screen, no
  /// registry entry, and no load in flight uses it.
  void _release(String folder) {
    if (!folder.startsWith('${RemoteThemeBundle.root}/')) return;
    if (folder == _activeFolder || _pins.containsKey(folder)) return;
    if (_registry.values.any((entry) => entry.folder == folder)) return;
    _bundle.remove(folder);
  }

  @override
  void dispose() {
    _disposed = true;
    _artInFlight.clear();
    // The art cache is process-wide with one owner at a time; no theme of
    // this controller shows after dispose, so its art goes.
    IllustrationArtCache.retainOnly(const {});
    _bundle.clear();
    PatchedFontMetrics.changes.removeListener(notifyListeners);
    super.dispose();
  }

  /// Discovers the app's bundled themes, reads the start theme merged over
  /// the package default and the app's own `default`, loads its fonts,
  /// parses its illustration art, and returns the controller with that theme
  /// active. An illustration file that fails to load or parse never fails
  /// preload.
  ///
  /// The start theme is [initialThemeId], else `default`. An id that names
  /// no registered theme starts on `default`, logs a debug warning naming
  /// the id, and calls [onThemeChanged] with `default`, the only call
  /// preload makes. A theme file that fails to parse throws
  /// `StratumThemeFormatException`. Google fonts get [googleFontsTimeout]
  /// to load, here and at every switch. [bundle] defaults to [rootBundle].
  /// Each zip of [remoteThemes] installs in list order after the bundled
  /// themes register and before the start theme is picked; of two with one
  /// id the later wins. A zip that fails is
  /// skipped with a debug log, registers nothing, and never throws. With
  /// [onRemoteThemeError], only it gets the id and the error; with none,
  /// the failure instead goes to [FlutterError.reportError], the id
  /// escaped. A start id that names a failed zip starts on `default`
  /// unless a bundled theme carries that id.
  static Future<StratumThemeController> preload({
    String? initialThemeId,
    ValueChanged<String>? onThemeChanged,
    Duration googleFontsTimeout = const Duration(seconds: 3),
    AssetBundle? bundle,
    List<StratumRemoteTheme> remoteThemes = const [],
    void Function(String id, StratumRemoteThemeException error)?
    onRemoteThemeError,
  }) async {
    final assets = bundle ?? rootBundle;
    final manifest = await AssetManifest.loadFromAssetBundle(assets);
    final bundled = {
      for (final key in manifest.listAssets())
        if (_themeFile.firstMatch(key) case final match?) match[1]!,
    };
    final controller = StratumThemeController._(
      RemoteThemeBundle(assets),
      {
        'default': (sourceId: 'default', folder: 'assets/themes/default'),
        for (final id in bundled)
          id: (sourceId: id, folder: 'assets/themes/$id'),
      },
      await _packageDefaultSource(assets),
      bundled.contains('default')
          ? StratumThemeSource(
              id: 'default',
              folder: 'assets/themes/default',
              yaml: await assets.loadString(
                'assets/themes/default/theme.yaml',
                cache: false,
              ),
            )
          : null,
      googleFontsTimeout,
      onThemeChanged,
    );
    final requested = initialThemeId ?? 'default';
    for (final theme in remoteThemes) {
      try {
        final install = await RemoteThemeInstaller.prepare(
          theme,
          packageDefault: controller._packageDefault,
          appDefault: controller._appDefault,
        );
        // Only the start theme builds its set here; a failure then skips the
        // zip, so the start falls back as for any other bad zip.
        if (install.id == requested) {
          RemoteThemeInstaller.buildThemes(install.id, install.config);
        }
        controller._registerRemote(install);
      } on StratumRemoteThemeException catch (error, stack) {
        _warn(
          'kept zip "${escapeZipText(theme.id)}" failed to install '
          '(${error.code.key}); skipped',
        );
        if (onRemoteThemeError != null) {
          onRemoteThemeError(theme.id, error);
        } else {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'flutter_stratum_ui',
              context: ErrorDescription(
                'while installing the kept zip '
                '"${escapeZipText(theme.id)}" at preload (${error.code.key})',
              ),
            ),
          );
        }
      }
    }
    final fellBack = !controller.themeIds.contains(requested);
    if (fellBack) {
      _warn(
        'initialThemeId "$requested" names no registered theme; starting on '
        'default',
      );
    }
    final startId = fellBack ? 'default' : requested;
    StratumThemeSet? themes;
    try {
      themes = await controller._load(
        startId,
        controller._registry[startId]!,
        0,
      );
    } on Object {
      controller.dispose();
      rethrow;
    }
    controller
      .._themes = themes!
      .._activeId = startId
      .._activeFolder = controller._registry[startId]!.folder
      .._endArtLoad(0);
    if (fellBack) controller._onThemeChanged?.call('default');
    return controller;
  }

  /// The package's embedded default theme read alone, with neither the
  /// app's `default` nor a start theme over it: the theme of the splash
  /// screen's frames after a theme-phase failure. [bundle] defaults to
  /// [rootBundle]. Registers no font file and waits for no Google font.
  @internal
  static Future<StratumThemeSet> packageDefaultThemes({
    AssetBundle? bundle,
  }) async {
    final source = await _packageDefaultSource(bundle ?? rootBundle);
    return StratumThemeSet.fromConfig(
      convertThemeConfig(await ThemeParse.run(source, const [])),
    );
  }

  /// The package default theme file in [assets], the first layer of every
  /// read.
  static Future<StratumThemeSource> _packageDefaultSource(
    AssetBundle assets,
  ) async => StratumThemeSource(
    id: _packageDefaultId,
    folder: _packageDefaultFolder,
    yaml: await assets.loadString(
      '$_packageDefaultFolder/theme.yaml',
      cache: false,
    ),
  );

  /// Reads the theme of [entry] merged over the package default and the
  /// app's `default`, registers its font files, waits for its Google
  /// fonts, parses its illustration art, and returns its theme set; null
  /// when a later switch overtook the switch numbered [generation].
  ///
  /// The caller ends the load with [_endArtLoad] once the theme applies or
  /// the load drops.
  Future<StratumThemeSet?> _load(
    String id,
    _Registered entry,
    int generation,
  ) async {
    final layers = [
      ?_appDefault,
      if (entry.sourceId != 'default')
        StratumThemeSource(
          id: entry.sourceId,
          folder: entry.folder,
          yaml: await _bundle.loadString(
            '${entry.folder}/theme.yaml',
            cache: false,
          ),
        ),
    ];
    if (generation != _generation) return null;
    StratumThemeConfig config;
    try {
      config = convertThemeConfig(
        await ThemeParse.run(_packageDefault, layers),
      );
    } on Object {
      if (generation != _generation || _disposed) return null;
      rethrow;
    }
    if (generation != _generation) return null;
    final themes = entry.folder.startsWith('${RemoteThemeBundle.root}/')
        ? RemoteThemeInstaller.buildThemes(id, config)
        : StratumThemeSet.fromConfig(config);
    _artInFlight[generation] = _artEntries(themes);
    await Future.wait([
      _registerFontFiles(config.typography),
      _waitForGoogleFonts(config.typography),
      _prepareIllustrations(themes),
    ]);
    if (generation != _generation) return null;
    return themes;
  }

  /// Parses the illustration art of [themes] for its light and dark data,
  /// so the first frame of each illustration shows at its size. A file that
  /// fails to load or parse never throws.
  Future<void> _prepareIllustrations(StratumThemeSet themes) {
    final dark = themes.pick(dark: true, highContrast: false);
    return IllustrationArtCache.prepare(_bundle, [
      for (final data in [themes.light, dark]) ..._artOf(data),
    ]);
  }

  /// The art entries one color set of theme data draws: each single file
  /// in the set's role colors and opaque for a tint, each pair half unmapped.
  static List<IllustrationArtEntry> _artOf(StratumThemeData data) => [
    for (final file in data.illustrationFiles.values)
      ...switch (file) {
        StratumSingleIllustrationFile(:final path) => [
          (key: path, roles: data.illustrationRoles),
          (key: path, roles: StratumIllustrationRoles.opaque),
        ],
        StratumPairIllustrationFile(:final light, :final dark) => [
          (key: light, roles: null),
          (key: dark, roles: null),
        ],
      },
  ];

  /// Every art entry the four color sets of [themes] can draw.
  static Set<IllustrationArtEntry> _artEntries(StratumThemeSet themes) => {
    for (final dark in [false, true])
      for (final highContrast in [false, true])
        ..._artOf(themes.pick(dark: dark, highContrast: highContrast)),
  };

  /// Ends the art load of [generation] and keeps only the role sets of the
  /// active theme and of the loads still in flight, so the outgoing theme's
  /// art stays until the new theme applies, and an overtaken load's art goes.
  void _endArtLoad(int generation) {
    _artInFlight.remove(generation);
    if (_disposed) return;
    IllustrationArtCache.retainOnly({
      ..._artEntries(_themes),
      for (final entries in _artInFlight.values) ...entries,
    });
  }

  /// Registers each file of every `theme` font once, under the font's
  /// family, which already names its source theme and, for a font that sets
  /// `opticalCenter`, its patched copy. A
  /// file another load is still registering is waited for, not loaded
  /// again.
  Future<void> _registerFontFiles(StratumTypography typography) {
    final registrations = ThemeFontLoader.registrations;
    final waits = <Future<void>>{};
    for (final font in typography.fonts.values) {
      if (font.source != StratumFontSource.theme) continue;
      final fresh = {
        for (final path in font.files)
          if (!registrations.containsKey('${font.family}\n$path')) path,
      };
      if (fresh.isNotEmpty) {
        final registering = _register(
          font.family,
          fresh.toList(),
          opticalCenter: font.opticalCenter,
        );
        for (final path in fresh) {
          registrations['${font.family}\n$path'] = registering;
        }
      }
      for (final path in font.files) {
        waits.add(registrations['${font.family}\n$path']!);
      }
    }
    return Future.wait(waits);
  }

  /// Reads [paths] and registers the files that read under [family]; a
  /// file the bundle lacks logs and leaves its text in the fallback fonts.
  /// A registration that fails also logs, leaves
  /// the text in its fallback fonts, and drops [paths] from
  /// `ThemeFontLoader.registrations`, so the next theme that needs one of
  /// them registers it again.
  ///
  /// With [opticalCenter], each file registers metric-patched, and as it is
  /// when the patch cannot read it.
  Future<void> _register(
    String family,
    List<String> paths, {
    required bool opticalCenter,
  }) async {
    final files = <ByteData>[];
    for (final path in paths) {
      try {
        final data = await _bundle.load(path);
        files.add(opticalCenter ? await _patched(data, family) : data);
      } on Object {
        final folder = path.substring(0, path.lastIndexOf('/') + 1);
        _warn(
          'font file "$path" is not in the asset bundle; add "- $folder" '
          'under flutter: assets: in pubspec.yaml',
        );
      }
    }
    if (files.isEmpty) return;
    try {
      await ThemeFontLoader.load(family, files);
    } on Object catch (error) {
      for (final path in paths) {
        unawaited(ThemeFontLoader.registrations.remove('$family\n$path'));
      }
      _warn(
        'the font files of "$family" failed to load ($error); its text uses '
        'the fallback fonts',
      );
    }
  }

  /// The metric-patched copy of [data], or [data] itself when the patch
  /// cannot read it; [family] labels the debug log.
  Future<ByteData> _patched(ByteData data, String family) async {
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final prepared = await GoogleFontLoader.prepare(bytes, family, true);
    return identical(prepared, bytes) ? data : ByteData.sublistView(prepared);
  }

  /// Starts every Google font of [typography] in each weight of its weight
  /// set (`GoogleFontWeights.of`, the rule the resolver draws by too), in
  /// normal style, then waits for them up to the time limit; a timeout or a
  /// failure goes on with the fallback fonts.
  ///
  /// A font that opts into the optical center loads its plain face too: the
  /// resolver draws a size in it when baseline rounding lifts the patched
  /// face too high (`PatchedFontMetrics`).
  Future<void> _waitForGoogleFonts(StratumTypography typography) async {
    final weights = GoogleFontWeights.of(typography);
    if (weights.isEmpty) return;
    for (final MapEntry(:key, value: fontWeights) in weights.entries) {
      for (final weight in fontWeights) {
        for (final opticalCenter in {key.opticalCenter, false}) {
          GoogleFontsLookup.family(
            key.name,
            weight: weight,
            style: FontStyle.normal,
            opticalCenter: opticalCenter,
          );
        }
      }
    }
    try {
      await GoogleFontsLookup.pending().timeout(_googleFontsTimeout);
    } on Object {
      // Past the time limit, or a font failed: the theme shows with that
      // text in its fallback fonts.
    }
  }

  static void _warn(String message) {
    if (kDebugMode) debugPrint('Stratum theme: $message');
  }
}
