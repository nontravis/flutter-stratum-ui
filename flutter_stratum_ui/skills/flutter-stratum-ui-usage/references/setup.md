# App Setup

## Install

- Add flutter_stratum_ui to the app's `pubspec.yaml` as a git dependency on the `flutter_stratum_ui` folder, then run
  `flutter pub get`. Every app also adds the sha-pinned `cross_cache` override below, since an override in a git
  dependency does not carry over to the app: Stratum depends on `flutter_chat_ui`, whose `cross_cache` 1.1.1 asks for
  `cross_file ^0.3.5+1`, while Stratum's `desktop_drop` needs `cross_file ^0.4.0`, so `flutter pub get` fails to
  resolve without it. Remove the override when a `cross_cache` release resolves without it:

  ```yaml
  dependencies:
    flutter_stratum_ui:
      git:
        url: https://github.com/nontravis/flutter-stratum-ui.git
        path: flutter_stratum_ui

  dependency_overrides:
    # WORKAROUND: cross_cache 1.1.1 requires cross_file ^0.3.5+1; remove when a cross_cache release resolves without this override
    cross_cache:
      git:
        url: https://github.com/nontravis/flutter_chat_ui
        ref: 218b1bb4b015d0053c5b1ae2bd7427bda2bce71d
        path: packages/cross_cache
  ```

