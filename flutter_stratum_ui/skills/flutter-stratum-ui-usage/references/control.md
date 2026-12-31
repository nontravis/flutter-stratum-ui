# Control

## Buttons on a media ground

Inside a `MediaGround`, a button with no fill or a translucent fill, and every `shaded` button, takes the look of the
picture under its own box: its fill at rest, on hover, on press, and while busy, and its glyph and label color. A change
of look fades, and jumps under reduced motion. The badge, the shortcut caps, the busy mark, and a split button's divider
follow the content color. The border and the hover bevel stay, and a ground adds no backdrop blur. A button with an
opaque fill, its own `customStyle.background` included, a Badge's close button, and a control that is no button keep
their own look. The look wins over the theme's colors and a bar's glyph color. To give one button a color of your own,
set `customStyle.background` or `customStyle.foreground`. Under an opaque background, on a `shaded` button too, the
glyph, label, badge, caps, and busy mark take the colors they have off a ground, so set a `foreground` with it where
those do not read; on a translucent one the glyph, label, and busy mark keep the look's. You answer for the contrast of
each. To make every strong look darker, raise `opacity.<set>.media-plate` in the theme file.

## App store button

**When to use and not:** Send people to the app's listing in a store, where the button draws the store's download
badge, such as Google Play or the App Store. A link that is not a store listing takes `StratumLinkText`, and any other
action takes `StratumButton`.

- **`StratumAppStoreButton`** — add `StratumAppStoreButton(store: StratumAppStore.googlePlay, onPressed: <open the
  listing>)`. It draws the Figma AppStoreButton: the badge of one `StratumAppStore` (`googlePlay`, `appStore`,
  `macAppStore`, `galaxyStore`, or `appGallery`; required, with no default) in one of two `StratumAppStoreBadgeStyle`s,
  `brand` (the default; the store's own colors) or `outline` (the theme's input fill with a border, the artwork in the
  theme's icon color). It has three steps held in code by `StratumAppStoreButtonMetrics`: `medium` 40 px high, `large`
  48 px, and `huge` 56 px. A size the three lack takes the step its name sits under: `extraTiny` through `medium` draw
  `medium`, `large` draws `large`, and `huge` and `extraHuge` draw `huge`; no step draws 32 px. The width follows the
  artwork's aspect at the drawn height, so a badge never stretches: `customHeight` (logical px) scales it with the
  aspect kept, and `metrics` (a `StratumAppStoreButtonMetrics` with a `height`) replaces the step's height, a
  `customHeight` winning over it. `size` is a `WidgetSize`, default the theme's. The artwork never changes on hover or
  press; keyboard focus draws the focus ring outside the badge, and the pointer shows the hand cursor. A tap, Enter, or
  Space runs `onPressed`, and the button opens no link itself: open the listing in your callback. A null `onPressed`, or
  `disabled`, draws the badge at half opacity (gray under a theme with `disabledGrayscale`), runs nothing, shows the
  arrow cursor, and reads as disabled. `themeMode` is its other parameter. It takes no `loading`, `state`, or
  `progress`: the set draws none.
- **Labels:** a screen reader reads one link node, not a button, named by the words the badge draws: "Get it on Google
  Play", "Download on the App Store", "Download on the Mac App Store", "Available on Galaxy Store", or "Explore it on
  AppGallery". The words stay English in every app language, since the badges draw English. `semanticLabel` replaces
  the name; an empty one asserts in debug builds.

**Short example:**
`StratumAppStoreButton(store: StratumAppStore.googlePlay, onPressed: <open the listing>)`

**Key props:** `store`, `semanticLabel`, `style`, `size`, `customHeight`, `disabled`, `themeMode`, `onPressed`, and
`metrics`, each described above.

**Variants:** the five stores in `style` (two) at `size` medium, large, and huge, in the light and the dark theme;
disabled.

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
  alone at every window size; an empty one asserts in debug builds. A given `windowSize` (a `WindowSize`) picks the
  layout: the arrow and title from `tablet` up, else the arrow alone; with none, the nearest window size picks it, and
  a window resized across the breakpoint then swaps the layout and keeps the
  focus. The arrow keeps the primary icon color at rest, hovered, and pressed in both layouts, and mirrors under right-to-left text; hover and
  press change only the box, and the title keeps the button's own label color. A boxed style draws an 8 px space on the trailing side, `ghost` draws none, and it mirrors
  under right-to-left text. A tap, Enter, or Space runs `onPressed`; a null `onPressed` leaves the button inert.
  `semanticLabel` is required, names the one button node in both layouts, and an empty one asserts in debug builds. It
  takes no `size`; `customSize` (logical px, finite and above 0) sets the side of the arrow-alone box and the height of
  the other layout, whose width hugs the title and whose long title wraps at a larger text size and grows it taller.
  `disabled` (half opacity, no input), `state` (forces the hovered or pressed look for a preview), `themeMode`,
  `customStyle` and `metrics` (a `StratumIconButtonCustomStyle` and `StratumIconButtonMetrics` of the arrow-alone
  layout; its `foreground` replaces the arrow color), and `titleCustomStyle` and `titleMetrics` (a
  `StratumButtonCustomStyle` and `StratumButtonMetrics` of the other layout; its `foreground` replaces the arrow and the
  title color) are its other parameters. The arrow-alone layout shows `semanticLabel` as its tooltip with no change from
  you; `tooltip` (a `String`) shows a text of its own in place of it, read after the name, and an empty `tooltip` shows
  none. The arrow-and-title layout shows no tooltip.

**Short example:**
`StratumBackButton(semanticLabel: 'Back to cart', previousTitle: 'Cart', onPressed: <go back>)`

**Key props:** `semanticLabel`, `previousTitle`, `tooltip`, `windowSize`, `style`, `customSize`, `disabled`, `state`,
`themeMode`, `onPressed`, `customStyle`, and `titleCustomStyle`, each described above.

**Variants:** `style` (three) in the arrow-alone and the arrow-and-title layouts.

**Slots:** —

**Responsive props:** The layout follows the component's `windowSize`, else the nearest size: the arrow alone on
`watch` and `mobile`, the arrow and title from `tablet` up when `previousTitle` is set.

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states in both
layouts: name the destination, such as "Back to cart". Tab reaches it, Enter and Space run it, and the focus ring
draws outside the button; it binds no Escape, and while the arrow-alone tooltip shows the first Escape closes only the
tooltip. A long title wraps at a larger text size and never ends in an ellipsis; the arrow keeps its side. The target
grows to the platform minimum around the drawn size. Its arrow-alone layout shows its name, or `tooltip`, as a tooltip
on a pointer rest, keyboard focus, or a long press, even while disabled; a screen reader reads the name once, then a
`tooltip` text. The titled layout shows none. The hover and press change jumps under reduced motion.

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
  `StratumIconButtonMetrics`) are its other parameters. Each part shows its label as its own tooltip with no change from
  you; `previousTooltip` and `nextTooltip` (each a `String`) show a text of their own in place of that part's label,
  read after its name, and an empty one turns only that part's tooltip off.

**Short example:** `StratumBackForwardButton(previousSemanticLabel: 'Previous month', nextSemanticLabel: 'Next month',
onPreviousPressed: <show the previous month>, onNextPressed: <show the next month>)`

**Key props:** `previousSemanticLabel`, `nextSemanticLabel`, `previousTooltip`, `nextTooltip`, `onPreviousPressed`,
`onNextPressed`, `style`, `customSize`, `disabled`, `state`, `themeMode`, and `customStyle`, each described above.

**Variants:** `style` (three) in the normal, hovered, and pressed states, and with each end blocked.

**Slots:** —

**Responsive props:** —

**Accessibility:** Two button nodes read their own label with enabled, disabled, and focused states: name where each
goes, such as "Previous month", since no text shows. Tab reaches previous then next, Enter and Space run the focused
part, and the focus ring draws outside it; a blocked part stays announced as unavailable and takes no Tab stop. Each
part's target grows to the platform minimum away from the other part, so a tap in a drawn box always runs that part.
The glyphs keep their side at any text scale. Each part shows its name, or its own tooltip text, as a tooltip on a
pointer rest, keyboard focus, or a long press, even while blocked, one tooltip at a time; a screen reader reads each
name once, then a tooltip text. It binds no Escape, and while a tooltip shows the first Escape closes only the tooltip.
The hover and press change jumps under reduced motion.

**Related:** `StratumBackButton` returns one step; `StratumIconButton` shares each part's box and looks.

**Catalog path:** Control / Buttons / Back forward button

## Bottom actions

**When to use and not:** Anchor the actions of one flow step at the bottom of a screen or a bottom sheet: one to four
buttons that commit, cancel, or branch the step, such as "Cancel" and "Save". Actions that belong in the top bar are
not for it; one action that sits inline with the content takes `StratumButton`.

- **`StratumBottomActions`** — add `StratumBottomActions(secondaryButton: <a StratumButton>, primaryButton: <a
  StratumButton>, safeArea: true)`. It draws the Figma BottomActions: a bar as wide as its parent and as tall as its
  content that places the buttons you give it. It builds no button: each action is a widget of yours, usually a
  `StratumButton`, and keeps its own style, states, and motion, and its own size when it sets one.
- **Role props:** `negativeButton`, `tertiaryButton`, `secondaryButton`, and `primaryButton` are four `Widget?`
  parameters; a null one leaves its action out and takes no space. Put a filled brand button in `primaryButton`, keep
  `negativeButton` (the destructive action) out of the primary place, and show two or three actions in most cases. Each
  action must answer intrinsic width queries, as a button does; a `LayoutBuilder` cannot, and a debug build asserts.
- **`position`** — a `StratumBottomActionsPosition`, default `horizontalResponsive`. The actions run negative, tertiary,
  secondary, primary from the leading edge (the top in a column).
  - `horizontalResponsive`: the secondary and primary actions share the width the others leave, the others hug their
    content, each is at least 80, 100, 120, or 136 px wide at `small`, `medium`, `large`, or `huge` (120 with no `size`),
    and actions that do not fit one row wrap onto the next.
  - `horizontal`: one row in equal parts with no least width; when one action's content is wider than its part, every
    action stacks at the full inner width, the primary at the bottom.
  - `start`, `center`, `end`: each action is as wide as its content, the row sits at that edge or the center, and actions
    that do not fit wrap with the same alignment. `start` and `end` follow the text direction.
  - `vertical`: one column at most 400 px wide centred in the bar, each action as wide as the column.
  - Changing `position` keeps each action's state.
- **`slot`** — a widget shown alone at the full inner width. It wins over `position` and every role prop.
- **`reverse`** — `true` flips the order, as Figma's reverse does; default `false`.
- **`size`** — a `WidgetSize`: `huge`, `large`, `medium`, or `small`, as Figma's size. It sets the size of every
  `StratumButton` in the bar that sets none of its own (a button's own `size` wins), so the buttons are 56, 48, 40, or
  32 px tall, and the gaps of a row: `space.md` between actions and `space.sm` between wrapped rows at `huge` and `large`,
  `space.sm` and `space.xs2` at `medium` and `small`; a column or stack keeps `space.sm` at every size. Null (the default)
  draws the `large` gaps and leaves each button to its own size.
- **`customWidth`, `customHeight`** — `customWidth` (logical px) sets the width of the bar, its padding included, in place
  of its parent's. `customHeight` takes the place of `size` with the largest button size whose height fits it, so
  `customHeight: 44` sizes the unsized buttons `medium` (40 px) and draws the `medium` gaps.
- **`safeArea`** — `true` adds the device's bottom system inset (a home indicator) below the bottom padding; default
  `false`. Turn it on when the bar sits at the bottom edge of a screen; leave it off in a page footer or sheet that
  already took the inset.
- **Spacing:** the bar pads its content on start, end, and bottom by the theme's page space for the app's window size
  (16 px on watch, mobile, and tablet; 32 px on desktop and big desktop) and on top by 0; actions on a row sit the
  theme's `space.md` apart (16 px by default) and wrapped rows `space.sm` apart (12 px by default). It draws no
  background, border, shadow, or blur.
- **Other props:** `disabled` fades the content and refuses input to every action; `themeMode` and `windowSize` are the
  usual component parameters; the padding follows the bar's `windowSize`, else the nearest size.
- **`StratumBottomActionsStyle`** — `StratumBottomActionsStyle(spacing: 24)` sets this bar's own `padding` (every side,
  top included), `spacing`, `runSpacing`, `verticalSpacing`, and `maxVerticalWidth`, as the `customStyle` parameter;
  each field left null keeps the themed value.
- **Placement:** the bar does not move itself above the keyboard; the host places it, such as at the bottom of a
  `Scaffold` or a bottom sheet's content, and lifts it with the keyboard.

**Short example:** `StratumBottomActions(secondaryButton: StratumButton(label: 'Cancel', style:
StratumButtonStyle.outline, onPressed: <close the sheet>), primaryButton: StratumButton(label: 'Save', onPressed:
<save>), size: WidgetSize.large, safeArea: true)`

**Sheet or page footer:** put the bar last in a bottom sheet's column, or in a screen's bottom slot, and keep the
screen's content above it: `Column(children: [Expanded(child: <content>), StratumBottomActions(primaryButton:
StratumButton(label: 'Continue', onPressed: <next step>), size: WidgetSize.large, safeArea: true)])`. For a stacked
layout on a narrow screen, add `position: StratumBottomActionsPosition.vertical`.

**Key props:** `primaryButton`, `secondaryButton`, `tertiaryButton`, `negativeButton`, `slot`, `position`, `reverse`,
`safeArea`, `size`, `windowSize`, `disabled`, `themeMode`, and `customStyle`, each described above.

**Variants:** `position` (six), each with `reverse` off and on; with a `slot`; with one to four actions; `safeArea` off and on;
enabled and disabled.

**Slots:** `primaryButton`, `secondaryButton`, `tertiaryButton`, `negativeButton`, and `slot` take any widget, none by
default.

**Responsive props:** —

**Accessibility:** The bar adds no screen-reader node of its own while enabled; each action reads as its own button, in
the order it shows on screen. Tab moves through the actions in that on-screen order; a row mirrors under
right-to-left text and a column does not. At large text sizes the actions wrap or stack, so no label is cut off. While `disabled` the content fades, every action refuses input, and one disabled node reads above them. Target
size, contrast, and motion are each action's own.

**Related:** `StratumButton` is the usual action; `StratumIconButton` and `StratumVerticalButton` fit a slot.

**Catalog path:** Control / Buttons / Bottom actions

## Button

**When to use and not:** Run one action named by a short text label, such as "Save", "Continue", or "Delete", where the
label states what will happen. A single recognizable glyph takes `StratumIconButton`; one main action with a menu of
alternatives beside it takes `StratumSplitButton`; an icon over a short label takes `StratumVerticalButton`.

- **`StratumButton`** — add `StratumButton(label: 'Save changes', onPressed: <save the changes>)`. It draws the Figma
  Button: a `StratumButtonStyle` (`filledBrand`, `outline`, `ghost`, `shaded`, `filled`, or `destructive`; default
  `filledBrand`, or the style of the feedback surface it sits in; the one style type every button shares) at one of five
  steps held in code by `StratumButtonMetrics`: `tiny` 24 px high with a 16 px icon and 12 px type, `small` 32 px with a 16 px icon and 12 px type, `medium` 40 px with
  20 px and 14 px, `large` 48 px with 24 px and 16 px, `huge` 56 px with 24 px and 18 px (the Figma HUGE).
  `extraTiny` draws `small`, and `extraHuge` draws `huge`.
  `label` is required and must not be empty; a debug build asserts. `leadingIcon` and `trailingIcon` (an `IconData`, a
  `PhosphorIcons<Weight>` member) draw a glyph before and after the label, `badgeText` draws a small badge after it
  (`badgeIcon`, an `IconData`, draws a glyph before the badge text, hidden from the screen reader, and needs
  `badgeText`), and `shortcut` (a `StratumKeyboardShortcut` a `StratumShortcutScope` above declares; see the keyboard
  shortcuts section of `setup.md`) draws its resolved keys as a subtle small shortcut group after that while the hint
  visibility shows them; the button binds no key, and the scope runs the shortcut. With no `onPressed`, a tap runs the
  shortcut; a shortcut that is off or disabled leaves the button dimmed and inert, and with no `shortcut` either, the
  button keeps its look and is inert. A disabled button refuses the tap, dims its caps, and the keys still run. Padding
  follows the theme's `space` tokens, 14 px above and below at `huge`, and the corner radius the theme's `radius`
  tokens.
- **Width and wrapping:** in a parent that gives no tight width, such as a `Row`, the button is as wide as its content;
  in a parent with a tight width, such as a `SizedBox(width: 320)` or a stretched column, it fills that width with the
  content centered. A label that does not fit the width, or a larger text scale, wraps onto more lines and the button
  grows taller; the label is never cut with an ellipsis, so give a long label room or shorten it.
- **Look and input:** a hovered button draws its style's hover fill and the inner bevel of the theme's `shadow.hover`,
  `shadow.hover-light`, or `shadow.hover-destructive` level its Figma frame binds (none on `ghost`); the brand fill
  binds the strong hover and press tiers. Pressed, disabled, and loading buttons draw no bevel. A tap, Enter, or Space
  runs `onPressed`; a null `onPressed` with no `shortcut` either leaves the button inert, with no hover look and no
  Tab stop. `disabled` (half opacity, no input), `state` (forces the hovered or pressed look for a preview),
  `themeMode`, `size`, and `style` are its other shared parameters.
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

**Key props:** `label`, `semanticLabel`, `style`, `size`, `customWidth`, `customHeight`, `leadingIcon`, `trailingIcon`,
`badgeText`, `badgeIcon`, `shortcut`, `disabled`, `state`, `loading`, `progress`, `themeMode`, `onPressed`,
`customStyle`, and `metrics`, each described above.

**Variants:** `style` (six) at `size` tiny, small, medium, large, and huge; normal, hovered, pressed, disabled, loading, and
progress; with a leading icon, a trailing icon, badge text, and a shortcut.

**Slots:** `leadingIcon`, `trailingIcon`, `badgeText`, `badgeIcon`, and `shortcut` are optional parts, none by default.

**Responsive props:** —

**Accessibility:** One button node reads the name, then the badge text and, after a comma, the key names of its shortcut
while its caps show, with its enabled, disabled, and focused states. Tab reaches it, Enter and Space run it, and the focus ring draws outside the button. The target grows to the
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
  draws the Figma CloseButton: the X glyph in a 40 px box (`size: WidgetSize.medium`, the default) or a 24 px box with
  a 16 px glyph (`size: WidgetSize.tiny`), the steps of `StratumIconButtonMetrics`, in one of
  four `StratumButtonStyle`s, `ghost` (the default), `outline`, `shaded`, or `destructive`; any other style asserts in
  debug builds. The glyph is pale at rest and darker while hovered or pressed, over the style's hover or press fill, and a
  hovered button draws the same inner bevel as `StratumIconButton`; `destructive` keeps its negative glyph in every
  state. A boxed style draws an 8 px space on the leading side (`showLeadingSpace`, default true) and on the trailing
  side when `showTrailingSpace` is true; `ghost` draws none, and both mirror under right-to-left text. A tap, Enter, or
  Space runs `onPressed`; a null `onPressed` leaves the button inert, and the surface it sits in owns Escape.
  `semanticLabel` is required, and an empty one asserts in debug builds. The theme's default size never changes it; of
  the other sizes, `extraTiny` and `small` draw `tiny`, and the larger ones `medium`. A `tiny` close button grows its tap target to the platform minimum, as a `medium` one
  does. `customSize` (logical px, finite and above 0) sets the box side over `size` with the `medium` glyph, `disabled` (half opacity, no input), `state` (forces the hovered or pressed
  look for a preview), `themeMode`, `customStyle` (a `StratumIconButtonCustomStyle`; its `foreground` replaces the
  glyph color), and `metrics` (a `StratumIconButtonMetrics`) are its other parameters. The button shows `semanticLabel`
  as its tooltip with no change from you; `tooltip` (a `String`) shows a text of its own in place of it, read after the
  name, and an empty `tooltip` shows none.

**Short example:** `StratumCloseButton(semanticLabel: 'Close filters', onPressed: <close the filters>)`

**Key props:** `semanticLabel`, `style`, `showLeadingSpace`, `showTrailingSpace`, `tooltip`, `customSize`, `disabled`,
`state`, `themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `style` (four) in the normal, hovered, and pressed states.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name what it
closes, such as "Close filters", since no text shows. Tab reaches it, Enter and Space run it, and the focus ring draws
outside the button; it binds no Escape, and while its tooltip shows the first Escape closes only the tooltip. The target
grows to the platform minimum around the drawn size, and the glyph keeps its side at any text scale. It shows its name,
or `tooltip`, as a tooltip on a pointer rest, keyboard focus, or a long press, even while disabled; a screen reader
reads the name once, then a `tooltip` text. The hover and press change jumps under reduced motion.

**Related:** `StratumIconButton` shares its box and looks; `StratumCloseDrawerButton` collapses a side drawer.

**Catalog path:** Control / Buttons / Close button

## Close drawer button

**When to use and not:** Collapse a side drawer back into the screen edge it came from. A floating panel, sheet, or
overlay takes `StratumCloseButton`.

- **`StratumCloseDrawerButton`** — add `StratumCloseDrawerButton(semanticLabel: 'Collapse filters',
  onPressed: <collapse the drawer>)`. It draws the Figma CloseDrawerButton: a double caret in a 40 px box (the `medium`
  step of `StratumIconButtonMetrics`) in one of three `StratumButtonStyle`s, `ghost` (the default), `outline`, or
  `shaded`; any other style asserts in debug builds. `edge` (a `StratumDrawerEdge`, `start` or `end`, default `end`)
  is the screen edge the drawer collapses into, and the caret points toward it: `end` draws `PhosphorIconsRegular.caretDoubleRight`
  and `start` `caretDoubleLeft`, and both mirror under right-to-left text, so `end` points left there. The glyph keeps the primary
  icon color at rest, hovered, and pressed; hover and press change only the box, over the style's hover or press fill and
  the same inner bevel as `StratumIconButton`. A boxed style draws an 8 px space on the end side; `ghost` draws none. A tap, Enter, or Space runs `onPressed`; a null
  `onPressed` leaves the button inert, and the drawer owns Escape. `semanticLabel` is required, and an empty one asserts
  in debug builds. It takes no `size`; `customSize` (logical px, finite and above 0) sets the box side, `disabled`
  (half opacity, no input), `state` (forces the hovered or pressed look for a preview), `themeMode`, `customStyle` (a
  `StratumIconButtonCustomStyle`), and `metrics` (a `StratumIconButtonMetrics`) are its other parameters. The button
  shows `semanticLabel` as its tooltip with no change from you; `tooltip` (a `String`) shows a text of its own in place
  of it, read after the name, and an empty `tooltip` shows none.

**Short example:** `StratumCloseDrawerButton(semanticLabel: 'Collapse filters', onPressed: <collapse the drawer>)`

**Key props:** `semanticLabel`, `edge`, `tooltip`, `style`, `customSize`, `disabled`, `state`, `themeMode`, `onPressed`,
and `customStyle`, each described above.

**Variants:** `style` (three) and `edge` (two) in the normal, hovered, and pressed states.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name the
drawer, such as "Collapse filters", since no text shows. Tab reaches it, Enter and Space run it, and the focus ring
draws outside the button; it binds no Escape, and while its tooltip shows the first Escape closes only the tooltip. The
target grows to the platform minimum around the drawn size, and the glyph keeps its side at any text scale. It shows its
name, or `tooltip`, as a tooltip on a pointer rest, keyboard focus, or a long press, even while disabled; a screen
reader reads the name once, then a `tooltip` text. The hover and press change jumps under reduced motion.

**Related:** `StratumCloseButton` closes a floating surface; `StratumIconButton` shares its box and looks.

**Catalog path:** Control / Buttons / Close drawer button

## Connect wallet button

**When to use and not:** Start connecting a crypto wallet the app supports, such as MetaMask or Ledger, where the button
shows the wallet's mark and name. An action that is not connecting a wallet takes `StratumButton`; a sign-in with a
social account takes `StratumSocialButton`.

