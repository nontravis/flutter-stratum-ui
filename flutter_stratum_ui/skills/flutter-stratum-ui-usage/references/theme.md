# Theme

Sections: Themes; Theme font files; Default theme fonts; Google font weights; Material text theme; Custom text size;
Theme models; Before `preload`; `StratumThemeController`; `StratumThemeApplication.controlled`; `StratumThemePreloader`;
`StratumSplashScreen`; Remote theme zips; Pack and check a theme zip; Supported zip tools; Disabled opacity and scrim;
Border, shadow, and blur tokens; System bar look; Focus ring look; Widget sizes; App-wide component defaults

## Themes

- **Theme font files** — a theme ships its own fonts by listing them under `typography.fonts.<key>.files` in its
  `theme.yaml`: paths relative to that file's folder, ending in `ttf` or `otf` (`files: [fonts/Brand-Regular.ttf]`).
  Declare the font folder in pubspec (`- assets/themes/brand/fonts/`), since Flutter does not include asset
  subfolders. A font with `files` takes no `package` and no `Google/` family. Each theme's fonts register under
  `<theme id>/<family>`, so two themes may ship files under the same family name. A theme that inherits the font from
  a layer it merges over shares that layer's registration, unless it flips `opticalCenter`: then it registers its own
  copy of the file, patched under the family plus `_oc` when its switch is on, unpatched under the plain family when
  it is off.
- **Optical center** — a font under `typography.fonts.<key>` may set `opticalCenter: true` or `false` (default
  `false`); `StratumFontData.opticalCenter` carries it. The package default theme sets it `true` on `inter`, `geist`,
  `geist-mono`, and `roboto-mono` and leaves `kanit` off, so an app that keeps the default theme gets the centered
  text. Any other value fails the theme load with `expected_boolean` at `typography.fonts.<key>.opticalCenter`
  (`expected true or false, got <value>`), in the theme's one report. The switch needs a Google font or a font with
  `files`; on an app font (neither) the load fails with `optical_center_source` at the same path
  (`opticalCenter needs a Google font or font files`). The engine paints a baseline on a whole logical pixel; where that
  would lift a centered Google font's text more than 0.3 px, such as Inter at size 14 or 17 in a 24 px line, a style
  whose primary font it is draws the uncentered face instead, once that face is loaded. So its `fontFamily` can differ
  between two sizes of one recipe: never hard-code the family name.
- **Default theme fonts** — the package default theme names Google fonts only (`Google/Inter`, `Google/Geist`,
  `Google/Geist Mono`, `Google/Roboto Mono`, `Google/Kanit`) and bundles no font file. The app owns
  `GoogleFonts.config`: bundle the font files under its own assets to skip the download, which also keeps the app's
  widget tests off the network. The package's own loader, not google_fonts, loads each face: it reads a bundled file
  first, then the copy it kept on the device, and downloads only while `allowRuntimeFetching` is on, through
  `GoogleFonts.config.httpClient` when the app sets one.
- **Google font weights** — a Google font draws only in the weights its theme loads it in: each type's `weight` for
  the font that type names, and every type's weight for each tag's `body` font and theme-wide `mono`. A recipe weight
  outside that set, such as `.medium` on the package default's Inter (loaded in 400 and 600), draws the nearest loaded
  weight, the heavier on a tie, and prints one debug warning per family, `opticalCenter` value, and weight. A Google
  font in the fallback list snaps the style's drawn weight — the primary's snapped weight, or the recipe's weight when
  the primary is an app or theme font — into its own set: the drawn weight when its set holds it, otherwise the
  nearest weight in it (the heavier on a tie), which can be lighter than the primary. The package asks its loader for
  no other weight, with run-time fetching on or off, so bundling exactly those weights keeps every normal-style Google
  font off the network; an italic face loads on first use, at the snapped weight. A font the theme ships as `files`
  or the app registers keeps the weight it is asked for.
- **Material text theme** — `StratumThemeApplication` inserts a Material `ThemeData` whose text theme resolves Stratum
  recipes for the active theme, locale, and window size: display and headline slots read `header`; title, body, and
  label slots read `body`. No slot sets a weight, so each draws its type's yaml weight: title and label slots draw the
  body weight (400 in the package default), not Material's medium.
- **Custom text size** — `StratumTextStyle.body.size(15)` sets a custom size of 15 logical pixels, with the metrics
  of the nearest named size. The size must be a finite number above 0: a debug build asserts it, and a release build
  skips the assert and reads any other size as unset, so the text takes `s16` for its size and its metrics.
