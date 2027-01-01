# Feedback

## Toast

**When to use and not:** Show a short notice from one call, as a float toast in a screen corner or a solid snackbar
along a screen edge, above every route; never make its action the only way to do that action. For work that takes time,
show one busy notice and end it with its outcome.

**Short example:** Place one host, then call `context.showToast(message: 'Saved')` from any context below it.

- Under `StratumApplication`, pass `noticeHost:` to customize the host, or keep `notices: true`, instead of placing
  one yourself (see App assembly).
- **`StratumToastHost`** — place it once in `MaterialApp.builder`, below `StratumThemeApplication` and above the app's
  navigator, so every notice shows above every route, modal routes included. It wraps `toastification` itself: call
  `context.showToast(...)`, never `toastification.show`, since a raw call can freeze the wrong per-alignment config.
  An app that already wraps its root in its own `ToastificationWrapper` keeps it; the host adds none. One solid notice
  shows at a time (further ones queue in call order), and float notices stack up to 3 per corner, the newest nearest
  the screen edge; a fourth closes that corner's oldest.
  Up to two older float notices sit behind the newest, each the same card scaled down and peeking past the card in
  front; an app `builder` look scales and moves back the same way. The plain look's content fades out behind the
  newest, while a builder look's content stays. Hover, focus inside, a tap on an older card, or the focus shortcut
  expand the stack to whole notices; every close timer pauses while it is expanded, and a tap outside collapses it.

  ```dart
  MaterialApp(
    builder: (context, child) => StratumThemeApplication(
      themes: themes,
      themeMode: ThemeMode.system,
      child: StratumToastHost(child: child!),
    ),
    home: HomePage(),
  );
  ```

**Key props:** On the call, `message` (required), `title`, `kind`, `accent`, `layout`, `size`, `primaryButton`,
`secondaryButton`, `link`, `icon`, `showIcon`, `showCloseable`, `isBusy`, `placement`, and `customStyle`.

- **`context.showToast`** — shows one notice from any context under the host: `message` (required), `title` (null draws
  none), `kind` (`FeedbackState.info`, `.positive`, `.warning`, `.negative`, or null, the default: the neutral look with
  the info icon, and no kind name read), `accent` (a `StratumFeedbackAccent`, the enum Alert, InlineAlert, Callout,
  InlineCallout, and Toast share: `light` by default, `medium`, `strong`), `layout` (`StratumToastLayout.card` by
  default, `.inline`, or `.compact`, a short pill), `size` (two steps: `WidgetSize.medium`, which every smaller size takes, or `.large`, which every larger one
  takes; null takes the theme's default size for the window),
  `primaryButton` and `secondaryButton` (each your own `StratumButton`), `link` (your own `StratumLinkText`), `icon`
  (a widget drawn in place of the kind's icon, at the icon's size), `showIcon` (default true; false draws no icon, and
  a screen reader still reads the kind name), `showCloseable` (default true; false draws no close button and turns the
  swipe off; it waits while the notice is busy, so a busy one keeps both), `isBusy` (default false; true is for work
  that still runs: a spinner draws in place of the kind's icon and of `icon`, none with `showIcon` false, a screen
  reader reads the built-in loading label after the kind name, and no close timer runs), and `placement`. A style, size, or theme mode a button leaves unset takes the notice's default for its
  slot: shaded on the light and medium accents, filled brand on a strong notice with no kind, filled on a strong kind,
  and ghost for the secondary; a card draws small buttons at `medium` and medium ones at `large`, an inline row small ones
  at both, the link is medium everywhere, and a value you set wins. On a strong kind but warning the buttons draw in dark mode and
  the link in the app's mode. On a strong warning the primary draws in dark mode, the secondary and link in light mode.
  On a strong notice with no kind the secondary draws in the mode of its surface, dark or light; the
  primary and link keep the app's mode, or take light mode on a light surface.
  In the Figma look a link that leaves `isExternal` unset shows the outside mark; a `builder` that draws
  the link sets its own mark. A tap on a slot runs its `onPressed`, then closes the notice; a button or link with no
  `onPressed`, or set `disabled`, counts as no action for the close time. A call with no host above throws a `FlutterError` naming `StratumToastHost`.
  An empty `message` or `title` asserts in debug builds.

  ```dart
  context.showToast(
    title: 'Saved',
    message: 'Your changes are saved.',
    kind: FeedbackState.positive,
    accent: StratumFeedbackAccent.medium,
    primaryButton: StratumButton(label: 'Undo', onPressed: undo),
  );
  ```
- **`StratumToastController`** — what `showToast` (and `StratumToastHostState.show`) returns; ignore it for a notice
  that never changes. `update(...)` states the notice's whole content in place: `message` is required, and a `title`,
  `kind`, button, `link`, `icon`, `showIcon`, `showCloseable`, or `isBusy` you leave out takes its `showToast`
  default, so restate every value you want to keep; only `accent` left out stays the notice's own. The layout, size,
  placement, and `customStyle` never change. Each update starts the close time again (none while busy), and a pause
  in force holds it. An update with `isBusy` false, to a float notice behind others in a collapsed corner, brings it to
  the front of its stack. Each changed message is spoken, so skip percent ticks. `close()` closes the notice, or takes a
  waiting solid one out of the queue. Closing a busy notice (close button, swipe, Esc, dismiss action, a button, the
  link, or a 4th notice in its corner) does not lose its outcome: the first update with `isBusy` false shows it as a
  new notice, which the controller then holds. A Cancel button's callback calls `controller.close()` so that no
  outcome shows. A tap on a button or the link runs its callback, then closes the notice, so a result that
  `update` sets inside that callback is not seen; call `showToast` for it. Once the notice ended (closed while not busy, `close()`, `dismissAllToasts`, or its host leaving),
  both calls do nothing.

  ```dart
  final notice = context.showToast(message: 'Uploading', isBusy: true);
  notice.update(message: 'Processing', isBusy: true);
  await upload;
  notice.update(message: 'Uploaded', kind: FeedbackState.positive);
  ```
- **`context.dismissAllToasts()`** — closes every notice at once, float and solid, and empties the solid queue, so no
  waiting notice shows later; it does nothing while none shows or waits, runs no exit animation under reduced motion,
  and returns focus from a notice that held it. Call it on logout and on account switch, as
  `ScaffoldMessenger.clearSnackBars()` serves snack bars, so a notice from the ended session never reaches the next
  one.

  ```dart
  Future<void> logOut(BuildContext context) async {
    context.dismissAllToasts();
    await auth.signOut();
  }
  ```

**Variants:** Three layouts, two sizes, three accents, four kinds or none, float or solid placement, and the Figma look or
the app's own.

- **`StratumToastLayout`** — `card` (the Figma Toast: the icon beside the title above the message, the buttons and the
  link under the text, the close button at the top end; a message of one line with no title, button, or link sits on
  the card's middle with the icon and the close button) or `inline` (the Figma InlineToast: one row of the icon, the
  title before the message, the link and the buttons, then the close button). An inline row that does not fit wraps the
  message and moves the buttons under the text, as the inline alert does; no text is cut. `compact` (the Figma
  CompactToast) is a pill as wide as its icon and message, for a two to four word confirmation such as "Copied". With
  a title, a button, or a link, or along a solid edge, it draws as the inline row. A compact notice that is not busy
  draws no close button and takes no swipe, whatever `showCloseable` says: it closes by its 4 s timer, the screen
  reader's dismiss action, or `dismissAllToasts`. A busy one has a spinner and a close button. It draws a `medium`
  accent as `light`, since a pill has no bar.
- **`accent`** — `light` draws the popover fill with a thin border, `medium` adds a bar in the kind's icon color (on top
  of a card, at the start of an inline row), and `strong` fills the notice with the kind's color, or the inverse surface
  with no kind. A strong warning keeps the light theme's dark text on its yellow fill in every theme.

- **`StratumToastPlacement`** — `const StratumToastPlacement.float(StratumToastCorner.bottomEnd)` for a corner
  (`topStart` … `bottomEnd`, start and end following the text direction), or
  `const StratumToastPlacement.solid(StratumToastEdge.top)` for a full-width bar at an edge. Omitted placement defaults
  by window size: bottom center on mobile and tablet, bottom start on desktop.
- A bottom float or solid notice sits directly above the current page's `footer` or floating `bottom`, whichever is
  higher, with `bottom`'s gap under it on a tablet or larger window. It moves above `bottom` once `bottom`'s show
  motion ends and back down once its hide motion ends; a `bottom` that changes height moves it with no page rebuild.
  A page nested in another's body places it above the highest of its own and the outer pages' `footer` and `bottom`.
  Where the notice does not fit there under the page's `header`, as on a phone on its side, it rests right under the
  header and reaches down over what it would have rested above, unless that would put it behind the keyboard.
  While a route of a modal show function covers the page, a notice sits against the screen edges, not the page's areas; a
  route opened with `useRootNavigator: false` covers only the pages inside its navigator.
- The Figma look draws every value from theme tokens, each kind with its own icon as well as color; a float notice's
  corner next to a rounded screen corner follows the screen's curve, but for the pill, which keeps its round ends. Pass
  `StratumToastHost(builder: (context, notice) => ...)` for your own look instead; placement, timing, and the
  announcement stay the host's. A solid notice's Figma-look fill declares itself under the status bar or home
  indicator, as a page layout's fills do, so the bar icons stay readable over it; your own look declares its own fill.
  `customStyle` on the call wins over the theme and the app-wide notice style, field by field.
- **`StratumToastPlainLook(notice:, corners:)`** — the Figma look is public and draws every layout, by `notice.layout`.
  Wrap it inside your `builder` look
  (`builder: (context, notice) => Padding(padding: ..., child: StratumToastPlainLook(notice: notice))`) to keep the
  Figma look at the host's placement, timing, and announcement. Or draw one notice alone, outside any host, from a
  `StratumToastNotice` you build yourself (a catalog page does): it shows the icon, the title, the message, the buttons
  and the link, and a card's, row's, or busy pill's close button, with the kind's name and the close label from the
  notice and the platform tap target, but it starts no timer, adds no motion beyond a busy notice's spinner, and makes
  no announcement, so only the notice's `close` (run by the close button and after a button's or the link's callback)
  removes it. A null `corners` takes the Figma radius of the notice's layout and size. Give it a bounded width: a card
  or a row fills it, and throws a layout error under an unbounded one (a `Row` child, a horizontal list). A compact
  notice hugs its content under a loose width and fills a tight one, so wrap it in an `Align` to get the pill.
- **`StratumToastMetrics`** — `StratumToastMetrics.of(layout, size)` holds the lengths Figma leaves unbound (least width
  and height, icon side, gaps, border widths), and `StratumToastMetrics.radiusOf(theme, layout, size)` the token-bound
  corner radius; `WidgetSize.medium` and below take the medium step, with a 20 px icon, every larger size the
  large one, with a 24 px icon.

**Slots:** `builder` on the host replaces the look of every notice.