- To play files with no engine code of its own, add the opt-in package `flutter_stratum_ui_media` too, from the same
  repository with `path: flutter_stratum_ui_media`. It carries the audio and video engines, so add it only for media.
  Set up each platform as
  [its README](https://github.com/nontravis/flutter-stratum-ui/blob/master/flutter_stratum_ui_media/README.md#set-up-each-platform)
  says.

  ```yaml
  dependencies:
    flutter_stratum_ui_media:
      git:
        url: https://github.com/nontravis/flutter-stratum-ui.git
        path: flutter_stratum_ui_media
  ```

- To play from a web address, Android needs `<uses-permission android:name="android.permission.INTERNET" />` in
  `android/app/src/main/AndroidManifest.xml`, and a sandboxed macOS app the `com.apple.security.network.client`
  entitlement in both `macos/Runner/*.entitlements` files. Linux plays audio but no video.
- Android, iOS, and macOS block a plain `http` address: use `https`, or allow it as the README says.
- On the web, audio from another origin needs that server to send `Access-Control-Allow-Origin`; video does not.
- Windows plays no HLS (`.m3u8`) video.

- An app that carries `dependency_overrides: equatable: ^3.0.0` for flutter_stratum_ui alone drops those two lines: Stratum's
  `toastification ^3.2.2` accepts `equatable` 3. Keep them only when another package in the app graph still pins
  `equatable ^2.x` (`flutter pub deps --style=list` lists its dependents).
- Material types (`ThemeData`, `ThemeMode`, `MaterialApp`, `GlobalMaterialLocalizations`) come from
  `package:material_ui/material_ui.dart`, which `package:flutter_stratum_ui/flutter_stratum_ui.dart` exports, never
  from `package:flutter/material.dart`: the two declare different types, so mixing them fails to compile. Run
  `dart fix --apply --code=migrate_design_widgets` in the app to rewrite its imports. Remove the `flutter_localizations`
  import that only supplied `GlobalMaterialLocalizations.delegates`; the Stratum barrel supplies that name. List
  `material_ui: ^1.11.1` in the app's `pubspec.yaml` only for a file that imports it directly.
- A third-party package that still imports `package:flutter/material.dart` and reads `Theme.of` sees no theme under
  `material_ui`. Wrap the subtree that holds its widget in `MaterialUiCompatibilityBridge`, marked
  `// ignore: deprecated_member_use`, until the package moves to `material_ui`.

## App assembly

- Wrap the app once:

  ```dart
  StratumApplication(
    initialThemeId: savedId,
    onThemeChanged: save,
    themeMode: savedMode,
    webZoom: (child) => StratumWebZoom(child: child),
    appBuilder: (context, stratum) => MaterialApp.router(
      theme: stratum.theme,
      darkTheme: stratum.darkTheme,
      themeMode: stratum.themeMode,
      builder: stratum.builder,
      routerConfig: router,
    ),
  )
  ```

  `stratum.builder` inserts the theme application, the update gate, the notice host (`notices: false` leaves it
  out), web zoom, and two layers no flag leaves out, the modal page header scope and one root `HitOnlyRegion`, outer to
  inner; your router, locales, and providers stay yours. With a builder of your own,
  chain it: `builder: (context, child) => stratum.builder(context, MyWrapper(child: child!))`. `CupertinoApp` and
  `WidgetsApp` take the same `builder`. Add the `## Install` override lines first.
- `appBuilder` runs again on a theme switch, a `StratumApplication` rebuild, a change of window size class, text
  scale, or platform locale, and a Google font face that registers after the app starts: build the router and
  providers outside it. For links that open the app on a page, see [deep_links.md](deep_links.md).
- `themeMode:`, `highContrast:`, and `componentDefaults:` go on `StratumApplication`, which forwards them to the theme
  application; pass `stratum.themeMode` to the app widget. Never set the mode on `MaterialApp(themeMode:)` alone: the
  theme application inside its builder keeps the wrapper's `themeMode` (default `ThemeMode.system`) on every route.
- `controller:` hands in a `StratumThemeController` you hold, which the wrapper never disposes. With one, the preload
  inputs (`initialThemeId`, `onThemeChanged`, `googleFontsTimeout`, `remoteThemes`, `onRemoteThemeError`, `error`,
  `loadingBuilder`) are ignored; with none, the wrapper reads the first five once, at its first build. One
  exception: a rebuild that flips `controller:` from null to one while the widget settings load the null branch
  started is still pending shows `loadingBuilder`, else the background, until that load ends.
- `widgetSettings:` hands in a `StratumWidgetSettingsController` you hold, read once at the first build; with none,
  the wrapper reads the scope above, else makes its own over the default store and places a scope around the app
  for `setting:` on a `PageLayout` or `SplitLayout` below to read (see Widget settings). With `controller:` set, a
  settings controller this app uses must already be loaded.
- `loadingBuilder:` replaces the theme's background color shown until the start theme is active. `error:` is the
  frame for a start theme that fails to load, and the failure reaches only it, so log it there; with none, the failure
  goes to `FlutterError.reportError` and the background stays. Both build above the app widget, with no
  `Directionality` or theme: give a `Text` its `textDirection`.
- `onRemoteThemeError:` gets each kept zip that fails to install, so you delete it and download it again; with none,
  the failure goes to `FlutterError.reportError` instead.
- `updateGate:` wraps the inner layers in your own update gate; see Update gate.
- `noticeHost:` replaces the plain notice host `notices: true` builds; see Notices. Mount one `StratumApplication`
  with `notices: true` per process: the notice host is process-wide, so every other view's wrapper passes
  `notices: false`.
- `systemStyle:` forwards the app-wide system bar style to the theme application; see System bars.
- `componentPartDefaults:` forwards the app-wide parts style per component type to the theme application; see
  Themes, App-wide component defaults.

## Widget settings

- **Opt in per instance** — pass `setting: WidgetSettingKey.global()` to a `PageLayout` or `SplitLayout` to have
  Stratum remember that type's own sizes across every instance, or `setting: WidgetSettingKey.id('mail')` for the
  instances that share that id; with no `setting:` Stratum persists nothing. A stored value wins over a passed
  controller's, each value judged on its own; the controller's own value is the default only where the store holds
  none. The restore at the first build notifies no listener of a passed controller: read it after the first frame,
  not during it.
- **Load before the first frame** — `StratumSplashScreen` and `StratumApplication` load the settings beside the
  start theme, under the same held first frame, so a mounted `setting:` reads the loaded cache at its own first
  build. Pass `widgetSettings:` a `StratumWidgetSettingsController` of your own to call `switchUser` from
  `postload`, or preload it yourself ahead of either wrapper:

  ```dart
  // Without a Stratum wrapper: preload the device box before runApp.
  final settings = await StratumWidgetSettingsController.preload();
  runApp(StratumWidgetSettings(controller: settings, child: const MyApp()));

  // After sign-in, and at sign-out.
  await settings.switchUser('user-42');
  await settings.switchUser(null);
  ```

- **A box per widget type** — a plain app widget reads and writes its own settings through
  `StratumWidgetSettings.of(context, namespace: 'acme.inbox_filter')`, a declared, package-prefixed namespace that
  returns a `StratumWidgetSettingBox`: `box.global` is the part every instance of that widget type shares, and
  `box.id('mail')` the part shared only by instances carrying that id; `global` and an `id` never mix values, and
  neither leaks into another widget type's box. Each part has `getBool`/`setBool`, `getInt`/`setInt`,
  `getDouble`/`setDouble`, `getString`/`setString`, and `getStringList`/`setStringList`, plus `remove`; a write
  rebuilds only the readers of that value.

  ```dart
  final box = StratumWidgetSettings.of(context, namespace: 'acme.inbox_filter');
  final unreadOnly = box.global.getBool('unread_only') ?? false;
  ```

- **Per signed-in user** — `controller.switchUser('user-42')` loads that user's values, then swaps every reader at
  once, so no default frame shows under the new user; `switchUser(null)` returns to the device box at sign-out.
  `controller.clearUser('user-42')` clears only that user's Stratum keys, such as at account deletion.
- **Reset** — `controller.resetId(namespace, id)`, `controller.resetType(namespace)`, and `controller.resetAll()`
  reset by id, by type, or every Stratum setting of the current user; reset never touches the host app's own
  keys or another user's.
- **Swap the store** — the default store is `StratumSharedPreferencesSettingStore`, over `shared_preferences`.
  `StratumMemorySettingStore` is the in-memory one for tests; pass it to your own
  `StratumWidgetSettingsController(store: StratumMemorySettingStore())`.
- **Theme persistence stays the app's** — widget settings are their own store, separate from the theme id the app
  saves through `onThemeChanged`; this feature adds no persistence to the theme runtime.
- **Widget tests** — install `SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty()` in
  `setUp` (for example in `flutter_test_config.dart`) so every wrapper's own default store loads an empty box, or
  pass `widgetSettings:` a controller preloaded over `StratumMemorySettingStore`; with neither, a `StateError` about
  the missing platform instance reports once through `FlutterError.reportError`, which fails a `testWidgets` test
  that pumps `StratumSplashScreen` or `StratumApplication` with no theme controller, so add one of the two setups
  before pumping either.

## System bars

- **The theme's look** — `StratumTheme.of(context).systemStyle` is the theme's `SystemStyle` for the active mode: the
  look of the status bar and the navigation bar from the theme file's `system` set (see System bar look), with no bar
  mode, rotation lock, or app switcher label. `AppSystemUI` and `systemOverlayStyle` no longer exist, and the Material
  theme sets no app bar overlay style.
- **App-wide** — `StratumThemeApplication(systemStyle: SystemStyle(...))`, on both constructors, sets the app-wide
  layer over the theme's look: any look field, plus `barMode` (`SystemBarMode.edgeToEdge`, `immersive`,
  `immersiveSticky`, `leanBack`, `topOnly`, or `bottomOnly`), `orientations` (such as
  `[DeviceOrientation.portraitUp]`), and `appSwitcherLabel`, passed in the user's language. A null field takes the
  layer below. The application leaves the platform's own bar mode and rotation lock untouched until some layer sets
  `barMode` or `orientations`; once one has, an unset field falls back to `edgeToEdge` and no lock. An app that locks
  rotation in `AndroidManifest.xml` or hides the status bar in `Info.plist` keeps that native setting on its own, but
  once any page sets `orientations` or `barMode`, declare the app-wide lock or mode here instead, since Flutter
  cannot read the native value back. The application applies the merged style after each frame and is the
  one writer of the system chrome: never call `SystemChrome.setSystemUIOverlayStyle`, `setEnabledSystemUIMode`, or
  `setPreferredOrientations` yourself, and never set `AppBar.systemOverlayStyle` to force the icons; set
  `statusBarIcons` instead. The application paints `statusBarColor`, and on Android `navigationBarColor` with its
  `navigationBarDividerColor` line, under the bars itself, above every page, and sends the platform transparent bar
  colors, so a bar color shows on Android and on iOS; leave a bar color transparent for an edge-to-edge page. With
  three-button navigation on Android 15 and later, in an app that targets API 35 or later, the system covers the
  navigation bar, a `navigationBarColor` included, with 80% black under light icons or 80% white under dark ones; set
  `navigationBarContrast: false` to drop that strip. Never set the window's navigation bar color natively: the package
  replaces it at its next pick. An app that opts out of edge-to-edge keeps its own bar color. `auto` icons pick light or
  dark against what paints under each bar, the bar color the topmost, else the theme's page background; with no label
  set, the app widget's `title` shows, except a web router app with no `title:` of its own, which builds no `Title`
  widget to read — pass `title:` or an app-wide `appSwitcherLabel`. On the web only the label and `appSwitcherColor`,
  the browser theme color, apply; the bar mode and the rotation lock apply on Android and iOS only, and a platform that
  ignores a setting shows no error.
