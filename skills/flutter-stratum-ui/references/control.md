# Control

## Emoji rating

**When to use and not:** Ask how an experience felt at the end of a flow, such as after a purchase, a support chat, or
onboarding, or show the feeling a user picked earlier. A calculated score such as "4.1 out of 5" takes
`StratumRating`; a number beside the faces is never added, since the faces carry the meaning.

- **`StratumEmojiRating`** — add `StratumEmojiRating(score: 4)` to show a feeling, or `StratumEmojiRating(semanticLabel:
  'How was the support chat?', onChanged: <save the feeling>)` to collect one. It draws the Figma EmojiRating: five
  faces from angry to grinning (`StratumRatingEmotion`: `angry`, `frowning`, `neutral`, `smiling`, `grinning`), with
  the face at `score` (1 to 5) marked as picked and none at 0, the default; the row has no label and no style. The
  row hugs its content, and each face is a square of the `size` step (`WidgetSize.small` 16 px, `medium` 24 px, or
  `large` 40 px, a size between them taking its nearest step) or of `customSize`, with the gap Figma draws between
  faces, which follows the theme's `space.xs2` token. A change of a face's colors crossfades over the theme's `fast`
  level, and jumps under reduced motion. With no `onChanged` the row only shows: no hover or press look, no tap, no
  Tab stop. With one, and faces of 24 px or more, it collects: a tap, Space, or an arrow key picks a face and calls
  `onChanged` with its position, 1 to 5; picking the picked face again calls nothing. A face under 24 px is display
  only, so the `small` step never collects. `semanticLabel` is required and not empty while the row collects, and a
  debug build asserts without it; a `score` outside 0 to 5, and `onChanged` on a face under 24 px, assert too, and a
  release build clamps the score and shows the row only. `itemLabels` (exactly five names, angry first) replaces the
  built-in feelings a screen reader reads; `disabled`, `themeMode`, `customStyle` (a `StratumEmojiRatingCustomStyle`
  that sets `selectedFill`, `unselectedFill`, `selectedStroke`, `unselectedStroke`, `selectedParts`, or
  `unselectedParts`, each null field keeping the theme's color), and `metrics` (a `StratumRatingMetrics`, from
  `StratumRatingMetrics.resolve(size, side)` and `copyWith`, its `symbolGap` the gap between faces) are its other
  parameters.

**Short example:** `StratumEmojiRating(semanticLabel: 'How was the support chat?', onChanged: <save the feeling>)`

**Key props:** `score`, `semanticLabel`, `itemLabels`, `size`, `customSize`, `disabled`, `onChanged`, `customStyle`, and
`metrics`, each described above.

**Variants:** `size` small, medium, and large; score 0 to 5; display and collecting; normal, hovered, pressed,
focused, and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** While it only shows, one node reads the picked feeling ("Not rated" at score 0, in English or
Thai), or `semanticLabel` in its place. While it collects, a radio group named by `semanticLabel` holds five radios
named "Very dissatisfied" to "Very satisfied" (or by `itemLabels`), the picked one checked and none at score 0. Tab
enters on the picked face, else the first, as one stop; the Left and Right arrows follow the screen, also under
right-to-left text, move to the next face and pick it, wrapping at the ends; Space picks the focused face; Home and
End only move focus. The focus ring shows after a key, never a pointer press. The faces differ in shape, so the pick
never rests on color alone. Each tap box is the drawn face, a declared exception to the platform tap-target size, and
the gap between faces takes no tap. The face size keeps at any text scale, and the crossfade jumps under reduced
motion.

**Related:** `StratumRating` shows a calculated score with its number, and a collecting one takes a horizontal drag across its symbols beside the tap, while `StratumEmojiRating` takes no drag; `StratumRatingEmotion` names the five faces.

**Catalog path:** Control / Emoji rating

## Icon button

**When to use and not:** Run one action shown by a glyph alone, for a dense surface where text would crowd it, such as
edit, delete, share, or favorite in a toolbar, a table row, or a card. The main action of a screen, or a glyph that
could be misread, takes the planned Button.

