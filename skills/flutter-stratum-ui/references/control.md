# Control

## App store button

**When to use and not:** Send people to the app's listing in a store, where the button draws the store's download
badge, such as Google Play or the App Store. A link that is not a store listing takes `StratumLinkText`, and any other
action takes `StratumButton`.

- **`StratumAppStoreButton`** — add `StratumAppStoreButton(store: StratumAppStore.googlePlay, onPressed: <open the
  listing>)`. It draws the Figma AppStoreButton: the badge of one `StratumAppStore` (`googlePlay`, `appStore`,
  `macAppStore`, `galaxyStore`, or `appGallery`; required, with no default) in one of two `StratumAppStoreBadgeStyle`s,
  `brand` (the default; the store's own colors) or `outline` (the theme's input fill with a border, the artwork in the
  theme's icon color). It has two steps held in code by `StratumAppStoreButtonMetrics`: `medium` 40 px high and `large`
  44 px. A size the two lack takes the step its name sits under: `extraTiny` through `medium` draw `medium`, and
  `large` through `extraHuge` draw `large`. The width follows the artwork's aspect at the drawn height, so a badge
  never stretches: `customHeight` (logical px) scales it with the aspect kept, and `metrics` (a
  `StratumAppStoreButtonMetrics` with a `height`) replaces the step's height, a `customHeight` winning over it. `size`
  is a `WidgetSize`, default the theme's. The artwork never changes on hover or press; keyboard focus draws the focus
  ring outside the badge, and the pointer shows the hand cursor. A tap, Enter, or Space runs `onPressed`, and the
  button opens no link itself: open the listing in your callback. A null `onPressed`, or `disabled`, draws the badge at
  half opacity (gray under a theme with `disabledGrayscale`), runs nothing, shows the arrow cursor, and reads as
  disabled. `themeMode` is its other parameter. It takes no `loading`, `state`, or `progress`: the set draws none.
- **Labels:** a screen reader reads one link node, not a button, named by the words the badge draws: "Get it on Google
  Play", "Download on the App Store", "Download on the Mac App Store", "Available on Galaxy Store", or "Explore it on
  AppGallery". The words stay English in every app language, since the badges draw English. `semanticLabel` replaces
  the name; an empty one asserts in debug builds.

**Short example:**
`StratumAppStoreButton(store: StratumAppStore.googlePlay, onPressed: <open the listing>)`

**Key props:** `store`, `semanticLabel`, `style`, `size`, `customHeight`, `disabled`, `themeMode`, `onPressed`, and
`metrics`, each described above.

**Variants:** the five stores in `style` (two) at `size` medium and large, in the light and the dark theme; disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One link node reads `semanticLabel` when set, else the badge's words, with its enabled, disabled,
and focused states; the artwork adds no node, so the name is read once. Tab reaches it, Enter and Space run it, and the
focus ring draws outside the badge. The target grows to the platform minimum around the drawn badge, also under a small
`customHeight`. The badge keeps its rect under a larger text scale and under right-to-left text, and its artwork is
never mirrored. A store is told apart by its artwork and words, never by color alone. Nothing animates, so reduced
motion changes nothing.

**Related:** `StratumSocialButton` and `StratumConnectWalletButton` draw the other brand buttons; `StratumInkWell` is its
tap surface; `StratumFocusBorder` draws its ring; `StratumLinkText` is the plain text link.

**Catalog path:** Control / Buttons / App store button

## Back button

**When to use and not:** Move the user one step back in a flow or screen stack, as an arrow alone or as an arrow beside
the previous page's title. A button that steps both ways takes `StratumBackForwardButton`, and a press that closes or
dismisses an overlay takes `StratumCloseButton` or `StratumModalCloseButton`.

- **`StratumBackButton`** — add
  `StratumBackButton(semanticLabel: 'Back to cart', previousTitle: 'Cart', onPressed: <go back>)`.
  It draws the Figma BackButton in one of three `StratumButtonStyle`s, `ghost` (the default), `outline`, or `shaded`;
  any other style asserts in debug builds. On a watch or a mobile window it draws the back arrow alone in a 40 px box
  (the `medium` step of `StratumIconButtonMetrics`); on a tablet, a desktop, or a big desktop window, with a
  `previousTitle`, it draws the arrow and that title in a `StratumButton`. With no `previousTitle` it draws the arrow
  alone at every window size; an empty one asserts in debug builds. The window size comes from the nearest
  `WindowSizeScope`, and a window resized across the breakpoint swaps the layout and keeps the focus. The arrow keeps
  the primary icon color at rest, hovered, and pressed in both layouts, and mirrors under right-to-left text; hover and
  press change only the box, and the title keeps the button's own label color. A boxed style draws an 8 px space on the trailing side, `ghost` draws none, and it mirrors
  under right-to-left text. A tap, Enter, or Space runs `onPressed`; a null `onPressed` leaves the button inert.
  `semanticLabel` is required, names the one button node in both layouts, and an empty one asserts in debug builds. It
  takes no `size`; `customSize` (logical px, finite and above 0) sets the side of the arrow-alone box and the height of
  the other layout, whose width hugs the title and whose long title wraps at a larger text size and grows it taller.
  `disabled` (half opacity, no input), `state` (forces the hovered or pressed look for a preview), `themeMode`,
  `customStyle` and `metrics` (a `StratumIconButtonCustomStyle` and `StratumIconButtonMetrics` of the arrow-alone
  layout; its `foreground` replaces the arrow color), and `titleCustomStyle` and `titleMetrics` (a
  `StratumButtonCustomStyle` and `StratumButtonMetrics` of the other layout; its `foreground` replaces the arrow and the
  title color) are its other parameters.

**Short example:**
`StratumBackButton(semanticLabel: 'Back to cart', previousTitle: 'Cart', onPressed: <go back>)`

**Key props:** `semanticLabel`, `previousTitle`, `style`, `customSize`, `disabled`, `state`, `themeMode`, `onPressed`,
`customStyle`, and `titleCustomStyle`, each described above.

**Variants:** `style` (three) in the arrow-alone and the arrow-and-title layouts.

**Slots:** —

**Responsive props:** The layout follows the window size from `WindowSizeScope`: the arrow alone on `watch` and
`mobile`, the arrow and title from `tablet` up when `previousTitle` is set.

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states in both layouts:
name the destination, such as "Back to cart". Tab reaches it, Enter and Space run it, and the focus ring draws outside
the button. A long title wraps at a larger text size and never ends in an ellipsis; the arrow keeps its side. The target
grows to the platform minimum around the drawn size. It shows no tooltip yet. The hover and press change jumps under
reduced motion.

**Related:** `StratumIconButton` shares its arrow-alone box and looks; `StratumButton` draws its arrow-and-title layout;
`StratumCloseButton` exits a surface.

**Catalog path:** Control / Buttons / Back button

## Back forward button

**When to use and not:** Step through ordered content one item at a time, backward and forward, as in a carousel, a
paged view, or a calendar. A return to the previous step of a flow takes `StratumBackButton`.

- **`StratumBackForwardButton`** — add `StratumBackForwardButton(previousSemanticLabel: 'Previous month',
  nextSemanticLabel: 'Next month', onPreviousPressed: <show the previous month>, onNextPressed: <show the next month>)`.
  It draws the Figma BackForwardButton: a previous part with a left caret and a next part with a right caret, joined as
  one pair of two 40 px boxes (the `medium` step of `StratumIconButtonMetrics`), 80 px wide, in one of three
  `StratumButtonStyle`s, `ghost` (the default), `outline`, or `shaded`; any other style asserts in debug builds. The
  previous part rounds its start corners and the next part its end corners, and the `outline` style shows the two 1 px
  borders meeting as a divider. Under right-to-left text the previous part sits on the right and both carets mirror.
  Each glyph is pale at rest and darker while hovered or pressed, over the style's hover or press fill and the same
  inner bevel as `StratumIconButton`. A boxed style draws an 8 px space on the end side; `ghost` draws none. Each part
  has its own tap surface, focus ring, and Tab stop, previous first. A tap, Enter, or Space runs that part's
  `onPreviousPressed` or `onNextPressed`; a null one, as at the first or last item, draws that part at half opacity in
  its place and size, skips it on Tab, and reads as a disabled button. Both labels are required, and an empty one
  asserts in debug builds. It takes no `size`; `customSize` (logical px, finite and above 0) sets each part's side,
  `disabled` (half opacity on both parts, no input), `state` (forces the hovered or pressed look on both parts for a
  preview), `themeMode`, `customStyle` (a `StratumIconButtonCustomStyle`, applied to each part), and `metrics` (a
  `StratumIconButtonMetrics`) are its other parameters.

**Short example:** `StratumBackForwardButton(previousSemanticLabel: 'Previous month', nextSemanticLabel: 'Next month',
onPreviousPressed: <show the previous month>, onNextPressed: <show the next month>)`

**Key props:** `previousSemanticLabel`, `nextSemanticLabel`, `onPreviousPressed`, `onNextPressed`, `style`,
`customSize`, `disabled`, `state`, `themeMode`, and `customStyle`, each described above.

**Variants:** `style` (three) in the normal, hovered, and pressed states, and with each end blocked.

**Slots:** —

**Responsive props:** —

**Accessibility:** Two button nodes read their own label with enabled, disabled, and focused states: name where each
goes, such as "Previous month", since no text shows. Tab reaches previous then next, Enter and Space run the focused
part, and the focus ring draws outside it; a blocked part stays announced as unavailable and takes no Tab stop. Each
part's target grows to the platform minimum away from the other part, so a tap in a drawn box always runs that part.
The glyphs keep their side at any text scale. It shows no tooltip yet. The hover and press change jumps under reduced
motion.

**Related:** `StratumBackButton` returns one step; `StratumIconButton` shares each part's box and looks.

**Catalog path:** Control / Buttons / Back forward button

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

## Close button

**When to use and not:** Dismiss a floating surface, such as a bottom sheet, a toast, or a full-screen overlay, when the
user chooses to exit; closing saves or confirms nothing. A side drawer takes `StratumCloseDrawerButton`; the press that
removes an item and its data is a delete, not a close.

- **`StratumCloseButton`** — add `StratumCloseButton(semanticLabel: 'Close filters', onPressed: <close the filters>)`. It
  draws the Figma CloseButton: the X glyph in a 40 px box (the `medium` step of `StratumIconButtonMetrics`) in one of
  four `StratumButtonStyle`s, `ghost` (the default), `outline`, `shaded`, or `destructive`; any other style asserts in
  debug builds. The glyph is pale at rest and darker while hovered or pressed, over the style's hover or press fill, and a
  hovered button draws the same inner bevel as `StratumIconButton`; `destructive` keeps its negative glyph in every
  state. A boxed style draws an 8 px space on the leading side (`showLeadingSpace`, default true) and on the trailing
  side when `showTrailingSpace` is true; `ghost` draws none, and both mirror under right-to-left text. A tap, Enter, or
  Space runs `onPressed`; a null `onPressed` leaves the button inert, and the surface it sits in owns Escape.
  `semanticLabel` is required, and an empty one asserts in debug builds. It takes no `size`; `customSize` (logical px,
  finite and above 0) sets the box side, `disabled` (half opacity, no input), `state` (forces the hovered or pressed
  look for a preview), `themeMode`, `customStyle` (a `StratumIconButtonCustomStyle`; its `foreground` replaces the
  glyph color), and `metrics` (a `StratumIconButtonMetrics`) are its other parameters.

**Short example:** `StratumCloseButton(semanticLabel: 'Close filters', onPressed: <close the filters>)`

**Key props:** `semanticLabel`, `style`, `showLeadingSpace`, `showTrailingSpace`, `customSize`, `disabled`, `state`,
`themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `style` (four) in the normal, hovered, and pressed states.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name what it
closes, such as "Close filters", since no text shows. Tab reaches it, Enter and Space run it, and the focus ring draws
outside the button; it binds no Escape. The target grows to the platform minimum around the drawn size, and the glyph
keeps its side at any text scale. It shows no tooltip yet. The hover and press change jumps under reduced motion.

**Related:** `StratumIconButton` shares its box and looks; `StratumCloseDrawerButton` collapses a side drawer.

**Catalog path:** Control / Buttons / Close button

## Close drawer button

**When to use and not:** Collapse a side drawer back into the screen edge it came from. A floating panel, sheet, or
overlay takes `StratumCloseButton`.

- **`StratumCloseDrawerButton`** — add `StratumCloseDrawerButton(semanticLabel: 'Collapse filters',
  onPressed: <collapse the drawer>)`. It draws the Figma CloseDrawerButton: a double caret in a 40 px box (the `medium`
  step of `StratumIconButtonMetrics`) in one of three `StratumButtonStyle`s, `ghost` (the default), `outline`, or
  `shaded`; any other style asserts in debug builds. `edge` (a `StratumDrawerEdge`, `start` or `end`, default `end`)
  is the screen edge the drawer collapses into, and the caret points toward it: `end` draws `StratumIcons.caretDoubleRight`
  and `start` `caretDoubleLeft`, and both mirror under right-to-left text, so `end` points left there. The glyph keeps the primary
  icon color at rest, hovered, and pressed; hover and press change only the box, over the style's hover or press fill and
  the same inner bevel as `StratumIconButton`. A boxed style draws an 8 px space on the end side; `ghost` draws none. A tap, Enter, or Space runs `onPressed`; a null
  `onPressed` leaves the button inert, and the drawer owns Escape. `semanticLabel` is required, and an empty one asserts
  in debug builds. It takes no `size`; `customSize` (logical px, finite and above 0) sets the box side, `disabled`
  (half opacity, no input), `state` (forces the hovered or pressed look for a preview), `themeMode`, `customStyle` (a
  `StratumIconButtonCustomStyle`), and `metrics` (a `StratumIconButtonMetrics`) are its other parameters.

**Short example:** `StratumCloseDrawerButton(semanticLabel: 'Collapse filters', onPressed: <collapse the drawer>)`

**Key props:** `semanticLabel`, `edge`, `style`, `customSize`, `disabled`, `state`, `themeMode`, `onPressed`, and
`customStyle`, each described above.

**Variants:** `style` (three) and `edge` (two) in the normal, hovered, and pressed states.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name the drawer,
such as "Collapse filters", since no text shows. Tab reaches it, Enter and Space run it, and the focus ring draws outside
the button; it binds no Escape. The target grows to the platform minimum around the drawn size, and the glyph keeps its
side at any text scale. It shows no tooltip yet. The hover and press change jumps under reduced motion.

**Related:** `StratumCloseButton` closes a floating surface; `StratumIconButton` shares its box and looks.

**Catalog path:** Control / Buttons / Close drawer button

## Connect wallet button

**When to use and not:** Start connecting a crypto wallet the app supports, such as MetaMask or Ledger, where the button
shows the wallet's mark and name. An action that is not connecting a wallet takes `StratumButton`; a sign-in with a
social account takes `StratumSocialButton`.

- **`StratumConnectWalletButton`** — add `StratumConnectWalletButton(wallet: StratumWalletBrand.metaMask, onPressed:
  <start the connection>)`. It draws the Figma ConnectWalletButton on the same frame as `StratumSocialButton`: the
  wallet's mark at the leading edge and the label centered in the space after it, in one of three
  `StratumBrandButtonStyle`s (`outline`, the default; `filled`; or `shaded`) at one of two steps held in code by
  `StratumBrandButtonMetrics`: `medium` 40 px high and `large` 48 px, each with a 24 px mark and a 6 px gap. A size the
  two lack takes the step its name sits under: `extraTiny` through `medium` draw `medium`, and `large` through
  `extraHuge` draw `large`. `wallet` is required: a built-in `StratumWalletBrand` (`metaMask`, `coinbaseWallet`,
  `ledger`, or `walletConnect`) or a record your app builds. The button fills a bounded width, so stack several in a
  column to get one width, and hugs its content in an unbounded one, such as a row. A label that does not fit, or a
  larger text scale, wraps onto more lines and grows the button taller; it is never cut with an ellipsis. A tap, Enter,
  or Space runs `onPressed`; a null `onPressed` disables the button: it draws at half opacity, runs nothing, and reads
  as disabled. `size` (a `WidgetSize`, default the theme's), `customHeight` (logical px), `state` (forces the hovered or
  pressed look for a preview), `themeMode`, `customStyle` (a `StratumBrandButtonCustomStyle`: `height`, `markSide`,
  `padding`, `borderRadius`, `background`, `foreground`, `borderColor`), `metrics` (a `StratumBrandButtonMetrics`), and
  `spinnerMetrics` (a `StratumSpinnerMetrics`; the spinner's box stays the mark side) are its other parameters.
- **Build your own wallet:** pass a `StratumWalletBrand` of your own for a wallet the package lacks:
  `StratumWalletBrand(name: 'Acme Wallet', filledMark: <layers>, outlineMark: <layers>, shadedMark: <layers>,
  filledBackground: <the wallet's fill>, filledForeground: <its label color>, filledHoverTone:
  StratumBrandHoverTone.reverse)`. `name` is a proper noun shown untranslated and must not be empty. Each mark is a
  list of `StratumBrandMarkLayer(artwork: <a StratumArtwork>, followsForeground: <bool>)`: a layer that follows the
  foreground paints in the button's label color, so a one-color mark stays readable in every style and theme, and any
  other layer keeps the colors of its artwork. Pass lists you never mutate. Build each artwork as
  `StratumArtwork(name: <kebab-case name>, thaiName: <Thai name>, englishName: <English name>, data: <base64 text of
  the compiled vector_graphics bytes>)`. `display.md` lists its fields. The filled style draws `filledBackground`
  and `filledForeground`; leave both null to take the theme's filled button colors. `filledHoverTone` picks the theme
  tier laid over the fill while hovered or pressed: `plain`, `light`, or `reverse`; a record with both colors null
  ignores it.
- **Labels:** the visible text is the built-in wallet label, the record's `name` alone, and the screen reader name is
  the built-in connect phrase "Connect {name}" ("เชื่อมต่อ {name}" in Thai) filled with the same `name`, which stays in
  its own spelling; any other language reads the English entry. `label` replaces the text and leaves the connect
  phrase, `semanticLabel` replaces the name a screen reader reads, and `loadingLabel` replaces the text read after the
  name while `loading`; a null one reads the built-in entry, and an empty one asserts in debug builds. `showLabel:
  false` draws the mark alone in a square of the button's height, and a screen reader still reads the full name.
- **Loading:** `loading` keeps the size, place, and focus, hides the mark and label, draws the spinner on the busy
  fill, and ignores a tap, Enter, or Space. A screen reader reads the name, then the loading label.

**Short example:**
`StratumConnectWalletButton(wallet: StratumWalletBrand.metaMask, onPressed: <start the connection>)`

**Key props:** `wallet`, `label`, `semanticLabel`, `loadingLabel`, `showLabel`, `style`, `size`, `customHeight`,
`disabled`, `state`, `loading`, `themeMode`, `onPressed`, `customStyle`, `metrics`, and `spinnerMetrics`, each described
above.

**Variants:** the four built-in wallets in `style` (three) at `size` medium and large; normal, hovered, pressed,
loading, and disabled; the mark alone with `showLabel: false`.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` when set, else the connect phrase naming the wallet, with its
enabled, disabled, and focused states; the mark and the visible label add no node, so the name is read once, also when
`showLabel` hides the label. While `loading` it adds the loading label after the name. Tab reaches it, Enter and Space
run it, and the focus ring draws outside the button. The target grows to the platform minimum around the drawn size, and
the label scales and wraps with the text size, growing the button taller. A wallet is never told apart by color alone:
the mark and the name carry it. The hover and press change jumps under reduced motion, and the spinner stops on a still
frame.

**Related:** `StratumSocialButton` shares its frame for sign-in; `StratumButton` runs any other single action;
`StratumInkWell` is its tap surface; `StratumFocusBorder` draws its ring; `StratumSpinnerIndeterminate` draws its busy
state.

**Catalog path:** Control / Buttons / Connect wallet button

## Delete button

**When to use and not:** Delete the one item it sits beside, such as a list row, an uploaded file, or a saved card, with
a glyph alone; deleting removes data. A press that only exits or hides a surface takes `StratumCloseButton`, and a
delete that is the main action of a screen or dialog takes `StratumButton`.

- **`StratumDeleteButton`** — add
  `StratumDeleteButton(semanticLabel: 'Delete comment', onPressed: <delete the comment>)`.
  It draws the Figma DeleteButton: a glyph in a 40 px box (the `medium` step of
  `StratumIconButtonMetrics`), the trash can or the cross by `type` (a `StratumDeleteButtonType`, `trash` by default,
  `StratumIcons.trash` or `StratumIcons.x`), in one of four `StratumButtonStyle`s, `ghost` (the default), `outline`,
  `shaded`, or `destructive`; any other style asserts in debug builds. The glyph is pale at rest, and `destructive`
  keeps its negative glyph. While hovered or pressed every style turns destructive: the negative glyph over the
  destructive hover or press fill, its border, and the destructive inner bevel on hover. A boxed style draws an 8 px
  space on the leading side (`showLeadingSpace`, default true) and on the trailing side when `showTrailingSpace` is
  true; `ghost` draws none, and both mirror under right-to-left text. A tap, Enter, or Space runs `onPressed`; a null
  `onPressed` leaves the button inert. The button moves no focus and announces nothing: the screen moves focus to the
  next item, or to the list after the last one, and announces the removal. `semanticLabel` is required, and an empty
  one asserts in debug builds. It takes no `size`; `customSize` (logical px, finite and above 0) sets the box side,
  `disabled` (half opacity, no input), `state` (forces the hovered or pressed look for a preview), `themeMode`,
  `customStyle` (a `StratumIconButtonCustomStyle`; its `foreground` replaces the glyph color), and `metrics` (a
  `StratumIconButtonMetrics`) are its other parameters.

**Short example:**
`StratumDeleteButton(semanticLabel: 'Delete comment', onPressed: <delete the comment>)`

**Key props:** `semanticLabel`, `type`, `style`, `showLeadingSpace`, `showTrailingSpace`, `customSize`, `disabled`,
`state`, `themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `type` (two) and `style` (four) in the normal, hovered, and pressed states.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name the item
it deletes, such as "Delete comment", since no text shows. Tab reaches it, Enter and Space run it, and the focus ring
draws outside the button. Follow the delete with an Undo or a confirmation when the item cannot be recreated easily.
The target grows to the platform minimum around the drawn size, and the glyph keeps its side at any text scale. It
shows no tooltip yet. The hover and press change jumps under reduced motion.

**Related:** `StratumIconButton` shares its box and looks; `StratumCloseButton` exits a surface.

**Catalog path:** Control / Buttons / Delete button

## Emoji button

**When to use and not:** Run one action shown by a single emoji, such as a reaction under a post or a message. A
standard glyph action such as edit or share takes `StratumIconButton`, and an action that needs a text label takes
`StratumButton`.

- **`StratumEmojiButton`** — add
  `StratumEmojiButton(emoji: '👍', semanticLabel: 'React with thumbs up', onPressed: <send the reaction>)`.
  It draws the Figma EmojiButton: the `emoji` text centered in the box of `StratumIconButton`'s `small` (32 px, a 16 px
  emoji), `medium` (40 px, 20 px), or `large` (48 px, 24 px) step, in `ghost`, `outline` (the default), or `shaded`
  (`StratumButtonStyle`); any other style asserts in debug builds. A size the three lack takes its nearest step, the
  smaller one on a tie, so `tiny` draws `small` and `huge` draws `large`. The emoji draws at the step's glyph side and
  keeps it at any text scale, on one line with the Figma letter spacing and the theme's text color. A hovered button
  draws the style's hover fill and bevel, a pressed one its press fill, and `disabled` dims the box to half opacity.
  It draws no space beside the box. A tap, Enter, or Space runs `onPressed`; a null `onPressed` leaves the button
  inert. `emoji` and `semanticLabel` are required, and an empty one asserts in debug builds. `loading: true` swaps
  the emoji for a centered spinner, or for a bar filled to `progress` (a fraction from 0 to 1, clamped; `double.nan`
  draws the spinner); the box keeps its size and a tap, Enter, or Space runs nothing while the button stays in the Tab
  order and keeps focus. `loadingLabel` is what a screen reader reads after the name while busy with no progress (the
  built-in loading label when null; an empty one asserts in debug builds). `size` (a `WidgetSize`, default the
  theme's), `customSize` (logical px, finite and above 0; sets the box side), `state` (forces the hovered or pressed
  look for a preview), `themeMode`, `customStyle` (a `StratumIconButtonCustomStyle`; its `foreground` does not
  reach the emoji), `metrics` (a `StratumIconButtonMetrics`), `spinnerMetrics`, and `progressBarMetrics` are its other
  parameters.

**Short example:**
`StratumEmojiButton(emoji: '👍', semanticLabel: 'React with thumbs up', onPressed: <send the reaction>)`

**Key props:** `emoji`, `semanticLabel`, `style`, `size`, `customSize`, `disabled`, `state`, `loading`, `progress`,
`themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `style` (three) at `size` small, medium, and large; normal, hovered, pressed, disabled, loading, and
progress.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states, and the emoji
adds no node: name the reaction, since the emoji is hidden from a screen reader. Tab reaches it, Enter and Space run it,
and the focus ring draws outside the button. The target grows to the platform minimum around the drawn size. While
`loading` it reads the name, then the loading label, or the percent while `progress` shows, and ignores taps and keys.
It shows no tooltip yet. The hover and press change jumps under reduced motion, and the spinner stops on a still frame.

**Related:** `StratumIconButton` shares its box, looks, and busy mark.

**Catalog path:** Control / Buttons / Emoji button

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

## Filter button

**When to use and not:** Open the panel that narrows a list, grid, or feed, and show how many filters are on, so the
applied criteria stay visible after the panel closes. An action that reorders the list takes `StratumSortButton`.

- **`StratumFilterButton`** — add
  `StratumFilterButton(semanticLabel: 'Filters', count: <how many are on>, onPressed: <show the filter panel>)`.
  It draws the Figma FilterButton: a funnel in the box of `StratumIconButton`'s `small` (32 px, a 16 px glyph), `medium`
  (40 px, 20 px), or `large` (48 px, 24 px) step, in `ghost` (the default), `outline`, or `shaded`
  (`StratumButtonStyle`); any other style asserts in debug builds. A size the three lack takes its nearest step, the
  smaller one on a tie, so `tiny` draws `small` and `huge` draws `large`. The glyph is pale at rest and darkens while
  hovered, pressed, or while `count` is above 0. A `count` above 0 draws a small blue `StratumCounter` off the top end
  corner of the glyph (12 px past it, 13 px at `small`), so it overflows the `small` and `medium` box edge, mirrored under
  right-to-left text; the box and its target keep their size at any count and text
  scale, and a count past the counter's maximum draws its capped text (`99+`). A `count` of 0 or less draws the rest
  glyph and no counter. A boxed style draws an 8 px space on the leading side (`showLeadingSpace`, default true) and on
  the trailing side when `showTrailingSpace` is true, swapped under right-to-left text; `ghost` draws none. A hovered
  button draws the style's hover fill and bevel, a pressed one its press fill, and `disabled` dims the box to half
  opacity. A tap, Enter, or Space runs `onPressed`; a null `onPressed` leaves the button inert. `semanticLabel` is
  required, and an empty one asserts in debug builds. `size` (a `WidgetSize`, default the theme's), `customSize`
  (logical px; sets the box side), `state` (forces the hovered or pressed look for a preview), `themeMode`,
  `customStyle` (a `StratumIconButtonCustomStyle`; its `foreground` replaces the rest, the active, and the hovered
  glyph color), and `metrics` (a `StratumIconButtonMetrics`) are its other parameters. The button opens nothing
  itself: `onPressed` show the filter panel.

**Short example:**
`StratumFilterButton(semanticLabel: 'Filters', count: 3, onPressed: <show the filter panel>)`

**Key props:** `semanticLabel`, `count`, `style`, `size`, `customSize`, `showLeadingSpace`, `showTrailingSpace`,
`disabled`, `state`, `themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `style` (three) at `size` small, medium, and large, with and without a count; normal, hovered, pressed,
and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states, and a `count`
above 0 as its value; the counter adds no node, and the glyph adds none. Name the panel, such as "Filters"; the number
reaches the screen reader as the value, so leave it out of the label. Tab reaches it, Enter and Space run it, and the
focus ring draws outside the button. The target grows to the platform minimum around the drawn size, and the glyph and
counter keep their size at any text scale. It shows no tooltip yet. The hover and press change jumps under reduced
motion.

**Related:** `StratumSortButton` shares its body; `StratumIconButton` shares its box and looks; `StratumCounter` draws
the count.

**Catalog path:** Control / Buttons / Filter button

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

## Modal close button

**When to use and not:** Close the modal dialog it sits in from the dialog header, so a user can leave without finishing
the task. A bottom sheet or an overlay with no header takes `StratumCloseButton`.

- **`StratumModalCloseButton`** — add `StratumModalCloseButton(semanticLabel: 'Close settings',
  onPressed: <close the dialog>)`. It draws the Figma ModalCloseButton: a bare box with one look and no `style`, at one
  of two steps held in code by `StratumModalCloseButtonMetrics`: `small` 28 px with a 16 px glyph and `medium` 36 px
  with 20 px; a size the two lack takes its nearest step, and an unset `size` takes the theme's default widget size. The
  glyph draws `icon.default.secondary` at rest and `icon.default.primary` when hovered and pressed, over a light fill
  when hovered and a darker one when pressed. The glyph is the X on iOS and Android and the text "ESC" on macOS, Windows, and Linux, chosen by the
  host platform, a browser included.
  `escLabel` replaces the built-in "ESC" text, which reads "ESC" in English and Thai; a screen reader never reads it.
  A tap, Enter, or Space runs `onPressed`; a null `onPressed` leaves the button inert, and the dialog owns Escape, so
  the hint binds no key. `semanticLabel` is required, and an empty one, or an empty `escLabel`, asserts in debug builds.
  `customSize` (logical px, finite and above 0) sets the box side, `disabled` (half opacity, no input), `state` (forces
  the hovered or pressed look for a preview), `themeMode`, `customStyle` (a `StratumModalCloseButtonCustomStyle`; its
  `foreground` replaces the glyph and the ESC text color), and `metrics` (a `StratumModalCloseButtonMetrics`) are its
  other parameters.

**Short example:** `StratumModalCloseButton(semanticLabel: 'Close settings', onPressed: <close the dialog>)`

**Key props:** `semanticLabel`, `escLabel`, `size`, `customSize`, `disabled`, `state`, `themeMode`, `onPressed`, and
`customStyle`, each described above.

**Variants:** `size` (two) in the normal, hovered, and pressed states, with the X or the ESC text by platform.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name the
dialog, such as "Close settings", since no text shows. Tab reaches it, Enter and Space run it, and the focus ring draws
outside the button; it binds no Escape. The target grows to the platform minimum around the drawn size, and the glyph
and the ESC text keep their size at any text scale. The glyph meets 3:1 against the page in the four bundled themes.
It shows no tooltip yet. The hover and press change jumps under reduced motion.

**Related:** `StratumCloseButton` closes a sheet or an overlay; `StratumIconButton` shares its frame.

**Catalog path:** Control / Buttons / Modal close button

## Social button

**When to use and not:** Start a sign-in or sign-up with a social account the app supports, such as Google or Apple,
where the button shows the provider's mark and name. An action that is not authentication takes `StratumButton`.

- **`StratumSocialButton`** — add `StratumSocialButton(brand: StratumSocialBrand.google, onPressed: <start the
  sign-in>)`. It draws the Figma SocialButton: the provider's mark at the leading edge and the label centered in the
  space after it, in one of three `StratumBrandButtonStyle`s (`outline`, the default; `filled`; or `shaded`) at one of
  two steps held in code by `StratumBrandButtonMetrics`: `medium` 40 px high and `large` 48 px, each with a 24 px mark
  and a 6 px gap. A size the two lack takes the step its name sits under: `extraTiny` through `medium` draw `medium`,
  and `large` through `extraHuge` draw `large`. `brand` is required: a built-in `StratumSocialBrand` (`google`, `x`,
  `facebook`, `apple`, `gitHub`, `microsoft`, or `line`) or a record your app builds. The button fills a bounded
  width, so stack several in a column to get one width, and hugs its content in an unbounded one, such as a row. A
  label that does not fit, or a larger text scale, wraps onto more lines and grows the button taller; it is never cut
  with an ellipsis. A tap, Enter, or Space runs `onPressed`; a null `onPressed` disables the button: it draws at half
  opacity, runs nothing, and reads as disabled. `size` (a `WidgetSize`, default the theme's), `customHeight` (logical
  px), `state` (forces the hovered or pressed look for a preview), `themeMode`, `customStyle` (a
  `StratumBrandButtonCustomStyle`: `height`, `markSide`, `padding`, `borderRadius`, `background`, `foreground`,
  `borderColor`), `metrics` (a `StratumBrandButtonMetrics`), and `spinnerMetrics` (a `StratumSpinnerMetrics`; the
  spinner's box stays the mark side) are its other parameters.
- **Build your own provider:** pass a `StratumSocialBrand` of your own for a provider the package lacks:
  `StratumSocialBrand(name: 'Acme ID', filledMark: <layers>, outlineMark: <layers>, shadedMark: <layers>,
  filledBackground: <the provider's fill>, filledForeground: <its label color>, filledHoverTone:
  StratumBrandHoverTone.reverse)`. `name` is a proper noun shown untranslated and must not be empty. Each mark is a
  list of `StratumBrandMarkLayer(artwork: <a StratumArtwork>, followsForeground: <bool>)`: a layer that follows the
  foreground paints in the button's label color, so a one-color mark stays readable in every style and theme, and any
  other layer keeps the colors of its artwork. Pass lists you never mutate. Build each artwork as
  `StratumArtwork(name: <kebab-case name>, thaiName: <Thai name>, englishName: <English name>, data: <base64 text of
  the compiled vector_graphics bytes>)`. `display.md` lists its fields. The filled style draws `filledBackground`
  and `filledForeground`; leave both null to take the theme's filled button colors. `filledHoverTone` picks the theme
  tier laid over the fill while hovered or pressed: `plain`, `light`, or `reverse`; a record with both colors null
  ignores it.
- **Labels:** the visible text and the screen reader name are the built-in label "Continue with {name}" ("ดำเนินการ
  ต่อด้วย {name}" in Thai) filled with the record's `name`, which stays in its own spelling; any other language reads
  the English entry. `label` replaces the text, `semanticLabel` replaces the name a screen reader reads, and
  `loadingLabel` replaces the text read after the name while `loading`; a null one reads the built-in entry, and an
  empty one asserts in debug builds. `showTitle: false` draws the mark alone in a square of the button's height, and a
  screen reader still reads the full name.
- **Loading:** `loading` keeps the size, place, and focus, hides the mark and label, draws the spinner on the busy
  fill, and ignores a tap, Enter, or Space. A screen reader reads the name, then the loading label.

**Short example:**
`StratumSocialButton(brand: StratumSocialBrand.google, onPressed: <start the sign-in>)`

**Key props:** `brand`, `label`, `semanticLabel`, `loadingLabel`, `showTitle`, `style`, `size`, `customHeight`,
`disabled`, `state`, `loading`, `themeMode`, `onPressed`, `customStyle`, `metrics`, and `spinnerMetrics`, each described
above.

**Variants:** the seven built-in providers in `style` (three) at `size` medium and large; normal, hovered, pressed,
loading, and disabled; the mark alone with `showTitle: false`.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` when set, else the label, with its enabled, disabled, and
focused states; the mark and the visible label add no node, so the name is read once, also when `showTitle` hides the
label. While `loading` it adds the loading label after the name. Tab reaches it, Enter and Space run it, and the focus
ring draws outside the button. The target grows to the platform minimum around the drawn size, and the label scales and
wraps with the text size, growing the button taller. A provider is never told apart by color alone: the mark and the
name carry it. The hover and press change jumps under reduced motion, and the spinner stops on a still frame.

**Related:** `StratumButton` runs any other single action; `StratumInkWell` is its tap surface; `StratumFocusBorder`
draws its ring; `StratumSpinnerIndeterminate` draws its busy state.

**Catalog path:** Control / Buttons / Social button

## Sort button

**When to use and not:** Open the options that reorder a list or grid, and mark when its order differs from the default,
so the chosen order stays visible after the options close. An action that narrows the results takes
`StratumFilterButton`.

- **`StratumSortButton`** — add `StratumSortButton(semanticLabel: 'Sort, newest first', count: <how many are on>,
  onPressed: <show the sort options>)`. It draws the Figma SortButton: an ascending-sort glyph in the box of
  `StratumIconButton`'s `small` (32 px, a 16 px glyph), `medium` (40 px, 20 px), or `large` (48 px, 24 px) step, in
  `ghost` (the default), `outline`, or `shaded` (`StratumButtonStyle`); any other style asserts in debug builds. A size
  the three lack takes its nearest step, the smaller one on a tie, so `tiny` draws `small` and `huge` draws `large`. The
  glyph is pale at rest and darkens while hovered, pressed, or while `count` is above 0. A `count` above 0 draws a small
  blue `StratumCounter` off the top end corner of the glyph (12 px past it, 13 px at `small`), so it overflows the `small`
  and `medium` box edge, mirrored under right-to-left text; the box and its target keep
  their size at any count and text scale, and a count past the counter's maximum draws its capped text (`99+`). A
  `count` of 0 or less draws the rest glyph and no counter. A boxed style draws an 8 px space on the leading side
  (`showLeadingSpace`, default true) and on the trailing side when `showTrailingSpace` is true, swapped under
  right-to-left text; `ghost` draws none. A hovered button draws the style's hover fill and bevel, a pressed one its
  press fill, and `disabled` dims the box to half opacity. A tap, Enter, or Space runs `onPressed`; a null `onPressed`
  leaves the button inert. `semanticLabel` is required, and an empty one asserts in debug builds. `size` (a
  `WidgetSize`, default the theme's), `customSize` (logical px; sets the box side), `state` (forces the hovered or
  pressed look for a preview), `themeMode`, `customStyle` (a `StratumIconButtonCustomStyle`; its `foreground` replaces
  the rest, the active, and the hovered glyph color), and `metrics` (a `StratumIconButtonMetrics`) are its other
  parameters. The button opens nothing itself: `onPressed` show the sort options.

**Short example:**
`StratumSortButton(semanticLabel: 'Sort, newest first', count: 3, onPressed: <show the sort options>)`

**Key props:** `semanticLabel`, `count`, `style`, `size`, `customSize`, `showLeadingSpace`, `showTrailingSpace`,
`disabled`, `state`, `themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `style` (three) at `size` small, medium, and large, with and without a count; normal, hovered, pressed,
and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states, and a `count`
above 0 as its value; the counter adds no node, and the glyph adds none. Name the current order, such as "Sort, newest
first", since the marker alone does not say which order is on. Tab reaches it, Enter and Space run it, and the focus
ring draws outside the button. The target grows to the platform minimum around the drawn size, and the glyph and counter
keep their size at any text scale. It shows no tooltip yet. The hover and press change jumps under reduced motion.

**Related:** `StratumFilterButton` shares its body; `StratumIconButton` shares its box and looks; `StratumCounter` draws
the count.

**Catalog path:** Control / Buttons / Sort button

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

## Theme toggle button

**When to use and not:** Let the user choose the app's color theme: light, dark, or the system setting, as a saved
choice, in a settings screen, a preferences panel, or an app header. A choice between two modes takes a switch; a
change that lasts one view has no Stratum component.

- **`StratumThemeToggleButton`** — add `StratumThemeToggleButton(mode: <the mode your app holds>, onChanged: (next) {
  <save next and rebuild with it> })`. It draws the Figma ThemeToggleButton: the glyph of `mode` in the box of
  `StratumIconButton`'s `small` (32 px, a 16 px glyph), `medium` (40 px, 20 px), or `large` (48 px, 24 px) step, in
  `ghost` (the default), `outline`, or `shaded` (`StratumButtonStyle`); any other style asserts in debug builds. A size
  the three lack takes its nearest step, the smaller one on a tie. The glyph is a sun for `ThemeMode.light`, a moon for
  `ThemeMode.dark`, and a half moon with a sun for `ThemeMode.system`, pale at rest and darker while hovered or
  pressed; the glyph swap and the hover and press change jump under reduced motion. A boxed style draws an 8 px space on
  the leading side, swapped under right-to-left text; `ghost` draws none. A tap, Enter, or Space calls `onChanged` once
  with the next mode in the order light, dark, system, then light; a null `onChanged` leaves the button inert. The
  button holds no mode and saves nothing: it draws the `mode` you pass, so rebuild it with the mode `onChanged`
  handed you, and keep the choice in your app. Keyboard focus stays on the button across that rebuild. `disabled`
  dims the box to half opacity. `size` (a `WidgetSize`, default the theme's), `customSize` (logical px; sets the box
  side), `state` (forces the hovered or pressed look for a preview), `themeMode` (the theme the button draws in, apart
  from `mode`), `customStyle` (a `StratumIconButtonCustomStyle`; its `foreground` replaces the rest, the active, and
  the hovered glyph color), and `metrics` (a `StratumIconButtonMetrics`) are its other parameters.
- **Labels:** a screen reader reads one button node named by the built-in label "Theme" ("ธีม" in Thai), with the
  current mode as its value: "Light", "Dark", or "System" ("สว่าง", "มืด", "ตามระบบ"). `semanticLabel` replaces the
  label, and `lightModeLabel`, `darkModeLabel`, and `systemModeLabel` each replace the name of their own mode alone;
  a null one reads the built-in entry, and an empty one asserts in debug builds.

**Short example:**
`StatefulBuilder(builder: (context, setState) => StratumThemeToggleButton(mode: mode, onChanged: (next) =>
setState(() => mode = next)))`

**Key props:** `mode`, `onChanged`, `semanticLabel`, `lightModeLabel`, `darkModeLabel`, `systemModeLabel`, `style`,
`size`, `customSize`, `disabled`, `state`, `themeMode`, `customStyle`, and `metrics`, each described above.

**Variants:** `style` (three) at `size` small, medium, and large, in each of the three modes; normal, hovered, pressed,
and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads the label and the current mode name as its value, with its enabled, disabled,
and focused states; the glyph adds no node. Each mode shows by the shape of its glyph, never by color alone. Tab
reaches it, Enter and Space change the mode, and the focus ring draws outside the button; it binds no Escape. The
target grows to the platform minimum around the drawn size, and the glyph keeps its size at any text scale. It shows no
tooltip yet.

**Related:** `StratumIconButton` shares its box and looks; a toggle, not yet built, takes a choice between two modes.

**Catalog path:** Control / Buttons / Theme toggle button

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