- **Per page** — wrap any screen, or a part of it, in `SystemStyleScope(style: SystemStyle(...), child: ...)`, with
  or without a page layout and on any router: its look fields apply at a bar its child covers, and its `barMode`,
  `orientations`, and `appSwitcherLabel` apply while its child paints. A dialog or sheet over the page keeps them, a
  pushed page with no scope returns to the app-wide style, and pop restores the page's own, with no
  `NavigatorObserver` and no restore code; only the shown tab of an `IndexedStack` counts. An inner scope wins field
  by field over an outer one. Pass the label in the user's language.
- **Fill under a bar** — wrap every surface that paints under the status bar or the navigation bar, such as a
  header, a full-screen video, or a translucent scrim, in `SystemBarFill(color: <the color it paints>, child: ...)`,
  so `auto` icons pick the color of higher contrast against it. A translucent color blends over the fills beneath it.
  Neither `SystemStyleScope` nor `SystemBarFill` paints, adds a semantics node, takes focus, or handles a gesture; a
  bar color a scope sets, the application paints under the bar.

## Keyboard shortcuts

- **Declare once** — `StratumKeyboardShortcut(id: 'save', keys: [StratumKey.primary(), StratumKey.character('S')],
  onInvoked: save)` names one shortcut: the `keys` that bind it and the key caps that hint it are the same list. An
  empty `id` or an empty `keys` asserts in debug builds; `disabled: true` keeps the keys from running anything, an
  outer scope's shortcut included, and shows its caps dimmed.
