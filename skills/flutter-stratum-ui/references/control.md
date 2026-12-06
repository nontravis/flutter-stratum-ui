# Control

## Button

**When to use and not:** Run one action named by a short text label, such as "Save", "Continue", or "Delete", where the
label states what will happen. A single recognizable glyph takes `StratumIconButton`; one main action with a menu of
alternatives beside it takes `StratumSplitButton`; an icon over a short label takes `StratumVerticalButton`.

- **`StratumButton`** — add `StratumButton(label: 'Save changes', onPressed: <save the changes>)`. It draws the Figma
  Button: a `StratumButtonStyle` (`filledBrand`, `outline`, `ghost`, `shaded`, `filled`, or `destructive`; default
  `filledBrand`, the one style type every button shares) at one of four steps held in code by `StratumButtonMetrics`:
  `small` 32 px high with a 16 px icon and 12 px type, `medium` 40 px with 20 px and 14 px, `large` 48 px with 24 px
  and 16 px, `huge` 56 px with 24 px and 18 px (the Figma HUGE). A size the four lack takes its nearest step, the
  smaller one on a tie, so `tiny` draws `small` and `extraHuge` draws `huge`. `label` is required and must not be
  empty; a debug build asserts. `leadingIcon` and `trailingIcon` (an `IconData`, a `StratumIcons` member) draw a glyph
  before and after the label, `badgeText` draws a small badge after it, and `shortcutKeys` (a list of `StratumKey`)
  draws a subtle small shortcut group after that, as a visual hint: the button binds no key to it. Padding follows the
  theme's `space` tokens, 14 px above and below at `huge`, and the corner radius the theme's `radius` tokens.
- **Width and wrapping:** in a parent that gives no tight width, such as a `Row`, the button is as wide as its content;
  in a parent with a tight width, such as a `SizedBox(width: 320)` or a stretched column, it fills that width with the
  content centered. A label that does not fit the width, or a larger text scale, wraps onto more lines and the button
  grows taller; the label is never cut with an ellipsis, so give a long label room or shorten it.
- **Look and input:** a hovered button draws its style's hover fill and the inner bevel of the theme's `shadow.hover`,
  `shadow.hover-light`, or `shadow.hover-destructive` level its Figma frame binds (none on `ghost`); the brand fill
  binds the strong hover and press tiers. Pressed, disabled, and loading buttons draw no bevel. A tap, Enter, or Space
  runs `onPressed`; a null `onPressed` leaves the button inert, with no hover look and no Tab stop. `disabled` (half
  opacity, no input), `state` (forces the hovered or pressed look for a preview), `themeMode`, `size`, and `style` are
  its other shared parameters.
- **Name:** a screen reader reads one button node named by `semanticLabel` when set, else by `label`, followed by the
  `badgeText`; the visible label, icons, badge, and keys add no node of their own. Add the object to `semanticLabel`
  when one label repeats on a screen, such as "Edit address". An empty `semanticLabel` asserts in debug builds.
- **Busy:** `loading: true` draws the busy look: the label, icons, badge, and keys hide behind a centered spinner on
  the style's busy fill, the box keeps its width and height, and a tap, Enter, or Space runs nothing while the button
  stays in the Tab order and keeps focus. `progress` (a fraction from 0 to 1) draws a bar filled to it in place of the
  spinner, only while `loading` is true; a value outside 0 to 1 draws clamped, and `double.nan` draws the spinner.
  While busy with no progress, a screen reader reads the name, then `loadingLabel`, or the built-in loading label when
  it is null; it never shows on screen, and an empty `loadingLabel` asserts in debug builds. `spinnerMetrics` (a
  `StratumSpinnerMetrics`) gives the arc's stroke and inset and `progressBarMetrics` (a `StratumProgressBarMetrics`)
  the bar's thickness.
- **Custom size:** `customWidth` sets the button box width and `customHeight` its least height (logical px, finite and
  above 0), each over `size`; the label, icons, and spinner take the largest step whose height fits `customHeight`,
  else the smallest, with its vertical padding dropped to 0 below the smallest step's height, and `customStyle.height`
  wins over it; a parent with a tight width wins over `customWidth`, and a label or text scale that needs more room
  grows the height.
- **`StratumButtonMetrics`** — `StratumButtonMetrics.of(size)` and `copyWith` set this button's own `height`,
  `iconSide`, `labelPadding`, `spinnerSide`, `labelSize`, `verticalPadding`, and `horizontalPadding` over its step's,
  as the `metrics` parameter; a null padding takes the design padding and 0 draws none.
