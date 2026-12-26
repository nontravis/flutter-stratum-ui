# Overlay

## Shared types

Every overlay component takes these three types; each is public.

- `StratumOverlayController`: a `ChangeNotifier` with `open()`, `close()`, and `isOpen`. Pass one to an overlay
  component to open or close it from code, and dispose it yourself.
- `StratumTouchTrigger`: `longPress` or `tap`, the touch gesture that opens an overlay. A tooltip defaults to
  `longPress`, a popover to `tap`. A long-press that opens a tooltip wins over the control's own tap, so the control's
  press never runs on that lift; a tap still presses it. A control's own long press wins only when it fires at Flutter's default long-press timeout or sooner: when any control a tooltip
  sits in or around has a long press or a long-press drag, Stratum or not (a `GestureDetector`, a `ListTile`, a
  reorderable item), a long-press runs it and opens no tooltip, which still opens on hover and keyboard focus, and a
  screen reader still reads its text; a long press that waits longer (for example `LongPressDraggable(delay: Duration(seconds: 1))`) loses to the tooltip.
  So an icon-only button inside such a control never shows its hint to a touch user: give it a visible label, or move
  its action into the control's menu.
- `StratumOverlaySide`: `top`, `bottom`, `start`, or `end`, the side of its trigger an overlay opens on. `start` and
  `end` mirror in a right-to-left app. An overlay takes the opposite side when its own side lacks room.

## StratumBasePopover

**When to use and not:** Build a new popover-family surface that needs the floating shell and its pointing tail around
your own content; never use it to show content to users on its own, since it places nothing and adds no padding.

**Short example:**

```dart
StratumBasePopover(
  tailSide: StratumOverlaySide.bottom,
  child: Padding(padding: const EdgeInsets.all(16), child: Text('Your content')),
);
```

**Key props:** `child` (required), `tailSide`, `tailOffset`, `customWidth`, `themeMode`.

- **`tailSide`** — the side of the shell the tail points out of; `null` (the default) draws the shell with no tail.
  `StratumOverlaySide.start` and `end` mirror in a right-to-left app.
- **`tailOffset`** — where the tail sits along its edge, from 0 to 1 (0.5 by default). It counts from the edge's
  visual left on the top and bottom, and from its top on the start and end side; the tail stays clear of the
  rounded corners.
- **`customWidth`** — fixes the shell's width, the tail not counted: a start or end tail adds its 8 px outside it;
  without it the shell hugs its child.
- The shell draws the popover background, a hairline border, the 3xl corner radius, and the level 3 shadow
  as one shape with the tail. The tail takes 8 px outside the child's box on its side.
- It adds no padding, role, label, or focus stop: the child brings its own, and reads and focuses unchanged.

**Catalog path:** Overlay / Base popover

## StratumPopover

**When to use and not:** Show details or a quick task, such as a short form or a few options, in a panel the user
reads and returns from; never use it for a hint that closes on its own (a tooltip) or a long task that must block the
page (a modal). It only draws: it places and opens nothing. A button closes the popover it sits in, then runs its
callback, and does no more.

**Short example:**

```dart
StratumPopover(
  title: 'Filters',
  description: 'Narrow the list to what you need.',
  primaryLabel: 'Apply',
  secondaryLabel: 'Reset',
  onPrimaryPressed: apply,
  onSecondaryPressed: reset,
);
```

**Key props:** `title`, `description`, `image`, `link`, `content`, `primaryLabel`, `secondaryLabel`, `tertiaryLabel`,
`negativeLabel`, `tailSide`, `tailOffset`, `type`, `primaryClosesPopover`, `secondaryClosesPopover`,
`tertiaryClosesPopover`, `negativeClosesPopover`, `reverse`, `customWidth`, `themeMode`, `onPrimaryPressed`,
`onSecondaryPressed`, `onTertiaryPressed`, `onNegativePressed`.

- **`title`, `description`, and the four labels** — a null or empty value draws nothing for that part.
- **`image`** — any widget, which owns its size and semantics: a `StratumImage` you build with its own semantic label
  fills the width as before, and another widget, such as a `StratumAvatarGroup`, keeps its own size at the start. For a
  picture or clip that opens in the media viewer, pass a `StratumMediaPreview`.