- **`primary`** — `StratumKey.primary()` is Command on macOS and iOS and Control on every other platform, so one
  declaration serves every platform; the browser's operating system picks it on the web. A cap draws and speaks the
  key it stands for. Use it for the main chord (save, post, find) and name `StratumKey.command()` or
  `StratumKey.control()` only for a chord that must stay on that one key.
- **Scope** — wrap the app's navigator, through the app widget's `builder`, in
  `StratumShortcutScope(shortcuts: [...], child: child!)` for app-wide shortcuts, and wrap a screen in its own
  `StratumShortcutScope` for that screen's. A shortcut runs once when its keys are pressed while its scope shows, as
  soon as the screen shows and wherever the focus sits; a scope on a route another route covers runs nothing. The held
  Control, Option, and Command must equal the declared ones. Shift must match too beside a letter of any script, a
  digit, or a named key (Enter, an arrow, Tab, F5), so Command S and Command Shift S are two shortcuts and Shift Enter
  never runs on Enter; a printable symbol such as `?` or `+` matches the character typed with or without Shift (so
  `StratumKey.character('?')` runs on Shift and /). Holding the keys down runs it once. A disabled shortcut runs nothing
  and keeps an outer scope from running the same keys. The scope nearest the focus runs keys an outer scope also
  declares; the outer one does not. A key the focused widgets leave unhandled goes, in order, to the scopes on the
  screen the focus sits in, nearest first; then to every other shown scope on the screen, innermost first (deepest
  first, in tree order among equals), each walking out through the scopes around it not yet tried; then to the scopes
  above every route, such as the app scope, nearest first. The first that declares the keys decides, and a disabled
  shortcut stops every later scope, so one press runs at most one shortcut: a screen scope beats the app scope, a list
  pane and a detail pane each run their own keys wherever the focus sits, and of two side-by-side scopes declaring the
  same keys only the first in tree order runs. A scope hidden while mounted (an `IndexedStack` page not selected,
  `Offstage`, `TickerMode` off, `ExcludeFocus`) runs nothing unless the focus sits inside it. A menu, a popover, or a
  menu sheet keeps the shortcuts of the screen that opened it; an open menu or menu sheet closes after one runs. A modal
  route reads only the app scope and its own scopes. A focused text field keeps each key it types or handles itself
  (letters, digits, Space, Enter, Tab, arrows, copy, Escape) unless Control, Option, or Command is held for a typed key,
  Enter, or Tab; a key it leaves unhandled runs the shortcut. Two shortcuts with equal keys in one scope, Shift ignored
  beside a symbol, assert in debug builds; a release build runs the one declared last. Two shortcuts with one `id` in
  one scope assert too.