- **`StratumIconButton`** — add `StratumIconButton(icon: StratumIcons.trash, semanticLabel: 'Delete comment',
  onPressed: <delete the comment>)`. It draws the Figma IconButton: a `StratumIconButtonStyle` (`filledBrand`, `outline`,
  `ghost`, `shaded`, `filled`, or `destructive`; default `filledBrand`) at one of four steps held in code by
  `StratumIconButtonMetrics`: `small` 32 px with a 16 px glyph, `medium` 40 px with 20 px, `large` 48 px with
  24 px, `extraHuge` 56 px with 28 px (the Figma HUGE). A size the four lack takes its nearest step, the smaller
  one on a tie, so `tiny` draws `small` and `huge` draws `large`. A tap, Enter, or Space runs `onPressed`; a null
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
  theme's `radius` and `space` tokens, while the `extraHuge` step's padding is 14 px; a null `padding` takes that design padding and 0 draws none; `metrics` (a `StratumIconButtonMetrics`, from `StratumIconButtonMetrics.of(size)` and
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

**Variants:** `style` (six) at `size` small, medium, large, and extraHuge; normal, hovered, pressed, disabled, loading, and progress.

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

## Link

**When to use and not:** Point from running text to a related page or an outside resource, such as "terms &
conditions" in a consent line, as a standalone link. The main call to action, or a tap that submits, saves, or deletes,
takes a button; a move between top-level sections takes the navigation.

- **`StratumLinkText`** — add `StratumLinkText(text: 'Terms and conditions', onPressed: <open the terms page>)`. It
  draws the Figma LinkText: the words in the theme's link color with an underline at 20% opacity that rises to 60% on
  hover and full on press, and, when `isExternal` is true, the outside-link icon after them. A tap, a click, or Enter
  runs `onPressed` once; the package never opens an address, so the app does. A null `onPressed` disables the link.
  The mouse shows the hand cursor over an enabled link on every platform, desktop apps included, and never over a
  disabled one: the arrow when `onPressed` is null, the forbidden cursor when `disabled` or a disabled ancestor turns
  off a link that has `onPressed`. A link inside `LinkifiedText` does the same.
  `text` is required; an empty `text` or an empty `externalLabel` asserts in debug builds. `isExternal` (default
  `false`) shows the icon and makes a screen reader read the text, then the built-in "opens in a new tab" (Thai
  "เปิดในแท็บใหม่"), or `externalLabel` when it is not null. `underlined` (default `true`) false draws no underline in
  any state. `size` takes `WidgetSize.medium` (14 px text, 16 px icon) or `WidgetSize.small` (12 px text, 12 px icon);
  any other explicit size asserts, and a theme default size the link lacks takes its nearest step. `customHeight` (logical
  px, finite and above 0) picks the larger of the two sizes whose line of words fits it, the small one when none does;
  `customWidth` (the same range) sets the width the words wrap inside, never narrower than the icon and its gap on an
  external link; the tap area still grows to the platform minimum around it, so the box is never smaller than that. `disabled`, `state`
  (forces the hovered or pressed look for a preview), `themeMode`, `metrics`, and `customStyle` are its other
  parameters. The gap between the words and the icon follows the theme's `space.5xs` token. A link with its own `disabled` or a null
  `onPressed` draws its normal look in grayscale, faded to the theme's disabled opacity, through a `StratumDisabled`
  it builds around itself; under a fading disabled ancestor it adds no second fade and stays gray, and under an ancestor
  that does not fade (`dims: false` or `opacity: 1`) an enabled link draws its normal look and still refuses a press.
  To draw a disabled link without the gray, disable it through a wrapping `StratumDisabled(grayscale: false)` instead of
  its own `disabled`. `metrics` (a
  `StratumLinkTextMetrics`, from `StratumLinkTextMetrics.of(size)` and `copyWith`) sets this link's own `textSize` and
  `iconSize`. Space does not run the link: it passes to the page, which scrolls a page where the platform's shortcuts
  bind Space to scrolling (the web default), and does nothing where they bind it only to activation.
- **`LinkifiedText`** — add `LinkifiedText(text: 'Read the [terms](https://example.com/terms).', onLinkPressed:
  (uri) { <check uri.scheme against an allowlist, then open it> })` for running text that holds links. Each
  `[text](address)`, bare `http://` or `https://` address, `www.` address (read as `http://www.…`), and email address
  (read as `mailto:`) becomes an inline link; `[](address)` is labelled by its address, and every other character
  (`*`, `_`, backticks, an unclosed `[text](`, a `[text]()` with no address) shows as written. `text` and `onLinkPressed` are required, and an empty
  `text` or `externalLabel` asserts in debug builds. A tap, a click, or Enter on a link calls `onLinkPressed` once with
  its parsed `Uri`; the package never opens an address. The `Uri` comes from the text as written, with any scheme, and a
  link's label is author-controlled and may differ from its address, so the handler must allowlist the scheme (for
  example `http`, `https`, and `mailto`) before it launches anything. `isExternal` (a `bool Function(Uri)`) replaces
  the default rule, which counts `http` and `https` as external (the outside icon and the built-in or `externalLabel`
  reading); `style` is the surrounding `TextStyle`, which each link takes except for its color and underline, and
  `disabled` and `themeMode` are its other parameters. Each link is its own Tab stop and link node, in reading order, and
  is exempt from the 24 px target size as an inline link. A disabled `LinkifiedText` draws only its links in
  grayscale, faded to the theme's disabled opacity, each through a `StratumDisabled` it builds around the link; the
  running text keeps its color and full opacity, and no link takes a Tab stop. Under a fading disabled ancestor the
  links add no second fade, and under a disabled ancestor that does not fade they keep their normal look while still
  refusing input. A link that does not fit the rest of a line moves whole to the next one; a link wider than a line
  wraps inside its own box, and its icon stays with the last word, never alone on a line, with the underline running
  under the icon too. Under right to left text the icon mirrors.
