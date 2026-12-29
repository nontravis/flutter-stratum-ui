# Widget Styling

## Values

Values: every Stratum value model compares by value, field by field, and derives a variant with `copyWith`:
`StratumThemeData`, `StratumThemeSet`, `StratumAppPalette`, `StratumMotionLevels` (seven levels, `micro` to `macro`, the
longest), `StratumAnimation`,
`StratumRemoteTheme`, `StratumFontData`, `StratumThemeTransitions`, `StratumTextStyle`, `WidgetStyle`, `Interaction`,
`InteractionState`, `Scroll`, `ImplicitScrolling`, `FocusGroup`, `StratumFocusTokens`, `StratumFocusBorderStyle`, `StratumInkWellStyle`,
`ScrollFocusStyle`, `StratumCaretStyle`, the page, split, modal, and toast values, and the web view values. A
`StratumFocusBorderStyle` compares by value for its `.all` and `.fromMap` properties, by identity for a
`resolveWith` one. A theme data's `*Tokens` groups compare by identity and carry no `copyWith` (`StratumColorTokens`
and the rest), except `StratumFocusTokens`, which compares by value like the list above, so two parses of one theme
compare unequal only outside `focus`. `StratumByWindowSize` has no `copyWith`; its `==` compares the value of each
window size. A sealed family's `copyWith` lives on each case, not on the base type: `StratumWebViewSource` itself has
none, only `StratumWebViewUrlSource` and `StratumWebViewHtmlSource` do. Callbacks, focus nodes, states controllers,
and scroll controllers inside a value compare by identity, and a remote theme's `bytes` and a recipe's shadows
compare by content. `StratumThemeData.copyWith` takes each field's own non-nullable type: pass a field only to
change it. `StratumTextStyle.copyWith(fontSize:` or `colorRole:)` keeps `customSize`/`customColor`, which win when
the recipe resolves; use the fluent getters (`size`, `color*`) instead to change one. No value carries `map` or
`when`: read a sealed one, such as `StratumToastPlacement` or `StratumWebViewSource`, with a Dart `switch`.

## Window-size style overrides

- **`.at()` on a `WidgetStyle`** — a style may carry one optional override per window size: pass
  `style.at(tablet: WidgetStyle(padding: ...), desktop: WidgetStyle(width: ...))` to layer them over the style
  (two `.at()` calls merge their overrides per size); the constructor also takes `windowOverrides` directly for a
  `const` default style. `style.resolve(windowSize)` returns the style with its own fields layered, smallest size
  first, with every override at or below that window size, so a tablet override keeps applying on desktop and a null
  override field keeps the value cascaded from smaller sizes; a style with no override resolves to itself
  (`hasWindowOverrides` tells). Merging two styles where either carries overrides snapshots each size: the merged
  override at a size is the two styles each resolved for that size then merged, so an instance `customStyle` that
  sets one field still shows the default's override fields at larger window sizes; the instance style's own fields
  win at every window size, and its own overrides apply from their size up. A widget resolves for the window size
  from a `WindowSizeScope`/theme window size and rebuilds only when the window crosses a breakpoint.
- **`style.resolvedIn(context)`** — in a widget of your own that reads or rewrites a style's fields (`padding`,
  `backgroundColor`, `copyWith`), resolve first: an override replaces the whole field, so a field read from the
  unresolved style is wrong at every size the override sets. It returns the style resolved for the nearest
  `WindowSizeScope`, or the style itself with no scope read when it has no override; a style with overrides and no
  scope above throws the scope's error. Stratum's layouts and `AnimatedStyledBox` already resolve the styles you pass.

## Page transitions

- **The theme's transition per window size** — every `MaterialPageRoute` and `MaterialPage` (go_router's default
  page) below `StratumThemeApplication` takes the type the theme names for the window size, with no transition code:
  the application's Material theme installs a Stratum page transitions builder for every platform. Name the types in
  `theme.yaml` under `animation.transition`, one for each of `watch`, `mobile`, `tablet`, `desktop`, `big-desktop`; the
  package default names `platform` for all five, Flutter's own page motion, so the iOS slide keeps its swipe-back.
  For `platform` and `cupertino`, the builder delegates to Flutter's whole builder, the outgoing page's motion
  included; during a back-swipe the page tracks the finger, with no curve. A layer may change any of the five and
  add no key; a name outside the nineteen types throws `StratumThemeFormatException` with `expected_transition` at
  its path. A package build without the key reads it as `unknown_key`. A `Theme` of your own below the application
  replaces the builder for its subtree.
- **The nineteen types** — `ScreenTransitionType`: `fade`; the slides `rightToLeft`, `leftToRight`, `topToBottom`,
  `bottomToTop`; `scale`, `rotate`, `size`; `rightToLeftWithFade`, `leftToRightWithFade`; the joined
  `rightToLeftJoined`, `leftToRightJoined`; `platform`, Flutter's default motion for the platform; `cupertino`, the
  Cupertino slide with swipe-back on every platform; `none`; `fadeThrough`; and `sharedAxisHorizontal`,
  `sharedAxisVertical`, `sharedAxisScaled`, from package `animations`.