- **`StratumConnectWalletButton`** — add `StratumConnectWalletButton(wallet: StratumWalletBrand.metaMask, onPressed:
  <start the connection>)`. It draws the Figma ConnectWalletButton on the same frame as `StratumSocialButton`: the
  wallet's mark at the leading edge and the label centered in the space after it, in one of three
  `StratumBrandButtonStyle`s (`outline`, the default; `filled`; or `shaded`) at one of four steps held in code by
  `StratumBrandButtonMetrics`: `small` 32 px high with a 20 px mark and a 12 px label, `medium` 40 px with 24 px and 14
  px, `large` 48 px with 24 px and 16 px, and `huge` 56 px with 24 px and 18 px, each with a 6 px gap. A size the four
  lack takes the step its name sits under: `extraTiny` and `tiny` draw `small`, and `extraHuge` draws `huge`. A
  `customHeight` takes the mark, label size, and padding of the largest step at or under it. `wallet` is required: a
  built-in `StratumWalletBrand` (`metaMask`, `coinbaseWallet`, `ledger`, or `walletConnect`) or a record your app
  builds. The button fills a bounded width, so stack several in a column to get one width, and hugs its content in an
  unbounded one, such as a row. A label that does not fit, or a larger text scale, wraps onto more lines and grows the
  button taller; it is never cut with an ellipsis. A tap, Enter, or Space runs `onPressed`; a null `onPressed` disables
  the button: it draws at half opacity, runs nothing, and reads as disabled. `size` (a `WidgetSize`, default the
  theme's), `customHeight` (logical px), `state` (forces the hovered or pressed look for a preview), `themeMode`,
  `customStyle` (a `StratumBrandButtonCustomStyle`: `height`, `markSide`, `padding`, `borderRadius`, `background`,
  `foreground`, `borderColor`), `metrics` (a `StratumBrandButtonMetrics`), and `spinnerMetrics` (a
  `StratumSpinnerMetrics`; the spinner's box stays the mark side) are its other parameters.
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

**Variants:** the four built-in wallets in `style` (three) at `size` small, medium, large, and huge; normal, hovered,
pressed, loading, and disabled; the mark alone with `showLabel: false`.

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
  It draws the Figma DeleteButton: a glyph in an icon button box, the trash can or the cross by `type` (a
  `StratumDeleteButtonType`, `trash` by default, `PhosphorIconsRegular.trash` or `PhosphorIconsRegular.x`); `size` (a
  `WidgetSize`, `tiny` to `huge`) takes that step of `StratumIconButtonMetrics`, and null draws `medium`, 40 px. It
  draws one of four `StratumButtonStyle`s, `ghost` (the default), `outline`, `shaded`, or `destructive`; any other
  style asserts in debug builds. The glyph is pale at rest, and `destructive`
  keeps its negative glyph. While hovered or pressed every style turns destructive: the negative glyph over the
  destructive hover or press fill, its border, and the destructive inner bevel on hover. A boxed style draws an 8 px
  space on the leading side (`showLeadingSpace`, default true) and on the trailing side when `showTrailingSpace` is
  true; `ghost` draws none, and both mirror under right-to-left text. A tap, Enter, or Space runs `onPressed`; a null
  `onPressed` leaves the button inert. The button moves no focus and announces nothing: the screen moves focus to the
  next item, or to the list after the last one, and announces the removal. `semanticLabel` is required, and an empty
  one asserts in debug builds. `customSize` (logical px, finite and above 0) sets the box side and wins over `size`;
  the glyph, padding, and radius take the largest step that fits it, else `tiny`. `disabled`
  (half opacity, no input), `state` (forces the hovered or pressed look for a preview), `themeMode`,
  `customStyle` (a `StratumIconButtonCustomStyle`; its `foreground` replaces the glyph color), and `metrics` (a
  `StratumIconButtonMetrics`) are its other parameters. The button shows `semanticLabel` as its tooltip with no change
  from you; `tooltip` (a `String`) shows a text of its own in place of it, read after the name, and an empty `tooltip`
  shows none.

**Short example:**
`StratumDeleteButton(semanticLabel: 'Delete comment', onPressed: <delete the comment>)`

**Key props:** `semanticLabel`, `type`, `style`, `showLeadingSpace`, `showTrailingSpace`, `tooltip`, `customSize`,
`disabled`, `state`, `themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `type` (two) and `style` (four) in the normal, hovered, and pressed states.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name the item
it deletes, such as "Delete comment", since no text shows. Tab reaches it, Enter and Space run it, and the focus ring
draws outside the button. Follow the delete with an Undo or a confirmation when the item cannot be recreated easily.
The target grows to the platform minimum around the drawn size, and the glyph keeps its side at any text scale. It
shows its name, or `tooltip`, as a tooltip on a pointer rest, keyboard focus, or a long press, even while disabled; a
screen reader reads the name once, then a `tooltip` text. The hover and press change jumps under reduced motion.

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
  parameters. The button shows `semanticLabel` as its tooltip with no change from you; `tooltip` (a `String`) shows a
  text of its own in place of it, read after the name, and an empty `tooltip` shows none.

**Short example:**
`StratumEmojiButton(emoji: '👍', semanticLabel: 'React with thumbs up', onPressed: <send the reaction>)`

**Key props:** `emoji`, `semanticLabel`, `style`, `size`, `customSize`, `disabled`, `state`, `loading`, `progress`,
`tooltip`, `themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `style` (three) at `size` small, medium, and large; normal, hovered, pressed, disabled, loading, and
progress.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states, and the emoji
adds no node: name the reaction, since the emoji is hidden from a screen reader. Tab reaches it, Enter and Space run
it, and the focus ring draws outside the button. The target grows to the platform minimum around the drawn size. While
`loading` it reads the name, then the loading label, or the percent while `progress` shows, and ignores taps and keys.
It shows its name, or `tooltip`, as a tooltip on a pointer rest, keyboard focus, or a long press, even while disabled or
loading; a screen reader reads the name once, then a `tooltip` text. The hover and press change jumps under reduced
motion, and the spinner stops on a still frame.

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
  glyph color), and `metrics` (a `StratumIconButtonMetrics`) are its other parameters. The button shows
  `semanticLabel`, never the count, as its tooltip with no change from you; `tooltip` (a `String`) shows a text of its
  own in place of it, read after the name, and an empty `tooltip` shows none. The button opens nothing itself:
  `onPressed` show the filter panel.

**Short example:**
`StratumFilterButton(semanticLabel: 'Filters', count: 3, onPressed: <show the filter panel>)`

**Key props:** `semanticLabel`, `count`, `style`, `size`, `customSize`, `showLeadingSpace`, `showTrailingSpace`,
`tooltip`, `disabled`, `state`, `themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `style` (three) at `size` small, medium, and large, with and without a count; normal, hovered, pressed,
and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states, and a `count`
above 0 as its value; the counter adds no node, and the glyph adds none. Name the panel, such as "Filters"; the number
reaches the screen reader as the value, so leave it out of the label. Tab reaches it, Enter and Space run it, and the
focus ring draws outside the button. The target grows to the platform minimum around the drawn size, and the glyph and
counter keep their size at any text scale. It shows its name, or `tooltip`, never the count, as a tooltip on a pointer
rest, keyboard focus, or a long press, even while disabled; a screen reader reads the name, then the count, with the
tooltip open. The hover and press change jumps under reduced motion.

**Related:** `StratumSortButton` shares its body; `StratumIconButton` shares its box and looks; `StratumCounter` draws
the count.

**Catalog path:** Control / Buttons / Filter button

## Icon button

**When to use and not:** Run one action shown by a glyph alone, for a dense surface where text would crowd it, such as
edit, delete, share, or favorite in a toolbar, a table row, or a card. The main action of a screen, or a glyph that
could be misread, takes `StratumButton`.

- **`StratumIconButton`** — add `StratumIconButton(icon: PhosphorIconsRegular.trash, semanticLabel: 'Delete comment',
  onPressed: <delete the comment>)`. It draws the Figma IconButton: a `StratumButtonStyle` (`filledBrand`, `outline`,
  `ghost`, `shaded`, `filled`, or `destructive`; default `filledBrand`, the one style type every button shares) at one of five steps held in code by
  `StratumIconButtonMetrics`: `tiny` 24 px with a 16 px glyph, `small` 32 px with 16 px, `medium` 40 px with 20 px,
  `large` 48 px with 24 px, `huge` 56 px with 28 px (the Figma HUGE). A size the five lack takes its nearest step,
  the smaller one on a tie, so `extraTiny` draws `tiny` and `extraHuge` draws `huge`. A `tiny` or `extraTiny` button
  with no `customSize` has that 24 px box as its tap target, below the platform minimum: use it only for a row whose
  action also shows at full size elsewhere. A box that `customStyle` or `metrics` draws under 24 px keeps the platform target. A hovered button draws its style's hover fill and the inner bevel of the theme's `shadow.hover`, `shadow.hover-light`, or
  `shadow.hover-destructive` level its Figma frame binds (none on `ghost`), so a theme restyles the bevel; pressed, disabled, and
  loading buttons draw no bevel. A tap, Enter, or Space runs `onPressed`; a null
  `onPressed` leaves the button inert. `icon` (an `IconData`, a `PhosphorIcons<Weight>` member) and `semanticLabel` are
  required; an empty `semanticLabel` asserts in debug builds. `size` (a `WidgetSize`, default the theme's),
  `customSize` (sets both `customWidth` and `customHeight`: logical px, finite and above 0; the button draws that square side, with the
  glyph and radius of the largest step whose side fits it, else `tiny`, and that step's padding, which drops to 0
  below the smallest step's side; the box never draws smaller than its glyph, so a `customSize` under it grows to it;
  `customStyle.side` wins over it, and it wins over `size`; the tap area still grows to the platform minimum),
  `disabled` (half opacity, no input), `state` (forces the hovered or pressed look for a preview), `loading`,
  `loadingLabel`, `themeMode` (a `ThemeMode`; forces the light or dark look, hover and press overlay included, over the
  app's, null follows it), `progress`, `tooltip`, `customStyle`, `metrics`, `spinnerMetrics`, and `progressBarMetrics`
  are its other parameters. The button shows `semanticLabel` as its tooltip with no change from you; `tooltip` (a
  `String`) shows a text of its own in place of it, read after the name, and an empty `tooltip` shows none. The corner
  radius of every step and the padding of the `tiny`, `small`, `medium`, and `large` steps follow the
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

**Short example:** `StratumIconButton(icon: PhosphorIconsRegular.trash, semanticLabel: 'Delete comment', onPressed: <delete the comment>)`

**Key props:** `icon`, `semanticLabel`, `style`, `size`, `customSize`, `disabled`, `state`, `loading`, `progress`,
`tooltip`, `themeMode`, `onPressed`, and `customStyle`, each described above.

Inside a `MediaGround`, a button with no opaque fill, and every `shaded` one, takes the look of the picture under it;
a `customStyle` color wins, and an opaque `customStyle.background` takes none of the look.

**Variants:** `style` (six) at `size` small, medium, large, and huge; normal, hovered, pressed, disabled, loading, and progress.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name the
exact action, since no text shows. Tab reaches it, Enter and Space run it, and the focus ring draws outside the
button. The target grows to the platform minimum around the drawn size, and the glyph keeps its side at any text
scale. While `loading` it reads the name, then the built-in loading label, or the percent while `progress` shows, and
ignores taps and keys. It shows its name, or `tooltip`, as a tooltip on a pointer rest, keyboard focus, or a long
press, even while disabled or loading; a screen reader reads the name once, then a `tooltip` text. The hover and press
change jumps under reduced motion, and the spinner stops on a still frame.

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
  `showEscHint` (default true) lets a host hide the hint: false draws the X on every platform, for a surface that binds
  no Escape.
  A tap, Enter, or Space runs `onPressed`; a null `onPressed` leaves the button inert, and the dialog owns Escape, so
  the hint binds no key. `semanticLabel` is required, and an empty one, or an empty `escLabel`, asserts in debug builds.
  `customSize` (logical px, finite and above 0) sets the box side, `disabled` (half opacity, no input), `state` (forces
  the hovered or pressed look for a preview), `themeMode`, `customStyle` (a `StratumModalCloseButtonCustomStyle`; its
  `foreground` replaces the glyph and the ESC text color), and `metrics` (a `StratumModalCloseButtonMetrics`) are its
  other parameters. The button shows `semanticLabel` as its tooltip with no change from you; `tooltip` (a `String`)
  shows a text of its own in place of it, read after the name, and an empty `tooltip` shows none.

**Short example:** `StratumModalCloseButton(semanticLabel: 'Close settings', onPressed: <close the dialog>)`

**Key props:** `semanticLabel`, `escLabel`, `tooltip`, `showEscHint`, `size`, `customSize`, `disabled`, `state`,
`themeMode`, `onPressed`, and `customStyle`, each described above.

Inside a `MediaGround`, the button takes the look of the picture under it; a `customStyle` color wins, and
an opaque `customStyle.background` takes none of the look.

**Variants:** `size` (two) in the normal, hovered, and pressed states, with the X or the ESC text by platform.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states: name the
dialog, such as "Close settings", since no text shows. Tab reaches it, Enter and Space run it, and the focus ring
draws outside the button; it binds no Escape, and while its tooltip shows the first Escape closes only the tooltip. The
target grows to the platform minimum around the drawn size, and the glyph and the ESC text keep their size at any text
scale. The glyph meets 3:1 against the page in the four bundled themes. It shows its name, or `tooltip`, as a tooltip
on a pointer rest, keyboard focus, or a long press, even while disabled; the ESC text adds no node. The hover and press
change jumps under reduced motion.

**Related:** `StratumCloseButton` closes a sheet or an overlay; `StratumIconButton` shares its frame.

**Catalog path:** Control / Buttons / Modal close button

## Reorder handle

**When to use and not:** Move an item of a `ReorderableListViewLayout` by a drag or by one tap, so the list needs no
drag (WCAG 2.5.7). Place one in each item. Outside a list item it asserts in debug builds; a list of plain move
buttons the app builds itself takes `StratumIconButton`.

- **`StratumReorderHandle`** — add `const StratumReorderHandle()` in each item the list builds. It draws a
  `StratumIconButton` on the `dotsSixVertical` glyph and reads the item's moves from the list, so it needs no index.
  A press of any pointer, a mouse included, that moves past the touch slop lifts the item, closes its open menu, and
  drags it as a long press does, firing `onReorderStart` and `onReorderEnd`; a touch press held first still drags, as
  the handle shows its name as a tooltip only on a pointer rest or keyboard focus. A tap, Enter, or Space opens a
  `StratumPopupMenu` of the item's valid moves among "Move to the start", the one-slot move toward the start and toward the end, and "Move to the end", named as the list's screen-reader
  actions (up and down in a vertical list, flipped by `reverse`; left and right in a horizontal one, by the text
  direction). A move past an end is hidden. A pick moves the item as the screen-reader action does, reports it through
  `onReorderItem`, closes the menu, and returns focus to the handle; Esc or a tap outside closes it with no move. The
  handle reads disabled, opens no menu, and starts no drag while `disabled` or while the list holds one item, and the
  open menu closes when the list falls to one item. `semanticLabel` (a `String`; null takes the built-in reorder
  label, "Reorder" or "จัดลำดับ"; empty asserts in debug builds), `style` (a `StratumButtonStyle`, default `ghost`),
  `size`, `customSize`, `disabled`, `themeMode`, `customStyle` (a `StratumIconButtonCustomStyle`), and `metrics` (a
  `StratumIconButtonMetrics`) forward to the icon button. By default it draws Figma's narrow box, the step's height and
  the glyph plus 2 px each side (16 x 24 tiny, 20 x 32 small, 24 x 40 medium, 28 x 48 large, 32 x 56 huge), and takes
  only that box in the item; a `customSize`, `customStyle` side, or `metrics` draws a square box instead. Its tap area
  grows past the box to the platform minimum without taking layout room, so give the item that room beside the
  handle.

**Short example:** `const StratumReorderHandle()`

**Key props:** `semanticLabel`, `style`, `size`, `customSize`, `disabled`, `themeMode`, `customStyle`, and `metrics`,
each described above.

**Variants:** `style` (six) at `size` small, medium, large, and huge; enabled and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node inside the row reads `semanticLabel` or the built-in reorder label with its
enabled or disabled state; it never joins the row's node. Tab reaches it in the row's reading order, Enter and Space
open the menu, and the icon button's focus ring draws. A mouse on it shows the grab cursor on every platform, and the
forbidden cursor while disabled. The tap area grows past the box to the platform minimum, the hover fill and focus ring
hug the box, and the glyph keeps its side at any text scale. A pick jumps the item to its new slot and the list speaks the move.

**Related:** `ReorderableListViewLayout` (Layout) moves the item; `StratumIconButton` draws it; `StratumPopupMenu`
shows the moves.

**Catalog path:** Control / Buttons / Reorder handle

## Social button

**When to use and not:** Start a sign-in or sign-up with a social account the app supports, such as Google or Apple,
where the button shows the provider's mark and name. An action that is not authentication takes `StratumButton`.

- **`StratumSocialButton`** — add `StratumSocialButton(brand: StratumSocialBrand.google, onPressed: <start the
  sign-in>)`. It draws the Figma SocialButton: the provider's mark at the leading edge and the label centered in the
  space after it, in one of three `StratumBrandButtonStyle`s (`outline`, the default; `filled`; or `shaded`) at one of
  four steps held in code by `StratumBrandButtonMetrics`: `small` 32 px high with a 20 px mark and a 12 px label,
  `medium` 40 px with 24 px and 14 px, `large` 48 px with 24 px and 16 px, and `huge` 56 px with 24 px and 18 px, each
  with a 6 px gap. A size the four lack takes the step its name sits under: `extraTiny` and `tiny` draw `small`, and
  `extraHuge` draws `huge`. A `customHeight` takes the mark, label size, and padding of the largest step at or under it.
  `brand` is required: a built-in `StratumSocialBrand` (`google`, `x`, `facebook`, `apple`, `gitHub`, `microsoft`, or
  `line`) or a record your app builds. The button fills a bounded width, so stack several in a column to get one width,
  and hugs its content in an unbounded one, such as a row. A label that does not fit, or a larger text scale, wraps onto
  more lines and grows the button taller; it is never cut with an ellipsis. A tap, Enter, or Space runs `onPressed`; a
  null `onPressed` disables the button: it draws at half opacity, runs nothing, and reads as disabled. `size` (a
  `WidgetSize`, default the theme's), `customHeight` (logical px), `state` (forces the hovered or pressed look for a
  preview), `themeMode`, `customStyle` (a `StratumBrandButtonCustomStyle`: `height`, `markSide`, `padding`,
  `borderRadius`, `background`, `foreground`, `borderColor`), `metrics` (a `StratumBrandButtonMetrics`), and
  `spinnerMetrics` (a `StratumSpinnerMetrics`; the spinner's box stays the mark side) are its other parameters.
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

**Variants:** the seven built-in providers in `style` (three) at `size` small, medium, large, and huge; normal, hovered,
pressed, loading, and disabled; the mark alone with `showTitle: false`.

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
  parameters. The button shows `semanticLabel`, never the count, as its tooltip with no change from you; `tooltip` (a
  `String`) shows a text of its own in place of it, read after the name, and an empty `tooltip` shows none. The button
  opens nothing itself: `onPressed` show the sort options.

**Short example:**
`StratumSortButton(semanticLabel: 'Sort, newest first', count: 3, onPressed: <show the sort options>)`

**Key props:** `semanticLabel`, `count`, `style`, `size`, `customSize`, `showLeadingSpace`, `showTrailingSpace`,
`tooltip`, `disabled`, `state`, `themeMode`, `onPressed`, and `customStyle`, each described above.

**Variants:** `style` (three) at `size` small, medium, and large, with and without a count; normal, hovered, pressed,
and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads `semanticLabel` with its enabled, disabled, and focused states, and a `count`
above 0 as its value; the counter adds no node, and the glyph adds none. Name the current order, such as "Sort, newest
first", since the marker alone does not say which order is on. Tab reaches it, Enter and Space run it, and the focus
ring draws outside the button. The target grows to the platform minimum around the drawn size, and the glyph and
counter keep their size at any text scale. It shows its name, or `tooltip`, never the count, as a tooltip on a pointer
rest, keyboard focus, or a long press, even while disabled; a screen reader reads the name, then the count, with the
tooltip open. The hover and press change jumps under reduced motion.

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
  required and must not be empty; a debug build asserts. `leadingIcon` and `trailingIcon` (a `PhosphorIcons<Weight>` member)
  draw a glyph before and after the label and `badgeText` a small badge after it, all in the main part; `badgeIcon`
  (an `IconData`) draws a glyph before the badge text, hidden from the screen reader, and needs `badgeText`. The package
  opens no menu: `onMenuPressed` hands you the caret's activation and you show your own.
- **Two parts:** each part has its own hover and press look (the hover fill and inner bevel of the style, drawn on
  that part alone), focus ring, and Tab stop. A tap, click, Enter, or Space on the main part runs `onPressed`; the
  same on the caret, or Down Arrow while the caret has focus, runs `onMenuPressed`; Down Arrow on the main part runs
  neither. A null `onPressed` leaves the main part inert and a null `onMenuPressed` the caret: the inert part keeps its
  look, shows no hover or press, takes no Tab stop, and reads as no button, while the other part keeps working. The
  `state` parameter forces the hovered or pressed look on the main part for a preview.
- **Width and wrapping:** in a parent that gives no tight width the button is as wide as its parts; in a tight width
  the main part fills what the caret part leaves, its content centered. A label that does not fit, or a larger text
  scale, wraps onto more lines between words and both parts grow taller. In a width too narrow for the caret's full
  tap target and the longest word, the caret keeps the platform tap target (48 x 48 on Android, 44 x 44 on iOS) and
  the main label shows one line cut with an ellipsis; a screen reader still reads the whole label.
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

**Key props:** `label`, `menuLabel`, `semanticLabel`, `style`, `size`, `customWidth`, `customHeight`, `leadingIcon`,
`trailingIcon`, `badgeText`, `badgeIcon`, `disabled`, `state`, `loading`, `progress`, `themeMode`, `onPressed`,
`onMenuPressed`, `customStyle`, and `metrics`, each described above.

**Variants:** `style` (six) at `size` small, medium, large, and huge; normal, hovered, pressed, disabled, loading, and
progress; with a leading icon, a trailing icon, and badge text.

**Slots:** `leadingIcon`, `trailingIcon`, `badgeText`, and `badgeIcon` are optional parts, none by default.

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
- **Tooltip:** the button shows the label, never the mode, as its tooltip with no change from you; `tooltip` (a
  `String`) shows a text of its own in place of it, read after the name, and an empty `tooltip` shows none.

**Short example:**
`StatefulBuilder(builder: (context, setState) => StratumThemeToggleButton(mode: mode, onChanged: (next) =>
setState(() => mode = next)))`

**Key props:** `mode`, `onChanged`, `semanticLabel`, `lightModeLabel`, `darkModeLabel`, `systemModeLabel`, `tooltip`,
`style`, `size`, `customSize`, `disabled`, `state`, `themeMode`, `customStyle`, and `metrics`, each described above.

**Variants:** `style` (three) at `size` small, medium, and large, in each of the three modes; normal, hovered, pressed,
and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One button node reads the label and the current mode name as its value, with its enabled, disabled,
and focused states; the glyph adds no node. Each mode shows by the shape of its glyph, never by color alone. Tab
reaches it, Enter and Space change the mode, and the focus ring draws outside the button; it binds no Escape, and while
its tooltip shows the first Escape closes only the tooltip. The target grows to the platform minimum around the drawn
size, and the glyph keeps its size at any text scale. It shows its name, never the mode, or `tooltip`, as a tooltip on a
pointer rest, keyboard focus, or a long press, even while disabled; a screen reader reads the name once, with the mode as
its value, and a `tooltip` text after it.

**Related:** `StratumIconButton` shares its box and looks; a toggle, not yet built, takes a choice between two modes.

**Catalog path:** Control / Buttons / Theme toggle button

## Vertical button

**When to use and not:** Run one action named by one or two short words under an icon that shows what it is about, as in
a tab bar, an action grid, or a toolbar of equal choices. A text label alone takes `StratumButton`; a single glyph with
no text takes `StratumIconButton`; one main action with alternatives beside it takes `StratumSplitButton`.

- **`StratumVerticalButton`** — add `StratumVerticalButton(icon: PhosphorIconsRegular.users, label: 'Members', onPressed: <open
  the members>)`. It draws the Figma VerticalButton: an `icon` (a `PhosphorIcons<Weight>` member) above a `label` in a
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

**Short example:** `StratumVerticalButton(icon: PhosphorIconsRegular.users, label: 'Members', onPressed: <open the members>)`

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

## Checkbox

**When to use and not:** Tick one option on, off, or partly on where the row itself names the option and no text label
shows, such as a table cell, a data grid, or a toolbar row. An option that needs a visible label takes
`StratumLeftCheckbox` or `StratumRightCheckbox`; several options that answer one question take
`StratumCheckboxGroup`, and a setting that applies at once takes `StratumToggle`.

- **`StratumCheckbox`** — add `StratumCheckbox(value: selected, semanticLabel: 'Select Invoice 42', onChanged:
  (value) { <store the value> })`. It draws the Figma Checkbox: a `StratumFieldStyle` (`outline`, a page-colored
  fill with a visible border while unchecked and a solid brand fill when checked, or `shaded`, a translucent shaded fill
  with a faint border in every state and a solid neutral fill when checked; default `outline`) at one of three steps held in code by `StratumCheckboxMetrics`: `small` a 12 px box, `medium` 16 px,
  `large` 20 px, each with its own checkmark and dash. A size the three lack takes its nearest step, so `tiny` draws
  `small` and `huge` draws `large`; a null `size` takes the theme's default size. `value` and `onChanged` are required:
  `value` is `true` (checkmark), `false` (empty), or `null` (the mixed dash; only you set `null`). A tap, Enter, or
  Space calls `onChanged` once with `true` from `false` or `null`, and with `false` from `true`; the box never changes
  its own value, so rebuild it with the new one. A null `onChanged` leaves the box read-only: it draws the disabled look,
  takes no input and no Tab stop, and reads as not enabled. `semanticLabel` names the option for a screen reader; a null
  or empty one asserts in debug builds. `feedbackState` set to `FeedbackState.negative` draws the negative look, a red
  border or fill, and any other value draws the normal look. `customSize` (logical px, finite and above 0) draws that
  square box, with the marks of the largest step whose box fits it, else `small`; it wins over `size`. `disabled`
  draws the Figma disabled look, which fades the box itself and takes no further dimming, and refuses input and the Tab
  stop. Under a disabled ancestor that fades its subtree, the box draws its normal look under that one fade. `state`
  forces the hovered or pressed look for a preview, `themeMode` forces the light or dark look, and `metrics` (a
  `StratumCheckboxMetrics`, from `StratumCheckboxMetrics.of(size)` and `copyWith`) sets this box's own `side`,
  `markWidth`, `markHeight`, and `mixedLength` over its step's. `customStyle` (a `StratumCheckboxCustomStyle`) sets this
  box's own `background` fill, `borderColor`, and `markColor` (the checkmark and the dash) over the theme's; a set color
  replaces the themed one in every state, a hover or press tints a set `background`, and a set `borderColor` draws a
  border even where the look draws none. The corner radius and the border widths follow the
  theme's `radius` and `border` tokens. The drawn box keeps its size, while the tap area grows to the platform minimum
  around it: 44 px on iOS, 48 px on Android, and 24 px on desktop and the web. A mouse over the box shows the cursor a
  tap surface shows, and over a disabled or read-only box the forbidden cursor.

**Short example:** `StratumCheckbox(value: selected, semanticLabel: 'Select Invoice 42', onChanged: (value) { <store the value> })`

**Key props:** `value`, `semanticLabel`, `style`, `feedbackState`, `size`, `customSize`, `disabled`, `state`,
`themeMode`, `onChanged`, `customStyle`, and `metrics`, each described above.

**Variants:** `style` (two) at `size` small, medium, and large; unchecked, checked, and mixed; normal, hovered,
pressed, negative, and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads `semanticLabel` with checked, unchecked, or mixed, and its enabled, disabled, and
focused states: name the option, since no text shows. Tab reaches it, Space and Enter toggle it, and the focus ring
draws outside the box on keyboard focus only. The checkmark and the dash show the value by shape, and the negative look
adds a thicker border. The target grows to the platform minimum around the drawn box, which keeps its size at any text
scale. Under reduced motion the change shows its end look at once.

**Related:** `StratumInkWell` is its tap surface; `StratumFocusBorder` draws its ring; `StratumLeftCheckbox` and
`StratumRightCheckbox` put a label beside it.

**Catalog path:** Control / Checkbox

## Left checkbox

**When to use and not:** Tick one option in a form, read box first, with a visible label and room for a description and
an error message. The label leading and the box at the row end, as in a settings list, takes `StratumRightCheckbox`; a
row that sits in a table cell with its option named elsewhere takes `StratumCheckbox`.

- **`StratumLeftCheckbox`** — add `StratumLeftCheckbox(value: accepted, label: 'Accept the terms', onChanged: (value)
  { <store the value> })`. It draws the Figma LeftCheckbox: a `StratumCheckbox`, then the `label` with an optional
  `helperText` and `errorText` under it. `value` is `true`, `false`, or `null` (mixed; only you set `null`), and
  `onChanged` gets `true` from `false` or `null` and `false` from `true`; a null `onChanged` leaves the row read-only:
  it draws the disabled look, takes no input and no Tab stop, and reads as not enabled. A null `helperText` or
  `errorText` shows no line, and an empty one asserts in debug builds; a non-null `errorText` shows its line with a
  warning glyph and draws the box in its negative look, as `feedbackState` set to `FeedbackState.negative` does without
  the line. `showSplit` (default `false`) draws a vertical line between the box and the text and makes the row two
  targets: the box side calls `onChanged` and the content side (label, helper) calls `onContentPressed`, which must then
  be non-null (a debug build asserts), each with its own Tab stop, hover and press look, and screen reader node (the
  content side reads as a button named by the label, each side with the helper and error as its hint); `disabled`
  blocks both sides, and a null `onChanged` blocks the box side only. `style` (a
  `StratumFieldStyle`) left null takes `outline` and `size` (a `WidgetSize`) left null takes the nearest group's, else the
  theme's default size, as `StratumCheckbox` does; the box keeps the three steps of `StratumCheckbox`, and the label takes the 14 px medium text at `large` and `medium` and the
  12 px one at `small`. The row fills the width its parent gives, wraps its label, helper, and error at any text scale,
  and keeps the box on the first label line. With `showSplit` false the whole row is one target: a tap on the label, the
  helper, or the box, and Enter or Space on its one Tab stop, calls `onChanged` once, and the focus ring surrounds the
  row. `disabled`,
  `state`, `themeMode`, and `customStyle` (a `StratumCheckboxCustomStyle`) work as on `StratumCheckbox`; the row takes
  no `customSize` or `metrics`.

**Short example:** `StratumLeftCheckbox(value: accepted, label: 'Accept the terms', onChanged: (value) { <store the value> })`

**Key props:** `value`, `label`, `helperText`, `errorText`, `showSplit`, `feedbackState`, `style`, `size`, `state`,
`disabled`, `themeMode`, `onChanged`, `onContentPressed`, and `customStyle`, each described above.

**Variants:** `style` (two) at `size` small, medium, and large; unchecked, checked, and mixed; normal, hovered,
pressed, negative with an error line, and disabled; with and without a helper and a split.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads `label` as its name, with checked, unchecked, or mixed, and its enabled and focused
states, then `helperText` and `errorText` as its hint; the label reads once. Tab reaches the row, Space and Enter toggle
it, and the ring shows on keyboard focus only. The error adds a warning glyph and text to the red look. Text wraps at
any text scale; the drawn box keeps its size, and the row is a target of at least the platform minimum. Left to right
and right to left mirror the row; the checkmark does not mirror. Under reduced motion the change shows its end look at
once.

**Related:** `StratumCheckbox` is its box; `StratumInkWell` is its tap surface; `StratumDivider` draws the split.

**Catalog path:** Control / Left checkbox

## Right checkbox

**When to use and not:** Tick one option in a settings panel or preference list that leads with labels and lines up its
controls at the row end. A form that reads box first takes `StratumLeftCheckbox`; a table cell that names the option
elsewhere takes `StratumCheckbox`.

- **`StratumRightCheckbox`** — add `StratumRightCheckbox(value: notify, label: 'Notify me', onChanged: (value) {
  <store the value> })`. It takes every prop of `StratumLeftCheckbox` and draws the Figma RightCheckbox: the `label`
  with its optional `helperText` and `errorText` first, then the `StratumCheckbox` at the row end; `showSplit` draws
  the vertical line between the text and the box. The box sits at the end in both text directions, so the row mirrors
  in right to left.

**Short example:** `StratumRightCheckbox(value: notify, label: 'Notify me', onChanged: (value) { <store the value> })`

**Key props:** `value`, `label`, `helperText`, `errorText`, `showSplit`, `feedbackState`, `style`, `size`, `state`,
`disabled`, `themeMode`, `onChanged`, `onContentPressed`, and `customStyle`, as on `StratumLeftCheckbox`.

**Variants:** as `StratumLeftCheckbox`, with the box last.

**Slots:** —

**Responsive props:** —

**Accessibility:** As `StratumLeftCheckbox`: one node reads `label` once with the checked state, then the helper and
error; with `showSplit` false the whole row is one target and one Tab stop, and with it the box side and the
content side are each their own target and Tab stop, as on `StratumLeftCheckbox`.

**Related:** `StratumCheckbox` is its box; `StratumInkWell` is its tap surface.

**Catalog path:** Control / Right checkbox

## Checkbox card

**When to use and not:** Tick any of two to six options that need equal weight, each with its own icon, title, and short
description, such as plans or add-ons. A label alone takes `StratumLeftCheckbox`; a compact grid of short options takes
`StratumCheckboxTile`.

- **`StratumCheckboxCard`** — add `StratumCheckboxCard(value: picked, label: 'Business plan', helperText: 'Shared
  folders and a team billing page', icon: <an icon widget>, onChanged: (value) { <store the value> })`. It draws the
  Figma CheckboxCard: a bordered box holding the optional `icon`, the `label` with an optional `helperText` and
  `errorText` under it, and a `StratumCheckbox` at the end. `value` is a `bool` (no mixed) and `onChanged` gets the
  opposite of it; a null `onChanged` leaves the card read-only: it draws the disabled look, takes no input and no Tab
  stop, and reads as not enabled. A null `icon`, `helperText`, or `errorText` shows nothing, and an empty text asserts
  in debug builds. A ticked card draws a thicker border; a non-null `errorText` shows its line with a warning glyph and
  draws the checkbox, and a ticked card's border, in the negative look, as `feedbackState` set to
  `FeedbackState.negative` does without the line. `showSplit` (default `false`) draws a vertical line between the text
  and the checkbox and makes the card two targets: the checkbox side calls `onChanged` and the content side (icon,
  label, helper) calls `onContentPressed`, which must then be non-null (a debug build asserts), each with its own Tab
  stop, hover and press look, and screen reader node; `disabled` blocks both sides, and a null `onChanged` blocks the
  checkbox side only. `style` (a `StratumFieldStyle`) left null takes the nearest group's, else `outline`; `size` left
  null takes the nearest group's, else the theme's default size, and picks the label's text size (14 px at `medium`
  and above, 12 px below) while the checkbox stays at its medium step. The card fills the width its parent gives and
  wraps its text at any text scale. With `showSplit` false the whole card is one target: a tap anywhere on it, and
  Enter or Space on its one Tab stop, calls `onChanged` once, and the focus ring surrounds the card. `disabled`,
  `state`, `themeMode`, and `customStyle` (a `StratumCheckboxCustomStyle`, for the checkbox) work as on
  `StratumCheckbox`; the card takes no `customSize`.

**Short example:** `StratumCheckboxCard(value: picked, label: 'Business plan', onChanged: (value) { <store the value> })`

**Key props:** `value`, `label`, `helperText`, `errorText`, `icon`, `showSplit`, `feedbackState`, `style`, `size`,
`state`, `disabled`, `themeMode`, `onChanged`, `onContentPressed`, and `customStyle`, each described above.

**Variants:** `style` (two); unticked and ticked; normal, hovered, pressed, negative with an error line, and disabled;
with and without an icon, a helper, and a split.

**Slots:** `icon`.

**Responsive props:** —

**Accessibility:** One node reads `label` as its name, with checked or unchecked and its enabled and focused states,
then `helperText` and `errorText` as its hint; the icon reads nothing. Tab reaches the card, Space and Enter toggle it,
and the ring shows on keyboard focus only. A ticked card shows its checkmark and thicker border, and the error adds a
warning glyph and text to the red look. With `showSplit` the checkbox side reads as above and the content side as a
button named by `label`, each its own Tab stop. Text wraps at any text scale, and the card is a target of at least the
platform minimum. Under reduced motion the change shows its end look at once.
A negative feedbackState alone changes only color; give the reason in words nearby, such as the group's error text (StratumCheckboxGroup.groupErrorText).

**Related:** `StratumCheckbox` is its box; `StratumInkWell` is its tap surface; `StratumDivider` draws the split.

**Catalog path:** Control / Checkbox card

## Checkbox tile

**When to use and not:** Tick several short options laid out in a grid, each told apart at a glance by its label and
an optional icon, such as features, tags, or categories. An option that needs a description takes
`StratumCheckboxCard`; a vertical list takes `StratumLeftCheckbox`.

- **`StratumCheckboxTile`** — add `StratumCheckboxTile(value: picked, label: 'Wi-Fi', icon: <an icon widget>, onChanged:
  (value) { <store the value> })`. It draws the Figma CheckboxTile: a bordered tile with the optional `icon` over the
  centered `label`. A ticked tile draws a thicker border and a `StratumCheckbox` badge in its top end corner; an
  unticked one shows no badge but still reads its label and unchecked state. `value` is a `bool` and `onChanged` gets
  the opposite of it; a null `onChanged` leaves the tile read-only, as on the card. A tile has no helper or error line:
  `feedbackState` set to `FeedbackState.negative` draws the negative border and badge, ticked or not. A null `icon`
  shows none. The tile is square, 96 px per side as Figma draws it or `customSize` (logical px, at least 68, or with an
  `icon` the height of its content, 96 at the default spacing, so a debug build asserts below it; one value sets both
  sides), never stretches to its parent's width, and grows taller only when its label cannot fit, so no text clips.
  `style`, `size` (the label's text size), `state`, `disabled`, `themeMode`, `onChanged`, and `customStyle` work as on
  `StratumCheckboxCard`.

**Short example:** `StratumCheckboxTile(value: picked, label: 'Wi-Fi', onChanged: (value) { <store the value> })`

**Key props:** `value`, `label`, `icon`, `feedbackState`, `style`, `size`, `customSize`, `state`, `disabled`,
`themeMode`, `onChanged`, and `customStyle`, each described above.

**Variants:** `style` (two); unticked and ticked; normal, hovered, pressed, negative, and disabled; with and without an
icon.

**Slots:** `icon`.

**Responsive props:** —

**Accessibility:** As `StratumCheckboxCard`: one node reads `label` once with the checked state, whether or not the
badge shows; the whole tile is one target and one Tab stop. A ticked tile shows its badge and thicker border, never
color alone.
A negative feedbackState alone changes only color; give the reason in words nearby, such as the group's error text (StratumCheckboxGroup.groupErrorText).

**Related:** `StratumCheckbox` is its badge; `StratumInkWell` is its tap surface.

**Catalog path:** Control / Checkbox tile

## Checkbox group

**When to use and not:** Two or more options answer one question, such as "Select all that apply", under one label, one
hint, and one error. A single option takes `StratumLeftCheckbox`; options of which only one may be picked take radios;
settings that apply the moment they are switched take `StratumToggleGroup`.

- **`StratumCheckboxGroup`** — add `StratumCheckboxGroup(groupLabel: 'Select all that apply', children: [<checkbox
  rows>])`. It draws the Figma CheckboxGroup: the `groupLabel`, an optional `groupHelperText`, and an optional
  `groupErrorText` with a warning glyph, then the `children` in a column. A child is any checkbox row, a
  `StratumLeftCheckbox`, `StratumRightCheckbox`, `StratumCheckboxCard`, or `StratumCheckboxTile`, in any mix, and each
  keeps its own `value` and `onChanged`: the group holds no value. A null `groupHelperText` or `groupErrorText` shows
  no line, and an empty text asserts in debug builds; the error line sits under the hint and above the rows, and the
  rows keep their own look under it. `style` (a `StratumFieldStyle`) and `size` are the default of each child row that
  leaves its own null, and a row that sets its own keeps it; `size` also picks the text of the group's own texts (14 px
  at `medium` and above, 12 px below), and left null takes the theme's default size. `disabled` disables every child
  row: none takes input or a Tab stop, and each draws its own disabled look. The group fills the width its parent gives,
  takes the height of its content, and wraps its texts at any text scale; a run of `StratumCheckboxTile` children lies
  side by side and wraps to the next line when a line is full, while every other row keeps the column, in child order
  (a tile wrapped in another widget is not found and takes a line of its own); it takes no `customSize`.

**Short example:** `StratumCheckboxGroup(groupLabel: 'Select all that apply', children: [StratumLeftCheckbox(value: email,
label: 'Email', onChanged: (value) { <store the value> })])`

**Key props:** `groupLabel`, `groupHelperText`, `groupErrorText`, `style`, `size`, `disabled`, and `children`, each
described above.

**Variants:** `style` (two); with and without a helper and an error line; the three sizes; rows of one kind or mixed.

**Slots:** `children`.

**Responsive props:** —

**Accessibility:** One node reads `groupLabel` as the group's name and `groupHelperText` then `groupErrorText` as its
hint, and each row reads under it with its own checked state. The group takes no Tab stop of its own: Tab reaches each
enabled row, and Space or Enter toggles the focused one. The error's glyph and text carry it, never color alone. Text
wraps at any text scale.

**Related:** `StratumLeftCheckbox`, `StratumRightCheckbox`, `StratumCheckboxCard`, and `StratumCheckboxTile` are its
rows.

**Catalog path:** Control / Checkbox group

## Radio

**When to use and not:** Pick one option of a single-choice question where the row itself names the option and no text
label shows, such as a table cell, a tight inline row, or a custom option layout. An option that needs a visible label
takes `StratumLeftRadio` or `StratumRightRadio`; a standard set of options for one question takes
`StratumRadioGroup`.

- **`StratumRadio`** — add `StratumRadio<String>(value: 'express', semanticLabel: 'Express shipping')` under a
  `StratumRadioGroup<String>` or a Flutter
  `RadioGroup<String>(groupValue: shipping, onChanged: (value) { <store the value> }, child: <the radios>)` of the same
  value type; a radio with no such group above it asserts in debug builds. It draws the Figma Radio: a
  `StratumFieldStyle` (`outline` or `shaded`; default `outline`) at one of three steps held in code by
  `StratumRadioMetrics`: `small` a 12 px circle, `medium` 16 px, `large` 20 px, each with its own knob. A size the three
  lack takes its nearest step, so `tiny` draws `small` and `huge` draws `large`; a null `size` takes the theme's default
  size. The radio holds no selection: it is selected while its `value` equals the group value, and a tap or Space on an
  unselected radio calls the group's `onChanged` with its `value`; the selected radio reports nothing, so rebuild the
  group with the new value. The group also gives the keys: Tab enters on the selected radio, else the first enabled one,
  and the arrow keys move the selection to the next or previous enabled radio, wrapping at the ends. `semanticLabel`
  names the option for a screen reader; a null or empty one asserts in debug builds. `feedbackState` set to
  `FeedbackState.negative` draws the negative look, a red border or fill, and any other value draws the normal look.
  `customSize` (logical px, finite and above 0) draws that circle, with the knob of the largest step whose circle fits
  it, else `small`; it wins over `size`. `disabled` draws the Figma disabled look, which fades the circle itself and
  takes no further dimming, and refuses input and the Tab stop; the arrow keys skip it. Under a disabled ancestor that
  fades its subtree, the radio draws its normal look under that one fade. `state` forces the hovered or pressed look for
  a preview, `themeMode` forces the light or dark look, and `metrics` (a `StratumRadioMetrics`, from
  `StratumRadioMetrics.of(size)` and `copyWith`) sets this radio's own `side` and `knob` over its step's.
  `customStyle` (a `StratumRadioCustomStyle`) sets this radio's own `background` fill, `borderColor`, and `knobColor`
  over the theme's; a set color replaces the themed one in every state, a hover or press tints a set `background`, and a
  set `borderColor` draws a border even where the look draws none. The border
  widths follow the theme's `border` tokens and the circle is fully round. The drawn circle keeps its size, while the tap
  area grows to the platform minimum around it: 44 px on iOS, 48 px on Android, and 24 px on desktop and the web. A mouse
  over the circle shows the cursor a tap surface shows, and over a disabled radio the forbidden cursor.

**Short example:** `StratumRadio<String>(value: 'express', semanticLabel: 'Express shipping')`

**Key props:** `value`, `semanticLabel`, `style`, `feedbackState`, `size`, `customSize`, `disabled`, `state`,
`themeMode`, `customStyle`, and `metrics`, each described above.

**Variants:** `style` (two) at `size` small, medium, and large; selected and unselected; normal, hovered, pressed,
negative, and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads `semanticLabel` with selected or not in a mutually exclusive group, and its enabled,
disabled, and focused states: name the option, since no text shows. Tab enters the group on one radio, the arrow keys
move the selection, Space selects, and the focus ring draws outside the circle on keyboard focus only. The knob shows
the selection by shape, and the negative look adds a thicker border. The target grows to the platform minimum around
the drawn circle, which keeps its size at any text scale. Under reduced motion the change shows its end look at once.

**Related:** `StratumInkWell` is its tap surface; `StratumFocusBorder` draws its ring; `StratumLeftRadio` and
`StratumRightRadio` put a label beside it.

**Catalog path:** Control / Radio

## Left radio

**When to use and not:** Pick one option of a single-choice question in a form, read circle first, with a visible label
and room for a description and an error message; stack the rows in one `StratumRadioGroup` for one question. The label
leading and the circle at the row end, as in a settings list, takes `StratumRightRadio`; a row that sits in a table cell
with its option named elsewhere takes `StratumRadio`.

- **`StratumLeftRadio`** — add `StratumLeftRadio<String>(value: 'express', label: 'Express shipping')` under a
  `StratumRadioGroup<String>(groupValue: shipping, onChanged: (value) { <store the value> }, groupLabel: 'Shipping
  method', children: [<the rows>])`, or a Flutter `RadioGroup<String>` of the same
  value type; a row with no such group above it asserts in debug builds. It draws the Figma LeftRadio: a
  `StratumRadio`, then the `label` with an optional `helperText` and `errorText` under it. The row holds no selection:
  it is selected while its `value` equals the group value, and a tap anywhere on it, or Enter or Space on its one Tab
  stop, calls the group's `onChanged` with its `value`; the selected row reports nothing. The group gives the keys: Tab
  enters on the selected row, else the first enabled one, and the arrow keys move the selection to the next or previous
  enabled row, wrapping at the ends. A null `helperText` or `errorText` shows no line, and an empty one asserts in debug
  builds; a non-null `errorText` shows its line with a warning glyph and draws the circle in its negative look, as
  `feedbackState` set to `FeedbackState.negative` does without the line. `showSplit` (default `false`) draws a vertical
  line between the circle and the text and makes the row two targets: the circle side reports the pick and the content
  side (label, helper) calls `onContentPressed`, which must then be non-null (a debug build asserts), each with its own
  focus stop, hover and press look, and screen reader node (the content side reads as a button named by the label,
  each side with the helper and error as its hint); `disabled` blocks both sides, and Tab also stops on the content
  side while the arrow keys act on the circle sides only. `style` (a `StratumFieldStyle`) left null takes `outline` and
  `size` (a
  `WidgetSize`) left null takes the nearest group's, else the theme's default size, as `StratumRadio` does; the circle keeps the three steps of `StratumRadio`, and the label takes the 14 px
  medium text at `large` and `medium` and the 12 px one at `small`. The row fills the width its parent gives, wraps its
  label, helper, and error at any text scale, and keeps the circle on the first label line. `disabled` draws the Figma
  disabled look, takes no input and no Tab stop, and the arrow keys skip the row. `state`, `themeMode`, and
  `customStyle` (a `StratumRadioCustomStyle`) work as on `StratumRadio`; the row takes no `customSize` or `metrics`.

**Short example:** `StratumLeftRadio<String>(value: 'express', label: 'Express shipping')`

**Key props:** `value`, `label`, `helperText`, `errorText`, `showSplit`, `feedbackState`, `style`, `size`, `state`,
`disabled`, `themeMode`, `onContentPressed`, and `customStyle`, each described above.

**Variants:** `style` (two) at `size` small, medium, and large; selected and unselected; normal, hovered, pressed,
negative with an error line, and disabled; with and without a helper and a split.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads `label` as its name, with selected or not in a mutually exclusive group, and its
enabled and focused states, then `helperText` and `errorText` as its hint; the label reads once. Tab enters the group on
one row, the arrow keys move the selection, Space and Enter select, and the ring shows on keyboard focus only. The error
adds a warning glyph and text to the red look. Text wraps at any text scale; the drawn circle keeps its size, and the
row is a target of at least the platform minimum. Left to right and right to left mirror the row. Under reduced motion
the change shows its end look at once.

**Related:** `StratumRadio` is its circle; `StratumInkWell` is its tap surface; `StratumDivider` draws the split.

**Catalog path:** Control / Left radio

## Right radio

**When to use and not:** Pick one option of a single-choice question in a settings panel or preference list that leads
with labels and lines up its circles at the row end. A form that reads circle first takes `StratumLeftRadio`; a table
cell that names the option elsewhere takes `StratumRadio`.

- **`StratumRightRadio`** — add `StratumRightRadio<String>(value: 'email', label: 'Email')` under a
  `StratumRadioGroup<String>` or a Flutter `RadioGroup<String>` of the same value type. It takes every prop of `StratumLeftRadio` and draws the Figma RightRadio:
  the `label` with its optional `helperText` and `errorText` first, then the `StratumRadio` at the row end; `showSplit`
  draws the vertical line between the text and the circle. The circle sits at the end in both text directions, so the
  row mirrors in right to left.

**Short example:** `StratumRightRadio<String>(value: 'email', label: 'Email')`

**Key props:** `value`, `label`, `helperText`, `errorText`, `showSplit`, `feedbackState`, `style`, `size`, `state`,
`disabled`, `themeMode`, `onContentPressed`, and `customStyle`, as on `StratumLeftRadio`.

**Variants:** as `StratumLeftRadio`, with the circle last.

**Slots:** —

**Responsive props:** —

**Accessibility:** As `StratumLeftRadio`: one node reads `label` once with the selected state in a mutually exclusive
group, then the helper and error; with `showSplit` false the whole row is one target and one Tab stop, and with it
the circle side and the content side are each their own target and Tab stop, as on `StratumLeftRadio`.

**Related:** `StratumRadio` is its circle; `StratumInkWell` is its tap surface.

**Catalog path:** Control / Right radio

## Radio card

**When to use and not:** Pick one of two to six exclusive options that need equal weight, each with its own icon,
title, and short description, such as plans or products. A label alone takes `StratumLeftRadio`; a compact grid of
short options takes `StratumRadioTile`.

- **`StratumRadioCard`** — add `StratumRadioCard<String>(value: 'business', label: 'Business plan', helperText: 'Shared
  folders and a team billing page', icon: <an icon widget>)` under a `StratumRadioGroup<String>` or a Flutter
  `RadioGroup<String>` of the same value type, which holds the selection; a card with no such group above it asserts in debug builds. It draws the Figma
  RadioCard: a bordered box holding the optional `icon`, the `label` with an optional `helperText` and `errorText`
  under it, and a `StratumRadio` at the end. The card is selected while the group value equals `value`, and a tap
  reports `value` to the group once; the selected card reports nothing. A null `icon`, `helperText`, or `errorText`
  shows nothing, and an empty text asserts in debug builds. A selected card draws a thicker border; a non-null
  `errorText` shows its line with a warning glyph and draws the radio, and a selected card's border, in the negative
  look, as `feedbackState` set to `FeedbackState.negative` does without the line. `showSplit` (default `false`) draws a
  vertical line between the text and the radio and makes the card two targets: the radio side reports the pick and
  the content side (icon, label, helper) calls `onContentPressed`, which must then be non-null (a debug build asserts),
  each with its own focus stop, hover and press look, and screen reader node; `disabled` blocks both sides.
  `style` (a `StratumFieldStyle`) left null takes the nearest group's, else `outline`; `size` left null takes the
  nearest group's, else the theme's default size, and picks the label's text size (14 px at `medium` and above, 12 px
  below) while the radio stays at its medium step. The card fills the width its
  parent gives and wraps its text at any text scale. With `showSplit` false the whole card is one target: a tap anywhere
  on it, and Space or Enter on its one Tab stop, selects it, and the focus ring surrounds the card. Tab enters the
  group on the selected card, else the first enabled one; the arrow keys move the selection among the enabled cards,
  wrapping at the ends, and cards and tiles of one group move together. With `showSplit`, Tab also stops on the content
  side of every card, and an arrow key there picks nothing. `disabled`, `state`, `themeMode`, and `customStyle` (a
  `StratumRadioCustomStyle`, for the radio) work as on `StratumRadio`; the card takes no `customSize`.