- **`StratumLinkTextStyle`** — `StratumLinkTextStyle(color: brand)` sets this link's own `color` (text, underline, and
  icon); a field left null keeps the themed value, and the same type registered under `StratumLinkText` in
  `componentPartDefaults` recolors every link.

**Short example:** `StratumLinkText(text: 'Terms and conditions', onPressed: <open the terms page>)`

**Key props:** `text`, `onPressed`, `isExternal`, `externalLabel`, `underlined`, `size`, `customWidth`, `customHeight`, `disabled`,
`state`, `customStyle`, each described above; for `LinkifiedText`: `text`, `onLinkPressed`, `isExternal`, `externalLabel`,
`style`, `disabled`.

**Variants:** `size` medium and small; normal, hovered, pressed, and disabled; with and without the icon; underlined or
plain.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads as a link labelled by `text`, with the external label after it on an external link.
Tab reaches it in reading order and Enter runs it; a disabled link, or one with a null `onPressed`, is no Tab stop and
reads disabled. The underline and the icon keep the link recognizable without color. The target grows to the platform
minimum around the drawn row. The color and underline change takes the theme's `fast` duration, and keeps it under reduced
motion, since it moves nothing.

**Related:** `StratumInkWell` is its tap surface; `StratumFocusBorder` draws its ring.

**Catalog path:** Control / Link / Link text and Linkified text

## Rating

**When to use and not:** Show a calculated score such as a product's review average with its number, or collect a score
from 1 to 5 in a review form. A feeling asked in a survey takes `StratumEmojiRating`; the 16 px small symbols are display
only and never collect.