- **Theme models** — the parsed theme types (`StratumThemeConfig`, `StratumColorSets`, `StratumTypography`,
  `StratumTypeStyle`, `StratumAnimationConfig`, and the models inside them) are immutable values with `copyWith`;
  their maps refuse changes, so derive a variant with `config.copyWith(name: ...)` instead of editing a map. A
  `StratumCurve` gives its Flutter `Curve` as `.curve` through `package:flutter_stratum_ui/flutter_stratum_ui.dart`.
  `StratumAnimationConfig.transitions` holds the `animation.transition` names, and
  `StratumTheme.of(context).animation.transition[windowSize]` gives the theme's `ScreenTransitionType` for a window
  size. `animation.presence` (a `ShowTransition` name) and `animation.swap` (a `SwapTransition` name) read into
  `StratumAnimation.presence` and `.swap`; a `v2.1` or later file takes them, and a `v2.0` file that sets one is
  `unknown_key`.
- **Chat curves and the swipe and pager springs** — `animation.curve` also holds `chat` (`cubic(0.199, 0.011, 0.279, 0.910)`),
  `emphasizedOut` (`easeOutQuint`), `overshoot` (`cubic(0.34, 1.56, 0.64, 1)`), and `change` (`ease`), and
  `animation.spring` holds `swipeSnap` (stiffness 1500, damping ratio 1, mass 1), `swipeFill` (stiffness 400,
  damping ratio 0.5, mass 1), and `pageSnap` (stiffness 900, damping ratio 1, mass 1), the settle of a pager. Read
  them as `StratumTheme.of(context).animation.chat`, `.emphasizedOut`, `.overshoot`, and `.change` (each a `Curve`)
  and `.swipeSnap`, `.swipeFill`, and `.pageSnap` (each a `SpringDescription`). A file that leaves
  one out takes the default; a stiffness outside 50 to 10,000, a mass outside 0.1 to 10, a damping ratio outside 0.2
  to 2, or any of them not a finite number is `expected_spring` at its path. A `cubic(a, b, c, d)` curve needs finite
  values, `a` and `c` from 0 to 1 and `b` and `d` from -1 to 2, else `expected_curve`; `animation.reverseDuration` must
  be a finite percent that keeps every level's reverse duration within 60,000 ms, else `expected_duration`. Only a
  `v2.7` or later file takes the chat keys, and an earlier file that sets one is `unknown_key`; `pageSnap` needs
  `v2.10`.
- **Before `preload`** — call `WidgetsFlutterBinding.ensureInitialized()` first: `preload` reads the asset manifest
  through `rootBundle`, which needs the binding. In a `testWidgets` test, the background parse runs on a real
  isolate, which the test's fake-async zone never finishes; run `preload`, or pump a tree rooted in
  `StratumThemePreloader` or `StratumSplashScreen`, under `tester.runAsync`.
- **`StratumThemeController`** — the registered themes and the active one. Build it before the first themed frame
  with `await StratumThemeController.preload(initialThemeId: savedId, onThemeChanged: save)`; `googleFontsTimeout`
  (default 3 s, also the limit of every switch) and `bundle` are optional. It loads the start theme's fonts and
  parses its illustration art before it returns, and a file that fails never fails it. It registers every
  `assets/themes/<id>/theme.yaml` the app declares in pubspec as `<id>` (`themeIds`: `default` first, then
  alphabetical), and an app `default` folder layers over the package default. An `initialThemeId` that names no
  theme starts on `default` and calls `onThemeChanged('default')`, so the app overwrites its saved id; a theme file
  with problems throws `StratumThemeFormatException`.
  A theme file, bundled or in a zip, holds no YAML anchor, alias, or tag (`&a`, `*a`, `!x`), no mapping key that is a
  collection or an explicit `?` key (`[a]: x`, `{a: 1}: x`, `? a`), nests at most 64 collections, holds at most 256 keys
  in one mapping and 2,048 in all, stays within 1 MiB, and holds a byte-order mark (U+FEFF) only as its own first
  character, never later even on its own line; past that it fails as `yaml_syntax` at the offending character, so write
  each value out, refer to a token with a quoted `"{group.path}"` alias, split a larger mapping, write each key as a
  plain or quoted value, and move or remove a stray byte-order mark. `switchTo(id)` completes after the new theme is
  active, keeps the current theme on screen while it loads (its fonts and its illustration art) and when it fails,
  throws `StratumThemeNotFoundException` for an unknown id, and lets the latest of overlapping switches win. For the
  active id it does nothing, unless a newer install of that id is registered and not yet on screen: then it shows that
  install, with no `onThemeChanged`. The package stores nothing: save the id `onThemeChanged` reports.
- **`StratumThemeApplication.controlled`** — `StratumThemeApplication.controlled(controller:, themeMode:,
  highContrast:, componentDefaults:, componentPartDefaults:, child:)` publishes the controller's active theme and
  rebuilds dependents once per switch; below it, `StratumThemeController.of(context)` and `maybeOf(context)` find the
  controller, so a theme picker calls `StratumThemeController.of(context).switchTo('brand')`.
  `StratumThemeApplication(themes:)` stays for a fixed theme set.