- **Your `builder` look** — the host gives it the notice's full slot: the theme's notice width, capped by the window,
  in its corner, so draw at that width and never place or size the notice yourself. From the `StratumToastNotice`,
  pad your content by `notice.insets` (a solid notice's status bar or home indicator; zero on a float), place
  `notice.primaryButton`, `notice.secondaryButton`, and `notice.link` as they are (a tap on one runs its callback, then
  closes the notice; a copy or a rebuilt widget does not), draw `notice.icon` in place of the kind's icon, and draw no
  icon when `notice.showIcon` is false and no close button when `notice.showCloseable` is false (the host hands true
  for a busy notice), draw your own busy mark when `notice.isBusy` and label it, close through
  `notice.close()` from your own close button and any other control of yours, so the queue, the focus return, and the
  timers stay right, and label the close button with `notice.closeLabel` and the kind's icon with `notice.kindLabel`,
  the same names the announcement speaks. Merge `notice.pageSnack` then `notice.customStyle` over your own style to
  keep the style order. A compact notice that is not busy takes no swipe under a `builder` either. Your look gets
  `notice.layout` as `compact` even when the app never asks for it, from the media viewer's success notices among others, so an
  exhaustive `switch` on the layout needs that case.

**Responsive props:** An omitted `placement` follows the window size, and the notice width is capped by the window (see
Variants and Slots).

**Accessibility:** The host times, closes, announces, and focuses every notice.

- A notice closes after 4 s, or 8 s with any button or link that has a callback and is not disabled
  (`primaryButton: StratumButton(label: 'Undo', onPressed: undo)`); hover, focus, and touch pause it, and a notice with
  a button or a link never closes by itself while a screen reader runs. A swipe while the close button shows, the close
  button, the screen reader's dismiss action (every notice carries one), or Esc while focus is inside it closes a
  notice; a tap on a button or the link runs its callback, then closes it. Each notice announces once on show, and again
  when an update changes its kind, title, or message: the kind's name, the title, then the message, taking no focus. Tab
  and a screen reader reach the icon, the title, the message, the buttons and the link in their drawn order, then the
  close button.
- **`StratumToastHost(closeButtonLabel:, kindLabels:)`** — replace the built-in close-button label and, per
  `FeedbackState`, the kind's name; each reaches the announcement and the accessible names alike, and a kind missing
  from `kindLabels` keeps its built-in name. An empty `closeButtonLabel` or an empty name in `kindLabels` asserts in
  debug builds.
- **`StratumToastHost(focusShortcuts:, focusShortcutHint:)`** — a host shortcut moves focus into the newest notice on
  screen that holds a control, from any page or dialog, to its first button or link, else its close button; it does
  nothing while none does. Platform-ordered by default: Option+T then F8 on macOS and iOS, since F8 is a media key
  there, and F8 then Alt+T elsewhere. Pass your own `focusShortcuts` to replace the keys, `const []` to turn the
  shortcut off, and `focusShortcutHint` to replace the announcement's hint, which otherwise names the first key; the
  hint speaks on desktop and web only. An empty `focusShortcutHint` asserts in debug builds.
- A notice's button or link is never the only way to do what it does: offer it in your own page too, as Gmail offers
  undo on its `z` key beside the notice's Undo, since a notice can close, or sit under a pushed route, before the end
  user reaches it.

**Related:** App assembly in [setup.md](setup.md) passes `noticeHost:`. The Figma page Toast (Notification, Snackbar)
holds the designed look; the index in [SKILL.md](../SKILL.md) gives its status.

**Catalog path:** Feedback / Toast / Toast, Feedback / Toast / Inline toast, Feedback / Toast / Compact toast

## Placeholder page

**When to use and not:** Fill the body of a page whose screen is not built yet; the app's own page and navigation keep
the app bar and the back action.

- **`StratumPlaceholderPage`** — put `StratumPlaceholderPage()` in the body of a page whose screen is not built yet.
  It fills the space it gets and shows the built-in title "Coming soon" (Thai "เร็วๆ นี้" for a Thai locale), centered.
  `title` replaces that title, also for screen readers; `message` adds centered text below it; `icon` adds an icon
  above it, sized 48 in the theme's secondary icon color and skipped by screen readers. The title reads as a heading.
  It adds no app bar or back button: the app's own page and navigation carry them. Text wraps, and the page scrolls
  when it is taller than its space.

**Short example:** `StratumPlaceholderPage(message: 'Coming in the next release.', icon: Icon(PhosphorIconsRegular.hammer))`

**Key props:** `title` (null keeps the built-in title) and `message` (null shows none); an empty `title` or `message`
asserts in debug builds.

**Variants:** —

**Slots:** `icon`: any widget, laid out at the page's icon size whatever size it asks for; an icon with its own `color`
keeps it.

**Responsive props:** —

**Accessibility:** The title reads as a heading and the icon is skipped; the icon keeps its size at any text scale while
the text wraps and the page scrolls.

**Related:** Slot marks one place inside a layout instead of a whole screen.

**Catalog path:** Feedback / Placeholder page

## Update gate

**When to use and not:** Gate the app on its own update check: a required update or maintenance replaces every page, an
optional update opens the app's dialog over them. It draws nothing and calls no store.

**Short example:** Pass `updateGate:` to `StratumApplication`, or place the gate yourself in `MaterialApp.builder`.

- Under `StratumApplication`, pass `updateGate: (child) => StratumUpdateGate(..., child: child)` instead of placing
  the gate yourself (see App assembly).
- **`StratumUpdateGate`** — wrap the app's navigator in `MaterialApp.builder`, below `StratumThemeApplication`, so the
  gate covers every route. It asks your `UpdateChecker` and draws nothing itself: `builder` returns your own screen
  for each `UpdateGateState`.

  ```dart
  MaterialApp(
    builder: (context, child) => StratumThemeApplication(
      themes: themes,
      themeMode: ThemeMode.system,
      child: StratumUpdateGate(
        checker: AppUpdateChecker(),
        builder: (context, gate) => switch (gate) {
          UpdateGateRequired() => const ForceUpdateScreen(),
          UpdateGateMaintenance(:final retry, :final checking) =>
            MaintenanceScreen(onRetry: checking ? null : retry),
          UpdateGateAvailable(:final dismiss, :final checking) =>
            UpdateDialog(onLater: dismiss, busy: checking),
        },
        child: child!,
      ),
    ),
  );
  ```

**Key props:** `checker` (the app's `UpdateChecker`), `builder` (the app's screen or dialog for each `UpdateGateState`),
and `child` (the app's navigator), all required.

- **`UpdateChecker`** — implement `Future<UpdateStatus> check()`: read your remote settings, package version, and
  store version, and answer `UpdateStatus.upToDate`, `.available`, `.required`, or `.maintenance`. The package calls
  no store, plugin, or backend. A thrown error shows the app, never a lockout; log it in your checker. The gate asks
  when it mounts, on each return to the foreground, and on `retry`, one ask at a time, and sets no time limit: give
  `check` your own timeout.

**Variants:** `UpdateGateRequired` and `UpdateGateMaintenance` replace the navigator; `UpdateGateAvailable` opens a
dialog over it.

- **Full screens** — `UpdateGateRequired` (no way on) and `UpdateGateMaintenance` (call `retry`) replace the
  navigator, so a Navigator-owned stack starts over once the gate shows the app again; a router the app builds
  outside the gate keeps its location. A route link the platform pushes while
  a full screen shows is kept and opens after the screen closes; on an `available` answer the dialog then shows over
  that page, unless a slow redirect replaces the pages after it opens. Screens swap with no animation. While a later
  ask runs, the gate keeps the shown screen and sets `checking`: show a busy cue and disable retry, since a retry
  during an ask does nothing. Your update button runs your own store or installer code; the gate takes no update
  callback. Each screen opens as a screen of its own: focus
  moves in, and a screen reader announces it. A tooltip or a text field works on it, since it sits in an overlay of the
  gate's own. No navigator exists while a full screen shows: build it without routes or dialogs of its own, and guard
  any global `navigatorKey` use, such as from a push-notification handler, against a null `currentState`.
- **The update dialog** — `UpdateGateAvailable` opens your dialog once per gate lifetime, as a route on your app's
  navigator over the page it shows; a new launch may offer it again, since the package stores nothing. Draw its scrim
  and card yourself: the route paints nothing and runs no transition. While it shows, taps, focus, and screen readers
  stay away from the pages behind it, focus moves into it, and Tab stays inside it. The Android back button closes the
  dialog alone, so the user stays on the page they were on, and Esc calls `dismiss`. Call `dismiss` from your later
  button, and from a scrim tap if you want one. A later ask that answers anything but `available` — up to date,
  required, maintenance, or a failure — closes it first. The gate needs a navigator below it, as `MaterialApp.builder`
  gives.

**Slots:** `builder` returns every screen and dialog; the gate draws none of its own.

**Responsive props:** —

**Accessibility:** Each full screen takes focus and a screen reader announces it; the dialog holds focus and Tab, the
Android back button closes it, and Esc calls `dismiss`.

**Related:** App assembly in [setup.md](setup.md) passes `updateGate:`.

**Catalog path:** Feedback / Update gate

## Unsaved changes guard

**When to use and not:** Ask before a form or editor page with unsaved changes closes. A page that saves as the user
types needs none, and a confirm for an action on the page takes `StratumAlertModal`.

**Short example:** Own an `UnsavedChangesController` in the page's `State`, wrap the page in the guard, and dispose of
the controller.

- **`UnsavedChangesGuard`** — a back button, the system back, Esc, and the close button, a drag, or a tap outside of a
  modal around it keep the page and open one warning alert with a destructive Leave button and a Stay button; focus
  starts on Stay. Leave goes on the way the user asked and hands the pop result to the page they left: from the first
  page of a nested navigator it pops the page around that navigator, with no result, and from the first page of the app
  it calls `SystemNavigator.pop`. Stay, Esc, back, and the alert's close button keep the page.
- Put the guard inside a page, below the app's `Navigator`, not in `MaterialApp.builder`: with no navigator above it, it
  fails an assertion in a debug build. Put it around a scroll view, never in an item of a lazy list such as
  `ListView.builder`: an item scrolled away takes its guard with it.
- Guards on one page ask once, with the text of the deepest one that has unsaved changes. A back that would only close
  a drawer or another local history entry closes it and asks nothing, and so does a back that something else on the
  page takes: an open popover, a `NavigatorPopHandler` with an inner page to leave, or a `PopScope` of yours that
  refuses.
- A way out that closes a page asks for the changes in every navigator inside it too, in a page under another one or in
  a hidden tab as well: once, and one Leave covers them all. Leaving an inner page asks only for what that page holds.
  A Leave from the first page of a nested navigator closes the page around it, with no second alert.
- In a modal layout of several pages (`ModalPages.push`) the guard asks only for a way out that closes its own page.
  Esc, back, and the Back button leave the shown page: they ask when that page holds the changes, and Leave leaves that
  page alone; a page below with changes stays as it was, with no alert. The close button, a drag, and a tap outside
  close every page: they ask when any page holds changes, once, with the text of the topmost such page, and Leave
  closes the whole modal. Put one guard on each page: a guard around the whole `ModalLayout` counts as on its
  first page, so leaving a later page drops what was typed there with no alert. Your own `ModalPages.pop`
  leaves a page with no alert.
- **`UnsavedChangesController`** — on each edit and after each save, set `hasUnsavedChanges` to whether the values
  differ from the last saved ones, never to true on each edit: a value typed back to the saved one is no change. From
  the start of a save until one succeeds the saved value is unknown, so count every value as unsaved. A new value of the
  flag takes effect at once, so you may save and pop in the same turn. With nothing unsaved every way out works as
  without the guard.

  ```dart
  final _changes = UnsavedChangesController();
  late String _name = widget.name;
  // Null while a save runs, and after one that failed: either name may be stored.
  late String? _savedName = widget.name;

  void _compare() => _changes.hasUnsavedChanges = _name != _savedName;

  Future<void> _save() async {
    final name = _name;
    _savedName = null;
    _compare();
    await saveProfile(name);
    if (!mounted) return;
    // What the user typed meanwhile stays unsaved.
    _savedName = name;
    _compare();
  }

  @override
  void dispose() {
    _changes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard(
    controller: _changes,
    child: ProfileForm(
      name: _name,
      onChanged: (name) {
        _name = name;
        _compare();
      },
      onSave: _save,
    ),
  );
  ```

- **`confirmLeave()`** — the controller's answer for a router's own leave check: true to leave, false to stay. True at
  once when nothing in the guard's page is unsaved, or with no guard on screen; else the guard's alert, one for the
  guard and the router together. An alert that already shows, of any guard, gives its answer.
  With `go_router`, wire it on the guarded route:

  ```dart
  GoRoute(
    path: '/profile',
    onExit: (context, state) => _changes.confirmLeave(),
    builder: (context, state) => ProfilePage(changes: _changes),
  )
  ```

  Set `hasUnsavedChanges = false` before you pop or move on: a router's check runs on your own pop too. In a web app
  with `go_router`, this check is what catches the browser's back button; with no router the guard asks by itself.
  `auto_route` has no leave check, so nothing asks when a page is left by another address or the browser's back.

  A modal over the page closes with it, and the page's controller knows nothing of the changes in the modal. When the
  modal has a guard, check its controller too; one Leave answers both:

  ```dart
  onExit: (context, state) async =>
      await _modalChanges.confirmLeave() && await _changes.confirmLeave(),
  ```

- **Browser tab** — on the web, while anything is unsaved, closing or reloading the tab, or going to another site,
  shows the browser's own question. Its text is the browser's and no app can change it, and `title` and the other texts
  do not reach it. With nothing unsaved the guard leaves no listener on the browser.
- **Desktop app** — while anything is unsaved, closing the last window on Windows or Linux, or quitting on macOS, keeps
  the app and opens the alert, one for all guards. Leave closes the app once the alert is gone, unless a
  `didRequestAppExit` of yours refuses; the next close then asks again. The red button of a macOS window asks only with
  the runner lines in [setup.md](setup.md#ask-before-the-macos-window-closes). A Linux app that is drawing may crash as
  it closes; [its own lines](setup.md#when-a-linux-app-crashes-as-it-closes) may help. The macOS quit and the Linux
  close were tried only in a test app of its own, not with this package's code; the alert on Windows and the macOS
  runner lines have not been tried on a real window at all.
- **A whole form** — copy the example app's multi-step form recipe, `apps/example/lib/membership/`: four steps on
  `go_router`, each with its own address, under one guard and one leave check, with a draft that is saved as the user
  goes, survives a reload, and is deleted on Start over or an accepted form; a sign-out deletes the device's part and
  keeps the server's.
  - Copy `membership_flow.dart`, `membership_draft.dart`, `membership_pages.dart`, and `membership_recipe.dart`. Leave
    out `membership_demo.dart`, and write your own server in place of `membership_server_stand_in.dart`, with the same
    calls and errors.
  - In your copy of `membership_recipe.dart`, drop what comes from the example app: `font_licenses.dart`,
    `LeaveCheckedRecipe`, `MembershipStandInScope`, and the `footer`s.
  - Add the packages `go_router`, `shared_preferences`, and, from the SDK, `flutter_web_plugins`.
  - The recipe's start page lists what your app adds: your server, your sign-in and sign-out, a privacy notice, the
    `onExit` line, and the macOS and Linux runner lines. The header of `membership_server_stand_in.dart` lists what a
    real server does.

**Key props:** `controller` and `child`, both required; `title`, `description`, `leaveLabel`, and `stayLabel`, each
null for the built-in English or Thai text. An empty text fails an assertion in a debug build.

**Limits:**

- Your own `Navigator.pop` closes the page with no alert, saved or not, unless a router's leave check asks.
- While changes are unsaved, an iOS swipe from the screen edge moves nothing and opens no alert. Draw a back
  button on the page: it asks, and on iOS nothing else leaves the page.
- A drag down on Flutter's `showCupertinoSheet` closes the sheet with no alert, since the sheet asks no guard: pass
  `enableDrag: false`.
- On Windows, Leave on the app's first page closes the alert and nothing else, since `SystemNavigator.pop` does nothing
  there; closing the window works.
- A minimized or hidden desktop window stays as it is, and the alert waits in it until the user opens it. On macOS the
  runner lines are there to bring the window to the front; that has not been tried on a real window yet.
- Some browsers, mostly on phones, close the tab with no question, and so does a tab the user never clicked or typed in.

**Slots:** `child` alone; the guard paints nothing.

**Responsive props:** —

**Accessibility:** The child reads as without the guard. The alert is an alert modal: a screen reader reads it as an
alert dialog, and focus returns to where it was after Stay.

**Related:** [Alert modal](#alert-modal).

## Spinner

**When to use and not:** Show that one piece of work runs beside the element it belongs to, such as an upload or a
save, with an optional label; a wait inside a small control with no outcome takes `StratumSpinnerIndeterminate`, and a
wait that locks the whole screen takes the planned full loading modal.

- **`StratumSpinner`** — put `StratumSpinner(label: 'Saving', showLabel: true)` beside the work. It spins the Figma arc at the theme's
  `StratumSpinnerMetrics` step of its widget size (side, stroke, inset, pie outline, pie segment, glyph, and label gap, the
  component's own: a theme no longer sets them), with the label (when `showLabel` is true) centered below it in
  `text.color.primary` (`text.color.positive` or `negative` once an outcome shows) at the label gap of the step (12 px type at
  extra-tiny, 14 px above); the
  arc keeps its size at any text scale, does not mirror in right-to-left text, and stops on a still frame under
  reduced motion. `size` (null takes the theme's default widget size), `customSize` (sets both `customWidth` and `customHeight`: logical px,
  finite and above 0; wins over `size` when set; the arc, ring, pie outline, and outcome disc fill that square box while
  the stroke, inset, pie segment, glyph, label, and gap take the largest step that fits), `metrics` (a `StratumSpinnerMetrics`, such as
  `StratumSpinnerMetrics.of(WidgetSize.large).copyWith(labelGap: 10)`: retunes this spinner's lengths in place of its step's; a `customSize`
  still sets the box and picks the step, and `customStyle` still wins; a null `inset` takes the theme's `space.4xs` at `small` and up, `space.5xs` at `tiny`, and 0 at
  `extraTiny`, a set `inset` replaces the arc, ring, and pie inset only (the outcome disc always insets by `space.5xs`), and an inset or stroke too big for
  the drawn side is cut to what it holds), `themeMode`, `colored` (the brand arc), `label`,
  `showLabel`, `type`, `value`, `feedbackState`, `successMessage`, `errorMessage`, and `customStyle` (its
  `foregroundColor` paints the arc, ring, or pie in place of the token color) are its parameters.
- **`StratumSpinnerType`** — `indeterminate` (the default), `progress`, or `pieFill`. A `progress` or `pieFill` spinner
  with a `value` from 0.0 to 1.0 (clamped) fills a ring or a pie to it, moving over the theme's motion on
  `Curves.easeInOutSine` and jumping while motion is reduced; with no `value` it draws the indeterminate arc, and the
  indeterminate type ignores `value`. The ring sits on a full track in `background.control.progress`; the pie draws
  an outline ring at every value, 0.0 included, with its sector inside at the `pie-segment` diameter; a plain ring and
  pie take `icon.default.secondary`, a plain indeterminate arc `icon.default.tertiary`, a colored one
  `icon.color.brand`. A screen reader reads the rounded percent as the spinner's value on request and
  is told nothing when `value` changes.
- **`feedbackState`** — `FeedbackState?`: null (the default) draws the loading look, `FeedbackState.positive` the success
  look, `FeedbackState.negative` the error look; `info` and `warning` are not supported and assert. Set it on a
  `StratumSpinner` when its work ends: the spinner swaps its arc or fill at once, with no
  transition, for a green disc with a check glyph or a red disc with a warning glyph from the medium step up, and for the
  glyph alone in `icon.color.positive` or `icon.color.negative` at small and below, for every type, a ring or pie included. The look stays until you set
  `feedbackState` back to null. The glyph comes with the color, so the outcome never rests on color alone.
- **Label and announcement** — `label` is what a screen reader reads, and the text on screen when `showLabel` is true;
  null stands for the built-in loading label in English or Thai, which shows too with `showLabel: true`. `showLabel`
  defaults to `false`, so the arc draws alone and the label stays readable. An empty `label`, `successMessage`, or
  `errorMessage` asserts in a debug build; pass null for the built-in text. The spinner sends the screen reader one announcement when it shows, never again for a
  change of label, size, or type, and reads as a loading spinner with that label. Each time `feedbackState` turns to `positive` or `negative` it sends one more announcement: `successMessage` or `errorMessage`, else the built-in "Done" or "Failed"
  (English or Thai). When `feedbackState` goes back to null, it announces the loading start again, as on first show. A spinner that shows with an outcome already set announces that message, not the loading label. Once an
  outcome shows, the one node reads the message with no loading role or percent, and returns to the loading node when
  `feedbackState` goes back to null.

**Short example:** `StratumSpinner(label: 'Saving', showLabel: true, size: WidgetSize.small)`

**Key props:** `label`, `showLabel`, `size`, `customSize`, `metrics`, `colored`, `type`, `value`, and `feedbackState`, each described above.

**Variants:** `colored` false and true, at each drawn step, with and without a label; `feedbackState`
none, success, and error.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads as a loading spinner with the label and, for a ring or pie with a `value`, the
rounded percent as its value; the arc and the on-screen text add no node of their own. The arc stops under reduced motion, and the label wraps at 200% text scale.

**Related:** Nests `StratumSpinnerIndeterminate` for its arc; `feedbackState` is shared with the loading bars.

**Catalog path:** Feedback / Loading / Spinner

## Spinner indeterminate

**When to use and not:** Mark a wait inside a control that waits on its own work, such as a button while it submits;
it has no outcome to show. A wait on a screen that a screen reader must hear takes `StratumSpinner`, above.

- **`StratumSpinnerIndeterminate`** — put `StratumSpinnerIndeterminate(size: WidgetSize.small)` inside the control that waits. It spins the
  Figma arc at the `StratumSpinnerMetrics` side and stroke steps for its widget size, `extraTiny` 8 px, `tiny` 16 px, `small` 24 px, `medium` 32 px, `large` 48 px, `huge` 64 px, and `extraHuge` 96 px.
  `size` (a `WidgetSize`, default `medium`), `customSize` (sets both `customWidth` and `customHeight`: logical px, finite and above 0; wins over `size` when set, on the stroke of the
  largest step that fits), `metrics` (a `StratumSpinnerMetrics`: retunes this arc's side, stroke, and inset in place of its step's; a `customSize` still sets the box
  and picks the step; a null `inset` takes the theme's `space.5xs` at every size, and an inset or stroke too big for the drawn
  side is cut to what it holds), `themeMode`, and `colored` (false draws the arc in `icon.default.tertiary`,
  true in `icon.color.brand`) and `customStyle` (its `foregroundColor` paints the arc in place of either) are its
  parameters. `StratumSpinnerIndeterminate.fill()` fills the shorter side of the parent, square, on the
  stroke and inset of the largest step that fits (or of its `metrics`), or the theme's default widget size when no axis is bounded; a null `size` no
  longer fills. No Material `Theme` or `ProgressIndicatorTheme` above it changes its colors, stroke cap, or stroke alignment (a
  themed `controller` would still drive the spin), and it does not mirror in right-to-left text. Under reduced motion it shows a still quarter arc, and spins on again when motion returns.
  It adds nothing to the semantics tree: report the busy state on the control that holds it.

**Short example:** `StratumSpinnerIndeterminate(size: WidgetSize.small)`

**Key props:** `size`, `customSize`, `metrics`, `themeMode`, and `colored`, each described above; `.fill()` takes `metrics`, `themeMode`, and `colored`.

**Variants:** `colored` false and true, at each drawn step.

**Slots:** —

**Responsive props:** —

**Accessibility:** The arc is hidden from screen readers and stops under reduced motion; the holder announces the busy
state, since a wait the screen reader must hear needs the labelled `StratumSpinner`.

**Related:** `StratumSpinner` nests it as its arc; the planned Button and Accordion will nest it as their waiting mark.

**Catalog path:** Feedback / Loading / Spinner indeterminate

## Progress bar

**When to use and not:** Show how far work got, as a bar that fills to a value from 0.0 to 1.0, such as an upload or an
export that reports a percent; work with no known end takes `StratumIndeterminateProgressBar`, whole countable
steps take `StratumSegmentedBar`, and media loaded ahead of playback takes `StratumBufferingBar`.

- **`StratumProgressBar`** — put `StratumProgressBar(value: 0.3, label: 'Uploading', showLabel: true)` where the bar has room, such as in
  a form, drawer, or card. It fills the Figma bar at the thickness of `StratumProgressBarMetrics.of(size)`, `small` 2 px,
  `medium` 8 px, and `large` 24 px; a size the bars do not draw takes its nearest step, the smaller one on a tie, and the track's
  corner radius is 0 at `small`, the theme's `radius.xs` at `medium`, and its `radius.sm` at `large`. `metrics` (a
  `StratumProgressBarMetrics`, such as `StratumProgressBarMetrics.of(WidgetSize.medium).copyWith(thickness: 12)`) draws that thickness
  in place of the step's for this bar; a `customHeight` still wins and picks the step the radius follows. The fill grows from the start side, so from the right in right-to-left text, moves to a
  new `value` over the theme's motion on `Curves.easeInOutSine`, and jumps while motion is reduced; `value` clamps to
  0.0 to 1.0, and null or NaN draws Material's indeterminate look, a still band across the middle of the track while
  motion is reduced. The fill takes `background.default.normal-inverse`, or
  `background.color.blue` when `colored`, on a `background.control.progress` track; no Material `Theme` or
  `ProgressIndicatorTheme` above it changes that look. `size` (null takes the theme's default widget size),
  `themeMode`, `value`, `label`, `showLabel`, `helperText`, `errorMessage`, `successMessage`, `showErrorText`, `showSuccessText`,
  `colored`, and `feedbackState` are its parameters.
- **Label and helper text** — `label` shows above the bar in `text.color.primary` only when `showLabel` is true (false by
  default; a screen reader reads the label either way, null standing for the built-in loading label), and `helperText`
  shows under it in `text.color.secondary`, null showing none; both wrap at any text scale while the bar keeps its
  thickness. An empty `label`, `helperText`, `errorMessage`, or `successMessage` asserts in debug builds.
- **Outcome** — set `feedbackState` (null by default; `info` and `warning` assert) to `FeedbackState.positive` or `negative` when the work ends: on `positive` the fill moves to the
  whole bar in `background.color.positive`, on `negative` it keeps its value, so a failed upload at 40% reads 40%, in
  `background.color.negative` (the whole bar when no value is known), and a check or warning glyph shows under the bar with
  `successMessage` or `errorMessage` beside it in `text.color.positive` or `negative`. `showSuccessText: false` or
  `showErrorText: false` hides the text and keeps the glyph; with the text shown, a null message shows the built-in "Done" or "Failed" label. The look stays until you set `feedbackState` back to null.
  The glyph and message come with the color, so the outcome never rests on color alone.
- **Announcement** — the bar sends a screen reader one announcement when it shows, `label` else the built-in loading
  label, and one each time `feedbackState` turns to `positive` or `negative`: the message, hidden or not, else the built-in
  "Done" or "Failed" (English or Thai); a null message reads the built-in label. When `feedbackState` goes back to null, it announces the loading start again, as on first show. A change of `value` announces nothing.

**Short example:** `StratumProgressBar(value: 0.3, label: 'Uploading', showLabel: true, size: WidgetSize.medium)`

**Key props:** `value`, `label`, `showLabel`, `helperText`, `feedbackState`, `errorMessage`, `successMessage`, `colored`, `size`, `metrics`, `customWidth` (the width of the whole bar in logical px, finite and above 0: the track runs that long and the label and helper text wrap inside it; null keeps the parent's width, so under a tight parent such as a list, wrap the bar in an `Align`), and `customHeight` (the track thickness in logical px, finite and above 0; wins over `size`; the corner radius takes the largest step that fits, and the label and helper text stay outside the track), each
described above.

**Variants:** `colored` false and true, at each thickness step; `feedbackState` null, positive, and negative.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads as a progress bar with the label, else the built-in loading label, the rounded percent
as its value on request, and `helperText` as its hint; once an outcome shows it reads the outcome message with no
role or percent. The bar and the on-screen text add no node of their own. The fill jumps under reduced motion, and the
label, helper text, and message wrap at 200% text scale.

**Related:** `feedbackState` is shared with `StratumSpinner`, `StratumIndeterminateProgressBar`, and
`StratumSegmentedBar`, which draw the same frame, and `StratumBufferingBar`, which reuses it.

**Catalog path:** Feedback / Loading / Progress bar

## Indeterminate progress bar

**When to use and not:** Show that work is running when its end cannot be measured, such as a scan or a report build on
a server, as a bar whose fill moves along the track; a known percent takes `StratumProgressBar`, whole countable steps
take `StratumSegmentedBar`, media loaded ahead of playback takes `StratumBufferingBar`, and a wait in one spot
takes `StratumSpinner`.

- **`StratumIndeterminateProgressBar`** — put `StratumIndeterminateProgressBar(label: 'Scanning files', showLabel: true)` where the bar
  has room, such as in a form, drawer, or card. It takes no value. It draws the same Figma bar as `StratumProgressBar`:
  the `StratumProgressBarMetrics.of(size)` thickness for its widget size, `small` 2 px, `medium` 8 px, and `large`
  24 px, a size the bars do not draw taking its nearest step, the track's corner radius from the theme's `radius.xs` (`medium`)
  and `radius.sm` (`large`), none at `small`, and the fill in `background.default.normal-inverse`, or `background.color.blue`
  when `colored`, on a `background.control.progress` track; no Material `Theme` or `ProgressIndicatorTheme` above it
  changes that look. The fill moves along the track as two segments on Material's indeterminate motion at constant speed, one
  cycle per `cycle`, else the theme's `component.indeterminate-progress-bar.cycle` (1800 ms in the default theme; the theme still
  times the loop), and while motion is reduced or that cycle is 0 it holds a still band across the middle of the track and moves on
  again when motion returns; a negative `cycle` asserts in debug builds, and a `cycle` changed on rebuild retimes the running loop. `metrics`
  (a `StratumProgressBarMetrics`) draws its thickness in place of the step's. `size` (null takes the
  theme's default widget size), `themeMode`, `label`, `showLabel`, `helperText`, `errorMessage`, `successMessage`,
  `showErrorText`, `showSuccessText`, `colored`, and `feedbackState` are its parameters.
- **Label and helper text** — `label` shows above the bar in `text.color.primary` only when `showLabel` is true (false by
  default; a screen reader reads the label either way, null standing for the built-in loading label), and `helperText`
  shows under it in `text.color.secondary`, null showing none; both wrap at any text scale while the bar keeps its
  thickness. An empty `label`, `helperText`, `errorMessage`, or `successMessage` asserts in debug builds.
- **Outcome** — set `feedbackState` (null by default; `info` and `warning` assert) to `FeedbackState.positive` or `negative` when the work ends: the fill stops and
  covers the whole bar in `background.color.positive` or `negative`, and a check or warning glyph shows under the bar
  with `successMessage` or `errorMessage` beside it in `text.color.positive` or `negative`. `showSuccessText: false` or
  `showErrorText: false` hides the text and keeps the glyph; with the text shown, a null message shows the built-in "Done" or "Failed" label. The look stays until you set `feedbackState` back to null,
  and the fill moves again. The glyph and message come with the color, so the outcome never rests on color alone.
- **Announcement** — the bar sends a screen reader one announcement when it shows, `label` else the built-in loading
  label, and one each time `feedbackState` turns to `positive` or `negative`: the message, hidden or not, else the built-in
  "Done" or "Failed" (English or Thai); a null message reads the built-in label. When `feedbackState` goes back to null, it announces the loading start again, as on first show.

**Short example:** `StratumIndeterminateProgressBar(label: 'Scanning files', showLabel: true, size: WidgetSize.medium)`

**Key props:** `label`, `showLabel`, `helperText`, `feedbackState`, `errorMessage`, `successMessage`, `colored`, `size`, `metrics`, `cycle`, `customWidth` (the width of the whole bar in logical px, finite and above 0: the track runs that long and the label and helper text wrap inside it; null keeps the parent's width, so under a tight parent such as a list, wrap the bar in an `Align`), and `customHeight` (the track thickness in logical px, finite and above 0; wins over `size`; the corner radius takes the largest step that fits, and the label and helper text stay outside the track), each described
above.

**Variants:** `colored` false and true, at each thickness step; `feedbackState` null, positive, and negative.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads as a busy loading indicator with the label, else the built-in loading label, no value,
and `helperText` as its hint; once an outcome shows it reads the outcome message with no role. The bar and the on-screen
text add no node of their own. The fill holds still under reduced motion, and the label, helper text, and message wrap
at 200% text scale.

**Related:** `feedbackState` is shared with `StratumSpinner`, `StratumProgressBar`,
`StratumSegmentedBar`, and `StratumBufferingBar`, whose frame it draws.

**Catalog path:** Feedback / Loading / Indeterminate progress bar

## Segmented bar

**When to use and not:** Show progress through a fixed number of stages, one whole stage at a time, such as a
five-stage pipeline or a setup wizard; a smooth percent takes `StratumProgressBar`, work with no known end takes
`StratumIndeterminateProgressBar`, and media loaded ahead of playback takes `StratumBufferingBar`.

- **`StratumSegmentedBar`** — put `StratumSegmentedBar(segmentCount: 5, completedCount: 2, label: 'Stage 2 of 5', showLabel: true)`
  where the bar has room, such as in a form, drawer, or card. It draws `segmentCount` equal segments (6 by default, at
  least 1), `completedCount` of them filled from the start side, so from the right in right-to-left text, in
  `background.default.normal-inverse`, or `background.color.blue` when `colored`, and the rest in the
  `background.control.progress` track. A null or negative `completedCount` fills no segment and one above
  `segmentCount` fills every segment. Each segment is as thick as the `StratumProgressBarMetrics.of(size)` step
  for the widget size, `small` 2 px, `medium` 8 px, and `large` 24 px, or the thickness of `metrics` when given, with the corner
  radius of the theme's `radius.xs` at `medium` and `radius.sm` at `large`, none at `small`, and 2 px (`space.5xs`) between segments.
  A segment changes color over the theme's motion on `Curves.easeInOutSine` and at once while motion is reduced.
  `size` (null takes the theme's default widget size), `themeMode`, `segmentCount`, `completedCount`, `label`, `showLabel`,
  `helperText`, `errorMessage`, `successMessage`, `showErrorText`, `showSuccessText`, `colored`, `progressCountLabel`,
  and `feedbackState` are its parameters.
- **Label and helper text** — `label` shows above the bar in `text.color.primary` only when `showLabel` is true (false by
  default; a screen reader reads the label either way, null standing for the built-in loading label), and `helperText`
  shows under it in `text.color.secondary`, null showing none; both wrap at any text scale while the bar keeps its
  thickness. An empty `label`, `helperText`, `errorMessage`, or `successMessage` asserts in debug builds.
- **Outcome** — set `feedbackState` (null by default; `info` and `warning` assert) to `FeedbackState.positive` or `negative` when the work ends: `positive` fills every
  segment in `background.color.positive`, `negative` keeps the completed segments and fills them in
  `background.color.negative`, and a check or warning glyph shows under the bar with `successMessage` or
  `errorMessage` beside it in `text.color.positive` or `negative`. `showSuccessText: false` or `showErrorText: false`
  hides the text and keeps the glyph; with the text shown, a null message shows the built-in "Done" or "Failed" label. The look stays until you set `feedbackState` back to null. The glyph and message
  come with the color, so the outcome never rests on color alone.
- **Count words** — a screen reader reads the completed and total count in English or Thai, such as "2 of 6" or
  "2 จาก 6". Pass `progressCountLabel: (completed, total) => '$completed stages done of $total'` to say it in your own
  words and word order. While no outcome shows, a callback that returns an empty text asserts in debug builds.
- **Announcement** — the bar sends a screen reader one announcement when it shows, `label` else the built-in loading
  label, and one each time `feedbackState` turns to `positive` or `negative`: the message, hidden or not, else the built-in
  "Done" or "Failed" (English or Thai); a null message reads the built-in label. When `feedbackState` goes back to null, it announces the loading start again, as on first show. A change of `completedCount` announces
  nothing.

**Short example:** `StratumSegmentedBar(segmentCount: 5, completedCount: 2, size: WidgetSize.medium)`

**Key props:** `segmentCount`, `completedCount`, `label`, `showLabel`, `helperText`, `feedbackState`, `errorMessage`, `successMessage`,
`colored`, `progressCountLabel`, `size`, `metrics`, `customWidth` (the width of the whole bar in logical px, finite and above 0: the track runs that long and the label and helper text wrap inside it; null keeps the parent's width, so under a tight parent such as a list, wrap the bar in an `Align`), and `customHeight` (the track thickness in logical px, finite and above 0; wins over `size`; the corner radius takes the largest step that fits, and the label and helper text stay outside the track), each described above.

**Variants:** `colored` false and true, at each thickness step; `feedbackState` null, positive, and negative.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads as a progress bar with the label, else the built-in loading label, the count of
completed segments as its value (0 up to `segmentCount`) with the count words after the label, and `helperText` as its
hint; once an outcome shows it reads the outcome message with no role or count. The segments and the on-screen text add
no node of their own. A segment changes at once under reduced motion, and the label, helper text, and message wrap at
200% text scale.

**Related:** `feedbackState` is shared with `StratumSpinner`, `StratumProgressBar`,
`StratumIndeterminateProgressBar`, and `StratumBufferingBar`, whose frame it draws.

**Catalog path:** Feedback / Loading / Segmented bar

## Buffering bar

**When to use and not:** Show how much video or audio has loaded ahead of playback, as a bar of moving stripes that
fills to the buffered amount, beside a player's seek bar; the progress of an upload or download takes
`StratumProgressBar`, a bar with no buffered amount and nothing playing takes `StratumIndeterminateProgressBar`, and
whole countable steps take `StratumSegmentedBar`.

- **`StratumBufferingBar`** — put `StratumBufferingBar(value: 0.3, label: 'Loading the video', showLabel: true)` where the bar has room,
  such as under a player. It draws the same Figma bar as `StratumProgressBar`: the
  `StratumProgressBarMetrics.of(size)` thickness for its widget size, `small` 2 px, `medium` 8 px, and `large` 24 px (or the
  thickness of `metrics`), a size the bars do not draw taking its nearest step, the corner radius from the theme's `radius.xs`
  and `radius.sm`, on a `background.control.progress` track; no Material `Theme` or `ProgressIndicatorTheme` above it changes that look.
  The fill grows from the start side, so from the right in right-to-left text, to `value` over the theme's motion on
  `Curves.easeInOutSine`, and jumps while motion is reduced; `value` clamps to 0.0 to 1.0, and null or NaN fills the
  whole bar. Diagonal stripes at 45 degrees move along the filled length, one cycle per `cycle`, else the theme's
  `component.buffering-bar.cycle` (400 ms in the default theme; the theme still times the loop), at constant speed, and stop,
  still drawn, while motion is reduced, that cycle is 0, and while an outcome shows; a negative `cycle` asserts in debug builds,
  and a `cycle` changed on rebuild retimes the running loop. `metrics` (a `StratumProgressBarMetrics`) draws its thickness in place
  of the step's. The plain
  bar takes `background.control.progress` for fill and stripes, as the Figma set draws it; `colored` takes
  `background.color.blue` under white stripes at 30% opacity. `size` (null takes the theme's default widget size),
  `themeMode`, `value`, `label`, `showLabel`, `helperText`, `errorMessage`, `successMessage`, `showErrorText`, `showSuccessText`,
  `colored`, and `feedbackState` are its parameters.
- **Label and helper text** — `label` shows above the bar in `text.color.primary` only when `showLabel` is true (false by
  default; a screen reader reads the label either way, null standing for the built-in loading label), and `helperText`
  shows under it in `text.color.secondary`, null showing none; both wrap at any text scale while the bar keeps its
  thickness. An empty `label`, `helperText`, `errorMessage`, or `successMessage` asserts in debug builds.
- **Outcome** — set `feedbackState` (null by default; `info` and `warning` assert) to `FeedbackState.positive` or `negative` when loading ends: on `positive` the fill moves to the
  whole bar in `background.color.positive` with no stripes; on `negative` it keeps its value in
  `background.color.negative` (the whole bar when no value is known) with its stripes still, and a check or warning glyph shows under the bar with `successMessage` or `errorMessage` beside it in
  `text.color.positive` or `negative`. `showSuccessText: false` or `showErrorText: false` hides the text and keeps
  the glyph; with the text shown, a null message shows the built-in "Done" or "Failed" label. The look stays until you set `feedbackState` back to null, and the stripes move again. The glyph and message
  come with the color, so the outcome never rests on color alone.
- **Announcement** — the bar sends a screen reader one announcement when it shows, `label` else the built-in loading
  label, and one each time `feedbackState` turns to `positive` or `negative`: the message, hidden or not, else the built-in
  "Done" or "Failed" (English or Thai); a null message reads the built-in label. When `feedbackState` goes back to null, it announces the loading start again, as on first show. A change of `value` announces nothing; announce
  a stall that pauses playback from the player.

**Short example:** `StratumBufferingBar(value: 0.3, label: 'Loading the video', showLabel: true, size: WidgetSize.medium)`

**Key props:** `value`, `label`, `showLabel`, `helperText`, `feedbackState`, `errorMessage`, `successMessage`, `colored`, `size`, `metrics`, `cycle`, `customWidth` (the width of the whole bar in logical px, finite and above 0: the track runs that long and the label and helper text wrap inside it; null keeps the parent's width, so under a tight parent such as a list, wrap the bar in an `Align`), and `customHeight` (the track thickness in logical px, finite and above 0; wins over `size`; the corner radius takes the largest step that fits, and the label and helper text stay outside the track), each
described above.

**Variants:** `colored` false and true, at each thickness step; `feedbackState` null, positive, and negative.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads as a progress bar with the label, else the built-in loading label, the rounded percent
as its value on request, and `helperText` as its hint; with no `value` it reads as a busy loading indicator with no
value. Once an outcome shows it reads the outcome message with no role or percent. The bar, its stripes, and the
on-screen text add no node of their own. The stripes stop and the fill jumps under reduced motion, and the label,
helper text, and message wrap at 200% text scale.

**Related:** `feedbackState` is shared with `StratumSpinner`, `StratumProgressBar`,
`StratumIndeterminateProgressBar`, and `StratumSegmentedBar`, whose frame it draws.

**Catalog path:** Feedback / Loading / Buffering bar

## Text skeleton

**When to use and not:** Hold the place of lines of text, such as a headline or the lines of a paragraph, while the
copy loads; a picture or block takes `StratumSquareSkeleton`, a round photo takes `StratumOvalSkeleton`, and a whole
list of rows takes `StratumListSkeleton`. Group several shapes on one screen under one `StratumSkeleton`: they share its one shimmer and ticker, where each bare shape runs its own.

- **`StratumTextSkeleton`** — put `StratumTextSkeleton(fontSize: FontSize.s16, length:
  StratumTextSkeletonLength.threeFifths, align: StratumTextSkeletonAlign.end)` where a line of text will arrive. The bar
  is as tall as the font size at the text scale, inside a row of the Figma height for that font size (16, 16, 24, 24, 28, 34, 48, 48, 72, 72 px at
  10, 12, 14, 16, 18, 20, 24, 36, 48, 56) at the same scale, so the layout does not jump when the copy arrives; `metrics: StratumTextSkeletonMetrics.of(FontSize.s16).copyWith(rowHeight: 30)` sets one skeleton's row height; `length` (`oneFifth`, `twoFifths`, `half`, `threeFifths`, `fourFifths`,
  `full`, default `oneFifth`; or `random`, which has no share) is its share of the width the parent gives, and `align` (`start`, `center`, `end`,
  default `start`) is its side, which mirrors in right-to-left text. The bar takes the theme's `radius.xs`. The width
  must be bounded by the parent; a `Row` child needs an `Expanded`. `lines` (default 1, at least 1) stacks that many
  rows: every line but the last is `full` and the last takes `length`; with `length: random` each line takes a step picked
  from `seed` (an `int`, default 0), a paragraph-like walk that gives the same widths for the same seed on every
  platform. Each line is one row tall, so the widget is `lines` rows high. `fontSize` (a `FontSize`, default
  `FontSize.s10`), `themeMode`, `length`, `align`, `lines`, `seed`, `metrics`, `shimmerDuration`, and `shimmerBand` are its parameters.
- **Shimmer** — a bar shimmers at constant speed, one sweep per `component.skeleton.shimmer-duration` of the theme (1250 ms in the default theme), its dark band covering the theme's `component.skeleton.shimmer-band` share of the sweep (80% in the default theme), from `background.control.loading-1` through `loading-2` and back on one `skeletonizer`
  zone for all its lines when no skeleton mode surrounds it, and holds the plain `loading-1` color while motion is reduced and while its
  tickers are muted, as under a hidden route. `shimmerDuration:` and `shimmerBand:` override the theme's two values on a skeleton outside a skeleton mode (a duration is not negative, a band lies from 0 to 1); inside a mode the mode's shimmer wins.

**Short example:** `StratumTextSkeleton(fontSize: FontSize.s16, length: StratumTextSkeletonLength.full)`; a paragraph:
`StratumTextSkeleton(fontSize: FontSize.s16, lines: 3, length: StratumTextSkeletonLength.random)`

**Key props:** `fontSize`, `length`, `align`, `lines`, `seed`, and `themeMode`, each described above.

**Variants:** each `fontSize` from `FontSize.s10` to `FontSize.s56`, each fixed `length`, each `align`, and a Lines
section of four lines at several lengths and seeds.

**Slots:** —

**Responsive props:** —

**Accessibility:** The bar adds no node to the semantics tree, so a screen reader reads no fake text; mark the region
busy from the app. The shimmer stops on the base color under reduced motion, and the bar grows with the text scale and
stays one line tall.

**Related:** `StratumSquareSkeleton`, `StratumOvalSkeleton`, and `StratumListSkeleton` draw the other Figma skeleton
shapes in the same colors.

**Catalog path:** Feedback / Loading / Text skeleton

## Square skeleton

**When to use and not:** Hold the place of a picture, media tile, or card while it loads, when its final dimensions are
known; a round item takes `StratumOvalSkeleton`, lines of text take `StratumTextSkeleton`, and a whole list of rows takes
`StratumListSkeleton`. Group several shapes on one screen under one `StratumSkeleton`: they share its one shimmer and ticker, where each bare shape runs its own.

- **`StratumSquareSkeleton`** — put `StratumSquareSkeleton(dimension: 48)` where the item will arrive. It draws a
  rounded square of `dimension` logical px in the theme's `radius.sm`; a null `dimension`, the Figma `Free`, fills the
  space its parent gives, so the parent must bound it, and inside a `Column` or `ListView`, which leave a height unbounded, give a `dimension`. A shimmer at constant speed, one sweep per `component.skeleton.shimmer-duration` of the theme (1250 ms in the default theme), its dark band covering the theme's `component.skeleton.shimmer-band` share of the sweep (80% in the default theme), from `background.control.loading-1` through
  `loading-2` runs on its own `skeletonizer` zone when no skeleton mode surrounds it, and holds the plain `loading-1`
  color while motion is reduced. `shimmerDuration:` and `shimmerBand:` override the theme's values outside a skeleton mode. `dimension`, `themeMode`, `shimmerDuration`, and `shimmerBand` are its parameters.

**Short example:** `StratumSquareSkeleton(dimension: 48)`

**Key props:** `dimension` and `themeMode`, each described above.

**Variants:** `dimension` at each Figma size from 12 to 64 px, and null.

**Slots:** —

**Responsive props:** —

**Accessibility:** The shape adds no node to the semantics tree; mark the region busy from the app. The shimmer stops on
the base color under reduced motion, and a set `dimension` stays fixed at any text scale.

**Related:** `StratumOvalSkeleton`, `StratumTextSkeleton`, and `StratumListSkeleton` draw the other Figma skeleton
shapes in the same colors.

**Catalog path:** Feedback / Loading / Square skeleton

## Oval skeleton

**When to use and not:** Hold the place of a round picture, such as a profile photo or an avatar, while it loads; a
square or rectangular item takes `StratumSquareSkeleton`, lines of text take `StratumTextSkeleton`, and a whole list of
rows takes `StratumListSkeleton`. Group several shapes on one screen under one `StratumSkeleton`: they share its one shimmer and ticker, where each bare shape runs its own.

- **`StratumOvalSkeleton`** — put `StratumOvalSkeleton(dimension: 48)` where the photo will arrive. It draws a circle of
  `dimension` logical px in the theme's `radius.full`; a null `dimension`, the Figma `Free`, fills the space its parent
  gives as an oval, so the parent must bound it, and inside a `Column` or `ListView`, which leave a height unbounded, give a `dimension`. A shimmer at constant speed, one sweep per `component.skeleton.shimmer-duration` of the theme (1250 ms in the default theme), its dark band covering the theme's `component.skeleton.shimmer-band` share of the sweep (80% in the default theme), from `background.control.loading-1` through `loading-2` runs
  on its own `skeletonizer` zone when no skeleton mode surrounds it, and holds the plain `loading-1` color while motion is
  reduced. `shimmerDuration:` and `shimmerBand:` override the theme's values outside a skeleton mode. `dimension`, `themeMode`, `shimmerDuration`, and `shimmerBand` are its parameters.

**Short example:** `StratumOvalSkeleton(dimension: 48)`

**Key props:** `dimension` and `themeMode`, each described above.

**Variants:** `dimension` at each Figma size from 12 to 64 px, and null.

**Slots:** —

**Responsive props:** —

**Accessibility:** The shape adds no node to the semantics tree; mark the region busy from the app. The shimmer stops on
the base color under reduced motion, and a set `dimension` stays fixed at any text scale.

**Related:** `StratumSquareSkeleton`, `StratumTextSkeleton`, and `StratumListSkeleton` draw the other Figma skeleton
shapes in the same colors.

**Catalog path:** Feedback / Loading / Oval skeleton

## List skeleton

**When to use and not:** Hold the place of one row of a list, feed, or table while it loads, when its rows share one
layout; stack several for a list. One block of text takes `StratumTextSkeleton`, and one picture or round photo takes
`StratumSquareSkeleton` or `StratumOvalSkeleton`. Group several shapes on one screen under one `StratumSkeleton`: they share its one shimmer and ticker, where each bare shape runs its own.

- **`StratumListSkeleton`** — put `StratumListSkeleton(dimension: 56)` where a row will arrive. It draws a rounded bar
  as wide as its parent and `dimension` logical px tall, in the theme's `radius.sm`; a null `dimension`, the Figma
  `Free`, fills the space its parent gives, so the parent must bound it, and inside a `Column` or `ListView`, which leave a height unbounded, give a `dimension`. A shimmer at constant speed, one sweep per `component.skeleton.shimmer-duration` of the theme (1250 ms in the default theme), its dark band covering the theme's `component.skeleton.shimmer-band` share of the sweep (80% in the default theme), from `background.control.loading-1`
  through `loading-2` runs on its own `skeletonizer` zone when no skeleton mode surrounds it, and holds the plain
  `loading-1` color while motion is reduced. `shimmerDuration:` and `shimmerBand:` override the theme's values outside a skeleton mode. `dimension`, `themeMode`, `shimmerDuration`, and `shimmerBand` are its parameters.

**Short example:** `StratumListSkeleton(dimension: 56)`

**Key props:** `dimension` and `themeMode`, each described above.

**Variants:** `dimension` at each Figma size from 12 to 64 px, and null.

**Slots:** —

**Responsive props:** —

**Accessibility:** The shape adds no node to the semantics tree; mark the region busy from the app. The shimmer stops on
the base color under reduced motion, and a set `dimension` stays fixed at any text scale.

**Related:** `StratumTextSkeleton`, `StratumSquareSkeleton`, and `StratumOvalSkeleton` draw the other Figma skeleton
shapes in the same colors.

**Catalog path:** Feedback / Loading / List skeleton

## Skeleton

**When to use and not:** Turn a real widget tree into skeleton shapes on one shared shimmer while its data loads, so the
loading screen keeps the real screen's shape with no twin skeleton of your own; one placeholder takes
`StratumSquareSkeleton`, `StratumOvalSkeleton`, `StratumTextSkeleton`, or `StratumListSkeleton`. Show a load failure in
the child, never inside the mode. Put every shape of a screen under one `StratumSkeleton`: it runs one shimmer and one ticker, where each bare shape runs its own.

- **`StratumSkeleton`** — wrap the screen: `StratumSkeleton(enabled: isLoading, child: <YourCard>(<placeholder data>))`.
  While `enabled` (default true) it draws the text, images, and icons of `child` as skeleton shapes in the theme's
  loading colors on one `skeletonizer` shimmer, ignores taps on `child`, and takes its nodes out of the Tab order.
  Disabled, it shows `child` as normal, its nodes back in the screen reader tree and the Tab order. A Figma skeleton
  shape inside `child` joins the one shimmer instead of running its own, and the shimmer holds the plain `loading-1`
  color while motion is reduced. `enabled`, `child`, and `themeMode` are its parameters.

**Short example:** `StratumSkeleton(enabled: isLoading, child: <YourCard>(<placeholder data>))`

**Key props:** `enabled` and `child` (required), each described above, and `themeMode`.

**Variants:** Enabled and disabled.

**Slots:** `child`.

**Responsive props:** —

**Accessibility:** While enabled, a screen reader reads one busy node with the built-in loading label (English or Thai)
and none of the child's text; the child's nodes leave the Tab order and take no taps. Once disabled, the child's own
nodes return. The shimmer stops on the base color under reduced motion, and the shapes follow the child's layout, so
they grow with its text.

**Related:** `StratumSquareSkeleton`, `StratumOvalSkeleton`, `StratumTextSkeleton`, and `StratumListSkeleton` draw one
Figma skeleton shape each; inside a `StratumSkeleton` they share its shimmer.

**Catalog path:** Feedback / Loading / Skeleton

## Loading more

**When to use and not:** Show that a list or feed fetches its next items, in one row at its end, while the loaded items
stay visible. A page or a single spot that loads from scratch takes `StratumSpinner`; page-by-page paging takes the
planned SimplePagination, and a load that reports a percent takes a progress bar.

- **`StratumLoadingMore`** — add `StratumLoadingMore()` as the last child of the list while the app fetches. It draws
  one row as wide as its parent, a spinner side plus twice `space.sm` tall, with an indeterminate `StratumSpinner`
  centered in it and no label on screen. `size` (a `WidgetSize`, default `small`; a smaller size takes small, a larger
  one large) picks the Figma row: `small` a 16 px spinner in a 40 px row, `medium` 24 px in 48 px, `large` 32 px in 56 px
  the spinner side from the `StratumSpinnerMetrics` step one below the row's. `customWidth` (logical px, finite and above 0) sets the row's width with the spinner kept centered in it; a tight parent
  such as a list overrides it, so wrap the row in an `Align` there. `customHeight` (the shared base prop:
  logical px, finite and above 0; wins over `size` when set) sets the minimum row height, and the spinner keeps the side of
  the largest row step that fits it. The row never draws narrower or shorter than its spinner plus its padding. It takes no callback and
  listens to no scroll: the app decides when to show the row and when to fetch, and removes the row when the items
  arrive. `spinnerMetrics` (a `StratumSpinnerMetrics`, forwarded to the spinner as its `metrics`; the row grows to hold its side plus twice `space.sm`),
  `colored` (false draws the arc in `icon.default.tertiary`, true in `icon.color.brand`), `label` (what a screen reader reads and hears in
  place of the built-in "Loading more"; null keeps the built-in, an empty string asserts in a debug build; never shown on screen), and `themeMode` are
  its other parameters.

**Short example:** `ListView(children: [...items, if (<isFetchingMore>) const StratumLoadingMore()])`

**Key props:** `size`, `customWidth`, `customHeight`, `spinnerMetrics`, `colored`, `label`, and `themeMode`, each described above.

**Variants:** `size` small, medium, and large; `colored` false and true.

**Slots:** —

**Responsive props:** —

**Accessibility:** The row adds no node of its own; its spinner reads as a loading spinner with the `label` you set, else the built-in "Loading more"
label (English or Thai "กำลังโหลดเพิ่ม") and announces it once each time the row mounts; a lazy list that unmounts the row off screen and builds it again announces again. Announce the number of new items from the app when
they arrive. The arc stops on a still frame under reduced motion, and the row keeps its height at any text scale.

**Related:** `StratumSpinner` draws the arc it nests; `StratumSpinnerIndeterminate` draws the arc alone.

**Catalog path:** Feedback / Loading / Loading more

## Alert

**When to use and not:** Report the standing status of a whole page or section, such as a stopped sync, until it is
resolved or dismissed. A status of one row, record, or field takes `StratumInlineAlert`, and guidance to read before
continuing takes `StratumCallout`.

- **`StratumAlert`** — `StratumAlert(feedbackState: FeedbackState.negative, title: 'Sync stopped', description: 'The
  last sync did not finish.')`. `description` is required. `title` is optional: null draws no headline. `showIcon`
  (default true) draws the kind's icon before the text: info, warning, warning diamond, or check circle for `info`,
  `negative`, `warning`, and `positive`. `feedbackState` picks the kind, `info` when null. `accent` is a
  `StratumFeedbackAccent` (`light` by default, `medium`, `strong`): `light` is a plain popover surface with a faint border,
  `medium` a tinted surface with a thin border in the kind's color, `strong` the kind's solid color with no border. Each
  kind draws its own filled icon shape, so the kind never rests on color alone. `icon` is a widget that replaces the
  kind's glyph inside the icon box, at the box's size; a screen reader skips it and still reads the kind word, and
  `showIcon: false` draws none. `primaryButton` and `secondaryButton` are a `StratumButton` each and `link` is a
  `StratumLinkText`, drawn under the text; each is null by default and draws no row and no gap when none is passed.
  A button that sets no `style`, `size`, or `themeMode` takes the alert's: shaded for the primary and ghost for the
  secondary, small at the medium step and medium at the large one, and a style, size, or mode you set wins. A link is external by default inside the
  alert: it draws the external mark and speaks "opens in a new tab"; pass `isExternal: false` for a link inside the app,
  and `externalLabel:` to replace the spoken words; it draws medium at both sizes and, on a `strong` alert, takes the alert's text color, unless you set them. `onClose` draws a close button at the end of the first row; null draws none. A press moves focus to the
  next control outside the alert (the previous one when nothing follows), then calls `onClose`; the alert never hides
  itself, so the app removes it. `closeLabel` replaces the button's spoken "Close", which the button also shows as its
  tooltip. `size` takes `WidgetSize.medium` (default) or `WidgetSize.large`, which sets the padding, gaps, icon (20 or 24 px), button size, and least width, the text styles staying the same; a
  smaller size draws as `medium`, a larger one as `large`. At `medium` the icon centers on
  the first line of text, and it takes the text's shadow where the look gives one. The alert takes `customWidth` when set, else the parent's width, raises a `customWidth` below
  the least width of its size to it (280 px at `large`, 180 px at `medium`; a narrower parent still wins), and hugs its
  text, so longer text or a larger text scale makes it taller; `customHeight` is a least height and never clips the
  text. At or above its least width it never clips or overflows; a tight parent narrower than the least width may
  overflow. It needs a bounded width: in a `Row` or a horizontal scroll, wrap it in `Expanded` or a `SizedBox`.
  `themeMode` draws the look of that mode instead of the app's, except that the buttons of a `strong` alert always draw
  in the dark theme mode (a `warning` one always draws them in the light mode). `customStyle` is a
  `StratumAlertCustomStyle` (`background`, `borderColor`, `textColor`, `iconColor`) that lays your colors over the look
  of the kind and accent, field by field: a null field keeps the themed color, a style with no border draws none, and
  `iconColor` also colors the close button's X. A screen reader reads the alert as one status: the kind word, the title,
  then the description, with the icon hidden; `kindLabel` replaces the built-in kind word ("Information", "Error",
  "Warning", "Success" in the locale's language) and must not be empty. Each action, the link, and the close button stay
  their own focusable nodes after it. A screen reader speaks the alert once, when it mounts after its route finished
  opening: assertive for `negative` and `warning` and polite for the other kinds on the web (other platforms take no
  assertiveness), and as a live region on Android. An alert already on the screen when the app draws its first frame, or
  on a route still opening, is read as page content and stays silent, and a rebuild with new text or a move in the tree
  under a `GlobalKey` speaks nothing more. `announce` overrides the rule: true speaks at mount, false never speaks. The
  rule cannot tell an alert that appeared from one a screen built later, so it speaks on a screen opened with no
  transition, on a tab switched inside one route, on the first screen of a `MaterialApp` mounted after
  `StratumSplashScreen` or after any earlier frame, on a route another route covers, and each time a lazy list builds a
  row that holds one; pass `announce: false` there, always for a list row.
- **`StratumAlertMetrics`** — `StratumAlertMetrics.of(size)` holds the least width the alert draws: `minWidth`, 280 px
  at `large` and above and 180 px at `medium` and below.

**Short example:**
`StratumAlert(title: 'Sync stopped', description: 'The last sync did not finish.', feedbackState: FeedbackState.negative)`

**Key props:** `description`, `title`, `showIcon`, `icon`, `accent`, `feedbackState`, `primaryButton`,
`secondaryButton`, `link`, `onClose`, `closeLabel`, `kindLabel`, `announce`, and `customStyle`.

**Catalog path:** Feedback / Alert / Alert

## Inline alert

**When to use and not:** Report the status of one row, record, or field beside it. A status of a whole page or
section takes `StratumAlert`.

- **`StratumInlineAlert`** — takes the same parameters as `StratumAlert`: `description` (required), `title` (null draws
  no headline), `showIcon`, `accent` (`StratumFeedbackAccent`: `light`, `medium`, `strong`), `feedbackState` (null reads as
  `info`), `icon`, `primaryButton`, `secondaryButton`, `link`, `onClose`, `closeLabel`, `kindLabel`, and the shared base
  props; each slot acts as on `StratumAlert`, with small buttons. The actions sit at the end of the row, link first,
  then the secondary and the primary button, both small, and the close button comes last. The link is external by
  default, as on `StratumAlert` (`isExternal: false`, `externalLabel:`); `onClose` and `closeLabel` act as on
  `StratumAlert`, and so does the reading: one status of the kind word, the title, and the description, with `kindLabel`
  replacing the kind word; the announcement rule and `announce` also act as on `StratumAlert`: a row a lazy list builds
  speaks each time, so a list of inline alerts takes `announce: false`. It draws the same kinds and accents as
  `StratumAlert` in a compact row: the title and the description align to the top; the title keeps its one-line width
  and the description takes the rest of the row and wraps, never cut short. At `large` the description drops under the
  title, 8 px below it, when they do not fit side by side. At `medium` the title wraps only to leave the description its
  longest word, and the two stack, 8 px apart, once their two longest words cannot sit side by side, as at a large text
  scale. `size` takes `WidgetSize.medium` (default, at least 40 px tall, a 20 px icon) or `WidgetSize.large` (at least
  48 px, a 24 px icon). The row
  takes `customWidth` when set, else the parent's width, and raises a `customWidth` below the least width of its size to
  it (280 px at `large`, 220 px at `medium`; a narrower parent still wins); `customHeight` is a least height above the
  size's. The icon and the close button sit at the top of the first row, each centered in a 32 px box, and the text has
  4 px above and below it, so one line fills 32 px. It keeps one row, wrapping the text,
  while the text keeps 120 px beside the actions (its one line when that is narrower, its longest word when that is
  wider), and the actions center on the text; when it does not, only the actions move under the text, 4 px below it at `large` and right under it at `medium`, from its
  start edge, while the close button keeps the end of the first row, so a narrow parent or a large text scale makes it
  taller and never clips or overflows at or above its least width. A tight parent narrower than the least width may
  overflow. It needs a bounded width: in a `Row` or a horizontal scroll, wrap it in `Expanded` or a `SizedBox`.
  `customStyle` is a `StratumInlineAlertCustomStyle` (`background`, `borderColor`, `textColor`, `iconColor`) that acts
  as `StratumAlert`'s does. The buttons of a `strong` row draw in the dark theme mode as on `StratumAlert`, a `warning`
  one in the light mode.

- **`StratumInlineAlertMetrics`** — `StratumInlineAlertMetrics.of(size)` holds the least width the row draws:
  `minWidth`, 280 px at `large` and above and 220 px at `medium` and below.

**Short example:**
`StratumInlineAlert(description: 'The file was not uploaded.', feedbackState: FeedbackState.negative)`

**Key props:** `description`, `title`, `showIcon`, `icon`, `accent`, `feedbackState`, `primaryButton`,
`secondaryButton`, `link`, `onClose`, `closeLabel`, `kindLabel`, `announce`, and `customStyle`.

**Catalog path:** Feedback / Alert / Inline alert

## Callout

**When to use and not:** Show context the reader must take in before continuing, such as a policy change. A system
status takes `StratumAlert`, and a message that fits on one line with no body text takes `StratumInlineCallout`.

- **`StratumCallout`** — `StratumCallout(title: 'New terms apply', description: 'The terms change on the first of the
  month.')`. `description` is required. `title` is optional: null draws no headline. `showIcon` (default true) draws the
  info icon before the text. `accent` is a `StratumFeedbackAccent` (`light` by default, `medium`, `strong`): `light` is a
  plain popover surface with a 1 px faint border, `medium` the page surface with a thin border, and `strong` the inverse
  surface (it flips in a dark theme) with inverse text and icon. It has no `feedbackState`: a callout has one kind and
  one info icon. `icon` is a widget that replaces the info glyph inside the icon box, at the box's size, in the accent's
  icon color unless it sets its own, and `showIcon: false` draws none. `primaryButton` and `secondaryButton` are a
  `StratumButton` each and `link` is a `StratumLinkText`, drawn under the text; each is null by default and draws no row
  and no gap when none is passed. A button that sets no `style`, `size`, or `themeMode` takes the callout's: a filled
  brand primary and an outline secondary (a filled one on `strong`, drawn in the theme mode that matches the surface's
  brightness: dark on the dark surface, light once a dark theme flips the surface light), small at `medium` and medium at `large`, and a
  style, size, or mode you set wins. A link is external by default inside the callout: it draws the external mark and
  speaks "opens in a new tab"; pass `isExternal: false` for a link inside the app, and `externalLabel:` to replace the
  spoken words; it draws medium at both sizes and, on a `strong` callout, takes the callout's text color, unless you set them. `onClose` draws a
  close button at the end of the first row; null draws none. A press moves focus to the next control outside the callout
  (the previous one when nothing follows), then calls `onClose`; the callout never hides itself, so the app removes it.
  `closeLabel` replaces the button's spoken "Close". `size` takes `WidgetSize.medium` (default) or `WidgetSize.large`,
  which sets the padding, gaps, icon (20 or 24 px), button size, and least width, as on
  `StratumAlert`. The callout takes `customWidth` when set, else the
  parent's width, raises a `customWidth` below the least width of its size to it (280 px at `large`, 180 px at `medium`; a narrower parent still wins), and hugs its text, so longer text or a larger text scale makes it taller;
  `customHeight` is a least height and never clips the text. At or above its least width it never clips or overflows; a
  tight parent narrower than the least width may overflow. It needs a bounded width: in a `Row` or a horizontal scroll,
  wrap it in `Expanded` or a `SizedBox`. `themeMode` draws the look of that mode instead of the app's. `customStyle` is
  a `StratumCalloutCustomStyle` (`background`, `borderColor`, `textColor`, `iconColor`) that lays your colors over the
  look of the accent, field by field: a null field keeps the themed color, a style with no border draws none, and
  `iconColor` also colors the close button's X. A screen reader reads the callout as one group: the title, then the
  description, with the icon hidden; the actions and the close button stay their own nodes in it.

- **`StratumCalloutMetrics`** — `StratumCalloutMetrics.of(size)` holds the least width the callout draws: `minWidth`,
  280 px at `large` and above and 180 px at `medium` and below.

**Short example:**
`StratumCallout(title: 'New terms apply', description: 'The terms change on the first of the month.')`

**Key props:** `description`, `title`, `showIcon`, `icon`, `accent`, `primaryButton`, `secondaryButton`, `link`,
`onClose`, `closeLabel`, and `customStyle`.

**Catalog path:** Feedback / Callout / Callout

## Inline callout

**When to use and not:** Show a one-line tip, hint, or prompt beside the content it is about. A message that needs body
text or more than two actions takes `StratumCallout`, and the status of one row, record, or field takes
`StratumInlineAlert`.

- **`StratumInlineCallout`** — takes the same parameters as `StratumCallout`: `description` (required), `title` (null
  draws no headline), `showIcon`, `accent` (`StratumFeedbackAccent`), `icon`, `primaryButton`, `secondaryButton`,
  `link`, `onClose`, `closeLabel`, and the shared base props; each slot acts as on `StratumCallout`, with small buttons.
  The actions sit at the end of the row, link first, then the secondary and the primary button, both small, and the
  close button comes last. The link is external by default, as on `StratumCallout` (`isExternal: false`,
  `externalLabel:`); `onClose`, `closeLabel`, and the reading (one group of the title then the description, icon hidden)
  act as on `StratumCallout`, and so does the `strong` secondary button's theme mode, which follows the surface's
  brightness. It draws the same accents as `StratumCallout` in a compact row, except that `strong` has no border, and
  lays out as `StratumInlineAlert` does: the same top-aligned title and description with the same padding (at both sizes
  as on a `medium` inline alert: the title keeps its one-line width and the description takes the rest and wraps, the
  title wraps only to leave the description its longest word, and the two stack once their two longest words cannot sit
  side by side), `size` steps (`WidgetSize.medium`, default, at least 40 px tall, or `WidgetSize.large`, at least 48
  px), least widths, `customWidth` and `customHeight`, icon and close button at the top, and reflow, where only the
  actions move under the text and the close button keeps the end of the first row. Its own side paddings differ: 12 px
  each side at `large`, 12 px start and 8 px end at `medium`. A tight parent narrower than the least width may overflow.
  It needs a bounded width: in a `Row` or a horizontal scroll, wrap it in `Expanded` or a `SizedBox`. `customStyle` is a
  `StratumInlineCalloutCustomStyle` (`background`, `borderColor`, `textColor`, `iconColor`) that acts as
  `StratumCallout`'s does.

- **`StratumInlineCalloutMetrics`** — `StratumInlineCalloutMetrics.of(size)` holds the least width the row draws:
  `minWidth`, 280 px at `large` and above and 220 px at `medium` and below.

**Short example:** `StratumInlineCallout(description: 'Changes apply after you save.')`

**Key props:** `description`, `title`, `showIcon`, `icon`, `accent`, `primaryButton`, `secondaryButton`, `link`,
`onClose`, `closeLabel`, and `customStyle`.

**Catalog path:** Feedback / Callout / Inline callout

## State section

**When to use and not:** Show an empty, error, or success state that fills a page or main section, in a title, a
description, and optional actions. A panel, list, sidebar, or modal body that has nothing to show takes
`StratumEmptyStateSection`, and content that is still loading takes `StratumListSkeleton`.

- **`StratumStateSection`** — `StratumStateSection(title: 'Nothing found', description: 'Try another word.',
  illustration: art)` draws the `illustration` for `type: StratumStateSectionType.illustration` (the default) or an icon
  for `StratumStateSectionType.icon`; `accent` is a `StratumStateSectionAccent` (`strong` by default, `medium`,
  `light`); `center` (true by default) stacks the graphic above the text and centers both, except a `strong`
  illustration, which sits beside the text, both centered, once the text keeps the least width of its size there and
  the row stands no taller than the stack;
  `center: false` draws the graphic before the text at the start edge, an illustration at `medium` and `large` centered
  on the text vertically and every other graphic at the top with it, and moves the text under the graphic, at the full
  width, when the text cannot keep the least width of its size beside the graphic or the row would stand taller than
  the stack. The `light` text, and the `medium`
  text in the light themes, is drawn below the contrast bar, as Figma draws it. The section takes `customWidth` when
  set, else its parent's width, raises a `customWidth` below the least width of its size to it (a narrower parent still
  wins), and hugs its text, so longer text or a larger text scale makes it taller; only the graphic keeps its size.
  `customHeight` is a least height: it picks the size step and never clips the text. It needs a bounded width: in a
  `Row` or a horizontal scroll, wrap it in `Expanded` or a `SizedBox`. A screen reader finds one group: the title as a
  heading node, then the description as its own node. The graphic, an illustration or an icon, has no node, so the title
  carries the message; the section announces nothing on its own. A `StratumIllustration`, also one wrapped in another
  widget, draws in the accent's icon color at 95% opacity; any other widget you pass as `illustration` keeps its own colors.
  `stateKind` (`StratumStateKind`, `positive` by default), `stateIconColor`, `brandMark`, and `actions`
  (`StratumStateActions.buttons(...)` or `.slot(widget)`, null for no row) work as in `StratumEmptyStateSection`,
  drawing and tabbing as in `StratumEmptyStateSection`; the kind shows only where
  the state icon does: `type: StratumStateSectionType.icon` at the `strong` accent and the `large` and `medium` sizes.
  `icon` (a `Widget?`, null by default) replaces the icon type's graphic: the kind's mark and the brand mark on the state
  icon, which then draws a neutral square and ring with the icon at 32 px in the primary icon color (the inverse icon
  color under `stateIconColor`), and elsewhere the plain magnifier, at its size and color, `iconColor` included. An
  `Icon` with no size or color takes those; any other widget keeps its look inside that box. It is hidden from a screen
  reader, and the illustration type ignores it.
  The `brand` kind shows `brandMark`, else the theme's `logo` slot (its dark file in a section given `themeMode: ThemeMode.dark`), else the Stratum logo; only the Stratum logo draws
  in `icon.color.brand` (the inverse icon color under `stateIconColor`), while `brandMark` and the theme's logo keep
  their own colors. `customStyle` is a `StratumStateSectionCustomStyle` (`titleColor`, `descriptionColor`, `iconColor`)
  that lays your colors over the accent's, field by field; `iconColor` colors the icon graphic and a
  `StratumIllustration`, never the state icon, which takes `stateIconColor`.

- **`StratumStateSectionMetrics`** — `StratumStateSectionMetrics.of(size, type:, accent:)` holds the lengths a step
  draws: `minWidth`, `height` (which a custom height picks the step by), `iconSide`, `illustrationWidth`,
  `illustrationHeight`, and `textGap`.

**Short example:** `StratumStateSection(title: 'Nothing found', description: 'Try another word.', illustration: art)`

**Key props:** `title`, `description`, `type`, `illustration`, `accent`, `center`, `stateKind`, `actions`, and
`customStyle`.

**Catalog path:** Feedback / State / State section

## Empty state section

**When to use and not:** Show that a panel, list, sidebar, or modal body has nothing to show yet, in short plain words
that name what is missing. An empty, error, or success state that fills a page or main section takes a state section,
and content that is still loading takes `StratumListSkeleton`.

- **`StratumEmptyStateSection`** — `StratumEmptyStateSection(title: 'No files yet', description:
  'Files you add show up here.')`. `title` and `description` are required and not empty. `accent` is a `StratumEmptyStateSectionAccent`
  (`strong` by default, `medium`, `light`): `strong` draws a state icon with full-strength text, `medium` the Stratum
  logo with softer text, and `light` a faint magnifier with faint text; the `light` text is drawn below the contrast bar
  in every theme, and the `medium` text below it in the light themes, as Figma draws them. The `strong` accent draws the
  state icon at `large` and `medium` and the logo at `small`. `center` true (default) draws the icon above the text with
  both centered, `center` false draws the icon before the text at the start edge, and moves the text under the icon, at
  the full width, when the text cannot keep the least width of its size beside the icon or the row would stand taller
  than the stack. `size` takes
  `WidgetSize.large`, `WidgetSize.medium`, or `WidgetSize.small`, which sets the icon side, the gap, the text styles,
  and the least width (280, 216, and 216 px). The section takes `customWidth` when set, else the parent's width (a tight
  parent still wins), and hugs its text, so longer text or a larger text scale makes it taller and only the graphic
  keeps its size; `customHeight` is a least height that also picks the size step and never clips the text. It needs a
  bounded width: in a `Row` or a horizontal scroll, wrap it in `Expanded` or a `SizedBox`. `themeMode` is the shared
  base prop. The icon, logo, and state icon are hidden from a screen reader; the title reads as a heading before the
  description in one group. It takes no focus itself. `stateKind` is a `StratumStateKind` (`brand` by default,
  `positive`, `info`, `warning`, `negative`, `search`) that picks the mark and colors of the state icon, drawn where
  the state icon shows (`strong` at `large` and `medium`); `stateIconColor` replaces the kind's colors and keeps its
  mark. The `search` kind draws a neutral square and ring.
  `icon` (a `Widget?`, null by default) wins over the kind and `brandMark`: on the state icon it sits at 32 px on a
  neutral square and ring, in the primary icon color (the inverse icon color under `stateIconColor`); elsewhere it
  replaces the magnifier or the logo at that size, in the accent's icon color or `customStyle.iconColor`. An `Icon`
  with no size or color takes those; any other widget keeps its look inside that box. It is hidden from a screen reader.
  The state icon's ring draws 8 px past the section's top and start edges, so a clipping parent must leave that room.
  Wherever the section draws the logo (the `brand` kind's state icon, and the logo of `medium` and of `strong` at
  `small`) it shows `brandMark` if passed, else the theme's `logo` slot (its dark file in a section given `themeMode: ThemeMode.dark`), else the Stratum logo; only the Stratum logo is
  tinted, in `icon.color.brand` at `strong` and the `brand` kind (the inverse icon color under `stateIconColor`) and in
  `icon.default.secondary` at `medium`, while `brandMark` and the theme's logo keep their own colors. `actions` is null
  by default and draws no row; `StratumStateActions.buttons(primary:, secondary:, tertiary:, position:)` takes
  `StratumFeedbackAction`s and a `StratumBottomActionsPosition` (`horizontalResponsive`, `horizontal`, `start`,
  `center`, `end`, or `vertical`; each lays the buttons out as it does in `StratumBottomActions`, at the section's size;
  with no `position`, the buttons sit at the center of a centered section and at the start otherwise), and
  `StratumStateActions.slot(widget)` shows your widget in place of the buttons. Each button's look follows its slot and
  the accent (`strong`: filled brand, outline, ghost; `medium` and `light`: outline, ghost, ghost) and its size follows
  the section's. The row draws tertiary, secondary, then primary, but primary first at `start` and `vertical`; a
  `horizontal` row that stacks puts the primary on top, and Tab reaches the buttons in drawn order.
  `customStyle` is a `StratumEmptyStateSectionCustomStyle` (`titleColor`, `descriptionColor`, `iconColor`) that lays
  your colors over the accent's, field by field; `iconColor` colors the `light` accent's magnifier and an `icon` drawn
  outside the state icon, since the state icon takes `stateIconColor` and the logo has its own colors.

- **`StratumEmptyStateSectionMetrics`** — `StratumEmptyStateSectionMetrics.of(size, accent:)` holds the lengths a step
  draws: `minWidth`, `height` (which a custom height picks the step by), `iconSide`, and `textGap`.

**Short example:**
`StratumEmptyStateSection(title: 'No files yet', description: 'Files you add show up here.', accent: StratumEmptyStateSectionAccent.medium)`

**Key props:** `title`, `description`, `accent`, `center`, `stateKind`, `actions`, and `customStyle`.

**Catalog path:** Feedback / State / Empty state section

## Alert modal

**When to use and not:** Ask the user to confirm one decision or acknowledge one outcome, such as before a delete; a
form, a list, or more than one decision belongs on `ModalLayout`, and a status that stays on the page on
`StratumAlert`.

- **`StratumAlertModal(title:, description:)`** — the alert's content on a `ModalLayout`: a graphic, the title, and
  the description. Both texts must not be empty; a debug build asserts.
- **`showAlertModal(context, builder:)`** — opens the alert in the look `showAutoModal` picks and completes with the
  value a button pops with, else null. It also takes `semanticsLabel:` and `useRootNavigator:`. For a fixed look, call
  `showCenterModal`, `showFloatModal`, or `showSheetModal` with the same `builder`. Return the alert from the builder's
  first frame, with no placeholder before it: until the alert is there, a tap outside closes the modal.

  ```dart
  final confirmed = await showAlertModal<bool>(
    context,
    builder: (modalContext) => StratumAlertModal(
      title: 'Delete this file?',
      description: 'You cannot undo this.',
      feedbackState: FeedbackState.negative,
      primaryButton: StratumButton(
        label: 'Delete',
        style: StratumButtonStyle.destructive,
        onPressed: () => Navigator.of(modalContext).pop(true),
      ),
      secondaryButton: StratumButton(
        label: 'Cancel',
        onPressed: () => Navigator.of(modalContext).pop(false),
      ),
    ),
  );
  ```

- **Kinds** — `feedbackState` picks the mark: `positive` (the default, a check), `negative` (a triangle), `warning`
  (a diamond), or `info`.
- **Slots** — `icon:` draws in the mark's place; `illustration:` draws there in a 256 x 194 box, beside the text where
  both fit, else above it. Pass one of the two, not both; a screen reader skips the graphic. `content:` draws in place
  of the graphic, the title, and the description.
- **Look** — `showGraphic: false` hides the graphic; `align: StratumAlertModalAlign.start` starts the graphic and text
  at the start edge instead of `center`.
- **Surface** — `layoutSize:` (`ModalLayoutSize`, default `medium`), `showClose:` (the centered modal's close button,
  default true), `customStyle:` (`ModalLayoutCustomStyle`), and `themeMode:`.
  `customStyle` draws nothing when the alert sits inside another modal layout.
- **Inside another modal layout**, such as a pushed `ModalPage`, the alert draws its content alone; open it there with
  `showClose` and `layoutSize` left to the outer layout.
- **Buttons** — `primaryButton:`, `secondaryButton:`, and `tertiaryButton:` take a `StratumButton`; a button that sets no
  `style` or `size` draws filled brand, outline, or ghost, all large. A press runs the button's own `onPressed` and
  leaves the alert open. `actions:` draws a widget in the buttons' place.
- **Closing** — in every show call, a tap outside does nothing unless `dismissOnTapOutside: true` (default false)
  and the call's own `dismissOnTapOutside` also allows it. Esc, back, and a drag down on a sheet close the modal with
  null, also with `showClose: false`, and run no button's handler. A tap on a sheet's handle closes it while a tap
  outside does nothing, or when no scrim is left to tap. With the call's `dismissOnDrag: false`, a drag only resizes
  the sheet between half and full height and the handle takes no tap. On a pushed page, Esc and back leave only that
  page.
- **First focus** — in a show call, or on a pushed `ModalPage`, focus starts on the first button that can take it, by
  rank: primary, secondary, tertiary. A button whose own `style` is `destructive` ranks after all the others, so it
  starts with the focus only when no other button can. A disabled button is passed over. With no button that can, focus
  starts on the first control of the content and actions, else on the alert itself, where Tab reaches the close button
  in the centered look. The focused control is scrolled into view. An alert so long that this would scroll the title,
  or the start of the `content:` in its place, away opens there instead: the focus rests on the alert itself, nothing
  scrolls, and Tab goes on in reading order. It is placed
  once; a later rebuild leaves focus where the user put it. Closing gives focus back to the control that opened the modal.
- **Cancel button** — give a destructive alert a cancel button as its `secondaryButton`; nothing in the component
  enforces this, and with no other button the focus starts on the destructive one.
- **Screen reader** — in a show call, the modal reads as an alert dialog named by the `title`, then the
  `description`, also when `content:` shows in their place. The show call's `semanticsLabel:` replaces the title. The
  title is a header. On a pushed page the modal takes the alert's name and role while that page shows.
- **Button position** — `actionsPosition:` (`StratumBottomActionsPosition`): `horizontal` (default, equal widths),
  `horizontalResponsive`, `start`, `center`, `end`, or `vertical` (a centred column, at most 400 px). `start` draws
  primary, secondary, tertiary; the others draw tertiary, secondary, primary.
- **Too narrow** — `horizontal` stacks every button at full width once one does not fit its equal part; `start`,
  `center`, `end`, and `horizontalResponsive` wrap onto further rows. A stack or column puts the primary button on top.
- **Loading** — `loading: true` covers the navigator the route is on, scrim included, with the loading layer. That is the
  whole window for the root navigator, the default; with `useRootNavigator: false`, what sits outside the nearest
  navigator, such as a tab bar, stays live. No tap, drag, Esc,
  back, key, shortcut, or screen reader reaches the alert, and only the app's own `Navigator.pop` closes it; media,
  volume, brightness, and power keys still reach the device. `loadingLabel:` replaces the built-in loading label, and
  `showLoadingLabel: false` (default true) hides it while a screen reader still reads it. Focus returns to the control
  that held it once loading ends, else to where First focus above would put it. When loading ends with a `title` or `description` other than the one it started
  with, a screen reader speaks both once; with the same text it stays quiet. The show call takes a `builder`, so hold the flag in the app and rebuild the alert.
  An alert drawn in a page, with no show call, draws no layer.

  ```dart
  final deleting = ValueNotifier(false);
  final failed = ValueNotifier(false);

  showAutoModal<bool>(
    context,
    builder: (modalContext) => ListenableBuilder(
      listenable: Listenable.merge([deleting, failed]),
      builder: (_, _) => StratumAlertModal(
        title: failed.value ? 'Could not delete the file' : 'Delete this file?',
        description: failed.value
            ? 'Check your connection and try again.'
            : 'You cannot undo this.',
        feedbackState: FeedbackState.negative,
        loading: deleting.value,
        loadingLabel: 'Deleting',
        primaryButton: StratumButton(
          label: 'Delete',
          style: StratumButtonStyle.destructive,
          onPressed: () async {
            failed.value = false;
            deleting.value = true;
            try {
              await deleteFile();
              if (modalContext.mounted) Navigator.of(modalContext).pop(true);
            } catch (error, stackTrace) {
              FlutterError.reportError(
                FlutterErrorDetails(exception: error, stack: stackTrace),
              );
              // Without this the layer stays, and nothing closes the alert.
              failed.value = true;
              deleting.value = false;
            }
          },
        ),
        secondaryButton: StratumButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(modalContext).pop(false),
        ),
      ),
    ),
  );
  ```

**Related:** `ModalLayout` and the show calls in [layout.md](layout.md).

**Catalog path:** Feedback / Alert modal

## Marketing modal

**Use for:** announcing one new feature or upgrade offer at a natural pause, with one main action. An error or a system
status belongs on `StratumAlert` or `StratumAlertModal`, and a message with more than one input on `ModalLayout`.

**Over the page or in it:** open it with `showMarketingModal` when the offer deserves the EndUser's attention now; it
always has a backdrop. A promotion that can wait goes in the page as a card, which blocks nothing.

- **Open** — `await showMarketingModal<T>(context, builder: (modalContext) => StratumMarketingModal(...))` completes
  with the value the modal pops with, else null when the EndUser dismisses it. A button closes nothing by itself: call
  `Navigator.of(modalContext).pop(value)` in its `onPressed`. It picks the look as `showAutoModal` does: a centered modal
  at tablet width and above, else a floating or a bottom sheet. `showCenterModal`, `showFloatModal`, and
  `showSheetModal` hold one look at every width. `semanticsLabel:` replaces the title as the name a screen reader reads;
  `useRootNavigator: false` pushes on the nearest navigator.

  ```dart
  final upgrade = await showMarketingModal<bool>(
    context,
    builder: (modalContext) => StratumMarketingModal(
      title: 'Upgrade to Premium',
      description: 'Get unlimited projects and priority support.',
      position: StratumMarketingModalPosition.top,
      actionsPosition: StratumBottomActionsPosition.vertical,
      primaryButton: StratumButton(
        label: 'Upgrade now',
        onPressed: () => Navigator.of(modalContext).pop(true),
      ),
      secondaryButton: StratumButton(
        label: 'Maybe later',
        onPressed: () => Navigator.of(modalContext).pop(false),
      ),
    ),
  );
  ```

- **Card in a page** — put `StratumMarketingModal(...)` in the layout. It draws the surface of a centered modal, fills
  its parent up to its width, takes no focus, and announces nothing.

  ```dart
  if (showOffer)
    StratumMarketingModal(
      title: 'Try shared folders',
      description: 'Work on the same files with your whole team.',
      primaryButton: StratumButton(label: 'Create folder', onPressed: createFolder),
      onClose: () => setState(() => showOffer = false),
    ),
  ```

- **Texts and slots** — `title:` and `description:` must not be empty; a debug build asserts. `content:` draws below
  the description. Pass at most one of `icon:` (drawn in the brand circle in place of the lightbulb), `illustration:`,
  and `media:` (an image or a video; a `StratumMediaPreview` for one that opens in the media viewer). A screen reader
  skips the icon and the illustration. A Stratum picture in `media:` has square corners there, so only the modal's own
  are round; a `borderRadius` in the `customStyle` of a `StratumImage` or `StratumVideo` wins.
- **Position** — `position:` (`StratumMarketingModalPosition`): `start` (default), `end`, or `top`; start and end
  follow the text direction. A sheet draws the graphic on top whatever it says, with `media` at its top edge under the
  handle.
- **Width** — 400 with the graphic on top, 600 with an icon or an illustration beside the text, and 800 with media
  beside it. `layoutSize:` (`ModalLayoutSize`) sets another. With less room than its width, a modal or card at `start`
  or `end` takes the whole `top` look; `content:`, `actions:`, and the graphic keep their state. It cannot sit under
  `IntrinsicWidth` or `IntrinsicHeight`.
- **Style** — `customStyle:` (`ModalLayoutCustomStyle`) lays over the parts of the modal layout; a card's width and
  `minHeight` go in its `surface`. `themeMode:` picks the theme.
- **Buttons** — `primaryButton:`, `secondaryButton:`, and `tertiaryButton:` take a `StratumButton`; a button that sets no
  `style` or `size` draws filled brand, outline, or ghost, all large. `actions:` draws a widget in the buttons' place.
- **Text input** — `textInput:` takes a `StratumTextInput` and draws it before the primary button; the secondary and
  tertiary buttons are not drawn. The field draws large unless it sets `size`, keeps its own label, error, and
  callbacks, and takes the button below it when a 200 px field does not fit beside it.
- **Button position** — `actionsPosition:` (`StratumBottomActionsPosition`). Left unset, the buttons share the row in
  equal parts in a sheet, else center with the graphic on top and sit at the start beside it. Buttons that do not fit
  wrap or stack.
- **Close** — over the page, a centered modal shows a close button unless `showClose: false`; a sheet has none. A tap on
  the backdrop, Esc, back, the close button, a drag down on a sheet, or a dismiss button closes it, and each way but
  your own button gives null. Leave `onClose:` out for that. Set it to take the close button over: it alone runs at a
  press, and nothing closes until the app does, with `Navigator.of(modalContext).pop()` over the page, at once or after
  an `await`. A card in a page shows the button only with `onClose`: a press moves focus to the next control outside the
  card, else the previous one, then calls it, and the app removes the card. `closeButtonStyle:`
  (`StratumModalCloseButtonCustomStyle`) styles the button.
- **Over media** — the close button and the handle take the look of the picture under them, with no `MediaGround` from
  the app, and their plain look once it scrolls away. Automatic status bar icons follow media under the bar too.
- **Keyboard and screen reader** — over the page, focus starts on the first button that can take it (primary,
  secondary, tertiary, destructive ones last), never on the text input, and returns to the opener at the close. A screen
  reader reads a dialog named by the title and then the description. Give `media:` a label that says what it shows.
- **Inside another modal layout** — such as a pushed `ModalPage`, it draws its content alone, and that layout's close
  button and size apply.
- **Removed names** — `customWidth` and `customHeight` (use `layoutSize`, or `width` and `minHeight` in
  `customStyle`'s `surface`), and `closeLabel` (the button reads the built-in "Close"). A `customStyle:` that was a
  `WidgetStyle` is now its `surface`.

**Related:** `ModalLayout` and the show calls in [layout.md](layout.md).

**Catalog path:** Feedback / Marketing modal