- **`StratumRating`** — add `StratumRating(score: 4, label: '4.1')` to show a score, or `StratumRating(semanticLabel:
  'Rate this recipe', onChanged: <save the score>)` to collect one. It draws the Figma Rating: five symbols of
  `style` (`StratumRatingStyle`: `star`, the default, `heart`, or `dot`), the first `score` (0 to 5, default 0, none
  filled) filled in the style's color, and `label`, the exact value in number text after them; a null `label` draws no
  number. The row hugs its content, and each symbol is a box of the `size` step height (`WidgetSize.small` 16 px, `medium`
  24 px, or `large` 40 px, a size between them taking its nearest step) or of `customSize`, which sets the height
  while the gap and the number text follow the largest step whose height fits it. A star and a heart are square; a dot
  is three quarters as wide as it is high, such as 30 by 40 px at `large`. A long `label` wraps inside the width the
  symbols leave. A change of a symbol's fill or stroke crossfades over the theme's `fast` level, and jumps under
  reduced motion and while a drag moves the fill. With no `onChanged` the row only shows: no hover or press look, no
  tap, no Tab stop, and the arrow cursor. With one, and symbol boxes 24 px or more high, it collects as one slider: a
  tap on a symbol, an arrow key, or a screen reader's increase or decrease calls `onChanged` with the new score, 1 to
  5; selecting the selected symbol again calls nothing. A horizontal drag across the symbols fills up to the one under
  the pointer, 1 before the first and 5 past the last, and calls `onChanged` once on lift; a cancelled drag restores
  the score.
  `semanticLabel` is required and not empty while the row collects, and a debug build asserts without it; a `score`
  outside 0 to 5, and `onChanged` on a symbol box under 24 px high, such as at `small`, assert too, and a release
  build clamps the score and shows the row only. `itemLabels` (exactly five names, in order) replaces the built-in
  names a screen reader reads; `disabled`, `themeMode`, `customStyle` (a `StratumRatingCustomStyle` that sets
  `selectedFill`, `unselectedFill`, `selectedStroke`, `unselectedStroke`, or `labelColor`, each null field keeping the
  theme's color), and `metrics` (a `StratumRatingMetrics`, from `StratumRatingMetrics.resolve(size, side)` and
  `copyWith`, its `symbolGap`, `labelGap`, and `labelStyle`, and its `side` unless a `customSize` is given, which
  wins) are its other parameters.

**Short example:** `StratumRating(semanticLabel: 'Rate this recipe', onChanged: <save the score>)`

**Key props:** `score`, `label`, `semanticLabel`, `itemLabels`, `style`, `size`, `customSize`, `disabled`,
`onChanged`, `customStyle`, and `metrics`, each described above.

**Variants:** `style` (three) at `size` small, medium, and large; score 0 to 5; with and without `label`; display and
collecting; normal, hovered, pressed, focused, and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** While it only shows, one node reads "Rated `label` out of 5" (the score when `label` is null, in
English or Thai), or `semanticLabel` in its place. While it collects, one slider named by `semanticLabel` reads the
score's name as its value, "1 star" to "5 stars", "1 heart" to "5 hearts", or "1 of 5" to "5 of 5" (or from
`itemLabels`), empty at score 0, and its increase and decrease actions raise and lower the score by one. Tab holds one
stop for the row; Right and Up raise the score by one and Left and Down lower it, from 1 to 5 with no wrap, with Left
and Right swapped under right-to-left text; Space selects nothing. The focus border shows on the selected symbol's box,
else the first, after a key, never a pointer press. The number beside the symbols keeps the score off the fill color
alone. The tap area is the five symbol boxes edge to edge, never the number, a declared exception to the platform
tap-target size. The symbol size keeps at any text scale, and only the label grows.

**Related:** `StratumEmojiRating` collects a feeling as faces; `StratumRatingStyle` names the three symbols.

**Catalog path:** Control / Rating

## Scrollbar

**When to use and not:** Show the scroll position of a panel of fixed size whose content overflows, such as a sidebar, a
modal body, a code block, or a log viewer, with a handle the user finds at once. A page that scrolls as a whole, or a
list that draws its own handle, takes none; a value the user sets on a range takes the planned Slider and range.