- **`StratumThemePreloader`** — the widget form of `preload`: `StratumThemePreloader(initialThemeId:,
  onThemeChanged:, googleFontsTimeout:, loading:, error:, builder: (context, controller) => ...)` shows `loading`
  until the start theme is active, then `builder`, or `error` with what preload threw; it reads its asset bundle from
  `DefaultAssetBundle` and disposes its controller when it leaves the tree. Pick it or `await preload(...)` before
  `runApp`, not both.
- **`StratumSplashScreen`** — the splash an app shows while it starts: place it above `MaterialApp` as the root of
  `runApp`, instead of `StratumThemePreloader` or an awaited `preload`. It keeps the platform's launch screen, or on
  the web the page's own loader, until the start theme is active, then runs `postload` with the controller and hands
  the one required `builder` one `StratumSplashState` at a time; the package draws no splash look, so the builder
  draws every state, the failure and its retry button included, and returns the app itself, never a route, at
  `StratumSplashDone`:

  ```dart
  runApp(
    StratumSplashScreen<AppData>(
      initialThemeId: savedThemeId,
      onThemeChanged: saveThemeId,
      themeMode: ThemeMode.system, // the modes the app gives its theme application
      postload: (context, controller) => loadAppData(), // bound its own time limits
      minimumDuration: firstLaunch ? const Duration(seconds: 2) : Duration.zero,
      builder: (context, state) => switch (state) {
        StratumSplashLoadingTheme() || StratumSplashLoadingApp() => const BrandSplash(),
        StratumSplashFailed(:final error, :final retry) =>
          BrandFailure(error: error, onRetry: retry),
        StratumSplashDone(:final controller, :final data) => MaterialApp(
          builder: (context, child) => StratumThemeApplication.controlled(
            controller: controller,
            themeMode: ThemeMode.system,
            child: child!,
          ),
          home: HomePage(data: data),
        ),
      },
    ),
  );
  ```

  `postload`'s context sits above the splash's own theme scope: read the active theme through `controller`, never
  `StratumTheme.of(context)`. If your own `AssetBundle` cannot read the package's embedded default theme either, the
  failed frame has no theme above it at all, and the read failure reaches `FlutterError.reportError` on its own; fix
  the bundle, since the package has nothing left to fall back to.

  Every frame before done has no `Overlay` and no `Localizations` above it — no `Tooltip`, no `TextField` — until
  the app's own `MaterialApp`. The splash wraps those frames in its own `Shortcuts`/`Actions` of
  `WidgetsApp.defaultShortcuts`/`defaultActions`, so Tab still reaches a focusable retry button and Enter or Space
  still activates it.

  `StratumSplashFailed.phase` says which step failed, `StratumSplashPhase.theme` (its `error` is the theme file's
  `StratumThemeFormatException`) or `StratumSplashPhase.postload` (what `postload` threw); `retry` runs that step
  again and the builder gets its loading state, while `minimumDuration` keeps counting from the first frame.
  `StratumSplashFailed.stackTrace` is `error`'s stack trace, `StackTrace.empty` when none was caught with it, for
  your own crash reporting. After a theme failure the builder's frames read the package default theme alone. Screen
  readers hear the built-in "Loading" label (Thai on a Thai device), or your `loadingLabel` (an empty one asserts in
  debug builds), on every loading frame your builder draws. The app takes over in place by `exitTransition`, default
  `ScreenTransitionType.fadeThrough`, on the theme's `slow` level and `standard` curve unless you pass `exitDuration` and `exitCurve`; every type but
  `platform` and `cupertino` works, and reduced motion keeps only the fade a type has, as page routes do. Above
  `MaterialApp` the platform locale picks the text
  direction. On the web, remove your page's loader when `window` dispatches `stratum-splash-shown`:
  `window.addEventListener('stratum-splash-shown', () => document.getElementById('loader')?.remove());`. Keep
  first-launch timing in your own storage: the package stores nothing.
