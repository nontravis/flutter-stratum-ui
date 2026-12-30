# Layout

Sections: Box layouts; `ContainerLayout`; `FlexLayout`; `ColumnLayout`; `StackLayout`; `IndexedStackLayout`;
`WrapLayout`; Scroll views; `ListViewLayout`; `PageViewLayout`; `ReorderableListViewLayout`; `NestedScrollViewLayout`;
Spacing; `Space`; `SpaceDirectional`; Focus ring; `StratumFocusBorder`; `StratumInkWell`;
Ids and screen-reader actions on a tap surface; Show and hide; `Show`; Swap; `Swap`; Modal layout; `showAutoModal`; `showSheetModal`; `showFloatModal`; `showCenterModal`; `ModalLayout`;
List body; Style and size; Corners; Close and handle; Insets; Custom style; Split layout; `SplitLayout`; Resize; Divider look;
Keep widths; Page layout; `PageLayout`; Rebuild scope; Keyboard; Loading; Drawers; Side panes; Controller;
File drop; `FileDropTarget`; `FileDropScope`; Media ground; `MediaGround`; `MediaPlate`; `MediaGroundEnd`; `MediaGroundLook`;
Hover and focus observers; `HoverBuilder`; `FocusBuilder`; Both

## Box layouts

Each entry: usage, key parameters, keyboard behavior.

- **`ContainerLayout`** — a styled box around one `child`, or around the content `builder: (context, state)` builds
  from its tap surface's `InteractionState`.
  Key parameters: `style`, `child` or `builder` (never both: a debug assertion names the fix), `fit` (a `BoxFit` that
  scales the content into the padded area through a `FittedBox`; asserts `fit == null || scroll == null`, because a
  scrolling box has no extent to fit into).
  `state.hovered` is true while a pointer is over the surface, with or without `onTap`, or while the app sets
  `WidgetState.hovered` through `statesController` (a preview); `state.pressed` while it is held; both stay false
  while `state.disabled`, which is the interaction's own `disabled` or a disabled component around it.
  `state.focused` is true exactly while the focus ring shows: any focus under `FocusType.focused`; under the default
  focus type, the shared rule: shown after a key, hidden after a pointer press, the platform default before any input,
  and an always-traditional or always-touch strategy wins. With no `interaction`, or one with no callback and no
  shortcut, every value is false and no tap surface is added. `builder` runs only when a value changes. Pair every
  state color with text, an icon, or a shape.
  Keyboard: none of its own; a tap surface comes from `interaction`.

  ```dart
  ContainerLayout(
    interaction: Interaction(onTap: openProduct),
    builder: (context, state) => Text(
      product.title,
      style: TextStyle(
        decoration: state.hovered ? TextDecoration.underline : null,
      ),
    ),
  )
  ```