- **`link`** — a `StratumLinkText` you build; it keeps its own tap and accessibility.
- **`content`** — a slot of your own widget under the text. The full look gives it the whole width with no inset, so
  it brings its own side padding; the compact look draws it at 0 on every side. It finds no `PrimaryScrollController`,
  which the popover's own scroll takes, so give a list in it a controller when you need its offset.
- **`negativeLabel`, `onNegativePressed`** — a fourth button for an action that deletes or discards, drawn in the
  destructive style; it can show beside the primary button and, like the others, stays disabled with no callback.
  An opening popover puts focus on its first other control, or on this button when it is the only one; Tab still
  reaches it in the drawn order. On web and desktop, a popover whose buttons scroll after the content opens with
  focus on that scroll instead. A popover always opens at its top: when its first control is out of view there, focus
  starts on the popover itself on Android and iOS, and on its scroll on web and desktop. When a rebuild removes or
  disables the focused button of an open popover, focus moves to its scroll on web and desktop while that can move, else
  to the popover itself, and never to another control, so a second Enter presses nothing.
- **`primaryClosesPopover`, `secondaryClosesPopover`, `tertiaryClosesPopover`, `negativeClosesPopover`** — each
  defaults to `true`: a pressed button closes the popover, then runs its callback. Set one to `false` to run the
  callback and keep the popover open.
- **`reverse`** — the buttons draw negative, tertiary, secondary, primary (the Figma order, so primary sits last) by
  default; `true` draws primary, secondary, tertiary, negative. Tab and reading order follow the drawn order, so pass
  `reverse: true` to keep primary first. A `StratumPopoverContainer` passes it on.
- **`tailSide`, `tailOffset`** — the side the pointing tail leaves and where it sits along that edge, as on
  `StratumBasePopover`; a container passes both, so set them only when you place a popover yourself.
- **`type`** — `StratumPopoverType.full` (default) draws every part; `compact` draws the `content` slot alone.
- **`customWidth`** — the bubble's width, or the Figma 340 px without it; the tail is not counted, so a start or end
  tail adds its 8 px outside that width.
- It sits on `StratumBasePopover` and adds the Figma padding: the full look puts 16 px at the sides of the image, text,
  and buttons and 16 px above each, and 16 px below the last part; the compact look adds none. Each button keeps its own hit size.

**Catalog path:** Overlay / Popover

## StratumPopoverScope

**When to use and not:** Close a popover from the `content` slot you build; never use it for the popover's own buttons,
which close it before their callback already.

**Short example:**

```dart
StratumButton(
  label: 'Done',
  onPressed: () => StratumPopoverScope.of(context).close(),
);
```

- `StratumPopoverScope.of(context)` finds the popover above `context` and asserts when none holds it;
  `StratumPopoverScope.maybeOf(context)` returns null instead.
- `close()` closes that popover, and focus returns to its trigger when it sat inside the popover. Closing through the
  popover's `StratumOverlayController` works too, and the controller opens it again.

## StratumSimpleTooltip

**When to use and not:** Draw the bubble of a one-phrase hint inside a container you build yourself; never place it on a
page on its own, since it places and opens nothing. Wrap a control in `StratumSimpleTooltipContainer` to show a hint.

**Key props:** `text` (required; null or empty draws nothing), `shortcut`, `tailSide` (null draws no tail),
`tailOffset` (0.5), `themeMode`.

- `shortcut` is a `StratumKeyboardShortcut` a `StratumShortcutScope` above the bubble declares (see the keyboard
  shortcuts section of `setup.md`); its resolved keys draw after the text while the hint visibility shows them. The
  bubble runs nothing on a tap.

**Catalog path:** Overlay / Simple tooltip

## StratumSimpleTooltipContainer

**When to use and not:** Give a control a hint that fits in one phrase; never use it for a hint with a title, an image,
or an action (a rich tooltip) or a panel to work in (a popover).

**Short example:**

```dart
StratumSimpleTooltipContainer(
  triggerLabel: 'Rename',
  text: 'Rename this note',
  child: StratumButton(label: 'Rename', onPressed: rename),
);
```