- **One page's own type** — `PageTransition(type:, child:)` for `Navigator.push`, and
  `StratumTransitionPage(key: state.pageKey, type:, child:)` for go_router's `pageBuilder` or a Navigator 2.0 page
  list; either shows its own type, never the theme's. `PageTransition` also takes `curve`, `duration`,
  `reverseDuration`, `alignment` (the point `scale`, `rotate`, and `size` grow from; the center by default),
  `childCurrent` (the current page, required by the joined types), and `inheritTheme` with `ctx`. In the theme and in
  `StratumTransitionPage`, which have neither, `scale`, `rotate`, and `size` grow from the center and a joined type
  slides the page below out in its own route.
  `NoPageTransition(builder:)` shows its page with no animation and zero push and pop durations, whatever the theme
  names. The page below moves only under an opaque route, or under a route that hands its own delegated
  transition, such as `showCupertinoSheet`: `PageTransition` is translucent by default, so pass `opaque: true`
  for the page below to slide, fade, or parallax; a translucent page leaves it as it was.
- **Timing** — `none` always shows at once, zero push and pop durations in every route, whatever the theme names,
  unless a `PageTransition` caller passes its own; every other type but `platform` and `cupertino` pushes over the level
  the theme's `animation.duration.transition` names and pops over its reverse, on its `standard` curve, unless the
  caller passes its own; `platform` and `cupertino` keep the Flutter motion's durations and, when they show it, its
  curve.
- **Reduced motion** — when `MediaQuery` or the platform asks for reduced motion, every slide, scale, rotation, and
  size change drops: a type with a fade, `fadeThrough`, the shared-axis types, and `platform` on Android, Windows,
  and Linux included, still fades over its full duration on the caller's curve, else the theme's `standard` curve, and
  any other type shows the page at once. An app turns reduced motion on from its own settings with
  `ReduceMotionScope(reduceMotion: settings.reduceMotion, child: ...)`, which makes `context.reducesMotion` true below
  it; `false` leaves the app's `MediaQuery` and the device settings in charge, so it never turns reduced motion off.
- **Flutter floor** — `flutter_stratum_ui` needs Flutter 3.50.3 or later: `google_fonts` 9.0.0, `badges` ^4.0.1,
  and `webview_flutter_wkwebview` ^3.27.0 need 3.50, which also has `MediaQueryData.reduceMotion`, and 3.50.3 fixes
  `Image.toByteData` on Impeller Vulkan, which could read a snapshot before the GPU had drawn it.
- **Own `MediaQuery`** — a subtree wrapped in its own `MediaQuery` must copy `reduceMotion` (for example
  `MediaQuery.of(context).copyWith(...)`), or it masks a `reduceMotion` the app set above it; the device's setting
  still counts.
- **Fly one element between two pages** — wrap the element in `SharedElement(tag:, child:)` on both pages under one
  tag (any `==`-comparable value, such as `'item-$id'`); params `borderRadius`, `fit`, `alignment`, `pictureSize` (the
  decoded picture's size, when known, so the flight aims at it from its first frame), `flyDestinationAlone`, and
  `motion` (an `AnimationStyle`, the theme's `normal` level by default). A Stratum picture component in `child` gives
  the flight its radius and fit; any other child takes `borderRadius` and `fit` on the wrapper (a debug build prints
  one line when either is missing). A page shows each tag once: two shown elements on one route under one tag fail
  a debug assertion. The flight builds `child` again in the root overlay with only the themes above it, so `child`
  holds no `GlobalKey` and reads no provider, `Directionality`, or `MediaQuery` placed below the navigator. It needs
  no router setup and works under `Navigator.push`, go_router, and auto_route, nested navigators included; a tag with
  no partner on the other page, or a source less than half shown in the window and its scroll view, leaves the
  route's own transition. Pair it with a quiet page transition such as `ScreenTransitionType.fade`. With reduced
  motion the element fades instead of flying.
- **Grow a container into its page** (the container transform) — `ContainerTransformRoute(sourceTag:, builder:)` for
  `Navigator.push` and auto_route's `RouteType.custom(customRouteBuilder: ...)` (pass `settings: page`), or
  `ContainerTransformPage(key: state.pageKey, sourceTag:, child:)` in a go_router `pageBuilder` (a `ShellRoute` page
  too) or a Navigator 2.0 page list; the `SharedElement` tagged `sourceTag` is the source, and the page grows out of it
  over a scrim, on the theme's `slow` level by default (`motion:` overrides it), and shrinks back on a pop or back
  swipe. Use it only when the new page is the same thing opened up: a card or list row to its detail page, a floating
  action button to its create page, a search field to the full search page. Use none for a peer page, a page opened
  from a plain button, or a dialog or sheet (`showAutoModal` and the other modal functions keep their own motion), and add no transition code of
  your own. A missing or off-screen source fades the page in place, as does reduced motion. Copy a router's wiring from
  the example app's shared transitions recipes (`apps/example/lib/shared_transitions/`).
- **Drag a page closed** — `dragToClose: DragToCloseDirection.down` (or `up`, `both`) on `ContainerTransformRoute` or
  `ContainerTransformPage`: the page follows the finger, a release past a sixth of the height or a fast fling along
  the drag pops it along the flight it arrived by, and any other release settles back. A scroll view inside moves the page only for a
  drag that starts at its scroll edge. On a plain page, wrap its whole content in `DragToClose(direction:, child:)`
  instead; it fades no ground. Set one of the two, never both on a page. The page keeps its own back or close button. A mouse press on a control of the
  page stays a click for 18 px; a control of your own must offer its tap to a screen reader or show the click pointer for that.
  A mouse drag that starts on a Stratum text field selects its text and never pulls the page; one from a PIN input,
  which selects nothing, pulls it past 18 px.