- **Remote theme zips** — hand a downloaded `<id>.zip` with the checksum your own API serves (never a file beside the
  zip): `StratumRemoteTheme(id:, bytes:, checksum: 'sha256:<64 hex>')`, caps `maxBytes` 20 MB and `maxEntries` 200 by
  default. Pass kept zips to `preload(remoteThemes: [...], onRemoteThemeError: (id, error) => ...)` or the same two
  parameters of `StratumThemePreloader`; a zip that fails is skipped and reported, so delete it and download it again.
  At run time `await controller.install(theme)`, then `switchTo(theme.id)`; installing the active id repaints in one
  step with no `onThemeChanged`. The latest install of an id that reaches registration wins, a bundled id too, for the
  run only; of overlapping `install` calls for one id, the later-started call that installs wins, and an earlier call
  that finishes after it completes normally while installing nothing, so await the call you started last; a later call
  that fails leaves an earlier one free to install. `default` is always refused. Ask your server for the zip of
  `StratumSchemaVersion.current`. `theme.yaml` sits at the zip root or in its one top folder; every `files:` font,
  asset slot, and `illustrations.files` svg it names must be in the zip, each half of an `assets:` `{ light, dark }`
  pair included, and each svg, an `assets:` slot svg (either half of a pair) as well as
  an `illustrations.files` one, must be at most 128 KiB, nest at most
  64 elements, hold no `<image>`, `<script>`, or `<style>` element, carry no `href` that points outside the file,
  open and close its tags in matching pairs, hold no self-closing `clipPath`, `symbol`, `mask`, or nested `svg`
  element, hold no element after its root element, and expand to at most 5,800 elements once every `<use>` and
  `url(#id)` reference resolves (`unsafeSvg`): each element and text run counts, a `<use>` or a gradient, mask, or
  pattern reference counts what it names again for each element that refers to it, a clip adds its shapes for each
  element it clips, or multiplies what it clips by them when its shapes mix `clip-rule` values, and filtered content
  counts once per filter layer. A `stroke-dasharray` value, in an attribute or a `style` declaration, must not be
  negative, must not be above 0 and below 1/1,048,576, and must not use a font-relative unit (`em`, `ex`, `rem`); a
  shape the renderer dashes (under its own dash list, else its parent's; a `<use>` list replaces the list of a shape
  it names, while a container or `<use>` it names keeps its own list, `none` included, and takes the `<use>` list
  only when it sets no list; a list of only zeros counts as no list) must not reach past 16,777,216 units from the
  origin on either axis once its transforms apply; the dashes of a file must not add up to more than 65,536 units of
  work; a `<filter>`, referenced or not, must not multiply its `feMerge` inputs to more than 5,800 layers, hold more
  than 256 primitives, or, with every filter in the file counted, add up to more than 16,384 units of filter work; a
  `transform` or `gradientTransform` value, in an attribute or a `style` declaration, must wholly match the
  renderer's transform list pattern, items of the form `name(params)`, and be at most 1,024 characters long (a name
  the renderer does not support passes the install and fails when the art draws); and a `fill`, `stroke`, `color`,
  `text-decoration-color`, or `stop-color` value that starts with `rgb` or `hsl`, in any letter case, must be exactly
  one `rgb()`, `rgba()`, `hsl()`, or `hsla()` call the renderer reads safely: no trailing text, no number ending in
  `.`, and no number or run of whitespace longer than 16 characters. A Lottie asset slot must hold only pictures whose
  header is readable and within 256 MiB decoded (`unsafeLottie`, as for each Lottie rule here): a `data:` picture, a
  picture packed in a `.lottie` zip, or one beside it in the theme zip, in a format `canDecodeMediaPicture` accepts.
  The pictures of one file count together, one that several assets name once for each. Any other file an asset
  names refuses the zip, a sound included, which the player never plays: remove it from the animation. The animation
  must be plain JSON that nests at most 255 lists and objects, and a `.lottie` zip must read under `maxBytes` and
  `maxEntries` with the same entry rules as the theme zip. A zip that
  installed before may now be refused: pack it again with the offending value fixed. `Google/<Name>` fonts load as for a bundled theme. A failure throws
  `StratumRemoteThemeException` with a `code` (`StratumRemoteThemeErrorCode`), `themeFormat` carrying the theme format
  report in `formatException` (null when the file read but its theme data cannot be built). Its `path` field is entry
  text straight from the zip: escape it before your app logs or shows it, since a hostile zip crafts it.
  `StratumThemeFormatException` and each `StratumThemeFormatError` print their
  yaml paths and messages escaped, but an error's `path` field is the raw yaml path: escape it the same way.