- **`StratumScrollbar`** — wrap a scroll view: `StratumScrollbar(controller: feedController, child:
  ListView.builder(controller: feedController, ...))`. `child` (the scroll view) is required; pass the scroll view's own
  `controller` to both, or leave it null to read the nearest `PrimaryScrollController`; the bar draws only while that
  controller's single position belongs to this scroll view (a desktop scroll view reads it only with `primary: true`), else it draws
  nothing and raises no error, under a route or without one. The scroll view's axis
  picks the bar's axis, and a vertical bar sits on the end side, the left, in a right-to-left app; a shortened
  horizontal bar sits at the start side, with each Windows arrow at its end of the track. `look` (a `StratumScrollbarLook`:
  `custom`, `macOs`, or `windows`; default `custom`) picks the Figma `os` variant; the running platform never picks it.
  The thumb stays visible while the content overflows, with no fade, and nothing draws while the content fits. The
  thumb darkens and thickens under the pointer and darkens further while dragged, on the theme's `fast` level with
  `Curves.easeInOutSine`, and jumps under reduced motion. Pressing the track scrolls one viewport toward the press. The
  `windows` look adds an arrow button at each end: one press scrolls one step toward the arrow, holding repeats it, and
  the arrows keep their physical direction in a right-to-left app. `customWidth` (logical px, finite and above 0) sets
  the bar's thickness, which the thumb follows; `customHeight` sets the bar's length along the scroll axis, shorter than
  the viewport; `customStyle` sets this bar's own look. The bar hides the scroll view's built-in scrollbar. It takes no
  focus and adds no screen reader node.
- **`StratumScrollbarLook`** — `custom` is the Stratum bar: an 8 px bar with a 4 px thumb colored by the theme's
  `misc.scrollbar` token; `macOs` is a 15 px bar with an 11 px pill thumb and a hairline edge; `windows` is a 16 px bar
  with a filled track, a square thumb, and arrow buttons.
- **`StratumScrollbarMetrics`** — `StratumScrollbarMetrics.of(StratumScrollbarLook.macOs)` gives the sizes and colors a
  look draws: `barThickness`, `crossPadding`, `mainPadding`, `thumbThickness`, `hoverThumbThickness`, `thumbRadius`,
  and, for the Windows arrows, `buttonLength`, `arrowStep`, `arrowRepeatDelay`, and `arrowRepeatInterval`.
- **`StratumScrollbarStyle`** — `StratumScrollbarStyle(thumbColor: color, trackColor: color, thumbRadius: 0)` sets this
  bar's own thumb color, track fill, and thumb radius; each field left null keeps the look's value.

**Short example:** `StratumScrollbar(controller: feedController, child: ListView.builder(controller: feedController,
itemCount: 40, itemBuilder: <build one row>))`

**Key props:** `child`, `controller`, `look`, `customWidth`, `customHeight`, and `customStyle`, each described above.

**Variants:** `look` (three) on a vertical and a horizontal scroll view; a scroll view that fits draws nothing.

**Slots:** —

**Responsive props:** —

**Accessibility:** The bar takes no focus and adds no screen reader node; the scroll view reports its own position, and
the arrow keys, Page Up, Page Down, Home, and End scroll the focused scroll view. Pressing the track scrolls one
viewport and a Windows arrow button scrolls one step and repeats while held, so dragging is never required. The 4 px
custom thumb is under the 24 px target size and its color at rest is under 3:1 contrast on white, so the keys and the
track press are the equivalent paths and the thumb darkens under the pointer. The thumb never fades, so reduced motion
changes only the instant hover and drag change.

**Related:** `StratumScrollbar` reads the theme's `misc.scrollbar` color; the scroll views of `layout.md` take their own
scrollbar.

**Catalog path:** Control / Scrollbar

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
- `StratumMenu` (Menu): planned
- `StratumRadio` (Radio): planned
- `StratumSliderAndRange` (Slider and range): planned
- `StratumToggle` (Toggle): planned
- `StratumVideoPlayer` (Video player): planned