- **`StratumButtonCustomStyle`** — `StratumButtonCustomStyle(height: 64, iconSide: 28)` sets this button's own `height`,
  `iconSide`, `padding`, `borderRadius`, `background`, `foreground` (the label and icon color), and `borderColor`, as
  the `customStyle` parameter; each field left null keeps the themed value, and a set field wins over `metrics`.

**Short example:** `StratumButton(label: 'Save changes', onPressed: <save the changes>)`

**Key props:** `label`, `semanticLabel`, `style`, `size`, `customWidth`, `customHeight`, `leadingIcon`, `trailingIcon`, `badgeText`, `shortcutKeys`,
`disabled`, `state`, `loading`, `progress`, `themeMode`, `onPressed`, `customStyle`, and `metrics`, each described
above.

**Variants:** `style` (six) at `size` small, medium, large, and huge; normal, hovered, pressed, disabled, loading, and
progress; with a leading icon, a trailing icon, badge text, and shortcut keys.

**Slots:** `leadingIcon`, `trailingIcon`, `badgeText`, and `shortcutKeys` are optional parts, none by default.

**Responsive props:** —

**Accessibility:** One button node reads the name, then the badge text, with its enabled, disabled, and focused
states. Tab reaches it, Enter and Space run it, and the focus ring draws outside the button. The target grows to the
platform minimum around the drawn size, and the label scales and wraps with the text size, growing the button taller.
While `loading` it reads the name, then the built-in loading label, or the percent while `progress` shows, and
ignores taps and keys. The hover and press change jumps under reduced motion, and the spinner stops on a still frame.
The filled brand and destructive labels fall under 4.5:1 contrast in the light themes as the design draws them; set
`customStyle.foreground` where that matters.

**Related:** `StratumInkWell` is its tap surface; `StratumFocusBorder` draws its ring; `StratumBadge`,
`StratumShortcutGroup`, `StratumSpinnerIndeterminate`, and the progress bar fill draw its parts.

**Catalog path:** Control / Buttons / Button

## Icon button

**When to use and not:** Run one action shown by a glyph alone, for a dense surface where text would crowd it, such as
edit, delete, share, or favorite in a toolbar, a table row, or a card. The main action of a screen, or a glyph that
could be misread, takes `StratumButton`.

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

**Catalog path:** Control / Buttons / Icon button

## Split button

**When to use and not:** Run one main action named by a short text label and offer its related alternatives beside it,
such as "Save" with "Save as" and "Save a copy". An action with no alternatives takes `StratumButton`; a single glyph
takes `StratumIconButton`.

- **`StratumSplitButton`** — add `StratumSplitButton(label: 'Save', menuLabel: 'More save options', onPressed: <save>,
  onMenuPressed: <open your menu>)`. It draws the Figma SplitButton: a main part and a caret part in a
  `StratumButtonStyle` (`filledBrand`, `outline`, `ghost`, `shaded`, `filled`, or `destructive`; default `filledBrand`)
  at the four steps `StratumSplitButtonMetrics` holds: `small` 32 px high, `medium` 40, `large` 48, and `huge` 56 (the
  Figma HUGE); a size the four lack takes its nearest step, the smaller one on a tie. `label` and `menuLabel` are
  required and must not be empty; a debug build asserts. `leadingIcon` and `trailingIcon` (a `StratumIcons` member)
  draw a glyph before and after the label and `badgeText` a small badge after it, all in the main part. The package
  opens no menu: `onMenuPressed` hands you the caret's activation and you show your own.
- **Two parts:** each part has its own hover and press look (the hover fill and inner bevel of the style, drawn on
  that part alone), focus ring, and Tab stop. A tap, click, Enter, or Space on the main part runs `onPressed`; the
  same on the caret, or Down Arrow while the caret has focus, runs `onMenuPressed`; Down Arrow on the main part runs
  neither. A null `onPressed` leaves the main part inert and a null `onMenuPressed` the caret: the inert part keeps its
  look, shows no hover or press, takes no Tab stop, and reads as no button, while the other part keeps working. The
  `state` parameter forces the hovered or pressed look on the main part for a preview.
- **Width and wrapping:** in a parent that gives no tight width the button is as wide as its parts; in a tight width
  the main part fills what the caret part leaves, its content centered. A label that does not fit, or a larger text
  scale, wraps onto more lines and both parts grow taller; the label is never cut with an ellipsis.
- **Name:** a screen reader reads two button nodes: the main part named by `semanticLabel` when set, else `label`,
  followed by `badgeText`, and the caret named by `menuLabel`, which should follow the main action, such as "More save
  options". An empty `semanticLabel` asserts in debug builds.