- **Pack and check a theme zip** — from your app project, `dart run flutter_stratum_ui:stratum_theme pack <folder>` writes
  `<id>.zip` (the id is the folder name, or `--id`; `--out <folder>` to write elsewhere) and prints `sha256:<hex>`, the
  checksum your API serves; the same folder always packs to the same bytes, and a pack into the folder itself leaves its
  own last `<id>.zip` out. `dart run flutter_stratum_ui:stratum_theme check <file.zip>` runs your app's own install checks on a
  zip, over the package default and your `assets/themes/default/theme.yaml` when your `pubspec.yaml` lists it under
  `flutter: assets:`, as the file or as `assets/themes/default/` (`assets/themes/` does not cover it), the way your app
  reads it; a file you hold but do not list is not read and prints a `warning:`. `--app-default <path>` names another
  file; pass `--max-bytes` and `--max-entries` when your app raises a cap. A run that passes prints only the checksum on
  stdout; stderr names the defaults read, each problem with the code your app would report, and `warning:` lines that
  never fail it: files the theme does not name; entries the install never reads, such as anything under `__MACOSX/`, a
  `.DS_Store`, or a loose file beside the theme folder; and names that differ only in letter case, one line per two
  neighbors in name order. Exit 0 pass; 1 check failed, or a `pack` that stops before the check with one problem and no
  defaults line (`invalid_id`, a symbolic link or other special entry as `unsafe_entry_path`, or a file name or size a
  zip cannot hold as `unsafe_entry_path` or `archive_too_large`); 64 usage; 66 an input that cannot be read (the folder;
  a zip or `--app-default` that is not a regular file or cannot be read; your default theme; a file under the folder;
  the flutter_stratum_ui package or its default theme; a `pubspec.yaml` that is not a regular file, is longer than 1 MiB, cannot
  be read, or is not yaml, such as one holding an anchor, alias, or tag or nesting deeper than 64), an `--out` that is
  not a folder, or a zip that fails to write. Names starting with `.` and `__MACOSX/` stay out of a pack. An install
  refuses an entry name holding any character outside printable ASCII, U+0020 to U+007E (a control character, an
  accented letter, or a Thai letter alike), or a name Windows would not create unchanged (a part ending in a dot or a
  space, a part of dots only, any of `:`, `<`, `>`, `"`, `|`, `?`, `*`, a device name such as `CON`, `aux.txt`, or
  `CONIN$` in any letter case with trailing spaces before the dot trimmed, or a part holding `~` before a digit, an
  8.3 short-name marker such as `THEME~1.YAM`), and a folder entry that holds bytes; `pack` refuses such a file or
  folder name under the folder before it writes anything, so rename it. flutter_stratum_ui allows only the google_fonts
  version its CLI family list came from, so the CLI and your app accept the same `Google/<Name>` families. When
  `pub get` reports a google_fonts conflict, let your own google_fonts constraint allow the version flutter_stratum_ui's
  `pubspec.yaml` names.
- **Supported zip tools** — make a theme zip with `pack` or with 7-Zip, the two zip tools measured against the install;
  a zip Windows Explorer makes is not measured, so run `check` on it before you upload it.
- **Disabled opacity and scrim** — from `$schema: stratum-theme/v2.9.0`, `opacity` in `theme.yaml` holds the sets of
  `color`: `light` and `dark`, each with `disabled`, `scrim`, and `media-plate`, and the optional partial overlays
  `highContrastLight` and `highContrastDark`, laid over `light` and `dark`, so a key an overlay leaves out keeps its
  base set's value. `disabled`, a number from 0 to 1, is the opacity every disabled component paints at, `scrim` is a
  modal layout's background scrim opacity, and `media-plate` is the fill at rest of the strong look on a picture.
  `media-plate` needs `$schema: stratum-theme/v2.11.0` or later, and an earlier file that sets it is `unknown_key`.
  The package default sets 0.5 for `disabled` and `scrim` in `light` and `dark`, `scrim: 0.7` in both overlays, so a
  modal layout, a page drawer, and the page loading layer paint a darker scrim in high contrast, and `media-plate` 0.6
  in `light` and `dark` and 0.8 in both overlays. The bundled high-contrast sets set `scrim` to 0.7 and `media-plate`
  to 0.8 over the app's light and dark sets, so an app that sets `scrim` above 0.7 or `media-plate` above 0.8 also
  sets that key in `highContrastLight` and `highContrastDark`, as for a colour the high-contrast overlays set; an app
  theme may leave the group out. Each theme data reads the set of its own mode: read them as
  `StratumThemeApplication.of(context).opacity.disabled`, `.opacity.scrim`, and `.opacity.mediaPlate`. A `disabled` or
  `scrim` outside 0 to 1, or a `media-plate` outside 0.54 to 1, throws `StratumThemeFormatException` with
  `expected_opacity` at its path, a key other than `disabled`,
  `scrim`, and `media-plate` in a set is `unknown_key`, and so is a flat `opacity.disabled`, `opacity.scrim`, or
  `opacity.media-plate` in a file at `v2.9` or later. A file below `v2.9` keeps the flat `disabled` and `scrim`, which
  read as the value of both the `light` and the `dark` set, and a set map in such a file is `unknown_key`. The package
  default reads `$schema: stratum-theme/v2.11.0`; this package reads `v2.0` to `v2.11` themes (any patch), and refuses
  a `v1` theme or a newer minor as `unsupported_schema`.
