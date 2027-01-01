# Form

## Field

**When to use and not:** Wrap the box of a form field you build yourself so its label, helper text, status message, focus
ring, and disabled look match every other Stratum field; not for a field the package ships (Text area, Combobox, Number
input, and the rest wrap themselves), nor for a plain button or a read-only value.

**Short example:**

```dart
StratumFieldFrame(
  label: 'Email',
  helperText: 'We never share it',
  errorText: emailError, // null shows no error
  builder: (context, state) => Semantics(
    textField: true,
    child: ContainerLayout(
      style: state.boxStyle.copyWith(width: 280, height: 40),
      child: yourEditableText,
    ),
  ),
)
```

**Key props:**

- **`StratumFieldFrame`** — draws an optional `label`, the box your `builder` returns, then one status message or the
  `helperText`. Pass `size` (a `WidgetSize`) when the field has steps: a small step rounds the box by the small radius and sets the label in the 12 point semi-bold type, and a larger step sets it in the 14 point one. Set `usesFieldLook: false` for a box that is no field, to keep its border inside and its status message flush below it. The frame adds no Tab stop and no tap target: focus and input belong to the box you build.
- **Status message** — `errorText`, `warningText`, and `successText` each show with a glyph (`⚠` or `✓`) beside the
  text and in the status color, never by color alone, and a null or empty text sets none. The message replaces the
  helper text. When more than one is set, the frame shows only the most severe: error, then warning, then success.
- **`StratumFieldFrameState`** — what `builder` receives: `isFocused`, `isHovered`, `isDisabled`, the shown `status`
  (a `StratumFieldStatus`, or null), and the box's look as `fill`, `borderColor`, `borderWidth`, `borderAlign`, `borderRadius`, and
  `animationStyle`. `borderAlign` puts the border outside the box, except a shaded box at rest or disabled, which draws it inside; `borderInset` is the border width while it sits inside, else 0, for clipping content at the border. An outside border paints 1 px past the box, so give a clipping parent (a list row, a table cell) 1 px of room or the edge is cut. `boxStyle` bundles that look as a `WidgetStyle`; add your own size, padding, and content to it. It compares by value.
- **Focus ring** — the frame draws it inside the box on any focus, by click, tap, or Tab. Disabled follows the
  `StratumDisabled` above the frame, which also keeps the box out of Tab order and refuses its taps.
- **Look** — in both styles, hover and focus take the hover and active border, and a status takes its status border. A
  status fills the box with the subtle status color in `outline`, and keeps the shaded fill in `shaded`. Under a
  `StratumDisabled` that fades its subtree, a disabled frame draws its enabled fill and rest border, status or not, and
  the fade dims the whole field once. With no fade above (`dims: false` on the `StratumDisabled`, or `dimsWhenDisabled`
  false on a component), a disabled frame keeps that same enabled look. A frame with `usesFieldLook` false, for a box
  that is no field, then draws the disabled fill.
- **Screen reader** — the frame is one node: the `label` is its name, unless you set `semanticLabel`, which the screen reader reads as the name in its place; the status message (else the helper text) is its
  hint, and the semantics of your box join it, so keep the box's `Semantics` out of `container: true`. A status message is
  announced once when it appears or changes, never for one already set when the field mounts. A change of look runs on the theme's `fast` level and jumps under reduced motion.

**Variants:** `StratumFieldStyle.outline` (the default) and `StratumFieldStyle.shaded`, passed as `style`; every Stratum
field set takes the same enum.

**Slots:** `builder`.

## Combobox

**When to use and not:** Let the user type to filter a long list, such as countries or cities, and pick one option, or
keep a value the list lacks. A short list the user only picks from takes Dropdown, picked values that stay
visible as removable tags take a tag dropdown, and a field with no predefined options takes Text input.

- **`StratumCombobox<T>`** — a field you build the list of: `StratumCombobox<City>(label: 'City', placeholder:
  'Search cities', optionsBuilder: (query) => cities.where((c) => c.name.contains(query)), displayStringForOption: (c)
  => c.name, value: city, onSelected: (next) => setState(() => city = next))`. It wraps itself in `StratumFieldFrame`, so
  `label`, `helperText`, `errorText`, `warningText`, `successText`, and `style` work as that frame states.