- **Press answer** — when the keys run a shortcut, a `StratumButton` that shows it draws its pressed look for 100 ms,
  and so does a menu row whose caps are hidden; raised caps sink instead, so a row that shows them keeps its fill, and
  a split row answers on its control side. A `StratumDropdown`, `StratumTagDropdown`, `StratumIconDropdown`,
  `StratumTextDropdown`, `StratumTextInput`, or `StratumTagInput` shows its focused border for the same 100 ms and
  takes no focus by itself; call `focusNode.requestFocus` in `onInvoked` to move the focus there. The app sets nothing.
  A tap shows only its usual look. No key answer shows for a disabled or turned-off shortcut, for a disabled or loading
  component, or when a focused text field or a nearer scope's shortcut takes the keys.
- **Focus ring after a shortcut** — when the keys run a shortcut whose `onInvoked` moves the focus, or opens a dialog
  or a menu that takes it, the component that gets the focus shows its focus ring as after Tab, also after a mouse
  click, when the focus moves at once or in the next frame; a focus moved after an `await` follows the last input. The
  next pointer press hides it. A Command or Control shortcut that leaves the focus where it was changes no ring; any
  other key shows it as before.
- **Override by id** — `StratumApplication(shortcutOverrides: {'save': StratumShortcutOverride.keys([...])})`
  replaces the keys of every shortcut with that id, in every scope and cap, without editing the declarations.
  `StratumShortcutOverride.platforms({TargetPlatform.windows: [...]})` replaces them only on the platforms it names;
  every other platform keeps the declared keys. `StratumShortcutOverride.off()` binds nothing and hides the caps, and
  leaves the keys to an outer scope. Each key list holds exactly one key besides the modifiers and passes the same
  checks as a declaration: equal keys in one scope and, on the web, a browser-kept key assert in debug builds. An
  override for an id no shortcut declares raises nothing and applies once a scope declares the id.
- **EndUser choices** — the app's own settings screen calls `StratumShortcutChoices.of(context)`:
  `await setKeys('save', [...])` binds new keys, `await turnOff('save')` binds nothing and hides the caps, and
  `await reset('save')` returns to the override or the declared keys; each completes once the choice is stored. A
  choice wins over `shortcutOverrides`. `setKeys` returns a `StratumShortcutChoiceResult` to `switch` over:
  `StratumShortcutChoiceDone`; `StratumShortcutChoiceInvalid` when the keys hold no key, or more than one, besides
  the modifiers; `StratumShortcutChoiceReserved(key)` for a browser-kept key on the web; or
  `StratumShortcutChoiceTaken(otherId)` when another shortcut holds the keys in a mounted scope that declares the id,
  or one above or below it (a screen never opened cannot be checked). A refusal keeps the old keys. Choices are kept
  in the widget settings of `StratumApplication` under the `stratum.keyboard_shortcuts` namespace, so they survive a
  restart, follow `switchUser`, and go with `resetAll` or `resetId('stratum.keyboard_shortcuts', id)`. With no
  widget settings they last while the app stays mounted; with no `StratumApplication`, while the outermost
  `StratumShortcutScope` does.