- **`FlexLayout`** — the base of `ColumnLayout` and `RowLayout`: a `Flex` whose `direction` may change between
  builds without remounting children, with `mainAxisAlignment`, `crossAxisAlignment`, `gap` (maps to `Flex.spacing`),
  and `crossAxisIntrinsic` (sizes the cross axis to the largest child, unless `style` sets that cross size; a
  `direction` change keeps the children's `State` with it set too, and only toggling it remounts them).
  Keyboard: `focusGroup` turns its children into one roving Tab stop: arrows by screen direction, Home, End.
  `FocusGroup` takes `role` (the group node's `SemanticsRole`), `loop` (arrows wrap at the ends), `label` (the name a
  screen reader reads for the group node, on the same node as `role`, so it needs `role`), and `entryIndex` (the item,
  counted in reading order from 0, that Tab enters on; it wins over the item that last held focus, and null or an index
  past the last item keeps today's rule: the last item that held focus, else the first).
- **`ColumnLayout`**, **`RowLayout`** — `FlexLayout` with `direction` fixed to vertical or horizontal; same
  parameters, defaults, and order as before `FlexLayout` existed, so no caller changes. With `scroll:`, any box
  layout pads both ends of its scroll axis by the media padding there, outside `style.padding`, as a `ListView` does,
  and its children read none of it.
  Keyboard: same `focusGroup` roving group as `FlexLayout`.
- **`StackLayout`** — a `Stack` for overlapping and `Positioned` children, with `alignment`, `fit`, and
  `clipBehavior` acting on the stack (`style.alignment`/`style.clipBehavior` act on the box instead).
  Keyboard: none; every child keeps its own focus.
- **`IndexedStackLayout`** — shows one child at `index` (null shows none) and mutes hidden children's tickers through
  `TickerMode`, so paused animations resume on return. Key parameters: `index`, `alignment`, `sizing`, `clipBehavior`.
  Keyboard: when `index` changes while focus sits in the outgoing child, focus moves after the frame to the first
  Tab-order node of the incoming child, else to the stack's own (non-Tab-stop) node.
- **`WrapLayout`** — a `Wrap` that lays children in runs across `direction`, with `gap`, `runGap`, and `focusGroup`.
  `maxRuns` (at least 1) and `maxChildren` (at least 0) cut it, the limit that hides more winning, and
  `overflowBuilder(context, hiddenCount)` builds a "+N" child during layout with the exact hidden count, after the last
  shown child in the last allowed run; more children hide until it fits. `extraHiddenCount` (at least 0, default 0)
  adds items the app did not pass as children to that count, so above 0 the "+N" child shows even when every child
  fits; alone it does not cut the wrap, which still needs a limit or `overflowBuilder`. Hidden children stay mounted
  with their `State` and take no paint, hits, focus, or semantics, their tickers stopped; their text stays out of a `SelectionArea`'s
  select-all and copy, and a route push flies no `SharedElement` inside them. With `overflowBuilder` set, switching both limits
  to null keeps the children's `State`; without it the switch remounts them. A limit or `overflowBuilder` with `scroll`
  fails an assertion.
  Keep a child's size the same shown or hidden: one that does not fit shown but fits hidden stays hidden, counted in
  "+N", until the children change in number, order, key, or type, or the limits, `gap`, `runGap`, `extraHiddenCount`,
  or the constraints change; a rebuild that builds the same children anew keeps it hidden (debug builds report it once).
  While measuring, the wrap calls `overflowBuilder` once per hidden count it tries, then shows the widget built for the
  last; that widget must not carry a `GlobalKey` or a `FocusNode` the app owns (debug builds report it), while a key or
  node a `State` inside the "+N" child creates for itself is safe.
  Inside an app's own scrollable along `direction` (a horizontal wrap in a horizontal `SingleChildScrollView`), the
  main axis is unbounded, so runs never break and `maxRuns` never cuts; use `maxChildren` there.
  Expand or collapse by changing the limits: the size moves over the theme's default level (`fast` in the
  package default) on the `standard` curve, clipped, and changes at once under reduced motion.
  Keyboard: `focusGroup` roving group, same as `FlexLayout`; Tab and the group's arrows skip hidden children,
  and End lands on the last item in reading order, the "+N" child in a horizontal, downward wrap. When a collapse hides
  the focused child, or a collapse or rebuild replaces the focused "+N" child with a new one, focus moves after the
  frame to the "+N" child, else to the last shown child, else to the wrap's own node, which is not a Tab stop; when an
  expand that shows hidden children drops the focused "+N" child, focus moves to the first child it shows, else to the
  wrap's own node.

## Scroll views

All six share one keyboard model through the internal `ScrollViewBox`: with `focusable` null, on web, macOS, Windows,
and Linux a view is one Tab stop only while it can scroll, and its arrows (50 px), Page Up/Page Down (0.8 viewport),
Home, and End scroll it, guarded so a text field inside keeps its own keys. `focusable: true` keeps the stop on content
that fits, and `false` removes it. The stop comes and goes with the content and the window, and the content keeps its
State and offset. A list that stops overflowing keeps focus it already holds until the next move. A change of
`focusable` keeps the State, the offset, and focus too; a view that stops taking focus keeps the focus it holds until
the next move. Any of them, focusable or not, brings a focused node it keeps alive off screen, such as a text field
scrolled far away, back into view before a focus move from it: Tab,
Shift+Tab, an arrow, or the app's own `nextFocus()`, `previousFocus()`, or `focusInDirection()`. The one limit: the
app's own call on a node whose nearest traversal group is a `FocusTraversalGroup` the app adds with a policy of its own
is the app's to reveal; a key from that node is still brought back first. Tab among the items of any of them follows
reading order on every platform: an app's `FocusTraversalOrder` on the items does not reorder them, even under its own
`OrderedTraversalPolicy` around the view; only a `FocusTraversalGroup` inside an item keeps its own order.
A screen reader reads `semanticsLabel` on every platform, whether or not the view takes focus. Pass it to a focusable
view: its Tab stop has no other accessible name (WCAG 4.1.2). Null leaves the view unnamed, and an empty text asserts in
debug builds on every scroll layout.

On web and desktop, a key a view cannot use goes on to the view around it, else to the platform default: Page Up, Page
Down, Home, and End while its content fits, and Page Up or Page Down once it rests at that end. Home and End stay with a
view that can scroll, and the arrows on a view that fits keep the platform default, which moves focus on desktop. A held
page key stays with the view that took the press and stops at its end; only a new press goes on. On Android and iOS
these rules hold only between views that are all set `focusable: true`. On every platform, inside an open menu, drawer,
sheet, modal, popover, tooltip, media viewer, or update dialog, Page Up, Page Down, Home, End, and the arrows never
scroll the page behind it.
`ScrollFocus` is the scrolling area's focus host: `componentPartDefaults: (theme) => {ScrollFocus:
ScrollFocusStyle(focus: StratumFocusBorderStyle(...))}` restyles every scrolling area's ring, and each scroll
view's `scrollFocusStyle` one area's; the window check counts a second ring's width.
Every scroll view but `NestedScrollViewLayout`, and `Scroll`, take `scrollFocusStyle: ScrollFocusStyle(focus: ...)`
beside `style`, which draws the box.

- **Sideways scrollbar** — on web and desktop, a sideways layout scroll view or scrolling box shows the scrollbar at
  its bottom edge while its content overflows, as a vertical one does. A mouse reaches the rest by the bar. A plain
  Flutter scroll view shows none inside a layout view whose bar is on or `false`: use a layout view, or wrap it in
  `StratumScrollbar`. Inside a `PageViewLayout` with no `showScrollbar`, a plain sideways view draws one. With no setting, a
  page view and the outer view of a `NestedScrollViewLayout` show none. Pass `showScrollbar: false` (on a box,
  `Scroll(showScrollbar: false)`) to turn the bar off; do so on a view your app already wraps in `StratumScrollbar`,
  else it draws two. The bar lies over the content: on a low row of controls, add bottom padding of the bar's
  thickness (`StratumScrollbarMetrics.of(look).barThickness`: 8, 15, or 16 px), or turn it off. An app's own
  `scrollBehavior` decides for itself. Android and iOS show none.
- **`ListViewLayout`**, **`GridViewLayout`**, **`CustomScrollViewLayout`** — lazy list, grid, and sliver view inside
  a `WidgetStyle` box; `style.padding` becomes the scroll padding, so it scrolls with the content. The media padding
  on both ends of the scroll axis (the home indicator, a page body's room under `bottom`) adds to it, as a `ListView`
  with no padding of its own pads by it, and the items read none of it; `CustomScrollViewLayout(slivers:)` pads
  nothing, so wrap its slivers in a `SliverSafeArea`, and takes `semanticChildCount` for the items they hold. No style
  value turns it off: for a scroll view that sits away from the screen edges (inside a body, a card, a popup, or an
  overlay), wrap it in
  `MediaQuery.removePadding(context: context, removeTop: true, removeBottom: true, child: ...)`, or `removeLeft` and
  `removeRight` for a horizontal one; a box layout with `scroll:` opts out the same way.
  Keyboard: the shared line-mode scrolling, each key over the theme's `fast` level on its
  `standard` curve, or a jump when `MediaQuery` or the platform asks for reduced motion.
  `ListViewLayout.builder` takes `itemExtent`, `prototypeItem`, or `itemExtentBuilder` (the extent of each index, which
  the caller must know exactly), so a jump to a far item builds none of the items before it; none of the three works with
  `gap`.
- **`PageViewLayout`** (children or `.builder`) — one page per viewport, with `scrollDirection`, `controller`,
  `pageSnapping`, `onPageChanged`; `style.padding` insets the viewport rather than scrolling. Null `implicitScrolling`
  builds no neighbor page ahead; `implicitScrolling: ImplicitScrolling()` turns it on with a cache extent of one
  viewport, or pass `ImplicitScrolling(scrollCacheExtent: ...)`; the extent must be above zero. It replaces Flutter's
  `allowImplicitScrolling` and `scrollCacheExtent`, which the layout no longer takes.
  Keyboard: an arrow along the axis, Page Up/Page Down, Home, and End move one whole page; a change slides over the
  theme's `slow` level (300 ms in the package default) on its `standard` curve, or jumps when `MediaQuery` or the
  platform asks for reduced motion or the level has no duration; focus moves to the new page's first Tab-order node.
  Buttons: the layout draws no previous or next buttons, and on desktop a mouse without a trackpad cannot swipe, so
  the app adds previous and next buttons around the view (WCAG 2.5.1) until a component in the package provides
  them. Like the keys, the buttons jump when `context.reducesMotion` is true or the theme's `slow` level has no
  duration, else `previousPage` or `nextPage` over that level's duration and curve.

  ```dart
  void turn(BuildContext context, {required bool forward}) {
    final slow = StratumTheme.of(context).animation.slow;
    final reduced =
        context.reducesMotion ||
        slow.duration == null ||
        slow.duration == Duration.zero;
    if (reduced) {
      final page = (pages.page ?? 0).round() + (forward ? 1 : -1);
      pages.jumpToPage(page.clamp(0, slides.length - 1));
    } else if (forward) {
      pages.nextPage(duration: slow.duration!, curve: slow.curve ?? Curves.easeInOutSine);
    } else {
      pages.previousPage(
        duration: slow.duration!,
        curve: slow.curve ?? Curves.easeInOutSine,
      );
    }
  }

  ColumnLayout(
    children: [
      Expanded(child: PageViewLayout(controller: pages, children: slides)),
      RowLayout(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ContainerLayout(
            semantics: const SemanticsProperties(button: true, label: 'Previous slide'),
            interaction: Interaction(
              onTap: () => turn(context, forward: false),
            ),
            child: const Icon(PhosphorIconsRegular.caretLeft),
          ),
          ContainerLayout(
            semantics: const SemanticsProperties(button: true, label: 'Next slide'),
            interaction: Interaction(
              onTap: () => turn(context, forward: true),
            ),
            child: const Icon(PhosphorIconsRegular.caretRight),
          ),
        ],
      ),
    ],
  )
  ```
- **`ReorderableListViewLayout`** (`.builder` only) — pads by `style.padding` plus the media padding along its axis,
  as `ListViewLayout` does; a reorderable list on stratum's own private
  `SliverReorderableList` subtype, with a caller-placed drag handle or `longPressDrag`, `onReorderItem`, and `dragStyle`
  for the lifted item; it keys each item by its own key, with no global key, so the item keeps its `State` and focus
  across a move. An item finds the list through `SliverReorderableList.maybeOf(context)`, not `ReorderableList.maybeOf`,
  and a test through `find.byWidgetPredicate((widget) => widget is SliverReorderableList)`, not `find.byType`.
  A dragged item stays hidden in its slot, with its screen-reader node, while a still image of it follows the pointer: a
  spinner or caret in it stops until the drop, and a text field in it needs no app `Material`. A long press in a focused
  text field stays the field's; a handle still drags. With `longPressDrag` (the default), a long press anywhere in an item's
  slot lifts it, its empty space included, while the item's own children keep their taps. The lift follows a scaled
  ancestor, not a rotated one. A mouse shows the grabbing cursor from the lift to the drop,
  whatever started the drag. A `dragStyle` padding grows the lifted card around the item, which keeps its full size.
  A drag held near a viewport edge scrolls the list toward that edge; `autoScrollerVelocityScalar` scales its speed. A
  dragged item longer than the list scrolls it only once one of its edges shows, toward the side still sticking out; in
  an app `DragBoundary` it stays inside, or only the pointer does on an axis it outgrows.
  The neighbors a drag passes and a dropped item move on the theme's `normal` level and `standard` curve, at once under
  reduced motion; the lifted look keeps its timing.
  Keyboard: Alt+arrow along the axis moves the focused item one slot, Alt+Home/Alt+End move it to either end; a move
  past either end is still handled, so it never reaches the browser (Chrome's Alt+Left/Alt+Right Back/Forward).
  A screen reader hears each move by key, screen-reader action, or drop, and each reorder key past an end, in English or
  Thai; a held key speaks once, where the item ends, when it is let go. `moveAnnouncement`, `atStartAnnouncement`, and
  `atEndAnnouncement` replace the texts; an empty one, or an empty `moveAnnouncement` result, asserts in debug
  builds. A screen-reader move treats its item as focused while focus stays put, moving no focus.
  A tappable row: a root tap surface that holds the whole item, `ContainerLayout(interaction: Interaction(onTap: ...))`
  or a `StratumInkWell`, with only `Padding`, `KeyedSubtree`, or a `Dismissible` at rest between the item and it, adds
  no node of its own: a screen reader reads the row's label, button role, enabled or dimmed state, tap, and move actions
  at one stop, and a disabled row reads as a dimmed button with no tap that keeps its moves. A control inside the row,
  such as a delete button beside the label, keeps its own node and never takes the row's tap. A row splits whenever a
  configuration between the item and the root surface, or on the surface itself, cannot merge into the item's node, such
  as overlapping actions or conflicting flags, for example an app's own `Focus` with semantics around the row; the
  surface's own `onSecondaryTap` action, and an `identifier` or custom actions in its `semantics:`, join the row's stop;
  a `Semantics(identifier: ...)` wrapped around the row splits it, since an identifier makes a node of its own. A row in a `Dismissible` that snaps back after a partial swipe stays split until it
  rebuilds, a Flutter limit. A child added or removed between the item and the root reads otherwise for one frame. A
  disabled component on the Stratum base that holds the whole item joins the same way, with or without a tap surface
  below.
  An item that holds focus, on its own node or one inside it, stays alive with its State and focus when a scroll, the
  user's or the app's, takes it out of view, and the list scrolls nothing for it; Tab, Shift+Tab, or an arrow key from
  it brings it back into view first, then moves focus; an app's own `nextFocus()`, `previousFocus()`, or
  `focusInDirection()` on it brings it back the same way, and when the app holds the scroll so it cannot come back,
  focus goes to the first item that shows (the last, going backward), and with none showing it leaves the list that way;
  a focus that moves elsewhere lets it go. The newest input wins: a drag, or an EndUser or app scroll (even in the app's
  `moveItem` turn), ends the list's scroll toward a moved, dropped, or growing item; the list never scrolls against it.
  Without dragging: place a `StratumReorderHandle` (Control) in each item, the path that needs no drag (WCAG 2.5.7).
  A drag on it past the touch slop lifts the item, so pass `longPressDrag: false` when the handle is the drag path, and
  a tap on it opens a menu of the item's moves, named as the list's screen-reader actions; a pick moves the item as
  that action does and reports it through `onReorderItem`. It needs no index. A long-press-only list with no handle
  keeps the gap, and the app adds a path of its own, such as context-menu entries that call its `onReorderItem`
  handler with the indexes the keys pass.

  ```dart
  ReorderableListViewLayout.builder(
    itemCount: tasks.length,
    longPressDrag: false,
    onReorderItem: moveTask,
    itemBuilder: (context, index) => RowLayout(
      key: ValueKey(tasks[index].id),
      children: [
        Expanded(child: Text(tasks[index].title)),
        const StratumReorderHandle(),
      ],
    ),
  )
  ```

  Insert and remove: pass a `ReorderableItemsController` as `itemsController` (not the scroll `controller`) and call
  `insertItem(index)` or `removeItem(index)` in the turn of the data change, outside a build and `onReorderItem`,
  `onReorderStart`, and `onReorderEnd`; from those, call after the frame. Such a call before every built item moves the
  items on screen one row.
  An added item grows and fades in over the theme's `normal` level; a removed one shrinks and fades out in its current
  look unless `removeItem`'s `builder` gives another; `itemTransitionBuilder(context, animation, child)` replaces size
  and fade both ways and wraps every item, one at rest at value 1, as `AnimatedList` does: return one widget shape for
  every value, or the item's State ends. Without `builder`, a removed item's leaving copy ends at once if its key
  returns; a `builder` keeps it fading in its own look. The leaving item keeps its State and rebuilds: an item reading
  data through `context` (`watch` or `select` by id or index, a provider family) needs a `builder` capturing that data.
  Under reduced motion, or with `itemExtent`, `itemExtentBuilder`, or `prototypeItem`, the size jumps and the fade
  plays.
  A leaving item has no screen-reader node from its first frame; test it on the live semantics tree:
  `find.bySemanticsLabel` reads a stale debug cache for excluded subtrees.
  Focus on a removed item, or on one dropped from the data with no call (a remove, a replace, or, with no
  `findChildIndexCallback`, a reorder), moves to the next item, else the previous, else the nearest item with a
  focusable node, else a focusable list itself, even one that is no Tab stop, and the list shows it, unless the app
  moves focus in the same turn or after the frame. A focused item removed and inserted back with its key in the same turn keeps focus instead and
  shows on screen. A lift ends the item's grow-in; a lift or reorder of a leaving item's neighbor ends the leaving item.
  During a drag, an `insertItem`, `removeItem`, `moveItem`, key or screen-reader move, item-count change, or same-count
  data change that moves or replaces the dragged item ends it first, and a pointer cancel or a second pointer's takeover
  ends it, each with `onReorderEnd` at its start index and no `onReorderItem`; key and screen-reader moves then report
  their own. A reorder key, screen-reader move, or drag during a drop's settle completes the drop first, `onReorderItem`
  included. Every drag ends with exactly one `onReorderEnd`; a drop's `onReorderEnd` reports its gap's insert index.

  ```dart
  final itemsController = ReorderableItemsController();

  void addTask(int index, Task task) {
    setState(() => tasks.insert(index, task));
    itemsController.insertItem(index);
  }

  void deleteTask(int index) {
    setState(() => tasks.removeAt(index));
    itemsController.removeItem(index);
  }
  ```

  Move: call `moveItem(from, to)` in the turn of the data move, where `to` is the item's final index, as `onReorderItem`
  reports it. The old slot closes while the item grows and fades into its new one over the theme's `normal` level (at
  once under reduced motion or a fixed extent, where the item only fades in); the item keeps its State and focus, and a
  focused item keeps its State and shows on screen at every distance, unless the app moves focus in the same turn: that
  focus stays, and the item keeps its State only when its new slot is built. At the next frame's start, the list scrolls
  toward a moved item: `position.pixels` read right after `moveItem`, or inside `onReorderItem` of a key or
  screen-reader move, has not moved yet. `onReorderItem` does not fire. Prefer it to `removeItem` plus `insertItem`,
  which keeps an unfocused item's State only when its new slot is built; a focused item removed and inserted back in the
  same turn keeps its State too. The buttons above can call it.
  An app reordering its data without `moveItem`, as a live sync does, passes `findChildIndexCallback`, which reads the
  app's O(1) key-to-index map, kept in sync: a focused moved item then keeps its State and focus at every distance and
  shows on screen, and an item the app keeps alive follows the reorder. A focused item already out of view follows its
  new place off screen with its State and focus; the list scrolls nothing for it until the next focus move or reorder
  key brings it back.

  ```dart
  void moveTask(int from, int to) {
    if (to < 0 || to >= tasks.length) return;
    setState(() => tasks.insert(to, tasks.removeAt(from)));
    itemsController.moveItem(from, to);
  }
  ```
- **`NestedScrollViewLayout`** — a collapsing header (`headerSliverBuilder`) above a `body` scroll view; it is never
  a Tab stop itself, only the body's scroll view is, while the header or the body can scroll, and a desktop scrollbar
  needs `showScrollbar: false` when the body is a `TabBarView`. Where a desktop scrollbar shows, it is the Stratum scrollbar, on-scroll by default (the SDK
  one with no Stratum theme above).
  Keyboard: the body's scroll keys act on one joined range, header extent then list extent — a key that would collapse
  past the header's end spills the remainder into the list, and Home/End expand or fully collapse the header. On
  web and desktop, Page Up and Page Down go on to a view around the layout only once that whole range rests at its end.

## Spacing

- **`Space`** — static getters/constructors for fixed spacers and insets (`Space.box16`, `Space.empty`, and the
  rest), returning `SizedBox`, `Gap`, or `EdgeInsets` in the 0 to 256 px steps of the Figma `↕ Spacing` collection
  (0, 2, 4, 6, 8, 10, 12, 16, 20, 24, 28, 32, 40, 48, 56, 64, 80, 96, 128, 160, 192, 224, 256); the any-value
  constructors (`Space.box(30)`) take a value outside the steps.
- **`SpaceDirectional`** — the same 0 to 256 px steps as `EdgeInsetsDirectional`, so start and end mirror under
  `TextDirection.rtl`.

## Focus ring

- **`StratumFocusBorder`** — the Figma `FocusBorder` ring around one `child`. `StratumInkWell`, and so every
  `interaction`, every focusable scroll view, and every `SplitLayout` divider already draw it; wrap a widget yourself
  only when it takes focus or hover without them. Parameters: `state` (`FullWidgetState.focused`, `.hovered`, or
  `.normal`, resolved from focus and hover alone: a field in error that holds focus still passes `focused`, and any
  other value shows no ring), `borderRadius` (the child's own radius), `insideEdge` (an outside ring on the child's
  inner edge, for a box whose ring around it would leave the window), and `customStyle`, a
  `StratumFocusBorderStyle`. Every look value comes from that focus style, field by field over four levels, low to
  high: the theme's `focus` group; `componentPartDefaults: (theme) => {StratumFocusBorder:
  StratumFocusBorderStyle(...)}` for every ring; the host type's style (`StratumInkWellStyle`, `ScrollFocusStyle`,
  `SplitLayoutStyle`) and its `focus` field; and one instance. The style's fields: `color`, `width`, `gap`,
  `radius`, `placement` (`StratumFocusBorderPlacement.outside`, the default, for every interaction the user does
  not type into; `.inside` for form fields), `motion` (an `AnimationStyle`), `secondRing` (`(color: c, width:
  null)`, a two-tone ring touching the first on the side away from the child's edge, outward for an outside ring and
  inward for an inside or `insideEdge` one, at the first ring's width unless set), and `glow` (a
  `List<BoxShadow>`). Every field but `placement` takes `WidgetStateProperty.all(v)` or
  `WidgetStateProperty.fromMap({WidgetState.hovered: a, WidgetState.focused: b})`; a `.fromMap` value must be
  `WidgetStateProperty<T?>` (a nullable `T`) or carry a `WidgetState.any` entry, since an inside ring resolves
  `hovered` and an outside ring resolves `focused` even in the normal look, and a non-nullable map with no `any`
  entry throws Flutter's own `ArgumentError` for a state it was never given. A width of 0 or a fully
  transparent color fails a debug assert, and no field draws a dashed ring. The every-ring style lives only in
  `componentPartDefaults`: a `componentDefaults` entry under `StratumFocusBorder` fails a debug assert. Default look: outside, 3 px in
  `border.subtle.blue` after a 2 px gap, only when focused; inside, `border.default.normal` on the inner edge, 3 px
  when hovered and 2 px when focused. It fades over the style's motion, shows at once under reduced motion, second
  ring and glow included, and never changes the child's layout size. Its default colors stay below 3:1 in the light
  and dark themes (WCAG 1.4.11), and both high-contrast themes give the outside ring 3:1 or more; set a focus style
  color, from the theme's `focus` group up to one ring, where an app needs that ratio in light or dark.
  A focused button on a `MediaGround`, an opaque one included, draws a white ring and a black second ring in place of
  the theme's, `componentPartDefaults`' and tap-surface colors, so one of the two stands out on any picture; width,
  gap, and placement still come from those levels, and a focus color on that one button still wins. A tappable card
  there, and what lies past `MediaGroundEnd`, keep their ring.
- **`StratumInkWell`** — the tap surface every `interaction` builds on. Its own hover and press overlay fades over
  the theme's `fast` level and snaps straight to its target color under reduced motion, same as the ring above it.
  `tapTargetSize` (default `TapTargetSize.platform`) grows its layout and hit area to the platform minimum
  when `child` is smaller; pass `TapTargetSize.shrinkWrap` to keep `child`'s own size in a dense UI, or
  `TapTargetSize.hitOnly` to keep `child`'s own size and grow only the hit area and the screen-reader node to the
  platform minimum, evenly on every side. A `hitOnly` surface needs a `HitOnlyRegion` above it, which forwards a tap
  outside the surface's box to it; `StratumApplication` places one at its root, so an app built on it places none, and
  an app with no `StratumApplication` wraps its routes in `HitOnlyRegion` (a debug assert names it otherwise). Place
  a `HitOnlyRegion` around a row of abutting `hitOnly` surfaces to give each its half of the shared strip.
  `Interaction.tapTargetSize` carries the same choice to every `BoxLayout` (`ContainerLayout`, `ColumnLayout`,
  `RowLayout`, `StackLayout`, `WrapLayout`) with a tap surface, so a dense `BoxLayout` opts out the same way.
  `onHover` reports a pointer over the surface while it is enabled: turning disabled under a still pointer, by its own
  `disabled` or a disabled component around it, calls `onHover(false)` once, and turning enabled again under it calls
  `onHover(true)` once. `customStyle: StratumInkWellStyle(focus: StratumFocusBorderStyle(...))` restyles this
  surface's focus ring, over `componentPartDefaults: (theme) => {StratumInkWell: StratumInkWellStyle(focus: ...)}`
  for every tap surface, which sits over the every-ring `StratumFocusBorder` style; `Interaction.customStyle`
  carries it to every `BoxLayout` with a tap surface. `themeMode` (a `ThemeMode`, null follows the app's) forces the
  light or dark mode of the hover and press overlay; `Interaction.themeMode` carries it the same way.
  Keyboard: a focused surface with a tap, double-tap, long-press, or secondary-tap callback handles Enter, numpad
  Enter, Space, Select, and gamepad A itself: the pressed overlay shows from key down, and the primary action runs once
  on key up, never on key down or repeat. The primary action is `onTap`, else the first set of `onDoubleTap`,
  `onLongPress`, `onSecondaryTap`; a screen reader's activate gesture runs the same one. A pointer press and an
  activation key press that overlap are one press: the first to finish runs the action once with one feedback, and
  the other runs nothing. Every finger on the surface, from the first down to the last up, counts as one press.
  A key held with Shift,
  Control, Alt, or Meta passes on, and a surface with no callback lets Enter, Space, and the other activation keys
  pass; the caller's own `shortcuts` still handle their keys. Those `shortcuts` win over the activation, and a focused
  surface wins over an ancestor binding of the same key, such as a page-level Enter submit. A component that offers
  another gesture beside the primary action gives it a key in `shortcuts` or a control of its own. Migrating: an app
  that relied on activation at key down, or on an ancestor Enter or Space binding or `ActivateIntent` reaching a
  focused surface, now sees the action at key up and the surface's own handling.
  Focus from inside: `Focus.of(context)` in a descendant of `child` returns the surface's inner node, not the surface's
  own. Its `requestFocus()` focuses the surface, but its `hasFocus` and `hasPrimaryFocus` do not say whether the
  surface has focus; read that from `onFocusChange` or a `focusNode` you pass.
  Web with semantics on (a screen reader, or an app that turns semantics on): Flutter's web engine turns a quick mouse
  click on a surface that has no `onTap` into the screen reader's tap, so one click runs the first of `onDoubleTap`,
  `onLongPress`, `onSecondaryTap` set, the same action a key runs.
- **Ids and screen-reader actions on a tap surface** — pass them in the surface's own
  `semantics: SemanticsProperties(identifier: ..., customSemanticsActions: ...)`, or a `BoxLayout`'s `semantics:`,
  which reaches it unchanged. The surface puts them on its one node beside its role, label, tap, and `onSecondaryTap`
  action, and a caller action with the secondary action's label replaces it. Never add a `Semantics` of your own for
  them: one with custom actions inside `child` splits the label and tap away from the button role, since a node takes
  custom actions from one source only, and one with an `identifier` around the surface leaves the id on a node of its
  own with no tap.

  ```dart
  // One stop: "Row, Button", with the actions Pin and Show menu.
  StratumInkWell(
    onTap: openRow,
    onSecondaryTap: showRowMenu,
    semantics: SemanticsProperties(
      identifier: 'row.1',
      customSemanticsActions: {const CustomSemanticsAction(label: 'Pin'): pinRow},
    ),
    child: const Text('Row'),
  )
  ```

## Show and hide

- **`Show`** — `Show(visible: v, child: c)` shows `c` while `v` is true and hides it while false, by
  `transition`: `ShowTransition.fade`, `.size`, `.sizeAndFade`, `.slide`, or `.scale`; with no `transition` it takes
  the theme's `animation.presence`, `sizeAndFade` in the package default, and a `transition` you name replaces that
  pick alone. It runs over the theme's default motion level (`fast` in the package default)
  on its `standard` curve; `duration`, `reverseDuration`, and `curve` each replace one of them. A slide moves the
  content by its own size from `slideDirection`: `ShowSlideDirection.end` (the default), `.start`, `.top`, or
  `.bottom`, with start and end mirrored under right-to-left text, and fades as it moves. A scale grows from 0.8 to
  full size about the content's center as it fades in, and shrinks back to 0.8 as it fades out. Hidden content takes
  no space in a row or a column and is unmounted after its hide motion, so it builds fresh when shown again;
  `maintainState: true` keeps it mounted instead, with its state, its tickers stopped, and no size. From the frame it
  turns hidden, leaving or hidden content takes no tap, focus, or screen-reader attention; focus inside it moves to
  the show, which Tab never stops on. Under
  reduced motion nothing moves, resizes, or scales: `fade`, `sizeAndFade`, `slide`, and `scale` keep their fade, and
  `size` shows and hides at once.

## Swap

- **`Swap`** — `Swap(child: c)` swaps `c` for the next child, and resizes its box to the new child's size, when `c`
  changes key or type; a rebuild that keeps both moves nothing, so key a changing count or text by its value to swap
  it. `transition` is `SwapTransition.crossFade`, `.fadeThrough`, `.sharedAxisHorizontal`, `.sharedAxisVertical`,
  `.sharedAxisScaled`, or `.scale`; with none it takes the theme's `animation.swap`, `crossFade` in the package
  default, and a `transition` you name replaces that pick alone. It runs over the theme's default motion level (`fast`
  in the package default) on its `standard` curve; `duration` and `curve` each replace one of them.
  `sharedAxisHorizontal` slides the new child in from the end edge, mirrored under right-to-left text;
  `sharedAxisVertical` slides it up from below; `sharedAxisScaled` scales it in. `reverse: true` runs those three
  backward, and the other transitions ignore it. Nothing paints behind the children. `style` paints the box as a box
  layout does, with its padding fixed while the size moves; its `alignment` anchors the box and both children, top
  start by default, and the box still hugs the child. A new child that arrives mid-swap enters with no jump while every
  leaving child, the one that was entering included, only leaves from where it is. A change of transition, duration,
  curve, text direction, or `reverse` made mid-swap waits for the swap to end. Under reduced motion every transition cross-fades
  in place and the box takes the new size at once, clipping the leaving child to it.

## Modal layout

- **`showAutoModal`, `showSheetModal`, `showFloatModal`, `showCenterModal`** — `final value = await showAutoModal<T>(context,
  builder: (c) => ModalLayout(top: ..., body: ...))` shows the modal layout; one function per look, so a param a look
  ignores is a compile error. Pick `showAutoModal` when the window should decide: a centered modal at tablet width and
  up, else a floating sheet on a screen with both bottom corners, the smaller one included, 32 px or more, else a bottom sheet. Pick
  `showSheetModal` (bottom sheet), `showFloatModal` (floating sheet), or `showCenterModal` (centered modal) to fix the
  look at every window size. All four take `builder` (required), `semanticsLabel`, `showBackground`,
  `inverseBackground`, `dismissOnTapOutside`, and `useRootNavigator`; every one but `showCenterModal` also takes
  `dismissOnDrag`. None takes a `ModalLayoutStyle`: a caller that holds one at run time picks the function at its call
  site. Each completes with the value `Navigator.pop(c, value)` closes it with, or null when the user dismisses it by Esc, a tap
  outside, back, a drag down, the handle, or the close button. The route dims and blurs the page with the theme's
  scrim (`opacity.scrim`, `blur.level1`); `showBackground: false` drops the scrim, while the page still refuses taps
  and a tap on it closes the modal; `inverseBackground: true` paints the scrim in the light `normal` background in
  place of `normal-inverse`. `dismissOnDrag: false` (default true) stops a sheet closing by a drag down or a tap on
  its handle: the drag still moves it between half and full, and it settles back at half instead of hidden; a
  centered modal ignores it. `dismissOnTapOutside: false` (default true) makes a tap on the scrim, on the page behind
  with no background, or beside a narrower sheet do nothing, and drops the scrim's dismiss label. Esc, back, the close
  button, and the app's own `Navigator.pop` still close it with either switch off. With both false, give the sheet its
  own closing action in the body, since an iPhone has no back button and a sheet has no close button.
  `semanticsLabel:` replaces the built-in "Dialog" or "Sheet" screen-reader label; an empty one asserts in debug
  builds, so pass null for the built-in label. Focus moves in, Tab stays inside, and
  focus returns to the opener on close. It enters over the theme's `normal` level and fades with no slide under
  reduced motion. It opens on the root navigator, so it also covers a tab bar
  outside a nested navigator; `useRootNavigator: false` keeps it in the nearest one. After every drag a sheet
  settles on its nearest resting height, hidden, half, or full, over the `fast` level (at once under reduced
  motion); settling hidden closes it with null, unless a `PopScope` keeps it open, which brings it back to full
  height. A sheet rises with the keyboard and takes the screen radius and the status-bar inset once dragged to the
  top; a modal moves clear of the keyboard and keeps the theme's `4xl` space above and below it, inside the system
  insets, so a tall modal scrolls its body. A body list with `scrollBody: false` hands a drag past its top to the
  sheet. Every vertical list in a sheet with no `controller` of its own shares the sheet's scroll controller, on
  desktop too, so give each extra list its own `controller`; two lists sharing it break the desktop scrollbar drag.
  Layout scroll views draw the Stratum scrollbar there, on-scroll by default (the SDK one with no Stratum theme above).
  Any widget works in it, a `ListTile` included.
- **`ModalLayout`** — the slot widget of every sheet and modal: `ModalLayout(top: title, tab: tabs, body: content)`
  shows an optional `top`, an optional `tab`, and the required `body`, in that order; a null slot shows nothing. The
  `body` scrolls inside the surface when the surface has a bounded height; in an unbounded parent, such as a
  scrolling page, it sizes to its content. A sheet adds no space below its content, so pad the body's bottom yourself,
  such as by `theme.space.modalSpace`. A bottom sheet holds the home indicator inside its surface; a floating sheet's
  card sits above it.
- **`ModalPage` and `ModalPages`** — a drill-down inside one `ModalLayout`, with no second sheet:
  `final result = await ModalPages.of(context).push<String>(ModalPage(title: 'Filters', top: ..., tab: ...,
  body: ..., scrollBody: true))` shows the page over the one before in the same surface. `ModalPages.maybeOf` takes no dependency, so
  `initState` may call it, and returns null with no modal layout above, `pop([result])` leaves the shown page, and `canPop` says whether one can leave. A
  page past the first shows a header in its top slot: a ghost Back button, arrow only, reading the built-in "Back"
  label, then the `title` on one line with an ellipsis, at least 64 px high. The push returns the value the page
  leaves with, or null when it leaves by Back, Esc, or the whole modal closing. A page past the first draws its top
  slot in `ModalLayoutCustomStyle.pageTop`, else the theme's top style, never the first page's `top` style. A page below the
  shown one stays mounted, so its scroll offset and field input survive a pop. An inline `ModalLayout` keeps its stack
  across a parent rebuild and drops it with a new key; Esc with focus inside pops a page, and the system back is left
  to the page around it. Under a show function's route, Esc, the header's Back button, and the system back leave the shown page before the
  route, a `PopScope` with `canPop: false` in the layout keeps the page, and a tap outside, the close button, the handle, and a
  drag close the whole route with null, while `Navigator.pop(context, value)` from inside a page closes it with
  `value`. `StratumApplication` provides the header for every app, so push pages under it; a debug build
  asserts when a page past the first shows with no `StratumApplication` above.
- **Corners** — a styled box layout near a modal corner bends its fill, border, shadow, and clip with that corner,
  while it scrolls too; the modal clips the paint of whatever still lies past its curve, and a tap there still reaches
  the part. A bare layout, a rotated or transformed box, a tooltip, popover, or menu a part opens, and the hit test
  keep their own shape. A tap surface's hover and press overlay and every focus ring bend the
  same way, a ring from its focus style radius when one is set. A ring that would cross the modal's edge draws on the
  box's inner edge, and a ring on a box the modal trims follows the trimmed outline, so it always shows whole.
- **Photo at the top of a sheet** — `showIndicatorSpace: false` (default true) starts the content of a bottom or
  floating sheet at its top edge, the status bar included, with the handle over it. Leave `top` null so the photo comes
  first. The handle takes the look of the picture under it. A page pushed over it keeps the space, and a centered modal
  ignores it.
- **List body** — a body that scrolls itself, such as `ListView.builder`, takes `scrollBody: false`: it then gets the
  height left unwrapped, with no second scroll view around it.
- **Style and size** — `style: ModalLayoutStyle.bottomSheet`, `.float`, or `.modal`; null picks a centered modal
  at the tablet window size and up, and below it a floating sheet when the screen's smaller bottom corner radius
  (`context.deviceWindow.radius`) is 32 or more, else a bottom sheet. `size: ModalLayoutSize.medium` (400, the
  default), `.large` (600), `.huge` (800), or `.fillWidth` (the full window for a
  bottom sheet, less 8 on each side for a floating sheet, and less the theme's `4xl` space on each side for a centered
  modal); the fixed sizes clamp to the window less the theme's `lg` space on each side, and a floating sheet
  draws its card at the size less 8 on each side (384, 584, 784); below tablet a bottom
  sheet takes the full width on a window 440 wide or less and 400 above that, centered, and a floating sheet the
  width less 8 on each side, 384 above 440, centered, both ignoring `size`.
- **Corners** — set by the style and the screen's own corners (`context.deviceWindow.radius`): a bottom sheet's top
  corners take the theme's `radius.sheet` token and its bottom corners the screen radius, or 0 when the sheet is
  narrower than the window, in which case its top corners take the sheet radius even with `reachesTop`; a floating sheet's corners
  are the screen radius less 8 and never under 38 (38 where it leaves a gap at the screen's sides); a modal's take `radius.card-large`. `borderRadius` wins over that rule, and
  `customStyle`'s surface radius wins over `borderRadius`. `reachesTop: true` states that a bottom sheet's top edge
  reaches the status bar, so its top corners take the screen radius and its content clears the status bar (the route
  sets it as the sheet is dragged there).
- **Close and handle** — only the centered modal shows a close button, 12 in from its top and end corner
  (`showClose`, default true); a bottom sheet and a floating sheet show a drag handle instead and ignore `showClose`.
  The handle's tap target is the platform's minimum tap size (48 on Android, 44 on iOS) centered on the pill and
  above the slots, so it takes a tap on the top center of the first slot; keep a first-slot control clear of it. In
  a show function's route a sheet closes by a drag down, a tap outside, Esc, or back; inline only the handle
  closes it. The handle's action calls `onClose`, else dismisses the route of the show function, as the modal's close
  button does. In the route the handle is for dragging while a tap outside can close the sheet: a pointer tap on it
  does nothing, and Enter or Space on the focused handle, or the screen reader's dismiss action, closes it; with
  `dismissOnTapOutside: false`, or when no scrim is left to tap (the strip above the sheet and the strips beside it
  are each thinner than a tap target, as with a full-width sheet at the top), a pointer tap on the handle closes
  the sheet. The strip above is measured below the status bar (sheet top minus the status bar inset), and a side
  strip narrower than a tap target counts as no scrim, a floating sheet's 8 px margins included. Inline with no `onClose`, the modal shows no close button and a sheet's handle draws as
  decoration that screen readers and Tab skip, so pass `onClose` to let the EndUser close an inline layout. Tab visits
  `top`, `tab`, and `body`, then the handle on a sheet or the close button on the modal.
  With `dismissOnDrag: false` in a show function the handle takes no tap, and screen readers and Tab skip it, even
  with `onClose`; with `dismissOnTapOutside: false` a tap outside the sheet does nothing. A mouse drags a
  shown sheet as touch does, on the handle and the body alike, and scrolls a scroll view in the body.
  The costs: a mouse press that moves 2 px or more on a control in the sheet becomes a drag, not a click; a vertical
  mouse drag over a `SelectableText` or a multiline `TextField` in the body moves the sheet instead of selecting
  text; wrap the body in a `SelectionArea` to let a mouse select its text, though a slow, purely vertical drag still
  moves the sheet.
  The sheet's handle shows the grab cursor, and the grabbing cursor while pressed, with either `dismissOnDrag`
  setting, and with `dismissOnDrag: false` the cursor also shows over the top slot's band the handle overlaps; an
  inline layout and the centered modal keep the basic cursor. A bottom sheet pulled up past its height keeps its
  surface color under it, so no gap shows, but only for a solid one-color surface (a gradient or image surface fills
  no band); a floating sheet lifts off the edge as before.
- **Insets** — `safeArea` (null: true for a sheet, false for a modal) keeps a sheet's content above the home
  indicator, and below the status bar once `reachesTop`; on a modal it keeps clear of every inset, though in a
  show function's route the route already keeps the modal clear of the top and bottom ones. The slots read none of
  the insets the surface pads by, nor a sheet's status-bar inset below the top, so a scrolling body pads none twice.
- **Custom style** — `customStyle: ModalLayoutCustomStyle(surface:, top:, tab:, body:, handle:, close:)`, one `WidgetStyle` per
  part, each merged over the theme defaults (the default background with `shadow.level4`, a 40 x 4 handle pill in
  the `misc.sheet-handle` color, which a theme yaml restyles, and a 36 px close button with an `md` radius that fills
  with `state.hover-light` while hovered and `state.press-light` while pressed, and blurs nothing), then over the
  app-wide `componentPartDefaults` entry for `ModalLayout`.
- Placed inline in a page it draws its surface and slots with no scrim and no route.

## Card layout

- **`CardLayout`** — `CardLayout(top: Text('Title'), tab: tabs, body: content)` stacks an optional `top`, an optional
  `tab`, and the required `body` in that order on a surface; a null `top` or `tab` draws no row and leaves no gap.
  Every slot fills the card's width, the width follows the parent, and the height follows the content, so a card sits
  in a scrolling list with no height bound and grows with larger text. Under an unbounded width, such as a horizontal
  list, the card is as wide as its widest slot and every slot fills that width; a slot that sizes by its own width,
  such as a `SettingLayoutItem`, has no widest width to give, so set the card's `width` in `customStyle` there. A
  scrolling `body` needs a bounded height: give the card a height in `customStyle` and wrap the scrolling widget in an `Expanded`.
- **Style** — `style: CardLayoutStyle.round` (default) fills with `background.default.normal`, draws a 1 px
  `border.default.normal` outside the box, and rounds the corners to `radius.card-medium` (leave 1 px of room around a
  round card in a clipping parent, or the border is cut); `.rectangle` keeps the fill
  and draws no border and no radius, for a card that runs edge to edge inside another surface.
- **Clip** — the card clips to its shape, so keep a focusable control inset from the card's edge or its outside focus
  ring is cut.
- **Empty card** — the card has no empty mode: pass the empty-state content as `body`.
- **Semantics and focus** — the card is one semantics container with no label of its own, so name it through the
  title bar in `top`. It takes no focus and no tap and runs no animation; Tab moves through the controls inside it in
  `top`, `tab`, `body` order, and each action is its own control.
- **Custom style** — `customStyle: WidgetStyle(...)` merges over the card's own look, so every field it sets wins and the rest
  keep the default: a set `backgroundColor` keeps the border and corners.

**Catalog path:** Layout / CardLayout

## Setting layout item

- **`SettingLayoutItem`** — `SettingLayoutItem(title: 'Notifications', description: 'Get a message on new activity',
  body: control)` draws a settings row: the `title`, an optional `description` under it (null draws none), and the
  `body` slot for the one control it labels. The row has a 20 px side margin, 24 px top and bottom padding, and a 1 px
  bottom divider in `border.default.normal`.
- **Layout** — `layout: SettingLayoutItemLayout.responsive` (default) puts the control beside the label while the
  row's own width, not the window's, leaves room (label 200 to 280 px, control at least 240 px) and under the label
  when it does not; the move happens in one frame. `.horizontal` gives the label one third and the control two thirds,
  20 px apart. `.vertical` stacks the control at the full row width, 8 px under the label. A row under an unbounded
  width, such as a horizontal scroll view, stacks.
- **Control width** — the control stands at most 400 px wide; `fillsWidth: true` lets it fill its column. `.vertical`
  always fills the row.
- **Required** — `isRequired: true` adds a brand asterisk after the title and has a screen reader say the required
  label with the title: `requiredLabel`, else the built-in `requiredMarker` label in English or Thai.
- **Text** — the title wraps at large text sizes and never ends in an ellipsis.
- **Semantics and focus** — a screen reader reads the row as one node: the title, the control's role and value, then
  the `description`. The row takes no focus; Tab goes straight to the control, so leave the control without a label of
  its own: the row's title labels it, and a label of its own makes a screen reader say the title twice. The row runs no animation.
- **Contrast** — the default description color measures under 4.5:1 in some themes; pass
  `customStyle: SettingLayoutItemStyle(description: TextStyle(color: stronger))` where that ratio is needed.
- **Style** — `customStyle: SettingLayoutItemStyle(row: WidgetStyle(...), title: TextStyle(...), description:
  TextStyle(...), requiredMark: TextStyle(...))` merges over the row's own look, field by field, so a set divider
  `border` keeps the insets and a set description style keeps the title's. The row style's `margin` is the side inset
  and its `padding` the top and bottom inset, so the divider ends inside the side inset.

**Catalog path:** Layout / SettingLayoutItem

## Split layout

- **`SplitLayout`** — `SplitLayout(panes: [SplitPane(size: 320, min: 240, max: 480, child: list), SplitPane(flex: 1,
  min: 320, child: detail)])` splits a body into panes along `axis` (default horizontal; under right-to-left text the
  first pane sits on the right). A null pane hides and the others fill the split; `resizable: false` turns every
  divider off. The split needs a bounded width (or height, vertical).
- **Resize** — the EndUser drags a divider, taps it to show two step buttons that move it one step each, double taps it
  to return it to its default size, steps it by the arrow keys along the axis (16 px, 64 with Shift), jumps
  by Home and End to the start pane's min and max, or uses a screen reader's increase and decrease actions; every
  move stays within both panes' `min` and `max`. Each divider is a Tab stop with the focus ring; `customStyle:
  SplitLayoutStyle(focus: StratumFocusBorderStyle(...))` restyles that ring for one split, over
  `componentPartDefaults: (theme) => {SplitLayout: SplitLayoutStyle(focus: ...)}` for every split. Each divider reads
  as a slider valued by the start pane's percent; `dividerLabel:` replaces the built-in "Resize panes" label, and an
  empty one asserts in debug builds.
- **Divider look** — a horizontal split with no `dividerBuilder` paints `StratumSideDivider` (the `divider` handle) on
  each seam, in its resting, hovered, dragging, and focused looks, and a vertical one paints nothing; an empty builder
  paints nothing on either. The divider takes no space (`dividerThickness:`, default 0, sets the layout width each
  divider takes between its panes), so the panes stay flush; `dividerPaintedThickness:` (default null, which takes
  `dividerThickness`, or for the default side divider its own width when that is wider) sets the width of the divider the builder
  paints, centered on the seam with no layout space of its own. Its hit area is the platform's minimum target size (24 px on macOS, Windows, and Linux, 44 on iOS, 48 on
  Android, and 24 on the web), or the divider's width when that is wider, centered on the seam, with a resize cursor on hover, and a
  keyboard focus ring that hugs the divider's width (with a builder of your own and no painted thickness, the
  `dividerThickness` strip; the default side divider's ring is its own width, or `dividerThickness` when wider; the
  whole hit area when that width is 0);
  a tap, a scroll, or a
  drag across the axis that starts there still reaches the pane content under it, and the tap also shows the step
  buttons. A tap on the divider that no pane control takes never reaches a tap handler above the split, such as a
  tap-to-dismiss `GestureDetector`, but a double-tap or long-press handler above the split still takes those
  gestures, so under one a double tap on the divider does not reset it. Paint one with
  `dividerBuilder: (context, state) => ...`, where `state.hovered`, `state.dragging`, and `state.focused` pick the
  look; the widget fills the hit area, so center a thin line in it and read its color from a theme token.
- **Keep widths** — pass `setting: WidgetSettingKey.global()` (every instance) or `setting:
  WidgetSettingKey.id('mail')` (instances sharing that id) to have Stratum remember and restore the split's
  fractions itself under the `StratumWidgetSettings` above (see Widget settings); with no `setting:`, Stratum
  persists nothing. Pass a `SplitLayoutController(fractions: saved)` to restore kept
  fractions yourself instead (one per pane in `panes`, a null pane included; a null entry is a pane with no choice
  yet, which opens at its own `size` or `flex`), listen to it to save `controller.fractions`, and set
  `controller.fractions = [...]` from code. It notifies once per settled move (a drag's end, one key step, a slider
  action, or a code set), never per drag frame and never when a narrow window only squeezes the panes. A saved entry
  that is NaN, infinite, or negative reads as null, so a corrupt value opens the pane at its own size. With no
  controller the split makes and disposes its own; it never disposes one you pass. With both, a stored value wins
  over the controller's, which becomes the default only where the store holds none.

## Page layout

- **`PageLayout`** — `PageLayout(header: ..., left: ..., mainTop: ..., top: ..., tab: ..., body: ..., bottom: ...,
  right: ..., footer: ..., snack: ...)` lays out a page in Figma's slot geometry: `header` on top, `left` full height
  beside a main column of `mainTop` over the center column (`top` over `tab` and `body`) and `right`, so
  `mainTop` spans the center column and `right` while `top` spans the center column only, `footer` at the end, and
  `snack` floating at the bottom center, or centered directly above `bottom` from the start of its show motion to the
  end of its hide motion, moving with it in the same frame (keyboard, height, window) and kept inside the side insets.
  `bottom` floats over the foot of the center column's body room, which runs down to `footer`: it takes no layout
  space, so the body does not shrink for it, and a tap above it reaches the body. On a phone it spans the center column with no gap under it; from a tablet
  up it is centered, at most 480 wide (a narrower `customStyle` width or `maxWidth` stands), with 16 above what sits
  under it: the `footer`, the keyboard, or the page edge, where the home indicator's inset sits under that 16 too. It
  slides up from its own height and fades in when set, and slides down and fades out when set to null (a fade alone
  under reduced motion). Where the sides are drawers, the one column stacks `mainTop` above `top`. A null slot takes
  no space; under right-to-left text `left` sits on the right. Each slot hosts any widget, a `ListTile` included, with
  no `Scaffold`. The page needs bounded constraints.
  `systemStyle: SystemStyle(...)` sets this page's system bar style as an inner scope over the app-wide one.
- **Rebuild scope** — slots take plain widgets, so you pick what rebuilds: put a `BlocBuilder`, `BlocSelector`,
  `Consumer` (Riverpod), or `context.select` (Provider) inside one slot to rebuild only that slot, or around the
  whole `PageLayout` to rebuild every slot.
- **Insets** — every slot that touches a screen edge runs its fill under the status bar, home indicator, or side
  inset while its content pads by it; `body` instead hands its top and bottom insets to its children, so a body
  `ListView` scrolls under the home indicator with its last row clear. `safeArea: PageSafeArea(top: false)` turns a
  side's padding off (`left` and `right` name the start and end sides); the slot on that edge still hands the inset
  to its children, so a `SafeArea` or an `AppBar` inside pads itself. A nested `PageLayout` pads nothing twice.
  While `bottom` shows, the body's bottom padding grows to the room under it (its height, plus the 16 gap and the
  inset from a tablet up), so a body built on a Stratum scroll view (`ListViewLayout`, `GridViewLayout`,
  `ReorderableListViewLayout`, `CustomScrollViewLayout` with `children`, or a box layout with `scroll:`) ends clear
  of `bottom`; a `PageLayout` nested in the body pads its own bottom by that room, whatever its `safeArea`. A body
  that does not scroll (an empty state, a short form in a plain `ColumnLayout`) sits under `bottom`: wrap it in a
  `SafeArea` or pad it by `MediaQuery.paddingOf(context).bottom`. A keyboard or screen-reader focus on a body item
  `bottom` covers scrolls the item clear of it only inside a vertical scroll view in the body.
- **Keyboard** — the page above `footer` ends at the keyboard's top, so `bottom` rides above it and `footer` stays
  docked under it; `resizeToAvoidKeyboard: false` lets the keyboard cover the page.
- **Loading** — `loading: true` fades in a layer that refuses taps and keyboard focus and reads as "Loading"; focus
  returns to where it sat once `loading` turns false. The layer dims and blurs the page from the theme (the
  `normal-inverse` background at `opacity.scrim` under blur level 1, with a `paragraph` 18 regular label in
  `primary-inverse`); `loadingInverse: true` washes in `normal` instead with a `secondary` label, and
  `PageLayoutStyle(loading:)` restyles either wash, and the automatic bar icons read the washed page. The layer shows the theme's `loading` asset when the theme sets one, else a large indeterminate spinner,
  over the wash; `spinnerMetrics:` takes a `StratumSpinnerMetrics`, such as
  `StratumSpinnerMetrics.of(WidgetSize.large).copyWith(side: 56)`, and replaces the default spinner's values (the asset
  box keeps the spinner's own extra-huge side); pass `loadingBuilder:` to draw your own. A null `backgroundBlur` in your `loading:` style keeps the
  theme's blur; set `backgroundBlur: ImageBlurFilter()` (sigma 0) to clear it. `loadingLabel:` is the text under
  the default content and the announcement in place of "Loading"; `showLoadingLabel:` (default `true`) draws it, or
  the built-in "Loading" when `loadingLabel` is null, and `false` draws no text while a screen reader still reads it;
  under a `loadingBuilder:` the label is only announced and `spinnerMetrics:` is ignored, since no spinner is drawn.
- **Covering the app for one task** — `await showFullLoading(context, task: pay())` shows the same loading layer over
  the whole app, page bars and open modals included, and returns the task's value or throws its error. Use it for a
  payment or a save the user waits for; use `PageLayout.loading` while one page loads its own content, and an alert's
  loading while its action runs. Input is refused from the call, the layer shows only for a task still running after
  300 ms and then stays at least 500 ms, and toasts stay above it. `label:`, `showLabel:`, and `inverse:` match the page
  layout's; `useRootNavigator: false` covers the nearest navigator only. The user can not cancel, so give the task its
  own time limit, and catch its error at the call. Of two calls on one navigator, one layer draws: the newest one past
  its 300 ms.
- **Style** — `customStyle: PageLayoutStyle(outer:, header:, mainTop:, top:, tab:, left:, body:, right:, bottom:,
  footer:, snack:, loading:)`, merged over the theme (edge slots `background.default.surface`, page and body
  `background.default.normal`), then over the app-wide `componentPartDefaults` entry for `PageLayout`.
- **Drawers** — where `inlinePanes` (a `Responsive<bool>`, default `Responsive(false, tablet: true)`) resolves false,
  `left` and `right` are drawers that take no space; where it resolves true they sit inline. Open one from a menu
  button with `PageLayout.of(context).openLeft()` (or
  `openRight()`), close it with `close()`, and listen with `onDrawerChanged:` (the side that opened, then null once it
  closed); `openLeft()` on a side shown inline does nothing. The EndUser also opens one by a swipe from its edge of the
  `PageLayout`'s own box (never from the iOS start edge of a page that can go back, and never with `edgeSwipe: false`)
  and closes it by the scrim, Esc, back, or a drag; a drawer as wide as its box has no scrim beside it, so it
  shows a close button in its top corner away from its opening edge. `leftSide: PageSide(type: PageDrawerType.back,
  pageScale: 0.9, maxWidth: 320)` picks the type (`front`, `back`, `slide`, `permanent`, or `page`; default `slide` on iOS, `front`
  elsewhere), the width bounds (80% of the `PageLayout`'s own box, up to 360 by default, never wider than that box), an
  optional page scale, `semanticsLabel:`, and, for its inline pane, `dividerHandle:` and `dividerLabel:`; an empty
  `semanticsLabel` or `dividerLabel` asserts in debug builds. A `page`
  drawer opens as a new page that sits outside the `PageLayout`, so close it with `Navigator.pop`, never
  `PageLayout.of`. A drawer open when `inlinePanes` flips to true closes
  (`onDrawerChanged` hears null after that frame) and the side shows inline.
- **Side panes** — where `inlinePanes` resolves true, `left` and `right` sit beside the center column as `SplitLayout`
  panes the EndUser resizes by drag, by a tap on the divider that shows two step buttons, by arrow keys, Home, and End,
  within the side's `minWidth` and `maxWidth`; a double tap on a divider returns its side pane to the theme's
  `layouts.left-pane-width` or `layouts.right-pane-width` for the window size and clears the controller's chosen width.
  On either divider End widens the side pane to its maximum, Home narrows it to its minimum, and the slider reads its
  share, while the arrows move by screen direction. Each seam paints `StratumSideDivider` with the side's
  `PageSide(dividerHandle:)`, padded by the top and bottom insets where no slot covers that end of the seam, unless
  `leftDividerBuilder:` or `rightDividerBuilder:` replaces it, in the same `(context, state)` shape as
  `SplitLayout.dividerBuilder`; each seam takes no layout width, so the pane sits flush on the center column, whatever
  paints it, and the divider overlays their edge, centered, 5 px wide (`StratumSideDivider.thickness`), with a hit
  area of the platform's minimum target size and a focus ring that hugs the 5 px. `PageSide(dividerHandle:)`
  defaults to `divider` (a full-length
  line). `PageSide(dividerLabel:)` names its slider and takes no
  empty string. A pane opens at
  the controller's chosen width, else at the theme's `layouts.left-pane-width` or `layouts.right-pane-width` for the
  window size (left 280 and right 380 at `bigDesktop`; 260 and 320 below, on the default theme). The center
  column keeps at least `minCenterWidth` (default 320): a divider stops there, and a narrow window narrows the panes
  first. `rightAsOverlay: true` instead opens `right` where the panes sit inline as a front drawer over a scrim, as wide
  as `layouts.overlay-drawer-width` for the window size (450 at `bigDesktop` and 400 below on the default theme; never
  wider than the `PageLayout`'s own box), with a close button in its top end corner, which moves to the top start
  corner only when the drawer fills the box; open it with `openRight()`.
- **Side divider** — `StratumSideDivider(state:, handle:, customStyle:)` paints a side pane's seam from the
  `SplitDividerState` of a `SplitDividerBuilder`. `PageLayout` paints it by default on a page's inline panes, with the
  handle of `PageSide(dividerHandle:)`; use `leftDividerBuilder:` or `rightDividerBuilder:` only to replace it or to
  give it a `customStyle:`, and pick the handle through the side. The five handles are `center` (one pill, always
  shown), `centerHide` (one pill, shown while hovered, dragged, or focused), `topBottom` (a pill at each end,
  square on the seam end it touches), `topBottomHide`, and `divider` (a full-length line, no pill). It fills the split's hit area,
  puts nothing in the semantics tree, and takes no pointer, key, or focus: the split owns those. A state change fades
  on the theme's `fast` level and jumps under reduced motion; `customStyle:` merges over each painted pill or line.
  An app that builds its own `SplitLayout` with this divider passes `dividerPaintedThickness:
  StratumSideDivider.thickness` (5, the width Figma draws) to overlay it on a flush seam, as a page does, or
  `dividerThickness: StratumSideDivider.thickness` to give the seam that layout width, since a split's seam takes no
  width by default.
  Catalog path: Layout / SideDivider.
- **Controller** — `PageLayout.of(context)` returns the page's `PageLayoutController`, which opens and closes its
  drawers; pass your own `PageLayoutController(leftWidth:, rightWidth:)` to restore kept side pane widths, listen to
  it to save `leftWidth` and `rightWidth`, and set them from code. It notifies once per settled resize (a drag's end,
  a key step, or a code set), never per drag frame and never when a narrow window only squeezes a pane. A saved
  width that is NaN, infinite, or negative reads as null, so a corrupt value falls back to the theme's pane width
  token for the window size. The page disposes
  only the one it makes.
- **Keep widths** — pass `setting: WidgetSettingKey.global()` (every instance) or `setting:
  WidgetSettingKey.id('mail')` (instances sharing that id) to have Stratum remember and restore `leftWidth` and
  `rightWidth` itself under the `StratumWidgetSettings` above (see Widget settings), judged each on its own; with
  no `setting:`, Stratum persists nothing. With a passed controller too, a stored width wins, and the controller's
  width becomes the default only where the store holds none.

## File drop

- **`FileDropTarget`** — `FileDropTarget(builder: (context, dragged) => ..., onFilesDropped: addFiles)` makes any area
  take files dropped from the operating system: `builder` draws the area and `dragged` is true while a drag that
  carries a file is over it. `onFilesDropped` gets an unmodifiable `List<XFile>` (the package barrel exports `XFile`);
  read the files inside it and return the future of the reads, since the operating system may release a dropped file
  once that future completes. `disabled: true` or a null `onFilesDropped` takes no drop and never shows `dragged`. It
  draws nothing itself: pair every `dragged` look with
  text, an icon, or a shape, since a color change alone is no cue, and give the area its own screen-reader label.
  `StratumDropZone` in `form.md` is the drawn zone built on it.
- **`FileDropScope`** — `FileDropScope(child: page)` makes a whole page take a drop. While a file drag is over the
  page, it dims the page and leaves each enabled target undimmed. A drop over the page goes to the one target marked
  `primary: true`; a target under the pointer takes a drop over itself and shows `dragged`, while a `primary` target
  shows `dragged` for a drag anywhere on the page. A page with no `primary` target takes the drag and ignores the drop.
  A second `primary` target in one scope fails an assertion in debug; a release build uses the last one registered.
  Pass `borderRadius` to `FileDropTarget` so the page dim leaves the target's corners as its own look draws them.
  A target hidden by an offstage route, a hidden `IndexedStack` child, or a hidden `Visibility` leaves the scope until
  it shows again, so each tab may hold its own `primary`. Put one scope in each route, inside the route; a target kept
  alive off screen in a `PageView` still counts as shown.
- **No scope** — a `FileDropTarget` with no scope above takes a drop only over its own area and shows `dragged` only
  while the drag is over it; `primary` has no effect.
- **Pick as well** — a drag needs a pointer that carries files from another app, which a phone or tablet may not have,
  so give every drop area a way to pick files too, such as `onPressed` on a `StratumDropZone`.
- **Test host** — the native drop bridge does not load on the host Dart VM, so a widget test that builds a target,
  a scope, or a `StratumDropZone` throws until the app calls `useInertFileDropBridge()` from
  `package:flutter_stratum_ui/testing.dart` once, such as in `flutter_test_config.dart`. With the switch on, no area
  takes an OS drag, so a test that drives a drop keeps its own fake bridge.

```dart
FileDropScope(
  child: PageLayout(
    body: StratumDropZone(primary: true, onPressed: openPicker, onFilesDropped: addFiles),
  ),
)
```

**Catalog path:** Form / File uploader / Drop zone

## Media ground

- **`MediaGround`** — `MediaGround(media: picture, child: content)` lays `child` over a picture and gives each spot on
  it a readable look, read from the pixels under it: black on a faint fill where the picture is bright, white on a
  strong fill anywhere else. Wrap a picture when a control or text of your own lies on it. It takes no tone and no
  color; `media` sizes it, and `child` fills it.
- **`MediaGround.maybeOf`** — `MediaGround.maybeOf(context)` gives your own widget its `MediaGroundLook`, or null
  outside a ground, where the widget keeps its own colors. The box read is the one of the widget that owns `context`,
  so call it in a widget as large as what it draws, never in the page's `build`. That widget rebuilds when its look
  changes, and no other does.
- **When it first reads** — once the picture has held still for 130 ms, with no list around it scrolling; what else moves
  on the page does not matter. A button or plate that appears stays unseen until then and fades in with its right look, or
  with the strong one when there is no reading after 250 ms. It takes presses, focus, and the screen reader from its first
  frame. Every color `maybeOf` gives is see-through until then, so a widget of your own needs no case for it. A color set
  in a `customStyle` shows at once.
- **When it reads again** — a picture that changes turns the look strong, and is read once it has held still for 200 ms,
  or for 1 s when it changed within 1 s of the last reading, with nothing on the page animating. A button that appears with
  the change waits unseen for that reading, as for a first one.
- **Always strong** — a video, a web view, an animated picture, a picture that failed to load, and one the browser will
  not hand over, such as a picture from another origin. So is a widget that hangs over the picture's edge or lies on a
  transparent part: a button flush in the rounded corner of a picture takes the strong look, so inset it to clear the
  corner. An animated picture that shows a frame for longer than 130 ms may be read once, on that frame, before its look
  turns strong. While an animation that never ends, such as a spinner, runs anywhere on the page, a ground whose picture
  changes stays strong.
- **A page that rebuilds** — `StratumImage`, `StratumVideo`, and `StratumMediaPreview` keep the look through it. A picture
  of your own that repaints on each rebuild turns the look strong for up to a second; a `RepaintBoundary` around its
  content keeps the look.

  ```dart
  class PhotoCloseButton extends StatelessWidget {
    const PhotoCloseButton({super.key, required this.onPressed});

    final VoidCallback onPressed;

    @override
    Widget build(BuildContext context) {
      final look = MediaGround.maybeOf(context);
      return ContainerLayout(
        interaction: Interaction(onTap: onPressed),
        semantics: const SemanticsProperties(label: 'ปิด'),
        style: WidgetStyle(width: 48, height: 48, backgroundColor: look?.fill),
        child: Icon(Icons.close, color: look?.content),
      );
    }
  }

  MediaGround(
    media: Image.network(photoUrl, fit: BoxFit.cover),
    child: Align(
      alignment: AlignmentDirectional.topEnd,
      child: PhotoCloseButton(onPressed: close),
    ),
  )
  ```

- **`MediaPlate`** — `MediaPlate(child: caption)` puts the look's fill behind a caption or a widget of your own and
  gives its text and icons the color that reads on it. Use it for any text on a picture; name no color, and no
  `maybeOf` is needed. `padding` is 8 px at the start and end and 4 px at the top and bottom by default, and
  `borderRadius` the theme's `radius.md`. Outside a ground it shows its child alone: no fill, padding, or corners.

  ```dart
  MediaGround(
    media: Image.network(photoUrl, fit: BoxFit.cover),
    child: Align(
      alignment: AlignmentDirectional.bottomStart,
      child: MediaPlate(
        child: Text(
          'ทะเลหมอกยามเช้า',
          style: StratumTextStyle.body.s14.medium.build(context),
        ),
      ),
    ),
  )
  ```

- **Color in a plate** — a plain `Text`, an `Icon`, and a `StratumTextStyle` that names no color take the plate's, in a
  tappable box too. A recipe with a `color*` getter or `.color(...)`, `.colorPrimary` included, keeps its own, and you
  answer for its contrast. A link takes the plate's color with a whole underline, thicker on hover and press; a link
  color of your own wins. Every other Stratum component but a button keeps its look, and so does all that lies on an
  opaque card in the plate, or in a dialog, a sheet, or a popover opened from it. The style of a `Text` may be built above any
  of these, as in the sample. Build it right where it is drawn for a `TextSpan`, a `RichText`, a `DefaultTextStyle`, an
  `AnimatedDefaultTextStyle`, a style with `inherit: false`, and a text in a Flutter `Material`, such as a Flutter
  dialog. To name the color of a built style, pass it to `.color(...)`, not to a `TextStyle`.
- **A plate in a plate** — takes the outer plate's look and paints no fill or corner of its own; only its padding stays.
- **A button in a plate** — takes the plate's look, never one of its own from the picture, so its glyph matches the
  caption. A button with no fill or a translucent one, and every `shaded` button, paints no fill at rest and darkens its
  own box on hover and press. An opaque button keeps its look, and a `customStyle` color wins. `MediaGround.maybeOf`
  inside a plate gives the plate's look.
- **One button of your own color** — set its `customStyle.background`. An opaque one ends the look for that button, a
  `shaded` one too: its glyph and label take the colors they have off a ground, so set `customStyle.foreground` with it
  where those do not read. On a translucent one the glyph keeps the look's color. A `customStyle.foreground` wins over
  the look alone. You answer for the contrast of each. To darken every strong look, raise
  `opacity.<set>.media-plate` in the theme file.
- **No wrapper needed** — `StratumImage`, `StratumVideo`, `StratumMediaPreview`, and `StratumMarketingModal` (over its
  `media`) read their own picture for their close or remove button. Wrap no `MediaGround` around them for that button.
- **Where the ground ends** — at an opened surface, at the box of a form field, and at an opaque surface, where
  `maybeOf` returns null and a button keeps its own colors. A dialog, a sheet, a menu, a popover, and a combobox list
  take no look from the ground, and neither do the buttons in a field, such as its clear button. A Stratum box, your
  own `*Layout` included, ends it on its own when every color of its `backgroundGradient`, or with no gradient its
  `backgroundColor`, is opaque and it has no `opacity` under 1. A translucent fill ends nothing, and neither does a
  blur, a border, a shadow, or a background picture.
- **`MediaGroundEnd`** — `MediaGroundEnd(child: surface)` ends the ground around an opaque surface you draw yourself
  with a `DecoratedBox`, a `ColoredBox`, or a `Material`. Do not add it around a Stratum box with an opaque fill.

  ```dart
  MediaGroundEnd(
    child: ColoredBox(color: Colors.white, child: PhotoActions()),
  )
  ```

- **`MediaGroundLook`** — the colors a component takes from the picture it lies on: `fill` at rest, `hoverFill`,
  `pressFill`, and `content` for the glyph and text. A widget reads it and never builds it.

**Catalog path:** Foundation / Media ground

## Hover and focus observers

- **`HoverBuilder`** — `HoverBuilder(builder: (context, hovered, child) => ..., child: c, onHover: (hovered) {})`
  builds a look from whether a pointer is over what it builds. It only observes: no Tab stop, focus ring, tap, hover
  overlay, cursor, or size of its own; for those, use `ContainerLayout(interaction:)`. `builder` and `onHover` run only
  when `hovered` changes, also when content scrolls under a still mouse, never on each pointer move; `child` reaches
  `builder` without rebuilding. Touch screens have no hover, so never put content or an action behind hover alone.
- **`FocusBuilder`** — `FocusBuilder(builder: (context, focused, child) => ..., onFocusChange: (focused) {})` builds a
  look from whether focus sits anywhere inside, a tap's focus included, as the web's `:focus-within` does; moving
  focus between fields inside calls nothing. It adds no Tab stop. Its `focused` differs on purpose from
  `InteractionState.focused`, which follows the focus ring.
- **Both** — `semantics: SemanticsProperties(label: ...)` labels the wrapped group in one node a screen reader reads
  before the fields inside; null adds no node. Inside a disabled component both read false and call no listener. Pair
  every hover or focus color with text, an icon, or a shape.

  ```dart
  FocusBuilder(
    semantics: const SemanticsProperties(label: 'ที่อยู่จัดส่ง'),
    builder: (context, focused, child) => ContainerLayout(
      style: focused ? focusedSectionStyle : sectionStyle,
      child: child,
    ),
    child: ColumnLayout(children: [streetField, cityField]),
  )
  ```