- **Busy:** `loading: true` hides both parts' content and the caret behind one spinner centered across the whole button
  on the style's busy fill; the size stays and both parts keep focus and their Tab stops but run nothing. `progress`
  (0 to 1, clamped; `double.nan` draws the spinner) draws one bar across the button in place of the spinner. A screen
  reader reads the busy node as `loadingLabel`, else the built-in loading label, or the percent while progress shows.
  `spinnerMetrics` and `progressBarMetrics` tune the mark. `disabled` draws the whole button at half opacity and takes
  no input.
- **Custom size:** `customWidth` sets the whole split button (both parts) box width and `customHeight` its least
  height (logical px, finite and above 0), each over `size`; both parts draw that height and the label, icons, and
  spinner take the largest step whose height fits `customHeight`, else the smallest, with its vertical padding dropped
  to 0 below the smallest step's height, and `customStyle.height` wins over it; a parent with a tight width wins over
  `customWidth`, and a label or text scale that needs more room grows the height.
- **`StratumSplitButtonMetrics`** — `StratumSplitButtonMetrics.of(size)` and `copyWith` set this button's own `height`,
  `iconSide`, `labelPadding`, `spinnerSide`, `labelSize`, `startPadding`, `endPadding`, `verticalPadding`,
  `caretSide`, `caretPadding`, and `dividerHeight` over its step's, as the `metrics` parameter.
- **`StratumSplitButtonCustomStyle`** — `StratumSplitButtonCustomStyle(height: 64)` sets this button's own `height`,
  `iconSide`, `padding` (the main part's), `borderRadius` (the whole button's), `background`, `foreground` (the label,
  icon, and caret color), and `borderColor`, as the `customStyle` parameter; each field left null keeps the themed
  value, and a set field wins over `metrics`.

**Short example:** `StratumSplitButton(label: 'Save', menuLabel: 'More save options', onPressed: <save>,
onMenuPressed: <open your menu>)`

**Key props:** `label`, `menuLabel`, `semanticLabel`, `style`, `size`, `customWidth`, `customHeight`, `leadingIcon`, `trailingIcon`, `badgeText`,
`disabled`, `state`, `loading`, `progress`, `themeMode`, `onPressed`, `onMenuPressed`, `customStyle`, and `metrics`,
each described above.

**Variants:** `style` (six) at `size` small, medium, large, and huge; normal, hovered, pressed, disabled, loading, and
progress; with a leading icon, a trailing icon, and badge text.

**Slots:** `leadingIcon`, `trailingIcon`, and `badgeText` are optional parts, none by default.

**Responsive props:** —

**Accessibility:** Two button nodes read the main name with the badge text, and the caret by `menuLabel`, each with its
enabled, disabled, and focused states. Tab reaches the main part, then the caret; Enter and Space run the focused
part, and Down Arrow on the caret runs `onMenuPressed`. Each target grows to the platform minimum around its drawn
size, and the label scales and wraps with the text size. While `loading` both parts keep focus but run nothing, and a
busy node reads the loading label, or the percent while `progress` shows. The hover and press change jumps under
reduced motion, and the spinner stops on a still frame. The filled brand and destructive labels fall under 4.5:1
contrast in the light themes as the design draws them; set `customStyle.foreground` where that matters.

**Related:** `StratumInkWell` is each part's tap surface; `StratumFocusBorder` draws its ring; `StratumCaret`,
`StratumBadge`, `StratumSpinnerIndeterminate`, and the progress bar fill draw its parts.

**Catalog path:** Control / Buttons / Split button

## Vertical button

**When to use and not:** Run one action named by one or two short words under an icon that shows what it is about, as in
a tab bar, an action grid, or a toolbar of equal choices. A text label alone takes `StratumButton`; a single glyph with
no text takes `StratumIconButton`; one main action with alternatives beside it takes `StratumSplitButton`.

- **`StratumVerticalButton`** — add `StratumVerticalButton(icon: StratumIcons.users, label: 'Members', onPressed: <open
  the members>)`. It draws the Figma VerticalButton: an `icon` (a `StratumIcons` member) above a `label` in a
  `StratumButtonStyle` (`filledBrand`, `outline`, `ghost`, `shaded`, `filled`, or `destructive`; default `filledBrand`)
  at three steps held in code by `StratumVerticalButtonMetrics`: `small` 48 px high with a 16 px icon and 12 px type,
  `medium` 56 px with 20 px and 14 px, and `large` 68 px with 24 px and 14 px. A larger size (`huge`, `extraHuge`) takes
  `large` and a smaller one (`tiny`, `extraTiny`) takes `small`. `icon` and `label` are required, and an empty `label`
  asserts in a debug build. Padding follows the theme's `space` tokens and the corner radius the theme's `radius`
  tokens.