- **Options** — `optionsBuilder` gets the typed text and returns the matching options now or as a `Future`; it also
  gets the empty text, so return nothing for it to keep the list closed until the user types, or every option to show
  them on focus and on the arrow. The list shows one radio Menu row per option on the Menu surface, from `displayStringForOption` (the
  option's `toString()` by default), and one "no results" row, read in the app's language, when nothing matches typed
  text. While a `Future` is pending the spinner takes the place of the arrow in its slot, so the box keeps its width, and a tap on that slot opens no list; the arrow returns when the answer lands. `optionsBuilder` runs once per change of the text, so a caret move asks nothing again. A slower answer to an older text never replaces the answer
  to a newer one. A builder that throws, or a failing `Future`, is reported through `FlutterError.reportError` and leaves the list closed; tell the user through `errorText`.
- **Picking** — tapping a row, or Enter on the highlighted one, fills the field with its text, closes the list, and
  calls `onSelected` once. You hold the pick, as with a slider: the field shows `value` whenever it changes and puts it
  back after a pick you did not take; a change of `value`, null included, wins over the text the user typed (only a null you set in the same frame as the typing, in
  `onChanged`, leaves that text alone), and text the user types after a pick stays while they edit it. Text the list lacks stays in the field and picks nothing; check it yourself and report the result
  through `errorText`. `onChanged` hears the whole text each time the user types.
- **Clear button** — a non-null `onCleared` shows a clear button while the field holds text; it empties the field, calls
  `onChanged('')` and then `onCleared`, and keeps focus in the field; it shows its name as a tooltip. A parent that keeps
  its `value` gets its text back in
  the next frame. Esc closes the list while it is open and, with it closed, reaches the enclosing dialog or sheet. A
  change of `value` from outside, or a pick you refuse, never opens the list.
- **Lead and placeholder** — `lead` is a `StratumIconContent` (a glyph, an emoji, or a square or circle avatar, such as
  a country code in an avatar) drawn at the start of the box as a decorative Icon at 24, 20, or 16 px by size; a screen
  reader skips it and it takes no focus, hover, or tap. `leadStyle` is `StratumIconStyle.ghost` (default), `subtle`, or
  `filled`; a ghost glyph takes the secondary icon color, and every other lead keeps its Icon colors. A disabled field
  fades its lead with the rest, once. A country code, like any avatar's initials, shows whole only in a large field; a
  medium or small field cuts it to the first letter. In a box too narrow for it, the text gives way first and the lead
  clips last. `placeholder` shows while the text is empty, as the expected input such as "Search cities", never the
  label.
- **Size** — `size` picks the Figma step (small 32 px, medium 40 px, large 48 px tall), and the theme's default applies
  when null. `customWidth` (logical px, finite and above 0) pins the width of the whole field; with it null the box
  hugs its content (the text, the clear button, and the arrow button), and a parent that forces a width keeps the box
  that wide. The list hugs its rows from the field's width or its size's least width (200 px at large, 180 px
  at medium, 160 px at small, and 200 px on iOS and Android), whichever is wider, up to the window edge;
  `customHeight` sets the height of the box, at least 24 px (a smaller value asserts in debug and draws 24 px), and
  picks the step that fits it. Under an app-wide macOS or Windows scrollbar look the list's end padding, beside the
  field or in the sheet, widens to the bar's 15 or 16 px where the list draws a scrollbar, as on desktop platforms, so
  the bar covers no row.
- **`StratumComboboxMetrics`** — `StratumComboboxMetrics.of(size)` holds the sizes the field draws: `height`,
  `buttonWidth`, `iconSize`, `spinnerSize`, `clearSide`, `clearGlyphSize`, `clearInset`,
  `dividerThickness`, `horizontalPadding`, `gap` (the space after the text), `iconGap`, `leadingSpacer` (the space at the box's start, before the lead),
  `popupOffset`, and `popupMaxHeight`.
- **Disabled** — `disabled: true` fades the whole field once at the theme's disabled opacity, takes it out of Tab
  order, and refuses its pointer input, the arrow and clear buttons included; the input box, text, placeholder, lead, and
  arrow button keep their enabled colors under that fade, and the mouse shows the forbidden cursor over the box.
- **List sheet** — below the tablet window size the list opens in a modal layout, a bottom sheet by default, instead of
  beside the field. Its top holds a text field that shares the field's text, so typing there filters the same list; the
  same keys work in it, Esc or Alt+Up closes the sheet and keeps the text, and focus returns to the field. There the
  field itself is read-only: a tap, Enter, Down Arrow, or a typed character opens the sheet, a typed character lands in
  the sheet's text field, and the soft keyboard rises only for that field. Tab and Shift+Tab in the sheet cycle focus
  between its text field and its drag handle: they never close the sheet and never reach the page behind it, and the
  rows take no Tab stop, so the arrow keys move the highlight while focus stays in the text field. `menuStyle`
  (`StratumMenuStyle.floating`) sits it 8 px in from the screen edges, at most 400 wide with those margins, centred, and null takes the default. From the tablet
  size up it does nothing. The sheet shows the field's `label` as its title, and none without a `label`.
- **Needs an `Overlay`** — the list and a text selection menu open on one, which a `MaterialApp`, a `WidgetsApp`, or a
  `Navigator` provides; a test host adds one with `Overlay.wrap`, and one that opens the list sheet below the tablet
  size needs a `Navigator` too, as a `WidgetsApp` gives.

**Short example:** `StratumCombobox<String>(label: 'City', placeholder: 'Search cities', optionsBuilder: (query) =>
query.isEmpty ? const [] : cities.where((c) => c.contains(query)), value: city, errorText: cityError, onSelected: (next)
=> setState(() => city = next), onCleared: () => setState(() => city = null))`

**Select tooltip:** `selectionActionsBuilder` (a `SelectTooltipActionsBuilder?`) rewrites the actions of the select tooltip this field opens over a selection, after the app-wide `StratumSelectTooltipDefaults.actionsBuilder`; null opens them as they are. `contextMenuBuilder` (an `EditableTextContextMenuBuilder?`) replaces the whole toolbar; null opens the select tooltip. A touch long-press opens its row, a secondary click, the menu key, or Shift+F10 opens its list.

**Key props:** `optionsBuilder`, `displayStringForOption`, `value`, `onSelected`, `onChanged`, `onCleared`, `lead`,
`leadStyle`, `size`, `placeholder`, `label`, `helperText`, `errorText`, `warningText`, `successText`, `style`, `disabled`,
`customWidth`, `customHeight`, `menuStyle`, `selectionActionsBuilder`, `contextMenuBuilder`, and `useRootNavigator` (default true; false opens the sheet on the nearest navigator
instead of the root one, as in Popup menu), each described above.

**Variants:** `style` (`outline` or `shaded`), `size`, the status message (error, warning, or success), the clear
button, the `lead`, the loading spinner, and `disabled`.

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads a text field with its `label` as the name, its text as the value, whether the
list is open, and the status message or helper text as the hint; no `combobox` role is set, since the SDK in use has
none. Tab reaches the field and shows the focus ring; the arrow button is no Tab stop. Down Arrow or Alt+Down opens the
list, Up Arrow opens it on the last row, Up and Down Arrow, or a pointer over a row, move the highlighted row while focus stays in the field,
Enter picks it and keeps focus in the field, and Esc or Alt+Up closes the list and keeps the typed text. It hears the number of matching options when the list changes, "no results" when none match, and that options are
loading. The picked row shows a radio dot and reads as selected, and the highlighted row draws a ring beside its tint.
The arrow button keeps its own node, named "Show <label> options", and says whether the list is open; the clear button
keeps its own node named "Clear". The small clear button's hit box is at least 24 x 24 px around its drawn size. The list
fades in and out on the theme's `fast` level and shows and hides at once under reduced motion.

**Related:** `StratumFieldFrame` draws the label, the message, and the focus ring; `StratumSpinnerIndeterminate` in `feedback.md` draws
the spinner.

**Catalog path:** Form / Combobox

## Dropdown

**When to use and not:** Pick one value from a fixed list in a form, such as a country, with a label, helper text, and
a status message. A list the user filters by typing takes Combobox, and a list of actions rather than a value takes
`StratumPopupMenu` in `control.md`.

- **`StratumDropdown<T>`** — a field you hold the value of: `StratumDropdown<String>(label: 'Country', placeholder:
  'Select a country', options: const [StratumDropdownOption(value: 'de', label: 'Germany')], value: country,
  onChanged: (next) => setState(() => country = next))`. It wraps itself in `StratumFieldFrame`, so `label`,
  `helperText`, `errorText`, `warningText`, `successText`, and `style` work as that frame states.
- **Options** — `options` is a list of `StratumDropdownOption<T>(value:, label:, description:, icon:, disabled:)`; the
  list draws one radio row per option, in order, with the row of `value` marked. A row draws its radio, or its checkbox
  in a `StratumTagDropdown` list, then the option's `icon`, then its text. A `value` no option holds, or null,
  shows `placeholder` in the box in place of a label; write it as a prompt, never as a real option.
- **The list** — a tap, Enter, Space, or Down Arrow opens it, as wide as the field and no taller than the window, and
  scrolls inside past that. It opens on the picked row, else on the first row that is not disabled, with focus on that
  row. Under an app-wide macOS or Windows scrollbar look its end padding widens to the bar's 15 or 16 px where the
  list draws a scrollbar, as on desktop.
  Rows are built as they scroll into view, so a list of hundreds of options opens at once. Esc or a tap outside
  closes it with no change, and so does Tab in the list beside the field; in the list sheet Tab never closes it.
- **Picking** — a pick closes the list, puts focus back on the field, and calls `onChanged` with the option's value
  once; picking the value the field already holds sends nothing. You hold the pick: the field shows `value`.
- **Empty** — an empty `options` list opens with one disabled row reading `emptyLabel`, else the built-in "No
  options" in English or Thai.
- **Loading** — `loading: true` draws the spinner at the end of the box and opens the list with three loading rows in
  place of the options. A screen reader reads the field's name, then `loadingLabel` (else the built-in "Loading"), as
  busy. The field holds no timer: you set `loading` back to false when the options arrive.
- **Clear** — `isClearable: true` draws a clear button before the caret while an option is picked, and not while the
  field loads or is disabled. One press calls `onChanged(null)`, then `onCleared`, keeps focus on the field, never
  opens the list, and leaves an open one open. The button takes no Tab stop and a tap of at least 24 × 24 px on every platform; a screen
  reader reads `clearButtonLabel` (else the built-in "Clear") and then the field's name. You hold the value, so set it
  to null in `onChanged`.
- **Disabled** — `disabled: true` fades the whole field once at the theme's disabled opacity; the box, text, lead, and
  caret keep their enabled colors under that fade. The field takes no focus and no tap, does not open, and reads as
  disabled to a screen reader.
- **Size** — `size` picks the Figma step (small 32 px, medium 40 px, large 48 px high), and the theme's default
  applies when null; the box grows taller with large text. `customHeight` sets the box height, at least 24 px (a smaller value asserts in debug and draws 24 px), and picks the
  largest step that fits it. The field fills the width of its parent; `customWidth` (logical px, finite and above 0) sets it
  instead, and a narrower parent wins.
- **`StratumDropdownOption<T>`** — the value model of one option; two options with the same fields are equal. `label`
  must not be empty (an assert fails). When options share a value, the first one is the picked option.
- **`StratumDropdownMetrics`** — `StratumDropdownMetrics.of(size)` holds the sizes the field draws: `height`,
  `textStyle`, `horizontalPadding`, `itemGap`, `endPadding`, `clearInset`, `iconSize` (the side of an icon
  dropdown's glyph and a text input dropdown item's glyph), `iconEndPadding`, `leadingSpacer` (the space at the
  box's start, before the lead), `requiredMarkStyle`, `requiredMarkEndPadding`, `spinnerSize`, `spinnerEndPadding`,
  `clearSide`, `clearGlyphSize`, and `shortcutEndPadding`.
- **Screen reader** — the field reads as one menu button: its name, the picked option's label as the value, and whether
  the list is open; the helper text or status message reads as its hint. The name is `label`, else `semanticLabel`, and
  the field needs one of them, else it does not build. The open list reads as a menu whose rows are menu item radios,
  the picked row checked.
- **Required** — `isRequired: true` draws a ✱ at the end of the box while no option is picked, and not while it loads;
  a screen reader reads the field as required either way.
- **Lead** — `lead` is a `StratumIconContent` (a glyph, an emoji, or a square or circle avatar) drawn at the start of
  the box as a decorative Icon at 24, 20, or 16 px by size; a screen reader skips it and it takes no focus, hover, or
  tap. `leadStyle` is `StratumIconStyle.ghost` (default), `subtle`, or `filled`; a ghost glyph takes the secondary icon
  color, and every other lead keeps its Icon colors. A disabled field fades its lead with the rest, once. A country code,
  like any avatar's initials, shows whole only in a large field; a medium or small field cuts it to the first letter. In
  a box too narrow for it, the value gives way first and the lead clips last.
- **Shortcut** — `shortcut` (a `StratumKeyboardShortcut` a `StratumShortcutScope` above declares) draws the shortcut's
  resolved key caps before the caret while no option is picked and the field is not loading. The field binds no key, a
  tap opens the list and never runs the shortcut, and the screen reader name of the field ends with the key names while
  the caps are allowed to show, a picked value included.
- **Look** — `style` `outline` draws the page fill, with the hover or focus tint over it and a darker border; `shaded`
  draws the shaded button fill and keeps its faint border while hovered or focused. A status message tints an outline
  fill and colors both borders.
- **Focus** — Tab reaches the field and shows the focus ring on any focus; the field keeps its focused look while its
  list is open. `focusNode` owns the focus and `autofocus` takes it when the field first shows.
- **Needs an `Overlay`** — the list opens on one, which a `MaterialApp`, a `WidgetsApp`, or a `Navigator` provides.
- **List sheet** — below the tablet window size the list opens in a modal layout, a bottom sheet by default, instead
  of beside the field; `menuStyle` (`StratumMenuStyle.floating`) sits it 8 px in from the screen edges, at most 400 wide with those margins, centred, and null
  takes the default. From the tablet size up it does nothing. The sheet shows the field's `label` as its title, and none
  without a `label`. In the sheet the rows are one Tab stop: Tab and Shift+Tab move focus between them and the
  sheet's drag handle, never close it, and a Tab back lands on the row that last held focus.

**Short example:** `StratumDropdown<String>(label: 'Country', placeholder: 'Select a country', options: countries,
value: country, errorText: countryError, onChanged: (next) => setState(() => country = next))`

**Key props:** `options`, `value`, `onChanged`, `placeholder`, `label`, `helperText`, `errorText`, `warningText`,
`successText`, `isRequired`, `lead`, `leadStyle`, `shortcut`, `style`, `size`, `customWidth`, `customHeight`, `focusNode`, `autofocus`,
`semanticLabel`, `emptyLabel`, `menuStyle`, `useRootNavigator` (as in Popup menu), `loadingLabel`, `loading`, `isClearable`, `clearButtonLabel`, `onCleared`, and `disabled`, each
described above.

**Variants:** `style` (`outline` or `shaded`), `size`, the status message (error, warning, or success), and `loading`.

**Slots:** —

**Responsive props:** —

**Accessibility:** Tab reaches the field and shows the focus ring; Enter, Space, or Down Arrow opens the list on the
picked row, and Up and Down Arrow, Home, End, and a typed letter move between rows. The clear button takes no Tab
stop. A disabled field takes no focus.

**Related:** `StratumFieldFrame` draws the label, the message, and the focus ring; `StratumPopupMenu` and `StratumMenuItem` in
`control.md` draw the list; `StratumCaret` in `utility.md` draws the arrow.

**Catalog path:** Form / Dropdown / Dropdown

## Text dropdown

**When to use and not:** A light text trigger that opens a list for a quick filter, sort, or view switch in a toolbar or
list header. A form field with a label and a status message takes `StratumDropdown`; `StratumPopupMenu` in `control.md`
takes a list of actions rather than a value.

- **`StratumTextDropdown<T>`** — a trigger you hold the value of: `StratumTextDropdown<String>(semanticLabel: 'Sort by',
  placeholder: 'Sort by', options: const [StratumDropdownOption(value: 'new', label: 'Newest first')], value: sort,
  onChanged: (next) => setState(() => sort = next))`. `semanticLabel` is required and not empty: it names what the list sets, and a
  screen reader reads one menu button with that name, the picked option's label as the value, and whether the list is
  open.
- **Look** — `style` is `StratumTextDropdownStyle.ghost` (no fill until hovered or open) or `shaded` (a shaded fill and a
  faint border). The trigger hugs its text and caret and stands 48, 40, or 32 px high by `size`; `lead`, `badgeCount`,
  and `shortcut` add a leading icon, a small count, and the shortcut's resolved key caps. `lead` is a
  `StratumIconContent` (a glyph, an emoji, or a square or circle avatar) drawn before the text as a decorative Icon at
  24, 20, or 16 px by size; a screen reader skips it and it takes no focus, hover, or tap. `leadStyle` is
  `StratumIconStyle.ghost` (default), `subtle`, or `filled`; a ghost glyph takes the secondary icon color, and every
  other lead keeps its Icon colors. A disabled trigger fades its lead with the rest, once. In a box too narrow for it,
  the label gives way first and the lead clips last. `shortcut` is a
  `StratumKeyboardShortcut` a `StratumShortcutScope` above declares; the trigger binds no key, a tap opens the list
  and never runs it, and a screen reader reads the key names after the name, a comma apart, while the caps show. The caret glyph
  is 16 px in a box 12 px wide at every size, and the gap between parts is 8 px at the large step and 6 px below it. The theme's
  default size applies when `size` is null. `customWidth` fixes the trigger's width and `customHeight` sets its least height, in logical px.
- **The list** — a tap, Enter, Space, or Down Arrow opens one radio row per option, at least 200 px wide at large,
  180 px at medium, and 160 px at small (200 px on iOS and Android), and growing to its widest row inside the window. It opens on the picked row, else on the first row that is not disabled, and builds
  only the rows near its viewport, so hundreds of options open at once. While it
  is open the trigger takes its expanded fill and the caret stays still. A pick closes it, returns focus to the
  trigger, and calls `onChanged` once; the current value sends nothing.
- **Empty and disabled** — an empty `options` opens one disabled row reading `emptyLabel`, else the built-in "No
  options" in English or Thai. `disabled: true` fades the trigger and takes no focus and no tap. There is no loading
  state.
- **Tap area** — a 32 px trigger takes a tap area of at least 24, 44, or 48 px by platform around its drawn size.
- **Needs an `Overlay`** — the list opens on one, which a `MaterialApp`, a `WidgetsApp`, or a `Navigator` provides.
- **List sheet** — below the tablet window size the list opens in a modal layout, a bottom sheet by default, instead
  of beside the field; `menuStyle` (`StratumMenuStyle.floating`) sits it 8 px in from the screen edges, at most 400 wide with those margins, centred, and null
  takes the default. From the tablet size up it does nothing. The sheet shows no title. In the sheet the rows are one Tab stop: Tab and Shift+Tab move focus between them and the
  sheet's drag handle, never close it, and a Tab back lands on the row that last held focus.

**Short example:** `StratumTextDropdown<String>(semanticLabel: 'Sort by', options: sorts, value: sort, badgeCount: 3,
onChanged: (next) => setState(() => sort = next))`

**Key props:** `options`, `value`, `semanticLabel`, `placeholder`, `focusNode`, `lead`, `leadStyle`, `badgeCount`, `shortcut`,
`emptyLabel`, `menuStyle`, `useRootNavigator` (as in Popup menu), `style`, `size`, `customWidth`, `customHeight`, `disabled`, and `onChanged`, each described above.

**Variants:** `style` (`ghost` or `shaded`) and `size`.

**Slots:** —

**Responsive props:** —

**Accessibility:** Tab reaches the trigger and shows the focus ring; Enter, Space, or Down Arrow opens the list on the
picked row, and Up and Down Arrow, Home, End, and a typed letter move between rows. A disabled trigger takes no focus.

**Related:** `StratumDropdown` draws the form field; `StratumPopupMenu` and `StratumMenuItem` in `control.md` draw the
list; `StratumCaret` in `utility.md` draws the arrow.

**Catalog path:** Form / Dropdown / Text dropdown

## Icon dropdown

**When to use and not:** An icon-only trigger that opens a list for a quick view or setting switch in a dense toolbar or
table row, where the icon is clear in context. When the icon alone may not tell users what the list changes, use
`StratumTextDropdown`; a form field takes `StratumDropdown`; a list of actions takes `StratumPopupMenu` in `control.md`.

- **`StratumIconDropdown<T>`** — a trigger you hold the value of: `StratumIconDropdown<String>(icon:
  PhosphorIconsRegular.sortAscending, semanticLabel: 'Sort by', options: const [StratumDropdownOption(value: 'new',
  label: 'Newest first')], value: sort, onChanged: (next) => setState(() => sort = next))`. `icon` and `semanticLabel`
  are required: the icon is decorative and never the name, so `semanticLabel` names what the list changes, and a screen
  reader reads one menu button with that name, the picked option's label as the value, and whether the list is open.
- **Look** — `style` is `StratumIconDropdownStyle.outline` (a page fill and a border), `shaded` (a shaded fill and a
  faint border), or `simple` (no fill and no border until hovered or open). The trigger hugs its icon and caret and
  stands 48, 40, or 32 px high by `size`; `badgeCount` and `shortcut` add a small count
  and the shortcut's resolved key caps. `shortcut` is a `StratumKeyboardShortcut` a `StratumShortcutScope` above
  declares; the trigger binds no key, a tap opens the list and never runs it, and a screen reader reads the key names
  after the name, a comma apart, while the caps show. The caret is 16 px at every size, and the gap between parts is 8 px at the large step and 6 px
  below it. The theme's default size applies when `size` is null. `customWidth` fixes the trigger's width and `customHeight` sets its least height, in logical px.
- **The list** — a tap, Enter, Space, or Down Arrow opens one radio row per option, at least 200 px wide at large,
  180 px at medium, and 160 px at small (200 px on iOS and Android), and growing to its widest row inside the window. It opens on the picked row, else on the first row that is not disabled, and builds
  only the rows near its viewport, so hundreds of options open at once. While it
  is open the trigger takes its expanded fill and the caret stays still. A pick closes it, returns focus to the
  trigger, and calls `onChanged` once; the current value sends nothing.
- **Empty and disabled** — an empty `options` opens one disabled row reading `emptyLabel`, else the built-in "No
  options" in English or Thai. `disabled: true` fades the trigger and takes no focus and no tap. There is no loading
  state.
- **Tap area** — a 32 px trigger takes a tap area of at least 24, 44, or 48 px by platform around its drawn size.
- **Needs an `Overlay`** — the list opens on one, which a `MaterialApp`, a `WidgetsApp`, or a `Navigator` provides.
- **List sheet** — below the tablet window size the list opens in a modal layout, a bottom sheet by default, instead
  of beside the field; `menuStyle` (`StratumMenuStyle.floating`) sits it 8 px in from the screen edges, at most 400 wide with those margins, centred, and null
  takes the default. From the tablet size up it does nothing. The sheet shows no title. In the sheet the rows are one Tab stop: Tab and Shift+Tab move focus between them and the
  sheet's drag handle, never close it, and a Tab back lands on the row that last held focus.

**Short example:** `StratumIconDropdown<String>(icon: PhosphorIconsRegular.funnel, semanticLabel: 'Filter by', options:
filters, value: filter, badgeCount: 3, onChanged: (next) => setState(() => filter = next))`

**Key props:** `options`, `value`, `icon`, `semanticLabel`, `focusNode`, `badgeCount`, `shortcut`, `emptyLabel`,
`menuStyle`, `useRootNavigator` (as in Popup menu), `style`, `size`, `customWidth`, `customHeight`, `disabled`, and `onChanged`, each described above.

**Variants:** `style` (`outline`, `shaded`, or `simple`) and `size`.

**Slots:** —

**Responsive props:** —

**Accessibility:** Tab reaches the trigger and shows the focus ring; Enter, Space, or Down Arrow opens the list on the
picked row, and Up and Down Arrow, Home, End, and a typed letter move between rows. A disabled trigger takes no focus.

**Related:** `StratumTextDropdown` shows the picked text; `StratumDropdown` draws the form field; `StratumPopupMenu` and
`StratumMenuItem` in `control.md` draw the list; `StratumCaret` in `utility.md` draws the arrow.

**Catalog path:** Form / Dropdown / Icon dropdown

## Tag dropdown

**When to use and not:** Pick several values from a fixed list in a form, such as skills or assignees, and see each as a
removable tag in the field. One value takes `StratumDropdown`; a list the user filters by typing takes Combobox.

- **`StratumTagDropdown<T>`** — a field you hold the set of: `StratumTagDropdown<String>(label: 'Skills', placeholder:
  'Select skills', options: const [StratumDropdownOption(value: 'design', label: 'Design')], value: skills,
  onChanged: (next) => setState(() => skills = next))`. It wraps itself in `StratumFieldFrame`, so `label`,
  `helperText`, `errorText`, `warningText`, `successText`, and `style` work as that frame states.
- **Picking** — a tap, Enter, Space, or Down Arrow opens one checkbox row per option, the rows of `value` ticked, as
  wide as the field. Ticking or unticking a row keeps the list open and calls `onChanged` with the whole new set, always
  a new `Set` and never the one you passed. You hold the set: the field shows `value`, as one tag per value in the order
  of the set. A value no option holds draws no tag and stays in the set you receive.
- **Tags** — each tag's remove button unticks its row and calls `onChanged`; it takes no Tab stop and a tap area as tall as its tag
  and at least 24 px wide, kept inside the tag on every platform, so wrapped tags never share a tap area; at small the
  tag is 16 px tall, so the area is under 24 px there and the open list's rows are the path that meets the platform
  target. A press on a remove button never opens the list and leaves an open one open. Backspace in
  the focused field removes the last tag; typed characters change nothing.
- **Rows** — `maxLines` (default 3, at least 1; a debug build asserts below 1) is the most rows the tags wrap onto.
  Each row is one tag high and the box grows one row at a time. Tags past the last row collapse into a "+N" tag that counts the hidden ones and ends the
  last row; at least the first row always shows, the box never scrolls inside, and a tap on the count opens the list like
  a tap anywhere on the field. `maxLines: 1` keeps the tags on one line, each as tall as the box, with the same "+N" tag;
  large text grows the box, never a second line.
- **Open focus** — the list opens with focus on the first ticked row in list order, else on the first row that is not
  disabled.
- **Screen reader** — the field reads as one menu button, open or closed, with its label (else `semanticLabel`, and the
  field needs one of them, else it does not build), then each tag's label, then the hidden count ("2 more") and the picked
  count ("3 selected"). After each change to `value` a screen reader hears the picked count, in English or Thai.
  `pickedCountLabel` replaces that phrase in both places; set it again whenever the count changes. Each remove button
  reads "Remove" and its tag's label, and a screen reader reaches it though it takes no Tab stop; `removeLabel` replaces
  the word "Remove" (`removeLabel: 'Delete'` reads "Delete Design").
- **Items** — `leftItem` and `rightItem` take the kinds `StratumTextInput` takes (an icon, a prefix or suffix, a right
  button, a text dropdown) and draw them at the field's size step, one on each side. An item that acts takes its own Tab stop, before
  the field for `leftItem` and after it for `rightItem`, and a tap of at least 24 × 24 px on every platform; a press on
  it never opens the list.
- **Shortcut** — `shortcut` (a `StratumKeyboardShortcut` a `StratumShortcutScope` above declares) draws the shortcut's
  resolved key caps before the caret while no tag shows and the field is not loading. The field binds no key, a tap
  opens the list and never runs the shortcut, and the key names follow the field's name while the caps are allowed
  to show, a tag included. A box too narrow for its items and caret clips them at its edge.
- **Empty and loading** — an empty `options` list opens with one disabled row reading `emptyLabel`, else the built-in
  "No options". `loading: true` draws the spinner at the end of the box and opens the list with three loading rows; a
  screen reader reads the field's name, then `loadingLabel` (else "Loading"), as busy. You set `loading` back to false
  when the options arrive.
- **Disabled** — `disabled: true` fades the whole field once at the theme's disabled opacity; the box, tags, items, and
  caret keep their enabled colors under that fade. The field takes no focus and no tap, does not open, and reads as
  disabled to a screen reader.
- **Size** — `size` picks the Figma step (small 32 px, medium 40 px, large 48 px high) and the tags are small in a small field and medium in the larger steps;
  `customHeight` and `customWidth` work as on `StratumDropdown`, `customHeight` at least 24 px.
- **Required** — `isRequired: true` draws a ✱ while no tag shows; a screen reader reads the field as required either way.
- **Needs an `Overlay`** — the list opens on one, which a `MaterialApp`, a `WidgetsApp`, or a `Navigator` provides.
- **List sheet** — below the tablet window size the list opens in a modal layout, a bottom sheet by default, instead
  of beside the field; `menuStyle` (`StratumMenuStyle.floating`) sits it 8 px in from the screen edges, at most 400 wide with those margins, centred, and null
  takes the default. From the tablet size up it does nothing. The sheet shows the field's `label` as its title, and none
  without a `label`. In the sheet the rows are one Tab stop: Tab and Shift+Tab move focus between them and the
  sheet's drag handle, never close it, and a Tab back lands on the row that last held focus.

**Short example:** `StratumTagDropdown<String>(label: 'Skills', placeholder: 'Select skills', options: skillOptions,
value: skills, onChanged: (next) => setState(() => skills = next))`

**Key props:** `options`, `value`, `onChanged`, `placeholder`, `label`, `helperText`, `errorText`, `warningText`,
`successText`, `isRequired`, `leftItem`, `rightItem`, `shortcut`, `emptyLabel`, `menuStyle`, `useRootNavigator` (as in Popup menu), `loadingLabel`, `loading`,
`semanticLabel`, `pickedCountLabel`, `removeLabel`, `style`, `size`, `customWidth`, `customHeight`, `focusNode`, `autofocus`, and `disabled`, each described
above.

**Variants:** `style` (`outline` or `shaded`), `size`, the status message (error, warning, or success), and `loading`.

**Slots:** `leftItem` and `rightItem`.

**Responsive props:** —

**Accessibility:** Tab reaches the field and shows the focus ring; Enter, Space, or Down Arrow opens the list, where Up
and Down Arrow, Home, End, and a typed letter move between rows. A remove button takes no Tab stop. A disabled field
takes no focus.

**Related:** `StratumDropdown` picks one value; `StratumFieldFrame` draws the label, the message, and the focus ring;
`StratumPopupMenu` and `StratumMenuItem` in `control.md` draw the list; `StratumTag` in `display.md` draws a tag; `StratumTextInput` shares the item kinds.

**Catalog path:** Form / Dropdown / Tag dropdown

## Inline editable text

**When to use and not:** Rename or edit one visible value where it is read, such as a board name or a record title,
with no form or dialog. One field among others in a form takes Text input, a value that needs several
lines takes Text area, and an edit that needs explicit save and cancel buttons has no Stratum component yet.

- **`StratumInlineEditableText`** — a single line that reads as plain text until the user activates it:
  `StratumInlineEditableText(text: name, semanticLabel: 'Board name', onSubmitted: (next) => setState(() => name =
  next))`. `text` is the text shown, as with a slider; `onSubmitted` hears the text the user commits, and a parent that
  refuses it keeps showing its own `text`. A null `onSubmitted` makes the text read only: a double click, double tap, or
  long press starts no edit, Tab skips it, and an edit under way ends with the shown text kept. `semanticLabel` is
  required and names what the text edits, since the field draws no label of its own. `placeholder` shows in a lighter
  look while `text` is empty, as a noun phrase such as "Team name".
- **Editing** — a double click, a double tap, or a long press, or Enter or Space on the focused text, starts editing in
  one line; a single click or tap only focuses, with no ring; the shown text wraps. Enter or moving focus away commits,
  but a focus loss from the app or window going inactive neither commits nor cancels: the edit stays open and focus
  returns on resume. While an input method is composing text, Enter and Esc go to it and neither commits nor cancels. Esc cancels
  and restores the text from before the edit, and stops at the field, so a dialog or sheet that holds it stays open. A
  commit that leaves the text empty or unchanged reports nothing and keeps the text from before. Until editing starts
  the field builds no text controller or editor.
- **Status message** — `errorText`, `warningText`, and `successText` show in the status row under the text with a glyph
  (`⚠` or `✓`) beside it, never by color alone; the most severe of the set texts is the one shown.
- **Look** — the text has no box at rest. The ring shows on hover and on any focus but a click or tap (and a key pressed after a click turns
  it on), and a disabled value or one with a status message draws it only while focused. The mouse shows the text
  cursor over an enabled value. `style` (`outline` or `shaded`) picks how the fill and border show.
- **Size** — the box is 30 px tall and fills its parent's width; `customWidth` (logical px, finite and above 0) sets the
  width and `customHeight` the least height, and the box grows with a wrapped text or a larger text scale.
- **Bleed** — the fill, border, and ring sit 8 px out from each side of the text and 1 px above and below, inside the
  box, so nothing paints outside it and a clipping parent cuts nothing; the text sits 8 px in, so offset the field to
  line it up with its neighbours.
- **Right to left** — the text starts at the right edge and the caret follows the text direction.
- **Disabled** — `disabled: true` dims the text, takes it out of Tab order, and refuses its pointer input; the mouse
  shows the forbidden cursor over the box.
- **Needs an `Overlay`** — the text selection menu and handles open on one, which a `MaterialApp`, a `WidgetsApp`, or a
  `Navigator` provides; a test host adds one with `Overlay.wrap`.
- **In a Row** — wrap the field in `Flexible` or `Expanded` so a long draft scrolls instead of overflowing.

**Short example:** `StratumInlineEditableText(text: name, placeholder: 'Team name', semanticLabel: 'Board name',
errorText: nameError, onSubmitted: (next) => setState(() => name = next))`

**Select tooltip:** `selectionActionsBuilder` (a `SelectTooltipActionsBuilder?`) rewrites the actions of the select tooltip this field opens over a selection, after the app-wide `StratumSelectTooltipDefaults.actionsBuilder`; null opens them as they are. `contextMenuBuilder` (an `EditableTextContextMenuBuilder?`) replaces the whole toolbar; null opens the select tooltip. A touch long-press opens its row, a secondary click, the menu key, or Shift+F10 opens its list.

**Key props:** `text`, `onSubmitted`, `placeholder`, `semanticLabel`, `errorText`, `warningText`, `successText`,
`style`, `disabled`, `customWidth`, `selectionActionsBuilder`, `contextMenuBuilder`, and `customHeight`, each described above.

**Variants:** `style` (`outline` or `shaded`), the status message (error, warning, or success), an empty text with a
placeholder, and `disabled`.

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads a text field with `semanticLabel` as the name, the text as the value, and the
hint "Press to edit" (or its Thai form), followed by the status message when one shows; a status message is announced
once when it appears. Tab reaches the text and Enter or Space starts editing, as does the screen reader's activate
action; a double click, double tap, or long press starts it too; while editing, Enter and moving focus away commit and
Esc cancels. The text is 28 px tall at rest, which meets 24 x 24 px but not the 44 px iOS and 48 px Android minimum; Tab
with Enter starts the same edit. Ring, fill, and status color changes jump under reduced motion. The placeholder keeps
the theme's secondary text color, 3.98:1 on the light page.

**Related:** `StratumFieldFrame` draws the status message; `StratumTextArea` takes several lines.

**Catalog path:** Form / Inline editable text

## Number input

**When to use and not:** Take a number the user types or steps, such as seats or an item count, with a minimum, a
maximum, or a step. A number that is free text with no range or step, such as a phone number, takes Text
input, and a value that only steps within a narrow fixed range and is never typed takes Stepper.

- **`StratumNumberInput`** — a numeric field you hold the number of: `StratumNumberInput(label: 'Seats', value: seats,
  min: 1, max: 100, onChanged: (next) => setState(() => seats = next))`. It wraps itself in `StratumFieldFrame`, so
  `label`, `helperText`, `errorText`, `warningText`, `successText`, and `style` work as that frame states. `value` is
  the number shown, as with a slider, and `onChanged` hears each change to a number inside the range, whether the user typed it, pressed
  a step chip, or used a key. A parent that refuses a change keeps showing its own `value`; the field reads it again after each change
  it reports and on every rebuild, except while the user is typing, when the typed text stays until the user leaves the
  field. A null `onChanged` makes the field read only: the chips are unavailable and the text cannot be edited.
- **Range and step** — `min` and `max` are nullable (null sets no bound); `step` defaults to 1 and must be above 0, and
  `min` must not be above `max`, which asserts in debug builds. A `value` outside the range shows the nearest bound and
  reports an error in debug builds. A fractional `step`, `value`, `min`, or `max`, such as 0.5, lets the field take decimals with one decimal
  point, and a comma counts as that point only while the text has no point (with one, a comma is a grouping mark and is
  dropped, so "1,000.5" reads 1000.5); the point is decided at each keystroke from the props as passed then, or from a point already in the text, so a typed "2." that reports the whole 2 keeps it; otherwise it takes digits only, and a minus sign needs a `min` below 0 or none. A whole `step`, `min`, and `max` make a whole-number field: a fractional `value` there keeps its point only while the text shows one, so deleting the point ends decimals for that field. A touch device shows the
  numeric keyboard, with a point key when the `step`, `min`, or `max` is fractional; the keyboard never changes during an edit.
- **Typing** — the field reports a typed number as soon as it is inside the range; a typed number outside it waits
  until the user leaves the field or presses Enter, then clamps to the nearest bound with no message, and an empty field
  puts the last number back; Enter keeps focus in the field.
- **Step chips** — the up and down chips and the Up and Down keys each add or subtract one `step`; a held chip repeats
  its step every 100 ms after 400 ms. Home and End jump to `min` and `max`, and Page Up and Page Down step ten times,
  stopping at the bounds. At a bound the matching chip dims, stays visible, and reads unavailable. The chips keep the
  size Figma draws, under 24 px, each press area is its chip's height by the chip column's width, and they take no Tab
  stop; the typed field and the keys reach the same action. The mouse wheel never changes the value.
- **Size** — `size` picks the Figma step (small 32 px, medium 40 px, large 48 px tall), and the theme's default applies
  when null. `customWidth` (logical px, finite and above 0) sets the width of the whole field, 280 by default;
  `customHeight` sets the height of the box, at least 24 px (a smaller value asserts in debug and draws 24 px), and
  picks the step that fits it; the chips keep their drawn size and shrink only to share a box shorter than two of them.
- **`isLoading`** — shows a spinner beside the chips; the field stays typeable and steppable. A screen reader reads the field's name, then the built-in "Loading", as one node; the spinner adds none.
- **`StratumNumberInputMetrics`** — `StratumNumberInputMetrics.of(size)` holds the sizes the field draws: `width`,
  `height`, `chipWidth`, `chipHeight`, `shadedChipHeight`, `shadedInset`, `shadedGap`, `glyphSize`, `dividerThickness`, `spinnerSize`,
  `startPadding`, and `endPadding`.
- **Disabled** — `disabled: true` fades the whole field once at the theme's disabled opacity, takes it out of Tab
  order, and refuses its pointer input, the chips included; the box, the number, the caret, and the chips keep their
  enabled colors under that fade. The mouse shows the forbidden cursor over the box.
- **Needs an `Overlay`** — a text selection menu and handles open on one, which a `MaterialApp`, a `WidgetsApp`, or a
  `Navigator` provides; a test host adds one with `Overlay.wrap`.

**Short example:** `StratumNumberInput(label: 'Seats', value: seats, min: 1, max: 100, helperText: 'Up to 100',
errorText: seatsError, onChanged: (next) => setState(() => seats = next))`

**Select tooltip:** `selectionActionsBuilder` (a `SelectTooltipActionsBuilder?`) rewrites the actions of the select tooltip this field opens over a selection, after the app-wide `StratumSelectTooltipDefaults.actionsBuilder`; null opens them as they are. `contextMenuBuilder` (an `EditableTextContextMenuBuilder?`) replaces the whole toolbar; null opens the select tooltip. A touch long-press opens its row, a secondary click, the menu key, or Shift+F10 opens its list.

**Key props:** `value`, `onChanged`, `min`, `max`, `step`, `isLoading`, `size`, `label`, `helperText`, `errorText`,
`warningText`, `successText`, `style`, `disabled`, `customWidth`, `selectionActionsBuilder`, `contextMenuBuilder`, and `customHeight`, each described above.

**Variants:** `style` (`outline` or `shaded`), `size`, the status message (error, warning, or success), `isLoading`,
and `disabled`.

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads an adjustable value with its `label` as the name, its number as the value, the
number an increase or a decrease would give, and the status message or helper text as the hint; its increase and
decrease actions step by one `step`. Each chip keeps its own node, named "Increase <label>" or "Decrease <label>", and
reads unavailable at a bound. `label` is still recommended: with none, the node and the chips read a generic built-in name
("Number"). Tab reaches the field as one stop and shows the focus ring, and Tab again leaves it. The
chips are under 24 px by design, and the typed field with the arrow keys is the equivalent control. Ring, fill, and
status color changes jump under reduced motion.

**Related:** `StratumFieldFrame` draws the label, the message, and the focus ring; `StratumSpinnerIndeterminate` in `feedback.md`
draws the spinner.

**Catalog path:** Form / Number input

## Stepper

**When to use and not:** Raise or lower a small count by fixed steps within a narrow range, such as guests, nights, or
the quantity of a cart row, with the number always visible between two buttons. A number the user should type, or a
wide range, or a number the user mostly types, takes Number input.

- **`StratumStepper`** — a count you hold the number of: `StratumStepper(label: 'Adults', unit: 'guests', value: guests, min: 1, max: 10,
  onChanged: (next) => setState(() => guests = next))`. `value` is the number shown, as with a slider, and `onChanged`
  hears each change, whether the user typed it, pressed a button, held one, used a key, or used a screen-reader action.
  A parent that refuses a change keeps showing its own `value`. A null `onChanged` makes the stepper read only: the
  number takes no typing and both buttons are unavailable, the trash included. The stepper draws no label or helper
  text: `label` names it for a screen reader, and `unit` names what it counts.
- **Typing** — a click on the number places the caret, with the text cursor over the number cell. The typed number
  follows Number input's rules: the decimal point only when `step`, `min`, `max`, or `value` is fractional or the text
  already holds one; a comma is the point while the text has none, else a grouping mark that drops; a minus sign only
  when `min` allows a negative. An in-range number reports while typed; an empty or out-of-range one waits until Enter
  (focus stays) or a leave, then clamps to the nearest bound, and an empty one puts the value back. The mobile keyboard
  is numeric, with a decimal key and a sign key from `step`, `min`, and `max`.
- **Range and step** — `min` and `max` are nullable (null sets no bound); `step` defaults to 1 and must be above 0, and
  `min` must not be above `max`, which asserts in debug builds. A `value` outside the range shows the nearest bound and
  reports an error in debug builds. At a bound only the button for that direction dims and does nothing; it stays in
  the tree and reads unavailable. A held button repeats its step every 100 ms after 400 ms, and a drag that starts on a
  button scrolls and never steps.
- **Delete mode** — a non-null `onRemovePressed` turns the minus button into the trash while `value` is at `min`;
  pressing it calls `onRemovePressed` once, with no step and no repeat, as a cart row removes its line. It reads
  "Remove <target>", never a decrease; the target is `label`, else `unit`.
- **Keyboard** — Tab reaches the stepper as one stop and shows the focus ring; the buttons are no Tab stops. Up and Down
  step by one `step`, Left and Right move the caret, Home and End jump to `min` and `max`, and Page Up and Page Down
  step ten times, stopping at the bounds. In delete mode (`onRemovePressed` set, value at `min`), Delete and Backspace
  edit the number and call `onRemovePressed` once the number text is empty, and the number node offers a matching
  "Remove <target>" action; no arrow key removes. A mouse press on a button focuses the number; a touch on a button
  leaves the on-screen keyboard closed.
- **Screen reader** — the number reads as a text field with `label`, the value with `unit` ("3 guests"), and increase
  and decrease actions; the buttons keep their own nodes. Pass `label` or `unit`: with neither, the node and the buttons
  read a generic built-in name ("Number").
- **Status message** — `errorText`, `warningText`, and `successText` show in the status row under the box with a glyph
  (`⚠` or `✓`) beside the text, never by color alone; the most severe of the set texts is the one shown.
- **Size** — `size` picks the Figma step (small 88 x 32 px, medium 120 x 40, large 150 x 48), and the theme's default
  applies when null. `customWidth` (logical px, finite and above 0) sets the least width of the box, and a long number
  still widens it, so nothing clips; `customHeight` sets the height of the box and picks the step that fits it, while
  the buttons keep the width of that step (24, 32, or 40 px).
- **Right to left** — the stepper mirrors: the minus button sits on the right and the plus button on the left.
- **`StratumStepperMetrics`** — `StratumStepperMetrics.of(size)` holds the sizes the stepper draws: `width`, `height`,
  `buttonWidth`, `glyphSize`, `dividerThickness`, `shadedGap`, and `numberPadding`.
- **Disabled** — `disabled: true` fades the whole stepper once at the theme's disabled opacity, takes it out of Tab
  order, and refuses its pointer input, the buttons included; the box, the number, the caret, and the buttons keep
  their enabled colors under that fade. The mouse shows the forbidden cursor over the box.

**Short example:** `StratumStepper(unit: 'guests', value: guests, min: 1, max: 10, errorText: guestsError, onChanged:
(next) => setState(() => guests = next))`; in a cart row, add `onRemovePressed: () => removeLine(line)`.

**Select tooltip:** `selectionActionsBuilder` (a `SelectTooltipActionsBuilder?`) rewrites the actions of the select tooltip this field opens over a selection, after the app-wide `StratumSelectTooltipDefaults.actionsBuilder`; null opens them as they are. `contextMenuBuilder` (an `EditableTextContextMenuBuilder?`) replaces the whole toolbar; null opens the select tooltip. A touch long-press opens its row, a secondary click, the menu key, or Shift+F10 opens its list.

**Key props:** `value`, `onChanged`, `min`, `max`, `step`, `unit`, `label`, `onRemovePressed`, `size`, `errorText`,
`warningText`, `successText`, `style`, `disabled`, `customWidth`, `selectionActionsBuilder`, `contextMenuBuilder`, and `customHeight`, each described above.

**Variants:** `style` (`outline` or `shaded`), `size`, the status message (error, warning, or success), delete mode,
and `disabled`.

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads an adjustable value with the number and `unit` as the value, such as "3
guests", and the number an increase or a decrease would give; its increase and decrease actions step by one `step`. Each
button keeps its own node, named "Increase <target>" or "Decrease <target>" (the target is `label`, else `unit`, else the built-in "Number"), and reads unavailable at a bound; in delete mode
the trash reads "Remove <target>". The value node carries the `label` as its name, or the built-in "Number" with neither `label` nor `unit`. The buttons keep the size Figma draws, 24 x 32 px at the smallest, and the Up and Down keys are the equivalent control. Hover, press, and ring changes jump under reduced
motion, and a status message is announced when it appears.

**Related:** `StratumFieldFrame` draws the ring and the status message; `StratumNumberInput` takes a typed number.

**Catalog path:** Form / Stepper

## Text area

**When to use and not:** Take open-ended prose of unknown length, such as a comment, a note, a bio, or a message, where
the text may hold line breaks. One short line takes Text input, and text that needs formatting takes the
planned Rich text editor.

- **`StratumTextArea`** — a multiline field: `StratumTextArea(label: 'Message', placeholder: 'Your message',
  onChanged: save)`. It wraps itself in `StratumFieldFrame`, so `label`, `helperText`, `errorText`, `warningText`,
  `successText`, and `style` work as that frame states. Pass `controller` and `focusNode` to own the text and the
  focus; leave them null and the field keeps its own, and a `controller` you drop leaves its text in the field.
  `placeholder` shows while the text is empty, as a noun phrase and
  never in place of the label. Text taller than the box scrolls inside it under the Stratum scrollbar, which shows
  while the text scrolls, with the arrow cursor over the bar; by default the box never grows by itself. Enter inserts a
  line break and never submits a form.
- **Room for the scrollbar** — under an app-wide macOS or Windows scrollbar look the end padding grows from 12 px to the
  bar's 15 or 16 px, so the bar covers no text. A box with `maxLines: 1` scrolls sideways and grows its bottom padding
  from 8 px instead. The custom look keeps both paddings. In a resizable box the macOS and Windows bars end where the
  resize corner starts.
- **Growing with the text** — `minLines` or `maxLines` (each at least 1, `minLines` no more than `maxLines`) makes the
  box grow with its text, from `minLines` lines (one when only `maxLines` is set) up to `maxLines` lines (no limit when
  only `minLines` is set), then the text scrolls inside. Such a box draws no resize corner and takes `customHeight` as
  its least height. Both null keep the fixed, resizable box.
- **Read only** — `readOnly: true` keeps the field focusable with its text, takes no edit, shows no caret, and reads as
  read only to a screen reader.
- **Name with no visible label** — `semanticLabel` (not empty) is the name a screen reader reads for a field that shows
  no `label`, such as "Reply to Jane Cooper"; a `label` that shows stays the name.
- **Resizing** — the box starts 96 px tall, or at `customHeight` when that is taller, and the user drags the
  bottom-end corner to make it taller, never below 96 px and never past the room a bounded parent leaves. `isResizable: false` removes the corner, which a field in a
  list row wants so the row height stays put. The corner's hit box is 24 x 24 px around its 8 px glyph. No key resizes
  the box, and a changed `customHeight` replaces a height the user dragged.
- **Size** — `customWidth` (logical px, finite and above 0) sets the width of the whole field, 280 by default;
  `customHeight` sets the starting height of the box. A parent that offers less height than the field needs leaves the
  field at its own height, drawn past the parent's edge, with no overflow error; give it room.
- **`StratumTextAreaMetrics`** — `StratumTextAreaMetrics.standard` holds the sizes the field draws: `width`,
  `minHeight`, `verticalPadding`, `horizontalPadding`, `cornerGlyphSize`, `cornerInset`, and `cornerHitSize`.
- **Disabled** — `disabled: true` fades the whole field once at the theme's disabled opacity, takes it out of Tab
  order, and refuses its pointer input, the corner included; the box, the text, the placeholder, the caret, and the
  resize corner keep their enabled colors under that fade. The mouse shows the forbidden cursor over the box.
- **Needs an `Overlay`** — a text selection menu and handles open on one, which a `MaterialApp`, a `WidgetsApp`, or a
  `Navigator` provides; a test host adds one with `Overlay.wrap`.

**Short example:** `StratumTextArea(label: 'Message', placeholder: 'Your message', helperText: 'Share what you have
tried', errorText: messageError, onChanged: (text) => draft = text)`

**Select tooltip:** `selectionActionsBuilder` (a `SelectTooltipActionsBuilder?`) rewrites the actions of the select tooltip this field opens over a selection, after the app-wide `StratumSelectTooltipDefaults.actionsBuilder`; null opens them as they are. `contextMenuBuilder` (an `EditableTextContextMenuBuilder?`) replaces the whole toolbar; null opens the select tooltip. A touch long-press opens its row, a secondary click, the menu key, or Shift+F10 opens its list.

**Key props:** `controller`, `focusNode`, `onChanged`, `placeholder`, `label`, `helperText`, `errorText`, `warningText`,
`successText`, `semanticLabel`, `minLines`, `maxLines`, `readOnly`, `style`, `isResizable`, `selectionActionsBuilder`, `contextMenuBuilder`, `disabled`, `customWidth`, and `customHeight`, each described above.

**Variants:** `style` (`outline` or `shaded`), the status message (error, warning, or success), `isResizable`, and
`disabled`.

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads a multiline text field with its `label` as the name, its text as the value,
and the status message or helper text as the hint; a status message is announced once when it appears. Tab reaches the
field and shows the focus ring, and Tab again leaves it, so the field never traps focus. The box has no keyboard
resize: the text stays reachable by scrolling, and `isResizable: false` removes the corner drag. The corner glyph is
hidden from a screen reader. Ring, fill, and status color changes jump under reduced motion, and the resize drag never
animates. The placeholder follows the theme's secondary text color in every theme, 3.98:1 on the light page and above
4.5:1 under high contrast, so the label carries the name.

**Related:** `StratumFieldFrame` draws the label, the message, and the focus ring; `StratumScrollbar` in `control.md` scrolls the
text.

**Catalog path:** Form / Text area

## Text input

**When to use and not:** Take one open-ended line, such as a name, an email, a URL, or a search query. Text that may
hold line breaks takes Text area, a value picked from a list takes Combobox, and a number with a range or step takes
Number input.

- **`StratumTextInput`** — a single-line field: `StratumTextInput(label: 'Email address', onChanged: save,
  onSubmitted: send)`. It wraps itself in `StratumFieldFrame`, so `label`, `helperText`, `errorText`, `warningText`,
  `successText`, and `style` work as that frame states. Pass `controller` and `focusNode` to own the text and the
  focus; leave them null and the field keeps its own, and a `controller` you drop leaves its text in the field.
- **Value** — `onChanged` hears the whole value after each edit. Enter, or the keyboard's action key, sends the value
  to `onSubmitted` and never adds a line; `textInputAction` defaults to done. `keyboardType`, `obscureText`,
  `autofillHints`, `inputFormatters`, `autofocus`, and `readOnly` pass to the editable text as Flutter's own field
  takes them; the text field node stays one line at every `maxLines`, since Enter sends and no break enters the value; with no `keyboardType`, a one-line field infers it from `autofillHints` and a multi-line field gets the plain text keyboard. A value longer than the box scrolls on its one line and runs under the box's padding to the border, or
  to the edge of the part beside it; the caret at the end keeps its gap. `maxLines` (default 1, at least 1; a debug build asserts below 1) is
  how many lines the value shows. At 1 the value scrolls sideways on its one line. Above 1 the value wraps and the box
  grows one line per wrapped line up to `maxLines`, then keeps its height and the value scrolls vertically. A drag
  on the value scrolls it only while the field has focus, so unfocused, a vertical drag moves the page; the wheel, a
  trackpad, and the scrollbar scroll it at any time. The placeholder wraps up to `maxLines` and
  ends with an ellipsis. An obscured field keeps one line whatever `maxLines` says. Typed and pasted line breaks never
  enter the value, at any `maxLines`; Enter sends the value. Under an app-wide macOS or Windows scrollbar look a
  multi-line field's end padding widens to the bar's 15 or 16 px where it draws a scrollbar, as on desktop.
- **Size** — `size` picks the Figma step (small 32 px, medium 40 px, large 48 px high), and the theme's default
  applies when null; the box never draws shorter than its step. `customHeight` sets the box height, at least 24 px (a smaller value asserts in debug and draws 24 px), and picks
  the largest step that fits it for the text and the parts inside, so 36 px takes the 32 px step. The field fills the
  width of its parent; `customWidth` (logical px, finite and above 0) sets it instead, and a narrower parent wins.
  Give it a bounded width: inside a `RowLayout`, wrap it in `Expanded` or set `customWidth`.
- **`StratumTextInputMetrics`** — `StratumTextInputMetrics.of(size)` holds the sizes the field draws: `height`,
  `textStyle`, `horizontalPadding`, `itemGap`, `clearInset`, `clearSide`, `clearGlyphSize`, `spinnerSize`,
  `spinnerEndPadding`, `iconSize`, `requiredMarkStyle`, `requiredMarkEndPadding`, `shortcutEndPadding`, and the item
  values `leftIconPadding`, `rightIconPadding`, `prefixTextStyle`, `suffixTextStyle`, `affixPadding`, `dividerWidth`,
  `buttonPadding`, `buttonSize`, `buttonHeight`, and `buttonContentPadding`.
- **Items** — `leftItem` takes a `StratumTextInputLeftItem` (`.icon(icon:, semanticLabel:, onPressed:)` or
  `.prefix('https://')`, or `.dropdown(StratumTextDropdown(...))`) and `rightItem` a `StratumTextInputRightItem`
  (`.icon(...)`, `.suffix('kg')`, `.button(label: 'Copy', onPressed: copy)`, or `.dropdown(...)`); null draws none. Each side takes only its own kinds, so a suffix on the
  left does not compile, and each item draws at the field's size step. An icon with no `onPressed` is decorative and
  unread; with `onPressed` it is a ghost icon button that needs `semanticLabel` (an assert fails without one) and shows
  it as its tooltip. A dropdown item takes one
  `StratumTextDropdown`, drawn at the field's size step with its own Tab stop; one that sets its own `size`, or any other
  widget, does not build (a debug assert fails). A prefix
  or suffix draws its text on the Figma surface with the divider facing the value. The left item sits at the start and
  the right item at the end, so both swap under right-to-left text. Items keep their width and the value narrows
  first, except that a dropdown item shortens its label with an ellipsis before the value drops below one box height
  of width; at larger text the button grows with its label. Read the item with a Dart `switch` on its case classes
  (`StratumTextInputLeftIcon`, `StratumTextInputLeftPrefix`, `StratumTextInputLeftDropdown`, `StratumTextInputRightIcon`,
  `StratumTextInputRightSuffix`, `StratumTextInputRightButton`, `StratumTextInputRightDropdown`).
- **Required** — `isRequired: true` reads the field as required and draws a ✱ at the end of the box while the value is
  empty; a tap on the mark focuses the field, and a screen reader hears no extra node for it.
- **Disabled** — `disabled: true` fades the whole field once at the theme's disabled opacity, takes it out of Tab
  order, and refuses its pointer input; the box, the value, the placeholder, the caret, and the items keep their enabled
  colors under that fade. The mouse shows the forbidden cursor over the box.
- **Clear button** — `isClearable: true` shows a clear button while an enabled field holds a value, whether the user
  typed it or your code set it on the `controller`. One press empties the value, keeps focus in the field, then calls
  `onChanged('')` and `onCleared`. It takes no Tab stop (a keyboard user selects all and deletes) and reads "Clear" plus
  the `label`; `clearButtonLabel` replaces "Clear". The button shows that name as its tooltip.
  A read-only field shows no clear button.
- **Loading** — `loading: true` draws a spinner at the end of the box in place of the clear button and the required
  mark, whether or not the field holds a value; the field stays editable. The spinner adds no node: the field reads its
  `label`, then "Loading" (`loadingLabel` replaces it), and announces nothing when loading starts or ends. A disabled
  loading field fades the spinner with the rest.
- **Shortcut** — `shortcut` (a `StratumKeyboardShortcut` a `StratumShortcutScope` above declares) draws the shortcut's
  resolved key caps as a subtle group at the end of the box, while the field is empty and has no focus. The field binds
  no key and a tap focuses it and never runs the shortcut: the scope runs the shortcut, so its `onInvoked` calls
  `focusNode.requestFocus()`. The screen reader name of the field ends with the key names after a comma while the caps
  are allowed to show, a value or focus included. A disabled field fades the keys with the rest; a disabled
  shortcut fades them alone.
- **Needs an `Overlay`** — a text selection menu and handles open on one, which a `MaterialApp`, a `WidgetsApp`, or a
  `Navigator` provides; a test host adds one with `Overlay.wrap`.

**Short example:** `StratumTextInput(label: 'Email address', keyboardType: TextInputType.emailAddress, autofillHints:
const [AutofillHints.email], errorText: emailError, onChanged: (text) => email = text)`

**Select tooltip:** `selectionActionsBuilder` (a `SelectTooltipActionsBuilder?`) rewrites the actions of the select tooltip this field opens over a selection, after the app-wide `StratumSelectTooltipDefaults.actionsBuilder`; null opens them as they are. `contextMenuBuilder` (an `EditableTextContextMenuBuilder?`) replaces the whole toolbar; null opens the select tooltip. A touch long-press opens its row, a secondary click, the menu key, or Shift+F10 opens its list.

**Key props:** `controller`, `focusNode`, `onChanged`, `onSubmitted`, `label`, `helperText`, `errorText`,
`warningText`, `successText`, `style`, `size`, `disabled`, `customWidth`, `customHeight`, `isClearable`,
`clearButtonLabel`, `loading`, `loadingLabel`, `onCleared`, `leftItem`, `rightItem`, `selectionActionsBuilder`, `contextMenuBuilder`, and `shortcut`, each
described above.

**Variants:** `style` (`outline` or `shaded`), `size`, the status message (error, warning, or success), `disabled`, and
the left item (icon, prefix, or dropdown) and right item (icon, suffix, button, or dropdown).

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads a text field with its `label` as the name, its value, and the status message
or helper text as the hint; a status message is announced once when it appears. Tab reaches the field and shows the
focus ring, Enter submits, and Tab again leaves it. Tab follows the order the eye reads: an acting left icon, the
field, then an acting right icon or the button; a decorative icon, a prefix, and a suffix take no Tab stop. An acting
icon reads as a button named by its `semanticLabel`, and the button item by its label. A loading field reads its label, then "Loading", and the spinner
stays out of the tree. Ring, fill, and status color changes jump under reduced motion.

**Related:** `StratumFieldFrame` draws the label, the message, and the focus ring; `StratumTextArea` takes several lines.

**Catalog path:** Form / Text input / Text input

## Tag input

**When to use and not:** Enter several free-form values in a form, such as emails, labels, or keywords, and see each as a
removable tag in the field. One value takes `StratumTextInput`; values picked from a fixed list take
`StratumTagDropdown`.

- **`StratumTagInput`** — a field you hold the list of: `StratumTagInput(label: 'Invite by email', placeholder: 'Add
  emails', value: emails, onChanged: (next) => setState(() => emails = next))`. It wraps itself in `StratumFieldFrame`,
  so `label`, `helperText`, `errorText`, `warningText`, `successText`, and `style` work as that frame states. The field
  needs a `label` or a `semanticLabel`, else it does not build.
- **Tags** — one tag draws for each entry of `value`, in order, a repeated value twice (no entry is empty; a debug
  build asserts), then a text input for typing, wrapping onto rows (see Rows). Every tag is shaded with a remove button: medium tags in a large or medium field, small
  tags in a small field. A remove button calls `onChanged` with the whole new list, always a new list and never the one
  you passed. With no `onChanged`, the field shows its tags with no remove button and the removal keys do nothing.
- **Rows** — `maxLines` (default 3, at least 1; a debug build asserts below 1) is the most rows the box grows to, one
  row at a time, at every text scale. Past it the box keeps its height and the rows scroll, with no "+N" count. The
  box's padding scrolls away with the rows: the rows clip at the box's inner edge, a row at either end sits one padding
  from it, and the scrollbar draws at the box's end edge, clear of every tag; under an
  app-wide macOS or Windows look the end padding widens to the bar's 15 or 16 px. Typed
  text that wraps onto many lines (a long URL) counts as one row and scrolls inside the rows. A drag
  scrolls the rows only while the field has focus, so a drag before focus scrolls the page; the wheel and a trackpad
  scroll them at any time. Typing or selecting a tag scrolls its row into view, with no animation under reduced motion.
  Rows of small tags stand 8 px apart, and a tag longer than the row keeps one line and ends in an ellipsis, while a
  screen reader reads its full value.
- **Removal keys** — a remove button takes no Tab stop, and focus stays in the input through every removal. With no typed
  text, one Backspace removes the last tag at once; a held Backspace removes only that first tag, and its repeats remove
  none, so a fresh press removes the next. With typed text, Backspace deletes a character. The back arrow at the start of
  the input selects the last tag (a ring shows around it), and the back and forward
  arrows then move the selection (Left and Right swap in right-to-left text); the forward arrow past the last tag hands
  the caret back to the input. Delete or Backspace removes the selected tag, Escape clears the selection, and a tap in
  the input or any typed character clears it and types as usual. A removal leaves at once with no undo, and the field
  announces "Removed" plus its value once.
- **Commit keys** — Enter, a comma (ASCII, Arabic ،, full-width ，, or ideographic 、), the soft keyboard's action key,
  Tab, or moving focus out of the field commits the typed text: `onChanged` gets the whole list with the new value last.
  Tab keeps the caret in the input, so typing goes on; a second Tab with no typing since leaves the field, as does Shift+Tab
  or a Tab on an empty or blank-only input. Each
  piece is trimmed; a blank piece is skipped, and a piece equal to a tag (same letter case) or to an earlier piece of the
  same commit is skipped with an "already added" announcement. Enter on an empty input does nothing. Text an input
  method is still composing never commits.
- **Paste** — pasted text with a comma of any of those scripts or a line break splits on them and commits every piece,
  the last one included, in one `onChanged` call and one announcement. Text with neither, a semicolon included, types
  into the input as usual.
- **The app filters** — the field limits no count and checks no value. A committed piece stays in the input until your
  next `value` holds it, then the input clears and the field announces the addition. Refuse a piece by leaving it out
  of the list you pass back: it stays in the input, and left-out pasted pieces return joined by ", ". Enter, the action
  key, or moving focus out on that text in a later frame commits it again.
- **Placeholder** — `placeholder` shows only while the field holds no tag and no typed text; write it as the action
  ("Add emails"), never as the field's name.
- **Screen reader** — the field reads its label, then each tag's value and its remove button in order, then one text
  field holding the typed text and the hint (the status message, else `helperText`). A swipe reaches each remove button
  and selects no tag. A remove button reads "Remove" plus its value; `removeLabel` replaces the word, such as `'Delete'`
  for "Delete anna". A selected tag announces "<value>, press Backspace to remove" once per selection.
- **Announcement text** — each outcome reads in English or Thai from the app's language. Pass a builder to replace the
  built-in text: `addedLabel: (value) => 'Saved $value'`, `duplicateLabel: (value) => '$value is in the list'`, and
  `selectedTagLabel: (value) => '$value, press Backspace to remove'`. One commit or paste sends one announcement joining
  its pieces in order, and a removal sends one.
- **Items** — `leftItem` and `rightItem` take the kinds `StratumTextInput` takes (an icon, a prefix or suffix, a right
  button, a text dropdown) and draw them at the field's size step, one on each side; the left item draws at the start
  and the right at the end in right-to-left text. An item that acts takes its own Tab stop: Tab runs the left item, the
  input, then the right item, while a decorative icon, a prefix, and a suffix take none. An acting item takes a tap of at
  least 24 × 24 px at the small and medium steps and the platform target at the large step, kept inside the box. On
  several rows each item and the loading spinner stretch to the box height, and their content stays centered on the first
  row of tags, where a one-row box puts it, at any text size. In a narrow field a dropdown item narrows first and leaves
  the tags room to type; a prefix or suffix keeps its width until the tags have none left, then narrows.
- **Size** — `size` picks the Figma step (small 32 px, medium 40 px, large 48 px high for one row); `customWidth` sets the
  width, else the field fills its parent; `customHeight` sets the one-row height, at least 24 px, and picks the inner
  step the tags take.
- **`keyboardType`** — the keyboard the typed text asks for; null takes the platform's text keyboard.
- **`focusNode`** — the field's focus; null makes the field keep its own.
- **`autofocus`** — true takes focus when the field first shows.
- **`readOnly`** — true shows the tags and takes no change: the tags draw with no remove button, typing, paste, Enter, a
  comma, Backspace, Delete, and the arrow keys do nothing, and the field keeps its one Tab stop. A screen reader reads
  the label, each tag, then the text field as read only.
- **`disabled`** — true marks the field disabled: it takes no focus, tap, or key, and fades once at the theme's disabled
  opacity (a disabled component above the field fades it instead, never twice). The remove buttons stay drawn and take no
  press, the mouse shows the forbidden cursor over the whole field, and a screen reader reads the field as disabled.
- **Loading** — `loading: true` draws a spinner at the end of the box, in place of the required mark, and the field
  stays editable: typing, commits, and removals work as usual. A screen reader reads the text field as the `label`, then
  "Loading" (`loadingLabel` replaces it); the spinner adds no node, and nothing is announced when loading starts or
  ends. The field holds no timer: you set `loading` back to false.
- **Required** — `isRequired: true` draws a ✱ at the end of the box while the field holds no tag, no typed text, and no
  loading; a screen reader reads the field as required whatever it holds, and hears no extra node for the mark.
- **Shortcut** — `shortcut` (a `StratumKeyboardShortcut` a `StratumShortcutScope` above declares) draws the shortcut's
  resolved key caps as a subtle group at the end of the box, before the mark, while the field holds no tag and no typed
  text and has no focus. The field binds no key: a tap on the caps focuses the input and never runs the shortcut, a
  printing key typed into the field runs none, and the scope runs the shortcut, so its `onInvoked` calls
  `focusNode.requestFocus()`. The screen reader name of the field ends with the key names after a comma while the caps
  are allowed to show, a tag or focus included.
- **`StratumTagInputMetrics`** — `StratumTagInputMetrics.of(size)` holds the field's own sizes beyond Text input's
  `StratumTextInputMetrics`: `spinnerInset`, `inputWidth` (the least width of the typed text once the field holds a
  tag or text), and `emptyInputWidth` (the least width while it holds neither).

**Short example:** `StratumTagInput(label: 'Invite by email', placeholder: 'Add emails', value: emails, onChanged: (next)
=> setState(() => emails = next))`

**Select tooltip:** `selectionActionsBuilder` (a `SelectTooltipActionsBuilder?`) rewrites the actions of the select tooltip this field opens over a selection, after the app-wide `StratumSelectTooltipDefaults.actionsBuilder`; null opens them as they are. `contextMenuBuilder` (an `EditableTextContextMenuBuilder?`) replaces the whole toolbar; null opens the select tooltip. A touch long-press opens its row, a secondary click, the menu key, or Shift+F10 opens its list.

**Key props:** `value`, `onChanged`, `placeholder`, `label`, `semanticLabel`, `helperText`, `errorText`, `warningText`,
`successText`, `isRequired`, `leftItem`, `rightItem`, `shortcut`, `removeLabel`, `addedLabel`, `duplicateLabel`,
`selectedTagLabel`, `loadingLabel`, `keyboardType`, `maxLines`, `style`, `size`, `customWidth`, `customHeight`,
`focusNode`, `autofocus`, `readOnly`, `selectionActionsBuilder`, `contextMenuBuilder`, `loading`, and `disabled`, each described above.

**Variants:** `style` (`outline` or `shaded`), `size`, the status message (error, warning, or success), and `loading`.

**Slots:** `leftItem` and `rightItem`.

**Responsive props:** —

**Accessibility:** Tab reaches the field and shows the focus ring. A tag shows its value as text, and a status message
adds a glyph beside its color.

**Related:** `StratumTagDropdown` picks several values from a fixed list; `StratumTextInput` takes one value;
`StratumFieldFrame` draws the label, the message, and the focus ring; `StratumTag` in `display.md` draws a tag.

**Catalog path:** Form / Text input / Tag input

## Pin input

**When to use and not:** Show a code of a fixed length, one digit per cell, such as a one-time password or a PIN. A value
whose length varies, such as a password, takes `StratumTextInput`. It takes typed, autofilled, and pasted digits.

- **`StratumPinInput`** — `StratumPinInput(semanticLabel: 'Verification code', controller: codeController)`.
  `semanticLabel` is required and not empty. `length` sets the number of cells, 4 to 8 and 6 by default; a debug build
  asserts outside that range. `controller` holds the code and `focusNode` moves and reports the focus; with none the
  field keeps its own, and a rebuild that drops the app's `controller` keeps its code. The cells draw the ASCII digits
  of the controller text, up to `length`, and nothing else in it. `autofocus` true takes the focus when the field first
  shows; later, request it on `focusNode`.
- **Focus and pointer** — while focused, the next cell to fill, or the last cell of a full code, draws the focus ring
  and a blinking caret; the caret stays steady and colors change at once under reduced motion. A pointer over the row
  draws the hover border on every cell and the text cursor.
- **Disabled** — `disabled`, or a disabled component above, fades the whole field, error and reference lines included,
  drops focus and closes the keyboard, takes no input, and shows the forbidden cursor. The cells draw no error or hover
  look then, and a screen reader still reads the error text as the hint.
- **Screen-reader name** — `semanticLabel`, then the number of digits, `6-digit code` in English or Thai by the app's
  locale. `codeLengthLabel` builds that second part from `length` and must not return empty text.
- **Filled count** — in an iOS or iPadOS app, the screen-reader hint of a `secure` field ends with how many cells are
  filled, `3 of 6` in English or Thai, after the error text and a comma when one shows. A plain field, Android, macOS,
  Windows, Linux, and the web add none. `filledCountLabel` builds it from the filled count and `length` and must not
  return empty text.
- **Reading the code** — `onChanged` gets the whole code after each edit of the user: typing, Backspace, autofill, or a
  paste. A write to `controller` or a selection change makes no call. `onCompleted` gets the code once each time it goes
  from fewer digits than `length` to `length`, by the user or by the app, and when an edit of the user (a paste, an
  autofill, or set text by assistive technology) turns a full code into a different one. It does not repeat for the same
  digits, for another full code the app writes, or for a change of `length` alone. It comes after `onChanged` with the
  same code. The field then keeps its focus, keyboard, and digits.
- **Controller value** — text that holds anything but digits, or more than `length` of them, is written back as the
  cells draw it: at once for a later write, and after the frame at first show, after a new `controller`, or after a
  shorter `length`.
- **Typing and autofill** — the field opens the number keyboard, or the password number keyboard while `secure` is true.
  It takes `0` to `9` only; a digit past the last cell is dropped. It offers the platform's one-time-code autofill,
  which replaces the whole code, and never asks the platform to save it. Inside an app's own `AutofillGroup` the
  platform may still offer to save the code: that group decides for all its fields, and `onDisposeAction:
  AutofillContextAction.cancel` on it stops the offer. The caret stays after the last digit, so Backspace empties the
  last filled cell. A tap anywhere on the row, as wide as the parent, focuses the field, and the field is one Tab stop.
- **No undo** — undo and redo do nothing in the field, by key or by the iOS gestures, so a code the app cleared
  stays cleared.
- **Paste** — a paste by the menu, the paste keys, or the browser replaces the whole code with the ASCII digits of the
  pasted text, up to `length`; a text with no such digit changes nothing. A clipboard read that ends after the focus has
  left replaces the code and does not take the focus back. A screen reader's paste and set text move no focus either. On
  the web the field takes a browser paste only while focused and only when it starts inside the Flutter view, so a paste
  into the host page stays with the page. A keyboard's own clipboard suggestion arrives as typing: fewer digits than
  `length` join the typed ones, and a whole code replaces them.
- **Menu** — a touch or stylus long press, a right click, the menu key, or Shift+F10 opens the select tooltip with Paste
  alone, with no selection handle and no highlight. No text on the clipboard opens no menu, except on the web: the
  browser does not say what the clipboard holds, so the menu always shows Paste there. Items that the app-wide select
  tooltip callback adds stay beside Paste; its Cut, Copy, and Select all do not.
- **Cells** — a filled cell shows a dot while `secure` is true, its default, and its digit while `secure` is false; an
  empty cell shows its box alone. The cells stay left to right under right-to-left text.
- **Width and height** — the cells share the parent's width with a 12 px gap, each at most 48 px wide, and the row is
  centered. The parent must bound the width, as for `StratumTextInput`; a narrow parent shrinks the cells and the row
  never wraps. A cell is 58 px high and grows with the text scale; a digit wider than its cell shrinks to fit it.
- **Style** — `style` (`StratumFieldStyle.outline`, the default, or `.shaded`) sets how the cells are filled and
  bordered.
- **Custom style** — `customStyle` (`StratumPinInputCustomStyle`) recolors one field: `background` and `borderColor` of
  every cell, `digitColor` of the digit and the secure dot, `caretColor`, `errorTextColor`, and `referenceTextColor`. A
  field left null keeps the theme. A set color shows in every state, so a custom border hides the hover, focus, and
  negative borders, and a custom background hides the negative fill. The error text and the focus ring, which keeps the
  theme's color, still show the negative and focus states; hover no longer shows.
- **Error** — `errorText` set turns every cell negative (a shaded cell keeps its fill) and shows the text centered under
  the row, with no glyph. The app clears it. The row under the cells holds at least 24 px and one line of the error
  style even with no error, so a one-line error moves nothing; a longer text wraps and grows the row. It must not be
  empty.
- **Reference** — `reference` set draws one centered line under the error row, `Reference: {reference}` in English or
  Thai by the app's locale. A screen reader reads it as its own text after the field. `referenceLabel` builds the whole
  line in place of it and must not return empty text. `reference` must not be empty.
- **`disabled`** — true fades the whole field, error row and reference line included, at the theme's disabled opacity.

**Short example:** `StratumPinInput(semanticLabel: 'Verification code', length: 4, onCompleted: verifyCode)`

**Key props:** `semanticLabel`, `length`, `controller`, `focusNode`, `autofocus`, `secure`, `errorText`, `reference`,
`referenceLabel`, `codeLengthLabel`, `filledCountLabel`, `style`, `customStyle`, `disabled`, `onChanged`, and `onCompleted`, each described
above.

**Variants:** `style` (`outline` or `shaded`), `secure`, the error look, and `disabled`.

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads one text field as large as the row, with no node for a cell: the name, the
digits (the platform's secure reading while `secure` is true), and the error text as its hint, which also ends with the
filled count of a secure field in an iOS or iPadOS app. It offers tap, paste, and set text, which follow the paste rule
above; empty set text clears the code, and a disabled field offers none of the three. A new or changed error is announced
once, and one shown at first build or cleared is not. The reference line reads as its own text after the field. In the
light theme the reference line measures 3.98:1 on the page: that is the
Figma look.

**Related:** `StratumTextInput` takes one value of any length.

**Catalog path:** Form / Text input / Pin input

## Drop zone

**When to use and not:** Show a wide area that tells the user where to drop files, with the upload list shown
elsewhere, such as a table of attachments. A page that takes a drop anywhere wraps itself in `FileDropScope` (in
`layout.md`) and marks one zone `primary`; an area of your own design takes `FileDropTarget` instead. The zone picks no
file and reads no file: the app opens its own picker from `onPressed` and handles the files in `onFilesDropped`.

- **`StratumDropZone`** — `StratumDropZone(helperText: 'PNG or JPG, up to 5 MB', onPressed: openPicker, onFilesDropped:
  addFiles)`. It fills the width of its parent unless `customWidth` sets one, and hugs its content in height; `customHeight` sets the least height and
  centers the content in a taller zone. `label` and `dragLabel` are null by default and then show the built-in English or Thai lines; pass your own to
  replace them. `showIcon: false` draws no icon, the arrow or the dragged file icon.
- **Drop** — `onFilesDropped` gets the files of a drop on the zone as `List<XFile>`; a `primary` zone inside a
  `FileDropScope` gets a drop anywhere on the page too. Read the files inside `onFilesDropped` and return the future
  of the reads (an `async` callback that awaits them): the operating system may release a dropped file, such as an
  image dragged from Photos or a file from an Android or iPad provider, once that future completes, so a read started
  later fails. With `onFilesDropped` null the zone takes no drop: a drag shows no dragged look. A drop that carries
  files makes a screen reader announce how many were added once the future completes; a drop of no file announces
  nothing. The package barrel exports `XFile`, so an app adds no `cross_file` or `desktop_drop` dependency to name it.
  Every app needs the sha-pinned `cross_cache` override in `setup.md` Install.
- **Press** — with `onPressed` the zone is one button: a tap, or Enter or Space with focus, calls it once, and Tab
  reaches it. A zone that sets `onFilesDropped` must set `onPressed` too, so dragging is never the only way in: a debug
  build fails an assertion naming both props, enabled or disabled. With both null the zone is a look-only area: no tap
  target, no Tab stop, no hover or press look, and no drop.
- **Style and size** — `style: StratumDropZoneStyle.outline` (default) draws a dashed border on the page background;
  `.shaded` draws a solid hairline border on a shaded surface. `size: WidgetSize.large` (default) stacks the icon above
  the text; `.small` puts it before the text, and any other size draws the nearest of the two.
- **States** — `state` forces `FullWidgetState.dragged`, `.hovered`, `.pressed`, or `.focused` for a try-it page or a
  screenshot. A zone dragged by the user shows its blue border, swaps `label` for `dragLabel` and the arrow icon
  for a file icon, hides the helper line and `errorText`, and keeps its size.
- **Error** — `errorText` set draws the negative look, a warning mark, and the text under the helper line; a screen
  reader announces the text once when it appears.
- **Disabled** — `disabled: true` dims the zone, takes it out of Tab order, takes no drop, shows no dragged look, and
  shows the forbidden cursor.
- **Test host** — the native drop bridge does not load on the host Dart VM, so a widget test that builds a zone throws
  until the app calls `useInertFileDropBridge()` from `package:flutter_stratum_ui/testing.dart` once, such as in
  `flutter_test_config.dart`; it lasts for the whole test process.

**Short example:** `StratumDropZone(label: 'Drop your files here', helperText: 'PDF, up to 10 MB', errorText:
uploadError, onPressed: openPicker, onFilesDropped: (files) async => upload(await files.first.readAsBytes()))`

**Key props:** `label`, `dragLabel`, `showIcon`, `helperText`, `errorText`, `primary`, `style`, `size`, `customWidth`,
`customHeight`, `state`, `disabled`, `onPressed`, and `onFilesDropped`, each described above.

**Variants:** `style` (`outline` or `shaded`), `size` (large or small), the error, dragged, hovered, pressed, and
focused looks, and `disabled`.

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads one node: the zone as a button named by the label, with the helper text as its
hint; a disabled zone reads as disabled and keeps its label readable. The error text is its own live region. The
dragged look differs from the idle look by its border, its label, and its icon as well as its color. Hover and press fades
and the drag fade jump under reduced motion. The zone grows with the text scale, so a larger text size wraps the label
instead of cutting it. In the light theme the helper text measures 3.94:1 to 3.98:1 on the zone's fill: that is
the Figma look, and the zone has no prop for the helper color.

**Related:** `FileDropScope` and `FileDropTarget` in `layout.md` route a page drop; `StratumFileAttachment` in
`control.md` draws one attached file; `StratumFieldFrame` draws a field's label and message.

**Catalog path:** Form / File uploader / Drop zone

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumDateInputAndCalendar` (Date input and calendar): planned
- `StratumFileUploader` (File uploader): planned
- `StratumRichTextEditor` (Rich text editor): planned
- `StratumTimeInput` (Time input): planned