**Key props:** `child` and `triggerLabel` (the control's screen-reader name) and `text` are required; `shortcut`,
`side` (`StratumOverlaySide.top`), `touchTrigger` (`StratumTouchTrigger.longPress`), `controller`, `themeMode`.

- A null or empty `text` shows nothing and adds no semantics.
- `shortcut` (a `StratumKeyboardShortcut` a scope above declares) draws in the bubble and ends the trigger's
  description with its key names while the hint visibility shows hints, unless a control inside the container draws the
  same shortcut itself. A control inside keeps its own key names after the container's `triggerLabel`, so each key name
  reads once.
- An icon-only button such as `StratumIconButton` already shows its name as this tooltip: set its own `tooltip` to
  change the text. A container around it takes over its hint while it encloses it.

**Catalog path:** Overlay / Simple tooltip container

## StratumRichTooltip

**When to use and not:** Draw the bubble of a hint with a title, a body, a media preview, or actions; hand it to
`StratumRichTooltipContainer`, never place it on a page on its own.

**Key props:** `title`, `description`, `image`, `shortcut`, `primaryActionLabel`, `secondaryActionLabel`,
`tailSide`, `tailOffset` (0.5), `customWidth`, `themeMode`, `onPrimaryPressed`, `onSecondaryPressed`. A null or empty
text draws nothing for that part. A container draws the tail, so leave `tailSide` and `tailOffset` unset there.
`customWidth`, or the Figma 180 px without it, is the bubble's width; a start or end tail adds its 6 px outside it.
`shortcut` is a `StratumKeyboardShortcut` a scope above declares; its keys draw in the bubble while the hint visibility
shows them, and a tap on the bubble runs nothing.
`image` takes a `StratumMediaPreview` (display.md) with no `fileName` and no `onRemove`; a debug build asserts on
either, and a release build draws neither.

**Catalog path:** Overlay / Rich tooltip

## StratumRichTooltipContainer

**When to use and not:** Point a hint with a title, a body, or actions at a control; never use it for a one-phrase hint
(a simple tooltip) or a panel to work in (a popover).

**Short example:**

```dart
StratumRichTooltipContainer(
  triggerLabel: 'Share',
  tooltip: StratumRichTooltip(
    title: 'Share a view',
    description: 'Send a read-only link.',
    primaryActionLabel: 'Copy link',
    onPrimaryPressed: copyLink,
  ),
  child: StratumButton(label: 'Share', onPressed: share),
);
```

**Key props:** `child`, `triggerLabel` (the control's screen-reader name), and `tooltip` are required; `side`
(`StratumOverlaySide.top`), `touchTrigger` (`StratumTouchTrigger.longPress`), `controller`, `themeMode`.

- A tooltip with an action stays open while the pointer or focus is on the control or the bubble. An action closes the
  bubble, then runs its handler.
- A tooltip whose `image` opens (`opensViewer` true) follows the same rules as one with an action: Tab reaches the
  preview, a touch opens the tooltip with no timeout, and a press on the preview keeps it open.
- While a route covers such a tooltip, such as the media viewer, nothing closes it, a tooltip or menu opened inside
  that route included, so it is still open when the viewer closes. An `onPressed` that leaves the page closes the
  tooltip by its `controller` first.
- A tooltip that sets `tailSide` or `tailOffset` asserts in a debug build.
- The tooltip's `shortcut` ends the trigger's description with its key names while the hint visibility shows hints,
  unless a control inside the container draws the same shortcut itself; a tooltip holding only a shortcut opens
  nothing while the hint visibility hides it.

**Catalog path:** Overlay / Rich tooltip container

## StratumText

**When to use and not:** Draw a label as plain text under the Stratum name; never use it for text of several styles in
one run, which takes `Text.rich`.

**Short example:**

```dart
StratumText(
  'Quarterly report',
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
);
```

**Key props:** `data` (required, the first argument), `maxLines`, `overflow`, `softWrap`, `textAlign`,
`semanticsLabel`, `tooltipOnOverflow`, `style`.

- It draws, sizes, reads, and answers intrinsic widths exactly as Flutter `Text` with the same arguments; a null
  `style` inherits the surrounding `DefaultTextStyle`.
- `tooltipOnOverflow: true` opens a simple tooltip with the whole text on a pointer rest or a touch long-press, only
  while the text is cut short by `maxLines`; a text that fits opens nothing. It needs an app-level overlay, as every
  tooltip does.
- A cut label also opens at once when the Stratum tap surface around it takes keyboard focus: any Stratum control, or
  your own `ContainerLayout(interaction: Interaction(onTap: …))`. A mouse or touch press that focuses the surface opens
  nothing. With several cut labels in one surface, only the first in reading order opens on its focus.

## StratumPopoverContainer

**When to use and not:** Open a `StratumPopover` from a control, with the tail drawn at the control; never use it for a
hint that closes on its own (a tooltip).

**Short example:**

```dart
StratumPopoverContainer(
  triggerLabel: 'Filters',
  popover: StratumPopover(
    title: 'Filters',
    primaryLabel: 'Apply',
    onPrimaryPressed: apply,
  ),
  child: StratumButton(label: 'Filters', onPressed: () {}),
);
```

**Key props:** `child`, `triggerLabel` (the control's screen-reader name; a popover with no title reads as a region
named by it), and `popover` are required; `side` (`StratumOverlaySide.bottom`), `touchTrigger`
(`StratumTouchTrigger.tap`), `controller`, `disabled`, `themeMode`.

- A tap, a click, Enter, or Space opens it; Escape or an outside tap closes it. `disabled` set beside the control's own
  flag opens nothing. A press on a control inside `child` that takes the tap itself, such as a plain `GestureDetector`
  or a second Stratum tap surface, runs that control and leaves the popover as it was.
- While a route covers the popover, such as the media viewer, no press there closes it, and it is still open when the
  route closes.
- A popover that sets `tailSide` or `tailOffset` asserts in a debug build.
- **Open it from code:** give the container a `StratumOverlayController` you own and dispose, then call
  `controller.open()` (or `close()`); `controller.isOpen` reads the state. The popover stays tied to its trigger, which
  reads the expanded state; focus returns to the trigger on close only when it sat inside the popover. One controller serves one container. No `showPopover` and no
  `showTooltip` exist: a tooltip opens only from its trigger's hover, focus, or long-press. To open a menu at a point
  from code, use `StratumPopupMenu.atPoint` with `StratumPointMenuController.openAt(Offset)` (control.md).

```dart
final controller = StratumOverlayController(); // dispose it in State.dispose

StratumPopoverContainer(
  triggerLabel: 'Filters',
  controller: controller,
  popover: StratumPopover(title: 'Filters'),
  child: StratumButton(label: 'Filters', onPressed: () {}),
);

controller.open();
```

**Catalog path:** Overlay / Popover container

## StratumSelectTooltip

**When to use and not:** Show the actions for a text selection (Cut, Copy, Paste, Select all, plus your own) in place
of Flutter's toolbar; a Stratum text field already opens it, so pass a builder below only for a field or selection
area you build yourself. Touch opens the row, which pages behind `More` when it does not fit; a pointer or the
keyboard opens the list.
- `selectTooltipForEditableText` and `selectTooltipForSelectableRegion` build the toolbar from a text selection; pass
  one from `contextMenuBuilder`. They list only the actions that work (Cut, Copy, Paste, Select all), pass them
  through the app-wide `StratumSelectTooltipDefaults.actionsBuilder` (registered under `StratumSelectTooltip` in
  `componentPartDefaults`), then through their own `actionsBuilder`, and close the toolbar after an action. They
  place the row above the selection's start, and the list below the text line at the pointer (at the caret's line
  from the menu key), above that line when there is no room below, so the list never covers the text. Each Stratum
  text field opens it by itself and takes `selectionActionsBuilder` and `contextMenuBuilder` (see form.md).
- On the web, `StratumApplication` turns the browser's context menu off for the app's life, so a secondary click
  reaches these builders. An app that does not use `StratumApplication` calls `BrowserContextMenu.disableContextMenu()`
  itself on the web, once, before its first frame.

**Catalog path:** Overlay / Select tooltip

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumBaseTutorialPopOver` (BaseTutorialPopOver): planned
- `StratumTutorial` (Tutorial): planned
- `StratumTutorialContainer` (TutorialContainer): planned
