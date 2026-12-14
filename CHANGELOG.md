# Changelog

## Unreleased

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
- A disabled link draws its normal look in gray, faded; a disabled `LinkifiedText` grays only its links.
- A disabled accordion or accordion group fades as one, with no per-part disabled look.
- Breaking: `StratumLinkTextStyle.disabledColor` is removed; to fade a link without the gray, disable it through a
  wrapping `StratumDisabled(grayscale: false)` instead of its own `disabled`.