- **Asset slots** — `assets:` in `theme.yaml` names up to three slots, `splash-screen`, `loading`, and `logo`; a slot
  left empty has no asset, and the app decides. A slot holds a relative path under the theme's folder or, from
  `$schema: stratum-theme/v2.8.0`, a `{ light, dark }` pair with both halves, each half its own path and its own kind;
  the dark and high-contrast dark data show the dark file, and a higher layer's slot, a path or a pair, replaces a
  lower layer's whole. A slot written as an empty map (`loading: {}`) is `invalid_asset` under any `$schema` that
  takes the slot. Read the parsed slots as `StratumThemeConfig.assets`, a map of slot name to
  `StratumThemeAssetSlot.single` or `.pair`, each path prefixed with the folder of the file that set it;
  `forMode(dark:)` gives the file a mode shows, and `files` lists every file of the slot. A `.png`, `.jpg`, `.jpeg`,
  `.webp`, or `.gif` file draws as an image, `.svg` as an svg, and `.json` or `.lottie` as a Lottie animation.
  Show a slot with `StratumThemeAssetView.splashScreen`, `.loading`, or `.logo`. A Lottie file, bundled or remote, whose
  pictures together decode to more than 256 MiB, one that several assets name counted once for each, fails to load, so
  the slot shows its `placeholder`. `logo` is the brand mark that the
  brand state icon of `StratumStateSection` and `StratumEmptyStateSection` draws; an empty slot, or a file that fails
  to load, keeps the built-in mark. A theme sets `logo` only under `$schema: stratum-theme/v2.6.0` or later, and an
  earlier file that sets it is `unknown_key`.
- **Border, shadow, and blur tokens** — `border`, `shadow`, and `blur` in `theme.yaml` (format
  `stratum-theme/v2.0.0`) set every border width, drop shadow, and background blur, and the package default carries
  the Figma values. Read them in `build`: `StratumTheme.of(context).border.md` (a `double`; `sm` 0.5, `md` 1, `lg`
  1.5, and `md` is the usual width), `.shadow.level1` to `.level6` (each a `List<BoxShadow>` for
  `WidgetStyle.dropShadow`, colored from the active color set, so dark and high-contrast themes get their own),
  `.shadow.text` (two layers that lift on-color text, in fixed colors that look the same in every set; a theme sets
  `shadow."text"` only under `$schema: stratum-theme/v2.3.0` or later, and an earlier file that sets it is
  `unknown_key`), `.shadow.hover`, `.shadow.hoverLight`, and `.shadow.hoverDestructive` (the two inner layers of the
  hover bevel, the same in every color set), and
  `.blur.level1` to `.level6` (each an `ImageBlurFilter` for `WidgetStyle.backgroundBlur`, sigma half the Figma
  radius): `WidgetStyle(border: Border.all(width: theme.border.md, color: theme.color.border.defaults.normal),
  dropShadow: theme.shadow.level2, backgroundBlur: theme.blur.level3)`. A theme sets `border: {md: 2}`,
  `blur: {"3": 24}`, or a `shadow."2"` list of layers such as
  `{x: 0, y: 4, blur: 8, spread: 0, color: "{color.shadow.secondary}"}`, where `blur` is the Figma blur radius and
  `color` is a quoted hex, a `{palette...}` or `{transparent...}` alias, or `"{color.<group>.<name>}"`, a token of
  each color set; a list of at most 8 layers replaces the default's whole, and `[]` is no shadow. A layer may also
  set `inset: true` (a boolean, `false` when left out): the layer then reads as a public `StratumInnerShadow`, a
  `BoxShadow` subclass, and paints inside the box, whether it sits in `dropShadow` or `innerShadow`; a non-boolean
  `inset` is `expected_shadow` at the layer, and so is `inset: true` on a `shadow.text` layer, since a text shadow has
  no inside. `inset` and the three hover levels need `$schema: stratum-theme/v2.6.0`
  or later; an older file that sets one gets `unknown_key`. Every length a
  theme sets, in `space`, `radius`, `layouts` (the `N` of a `"N%"` too), `border`, `blur`, a layer's `x`, `y`, `blur`,
  and `spread`, and `typography` (`adjustSize`, each `scaleByWindowSize` entry, `spaceHeight`, and `letterSpacing`,
  the `N` of a `"N%"` too, negatives included), is a finite number from -10000 to 10000, and from 0 for `border`,
  `blur`, and a layer's `blur`. A bad value throws `StratumThemeFormatException` with `expected_dimension`,
  `expected_shadow`, or `expected_color` at its path, and a key the default lacks, such as `shadow.7`, is
  `unknown_key`. A `typography` that draws some text at a font size or a line box of 0 px or less is
  `expected_dimension` too: at text scale 1 the package tries every size `s10` to `s56`, with no window size and at
  each one, in every font a tag gives the type, and blames the `adjustSize`, the `scaleByWindowSize` entry, or the
  `spaceHeight` that does it, once per path, in the app and in the `stratum_theme` CLI alike. `AppBorder`,
  `AppShadow`, `AppFilter`, `StratumThemeData.filter`, and `screenBorderRadius` no longer exist; read the screen's
  corner radius from `context.deviceWindow.radius` (see Screen corner radius).
