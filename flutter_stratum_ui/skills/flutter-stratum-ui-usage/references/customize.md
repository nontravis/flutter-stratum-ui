# Customize

## Disabled components

- **`disabled: true`** — on any component built on `StratumStatelessWidget` or `StratumStatefulWidget`, the
  base paints it at the theme's `opacity.disabled` (0.5 by default), shows the forbidden cursor over each tap
  surface inside it (a part that takes no input, such as a badge's label, keeps the normal cursor), lets no tap,
  long press, drag, or hover run its action — a tap reaches a gesture detector wrapped around it, as with a
  Flutter button whose `onPressed` is null — and keeps it and every node inside it out of focus and Tab order,
  losing focus if focused. A screen reader marks it disabled on its own node. Turning `disabled` off keeps the
  component's state. A `StratumInkWell` press already down when it turns disabled is cancelled and runs no action; a
  scroll already holding the finger goes on, and a `GestureDetector` you write inside it finishes its gesture
  underway. Turning `disabled` on or off fades the dimming on the theme's default animation style.
- **A disabled subtree** — wrap any subtree in `StratumDisabled(disabled: true, child: ...)` to fade and block it as
  one, at the theme's `opacity.disabled` or at your `opacity` from 0 to 1; `grayscale: true` also draws it
  desaturated by luminance, moving with the fade (null takes the theme's `component.disabled-grayscale`, `false` in
  the package default); `dims: false` and `contributesSemantics: false` are the opt-outs. A component that wants gray
  builds its own `StratumDisabled(grayscale: true)`. The bases set no grayscale of their own, so the theme's
  `component.disabled-grayscale` decides for every base component: `true` there grays each disabled one app-wide. Nested disabled subtrees show one fade: inside a fading
  `StratumDisabled` an inner one adds no fade of its own, and adds no gray when the outer one already draws gray.
- **Your own disabled look** — a component overrides `@protected bool get dimsWhenDisabled => false` to draw its
  own; the cursor, input, focus, and screen-reader rules still hold. Under a disabled `StratumDisabled` ancestor,
  read `StratumDisabled.fadesOf(context)` in `build` and skip your own look when it is true, so only the ancestor's
  fade shows. A widget extending neither base gets none of this.
- **A decorative component** — a component that gives a screen reader nothing to read, such as a caret, overrides
  `@protected bool get contributesSemantics => false`; while disabled it then gets no screen-reader node, and the
  dimming, cursor, input, and focus rules still hold.
- **A box above the disabled wrapper** — a component overrides `@protected Widget wrapOutside(Widget child)` to wrap
  what the base builds, the disabled wrapper included, in a widget of its own; the default returns `child`.
- **One box widget at its root** — a component on either base builds exactly one box widget at its root, never
  `Expanded`, `Flexible`, or `Positioned`; the base asserts no `ParentDataWidget` root in debug builds, so move the
  parent-data widget to the call site instead. A sliver root is not caught by this assertion; it fails Flutter's own
  box-child assertion instead.

## Custom size

- **`customWidth` and `customHeight`** — shared props on both bases, right after `size`: the box width and height in
  logical pixels, each optional and each winning over `size` on its own axis. Each must be finite and above 0; a debug
  build asserts it, and a release build reads an invalid one as unset. The inner parts (stroke, padding, glyph, text)
  keep the largest `size` step whose box is no larger than the custom height, else the smallest; with no custom
  height they keep the `size` step, even when `customWidth` is set. A parent that gives the component a tight width
  (a `ListView` child, a stretched `Column` child) overrides `customWidth`, as every Flutter constraint does; wrap the
  component in an `Align` or a `Center` there.
- **`customSize`** — a square or round component (`StratumCircleAvatar`, `StratumSquaredAvatar`, `StratumStatusDot`,
  `StratumSpinner`, `StratumSpinnerIndeterminate`, `StratumCaret`, `StratumIconButton`) takes one `customSize` in
  place of the two, which sets both, so it never draws as an oval; it reads back as the component's own
  `customSize` field. Every other sized component takes `customWidth` and `customHeight`.
- **Order** — from the top: an instance `customStyle` size field, then the custom size, then an app-wide component
  default's size fields, then the `size` step. A custom axis drops the app-wide default's fields of that axis
  (`width`, `minWidth`, `maxWidth` or `height`, `minHeight`, `maxHeight`) at every window size, and keeps the other
  axis's. A subclass's default style, registered app-wide under the subclass's own type, ranks as an app-wide default.
  An instance `customStyle` `minWidth`, `maxWidth`, `minHeight`, or `maxHeight` clamps the custom size on its axis,
  and the inner step follows the clamped height; a square component clamps its one side inside both axes' bounds. The
  caret's instance style only grows its box past the side.
- **On a component of your own** — forward `super.customWidth` and `super.customHeight`, or, for a square one, take
  `this.customSize` and pass `super(customWidth: customSize, customHeight: customSize)`. Read them with
  `resolveBoxSize(context, boxOf: ..., steps: ..., bounds: customStyle, square: ...)`: pass the height-axis box of
  each step you draw and those steps, ascending; the result holds `width` and `height` (each null when unset) and the
  `step`. Pass its app-wide default style through `withoutCustomSizeFields` before merging it, or call
  `resolveStyle`, which does.

## Named colors

- **Named colors** — a component of your own on `StratumStatelessWidget` or `StratumStatefulWidget` maps its `color`
  prop with `resolveColor(context, (colors) => colors.icon.color, fallback)`: the token of that name in the group
  you pick (`background.color`, `border.color`, `icon.color`, or `text.color`; `red`, `green`, and `amber` read the
  group's `negative`, `positive`, and `warning` tokens), else `fallback` when `color` is null
  or the group has no token of that name. Read a group by name yourself with
  `StratumTheme.of(context).color.icon.color[ColorEnum.blue]`, which gives null for a name the group lacks; a token
  the package's default theme gains joins the lookup in the next package release; an app's own theme can only
  restyle the names the package already has. To list every color of the theme and mode shown, read
  `StratumTheme.of(context).color.byName`, an unmodifiable map from each token path (`brand.normal`,
  `background.color.blue`) to its color.
- A component's size hook is `resolveDefaultSize(context)`: the widget's `size` when set, else
  the default widget size of `resolveTheme(context)` for the widget's window size (a passed `windowSize` wins), so a
  subclass that overrides `resolveTheme` sets its own default size. `resolveTheme(context)` gives the theme of the
  widget's `themeMode`; when that is null, of the nearest mode a component above gave, else of the app's mode.
- A component's `themeMode`, when set, reaches its whole subtree: each theme read below that names no mode of its own
  takes it, so a child or a part of the component follows the mode you gave, not the app's. In the component's own
  `build` and `State.context`, a read that names no mode takes the mode above the component, because the scope
  sits below those contexts; the component reads its own mode through `resolveTheme`. Changing `themeMode` between
  unset and a value, or between two values, rebuilds the subtree in the new mode and keeps its state and focus. A
  dialog, sheet, route, or toast opened from the subtree takes the app's mode. The component's own app-wide default,
  read through `resolveStyle`, also comes from the mode above it; give the mode to a parent to make that default
  follow it.
