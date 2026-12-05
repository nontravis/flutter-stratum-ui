# Control

## Icon button

**When to use and not:** Run one action shown by a glyph alone, for a dense surface where text would crowd it, such as
edit, delete, share, or favorite in a toolbar, a table row, or a card. The main action of a screen, or a glyph that
could be misread, takes the planned Button.

- **`StratumIconButton`** — add `StratumIconButton(icon: StratumIcons.trash, semanticLabel: 'Delete comment',
  onPressed: <delete the comment>)`. It draws the Figma IconButton: a `StratumButtonStyle` (`filledBrand`, `outline`,
  `ghost`, `shaded`, `filled`, or `destructive`; default `filledBrand`, the one style type every button shares) at one of four steps held in code by
  `StratumIconButtonMetrics`: `small` 32 px with a 16 px glyph, `medium` 40 px with 20 px, `large` 48 px with
  24 px, `huge` 56 px with 28 px (the Figma HUGE). A size the four lack takes its nearest step, the smaller
  one on a tie, so `tiny` draws `small` and `extraHuge` draws `huge`. A hovered button draws its style's hover fill and the inner bevel of the theme's `shadow.hover`, `shadow.hover-light`, or
  `shadow.hover-destructive` level its Figma frame binds (none on `ghost`), so a theme restyles the bevel; pressed, disabled, and
  loading buttons draw no bevel. A tap, Enter, or Space runs `onPressed`; a null
  `onPressed` leaves the button inert. `icon` (an `IconData`, a `StratumIcons` member) and `semanticLabel` are
  required; an empty `semanticLabel` asserts in debug builds. `size` (a `WidgetSize`, default the theme's),
  `customSize` (sets both `customWidth` and `customHeight`: logical px, finite and above 0; the button draws that square side, with the
  glyph and radius of the largest step whose side fits it, else `small`, and that step's padding, which drops to 0
  below the smallest step's side; the box never draws smaller than its glyph, so a `customSize` under it grows to it;
  `customStyle.side` wins over it, and it wins over `size`; the tap area still grows to the platform minimum),
  `disabled` (half opacity, no input), `state` (forces the hovered or pressed look for a preview), `loading`,
  `loadingLabel`, `themeMode` (a `ThemeMode`; forces the light or dark look, hover and press overlay included, over the
  app's, null follows it), `progress`, `customStyle`, `metrics`, `spinnerMetrics`, and `progressBarMetrics` are its
  other parameters. The corner radius of every step and the padding of the `small`, `medium`, and `large` steps follow the
  theme's `radius` and `space` tokens, while the `huge` step's padding is 14 px; a null `padding` takes that design padding and 0 draws none; `metrics` (a `StratumIconButtonMetrics`, from `StratumIconButtonMetrics.of(size)` and
  `copyWith`) sets this button's own `side`, `glyphSide`, and `padding` over its step's, `customSize` sets the box over
  it, and `customStyle` wins over both.
  `loading: true` draws the busy look: the glyph gives way to a centered spinner on a subtle gray fill (subtle negative
  on `destructive`, none on `ghost`, and the `outline` keeps its own input fill), the box keeps its size, and a tap,
  Enter, or Space runs nothing while the button stays in the Tab order and keeps focus. `progress` (a fraction from 0
  to 1) draws a bar filled to it in place of the spinner, only while `loading` is true; a value outside 0 to 1 draws
  clamped, and `double.nan` draws the spinner. While busy with no progress, a screen reader reads the name, then
  `loadingLabel`, or the built-in loading label when it is null; it never shows on screen, and an empty `loadingLabel`
  asserts in debug builds. `spinnerMetrics` (a `StratumSpinnerMetrics`) gives the loading arc's stroke and inset, its box
  staying the glyph side; `progressBarMetrics` (a `StratumProgressBarMetrics`) gives the progress bar's thickness, its
  width staying the glyph box; with none, the arc and the bar draw as before, the bar at the small bar step.
- **`StratumIconButtonCustomStyle`** — `StratumIconButtonCustomStyle(side: 64, glyphSide: 32)` sets this button's own
  `side`, `glyphSide`, `padding`, `borderRadius`, `background`, `foreground`, and `borderColor`; each field left null
  keeps the themed value.

**Short example:** `StratumIconButton(icon: StratumIcons.trash, semanticLabel: 'Delete comment', onPressed: <delete the comment>)`

**Key props:** `icon`, `semanticLabel`, `style`, `size`, `customSize`, `disabled`, `state`, `loading`, `progress`,
`themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `style` (six) at `size` small, medium, large, and huge; normal, hovered, pressed, disabled, loading, and progress.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name the exact
action, since no text shows. Tab reaches it, Enter and Space run it, and the focus ring draws outside the button. The
target grows to the platform minimum around the drawn size, and the glyph keeps its side at any text scale. While
`loading` it reads the name, then the built-in loading label, or the percent while `progress` shows, and ignores taps
and keys. It shows no tooltip yet. The hover and press change jumps under reduced motion, and the spinner stops on a
still frame.

**Related:** `StratumInkWell` is its tap surface; `StratumFocusBorder` draws its ring.

**Catalog path:** Control / Icon button

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumAudioPlayer` (Audio player): planned
- `StratumButton` (Button): planned
- `StratumSearchButton` (SearchButton): planned
- `StratumInfoButton` (InfoButton): planned
- `StratumMoreButton` (MoreButton): planned
- `StratumChat` (Chat): planned
- `StratumCheckbox` (Checkbox): planned
- `StratumColorPicker` (Color picker): planned
- `StratumComment` (Comment): planned
- `StratumLink` (Link): planned
- `StratumMenu` (Menu): planned
- `StratumRadio` (Radio): planned
- `StratumRating` (Rating): planned
- `StratumScrollbar` (Scrollbar): planned
- `StratumSliderAndRange` (Slider and range): planned
- `StratumToggle` (Toggle): planned
- `StratumVideoPlayer` (Video player): planned
