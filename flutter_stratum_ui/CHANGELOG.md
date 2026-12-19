# Changelog

## Unreleased

- Breaking: the package moves into the `flutter_stratum_ui/` folder of the repository. A git dependency adds
  `path: flutter_stratum_ui` beside its `url:`:

  ```yaml
  # before
  flutter_stratum_ui:
    git:
      url: https://github.com/nontravis/flutter-stratum-ui.git

  # after
  flutter_stratum_ui:
    git:
      url: https://github.com/nontravis/flutter-stratum-ui.git
      path: flutter_stratum_ui
  ```
  A dependent pinned to a commit before the move keeps the old line without `path:` until it moves its ref past the
  move.
- Breaking: the agent skill `flutter-stratum-ui` is renamed `flutter-stratum-ui-usage` and now ships inside the
  package, at `flutter_stratum_ui/skills/flutter-stratum-ui-usage/`. An app installs it, and later updates it, from
  its project root:

  ```sh
  dart run skills@ get -p flutter_stratum_ui
  ```

  An app that copied the old `skills/flutter-stratum-ui/` folder deletes that copy after the install.
- A component's `windowSize` now covers its whole subtree: every per-window-size token, style override, and the Material
  text theme under it resolve for that size, `context.windowSize` and `context.deviceWindow.windowSize` return it, and
  a route it opens (a dialog, `showMenu`, a modal sheet) or a combobox list reads the size and theme where it mounts. A component with a
  `windowSize` needs no `WindowSizeScope` above it and does not rebuild when the window crosses a breakpoint.
- Breaking: `StratumRemoteThemeErrorCode.unsafeIllustration` is renamed `unsafeSvg` (catalog code `unsafe_svg`).
- Breaking: a remote theme zip's SVG files are capped at 128 KiB each, down from 1 MiB.
- Breaking: a remote theme zip's `assets:` slot SVG files (`splash-screen`, `loading`) now pass the same install rules
  as illustration files; a file that breaks one fails the install with `unsafe_svg`. A slot SVG holding `<style>`,
  `<image>`, or `<script>` is now refused.
- Breaking: a remote theme zip's SVG file that expands past 5,800 elements once every `<use>` and `url(#id)` reference
  resolves is refused with `unsafe_svg`. `install`, `preload`, and the `stratum_theme` `check` and `pack` commands
  refuse it, so a zip that installed before can now fail.
- Breaking: a remote theme zip's SVG file holding a self-closing `clipPath`, `symbol`, `mask`, or nested `svg` element
  is refused with `unsafe_svg`.
- Breaking: a remote theme zip's SVG file holding an element after its root element is refused with `unsafe_svg`.
- `showModalLayout` gains `dismissOnDrag` and `dismissOnTapOutside`, both default `true`.
- A mouse now drags a `showModalLayout` sheet, on its handle and body, and drag-scrolls the scroll views in its body.
  A mouse press that moves 2 px or more on a control in the sheet becomes a drag, not a click, and a vertical mouse
  drag over a `SelectableText` or a multiline `TextField` in the body moves the sheet instead of selecting text; wrap
  the body in a `SelectionArea` to let a mouse select it, though a slow, purely vertical drag still moves the
  sheet. A route sheet's handle shows a grab cursor.
- A pointer tap on a `showModalLayout` sheet's handle no longer closes it while `dismissOnTapOutside` is true; the
  handle is for dragging. Enter or Space on the focused handle and the screen reader's dismiss action still close it,
  and with `dismissOnTapOutside: false`, or when no scrim is left to tap (a full-width sheet at the top), a tap on
  the handle closes the sheet.
- While a route bottom sheet is pulled up past its height, its surface color fills the band under its bottom edge
  (solid surfaces only).
- `ModalLayout.fullHeight` is renamed `reachesTop`: it states that a bottom sheet's top edge reaches the status bar.
- `StratumDisabled` gains `grayscale`: true draws a disabled subtree in gray as well as faded; null follows the theme.
- The theme schema moves to v2.6 and adds `component.disabled-grayscale` (default `false`) to gray every disabled
  component app-wide.
- The theme schema moves to v2.7 and adds the chat curves `animation.curve.chat`, `emphasizedOut`, `overshoot`, and
  `change` (defaults `cubic(0.199, 0.011, 0.279, 0.910)`, `easeOutQuint`, `cubic(0.34, 1.56, 0.64, 1)`, `ease`) and the
  springs `animation.spring.swipeSnap` (stiffness 1500, damping ratio 1, mass 1) and `swipeFill` (400, 0.5, 1). Read
  them as `StratumAnimation.chat`, `.emphasizedOut`, `.overshoot`, `.change`, `.swipeSnap`, and `.swipeFill`; a spring
  value outside stiffness 50 to 10,000, mass 0.1 to 10, or damping ratio 0.2 to 2, or one that is not a finite number, is
  `expected_spring`; a `cubic` curve's `b` and `d` must lie from -1 to 2, and `animation.reverseDuration` may not make
  a level's reverse run past 60,000 ms. New public surface: `StratumSpringConfig`,
  `StratumAnimationConfig.springs`, the `StratumAnimation` fields `chatCurve`, `emphasizedOutCurve`, `overshootCurve`,
  `changeCurve`, `swipeSnapSpring`, and `swipeFillSpring`, and the six getters above.