- **Hint visibility** — `StratumApplication(shortcutHintVisibility: StratumShortcutHintVisibility.auto)`, the
  default, shows the caps only where a hardware keyboard is in use: always on macOS, Windows, and Linux; on iOS and
  Android while the OS reports a connected hardware keyboard (a QWERTY one that is not hidden on Android); on the web
  from the start until a touch, and again after a hardware key. `always` shows them everywhere and `never` nowhere.
  The shortcut's keys run it whether its caps show or not. With no
  `StratumApplication`, the outermost `StratumShortcutScope` follows `auto`. A simulator, an emulator, or a Device Hub
  can report a keyboard that is not there; check on a real device.

## Ask before the macOS window closes

An `UnsavedChangesGuard` hears a quit (Command-Q, or Quit in the menu) with no setup, but not the red close button: a
standard Flutter window closes before Flutter is told. Add these lines to the main window's Swift file in
`macos/Runner/`, and keep what your `awakeFromNib` already does:

```swift
class MainFlutterWindow: NSWindow, NSWindowDelegate {
  override func awakeFromNib() {
    // ... the lines already here ...

    self.delegate = self
    NotificationCenter.default.addObserver(
      forName: Notification.Name("StratumCloseQuestionAsked"), object: nil, queue: .main
    ) { [weak self] _ in self?.showForQuestion() }

    super.awakeFromNib()
  }

  // Shows a minimized or hidden window, so the question is seen.
  private func showForQuestion() {
    NSApp.unhide(nil)
    if isMiniaturized { deminiaturize(nil) }
    makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }

  // Asks Flutter before the window closes: a refused quit keeps the window.
  func windowShouldClose(_ sender: NSWindow) -> Bool {
    NSApp.terminate(nil)
    return false
  }
}
```

- **The window-close function** turns a press of the red button into a quit of the app, which Flutter can refuse. So the
  button always quits the app; leave this function out of an app that runs on with no window. Without it the red button
  closes the window with no question, and the app quits and loses the unsaved changes.
- **The show function** runs when the guard asks, and brings a minimized or hidden window to the front. Without it the
  alert waits in that window until the user opens it. On Windows and Linux it always waits there: no such lines exist.

A window your app orders out itself, as a tray app does, counts as closed, so a quit from the tray menu passes with no
alert and loses unsaved changes: in that menu's action, show the window first, then quit.

These lines, and the alert on Windows, have not been tried on a real window yet. The macOS quit and the Linux close were
tried only in a test app of its own, not with this package's code. Try each in your app before you release it.

## When a Linux app crashes as it closes

A Linux app that is drawing at the moment it closes, such as one with a spinner on screen, may crash as it ends, with or
without an `UnsavedChangesGuard`: the process ends while Flutter still draws. This is an open Flutter bug,
[flutter/flutter#132404](https://github.com/flutter/flutter/issues/132404). The lines below may help. Put them in
`my_application_shutdown` in `linux/runner/my_application.cc`, and keep any lines of your own in it:

```cpp
// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // WORKAROUND: Flutter still draws while exit() runs, which can crash the app
  // (flutter/flutter#132404); remove when that issue is fixed.
  GList* windows = gtk_window_list_toplevels();
  g_list_foreach(windows, reinterpret_cast<GFunc>(g_object_ref), nullptr);
  g_list_foreach(windows, reinterpret_cast<GFunc>(gtk_widget_destroy), nullptr);
  g_list_free_full(windows, g_object_unref);

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}
```

They destroy every window of the app before the process ends. A test app drawn by software, with no graphics card, did
not crash in 32 closes with them. On a real graphics card, a report in that issue found almost no change from destroying
the windows. So close your own app many times on the machines you support before you release it.