- **System bar look** — `system` in `theme.yaml` (format `stratum-theme/v2.0.0`) sets how the status bar and the
  navigation bar look, in `light` and `dark` and the optional partial overlays `highContrastLight` and
  `highContrastDark`, as `color` does: `statusBarIcons` and `navigationBarIcons` (`auto`, `light`, or `dark`; `auto`
  picks the icon color of higher contrast against what the page paints under the bar), `statusBarColor`,
  `navigationBarColor`, `navigationBarDividerColor`, and `appSwitcherColor` (a quoted hex or a color alias such as
  `"{color.light.background.default.normal}"`), and `statusBarContrast` and `navigationBarContrast` (`true` or
  `false`, Android's own contrast scrim). The package default sets `auto` icons, transparent bars, `false` and
  `true`, and the page background. The bar mode, the rotation lock, and the app switcher label are set in Dart only
  (see System bars): a `system` set holding `barMode`, `orientations`, or `appSwitcherLabel` throws
  `StratumThemeFormatException` with `unknown_key`, a bad icons value `expected_bar_icons`, and a bad flag
  `expected_boolean`.
- **Focus ring look** — `focus` in `theme.yaml` (format `stratum-theme/v2.0.0`) sets the focus ring's theme look:
  `light`, `dark`, and the optional partial overlays `highContrastLight` and `highContrastDark`, each with `outside`
  (`color`, `width`, `gap`) and `inside` (`color`, and a `width` of `hovered` and `focused`). Each color is a quoted
  hex color or an alias to a color token; a color whose alpha is 0 is `expected_color`, and a width of 0 is
  `expected_dimension`, since either hides the ring; a gap of 0 loads. A file that leaves the group out keeps the
  Figma `FocusBorder` look. Read it in code as `StratumTheme.of(context).focus`, a `StratumFocusTokens` of the six
  values for the active light, dark, or high-contrast data.
- **Illustration files** — `illustrations` in `theme.yaml` (format `stratum-theme/v2.2.0`; a `v2.0` or `v2.1` file that
  sets it gets `unknown_key`) holds `files`, an open map of any illustration name to an svg path inside the theme
  folder, or to a `{light: ..., dark: ...}` pair of such paths, and `roles`, the three role colors `ink`, `accent`, and
  `fill`. A name holds none of `.`, `{`, or `}`: one that does is `reserved_char` at its path, as is such a name in
  any other open map of a theme (`palette.app`, `color.<set>.app`, `typography.fonts`, `typography.families`, and
  `extensions` at any depth), so `team.light` is renamed `team-light`. A path follows the rule of an `assets` slot (no leading `/`, no `..` segment) and ends in `.svg`, in any
  case; a path that breaks it, or a value that is neither a path nor a map, is `invalid_asset`. A pair holds exactly
  `light` and `dark`: a third key is `unknown_key`, and a missing half is `required`. The package default's `files`
  is empty. An entry from a higher layer replaces the lower layer's entry of the same name whole, so a pair never
  mixes halves from two layers: a layer that sets only `light` over a lower pair gets `required` at its own `dark`.
  Each role takes a quoted hex color, a palette or transparent alias, or a color set alias such as
  `"{color.brand.normal}"`, which each color set resolves on its own; a role that is none of these is
  `expected_color`, and an alias that names a non-color, a set name (`"{color.light.brand.normal}"`), or a path some
  color set lacks is an error (`alias_not_token` or `unknown_alias`). Roles merge key by key. Read the parsed paths,
  each prefixed with the folder of the file that set it, as `StratumThemeConfig.illustrationFiles`, a map of name to
  `StratumIllustrationFile.single` or `.pair`, and the roles as `StratumThemeConfig.illustrationRoles`.
- **Widget sizes** — `component` in `theme.yaml` (format `stratum-theme/v2.8.0`) holds `default-size`, a widget size name
  (`extra-tiny`, `tiny`, `small`, `medium`, `large`, `huge`, `extra-huge`) for every window size or a map of window
  sizes to names, `disabled-grayscale`, and four timing values. `disabled-grayscale` is a boolean, `false` in the package
  default and when absent: `true` draws every disabled `StratumDisabled` that sets no `grayscale` of its own in
  grayscale (read as `StratumThemeData.disabledGrayscale`), a value that is no boolean is `expected_boolean`, and a
  `v2.5` or older file that sets it is `unknown_key`. A component's sizes are its own metrics in code, not theme keys: a
  v2.6 file that sets any other `component` group is `unknown_key` at the group, and an older file's size groups are dropped
  without an error. Three scalars set the length of one looping motion in milliseconds: `skeleton.shimmer-duration`
  (1250 in the default theme, one skeleton shimmer sweep), `indeterminate-progress-bar.cycle` (1800, one cycle of the
  bar's two segments), and `buffering-bar.cycle` (400, one stripe period); read them as
  `theme.component.skeleton.shimmerDuration`, `theme.component.indeterminateProgressBar.cycle`,
  `theme.component.bufferingBar.cycle`, and `StratumThemeConfig.componentDurations`. One scalar percent,
  `skeleton.shimmer-band` (`80%` in the default theme, written as a string such as `"50%"` or `50%`), sets the share of
  the sweep the shimmer's dark band covers; read it as `theme.component.skeleton.shimmerBand` (0.8) and
  `StratumThemeConfig.componentFractions`, and a value that is not a percent from 10% to 100% is `expected_percent`. A
  layer's value replaces a scalar, and a negative or non-number duration, or one above 60000, is `expected_duration`; 0
  stops the motion (the skeleton shows its plain base color), and a non-zero value below 300 is refused too. An
  `animation.duration` level is likewise 0 or at most 60000. A theme sets `animation.duration.macro` and
  `animation.duration.transition` only under `$schema: stratum-theme/v2.4.0` or later, and an earlier file that sets
  either is `unknown_key`. `animation.duration.transition` names the level a page
  transition takes when its caller sets no duration (`verySlow` in the default theme); a name that is no level is
  `expected_duration`. Read it as `StratumAnimationConfig.transitionLevel`, `StratumAnimation.transitionLevel`, and
  `StratumAnimation.transitionStyle`. A
  layer's `default-size` map replaces the base's whole. A name that is no widget size is `expected_widget_size`, and a
  key of `default-size` that is no window size is `unknown_key`. Read the parsed default size as `StratumThemeConfig.defaultWidgetSize`.
  Code reads the timing values through `StratumThemeData.component`, and the default size as `theme.defaultWidgetSize`; a
  timing value the data lacks throws an `ArgumentError` naming `component.<component>.<property>`.
- Read the theme data, its default widget size, and the window size where a widget sits:
  `context.themeData()` (or `context.themeData(ThemeMode.dark)`), `context.defaultWidgetSize()`, and
  `context.windowSize`. A read with no mode takes the nearest mode a component was given, else the app's; a named
  mode wins. A `StratumThemeApplication` placed below a component given a mode, such as one
  `StratumThemeApplication.wrap` adds, ends that mode for its own body, which takes that application's mode.
  `Theme.of(context)` follows the same rule: below a component given a mode, the Material theme, its icon
  theme and selection colors included, is that mode's, its text theme resolved for the window size there. Content
  the subtree opens into an overlay, such as the combobox list, a tooltip, or a popover, keeps the given mode;
  content opened into a dialog, a modal sheet, another route, or a toast takes the app's mode, unless it sits in a
  component given a mode of its own. Each throws a `FlutterError`: `themeData` and `defaultWidgetSize` name the missing
  `StratumThemeApplication`; the window-size error says how to wrap the app. `defaultWidgetSize()` gives the size
  of the current window size; `StratumThemeData.defaultWidgetSize` is a `StratumByWindowSize<WidgetSize>`, read with
  `valueForWindow`.
- **App-wide component defaults** — `StratumThemeApplication(componentDefaults: (theme) => {MyWidget:
  WidgetStyle(...)}, ...)` restyles every instance of a component type from one place; read it in a component's
  `build` through `StratumWidgetProps.resolveStyle(context, defaults, customStyle)`, never directly; the component
  base declares no `customStyle`, so a component of your own that takes one declares its own field, of its own type,
  and passes it as the third argument. A component drawn in several parts, such as a page layout, a modal layout, or
  a notice, instead takes `componentPartDefaults: (theme) => {ModalLayout: ModalLayoutCustomStyle(...)}`, one parts style
  per component type; read it through
  `StratumComponentDefaults.partsOf<ModalLayoutCustomStyle>(context, ModalLayout)`, null when none is registered, and a
  thrown `FlutterError` naming both types when the registered value is not a `ModalLayoutCustomStyle`. The scrollbar takes
  its app-wide style the same way: `componentPartDefaults: (theme) => {StratumScrollbar:
  StratumScrollbarStyle(look: StratumScrollbarLook.windows, visibility: StratumScrollbarVisibility.always)}`. Each
  bar's own `customStyle` wins field by field, and a bar's `look` param wins over both looks; with no look at any level
  the bar draws `custom`, whatever the running platform. Both builders run
  again whenever the active theme changes, a value they read through it changes, or a builder changes by `==`, and
  `StratumThemeApplication.wrap` copies both to a nested application. A builder reads only its `theme` argument: a
  tear-off of the same method on the same object is `==` to the last one, so when other state it reads changes, pass
  a new closure.
  Below a component given a theme mode, both run again with that mode's theme, so a component inside it, and
  overlay content it opens, resolves its defaults in that mode; overlay content resolves them for its overlay's window
  size, not a size given to the opener. The component's own `build` keeps the defaults of the
  mode above it, and a dialog, sheet, route, or toast opened from inside takes the app's.
  Under `StratumApplication`, pass both to it instead (see App assembly).