- A disabled component nested in another disabled one now fades once instead of twice.
- The theme schema moves to v2.9 and moves `opacity` into `light` and `dark` sets, each with `disabled` and `scrim`,
  with optional `highContrastLight` and `highContrastDark` overlays; a file below v2.9 keeps the flat `disabled` and
  `scrim`, which read as both sets. The bundled high-contrast themes darken the scrim to 0.7 and raise the tertiary
  icon tokens.
- Breaking: `StratumThemeConfig.opacity` changes from `Map<String, double>` to `Map<String, Map<String, double>>`, one
  map per set.
- The theme schema moves to v2.10 and adds the spring `animation.spring.pageSnap` (stiffness 900, damping ratio 1,
  mass 1), the settle of a pager, read as `StratumAnimation.pageSnap`; a file below v2.10 that sets it is `unknown_key`.
  New public surface: the `StratumAnimation` field `pageSnapSpring` and the getter `pageSnap`.
- Breaking: `StratumAnimation.fromConfig` throws an `ArgumentError` for a code-built `StratumAnimationConfig` whose
  `springs` map omits `pageSnap`; spread the default springs (`...config.springs`) to keep it.
- `CustomScrollViewLayout` gains `semanticChildCount`, the number of items its slivers hold for a screen reader's "n of
  m"; null keeps the count of `children`.
- `MediaViewerItem.image` and `MediaViewerItem.video` gain `title` and `subtitle`, read in the viewer's top bar.
- `showMediaViewer` gains `moreLabel`, the name of the top bar's More button. The viewer's bar now draws
  the first two actions as buttons and puts the others in a More menu; in a compact window, whatever the platform, the
  zoom buttons move into that menu too.
- The media viewer pages on a primary-button mouse drag at 1x, by the same rule as a touch drag (a third of the width or
  650 logical px per second), and a touch or mouse drag whose first move is long now pages too. A zoomed item still pans
  on a drag. The theme's scroll behavior is unchanged.
- A vertical mouse drag on the media viewer's item at 1x, or a touch drag whose first move is long, now closes the
  viewer by the same rule as a short touch drag. A zoomed item still pans on a drag.
- A tap on the media viewer's item now toggles the chrome no later than the double-tap timeout counted from the press,
  so a press's own length adds no wait; before, it waited the timeout after release. A double tap to zoom now needs its
  second press to come down within that timeout of the first press, not of its release, so a long first press leaves
  less time. The shared double-tap reader behind the web zoom times its window the same way.
- The media viewer's chrome now slides as it fades: the top bar, counter, and top band move 24 px up, and the caption,
  strip, and bottom band 24 px down, on the theme's normal motion duration; reduced motion jumps. On Android and iOS the
  system status bar now hides with the chrome and shows with it, and the app's own bar mode returns when the viewer
  closes; with a screen reader on, the chrome and the status bar stay.
- The media viewer's open no longer fades the whole page: the black ground and the controls fade in while the picture
  draws at full strength. An item that enlarges from the opener's widget flies on the picture that widget already
  shows, and the viewer loads that item's full picture and the strip's thumbnails only once the open ends, so the open
  fetches and decodes nothing. The close fades the ground and the controls out the same way; an item no widget takes
  back fades out on its own, from full strength even when the close interrupts the open.
- The media viewer's thumbnail strip now follows Telegram Android: the current thumbnail sits at the middle of the
  viewer whatever the item count, every other thumbnail is a 3:4 portrait crop with the theme's smallest corner radius,
  and the current one keeps the height and widens to its picture, at least 1.25 and at most 2 times the others'
  width, with 8 px of room on each side. Dragging, flinging, or wheeling the strip makes the thumbnail under the middle
  the item in view at once, the pager jumping with no move animation and every thumbnail drawn at one width until the
  strip rests; on release, or when a wheel burst ends, it settles on the nearest thumbnail. A page the strip scrubs to
  draws its preview, or its thumbnail's picture, and loads its full picture only once the strip rests. A strip with all its thumbnails in view no longer centers as a
  group, and a place is at least as wide as the platform's tap target, so on Android the thumbnails sit 6 px apart.
- A disabled link draws its normal look in gray, faded; a disabled `LinkifiedText` grays only its links.
- A disabled accordion or accordion group fades as one, with no per-part disabled look.
- Breaking: `StratumLinkTextStyle.disabledColor` is removed; to fade a link without the gray, disable it through a
  wrapping `StratumDisabled(grayscale: false)` instead of its own `disabled`.