- **Width and wrapping:** in a parent that gives no tight width, such as a `Row`, the button is as wide as its content;
  in a parent with a tight width, such as a `SizedBox(width: 320)` or an `Expanded` child, it fills that width with the
  icon and label centered. A label that does not fit the width, or a larger text scale, wraps onto more lines and the
  button grows taller; the label is never cut with an ellipsis, so give a long label room or shorten it.
- **Look and input:** a hovered button draws its style's hover fill and the inner bevel of the theme's `shadow.hover`,
  `shadow.hover-light`, or `shadow.hover-destructive` level its Figma frame binds (none on `ghost`). Pressed, disabled,
  and loading buttons draw no bevel. A tap, Enter, or Space runs `onPressed`; a null `onPressed` leaves the button
  inert, with no hover look and no Tab stop. `disabled` (half opacity, no input), `state` (forces the hovered or
  pressed look for a preview), `themeMode`, `size`, and `style` are its other shared parameters.
- **Name:** a screen reader reads one button node named by `semanticLabel` when set, else by `label`; the icon adds no
  node of its own. Add the object to `semanticLabel` when one label repeats on a screen. An empty `semanticLabel`
  asserts in debug builds.
- **Busy:** `loading: true` keeps the size and the label and puts the spinner in the icon's place on the style's busy
  fill; a tap, Enter, or Space runs nothing while the button stays in the Tab order and keeps focus. `progress` (a
  fraction from 0 to 1) draws a bar as wide as the label in place of the spinner, only while `loading` is true; a value
  outside 0 to 1 draws clamped, and `double.nan` draws the spinner. While busy with no progress, a screen reader reads
  the name, then `loadingLabel`, or the built-in loading label when it is null; it never shows on screen, and an empty
  `loadingLabel` asserts in debug builds. `spinnerMetrics` (a `StratumSpinnerMetrics`) gives the arc's stroke and inset,
  its box staying the icon's side; `progressBarMetrics` (a `StratumProgressBarMetrics`) gives the bar's thickness.
- **Custom size:** `customWidth` sets the button box width and `customHeight` its least height (logical px, finite and
  above 0), each over `size`; the label, icons, and spinner take the largest step whose height fits `customHeight`,
  else the smallest, with its vertical padding dropped to 0 below the smallest step's height, and `customStyle.height`
  wins over it; a parent with a tight width wins over `customWidth`, and a label or text scale that needs more room
  grows the height.
- **`StratumVerticalButtonMetrics`** — `StratumVerticalButtonMetrics.of(size)` and `copyWith` set this button's own
  `height`, `iconSide`, `gap` (the space between the icon's box and the label, negative pulls the label up), `labelSize`,
  `topPadding`, `bottomPadding`, and `horizontalPadding` over its step's, as the `metrics` parameter.
- **`StratumVerticalButtonCustomStyle`** — `StratumVerticalButtonCustomStyle(height: 80)` sets this button's own
  `height`, `iconSide`, `padding`, `borderRadius`, `background`, `foreground` (the label and icon color), and
  `borderColor`, as the `customStyle` parameter; each field left null keeps the themed value, and a set field wins over
  `metrics`.

**Short example:** `StratumVerticalButton(icon: StratumIcons.users, label: 'Members', onPressed: <open the members>)`

**Key props:** `icon`, `label`, `semanticLabel`, `style`, `size`, `customWidth`, `customHeight`, `disabled`, `state`, `loading`, `progress`,
`themeMode`, `onPressed`, `customStyle`, and `metrics`, each described above.

**Variants:** `style` (six) at `size` small, medium, and large; normal, hovered, pressed, disabled, loading, and
progress.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads the name with its enabled, disabled, and focused states. Tab reaches it, Enter
and Space run it, and the focus ring draws outside the button. The target grows to the platform minimum around the drawn
size, and the label scales and wraps with the text size. While `loading` it keeps focus but runs nothing, and a busy
node reads the loading label, or the percent while `progress` shows. The hover and press change jumps under reduced
motion, and the spinner stops on a still frame. The filled brand and destructive labels fall under 4.5:1 contrast in the
light themes as the design draws them, and so does the busy label of every style; set `customStyle.foreground` where
that matters.

**Related:** `StratumInkWell` is its tap surface; `StratumFocusBorder` draws its ring; `StratumSpinnerIndeterminate` and
the progress bar fill draw its busy mark.

**Catalog path:** Control / Buttons / Vertical button

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumAudioPlayer` (Audio player): planned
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