**Short example:** `StratumRadioCard<String>(value: 'business', label: 'Business plan')`

**Key props:** `value`, `label`, `helperText`, `errorText`, `icon`, `showSplit`, `feedbackState`, `style`, `size`,
`state`, `disabled`, `themeMode`, `onContentPressed`, and `customStyle`, each described above.

**Variants:** `style` (two); unselected and selected; normal, hovered, pressed, negative with an error line, and
disabled; with and without an icon, a helper, and a split.

**Slots:** `icon`.

**Responsive props:** —

**Accessibility:** One node reads `label` as its name, with selected or not in a mutually exclusive group and its
enabled and focused states, then `helperText` and `errorText` as its hint; the icon reads nothing. Tab reaches the
card, Space and Enter select it, and the ring shows on keyboard focus only. A selected card shows its knob and thicker
border, and the error adds a warning glyph and text to the red look. Text wraps at any text scale, and the card is a
target of at least the platform minimum. Under reduced motion the change shows its end look at once.
A negative feedbackState alone changes only color; give the reason in words nearby, such as the group's error text (StratumRadioGroup.groupErrorText).

**Related:** `StratumRadio` is its circle; `StratumInkWell` is its tap surface; `StratumDivider` draws the split.

**Catalog path:** Control / Radio card

## Radio tile

