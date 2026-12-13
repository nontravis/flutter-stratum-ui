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
  `helperText`. Pass `size` (a `WidgetSize`) when the field has steps: a small step rounds the box by the small radius and sets the label in the 12 point semi-bold type, and a larger step sets it in the 14 point one. The frame adds no Tab stop and no tap target: focus and input belong to the box you build.
- **Status message** — `errorText`, `warningText`, and `successText` each show with a glyph (`⚠` or `✓`) beside the
  text and in the status color, never by color alone, and a null or empty text sets none. The message replaces the
  helper text. When more than one is set, the frame shows only the most severe: error, then warning, then success.
- **`StratumFieldFrameState`** — what `builder` receives: `isFocused`, `isHovered`, `isDisabled`, the shown `status`
  (a `StratumFieldStatus`, or null), and the box's look as `fill`, `borderColor`, `borderWidth`, `borderRadius`, and
  `animationStyle`. `boxStyle` bundles that look as a `WidgetStyle`; add your own size, padding, and content to it. It compares by value.
- **Focus ring** — the frame draws it inside the box on any focus, by click, tap, or Tab. Disabled follows the
  `StratumDisabled` above the frame, which also keeps the box out of Tab order and refuses its taps.
- **Look** — in both styles, hover and focus take the hover and active border, and a status takes its status border. A
  status fills the box with the subtle status color in `outline`, and keeps the shaded fill in `shaded`. Disabled draws
  the label at 0.4 and the helper text at 0.7, in place of the fade of a `StratumDisabled` above that dims its subtree: put
  `dims: false` on it, or `dimsWhenDisabled` false on a component, to show them.
- **Screen reader** — the frame is one node: the `label` is its name, the status message (else the helper text) is its
  hint, and the semantics of your box join it, so keep the box's `Semantics` out of `container: true`. A status message is
  announced once when it appears or changes, never for one already set when the field mounts. A change of look runs on the theme's `fast` level and jumps under reduced motion.

**Variants:** `StratumFieldStyle.outline` (the default) and `StratumFieldStyle.shaded`, passed as `style`; every Stratum
field set takes the same enum.

**Slots:** `builder`.

## Combobox

**When to use and not:** Let the user type to filter a long list, such as countries or cities, and pick one option, or
keep a value the list lacks. A short list the user only picks from takes the planned Dropdown, picked values that stay
visible as removable tags take a tag dropdown, and a field with no predefined options takes Text input.

- **`StratumCombobox<T>`** — a field you build the list of: `StratumCombobox<City>(label: 'City', placeholder:
  'Search cities', optionsBuilder: (query) => cities.where((c) => c.name.contains(query)), displayStringForOption: (c)
  => c.name, value: city, onSelected: (next) => setState(() => city = next))`. It wraps itself in `StratumFieldFrame`, so
  `label`, `helperText`, `errorText`, `warningText`, `successText`, and `style` work as that frame states.