**When to use and not:** Pick one of a few short options laid out in a grid, each told apart at a glance by its label
and an optional icon, such as modes or categories. An option that needs a description takes `StratumRadioCard`; a
vertical list takes `StratumLeftRadio`.

- **`StratumRadioTile`** — add `StratumRadioTile<String>(value: 'wifi', label: 'Wi-Fi', icon: <an icon widget>)` under a
  `StratumRadioGroup<String>` or a Flutter `RadioGroup<String>` of the same value type. It draws the Figma RadioTile: a
  bordered tile with the optional `icon` over the centered `label`. A selected tile draws a thicker border and a
  `StratumRadio` badge in its top end corner; an unselected one shows no badge but still reads its label and unselected
  state. A tile has no helper or error line: `feedbackState` set to `FeedbackState.negative` draws the negative border
  and badge, selected or not. A null `icon` shows none. The tile is square, 96 px per side as Figma draws it or
  `customSize` (logical px, at least 68, or with an `icon` the height of its content, 96 at the default spacing, so a
  debug build asserts below it; one value sets both sides), never stretches to its parent's width, and grows taller only
  when its label cannot fit, so no text clips. `value`, `style`, `size` (the label's text size), `state`, `disabled`,
  `themeMode`, and `customStyle` work as on `StratumRadioCard`, as do the keys.

**Short example:** `StratumRadioTile<String>(value: 'wifi', label: 'Wi-Fi')`

**Key props:** `value`, `label`, `icon`, `feedbackState`, `style`, `size`, `customSize`, `state`, `disabled`,
`themeMode`, and `customStyle`, each described above.

**Variants:** `style` (two); unselected and selected; normal, hovered, pressed, negative, and disabled; with and
without an icon.

**Slots:** `icon`.

**Responsive props:** —

**Accessibility:** As `StratumRadioCard`: one node reads `label` once with the selected state in a mutually exclusive
group, whether or not the badge shows; the whole tile is one target and one Tab stop. A selected tile shows its badge
and thicker border, never color alone.
A negative feedbackState alone changes only color; give the reason in words nearby, such as the group's error text (StratumRadioGroup.groupErrorText).

**Related:** `StratumRadio` is its badge; `StratumInkWell` is its tap surface.

**Catalog path:** Control / Radio tile

## Radio group

**When to use and not:** Two or more exclusive options answer one question, such as "Shipping method", under one label,
one hint, and one error. Options of which several may be picked take `StratumCheckboxGroup`, settings that apply the
moment they are switched take `StratumToggleGroup`, and a single option takes `StratumLeftCheckbox`.

- **`StratumRadioGroup`** — add `StratumRadioGroup<String>(groupValue: shipping, onChanged: (value) { <store the
  value> }, groupLabel: 'Shipping method', children: [<radio rows>])`. It draws the Figma RadioGroup: the `groupLabel`,
  an optional `groupHelperText`, and an optional `groupErrorText` with a warning glyph, then the `children` in a
  column. It holds the selection, unlike the other groups: a radio below it is selected while its `value` equals
  `groupValue`, and a tap or Space on an unselected one calls `onChanged` with that `value`; the selected radio
  reports nothing, so rebuild the group with the new value. A child is any radio row, a `StratumLeftRadio`,
  `StratumRightRadio`, `StratumRadioCard`, or `StratumRadioTile`, in any mix, all of the group's value type; the
  group's `style` and `size` reach those rows only, never a bare `StratumRadio`. A null `onChanged` leaves the group
  read-only: the radio side of every row takes no input and no Tab stop and reads as not enabled, while the content
  side of a split row or card still calls its `onContentPressed`; `disabled: true` blocks both sides.
  `groupHelperText`, `groupErrorText`, `style`, `size`, `disabled`, and the width, height, and text rules work as on
  `StratumCheckboxGroup`, as does the wrapping run of `StratumRadioTile` children. The keys come from the group: Tab
  enters on the selected radio, else the first enabled one, and leaves in one stop; the arrow keys move the selection
  to the next or previous enabled radio, wrapping at the ends; Space selects the focused one. The content side of a
  split row or card is one more Tab stop, and the arrow keys act on the radio sides only.

**Short example:** `StratumRadioGroup<String>(groupValue: shipping, onChanged: (value) { <store the value> },
groupLabel: 'Shipping method', children: [StratumLeftRadio<String>(value: 'express', label: 'Express')])`

**Key props:** `groupValue`, `onChanged`, `groupLabel`, `groupHelperText`, `groupErrorText`, `style`, `size`,
`disabled`, and `children`, each described above.

**Variants:** `style` (two); with and without a helper and an error line; the three sizes; rows of one kind or mixed.

**Slots:** `children`.

**Responsive props:** —

**Accessibility:** One radio-group node reads `groupLabel` as its name and `groupHelperText` then `groupErrorText` as
its hint, and each row reads under it as selected or not in a mutually exclusive group. Tab, the arrow keys, and Space
work as above, and a disabled group gives every row no Tab stop. The error's glyph and text carry it, never color
alone. Text wraps at any text scale.

**Related:** `StratumLeftRadio`, `StratumRightRadio`, `StratumRadioCard`, and `StratumRadioTile` are its rows;
`StratumRadio` is the bare circle.

**Catalog path:** Control / Radio group

## Toggle

**When to use and not:** Turn one setting on or off at once where a section heading or table column already names it and
no text label shows, such as a column of feature flags. A setting that needs its own label, description, or error
message takes `StratumLeftToggle` or `StratumRightToggle`; several related settings under one heading take
`StratumToggleGroup`, and a choice that applies only after a form is submitted takes `StratumCheckbox`.

- **`StratumToggle`** — add `StratumToggle(value: enabled, semanticLabel: 'Dark mode', onChanged: (value) { <store the
  value> })`. It draws the Figma Toggle: a `StratumFieldStyle` (`outline`, a page-colored track with a visible border
  while off and a solid brand track when on, or `shaded`, a translucent shaded track with a faint border and a solid
  neutral track when on; default `outline`) at one of three steps held in code by `StratumToggleMetrics`: `small` a 22 x
  12 px track, `medium` 28 x 16 px, `large` 32 x 20 px, each with its own knob, dash, and spinner arc. A size the three
  lack takes its nearest step, so `tiny` draws `small` and `huge` draws `large`; a null `size` takes the theme's default
  size. `value` and `onChanged` are required: `value` is `true` (knob at the end), `false` (knob at the start), or `null`
  (the mixed dash; only you set `null`). A tap, Enter, or Space calls `onChanged` once with `true` from `false` or
  `null`, and with `false` from `true`; the toggle never changes its own value, so rebuild it with the new one. A
  horizontal drag from anywhere on the toggle moves the knob with the pointer along the track, and on release calls
  `onChanged` once with the side the knob rests past half the track, only when that side differs from `value`;
  otherwise the knob returns to its side. A press the drag takes and releases at or short of half changes nothing; only
  a tap with almost no pointer movement toggles. A drag that starts on the toggle wins over an enclosing horizontal
  scroll, and a mixed, loading, disabled, or read-only toggle takes no drag. A null `onChanged` leaves the
  toggle read-only: it draws the disabled look, takes no input and no Tab stop, and reads as not enabled. `loading` set
  to `true` draws the spinner arc in place of the knob, refuses a tap, Enter, and Space but keeps
  its Tab stop, and keeps `value` for when it ends. `semanticLabel` names the setting for a screen reader; a null or
  empty one asserts in debug builds. A mixed toggle reads "Partly on" and a loading one reads "Saving" as its value, in
  English and Thai; `mixedLabel` and `loadingLabel` replace them, and an empty one asserts in debug builds.
  `feedbackState` set to `FeedbackState.negative` draws the negative look, a thicker red border or a red track, and any
  other value draws the normal look. `customWidth` (logical px, finite and above 0) sets the track length, never below the track height, and
  `customHeight` sets the track height, never below the knob, and picks the knob, dash, and arc of the largest step whose
  track fits it, else `small`. `disabled` draws the Figma disabled look, which fades the track itself and takes no further dimming, and
  refuses input and the Tab stop. Under a disabled ancestor that fades its subtree, the toggle draws its normal look
  under that one fade. `state` forces the hovered or pressed look for a preview, `themeMode` forces the light or dark
  look, and `metrics` (a `StratumToggleMetrics`, from `StratumToggleMetrics.of(size)` and `copyWith`) sets this
  toggle's own track `width` and `height`, `knob`, `mixedLength`, `spinnerSide`, `spinnerStroke`, and
  `hoverKnobOpacity` over its step's. `customStyle` (a `StratumToggleCustomStyle`) sets this toggle's own `background`
  fill, `borderColor`, `knobColor`, and `markColor` (the mixed dash and the loading arc) over the theme's; a set color
  replaces the themed one in every state, a hover or press tints a set `background` wherever the themed look tints its
  fill (an off outline track does not), and a set `borderColor` draws a border even where the look draws none. The knob
  slides and the fill fades over the theme's fast animation level. The
  corner radius and the border widths follow the theme's `radius` and `border` tokens. The drawn track keeps its size,
  while the tap area grows to the platform minimum around it: 44 px on iOS, 48 px on Android, and 24 px on desktop and
  the web. A mouse over the track shows the cursor a tap surface shows, and over a disabled, read-only, or loading
  toggle the forbidden cursor. In a right-to-left layout the knob rests at the right while off and at the left while on,
  and the drag direction mirrors.

**Short example:** `StratumToggle(value: enabled, semanticLabel: 'Dark mode', onChanged: (value) { <store the value> })`

**Key props:** `value`, `semanticLabel`, `mixedLabel`, `loadingLabel`, `loading`, `style`, `feedbackState`, `size`,
`customWidth`, `customHeight`, `disabled`, `state`, `themeMode`, `onChanged`, `customStyle`, and `metrics`, each described above.

**Variants:** `style` (two) at `size` small, medium, and large; on, off, mixed, and loading; normal, hovered, pressed,
negative, and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads `semanticLabel` as a switch that is on or off, with its enabled, disabled, and focused
states, and its value "Saving" while loading or "Partly on" while mixed: name the setting, since no text shows. Tab
reaches it, Space and Enter toggle it, and the focus ring draws outside the track on keyboard focus only. The knob's
place, the dash, and the spinner arc show the value by shape, and the negative look adds a thicker border. The target
grows to the platform minimum around the drawn track, which keeps its size at any text scale. A tap, Space, or Enter
reaches the same value as the knob drag. Under reduced motion the knob still follows the pointer, the change shows its
end look at once on release, and the spinner arc holds still.

**Related:** `StratumInkWell` is its tap surface; `StratumFocusBorder` draws its ring; `StratumSpinnerIndeterminate`
draws its loading arc; `StratumLeftToggle` and `StratumRightToggle` add a label to it.

**Catalog path:** Control / Toggle

## Left toggle

**When to use and not:** Turn one named setting on or off, switch first, with a visible label and room for a
description and an error message. The label leading and the switch at the row end, as in a settings list, takes
`StratumRightToggle`; a column of flags that a heading already names takes `StratumToggle`.

- **`StratumLeftToggle`** — add `StratumLeftToggle(value: enabled, label: 'Email alerts', onChanged: (value) { <store
  the value> })`. It draws the Figma LeftToggle: a `StratumToggle`, then the `label` with an optional `helperText` and
  `errorText` under it. `value` is `true`, `false`, or `null` (mixed; only you set `null`), and `onChanged` gets `true`
  from `false` or `null` and `false` from `true`; a null `onChanged` leaves the row read-only: it draws the disabled
  look, takes no input and no Tab stop, and reads as not enabled. `loading` set to `true` draws the spinner arc in place
  of the knob, refuses a tap, Enter, and Space but keeps the Tab stop, and keeps `value` for when it ends; a mixed row
  reads "Partly on" and a loading one "Saving" as the value, in English and Thai, and `mixedLabel` and `loadingLabel`
  replace them. A null `helperText` or `errorText` shows no line, and an empty one asserts in debug builds; a non-null
  `errorText` shows its line with a warning glyph and draws the track in its negative look, as `feedbackState` set to
  `FeedbackState.negative` does without the line. `showSplit` (default `false`) draws a vertical line between the
  track and the text and makes the row two targets: the track side calls `onChanged` and the content side (label,
  helper) calls `onContentPressed`, which must then be non-null (a debug build asserts), each with its own Tab stop,
  hover and press look, and screen reader node (the content side reads as a button named by the label, each side with
  the helper and error as its hint); `disabled` blocks both sides, and a null `onChanged` or `loading` blocks the track
  side only. `style` (a `StratumFieldStyle`) left null takes `outline` and `size` (a `WidgetSize`)
  left null takes the nearest group's, else the theme's default size, as `StratumToggle` does; the track keeps the three steps of `StratumToggle`, and the label takes the 14 px regular
  text at `large` and `medium` and the 12 px one at `small`. The row fills the width its parent gives, wraps its label,
  helper, and error at any text scale, and keeps the track on the first label line. With `showSplit` false the whole row
  is one target: a tap on the label, the helper, or the track, and Enter or Space on its one Tab stop, calls
  `onChanged` once, and the focus ring surrounds the row. A horizontal drag that starts on the track moves the knob as on `StratumToggle` and calls
  `onChanged` once on release; a drag that starts on the label does nothing. `disabled`, `state`, `themeMode`, and
  `customStyle` (a `StratumToggleCustomStyle`) work as on `StratumToggle`; the row takes no `customWidth`,
  `customHeight`, or `metrics`.

**Short example:** `StratumLeftToggle(value: enabled, label: 'Email alerts', onChanged: (value) { <store the value> })`

**Key props:** `value`, `label`, `helperText`, `errorText`, `showSplit`, `mixedLabel`, `loadingLabel`, `loading`,
`feedbackState`, `style`, `size`, `state`, `disabled`, `themeMode`, `onChanged`, `onContentPressed`, and `customStyle`,
each described above.

**Variants:** `style` (two) at `size` small, medium, and large; on, off, mixed, and loading; normal, hovered, pressed,
negative with an error line, and disabled; with and without a helper and a split.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node reads `label` as its name, as a switch that is on or off, with its enabled and focused
states and the value "Saving" or "Partly on" while loading or mixed, then `helperText` and `errorText` as its hint; the
label reads once. Tab reaches the row, Space and Enter toggle it, and the ring shows on keyboard focus only. The error
adds a warning glyph and text to the red look. Text wraps at any text scale; the drawn track keeps its size, and the row
is a target of at least the platform minimum. A tap, Space, or Enter reaches the same value as the knob drag. Left to
right and right to left mirror the row and the drag. Under reduced motion the change shows its end look at once.

**Related:** `StratumToggle` is its switch; `StratumInkWell` is its tap surface; `StratumDivider` draws the split.

**Catalog path:** Control / Left toggle

## Right toggle

**When to use and not:** Turn one named setting on or off in a settings panel or preference list that leads with
labels and lines up its switches at the row end. A form that reads switch first takes `StratumLeftToggle`; a column of
flags that a heading already names takes `StratumToggle`.

- **`StratumRightToggle`** — add `StratumRightToggle(value: enabled, label: 'Email alerts', onChanged: (value) { <store
  the value> })`. It takes every prop of `StratumLeftToggle` and draws the Figma RightToggle: the `label` with its
  optional `helperText` and `errorText` first, then the `StratumToggle` at the row end; `showSplit` draws the vertical
  line between the text and the track. The track sits at the end in both text directions, so the row mirrors in right
  to left.

**Short example:** `StratumRightToggle(value: enabled, label: 'Email alerts', onChanged: (value) { <store the value> })`

**Key props:** `value`, `label`, `helperText`, `errorText`, `showSplit`, `mixedLabel`, `loadingLabel`, `loading`,
`feedbackState`, `style`, `size`, `state`, `disabled`, `themeMode`, `onChanged`, `onContentPressed`, and `customStyle`,
as on `StratumLeftToggle`.

**Variants:** as `StratumLeftToggle`, with the switch last.

**Slots:** —

**Responsive props:** —

**Accessibility:** As `StratumLeftToggle`: one node reads `label` once as a switch, with its value while loading or
mixed, then the helper and error; with `showSplit` false the whole row is one target and one Tab stop, and with it
the track side and the content side are each their own target and Tab stop, as on `StratumLeftToggle`.

**Related:** `StratumToggle` is its switch; `StratumInkWell` is its tap surface.

**Catalog path:** Control / Right toggle

## Card toggle

**When to use and not:** Turn on or off a few settings that each have a distinct icon and a short description, laid
out as equal cards. A setting that needs no icon takes `StratumLeftToggle` or `StratumRightToggle`; a dense grid with
no descriptions takes `StratumTileToggle`.

- **`StratumCardToggle`** — add `StratumCardToggle(value: enabled, label: 'Notifications', helperText: 'Alerts when a
  build finishes', icon: <an icon widget>, onChanged: (value) { <store the value> })`. It draws the Figma CardToggle: a
  bordered box holding the optional `icon`, the `label` with an optional `helperText` and `errorText` under it, and a
  `StratumToggle` at the end. `value` is `true`, `false`, or `null` for mixed, and `onChanged` takes a `bool?`, as on
  the bare toggle; a tap on the card, Enter, or Space turns it on from off or mixed and off from on, and a horizontal
  drag that starts on the track follows the pointer and commits once past half the track. `loading` draws the spinner
  arc in place of the knob and refuses input, keeping its Tab stop; `mixedLabel` and `loadingLabel` replace the
  built-in "Partly on" and "Saving". The card keeps its plain border when on; a non-null `errorText` shows its line
  with a warning glyph and draws the track in the negative look, and an on card then draws the thicker negative
  border, as `feedbackState` set to `FeedbackState.negative` does without the line. A null `icon`, `helperText`, or
  `errorText` shows nothing, and an empty text asserts in debug builds. `showSplit` (default `false`) draws a vertical
  line between the text and the track and makes the card two targets: the track side calls `onChanged` and the
  content side (icon, label, helper) calls `onContentPressed`, which must then be non-null (a debug build asserts),
  each with its own Tab stop, hover and press look, and screen reader node; `disabled` blocks both sides, and a null
  `onChanged` or `loading` blocks the track side only. `style` (a `StratumFieldStyle`) left null takes the nearest
  group's, else `outline`; `size` left null takes the nearest group's, else the theme's default size, and picks the
  label's text size (14 px at `medium` and above, 12 px below) while the track stays at its medium step. The card fills
  the width its parent gives and wraps its text at any text scale. With `showSplit` false the whole card is one target and one Tab
  stop, and the focus ring surrounds the card. `disabled`, `state`, `themeMode`, and `customStyle` (a
  `StratumToggleCustomStyle`) work as on `StratumToggle`; the card takes no `customSize`.

**Short example:** `StratumCardToggle(value: enabled, label: 'Notifications', onChanged: (value) { <store the value> })`

**Key props:** `value`, `label`, `helperText`, `errorText`, `icon`, `showSplit`, `mixedLabel`, `loadingLabel`,
`loading`, `feedbackState`, `style`, `size`, `state`, `disabled`, `themeMode`, `onChanged`, `onContentPressed`, and
`customStyle`, each described above.

**Variants:** `style` (two); off, on, and mixed; normal, hovered, pressed, negative with an error line, loading, and
disabled; with and without an icon, a helper, and a split.

**Slots:** `icon`.

**Responsive props:** —

**Accessibility:** One node reads `label` as its name, as a switch that is on or off with its enabled and focused
states, its value while loading or mixed, then `helperText` and `errorText` as its hint; the icon reads nothing. Tab
reaches the card, Space and Enter toggle it, and a tap or those keys are the alternative to the knob drag. The knob
position and the error's glyph and text carry the state, never color alone. Text wraps at any text scale, and the card
is a target of at least the platform minimum. Under reduced motion the change shows its end look at once.
A negative feedbackState alone changes only color; give the reason in words nearby, such as the group's error text (StratumToggleGroup.groupErrorText).

**Related:** `StratumToggle` is its switch; `StratumInkWell` is its tap surface; `StratumDivider` draws the split.

**Catalog path:** Control / Card toggle

## Tile toggle

**When to use and not:** Turn on or off four or more settings in a tight grid, each told apart by a short label alone,
such as Wi-Fi. A setting that needs an icon or a description takes `StratumCardToggle`; a single column takes
`StratumLeftToggle` or `StratumRightToggle`.

- **`StratumTileToggle`** — add `StratumTileToggle(value: enabled, label: 'Wi-Fi', onChanged: (value) { <store the
  value> })`. It draws the Figma TileToggle: a bordered tile with a `StratumToggle` over the optional `icon` and the
  centered `label`. The track stays in view on or off, and the label reads muted while the tile is off. A tile has no
  helper or error line; `feedbackState` set to `FeedbackState.negative` draws the negative track and the thicker
  negative border, on or off, and an on tile keeps its plain border otherwise. The tile is square, 96 px per side as
  Figma draws it or `customSize` (logical px, at least 68, or with an `icon` the height of its content, 84 at the
  default spacing, so a debug build asserts below it; one value sets both sides), never stretches to its parent's width,
  and grows taller only when its label cannot fit, so no text clips. `value`, `loading`, `mixedLabel`, `loadingLabel`,
  `style`, `size` (the label's text size), `state`, `disabled`, `themeMode`, `onChanged`, and `customStyle` work as on
  `StratumCardToggle`, as do the drag and the keys.

**Short example:** `StratumTileToggle(value: enabled, label: 'Wi-Fi', onChanged: (value) { <store the value> })`

**Key props:** `value`, `label`, `icon`, `mixedLabel`, `loadingLabel`, `loading`, `feedbackState`, `style`, `size`,
`customSize`, `state`, `disabled`, `themeMode`, `onChanged`, and `customStyle`, each described above.

**Variants:** `style` (two); off, on, and mixed; normal, hovered, pressed, negative, loading, and disabled; with and
without an icon.

**Slots:** `icon`.

**Responsive props:** —

**Accessibility:** As `StratumCardToggle`: one node reads `label` once as a switch with its value while loading or
mixed; the whole tile is one target and one Tab stop. The knob position carries the state, never color alone.
A negative feedbackState alone changes only color; give the reason in words nearby, such as the group's error text (StratumToggleGroup.groupErrorText).

**Related:** `StratumToggle` is its switch; `StratumInkWell` is its tap surface.

**Catalog path:** Control / Tile toggle

## Toggle group

**When to use and not:** A settings category, such as "Alerts", holds two to eight related switches, each applying at
once, under one label, one hint, and one error. A single setting takes `StratumLeftToggle`; choices sent together with
a form take `StratumCheckboxGroup`; options of which only one may be on take radios.

- **`StratumToggleGroup`** — add `StratumToggleGroup(groupLabel: 'Alerts', children: [<toggle rows>])`. It draws the
  Figma ToggleGroup: the `groupLabel`, an optional `groupHelperText`, and an optional `groupErrorText` with a warning
  glyph, then the `children` in a column. A child is any toggle row, a `StratumLeftToggle`, `StratumRightToggle`,
  `StratumCardToggle`, or `StratumTileToggle`, in any mix, and each keeps its own `value` and `onChanged`: the group
  holds no value. `groupHelperText`, `groupErrorText`, `style`, `size`, `disabled`, and the width, height, and text
  rules work as on `StratumCheckboxGroup`, as does the wrapping run of `StratumTileToggle` children.

**Short example:** `StratumToggleGroup(groupLabel: 'Alerts', children: [StratumLeftToggle(value: email, label: 'Email',
onChanged: (value) { <store the value> })])`

**Key props:** `groupLabel`, `groupHelperText`, `groupErrorText`, `style`, `size`, `disabled`, and `children`, each
described above.

**Variants:** `style` (two); with and without a helper and an error line; the three sizes; rows of one kind or mixed.

**Slots:** `children`.

**Responsive props:** —

**Accessibility:** As `StratumCheckboxGroup`: one node reads `groupLabel` as the group's name, so each switch reads with
its category, such as "Alerts, Email". Tab reaches each enabled switch, and Space or Enter toggles the focused one.

**Related:** `StratumLeftToggle`, `StratumRightToggle`, `StratumCardToggle`, and `StratumTileToggle` are its rows.

**Catalog path:** Control / Toggle group

## Link

**When to use and not:** Point from running text to a related page or an outside resource, such as "terms &
conditions" in a consent line, as a standalone link. The main call to action, or a tap that submits, saves, or deletes,
takes a button; a move between top-level sections takes the navigation.

- **`StratumLinkText`** — add `StratumLinkText(text: 'Terms and conditions', onPressed: <open the terms page>)`. It
  draws the Figma LinkText: the words in the theme's link color with an underline at 20% opacity that rises to 60% on
  hover and full on press (on a `MediaPlate`, the plate's color with a whole underline, twice as thick on hover and
  press), and, when `isExternal` is true, the outside-link icon after them. A tap, a click, or Enter
  runs `onPressed` once; the package never opens an address, so the app does. A null `onPressed` disables the link.
  The mouse shows the hand cursor over an enabled link on every platform, desktop apps included, and never over a
  disabled one: the arrow when `onPressed` is null, the forbidden cursor when `disabled` or a disabled ancestor turns
  off a link that has `onPressed`. A link inside `LinkifiedText` does the same. `text` is required; an empty `text` or
  an empty `externalLabel` asserts in debug builds. `isExternal` (default `false`; null inside an alert, callout, or
  toast takes that surface's mark) shows the icon and makes a screen reader read the text, then the built-in "opens in
  a new tab" (Thai "เปิดในแท็บใหม่"), or `externalLabel` when it is not null. `semanticLabel` (not empty) replaces the
  text a screen reader reads, keeping the link role, focus, and tap; an external link still adds its label after it.
  `underlined` (default `true`) false draws no underline in any state. `size` takes `WidgetSize.medium` (14 px text,
  16 px icon) or `WidgetSize.small` (12 px text, 12 px icon); any other explicit size asserts, and a theme default
  size the link lacks takes its nearest step. `customHeight` (logical px, finite and above 0) picks the larger of the
  two sizes whose line of words fits it, the small one when none does; `customWidth` (the same range) sets the width
  the words wrap inside, never narrower than the icon and its gap on an external link; the tap area still grows to the
  platform minimum around it, so the box is never smaller than that. `disabled`, `state` (forces the hovered or
  pressed look for a preview), `themeMode`, `metrics`, and `customStyle` are its other parameters. The gap between the
  words and the icon follows the theme's `space.5xs` token. A link with its own `disabled` or a null `onPressed` draws
  its normal look in grayscale, faded to the theme's disabled opacity, through a `StratumDisabled` it builds around
  itself; under a fading disabled ancestor it adds no second fade and stays gray, and under an ancestor that does not
  fade (`dims: false` or `opacity: 1`) an enabled link draws its normal look and still refuses a press. To draw a
  disabled link without the gray, disable it through a wrapping `StratumDisabled(grayscale: false)` instead of its own
  `disabled`. `metrics` (a `StratumLinkTextMetrics`, from `StratumLinkTextMetrics.of(size)` and `copyWith`) sets this
  link's own `textSize` and `iconSize`. Space does not run the link: it passes to the page, which scrolls a page where
  the platform's shortcuts bind Space to scrolling (the web default), and does nothing where they bind it only to
  activation.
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
  under the icon too. Under right to left text the icon mirrors. On a `MediaPlate`, the links and the running text
  take the plate's color.
- **`StratumLinkTextStyle`** — `StratumLinkTextStyle(color: brand)` sets this link's own `color` (text, underline, and
  icon), and `underlineColor` draws the underline in that color as given in every state; a field left null keeps the themed value (on a `MediaPlate`,
  the plate's color and a whole underline), and the same type registered under `StratumLinkText` in
  `componentPartDefaults` recolors every link.

**Short example:** `StratumLinkText(text: 'Terms and conditions', onPressed: <open the terms page>)`

**Key props:** `text`, `onPressed`, `isExternal`, `externalLabel`, `semanticLabel`, `underlined`, `size`, `customWidth`, `customHeight`, `disabled`,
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

## Horizontal slider

**When to use and not:** Pick a value, or a range, where the place on a scale says more than the number, such as volume,
price, or an age. When a person knows the exact number, use a number input. A vertical axis takes
`StratumVerticalSlider`, and a control that brings its own text takes `StratumTrackHorizontal`. Write `label` as a short
noun phrase in sentence case, the boundary labels as the real limits with units, and `helperText` as one line on what the
setting changes.

- **`StratumHorizontalSlider`** — add `StratumHorizontalSlider(label: 'Volume', value: volume, onChanged: <keep the
  value>)` for one value, or `StratumHorizontalSlider.range(label: 'Price', startValue: from, endValue: to, onChanged:
  <keep the RangeValues>)` for two. The app holds the value: pass each new one back, else the handle stays where the app
  holds it. The slider needs a `label` or a `semanticLabel`, and the app needs a `StratumApplication`, or a
  `HitOnlyRegion` of its own, above the slider: a debug build stops on an assertion without one, and a release build gets
  no grown touch area.

**Key props:** `label` and `helperText` above and below; `minLabel`, `maxLabel`, and `minMaxPosition`
(`StratumSliderMinMaxPosition`); `showTickMark` (true) and `tickLabels` (two or more texts in place of the ticks, shown
also with the ticks off); `value`, or `startValue` and `endValue`; `minimum` (0), `maximum` (100), and `step` (null is
continuous); `onChanged` and `onChangeEnd` (`ValueChanged<double>`, or `ValueChanged<RangeValues>` on a range), where no
`onChanged` only shows the value; `colored` (true takes the brand color); `valueText`, where an empty text opens no
tooltip and a screen reader gets the number instead; `showTooltip`; `semanticLabel`;
`minimumName` and `maximumName` on a range; `size`; `customWidth` for the most the track takes, where a narrower parent or
boundary labels beside it make it shorter (else a bounded width, else a 280 px track, which `metrics.trackLength`
changes); `customHeight` for the rail's thickness; `disabled`; `themeMode`; `customStyle`, a `StratumHorizontalSliderCustomStyle` whose `rail`, `fill`, `handle` (rest,
hover, and press), `handleRing`, `label`, `boundaryLabel`, `helper`, and `marks` (ticks and tick labels) colors replace
the theme's; `metrics`, a `StratumSliderMetrics` that replaces the step's lengths and text styles, such as
`StratumSliderMetrics.of(WidgetSize.large).copyWith(handle: 24)`, with `thickness`, `trackLength`, `railRadius`,
`handle`, `handleRadius`, `rangeHandle`, `ringWidth`, `rangeRingWidth`, `rangeCornerRadius`, `marksGap`,
`sideTrackBottomInset`, `sideLabelGap`, `rowLabelGap`, `helperInset`, `labelStyle`, `boundaryLabelStyle`,
`helperStyle`, and `markStyle`; `customWidth` and `customHeight` still win.

- **`StratumSliderMinMaxPosition`** — where `minLabel` and `maxLabel` stand: `none` (the default, no boundary labels),
  `top`, `bottom`, or `leftRight`.

**Accessibility:** Each handle is one slider named by `semanticLabel`, else by `label`, followed on a range by "Minimum"
or "Maximum" in English or Thai, with increase and decrease actions, and one Tab stop, the start handle first. No tick
or tick label is read. Arrows, Page Up, Page Down, Home, and End move a handle as on `StratumTrackHorizontal`. Text
grows and wraps with the text scale, and middle tick labels that would touch drop out. The pointer area is wider than the
drawn track, and across the track it covers the whole of a handle that `metrics` draws larger. A disabled slider, or one
that only shows its value, takes no Tab stop.

**Related:** `StratumVerticalSlider`, `StratumTrackHorizontal`.

**Catalog path:** Control / Slider, range / Horizontal slider

## Vertical slider

**When to use and not:** Pick a value, or a range, that goes up and down, such as a mixer channel or a thermostat, or
where the space is taller than it is wide. It has no label and no helper text: a form field that needs them takes `StratumHorizontalSlider`, and a fader that brings
its own text takes `StratumTrackVertical`. Write the boundary labels as the real limits with units.

- **`StratumVerticalSlider`** — add `StratumVerticalSlider(semanticLabel: 'Speed', value: speed, minimum: 0.5, maximum:
  2, minLabel: 'Slower', maxLabel: 'Faster', onChanged: <keep the value>)` for one value, or
  `StratumVerticalSlider.range(semanticLabel: 'Target', startValue: from, endValue: to, onChanged: <keep the
  RangeValues>)` for two. The minimum is at the bottom. The app holds the value: pass each new one back. The slider
  needs a `semanticLabel`, and the app needs a `StratumApplication`, or a `HitOnlyRegion` of its own, above the slider:
  a debug build stops on an assertion without one, and a release build gets no grown touch area.

**Key props:** `maxLabel` above and `minLabel` below; `showTickMark` and `tickLabels`; then the props of
`StratumHorizontalSlider` from `value` on, with the axes swapped: `customHeight` is the most the track takes, where
less room makes it shorter (else a height the parent fixes, else 280 px with the labels), and `customWidth` the rail's
thickness. The ticks and tick labels hang past the slider's trailing edge, outside its width, so leave room there: a
neighbor placed flush on that side needs a gap.
`customStyle` (a `StratumVerticalSliderCustomStyle`: `rail`, `fill`, `handle`, `handleRing`, `boundaryLabel`, `marks`)
colors one slider; a null field keeps the themed color. `metrics` (a `StratumSliderMetrics`, such as
`StratumSliderMetrics.of(WidgetSize.large).copyWith(verticalMarksGap: 12)`) replaces the step's lengths and text styles:
the slider reads `thickness`, `railRadius`, `handle`, `handleRadius`, `rangeHandle`, `ringWidth`, `rangeRingWidth`,
`rangeCornerRadius`, `verticalMarksGap`, `marksInset`, `boundaryLabelStyle`, `markStyle`, and `step`, which picks the
space between the rows. It reads no `trackLength`: the track takes at most `customHeight`, else the slider is as high as
a height the parent fixes, else 280 px with the labels.

**Accessibility:** As `StratumHorizontalSlider`, except that the name is `semanticLabel` alone and no arrow swaps under
right-to-left text.

**Related:** `StratumHorizontalSlider`, `StratumTrackVertical`.

**Catalog path:** Control / Slider, range / Vertical slider

## Track horizontal

**When to use and not:** Place a bare horizontal slider inside a control of your own, such as a media timeline or a
volume bar, or in a dense layout with no room for a label. It draws no text, so a form field needs a slider with its
label and scale instead. A vertical axis takes `StratumTrackVertical`.

- **`StratumTrackHorizontal`** — add `StratumTrackHorizontal(value: position, maximum: 51, semanticLabel: 'Playback
  position', onChanged: <keep the value>)` for one value, or `StratumTrackHorizontal.range(startValue: from, endValue:
  to, semanticLabel: 'Clip', onChanged: <keep the RangeValues>)` for two. The app holds the value: pass each new one back,
  else the handle stays where the app holds it. The track needs a `semanticLabel`, and the app needs a
  `StratumApplication`, or a `HitOnlyRegion` of its own, above the track: a debug build stops on an assertion without one,
  and a release build gets no grown touch area.

**Key props:** `value`, or `startValue` and `endValue`; `minimum` (0), `maximum` (100), and `step` (null is continuous);
`onChanged` and `onChangeEnd` (`ValueChanged<double>`, or `ValueChanged<RangeValues>` on a range), where no `onChanged`
only shows the value; `colored` (true takes the brand color); `valueText` for the words of a value, where an empty text
opens no tooltip and a screen reader gets the number instead; `showTooltip`;
`keyStep` for the move of one arrow key or screen reader action, clamped to the scale and never snapped to `step`, which
a drag and a tap keep to; `semanticValueText` for the words a screen reader reads in place of `valueText`, such as "25
seconds of 51 seconds" beside a "0:25" tooltip; `showHandleOnlyInUse` (false) to keep the handles invisible until a
hover, the keyboard's focus, or a drag, where a touch user sees one only while dragging;
`minimumName` and `maximumName` on a range; `size`; `customWidth` for the length (else a bounded width, else 280 px);
`customHeight` for the rail's thickness; `disabled`; `themeMode`; `customStyle`, a `StratumTrackCustomStyle` of
`rail`, `fill`, `handle` (rest, hover, and press), and `handleRing` colors; `metrics`, a
`StratumSliderMetrics` that replaces the step's lengths, such as `StratumSliderMetrics.of(WidgetSize.large).copyWith(
handle: 24)`, where a track reads `thickness`, `trackLength`, `railRadius`, `handle`, `handleRadius`, `rangeHandle`,
`ringWidth`, `rangeRingWidth`, and `rangeCornerRadius` (`handle` is also the height of a range's handles), and
`customWidth` and `customHeight` still win.

**Accessibility:** Each handle is one slider named by `semanticLabel`, followed on a range by "Minimum" or "Maximum" in
English or Thai, with increase and decrease actions, and one Tab stop, the start handle first. Arrows move by a step, or
`keyStep`, Page Up and Page Down by ten of them, and Home and End as far as the handle may go; Left and Right swap under
right-to-left text. The track takes a tap or a drag, also in the platform's minimum target around it and, across the
track, on the whole of a handle that `metrics` draws larger, and it jumps with no glide under reduced motion. A disabled
track, or one that only shows its value, takes no Tab stop, and a handle hidden by `showHandleOnlyInUse` keeps its Tab
stop and its slider node. Name it from the text beside it, and word the value in the user's unit with `valueText`, such
as minutes and seconds.

**Related:** `StratumTrackVertical`.

**Catalog path:** Control / Slider, range / Track horizontal

## Track vertical

**When to use and not:** Place a bare vertical slider inside a control of your own, such as a mixer channel or an
equalizer band, or in a dense layout with no room for a label. It draws no text, so a form field needs a slider with its label and scale instead. A horizontal axis
takes `StratumTrackHorizontal`.

- **`StratumTrackVertical`** — add `StratumTrackVertical(value: gain, minimum: -12, maximum: 12, semanticLabel: 'Bass',
  onChanged: <keep the value>)` for one value, or `StratumTrackVertical.range(startValue: from, endValue: to,
  semanticLabel: 'Fade range', onChanged: <keep the RangeValues>)` for two. The minimum is at the bottom. The app holds
  the value: pass each new one back. The track needs a `semanticLabel`, and the app needs a `StratumApplication`, or a
  `HitOnlyRegion` of its own, above the track: a debug build stops on an assertion without one, and a release build gets
  no grown touch area.

**Key props:** those of `StratumTrackHorizontal`, with the axes swapped: `customHeight` is the length (else a height the
parent fixes, else 280 px), and `customWidth` the rail's thickness. `customStyle`, a `StratumTrackCustomStyle`, sets the
`rail`, `fill`, `handle` (rest, hover, and press), and `handleRing` colors. `metrics`, a `StratumSliderMetrics`, replaces
the step's lengths, such as `StratumSliderMetrics.of(WidgetSize.large).copyWith(handle: 24)`: a track reads `thickness`,
`trackLength`, `railRadius`, `handle`, `handleRadius`, `rangeHandle`, `ringWidth`, `rangeRingWidth`, and
`rangeCornerRadius` (`handle` is also the width of a range's handles), and `customWidth` and `customHeight` still win.

**Accessibility:** As `StratumTrackHorizontal`, except that no arrow swaps under right-to-left text.

**Related:** `StratumTrackHorizontal`.

**Catalog path:** Control / Slider, range / Track vertical

## Comment

**When to use and not:** Show one posted comment or reply with its author, time, body, reactions, and a Reply action, in
a list or a reply thread, or one highlighted comment in a notification preview. Writing a comment or a reply takes
`StratumCommentForm`, and a whole comment section takes `StratumCommentsBlock`.

- **`StratumComment`** — add `StratumComment(comment: <a StratumCommentData>, onLikePressed: <tell the app>,
  onDislikePressed: <tell the app>, onReplyPressed: <open the reply form>)`. It draws the Figma Comment: a circle avatar
  of the author, then the author's name, the time, the body, and a row of like, dislike, and Reply. It fills the width
  its parent gives and keeps one piece of state, whether the body is open for editing: the counts and the filled icon of the user's own reaction follow `comment`, so the
  app passes the changed `StratumCommentData` back after each press, with no optimistic change. `StratumCommentData` holds `id`, `author` (the
  display name, never a username or an email), `body`, `time`, `avatar` (an `ImageProvider`, else the initials show),
  `likeCount` and `dislikeCount` (0 shows as 0), `ownReaction` (`StratumCommentReaction.like` or `.dislike`, at most
  one), `edited`, `highlighted`, `isOwn`, `replies`, and `hiddenReplyCount`. `level` (`StratumCommentLevel`: `first`,
  `second`, `third`; `StratumCommentLevel.forDepth(depth)` counts the depth from 0: 0 is `first`, 1 `second`, 2 and deeper `third`) indents the comment from the
  start by 0, 44, or 88 px, mirrored in right-to-left. The time shows in the device's local time zone, in the locale's month names and clock, such as
  "February 19, 7:37 AM" or its Thai form, followed by "Edited" while `edited`; a highlighted comment adds a text label
  under the time and a subtle brand fill behind the row. An own comment (`isOwn`) adds Edit and Delete beside Reply, each only when its callback is set. Delete runs `onDeletePressed` and shows no dialog, so the app asks for its own
  confirmation. Edit shows only when `onEditSubmitted` is set: it turns the body into a multiline field named "Comment" that
  holds the body and takes focus, and Save and Cancel replace the actions. Save is disabled while the trimmed text is blank or equals the trimmed body, and runs
  `onEditSubmitted` with the new text as typed (the app trims it if it wants), and the app passes the comment back with `edited` set so "Edited" shows beside the
  time; Cancel and Esc close the field and drop the typed text. Esc works from the field, Save, or Cancel, and all three return focus to Edit; a `StratumSliverCommentsBlock` keeps the comment built while its field is open. The field needs an
  `Overlay` above the comment, which a `MaterialApp` or `WidgetsApp` gives. `replyToAuthor` names the author a reply answers: a screen reader reads "<author>, Reply to
  <replyToAuthor>", and `replyToLabel`, a function of that author, replaces the built-in words. `customStyle` (a
  `StratumCommentCustomStyle` with `authorColor`, `timeColor`, `bodyColor`, each null field keeping the theme's color)
  recolors one comment's text. `showActions`, `showLike`, `showDislike`, and `showReply` (all true
  by default) hide the whole action row or one action. `likeLabel` and `dislikeLabel` are functions of the author and
  the count that replace the name a screen reader reads for each reaction button, such as "Like Jane Cooper's comment,
  324 likes"; `replyLabel`, `editLabel`, `deleteLabel`, `saveLabel`, `cancelLabel`, `editFieldLabel` (the field's screen reader name), `editedLabel`, and `highlightLabel` replace the other built-in
  texts, each not empty.

**Short example:** `StratumComment(comment: StratumCommentData(id: '1', author: 'Jane Cooper', body: 'Great read.', time:
DateTime.now()), onLikePressed: <tell the app>, onReplyPressed: <open the reply form>)`

**Key props:** `comment`, `level`, `showActions`, `showLike`, `showDislike`, `showReply`, `likeLabel`, `dislikeLabel`,
`replyToAuthor`, `replyLabel`, `editLabel`, `deleteLabel`, `saveLabel`, `cancelLabel`, `editFieldLabel`, `editedLabel`, `highlightLabel`, `replyToLabel`, `customStyle`, `onLikePressed`, `onDislikePressed`,
`onReplyPressed`, `onEditSubmitted`, and `onDeletePressed`, each described above.

**Variants:** `level` (three); comments with no reaction, a liked or a disliked one, highlighted, edited, and own; with
and without each action.

**Slots:** —

**Responsive props:** —

**Accessibility:** The author reads as a heading, then the time, the body, and the actions. Like and dislike read as
toggle buttons named by the author and the count, with their pressed state; Reply reads as a button, and a reply with `replyToAuthor` reads whom it answers after its author's name. A pressed reaction
shows a filled icon, and a highlighted comment shows a text label, so no meaning rests on color alone. Tab follows like,
dislike, Reply, Edit, then Delete; every target keeps 44 by 44 points. In edit mode the field reads as a multiline text field
named "Comment", and Tab moves from it to Save, then Cancel. The text and the action row wrap at any text
scale, and the avatar keeps its size.

**Related:** `StratumCircleAvatar`, `StratumIconButton`, and `StratumButton` draw its parts.

**Catalog path:** Control / Comment

## Comment form

**When to use and not:** Let the current user write a new comment or a reply and post it, under a post or inside a
reply thread. Showing or reading a comment already posted takes `StratumComment`, and a whole comment section takes
`StratumCommentsBlock`.

- **`StratumCommentForm`** — add `StratumCommentForm(onSubmitted: <post the text>, onCancelled: <close the form>)`. It
  draws the Figma CommentForm: a circle avatar (`avatar`, an `ImageProvider`, else the person icon) beside a text field
  that starts 96 px tall, grows with its text up to 8 lines, then scrolls inside, with the post button under it. It posts
  nothing itself: `onSubmitted` gets the text as typed, and the app sets `loading` while the post is in flight, then ends
  it in the same update that sets `errorText` on a failure. With no `errorText` the post counts as saved, so a form on its
  own clears its field, announces `postedAnnouncement` (else "Comment posted"), and leaves focus where it was; a form
  inside a `StratumCommentsBlock` stays silent, and the block announces (see `postedCommentPath`). The post button stays
  disabled while the text is blank, and while `loading` a tap or a key does nothing, the field turns read only and reads
  "Loading" after its name, and Retry is disabled. A failed post (a non-empty `errorText`) keeps the typed text, shows
  the text under the field with a glyph, announces it once, and shows Retry beside the post button when `onSubmitted` is
  set; Retry calls `onSubmitted` with the text as it stands, edits included, under the same guard as the post button. A
  non-null `replyTo` (the author the reply answers) makes it a reply form: the reply placeholder and button text, a field
  a screen reader reads as "Reply to <author>", a Cancel button, and a fade in when it opens. Closing a reply form drops
  its text when the form keeps its own, and leaves it to the app when the app passes a `controller`. Enter adds a line;
  Ctrl+Enter, or Cmd+Enter on macOS and iOS, posts; Esc closes a reply form through `onCancelled`. `onMentionQuery` gets the name
  typed after an `@` that starts a word, made of letters, digits, underscore, dot, and hyphen ("ja" for "Hi @ja", "" for
  a bare `@`), each time it changes (not when the mention ends: an app that shows a list passes a `controller` and closes the list from
  its text and caret); the app shows its own list of matches, and with no callback `@` is plain text.
  `placeholder`, `submitLabel`, `fieldLabel` (the name a screen reader reads for the field), `retryLabel`, `cancelLabel`,
  and `postedAnnouncement` replace the built-in texts, each not empty; `fieldLabel` and `postedAnnouncement` never show.
  `customStyle` (a `StratumCommentFormCustomStyle` with `submitButton` and `actionButtons`, each a
  `StratumButtonCustomStyle`) restyles the post button, or Cancel and Retry. `disabled` and `loading` follow the base
  props. It fills the width its parent gives, and needs an `Overlay` above it for the field's text selection menu.

**Short example:** `StratumCommentForm(controller: draft, loading: posting, errorText: postError, onSubmitted: post)`; add `replyTo: 'Jane Cooper', onCancelled: closeForm` for a reply.

**Key props:** `controller`, `avatar`, `replyTo`, `placeholder`, `submitLabel`, `fieldLabel`, `errorText`, `retryLabel`,
`cancelLabel`, `postedAnnouncement`, `loading`, `disabled`, `onSubmitted`, `onCancelled`, `onMentionQuery`, and
`customStyle`, each described above.

**Variants:** a comment form or a reply form (`replyTo`), with typed text, a text that outgrows the box, posting, a
failed post, and disabled.

**Slots:** —

**Responsive props:** —

**Accessibility:** The field reads as a multiline text field named "Comment", or "Reply to <author>" in a reply form,
with the placeholder as its hint. Tab moves from the field to the post button, then Retry and Cancel; Enter adds a
line, Ctrl+Enter or Cmd+Enter on macOS and iOS posts, and Esc closes a reply form. The post button stays disabled while the
text is blank and reads Loading while `loading`, when the field is read only and reads Loading after its name. A failed post shows a glyph beside its text and is announced once, so
no meaning rests on color alone. Under high contrast the post button draws as the neutral filled look. The avatar
keeps its size at any text scale, the buttons wrap, and every target keeps 44 by 44 points. The brand post button's
white label on the brand fill reads 3.76:1 in the default light theme, the Figma look.

**Related:** `StratumCircleAvatar`, `StratumTextArea` in `form.md`, and `StratumButton` draw its parts;
`StratumComment` draws a posted comment.

**Catalog path:** Control / Comment form

## Comments block

**When to use and not:** Show the whole comment section of a post, article, or item detail page: the count, the comments
with their replies, and the box to post. Only the box to write a comment takes `StratumCommentForm`, and only one posted
comment takes `StratumComment`. It sits in the page's own scroll and never scrolls itself; a thread that grows by pages, or
holds over about 50 comments, takes `StratumSliverCommentsBlock` in a `CustomScrollView`.

- **`StratumCommentsBlock`** — add `StratumCommentsBlock(comments: <the thread>, form: <a StratumCommentForm>,
  commentBuilder: <draw one comment>, onLoadMore: <load the next page>)`. It draws the Figma CommentsBlock as one column
  at the width its parent gives: the count header, then each comment of `comments` followed by its replies, then the
  Load more comments button, then `form`. Each `StratumCommentData` carries its own `replies`, oldest first, and the
  block indents them from the start by 44 px a level, mirrored in right-to-left; a reply deeper than the third level
  draws at the third. A comment that `comments` gains fades in, and shows at once under reduced motion. The header reads
  the count of the comments and replies `comments` holds, or `totalCount` when the list holds only the first page, in
  the right plural such as "1 comment" or "5 comments"; an empty list shows "No comments yet" in its place.
  `commentBuilder` (a function of the context, the comment, its `StratumCommentLevel`, and the author it answers, null on the page) draws each comment; null draws
  a read-only `StratumComment` with no action row, so an app returns its own `StratumComment` here with its callbacks, and
  passes the fourth argument on as `replyToAuthor`. Each `StratumCommentData.id` needs to be unique only among its siblings (a debug build asserts it) and to stay the same while the comment is listed: a changed id is a new comment, which fades in and loses its edit state. `onLoadMore` shows the Load more comments button and runs on a tap, until `totalCount` is no more than the comments, replies, and hidden replies `comments` holds; `onLoadMoreReplies`
  shows "Show N more replies" under each comment that has `hiddenReplyCount` above 0 and runs with that comment. A reply
  form opens under a comment when `replyingToPath` names it (the ids from the page down to it, so a comment on the page
  is a path of one id) and `replyFormBuilder` (a function of the context and the
  comment) draws a `StratumCommentForm` with `replyTo`: focus moves into its field, and when the form closes with focus
  inside, focus returns to the button that held it when the form was asked for. The sort control comes from the app: `sortControlBuilder` (a
  function of the context, the current `StratumCommentSort` (`top`, `newest`, `oldest`) the `sort` prop names, and a pick
  callback) draws it beside the count header and shows only with `onSortChanged`, which gets each pick; the app sorts
  `comments` and passes them back. `countLabel` and `showMoreRepliesLabel` are functions of the count that replace the
  built-in header and button text, and `emptyLabel` and `loadMoreLabel` replace the other two, each not empty.
  `postedCommentPath` is the id path of the comment the app just saved: when it changes to a new non-null path the block
  announces `postedAnnouncement` (else "Comment posted") once, even when the reply form closed in the same update; the
  same path again announces nothing, and no form inside the block announces. `customStyle` (a
  `StratumCommentsBlockCustomStyle` with `countColor` and `emptyColor`, each null field keeping the theme's color)
  recolors the count header or the empty text. It needs an `Overlay` above it when `form` holds a
  `StratumCommentForm`.

**Short example:** `StratumCommentsBlock(comments: thread, totalCount: 128, form: StratumCommentForm(onSubmitted: post),
commentBuilder: (context, comment, level, replyTo) => StratumComment(comment: comment, level: level, replyToAuthor: replyTo, onReplyPressed: <open the
reply form>), onLoadMore: loadNextPage)`

**Key props:** `comments`, `form`, `totalCount`, `sort`, `countLabel`, `emptyLabel`, `loadMoreLabel`,
`showMoreRepliesLabel`, `replyingToPath`, `postedCommentPath`, `postedAnnouncement`, `commentBuilder`, `replyFormBuilder`, `sortControlBuilder`, `onSortChanged`,
`onLoadMore`, `onLoadMoreReplies`, and `customStyle`, each described above.

- **`StratumSliverCommentsBlock`** — the same props and rows as `StratumCommentsBlock`, as a sliver: add
  `StratumSliverCommentsBlock(comments: thread, form: <a StratumCommentForm>, ...)` to the `slivers` of a
  `CustomScrollView`. It builds only the rows on screen, so a long thread scrolls without building every comment. Tab
  reaches only the rows that are built. The form and an open reply form stay built while scrolled off screen, so a
  typed draft stays; an app that rebuilds the form should pass it a `controller` to keep the text. A
  `StratumCommentsBlock` in an app's own lazy list is torn down when the whole block scrolls out of the list, which drops a
  draft held by a form with no `controller`.

**Variants:** a thread with a reply, three levels deep, and with hidden replies; an empty thread; loaded in pages; with a
sort control; with a reply form open.

**Slots:** `form`; `commentBuilder`, `replyFormBuilder`, and `sortControlBuilder` draw the comments, the reply form, and
the sort control.

**Responsive props:** —

**Accessibility:** Tab follows the on-screen order: each comment from the top, its replies, then the form, and each part
keeps its own keys. A reply form opens with focus in its field, and closing it returns focus to the button that
opened it. The default comment reads whom each reply answers. A new comment fades in on the theme's motion and shows at once
under reduced motion. The count header, the empty text, and every button read as text. The header and the controls wrap
at any text scale, and every target keeps 44 by 44 points.

**Related:** `StratumComment` draws each comment and `StratumCommentForm` the box to post; `StratumButton` draws the
Load more comments and Show more replies buttons.

**Catalog path:** Control / Comments block

## Chat divider

**When to use and not:** Mark where a day starts in a chat thread, with a short label and a thin line on each side. A
section break outside a chat thread takes `StratumDivider`, and a thread with no grouping needs none.

- **`StratumChatDivider`** — add `StratumChatDivider(day: <the day the messages below were sent>)`. It words the day
  itself, the same way in every chat: "Today" when `day` falls on the same calendar day as `now`, "Yesterday" for the
  day before, and otherwise a short date with the month name, such as "Dec 10, 2026" or "10 ธ.ค. 2569" in Thai. Both
  days read in local time. `now` (null reads the clock) pins what today is, for a test or a screenshot. `label`
  replaces the built-in word or date, such as "New chat" for a boundary that is not a day, and is not empty. The row
  fills the width its parent gives, 40 px tall at the normal text size, with the label in a badge between two lines;
  `showDivider` (true by default) false draws the label alone. `customStyle` (a `StratumChatDividerCustomStyle` with
  `labelColor` and `lineColor`, each null field keeping the theme's color) recolors one divider.

**Short example:** `StratumChatDivider(day: DateTime(2026, 12, 10))`

**Key props:** `day`, `now`, `showDivider`, `label`, `customStyle`, each described above.

**Variants:** today, yesterday, and an older date; the lines on and off; an own label.

**Slots:** —

**Responsive props:** —

**Accessibility:** The label reads as one node in reading order, so a screen reader announces where the day changes; the
side lines add no node. A long label wraps in its badge at any text scale, and the row grows taller.

**Related:** `StratumDivider` draws the side lines and `StratumBadge` the label.

**Catalog path:** Control / Chat divider

## Chat status

**When to use and not:** Show how far a message the user sent has got, under its bubble: sending, sent, read, or failed
with Retry and discard. A message the user received, or one a system actor sent, shows none.

- **`StratumChatStatus`** — add `StratumChatStatus(status: StratumChatSendStatus.sent)` under the bubble of a sent
  message. `status` (`StratumChatSendStatus.sending`, `sent`, `read`, or `failed`) is required and follows what the app
  passes back: the status resends or removes nothing itself. Sending draws a spinner, sent one check, and read two
  checks, each in the secondary icon color at the design's size (8.25 px wide for one, 11.75 px for two) inside a 16 px
  box, 4 px in from its start edge. Failed draws a Retry button and a discard icon button in the destructive look, each
  only when its callback is set:
  `onRetryPressed` for Retry and `onDiscardPressed` for discard; a failed status with neither draws a failure icon.
  `statusLabel` replaces the words a screen reader reads for sending, sent, and read; `retryLabel` and `discardLabel`
  replace the button names; `failedAnnouncement` replaces "Message not sent. Retry". None is empty. The change between
  two looks swaps the glyph over the theme's status motion, at once while the app reduces motion. `customStyle` (a
  `StratumChatStatusCustomStyle` with `checkColor` and `failureIconColor`, each null field keeping the theme's color)
  recolors one status; Retry, the discard button, and the spinner keep their own looks.

**Short example:** `StratumChatStatus(status: StratumChatSendStatus.failed, onRetryPressed: resend, onDiscardPressed:
remove)`

**Key props:** `status`, `statusLabel`, `retryLabel`, `discardLabel`, `failedAnnouncement`, `onRetryPressed`,
`onDiscardPressed`, `customStyle`, each described above.

**Variants:** sending, sent, read, and failed; a failed status with Retry only, discard only, both, or neither.

**Slots:** —

**Responsive props:** —

**Accessibility:** Sending, sent, and read read as text in English or Thai; sent and read differ by one check against
two, never by color. A change into failed announces "Message not sent. Retry" once and assertively, and a rebuild that
stays failed announces nothing. Tab moves from Retry to discard, and Enter or Space presses the focused one; both keep
a 44 by 44 target.

**Related:** `StratumButton` draws Retry, `StratumIconButton` the discard button, and `StratumSpinnerIndeterminate` the
spinner.

**Catalog path:** Control / Chat status

## Chat tools

**When to use and not:** Build the control row of a chat message input: file, camera, media, and emoji tools, then the
send button. A chat input placed in a product screen takes the chat message input instead.

- **`StratumChatTools`** — add `StratumChatTools(canSend: composerHasText, onAttachFilePressed: pickFile,
  onSendPressed: send)`. The row is dumb: it reads no field, so the composer passes `canSend`, and the composer owns the
  rule for when a message can go. A tool shows only when its show flag (`showFile`, `showCamera`, `showMedia`,
  `showEmoji`, each true by default) is on and its callback (`onAttachFilePressed`, `onTakePhotoPressed`,
  `onAddMediaPressed`, `onAddEmojiPressed`) is set, so none is a dead control. The tools sit side by side at the start and send at the end edge, and the row insets itself 8 px at the start and 4 px at the end, so a standalone row needs no padding of its own. Send always shows: `canSend` false, or a
  null `onSendPressed`, disables it. While `streaming` is true and `onStopPressed` is set, send becomes stop, pressing `onStopPressed`, and the
  swap runs over the theme's send and stop motion, at once while the app reduces motion. `attachFileLabel`,
  `takePhotoLabel`, `addMediaLabel`, `addEmojiLabel`, `sendLabel`, and `stopLabel` replace the built-in names; none is
  empty. The tools draw the secondary icon color and send the paper plane at fill weight in the brand color, grey while it
  cannot send; the media tool draws a square-framed picture. `disabled` fades the row to half, draws the tools in the
  primary icon color, and runs no callback. `customStyle` (a `StratumChatToolsCustomStyle` with `toolColor`
  and `sendColor`, each null field keeping the theme's color) recolors one row.

**Short example:** `StratumChatTools(canSend: hasText, streaming: replying, onAddEmojiPressed: openEmoji,
onSendPressed: send, onStopPressed: stop)`

**Key props:** `showFile`, `showCamera`, `showMedia`, `showEmoji`, `canSend`, `streaming`, the six label props,
`disabled`, the six callbacks, and `customStyle`, each described above.

**Variants:** every tool, emoji only, no tools; send ready, send disabled, and stop while streaming; a disabled row.

**Slots:** —

**Responsive props:** —

**Accessibility:** Every control is icon-only, so each reads its label as a button name, in English or Thai. Tab moves
across file, camera, media, emoji, and send, and Enter or Space presses the focused one; each grows to the platform's
tap target minimum: 48 by 48 on Android, 44 by 44 on iOS, 24 by 24 on desktop and web.
A disabled row and a disabled send read as disabled buttons with their labels. Under high contrast every icon draws at full primary strength.

**Related:** `StratumIconButton` draws each control.

**Catalog path:** Control / Chat tools

## Chat message

**When to use and not:** Show one sent or received message of a conversation, with its text and files in one bubble and
its pictures under it. A system event such as "User joined" takes the inline alert, and the scrolling conversation takes the chat view.

- **`StratumChatMessage`** — add `StratumChatMessage(sender: 'Anna', text: 'Hi', time: sentAt)`. `sender` is required and
  a screen reader reads it first; `semanticsLabel` replaces it. An incoming message draws the `avatar` (a picture, else
  the initials of `sender`; `showAvatar: false` keeps its room, so grouped messages line up) and a surface bubble whose
  tail sits at its bottom start. An outgoing one (`outgoing: true`) draws no avatar and a blue bubble at the end edge,
  tail at its bottom end, with white text. The tails and sides mirror in right-to-left. The bubble holds, from the top,
  the `cover` (any widget, edge to edge), the `title` over a divider, the `above` slot, the text, the files, and the
  `actions` (a list of buttons, drawn in a small `StratumBottomActions` bar padded 12 px on every side: the last button
  takes the primary role, the ones before it the secondary, tertiary, and negative roles, and a button that sets no
  `size` draws small; more than four, with Reply, wrap in a row of their own). The text shows whole, never cut; `textBuilder` draws it in place of `text`. The pictures
  draw in one row 8 px under the bubble, as wide as it (at least 216 px), with no bubble of their own when the message
  holds nothing else, and `below` follows them. `attachments` takes `StratumChatAttachment`s: the pictures draw under
  the bubble and the files inside it.
  A picture is a button only when `onMediaPressed` is set, and a file row a link only when `onFilePressed` is set; the
  app opens them. `badge` puts a short word above the bubble.
- **Time and status** — `time` reads "5 min ago" and "3 hr ago" for a day, then the short date and clock time of the
  locale, in English or Thai; `now` sets the moment it counts from (null reads the clock) and `showTime: false` hides it.
  `edited: true` adds the edited word and `deleted: true` replaces the text and attachments with the deleted word;
  `editedLabel` and `deletedLabel` replace those words. An outgoing message draws `status` (a `StratumChatSendStatus`)
  beside the time; Retry and the discard icon show only for a failed status with `onRetryPressed` or `onDiscardPressed`
  set. `customStyle` (a `StratumChatMessageCustomStyle` with `bubbleColor`, `textColor`, and `timeColor`, each null field
  keeping the theme's color) restyles one message and is the escape hatch of a contrast exception.
- **Reply and menu** — `onReplyPressed` draws a Reply button (named by `replyLabel`) first in the action bar, adds the
  screen reader's Reply action, and lets a swipe of the bubble toward the start edge start the reply; a deleted message
  offers none. `onLongPress` and `onSecondaryTap` get the global position of the press or click on the bubble and draw no
  menu; `onLongPress` also answers the screen reader's Message options action (`messageOptionsLabel` renames it) and Shift+F10
  or the context-menu key with the centre of the bubble, and then makes the message a tab stop. A deleted message draws
  nothing in `below`.

**Short example:** `StratumChatMessage(sender: 'Anna', text: 'See you at nine', time: sentAt, outgoing: true, status:
StratumChatSendStatus.sent)`

**Key props:** `sender`, `avatar`, `title`, `text`, `textBuilder`, `attachments`, `time`, `now`, `status`, `badge`,
`cover`, `actions`, `above`, `below`, `outgoing`, `edited`, `deleted`, `showAvatar`, `showTime`, `semanticsLabel`,
`editedLabel`, `deletedLabel`, `replyLabel`, `messageOptionsLabel`, `onMediaPressed`, `onFilePressed`, `onRetryPressed`, `onDiscardPressed`,
`onReplyPressed`, `onLongPress`, `onSecondaryTap`, `customStyle`, each described above.

**Variants:** incoming and outgoing; the four statuses; title, cover, and actions; pictures and files; edited, deleted,
and grouped; the custom looks.

**Slots:** `cover`, `textBuilder`, `above`, `below`, and `actions`.

**Responsive props:** —

**Accessibility:** The message is one node that reads "sender: title. text" (`semanticsLabel` replaces that), and the
files, actions, pictures, time, and status follow as its own nodes in that order, so each control stays reachable. Tab moves through the file names, the actions, the pictures, and Retry in reading order, and each keeps
the platform's smallest tap target (48 px on Android, 44 px on iOS, 24 px on desktop and web). Under 200% text scale the
text, the title, and the time wrap. A failed message shows the Retry text and an icon, never color alone. The outgoing
bubble draws white text on the brand blue as the design does, 3.76:1 in the light theme and 5.25:1 in the dark theme;
under high contrast a stronger blue lifts the light theme to 5.25:1.

**Related:** `StratumCircleAvatar`, `StratumBadge`, `StratumMediaAttachment`, `StratumFileAttachment`,
`StratumBottomActions`, and `StratumChatStatus` draw its parts; `StratumChatDivider` marks the days between messages.

**Catalog path:** Control / Chat message

## Chat message input

**When to use and not:** Let the user write a message and attach files or images at the bottom of a chat thread. A
thread that is read-only takes no composer; pass `disabled` or leave it out. Text that needs formatting takes a rich text
editor.

- **`StratumChatMessageInput`** — add `StratumChatMessageInput(thread: 'Support team', onSend: send,
  onAttachFilePressed: pickFile)`. It takes the width its parent gives and sends nothing itself: `onSend` gets the text as
  typed, then the composer clears the field and keeps focus in it, so the next message can follow at once. The field is a text
  editor, in one box with the tools under it and the chips under the tools, that grows from one line to five, then scrolls
  inside, at once while the app reduces motion. Focus draws a 2 px ring inside the box edge in the normal border color;
  hover only changes the border color.
  `thread` names the field for a screen reader as "Message" and the thread; `fieldLabel` replaces that name and
  `placeholder` the built-in "Send a message…". A tool shows only when its callback (`onAttachFilePressed`,
  `onTakePhotoPressed`, `onAddMediaPressed`, `onAddEmojiPressed`) is set; a null `onSend` leaves send disabled. Send runs
  when the field holds text that is not blank, or `uploads` holds a finished one, and no upload is still on its way;
  `streaming` with `onStopPressed` set swaps send for stop, pressing `onStopPressed`.
- **`uploads`** — pass a list of `StratumChatUpload(id:, name:, preview:, uploading:)`, one chip each. `uploading: true`
  draws a spinner on the chip and keeps send off until it ends. `preview` is an `ImageProvider`; null shows the file
  name. `onUploadRemoved` draws a remove button on each chip and gets the upload it removes; null draws none.
- **Labels** — `attachFileLabel`, `takePhotoLabel`, `addMediaLabel`, `addEmojiLabel`, `sendLabel`, and `stopLabel` replace the
  tool names; `removeUploadLabel` and `uploadingLabel` are functions of the file name that replace a chip's remove name
  and its name while it uploads. None is empty.
- **`errorText`** — a non-null text draws the error look with the text and a glyph under the field, and announces it.
- **`above`** — a slot over the field, where a reply bar goes; `onCancelled` runs on Esc.
- **`controller`, `focusNode`** — pass either to read the text or hold the focus; the composer keeps its own otherwise.
- **`customStyle`** — a `StratumChatMessageInputCustomStyle` with `tools` (a `StratumChatToolsCustomStyle`) and
  `chipSide`; each null field keeps the theme's value.

**Short example:** `StratumChatMessageInput(thread: room.name, uploads: attached, errorText: failed ? 'Not sent' : null,
onSend: send, onUploadRemoved: detach, onAddMediaPressed: pickMedia)`

**Key props:** `thread`, `uploads`, `above`, `placeholder`, `fieldLabel`, `errorText`, `streaming`, `disabled`, the
callbacks, `controller`, `focusNode`, and `customStyle`, each described above.

**Variants:** empty, typed, grown to five lines, error, streaming, and disabled; chips finished, uploading, and with no
picture; a reply bar in the above slot.

**Slots:** `above`.

**Responsive props:** —

**Accessibility:** The field reads as a multiline text field named by the thread. Tab moves from the field to the
tools, then to the chips. On a hardware keyboard Enter sends and Shift with Enter adds a line; a touch keyboard's Enter
adds a line. Each chip reads its file name, with Loading after it while it uploads, and its remove button reads Remove
and the name. Every control keeps the platform's tap target size.

**Related:** `StratumTextArea` shares the field's editor, `StratumChatTools` the row under it, and `StratumImage` each chip.

**Catalog path:** Control / Chat message input

## Chat view

**When to use and not:** Show one conversation on a screen: the messages in a list that opens at the newest one, and the
composer under it. A single message takes the chat message, and replies under a post take the comments block. The view
fetches, stores, and sends nothing: the app owns the messages and answers what the view asks.

- **`StratumChatView`** — add `StratumChatView(messages: thread, currentUser: me, thread: room.name, onSend: send)`.
  `messages` (a list of `StratumChatMessageData`, oldest first) and `currentUser` (a `StratumChatUser`) are required;
  `currentUser`'s messages sit at the end edge and never count as unread. Message ids must be unique and never change
  for one message, and a new list passed on each change makes the view compare by id: a message appended at the end
  scrolls in, a longer list with older messages at the front keeps the reader's place, and any other change redraws
  the list while the reader keeps their place. A new `thread` name starts the view over: it opens at the newest message and
  drops the draft, the reply, and the unread count. The view fills the height its parent gives, with the composer at the bottom, and a conversation shorter
  than the list sits at the bottom, next to the composer. The keyboard opening keeps the reader's place.
- **Opening and following** — the list opens at the newest message and follows a message that arrives while it sits at
  the bottom, and the reader's own message from anywhere. While the reader looks back it holds its place, and a pill
  counts the messages from others in text ("3 new messages"); a tap on it jumps to the first unread message, at the top
  of the list, and calls `onJumpToUnreadPressed` as the jump starts. A jump button returns to the newest message once the list sits more than one viewport above
  it. `newMessagesLabel` (a function of the count) and `jumpToLatestLabel` replace their built-in words.
- **Older messages** — `hasOlder: true` with `onLoadOlder` set calls it once when the reader reaches the top and shows a
  spinner row until the app passes a longer `messages` list or sets `hasOlder` false. With `hasOlder` false nothing is
  asked and no row shows.
- **`firstLoad`** — a `StratumChatFirstLoad`: `loading` shows a skeleton of messages, `failed` shows `loadErrorText` and
  a Retry button (named by `retryLabel`) only when `onLoadRetryPressed` is set, and `done` (the default) shows the
  messages, or `emptyLabel` above the composer when there are none.
- **Message callbacks** — `onRetryPressed` and `onDiscardPressed` get the failed message, and show their button only when
  set; `onMediaPressed` and `onFilePressed` get the tapped attachment, and make a picture a button and a file row a
  link only when set; the "+N" count of the attachments a message does not show stays plain text in the view, so the app
  opens the whole set from an attachment that shows. `now` sets the moment each message's time and day label count from; null reads the clock and the
  view words them again as a minute, an hour, or the day turns, while a passed `now` never refreshes by itself.
- **Replies** — `onReply` turns on starting a reply: a Reply button in each message's action bar, a swipe of the bubble
  toward the start edge (the mirror in right-to-left), and the screen reader's Reply action; none shows without it, nor
  on a deleted message. A reply bar then shows the quoted message above the composer, inset from each side by the box
  radius, until Esc, its ×, or the send. `onReply` fires with the quoted message when the reply is sent, right before `onSend`, so the app attaches the quote
  to the message it makes; a dropped reply calls nothing, and the focus stays in the field. A message whose `replyTo`
  names a loaded message shows a quote that jumps to it on a tap; one whose message is not loaded reads
  `originalMessageLabel` ("Original message"), calls `onQuotedMessageRequested` with its id, and is plain without that
  callback. `replyLabel`, `replyToLabel` (a function of the author), and `closeLabel` replace the Reply word, the bar's
  first line, and the name of its ×.
- **Reactions** — a message's `reactions` draw as chips under the bubble, the reader's own with a brand fill and a thicker brand
  border, at the same size and text weight as the others; none draw for no reactions or a deleted message. `onReactionPressed` gets the message and the
  reaction and makes each chip a button; the app toggles it and passes the new list back, the one source of truth.
- **Typing** — `typingUsers` shows "Anna is typing" under the list, naming each person, and nothing when empty;
  `typingLabel` (a function of the names joined by commas) replaces the wording; two or more names read "are typing".
  The line draws in the secondary text tone, inset from the list edge by the composer's padding plus its box radius so
  it starts where the box's straight edge begins. The line takes room under the list without moving a reader who looks
  back. Its three dots rise, brighten, and grow in a soft sine wave, one loop every 1.2 s, and stand still under reduced
  motion. They loop while anyone types, so a widget test that sets `typingUsers` pumps a fixed duration:
  `pumpAndSettle` never settles.
- **Edit and delete** — `editedLabel` and `deletedLabel` replace the edited and deleted words. `editing` puts a message
  in edit mode: the composer loads its text, a send calls `onEditSubmitted` instead of `onSend`, and Esc clears the
  composer and ends the edit inside the view, leaving the message as it was, and calls `onEditCancelled`; the app then
  sets `editing` to null, and passing the message again after that null starts the edit again; the same message with no null in between does not. Starting a reply ends an edit the same way.
  The view draws no Delete or Edit button: both belong in the app's own menu.
- **AI assistant** — a `StratumChatMessageData` with `isAssistant: true` draws its `text` as markdown (headings, lists,
  tables, quotes, alerts, code) in the theme's tokens, with Copy and Regenerate buttons in its action bar; any other
  message keeps plain text and no bar. While `streaming` is true the text is revealed at the greater of 40 dp per
  second and the hidden width over 1.05 s, on a linear curve, and shows at once under reduced motion or when the
  message arrives whole. Any message that streams turns the send button into Stop; `onStopPressed` is called when it is
  pressed, and with it null the send button stays. `onCopyPressed` and `onRegeneratePressed` get the message and show
  their button only when set (Regenerate waits until `streaming` is false); the view never writes the clipboard, so the
  app does. `onCodeCopyPressed` gets the code of a code block and draws that block's copy button only when set.
  `onLinkOpened` gets the URL of a link: only an absolute http, https, or mailto URL is a link, and every other URL,
  and every link while it is null, reads as plain text; an image is never fetched and reads as its alt text.
  `stopLabel`, `copyLabel`, `regenerateLabel`, and `alertNoteLabel`, `alertTipLabel`, `alertImportantLabel`,
  `alertWarningLabel`, `alertCautionLabel` replace the built-in words, in English or Thai. A message the reader scrolled
  up from does not move while a streamed message grows.
- **Message menu** — `onLongPress` and `onSecondaryTap` get the message and the global position of the press or click;
  the view draws no menu, the app draws its own there. `onLongPress` also answers the screen reader's "Message options"
  action (`messageOptionsLabel` renames it) and Shift+F10 or the context-menu key on a focused message, with the centre
  of the bubble; each message is then a tab stop with a focus ring.
- **Grouping and width** — consecutive messages of one sender within 5 minutes form a group with the avatar and time on
  its last message, and a divider reads Today, Yesterday, or a short date where the day changes. A bubble hugs its text up
  to 75% of the content width, and the content stays near 720 px wide and centred in a wide window. Place the view in a
  screen, a sheet, or a side panel: it fills its parent, and the composer sits above the keyboard and the safe area that no
  ancestor already consumed.
- **Screen reader** — a message from another person is announced politely as "sender: text" when it arrives, never the
  reader's own, and a send that turns failed is announced assertively as "Message not sent. Retry" (the plain failed word
  when neither `onRetryPressed` nor `onDiscardPressed` is set), whether or not that message is built. Neither moves focus.
- **`customStyle`** — a `StratumChatViewCustomStyle` with `textColor` (the empty text and the error text of a failed first
  load), `pillStyle` (a `StratumButtonCustomStyle`), and `jumpButtonStyle` (a `StratumIconButtonCustomStyle`); each null
  field keeps the theme's value. The messages and the composer keep their own looks.
- **The composer** — `thread`, `uploads`, `errorText`, `placeholder`, `fieldLabel`, `onSend`, `onUploadRemoved`, and the four
  tool callbacks (`onAttachFilePressed`, `onTakePhotoPressed`, `onAddMediaPressed`, `onAddEmojiPressed`) go to
  `StratumChatMessageInput`; see Chat message input.

**Short example:** `StratumChatView(messages: thread, currentUser: me, thread: room.name, hasOlder: more,
onLoadOlder: loadOlder, onSend: send, onRetryPressed: resend)`

**Key props:** `messages`, `currentUser`, `thread`, `typingUsers`, `editing`, `firstLoad`, `hasOlder`, `now`, the labels, the callbacks (`onStopPressed`, `onCopyPressed`, `onRegeneratePressed`, `onCodeCopyPressed`, and `onLinkOpened` for an assistant), and `customStyle`, each
described above.

**Variants:** loading, failed, and empty first load; a thread opened at the newest message; a failed send; a composer
with an error.

**Slots:** —

**Responsive props:** —

**Accessibility:** Each message reads as one node, with its files, pictures, time, and status after it. The pill reads its
count as text and the jump button reads "Jump to latest"; both are buttons that Tab reaches before the composer. The
loading skeleton reads as one busy node, and a failed first load announces its error text. The list scrolls, jumps, and
pops its buttons at once while the app reduces motion.

**Related:** `StratumChatMessage` draws each message, `StratumChatMessageInput` the composer, `StratumChatMessageData`
the data, and `StratumLoadingMore` the spinner row.

**Catalog path:** Control / Chat view

## File attachment

**When to use and not:** List the non-image files attached to one chat message by name, such as a .zip, .pdf, or .docx.
Images take the media attachment instead, and a user who must rename or delete files opens a file detail panel.

- **`StratumFileAttachment`** — add `StratumFileAttachment(files: message.files, onFilePressed: openFile)`. `files` (a
  non-empty list of `StratumChatAttachmentFile`) is required. The first `visible` files (default 2, at least 1) show
  after a paperclip, each with its full name and extension; the count of the rest follows as "+ 3", with a space before
  the number. A file row (paperclip and name) is one link only when `onFilePressed` is set: a tap anywhere on it or Enter calls it
  with that file, and the app opens the file. The count is a link only when `onOverflowPressed` is set. With no callback each reads as plain text, so
  no link is a dead control. The count shows "+ 3" and reads "3 more files"; `moreFilesLabel` (a function of the hidden
  number) replaces that text. `fileLabel` replaces the words a screen reader reads for a file, "Report.pdf, document"
  in English or Thai by default. `customStyle` (a `StratumFileAttachmentCustomStyle` with `linkColor` and `iconColor`,
  each null field keeping the theme's color) recolors one attachment. A row is 32 px tall, padded 4 px on every side, in a list
  padded 6 px above and below and 8 px at each side, with 2 px between rows; a link row grows to the platform's smallest tap
  target (48 px on Android, 44 px on iOS, 24 px on desktop and web).
- **`StratumChatAttachment`** — the sealed model of one attachment of a chat message, read with a `switch`.
  `StratumChatAttachment.file(id: 'a', name: 'Report.pdf', kind: StratumFileKind.docs)` is a
  `StratumChatAttachmentFile`; `kind` picks the kind word when the extension names none. `StratumChatAttachment.media(id:,
  image:, aspectRatio:, caption:, name:)` (`aspectRatio` finite and above 0, asserted in debug builds) is a `StratumChatAttachmentMedia`, a picture the message shows as a thumbnail.
- **`StratumChatMessageData`** — one message of a chat list: `id`, `author` (a `StratumChatUser` with `id`, `name`, and
  an optional `avatar` image), `time`, `text`, `status` (a `StratumChatSendStatus`), `attachments` (pictures and files),
  `replyTo` (the id of the message it answers), `reactions` (a list of `StratumChatReaction` with `emoji`, `count`, and
  `mine`), `editedAt`, `deleted`, `streaming`, and `isAssistant` (an AI assistant's message). `id` never changes while
  the message lives; everything but `id`, `author`, and `time` is optional.

**Short example:** `StratumFileAttachment(files: [StratumChatAttachmentFile(id: 'r', name: 'Report.pdf')], onFilePressed:
open)`

**Key props:** `files`, `visible`, `fileLabel`, `moreFilesLabel`, `onFilePressed`, `onOverflowPressed`, `customStyle`, each described
above.

**Variants:** one, two, and five files; names and count as links, names only, or plain text.

**Slots:** —

**Responsive props:** —

**Accessibility:** Each name reads as a link, "name, kind word", such as "Report.pdf, document", in English or Thai.
Tab moves across the names and then the count in reading order, and Enter or a tap runs the callback with that file.
Each link keeps the platform's smallest tap target (48 px on Android, 44 px on iOS, 24 px on desktop and web) around the
drawn row. A name keeps its underline and the paperclip, so it never reads by color alone, and high contrast draws it at
full strength.

**Related:** `StratumLinkText` draws each name and the count, and `StratumFileKind` names the family of a file.

**Catalog path:** Control / File attachment

## Media attachment

**When to use and not:** Preview the images attached to one chat message in a compact row. Documents and other files take
the file attachment, and a user who must browse images at full size opens an image viewer from the tap.

- **`StratumMediaAttachment`** — add `StratumMediaAttachment(media: message.pictures, onMediaPressed: open)`.
  `media` (a non-empty list of `StratumChatAttachmentMedia`) is required. The row fills the parent's width (250 px when
  it gives none) and keeps its size before and after a picture loads. One picture takes that width and its own
  `aspectRatio`, no shorter than 100 px and no taller than 320 px: a very tall picture crops to 320 px, and a very wide
  one keeps 100 px. Two or more pictures are equal squares in one row, 8 px apart, each cropped to cover its square,
  and a load error draws the image's unavailable look in the same box. The first `visible` pictures show (default 3, at
  least 1); the count of the rest follows as "+2", with no space, in a square tile of the same size, on the light
  surface fill with the medium corner radius and a tertiary label. A picture is
  a button only when `onMediaPressed` is set: a tap, Enter, or Space calls it with that `StratumChatAttachmentMedia`, and
  the app opens the picture. The tile is a button only when `onOverflowPressed` is set. With no callback each reads as
  an image or as text, so no control is dead. `moreImagesLabel` (a `String Function(int hidden)`) replaces the words a
  screen reader reads for the tile, "2 more images" in English or Thai by default. `customStyle` (a
  `StratumMediaAttachmentCustomStyle` with `picture`, a `StratumMediaStyle`, and `badge`, a `StratumChipStyle` for the tile's box and label color,
  each null field keeping the theme's look) restyles one attachment. `StratumChatAttachmentMedia.tag` wraps a picture in
  a `SharedElement` with that tag, so it flies into a `showMediaViewer` item with the same `tag`; null joins no flight. The tag must be unique among the pictures the screen shows.

**Short example:** `StratumMediaAttachment(media: [StratumChatAttachmentMedia(id: 'a', image: photo, aspectRatio: 4 / 3,
caption: 'Beach at dusk')], onMediaPressed: open)`

**Key props:** `media`, `visible`, `moreImagesLabel`, `onMediaPressed`, `onOverflowPressed`, `customStyle`, each described
above.

**Variants:** one, one tall, one wide, two, three, four, and five pictures; pictures and tile as buttons, pictures only, or plain images.

**Slots:** —

**Responsive props:** —

**Accessibility:** Each picture reads its caption, else its file name, else the word "image", as alt text; a pressable one
reads it as an image button. The tile shows "+2" and reads "2 more images". Tab moves across the pictures in reading
order and then the tile, and Enter, Space, or a tap runs the callback. Each button keeps the platform's smallest tap
target (48 px on Android, 44 px on iOS, 24 px on desktop and web), growing around a picture too narrow for it and around
the tile. The tile carries the count as text, never by color alone, and its label draws in the tertiary text color of
the theme, in every theme.

**Related:** `StratumImage` draws each picture, and `StratumChatAttachment` is the model a
message holds its pictures and files in.

**Catalog path:** Control / Media attachment

## Scrollbar

**When to use and not:** Show the scroll position of a panel of fixed size whose content overflows, such as a sidebar, a
modal body, a code block, or a log viewer, with a handle that shows while the content scrolls. Dense content that
needs a handle at once, such as a data table or terminal output, sets `visibility` to `always`. A page that scrolls as a
whole, or a list that draws its own handle, takes none; a value the user sets on a range takes
`StratumHorizontalSlider`.

- **`StratumScrollbar`** — wrap a scroll view: `StratumScrollbar(controller: feedController, child:
  ListView.builder(controller: feedController, ...))`. `child` (the scroll view) is required; pass the scroll view's own
  `controller` to both, or leave it null to read the nearest `PrimaryScrollController`; the bar draws only while that
  controller's single position belongs to this scroll view (a desktop scroll view reads it only with `primary: true`), else it draws
  nothing and raises no error, under a route or without one. The scroll view's axis
  picks the bar's axis, and a vertical bar sits on the end side, the left, in a right-to-left app; a shortened
  horizontal bar sits at the start side, with each Windows arrow at its end of the track. The track is as long as the
  scroll view's viewport, so padding between the bar and the scroll view leaves the far end of the box empty. `look` (a
  `StratumScrollbarLook?`: `custom`, `macOs`, or `windows`; default null) picks the Figma `os` variant. A null `look`
  takes `customStyle.look`, then the app-wide `look` (see `StratumScrollbarStyle`), then `custom`; the running platform
  never picks it.
  By default the thumb shows while the content scrolls and fades out after it rests, and nothing draws while the content
  fits; `always` keeps the thumb visible while the content overflows. The
  thumb grows stronger under the pointer, and stronger still while dragged, darker in light mode and
  lighter in dark mode, on the theme's `fast` level with `Curves.easeInOutSine`; the `custom` and `macOs` thumbs also
  thicken, while the `windows` thumb already fills its bar and changes color only. Under reduced motion the thickness
  jumps and the color still fades. Pressing the track scrolls one viewport toward the press. The `windows` look adds an
  arrow button at each end: one press scrolls one step toward the arrow and holding repeats it (on a page view a press
  turns one page and holding does not repeat), and the arrows keep their
  physical direction in a right-to-left app; a track shorter than 54 px, with no room for a thumb, is split between the
  two arrows. `customWidth` (logical px, finite and above 0) sets the bar's thickness, which the thumb follows;
  `customHeight` sets the bar's length along the scroll axis, shorter than the viewport; `customStyle` sets this bar's
  own look. The bar hides the scroll view's built-in scrollbar. A mouse over the shown thumb, track, or Windows arrow
  shows the arrow cursor, even inside a text field. It takes no focus and adds no screen reader node. A
  disabled `StratumTextArea`, `StratumTextInput`, or `StratumTagInput` draws no part of its bar, in any look.
- **`StratumScrollbarLook`** — `custom` is the Stratum bar: an 8 px bar with a 4 px thumb colored by the theme's
  `misc.scrollbar` token; `macOs` is a 15 px bar with an 11 px pill thumb (`misc.scrollbar-macos-thumb`) and a hairline
  edge (`misc.scrollbar-macos-border`) over no track; `windows` is a 16 px bar with a square thumb
  (`misc.scrollbar-windows-thumb`), a filled track and arrow buttons (`misc.scrollbar-windows-track`), and arrow glyphs
  (`misc.scrollbar-windows-arrow`). Each look takes the mode's colors.
- **`StratumScrollbarMetrics`** — `StratumScrollbarMetrics.of(StratumScrollbarLook.macOs)` gives the sizes a
  look draws: `barThickness`, `crossPadding`, `mainPadding`, `thumbThickness`, `hoverThumbThickness`, `thumbRadius`,
  and, for the Windows arrows, `buttonLength`, `arrowStep`, `arrowRepeatDelay`, and `arrowRepeatInterval`.
  It holds no color; the theme roles above paint.
- **`StratumScrollbarStyle`** — `StratumScrollbarStyle(look: StratumScrollbarLook.windows, thumbColor: color,
  trackColor: color, thumbRadius: 0, visibility: StratumScrollbarVisibility.always)` sets this bar's own look, thumb
  color, track fill, thumb radius, and visibility; a field left null takes the app-wide value below, then the look's. A
  `visibility` null at both levels runs the bar on-scroll, and a `look` null at both levels draws `custom`; the bar's
  `look` param wins over both.
  Set the same fields app-wide under `StratumScrollbar` in `componentPartDefaults`
  (`{StratumScrollbar: StratumScrollbarStyle(look: StratumScrollbarLook.windows)}`): every bar, the ones the layout
  scroll views draw included, follows it, except that the media viewer's bar keeps the `custom` look, and a bar's own `customStyle` wins field by field. A
  `WidgetStyle` under `StratumScrollbar` in the styles map throws a `FlutterError`.
- **`StratumScrollbarVisibility`** — `always` (set per bar with `StratumScrollbarStyle(visibility:
  StratumScrollbarVisibility.always)`, or app-wide) keeps the thumb visible while the content overflows. `onScroll`, the
  default, hides the bar at rest, shows it while the content scrolls by any input (drag, wheel, keys, track press, or
  code), then fades it out after a 1200 ms wait; the fade-in runs on the theme's `fast` level and the fade-out on its
  `slow` level, both with `Curves.easeInOutSine`. A scroll during the fade-out shows the bar again at once and restarts
  the wait. A bar with no `visibility`, its own or app-wide, runs as `onScroll`; at rest the clipped edge is the cue
  that content overflows, and in `always` mode the thumb is.

**Short example:** `StratumScrollbar(controller: feedController, child: ListView.builder(controller: feedController,
itemCount: 40, itemBuilder: <build one row>))`

**Key props:** `child`, `controller`, `look`, `customWidth`, `customHeight`, and `customStyle`, each described above.

**Variants:** `look` (three) on a vertical and a horizontal scroll view; a scroll view that fits draws nothing.

**Slots:** —

**Responsive props:** —

**Accessibility:** The bar takes no focus and adds no screen reader node; the scroll view reports its own position, and
the arrow keys, Page Up, Page Down, Home, and End scroll the focused scroll view. Pressing the track scrolls one
viewport and a Windows arrow button scrolls one step and repeats while held, so dragging is never required. On a page
view it turns one page and does not repeat. The 4 px custom thumb is under the 24 px target size and its color at rest is
under 3:1 contrast on white, so the keys and the track press are the equivalent paths and the thumb grows stronger under
the pointer, darker in light mode and lighter in dark mode. Under reduced motion an on-scroll bar
keeps the same fades and 1200 ms wait; only the hover and drag change in thickness jumps. In `onScroll` mode the clipped
edge is the cue that content overflows at rest. A hidden `onScroll` bar lets touch and pen through to the content
beneath (no track press, thumb drag, or arrow press acts); a mouse reveals it by hovering its strip, and the press then
acts on the shown bar.

**Related:** `StratumScrollbar` reads the theme color of its look: `misc.scrollbar` for `custom`, the
`misc.scrollbar-macos-*` colors for `macOs`, and the `misc.scrollbar-windows-*` colors for `windows`; the scroll views of
`layout.md` take their own scrollbar.

**Catalog path:** Control / Scrollbar

## Menu item

**When to use and not:** Describe one row of a menu, a command, a destination, or a selectable value. `StratumPopupMenu` opens the rows.

- **`StratumMenuItem`** — a sealed value with one factory per row kind, so a part a kind never draws cannot be passed.
  `StratumMenuItem.action(label: 'Copy', shortcut: <a StratumKeyboardShortcut>, onPressed: <run it>)` is a command;
  `isDestructive: true` draws the row for an action that deletes or cannot be undone, and it goes last, after a
  divider; its description is a faded red, at full opacity in high contrast. The action, checkbox, radio, and toggle rows also take `description` (two lines at most), `lead`,
  `leadStyle`,
  `badge` (a `StratumMenuItemBadge`), and `shortcut` (a `StratumKeyboardShortcut` that a `StratumShortcutScope`
  above the menu declares and runs; the row shows its resolved keys while the hint visibility shows them, ends its
  screen reader name with the key names, and binds no key), where each null part is hidden. Where the keys would cut the
  label to less than half the row's width, the row hides them, keeps the key names in its name, and shows them again
  once it grows; the shortcut still runs. An action row with a
  `shortcut` and no `onPressed` or `submenu` runs the shortcut on a press and closes the menu; one whose shortcut is off
  or disabled is dimmed, takes no focus, and runs nothing, unless it has a `morePopover` or is `loading`, which keep it
  from going inert. A checkbox, radio, or toggle row only shows
  the keys, and keeps its own press. Those four and the slot take `disabled`, which fades the row; those four take
  `loading`, which draws a skeleton in its place. An action row also takes `submenu` (a list of rows that opens beside the row
  and shows a caret; in a sheet it opens as a page of that sheet instead, see Popup menu), and `morePopover` (the content of a more button's popover, a plain `Widget`) with its
  `moreButtonLabel`; in a sheet the more button opens that content as a page of the sheet instead, titled with the row's label, see Popup menu. One row takes `submenu` and `morePopover` together, and draws the more button
  before the caret. A tap, Enter, or Space on that row opens the submenu, and on the button opens the popover. A rest of the
  pointer on the row opens the submenu; a rest on the button opens nothing and leaves an open submenu open. The arrow key
  toward the end of the text moves focus from the row to the button, then opens the submenu; the one toward the start
  moves focus from the button back to the row, and a closed submenu gives focus back to the row. A row with a `submenu`
  runs no `onPressed`, and a `morePopover` needs a not empty `moreButtonLabel`; a debug build asserts on each.
- **Choice rows** — `StratumMenuItem.checkbox`, `.radio`, and `.toggle(label:, value:, onChanged:)`. A checkbox or
  toggle row flips `value` and keeps the menu open; a radio row sends a pick (`true`), never a clear, and closes it.
  They take no submenu or more button. With a null `onContentPressed` (the default) the whole row is one target. Set
  `onContentPressed` to split the row for a setting that also has a page of its own: a line then stands between the control
  and the text, and each side is its own target with its own hover and press tint. The control side does what the whole
  row does without it. The text side, which holds the lead, label, badge, shortcut keys, and description, runs
  `onContentPressed`, sends no value, and closes the menu. A null `onChanged` silences the control side alone; `disabled`
  and `loading` block both sides. The row's `shortcut` never runs `onContentPressed`. Every key that reaches a split row
  lands on its control. The arrow key that points at the other side on the screen moves focus there and back: in
  left-to-right text, Right Arrow goes from a checkbox or radio to its text, and Left Arrow from a toggle to its text; in
  right-to-left text the two swap. Up and Down Arrow leave the row from either side, and Enter or Space presses the side
  that holds focus. The text side is no Tab stop of its own, and a pointer that rests on a side moves focus to it.
- **Other rows** — `StratumMenuItem.textField(semanticLabel:, controller:, placeholder:, onChanged:)` is a search field
  named by its required `semanticLabel`; `StratumMenuItem.groupHeading('Favorites', badge: StratumMenuItemBadge.count(4))` is a title that takes
  no focus and no tap unless it has a `submenu`; `StratumMenuItem.divider()` is a line that takes no focus; `StratumMenuItem.slot(child:,
  semanticLabel:, disabled:, onPressed:)` is a row the app draws, and a slot with `onPressed` needs a `semanticLabel`
  (a debug build asserts without one). A group heading also takes `lead` and `leadStyle`, and `right`, a custom widget
  at its end after the badge. The `right` content is drawn only: it takes no tap and no focus, and a screen reader reads
  nothing for it. It shows at its own width while the label and the badge fit beside it. When they do not, it keeps half
  the heading, or the room they leave when that is more, and the rest is cut off rather than scaled, wrapped, or
  ellipsized. The content gets less than half beside a count badge, which keeps its width, or when the `lead` and the
  padding leave less. A group heading also takes `morePopover` with its `moreButtonLabel`, which draw a more button at its
  end, after `right`; a debug build asserts on a missing or empty `moreButtonLabel`. A tap, Enter, or Space on the button
  opens the popover. On a heading with no `submenu`, the heading itself still takes no press, and Up and Down Arrow stop
  on the button, while opening the menu, Home, End, and a typed character skip it; a menu with no row and no text field to
  focus opens on it. On iOS and Android the heading is a little taller, so the button's tap area fits inside it.
- **A group heading with a `submenu`** — `StratumMenuItem.groupHeading('Favorites', submenu: <rows>)`, alone or with
  `morePopover`. The whole heading, its `right` content included, then works as an action row with a `submenu` does: a tap,
  Enter, Space, a rest of the pointer, or the arrow key toward the end of the text opens the submenu beside it, and every
  key that moves focus treats it as a row. It keeps the heading's text style and draws a caret last. With `morePopover`
  too, the keys and the pointer rest are those of an action row with both, and Up and Down Arrow pass the button. On iOS and Android it is
  48 px high or more.
- **`StratumMenuItemBadge`** — what a row or group heading shows as its badge: `StratumMenuItemBadge.text('New')` for a
  short word, a short status included, or `StratumMenuItemBadge.count(12)` for a number. `max` defaults to 99, and a
  larger count shows as `99+`. A debug build asserts on an empty text and on a `max` of zero or below. The row picks the
  badge's size and color: a count is filled red, and a text is subtle black, or subtle red on a destructive row.
  A long text takes at most half the row, or less when the parts beside it leave less room, and ends in an ellipsis.
  A count is never cut: when the row has no room for it, the whole count scales down.
- **`lead` and `leadStyle`** — the mark before a label, a `StratumIconContent`: `StratumIconContent.icon(Icons.copy)`,
  `.emoji('🎉')`, `.squareAvatar(initials: 'TH')`, or `.circleAvatar(initials: 'JC', image: <an ImageProvider>)`. An
  avatar takes `initials`, not a name. A checkbox or radio row draws its control first, then the lead, then the text;
  every other row draws the lead first. `leadStyle` is a `StratumIconStyle`: `ghost` (default), `subtle`, or `filled`. The
  row picks the lead's size, and a group heading draws it at 24 px at every size. A ghost glyph is red on a destructive
  row, and every other lead keeps its own colors. See
  [Icon](display.md#icon) for what each content and style draws.

**Short example:** `StratumMenuItem.action(label: 'Copy', lead: StratumIconContent.icon(Icons.copy), leadStyle:
StratumIconStyle.subtle, onPressed: <run it>)`

**Key props:** `label`, `description`, `lead`, `leadStyle`, `badge`, `shortcut`, `right`, `submenu`, `morePopover`,
`moreButtonLabel`, `isDestructive`, `disabled`, `loading`, `value`, `onChanged`, `onContentPressed`, `semanticLabel`,
`placeholder`, `controller`, `child`, and `onPressed`, each described above. The row's lengths come from
`StratumMenuItemMetrics.of(size)`, and a menu row takes no `metrics:`, unlike other components.

**Variants:** action, destructive action, checkbox, radio, toggle, text field, group heading, divider, and slot, each
normal, disabled, or loading where it takes them.

**Slots:** `right`, `morePopover`, and the slot row's `child`.

**Responsive props:** —

**Accessibility:** A row reads as a menu item, menu item checkbox, or menu item radio by its kind, with its checked
state; a toggle reads its on or off state. A split row reads as two items by one name: the control side with that state and
the key names, and the text side as a menu item with no state, which reads the badge. Both read the description. A group
heading with no `submenu` reads as a heading, and it and a divider take no
focus. A heading with a `submenu` takes focus as a row and reads as a menu item, expanded or collapsed, not as a heading.
A heading with a more button reads first, then the button, named by `moreButtonLabel`.
A row or heading reads its badge once, as the value, and a loading row reads none. The lead is not read, so the label
carries the meaning.
A slot with `onPressed` and a text field are named by `semanticLabel`. A row that shows shortcut caps, or hides them for lack of room, ends its name with
a comma and the key names, and the caps are not read again. A destructive row carries a verb label, so its red is not
the only cue.

**Related:** `StratumKeyboardShortcut` and `StratumShortcutScope` declare a row's shortcut; `StratumPopupMenu` opens the
rows.

**Catalog path:** Control / Menu / Menu item

## Popup menu

**When to use and not:** Reveal a list of rows, actions or options, from a button or an overflow control without leaving
the page. Main navigation takes a side navigation menu, and a value that must stay visible after the menu closes takes a
dropdown.

- **`StratumPopupMenu`** — `StratumPopupMenu(triggerLabel: 'Edit', items: [StratumMenuItem.action(label: 'Copy',
  onPressed: <run it>)], child: <the trigger>)` wraps `child`, the control that opens the menu, and names it for a screen
  reader with `triggerLabel` (required); the trigger reads as expanded while the menu is open. A tap, a click, Enter,
  Space, or Down Arrow opens it and moves focus to the first enabled row, passing over a disabled first row. Esc, a tap
  outside, or a back press closes it with no change and returns focus to the trigger; in the anchored menu Tab closes it
  with no change and moves focus to the next stop after the trigger, and Shift+Tab closes it and returns focus to the
  trigger. In a sheet Tab and Shift+Tab never close it: the rows are one Tab stop, so Tab moves focus on to the sheet's
  next stop (its drag handle) and Shift+Tab to the previous one, wrapping at either end, and a Tab back into the rows
  lands on the row that last held focus, on its control when the row is split; on a submenu page the page's Back button is
  the first stop, before the rows, and a sheet whose rows all take no focus opens with focus on its text field, else on its first group heading's more button,
  else on its drag handle. A route pushed over the menu closes it too.
  A press on a control inside `child` that takes the tap itself, such as a plain `GestureDetector` or a second Stratum
  tap surface, runs that control and leaves the menu as it was; only the first Stratum tap surface in `child`, the one
  that names the trigger and takes a tap, or a child with no tap of its own opens it, and `controller` (a
  `StratumOverlayController`) opens and closes it from code, `size` takes a `WidgetSize` (default the theme's), `customWidth` sets its width in logical px, `customHeight` caps its height so the rows scroll past it (under an app-wide macOS or Windows scrollbar look the end padding, of the popup or the sheet list, widens to the bar's 15 or 16 px where the menu draws a scrollbar, as on desktop platforms, so the bar covers no row), `disabled` leaves
  it closed on a press, and `themeMode` is its other parameter. Below the tablet window size the rows open in a modal
  layout (a bottom sheet) instead of beside the trigger, and `menuStyle` (`StratumMenuStyle.bottomSheet` or
  `.floating`) picks which; the choice is made when the menu opens, and `customWidth` and `customHeight` apply to the
  anchored menu only. `sheetTitle` (a `String`, default null) shows a title above the rows of the sheet, in the header style; the
  Dropdown and TagDropdown pass their `label`. From the tablet size up `menuStyle` and `sheetTitle` do nothing and every menu shows anchored. Below the tablet size a menu with a
  submenu or more-button row shows in a sheet like any menu. In a sheet a submenu row opens its submenu as a page of the same sheet,
  titled with the row's label (a hover opens nothing there), and a page inside it can open a further page. Back, Esc, Android back, or the
  arrow key toward the start of the text leaves a page with focus back on the row; a pick on any page closes the whole sheet.
  On a split row in a submenu or on a page, that arrow key moves to the side it points at first, when there is one.
  A group heading's `submenu` opens the same way, as a page titled with the heading's label.
  In a sheet a row's more button opens its `morePopover` content as a page titled with the row's label, in place of the popover;
  the popover's own close (`StratumPopoverScope.maybeOf(context)?.close()`, as the Popover's buttons call it) leaves that one
  page with focus back on the more button, and a row pick in a menu list inside the content closes the whole sheet. A group
  heading's more button does the same, with its page titled with the heading's label. On a row or heading with both a submenu and a
  more button, the same keys work as in the anchored menu: the arrow key toward the end of the text reaches the button,
  then opens the submenu's page.
  `useRootNavigator` (default true) opens the sheet on the root navigator; false opens it on the nearest one, as the show functions
  do, for a menu inside a nested navigator such as a tab.
- **`StratumPopupMenu.atPoint`** — `StratumPopupMenu.atPoint(label: 'Message actions', items: <rows>, controller:
  pointController)` opens the same menu at a window point with no trigger, for a long press or a right click. Place it
  anywhere in the tree (it takes no room) and call `pointController.openAt(details.globalPosition)`, a
  `StratumPointMenuController` you own and dispose, from the gesture callback. The menu is placed and flipped to fit the
  window as a trigger-anchored one is, with its start corner at the point (top left, or top right in a right-to-left
  layout), and it stays anchored on every window size. `label` (required) is its
  screen-reader name; `items`, `size`, `customWidth`, `customHeight`, and `themeMode` work as above. Esc, a tap outside, Tab, Shift+Tab,
  or a route change closes it with no change and returns focus to the widget that held it before it opened. `openAt` does
  nothing while the menu is open.

**Short example:** `StratumPopupMenu(triggerLabel: 'Edit', items: <rows>, child: <the trigger>)`

**Key props:** `child`, `triggerLabel`, `items`, `controller`, `menuStyle`, `sheetTitle`, `useRootNavigator`, `size`, `customWidth`, `customHeight`, `disabled`, and `themeMode`, each
described above; `atPoint` takes `label`, `items`, and a `StratumPointMenuController`.

**Variants:** closed and open, enabled and disabled.

**Slots:** `child`.

**Responsive props:** —

**Accessibility:** The trigger reports whether the menu is expanded; focus stays in the menu while it is open and returns
to the trigger when it closes.

**Related:** `StratumMenuItem` describes the rows; `StratumPointMenuController` opens `atPoint` at a point.

**Catalog path:** Control / Menu / Popup menu

## Media player

**When to use and not:** Play audio inside an article, drive audio or video from the app through a playback controller,
and replace words that media players show and read, such as to name the play button in the app's own wording. The
package holds no media engine: a controller here is a base class to extend over the engine the app picks, or the
app adds `flutter_stratum_ui_media` and takes its `AudioFileController` or `VideoFileController`. An app that keeps the
built-in words needs no `MediaPlayerLabels`. Add that package, and set up each platform, as
[Install](setup.md#install) says.

**A screen with a video:** make the controller once in the screen's state and dispose of it there; a player does
neither. Audio takes an `AudioFileController` and an audio player the same way.

```dart
class _LessonScreenState extends State<LessonScreen> {
  final _video = VideoFileController(
    MediaSource.network(Uri.parse('https://example.com/lesson.mp4')),
  );

  @override
  void dispose() {
    _video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      StratumVideoPlayer(controller: _video, semanticLabel: 'Lesson 1');
}
```

To start a clip as the screen opens, mute it before `play()`, in `initState`:

```dart
@override
void initState() {
  super.initState();
  unawaited(_video.setMuted(true));
  unawaited(_video.play());
}
```

- **`StratumInlineAudioPlayer`** — one row that plays the audio of an article or post: a play button, a seek track with
  the time, and a volume button. Do not use it where playback must go on across pages.
  - **Inputs:** `controller` and `semanticLabel` (the player's name, such as "Article audio") are required; `labels`,
    `style` (`StratumFieldStyle.outline` or `.shaded`), `size` (small, medium, large), `customWidth`, `customHeight`
    (the least height of the box), `disabled`, `themeMode`, `customStyle`, and `metrics` are optional.
  - **Width:** it fills the width its parent bounds, else it takes 280 px. Where the times leave the track no room,
    they drop to a line of their own; in a narrower box still, the volume button joins that line.
  - **Volume:** a press on the button mutes, and the next brings the last volume back. A drag or a held key
    that ends at 0 keeps the volume from before it. On a desktop or the web, a hover
    or focus that keys moved there also opens an upright slider above it, which Escape closes. On Android and iOS, and where
    `canSetVolume` is false, the button only mutes.
  - **Keys:** with the focus inside, Space or K plays and pauses, M mutes, Left and Right seek 5 s, and Up and Down
    change the volume by 5%. A focused button keeps its Space, a focused slider its arrows, and a key with a modifier
    held does nothing. Tab goes to play (Retry after a failure), the track, the volume button, then its open slider.
  - **Screen reader:** one group named `semanticLabel`; the load and a failure are each announced once.
  - **States:** a spinner while the clip loads or stalls for over 300 ms, Replay at the end, and "Audio unavailable"
    after a failure, with a Retry button under or beside it where the failure allows one. A press on the spinner after a press on play cancels the start.
  - **Seek:** a drag seeks once, at the lift; arrows on the track seek 5 s. With no length it takes no input. The track
    stays left to right under right-to-left text.
  - **Needs:** a `StratumApplication`, or a `HitOnlyRegion`, above it, as the bare track does.

- **`StratumFloatedAudioPlayer`** — a bar the app places over its pages that goes on playing a long track: title and
  artist, back and next, play, a seek track with the time, the volume, and close. Do not use it for the audio of one
  article (use `StratumInlineAudioPlayer`), or where a bar over the screen would hide what a phone user must reach.
  - **Inputs:** `controller` and `semanticLabel` are required; `track`, `artist`, `cover`, `thumbHash`, `showVolume`
    (true by default), `platform` (`StratumFloatedAudioPlayerPlatform.desktop` or `.mobile`), `labels`, `customWidth`,
    `disabled`, `themeMode`, `onBack`, `onNext`, `onClose`, `customStyle`, and `metrics` are optional.
  - **Place:** the player pins itself nowhere and opens no overlay; put it where the app wants it.
  - **Across pages:** hold the controller in state that outlives the pages, not in one page's state, and place the bar
    in a layout that stays while they change, such as a router's shell route.
  - **Another track:** a controller's `source` never changes. In `onBack` and `onNext`, make a controller for the other
    track, pass it with its `track` and `artist` in `setState`, dispose of the old one, and call `play()` on the new one.
  - **Layout:** at its own width of 840 px or more, one row with the cover and the volume; else two rows with neither.
    It fills the width its parent bounds, else it takes 320 px (1366 px where `platform` forces the desktop layout). The
    narrow layout goes down to 288 px.
    A desktop layout in a narrow box gives up the volume track, the title's 96 px, the cover, and the volume button,
    in that order, then puts the track on a line of its own; the keys still work the volume. A drawn title gets 48 px
    or more; a two-line bar with less room draws none, and a screen reader still reads it.
  - **Cover:** an `ImageProvider`, drawn by the desktop layout alone; with `thumbHash` its blur shows while it loads.
  - **Back and next:** with one callback the other button is disabled; with neither both are gone. Close shows only
    with `onClose`.
  - **Volume:** a press on the button mutes, and the track beside it drags the volume; no slider opens. Where
    `canSetVolume` is false the track goes and the button stays. `showVolume: false` drops both.
  - **Keys and reading:** as the inline player, and a new `track` is announced once. Tab follows the drawn order; Retry
    takes the place of play. A long title stays on one line and is read whole.
  - **States:** as the inline player; after a failure the message and Retry take the place of play and the track, and
    back, next, and close stay.
  - **Needs:** a `StratumApplication`, or a `HitOnlyRegion`, above it.

- **`StratumVideoPlayer`** — a video in a box of its own, with Stratum's controls. Do not use it for a clip with no
  picture (use an audio player), or for a picture area that never plays (use `StratumVideo`).
  - **Inputs:** `controller` (a `VideoPlaybackController`) and `semanticLabel` are required; `poster`, `thumbHash` (the
    base64 ThumbHash of the poster, whose blur shows while it loads), `ratio` (`StratumMediaRatio.r4x3` by default),
    `portrait`, `captionTracks` (none by default), `speeds` (`StratumVideoPlayer.defaultSpeeds`: 0.5, 0.75, 1, 1.25,
    1.5, 2), `labels`, `style` (`StratumVideoPlayerStyle.faded` by default), `size`, `customWidth`, `customHeight`,
    `disabled`, `themeMode`, `customStyle`, and `metrics` are optional.
  - **One controller on the web:** show one video player for a controller at a time; the clip's one element can
    stand in one place alone.
  - **Shape:** `portrait: true` swaps the width and height of `ratio`.
  - **Box:** it fills the width its parent bounds, else takes the width of its size (280 or 480), and its height
    follows `ratio`; the picture and the poster sit whole inside it on black. `customHeight` sets the height in place
    of the ratio's, and `customWidth` alone keeps the ratio. The faded style keeps its scrubber in the box from 50 px
    high at small and 70 px at large. While the badge shows, 30% black lies over the picture.
  - **Before the first play:** the faded and floating styles show the picture with one play button in its middle, the
    badge, and no bar; after the press the badge shows the spinner until the clip moves, and the bar comes then. A clip
    that has moved past its start or ended has its bar at once, through a reload and a Retry too; a play that was
    refused or cancelled at the start leaves the badge. A new controller starts over. A failure shows in the bar, and
    full screen has the bar from the start, with no badge.
  - **Press:** a press between the controls of a faded bar does nothing to the clip and does not hide the bar. Else,
    with the bar there, a tap by finger shows or hides it, and a click by mouse plays or pauses. With no bar,
    before the first play or with no controls, both play or pause, and the picture is one button named by what the press
    does, then `semanticLabel`; as the bar comes, its play button takes the focus the picture had.
  - **Double press:** once the clip has played, a double click anywhere on the picture, or a double tap by finger on its
    middle third, opens or leaves full screen. A double tap on the left third seeks 10 s back and on the right third 10 s
    on, in every language, held to the clip's ends; the bar then shows. The first press still acts at once, and the second
    undoes it, so the clip plays on or stays paused. With no length, as a live clip, nothing seeks. With no controls, a
    double press is two single ones, and a disabled or failed player takes none. No option turns this off; the button, the keys,
    and the scrubber do the same.
  - **Hiding:** while the clip plays, the faded and floating bars hide after 3 s with no pointer move, tap, or key,
    and a move, a tap, or a key brings them back. A mouse that leaves the player hides them at once while the clip
    plays. Once the bar is there, they stay while it is paused, loading, failed, or ended, while the volume slider or
    the settings menu is open, while a control has the focus that keys moved there, while a screen reader runs, and on
    a disabled player. Focus that a press left on a control keeps nothing, and
    its label hides and comes back with the bar. Reduced motion shows and hides them at once.
  - **Scrubber reach:** its pointer area is the platform's minimum target (44 px on iOS, 48 px on Android, 24 px
    elsewhere) above and below the rail, over the picture too, and takes none of a button's.
  - **Bars:** the faded style has the scrubber above play and the times; the floating one has one blurred row. Both
    read the dark theme. A narrow player drops the volume button first, then the settings button, then the duration;
    play, the scrubber, and the full screen button stay, and a player too narrow for them shrinks its whole bar.
  - **Full screen:** the corner button, a double press, or F with the focus inside, opens the player over the whole
    app window on the root navigator with the same controller, so the clip plays on; the button, a double press, F,
    Escape, and the system's back leave it, and the focus returns. The web also asks the browser for full screen, and
    leaving by the browser's own key closes it; a refusal keeps the layer over the page.
    In a browser, a media key pressed within half a second after full screen opens or closes is undone. Android and iOS hide the system bars and turn a wide video to
    landscape, and both come back. macOS, Windows, and Linux fill the app's window, not the display. It also closes when
    the controller is swapped or disposed of, the player leaves the tree, or it is disabled. The style with no controls
    has no full screen. Reduced motion opens and closes it at once.
  - **Settings:** a gear button opens the package's menu, a sheet on a phone, with the speeds (1 reads Normal) and the
    captions (Off, then each track's `label`), the current ones marked. With no track and fewer than two speeds there
    is no button. The menu closes when the controller is swapped or disposed of. There is no quality choice.
  - **Captions:** the controller holds the choice: give it `captionTrack` for one on from the start, and pass the same
    tracks as `captionTracks`. The current cue shows above the bar, moves down as the bar hides, and sits at the foot
    with no controls, in body 14, white on black at 80%, centered, growing with the text size. The bar is drawn over
    it where the two meet, and one taller than the picture shrinks until it fits whole. None shows before the clip was
    first asked to play, or after its end. It is not announced and takes no pointer. `customStyle.captionBackground` and `customStyle.captionStyle` change its look.
  - **Keys and reading:** as `StratumInlineAudioPlayer`; Tab goes to play, the scrubber, the volume button, the
    settings button, then the full screen button. With the focus inside, C turns captions off, or on with the track that was on last, else the one in
    the app's language, else the first, in every style. In the open settings menu no media key runs.
  - **States:** a spinner in the play button, or in the badge, while the clip loads or stalls for over 300 ms, Replay
    at the end, and "Video unavailable" after a failure, with a Retry button where the failure allows one.
  - **Needs:** a `StratumApplication`, or a `HitOnlyRegion`, above it, as the bare track does.

- **`MediaPlaybackController`** — the abstract controller of one clip, a `ValueListenable<MediaPlaybackValue>`.
  - **Make and dispose:** the app makes it with a `MediaSource` and disposes of it; a player does neither. It starts
    idle, and must open no engine and fetch nothing until the first `load()` or `play()`, so one per list row costs
    nothing. `dispose` tells the listeners once more, with `isDisposed` true; called while the tree builds, such as from
    `State.dispose`, it tells them at the end of the frame. A second call does nothing.
  - **Commands:** `load()` (after a failure, tries again), `play()` (loads first when needed), `pause()`,
    `seek(position)`, `setVolume(volume)` from 0 to 1, `setMuted(isMuted)`, `setSpeed(speed)` with 1 as the normal
    speed, and `setCaption(track)`, where null turns captions off. `canSetVolume` is false where the platform lets no
    app change the volume. To start a clip at once, call `play()` yourself, and mute it first: a browser refuses sound
    nobody asked for.
  - **One at a time:** a start pauses the controller that plays, across the app, and a clip that still loads counts as
    playing, so the clip asked last wins whatever loads first. `pausesOthers: false` takes a controller out of this,
    both ways. A muted video takes no part until it is unmuted.
  - **Captions:** `captionTrack` is the track shown from the start; with none, captions start off. `onCaptionChanged`
    runs on each change of the choice, with null for off.
  - **An engine of your own:** extend the class, carry out each command but `setCaption`, which is built in, and set
    `value` as the engine reports; the turn and the listeners follow from it. Read `source` with a `switch`. The rules:
    - In `play()` set `isPlaying` to true at once, before the load. A debug build asserts when a failed or ended clip is
      playing, so a replay clears the end and a retry leaves the failed phase in that same value, as the example below
      shows. Set `isPlaying` to false at a refused play, an end, and a failure. Give `play()` a time limit where an
      engine may never answer.
    - In `pause()` set `isPlaying` to false at once, also during a load, so the clip does not start when the load ends.
      Ignore what the engine still reports of playing.
    - In `seek()` set the value to the new position at once, and ignore the older positions the engine still reports;
      else the scrubber jumps back after a drag, and a second quick arrow key is lost.
    - In `setVolume()` set the value to the new volume at once too; a volume the engine reports after a drag can
      become the one that unmuting brings back.
    - Keep a seek, a volume, a mute, and a speed sent before the load, and apply them before the engine plays; else a
      clip muted before its first `play()` starts with sound.
    - `play()` after the end starts from the beginning. A seek after the end stays paused. Both set `isEnded` to false.
    - End each command's future, and never throw from it: a failure goes into `value`, as the failed phase with a
      `failure`.
    - Override `dispose` to release the engine, and return first when `isDisposed`: a second call does nothing in the
      base class only, so your own lines would release the engine twice.
    - After each `await`, check `isDisposed`, and release the engine you just opened. A value set after `dispose` is
      dropped, but an engine left open plays on. A command after `dispose` does nothing.
    - Set what `canSetVolume` and `pictureSize` return before the value that reports ready; neither tells a listener.
      Where `canSetVolume` changes later, call `notifyListeners`.
    - A value you set never changes the caption choice; only `setCaption` does.
- **`AudioFileController`** — from `package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart`, the ready
  `MediaPlaybackController` for audio on all six platforms: `AudioFileController(source, pausesOthers: true)`. It takes
  no request headers, and on the web no file path: it then fails with `canRetry` false, and a debug build reports why.
  A refused play leaves it ready and paused. On Android and iOS it pauses when the app goes to the background, for a
  call or another app's sound, and when headphones disconnect, and nothing resumes by itself. Once no player of the
  package plays, at an end, a failure, or `dispose`, the audio goes back to the app that had it; a paused one keeps it.
- **`VideoFileController`** — from `package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart`, the ready
  `VideoPlaybackController`: `VideoFileController(source, pausesOthers: true, captionTrack: ..., onCaptionChanged: ...)`.
  It plays on Android, iOS, macOS, Windows, and the web. On the web it takes no request headers and no file path, and
  on Windows headers only for an `https` address on port 443: it then fails with `canRetry` false, and a debug build
  reports why. A refused play leaves it ready and paused. It keeps
  the screen on while it plays, and on Android and iOS pauses as the audio controller does, with nothing resuming by
  itself. A muted one takes no audio there: another app's music goes on, and neither that nor a call pauses the clip;
  unmuting it while it plays takes the audio, and pauses it where the system refuses. Linux has no video engine, so it is failed with no retry and the player shows "Video unavailable", unless the
  app registers a `video_player` engine first.
- **`MediaFilePlaybackFactory`** — from `package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart`,
  `const MediaFilePlaybackFactory()`: the ready `MediaPlaybackFactory`, which makes a `VideoFileController` or an
  `AudioFileController` for a source and opens no engine until a play. Pass it as `playbackFactory` of
  `showMediaViewer`.
- **`VideoPlaybackController`** — a `MediaPlaybackController` with a picture: `pictureSize`, null until it is known, and
  `buildView(context)`, the moving picture. The view gets no pointer: the player takes every press on the picture.
- **`MediaSource`** — what to play: `MediaSource.network(uri, headers: {...}, isLive: false)`, `.file(path)`,
  `.asset(name, package: ...)`, or `.bytes(bytes, mimeType: ...)`. Set `isLive: true` for a web address that is a live
  stream: a player then shows no past time and no length, its scrubber is an empty rail that takes no input, the video
  settings menu offers no speed, and the controller takes no seek and ends only at the engine's own end. Without it an
  Android video player shows a wrong length for a stream, the part it holds when it loads. On Windows a broken address
  marked live reads ready and never fails, so the app gets no failure and the player no Retry button for it. An engine may refuse request headers for audio, on the web, or on Windows
  for any address but an `https` one on port 443, and a file path on the web; load the file in the app then and pass its bytes. A `switch` reads a source by its cases:
  `MediaNetworkSource`, `MediaFileSource`, `MediaAssetSource`, and `MediaBytesSource`. The ready controllers play a web address over `http`,
  `https`, `data`, or `blob`, in a browser one with no scheme, and a video on Android also `content` or `rtsp`; any other
  scheme fails with `canRetry` false. A
  printed source shows a web address by its origin alone, and names the request headers without their values.
- **`MediaPlaybackValue`** — the state: `phase` (a `MediaPlaybackPhase`: `idle`, `loading`, `ready`, or `failed`),
  `isPlaying` (asked to play: true from `play()` on, also while the clip loads or buffers; false at a pause, a refused
  play, an end, and a failure), `isBuffering`, `isEnded`, `position`, `duration` (null while unknown), `volume`,
  `isMuted`, `speed`, `captionTrack`, `caption` (the text at the position, or null), `isLive` (a live stream, with
  `duration` null), and `failure`, a
  `MediaPlaybackFailure` whose `canRetry` says if another load can help. Set `failure` with the failed phase and clear
  it on the next load.
- **`MediaCaptionTrack`** — one language of captions: `label`, `language` (a `Locale`), and `cues`, each a
  `MediaCaptionCue` with `start`, `end`, and `text`. A cue shows from its start until just before its end; where cues
  overlap, the one that starts later shows.
- **`readCaptionTrack(text, label: ..., language: ...)`** — from `package:flutter_stratum_ui_media`, reads the text of
  an SRT or a WebVTT file into a `MediaCaptionTrack`; a text whose first line says `WEBVTT` is WebVTT, any other SRT.
  The app reads the file and decodes it. Cues come out sorted by start. A broken or empty cue is left out, and text
  tags, styles, regions, comments, and cue positions are dropped, so a text with no readable cue gives no cue and no
  error. The whole text is read at once on the calling thread, so cap the size of a file you do not trust.
  Number references and the names caption files use, such as `&hellip;`, are decoded; any other name stays as written.
- **`MediaPlayerLabels`** — one value holding every word of the media players: `play`, `pause`, `replay`, `mute`,
  `unmute`, `volume`, `playbackPosition`, `seekReading`, `settings`, `speed`, `normalSpeed`, `captions`, `captionsOff`,
  `fullScreen`, `exitFullScreen`, `loading`, `retry`, `close`, `previous`, `next`, `videoUnavailable`, and
  `audioUnavailable`. Every field is optional, and a field left null reads the built-in word, in English or Thai by the
  locale. `seekReading` is a `String Function(Duration position, Duration duration)`: it returns what a screen reader
  reads as the scrubber's value, in place of the built-in reading such as "25 seconds of 51 seconds". An empty word
  fails a debug assertion that names its field; a release build shows it as given.
- **`StratumInlineAudioPlayerMetrics`** — the inline audio player's lengths and time style at one size:
  `StratumInlineAudioPlayerMetrics.of(size)`. It draws small, medium, and large; another size takes the nearest.
- **`StratumInlineAudioPlayerCustomStyle`** — one inline audio player's own `background`, `foreground`, `border`,
  `borderRadius`, `track` (a `StratumTrackCustomStyle`), and `button` (a `StratumIconButtonCustomStyle`, which the
  Retry button does not take). A field left
  null keeps the themed value.
- **`StratumFloatedAudioPlayerPlatform`** — the floated audio player's two layouts: `desktop` and `mobile`.
- **`StratumFloatedAudioPlayerMetrics`** — the lengths of one layout: `StratumFloatedAudioPlayerMetrics.of(platform)`.
- **`StratumFloatedAudioPlayerCustomStyle`** — one floated audio player's own `background`, `foreground`, `border`,
  `borderRadius`, `track`, `button`, `backIcon`, and `nextIcon`. A field left null keeps the themed value.
- **`StratumVideoPlayerStyle`** — how a video player draws its controls: `noControl`, `faded`, or `float`.
- **`StratumVideoPlayerMetrics`** — the video player's lengths and time style at one size:
  `StratumVideoPlayerMetrics.of(size)`. It draws small and large; another size takes the nearest, the smaller on a tie,
  so medium draws small. `fadedTrackSize` and `floatTrackSize` size the scrubber's track, `trackThickness` its rail.
- **`StratumVideoPlayerCustomStyle`** — one video player's own `controlsBackground`, `foreground`, `border`,
  `borderRadius`, `track`, `button`, `captionBackground`, and `captionStyle`. A field left null keeps the themed value.

**Short example:** `const MediaPlayerLabels(play: 'Watch', retry: 'Try again')`

In a controller of your own, the first value `play()` sets, and `dispose`:

```dart
// A replay after the end.
value = value.copyWith(isPlaying: true, isEnded: false, position: Duration.zero);

// A first play, or a retry after a failure; the load comes next.
value = value.copyWith(isPlaying: true, phase: MediaPlaybackPhase.loading, failure: null);

@override
void dispose() {
  if (isDisposed) return;
  _engine?.release();
  super.dispose();
}
```

**Key props:** the members above.

**Variants:** —

**Slots:** —

**Responsive props:** —

**Accessibility:** Most words of `MediaPlayerLabels` name an icon button: its tooltip shows the word and a screen reader
reads it. `seekReading` is only read, never shown.

**Related:** `StratumLabels` holds the built-in words.

**Catalog path:** Control / Media player / Video player, Inline audio player and Floated audio player

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumSearchButton` (SearchButton): planned
- `StratumInfoButton` (InfoButton): planned
- `StratumMoreButton` (MoreButton): planned
- `StratumColorPicker` (Color picker): planned
- `StratumMenu` (Menu): planned