- **Options** — `optionsBuilder` gets the typed text and returns the matching options now or as a `Future`; it also
  gets the empty text, so return nothing for it to keep the list closed until the user types, or every option to show
  them on focus and on the arrow. The list shows one plain text row per option, from `displayStringForOption` (the
  option's `toString()` by default), and one "no results" row, read in the app's language, when nothing matches typed
  text. While a `Future` is pending the field shows a spinner. `optionsBuilder` runs once per change of the text, so a caret move asks nothing again. A slower answer to an older text never replaces the answer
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
- **Icon and placeholder** — `icon` draws a decorative glyph at the start of the box. `placeholder` shows while the text
  is empty, as the expected input such as "Search cities", never the label.
- **Size** — `size` picks the Figma step (small 32 px, medium 40 px, large 48 px tall), and the theme's default applies
  when null. `customWidth` (logical px, finite and above 0) sets the width of the whole field, 280 by default, and the
  list is as wide as the field; `customHeight` sets the height of the box and picks the step that fits it.
- **`StratumComboboxMetrics`** — `StratumComboboxMetrics.of(size)` holds the sizes the field draws: `width`, `height`,
  `buttonWidth`, `iconSize`, `spinnerSize`, `clearSide`, `clearGlyphSize`,
  `optionHeight`, `checkSize`, `dividerThickness`, `horizontalPadding`, `gap`, `popupOffset`, and `popupMaxHeight`.
- **Disabled** — `disabled: true` dims the field, takes it out of Tab order, and refuses its pointer input, the arrow
  and clear buttons included; the mouse shows the forbidden cursor over the box.
- **Needs an `Overlay`** — the list and a text selection menu open on one, which a `MaterialApp`, a `WidgetsApp`, or a
  `Navigator` provides; a test host adds one with `Overlay.wrap`.

**Short example:** `StratumCombobox<String>(label: 'City', placeholder: 'Search cities', optionsBuilder: (query) =>
query.isEmpty ? const [] : cities.where((c) => c.contains(query)), value: city, errorText: cityError, onSelected: (next)
=> setState(() => city = next), onCleared: () => setState(() => city = null))`

**Key props:** `optionsBuilder`, `displayStringForOption`, `value`, `onSelected`, `onChanged`, `onCleared`, `icon`,
`size`, `placeholder`, `label`, `helperText`, `errorText`, `warningText`, `successText`, `style`, `disabled`,
`customWidth`, and `customHeight`, each described above.

**Variants:** `style` (`outline` or `shaded`), `size`, the status message (error, warning, or success), the clear
button, the leading `icon`, the loading spinner, and `disabled`.

**Slots:** `icon`.

**Responsive props:** —

**Accessibility:** A screen reader reads a text field with its `label` as the name, its text as the value, whether the
list is open, and the status message or helper text as the hint; no `combobox` role is set, since the SDK in use has
none. Tab reaches the field and shows the focus ring; the arrow button is no Tab stop. Down Arrow or Alt+Down opens the
list, Up Arrow opens it on the last row, Up and Down Arrow move the highlighted row while focus stays in the field,
Enter picks it and keeps focus in the field, and Esc or Alt+Up closes the list and keeps the typed text. It hears the number of matching options when the list changes, "no results" when none match, and that options are
loading. The picked row shows a check mark and reads as selected, and the highlighted row draws a ring beside its fill.
The arrow button keeps its own node, named "Show <label> options", and says whether the list is open; the clear button
keeps its own node named "Clear". The small clear button's hit box is at least 24 x 24 px around its drawn size. The list
fades in and out on the theme's `fast` level and shows and hides at once under reduced motion. Rows are plain text in theme colors until
the Menu look lands.

**Related:** `StratumFieldFrame` draws the label, ring, and message; `StratumSpinnerIndeterminate` in `feedback.md` draws
the spinner.

**Catalog path:** Form / Combobox

## Inline editable text

**When to use and not:** Rename or edit one visible value where it is read, such as a board name or a record title,
with no form or dialog. One field among others in a form takes Text input, a value that needs several
lines takes Text area, and an edit that needs explicit save and cancel buttons has no Stratum component yet.

- **`StratumInlineEditableText`** — a single line that reads as plain text until the user activates it:
  `StratumInlineEditableText(text: name, semanticLabel: 'Board name', onSubmitted: (next) => setState(() => name =
  next))`. `text` is the text shown, as with a slider; `onSubmitted` hears the text the user commits, and a parent that
  refuses it keeps showing its own `text`. A null `onSubmitted` makes the text read only: a tap starts no edit, Tab
  skips it, and an edit under way ends with the shown text kept. `semanticLabel` is required and names what the text edits, since the field draws no label of its own.
  `placeholder` shows in a lighter look while `text` is empty, as a noun phrase such as "Team name".
- **Editing** — a tap, or Enter on the focused text, starts editing in one line; the shown text wraps. Enter or moving
  focus away commits, but a focus loss from the app or window going inactive neither commits nor cancels: the edit
  stays open and focus returns on resume. While an input method is composing text, Enter and Esc go to it and neither
  commits nor cancels. Esc cancels and restores the text from before the edit, and stops at the field, so a dialog or
  sheet that holds it stays open. A commit that leaves the text empty or unchanged reports nothing and keeps the text
  from before. Until editing starts the field builds no text controller or editor.
- **Status message** — `errorText`, `warningText`, and `successText` show in the status row under the text with a glyph
  (`⚠` or `✓`) beside it, never by color alone; the most severe of the set texts is the one shown.
- **Look** — the text has no box at rest. The ring shows on hover and on any focus, and a disabled value or one with a
  status message draws it only while focused. `style` (`outline` or `shaded`) picks how the fill and border show.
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

**Key props:** `text`, `onSubmitted`, `placeholder`, `semanticLabel`, `errorText`, `warningText`, `successText`,
`style`, `disabled`, `customWidth`, and `customHeight`, each described above.

**Variants:** `style` (`outline` or `shaded`), the status message (error, warning, or success), an empty text with a
placeholder, and `disabled`.

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads a text field with `semanticLabel` as the name, the text as the value, and the
hint "Press to edit" (or its Thai form), followed by the status message when one shows; a status message is announced
once when it appears. Tab reaches the text and Enter starts editing; while editing, Enter and moving focus away commit
and Esc cancels. The text is 28 px tall at rest, which meets 24 x 24 px but not the 44 px iOS and 48 px Android
minimum; Tab with Enter starts the same edit. Ring, fill, and status color changes jump under reduced motion.
The placeholder keeps the theme's secondary text color, 3.98:1 on the light page.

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
  size Figma draws, under 24 px, and take no Tab stop; the typed field and the keys reach the same action. The mouse
  wheel never changes the value.
- **Size** — `size` picks the Figma step (small 32 px, medium 40 px, large 48 px tall), and the theme's default applies
  when null. `customWidth` (logical px, finite and above 0) sets the width of the whole field, 280 by default;
  `customHeight` sets the height of the box and picks the step that fits it, while the chips keep their drawn size.
- **`isLoading`** — shows a spinner beside the chips; the field stays typeable and steppable.
- **`StratumNumberInputMetrics`** — `StratumNumberInputMetrics.of(size)` holds the sizes the field draws: `width`,
  `height`, `chipWidth`, `chipHeight`, `glyphSize`, `dividerThickness`, `spinnerSize`, and `horizontalPadding`.
- **Disabled** — `disabled: true` dims the field, takes it out of Tab order, and refuses its pointer input, the chips
  included; the mouse shows the forbidden cursor over the box.
- **Needs an `Overlay`** — a text selection menu and handles open on one, which a `MaterialApp`, a `WidgetsApp`, or a
  `Navigator` provides; a test host adds one with `Overlay.wrap`.

**Short example:** `StratumNumberInput(label: 'Seats', value: seats, min: 1, max: 100, helperText: 'Up to 100',
errorText: seatsError, onChanged: (next) => setState(() => seats = next))`

**Key props:** `value`, `onChanged`, `min`, `max`, `step`, `isLoading`, `size`, `label`, `helperText`, `errorText`,
`warningText`, `successText`, `style`, `disabled`, `customWidth`, and `customHeight`, each described above.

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

**Related:** `StratumFieldFrame` draws the label, ring, and message; `StratumSpinnerIndeterminate` in `feedback.md`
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
- **Disabled** — `disabled: true` dims the stepper, takes it out of Tab order, and refuses its pointer input, the
  buttons included; the mouse shows the forbidden cursor over the box.

**Short example:** `StratumStepper(unit: 'guests', value: guests, min: 1, max: 10, errorText: guestsError, onChanged:
(next) => setState(() => guests = next))`; in a cart row, add `onRemovePressed: () => removeLine(line)`.

**Key props:** `value`, `onChanged`, `min`, `max`, `step`, `unit`, `label`, `onRemovePressed`, `size`, `errorText`,
`warningText`, `successText`, `style`, `disabled`, `customWidth`, and `customHeight`, each described above.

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
- **Disabled** — `disabled: true` dims the field, takes it out of Tab order, and refuses its pointer input, the corner
  included; the mouse shows the forbidden cursor over the box.
- **Needs an `Overlay`** — a text selection menu and handles open on one, which a `MaterialApp`, a `WidgetsApp`, or a
  `Navigator` provides; a test host adds one with `Overlay.wrap`.

**Short example:** `StratumTextArea(label: 'Message', placeholder: 'Your message', helperText: 'Share what you have
tried', errorText: messageError, onChanged: (text) => draft = text)`

**Key props:** `controller`, `focusNode`, `onChanged`, `placeholder`, `label`, `helperText`, `errorText`, `warningText`,
`successText`, `semanticLabel`, `minLines`, `maxLines`, `readOnly`, `style`, `isResizable`, `disabled`, `customWidth`, and `customHeight`, each described above.

**Variants:** `style` (`outline` or `shaded`), the status message (error, warning, or success), `isResizable`, and
`disabled`.

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads a multiline text field with its `label` as the name, its text as the value,
and the status message or helper text as the hint; a status message is announced once when it appears. Tab reaches the
field and shows the focus ring, and Tab again leaves it, so the field never traps focus. The box has no keyboard
resize: the text stays reachable by scrolling, and `isResizable: false` removes the corner drag. The corner glyph is
hidden from a screen reader. Ring, fill, and status color changes jump under reduced motion, and the resize drag never
animates. The placeholder keeps the theme's secondary text color, 3.98:1 on the light page, so the label carries the
name; under high contrast it draws in the primary text color and reaches 4.5:1.

**Related:** `StratumFieldFrame` draws the label, ring, and message; `StratumScrollbar` in `control.md` scrolls the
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
  takes them. A value longer than the box scrolls on its one line and runs under the box's padding to the border, or
  to the edge of the part beside it; the caret at the end keeps its gap.
- **Size** — `size` picks the Figma step (small 32 px, medium 40 px, large 48 px high), and the theme's default
  applies when null; the box never draws shorter than its step. `customHeight` sets the box height and picks the
  largest step that fits it for the text and the parts inside, so 36 px takes the 32 px step. The field fills the
  width of its parent; `customWidth` (logical px, finite and above 0) sets it instead, and a narrower parent wins.
  Give it a bounded width: inside a `RowLayout`, wrap it in `Expanded` or set `customWidth`.
- **`StratumTextInputMetrics`** — `StratumTextInputMetrics.of(size)` holds the sizes the field draws: `height`,
  `textStyle`, `horizontalPadding`, `clearSide`, `clearGlyphSize`, `spinnerSize`, `spinnerEndPadding`, `iconSize`,
  `requiredMarkStyle`, `requiredMarkEndPadding`, `shortcutEndPadding`, and the item values `leftIconPadding`,
  `rightIconPadding`, `prefixTextStyle`, `suffixTextStyle`, `affixPadding`, `dividerWidth`, `buttonPadding`,
  `buttonSize`, `buttonHeight`, and `buttonContentPadding`.
- **Items** — `leftItem` takes a `StratumTextInputLeftItem` (`.icon(icon:, semanticLabel:, onPressed:)` or
  `.prefix('https://')`) and `rightItem` a `StratumTextInputRightItem` (`.icon(...)`, `.suffix('kg')`, or
  `.button(label: 'Copy', onPressed: copy)`); null draws none. Each side takes only its own kinds, so a suffix on the
  left does not compile, and each item draws at the field's size step. An icon with no `onPressed` is decorative and
  unread; with `onPressed` it is a ghost icon button that needs `semanticLabel` (an assert fails without one) and shows
  it as its tooltip. A prefix
  or suffix draws its text on the Figma surface with the divider facing the value. The left item sits at the start and
  the right item at the end, so both swap under right-to-left text. Items keep their width and the value narrows
  first; at larger text the button grows with its label. Read the item with a Dart `switch` on its case classes
  (`StratumTextInputLeftIcon`, `StratumTextInputLeftPrefix`, `StratumTextInputRightIcon`, `StratumTextInputRightSuffix`,
  `StratumTextInputRightButton`).
- **Required** — `isRequired: true` reads the field as required and draws a ✱ at the end of the box while the value is
  empty; a tap on the mark focuses the field, and a screen reader hears no extra node for it.
- **Disabled** — `disabled: true` takes the field out of Tab order and refuses its pointer input; the box takes the
  disabled fill, the value, placeholder, and mark take the tertiary text color at a quarter, and the frame fades the
  label and the helper text by the Figma opacities instead of fading the whole field. The mouse shows the forbidden
  cursor over the box.
- **Clear button** — `isClearable: true` shows a clear button while an enabled field holds a value, whether the user
  typed it or your code set it on the `controller`. One press empties the value, keeps focus in the field, then calls
  `onChanged('')` and `onCleared`. It takes no Tab stop (a keyboard user selects all and deletes) and reads "Clear" plus
  the `label`; `clearButtonLabel` replaces "Clear". The button shows that name as its tooltip.
  A read-only field shows no clear button.
- **Loading** — `loading: true` draws a spinner at the end of the box in place of the clear button and the required
  mark, whether or not the field holds a value; the field stays editable. The spinner adds no node: the field reads its
  `label`, then "Loading" (`loadingLabel` replaces it), and announces nothing when loading starts or ends. A disabled
  loading field draws the spinner at half opacity.
- **Shortcut** — `shortcut: [StratumKey.command(), StratumKey.character('K')]` draws the keys as a subtle key-cap
  group at the end of the box, while the field is empty and has no focus. It only shows the keys and binds none: bind
  the key in your app's `Shortcuts` and `Actions` and call `focusNode.requestFocus()` from the action. A screen reader
  reads the key names as the field's hint, shown or not. A disabled field draws the keys at half opacity.
- **Needs an `Overlay`** — a text selection menu and handles open on one, which a `MaterialApp`, a `WidgetsApp`, or a
  `Navigator` provides; a test host adds one with `Overlay.wrap`.

**Short example:** `StratumTextInput(label: 'Email address', keyboardType: TextInputType.emailAddress, autofillHints:
const [AutofillHints.email], errorText: emailError, onChanged: (text) => email = text)`

**Key props:** `controller`, `focusNode`, `onChanged`, `onSubmitted`, `label`, `helperText`, `errorText`,
`warningText`, `successText`, `style`, `size`, `disabled`, `customWidth`, `customHeight`, `isClearable`,
`clearButtonLabel`, `loading`, `loadingLabel`, `onCleared`, `leftItem`, `rightItem`, and `shortcut`, each
described above.

**Variants:** `style` (`outline` or `shaded`), `size`, the status message (error, warning, or success), `disabled`, and
the left item (icon or prefix) and right item (icon, suffix, or button).

**Slots:** —

**Responsive props:** —

**Accessibility:** A screen reader reads a text field with its `label` as the name, its value, and the status message
or helper text as the hint; a status message is announced once when it appears. Tab reaches the field and shows the
focus ring, Enter submits, and Tab again leaves it. Tab follows the order the eye reads: an acting left icon, the
field, then an acting right icon or the button; a decorative icon, a prefix, and a suffix take no Tab stop. An acting
icon reads as a button named by its `semanticLabel`, and the button item by its label. A loading field reads its label, then "Loading", and the spinner
stays out of the tree. Ring, fill, and status color changes jump under reduced motion.

**Related:** `StratumFieldFrame` draws the label, ring, and message; `StratumTextArea` takes several lines.

**Catalog path:** Form / Text input

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumDateInputAndCalendar` (Date input and calendar): planned
- `StratumDropdown` (Dropdown): planned
- `StratumFileUploader` (File uploader): planned
- `StratumRichTextEditor` (Rich text editor): planned
- `StratumTimeInput` (Time input): planned
