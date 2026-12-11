# Responsive

## Responsive values

- A component prop that changes from a window size up is a `Responsive<T>`, so a widget can default it to one:
  `const Responsive(false, tablet: true)`. `value.resolve(windowSize)` answers mobile-first: the override of the
  largest window size at or below the current one, else the base value, which holds below every override. Name only
  the window sizes that differ; the watch override stands beside the base. Never compare two `WindowSize` values by
  order in component code, and never branch on one with a catch-all arm: read the resolved value, or name every window
  size in a `switch`.

- A component's `windowSize` prop, when given, covers its whole subtree: every per-window-size token, `.at()` style
  override, and the Material text theme under it resolve for that size, not the app window's. The text theme under
  it is the Stratum one for that size, so under a `Theme` you set between the app and the component, text styles take
  Stratum's font, size, and color for that size; the text style fields Stratum does not set, and the theme's other
  fields, stay. In the component's own `build`, tokens and `context.windowSize` follow the given size,
  but `Theme.of(context).textTheme` is still the app window's: read it below, such as under a `Builder`.
- A route (a dialog, `showMenu`, or a modal sheet), a toast, or a combobox list opened from a component given a
  `windowSize` reads the size and the Material theme where it mounts, not the component's. Other `OverlayPortal`
  content inside the subtree, such as a `MenuAnchor`, `Tooltip`, or `DropdownMenu`, keeps the given size. A `Theme` you set inside the component's subtree, between the
  opener and the component, wins for that content, and when sizes are given at two levels around an overlay, the
  content takes the outer values.

## Screen corner radius

- `context.deviceWindow.radius` is the screen's corner radii as a `BorderRadius?`: Android API 31+, iOS 26+, and
  macOS 27+ under a `StratumThemeApplication`; null everywhere else. Always pass a fallback:
  `context.deviceWindow.radius ?? BorderRadius.zero`. A reader rebuilds only when the radius changes. The app writes
  no setup code for it.

## Keyboard visibility

- `context.deviceWindow.isKeyboardVisible` is true while the OS of an Android or iOS device reports the on-screen
  keyboard shown, even while `keyboardHeight` reads 0, as it does inside a `Scaffold` body, Android's floating or
  split keyboard mode included. With a hardware keyboard it is false only while the OS hides the on-screen keyboard.
  On web, macOS, Windows, Linux, and in `flutter test` it is always false and asks the OS nothing. A reader rebuilds
  only on open or close. To get the screen area the keyboard covers, read `keyboardHeight`.
- Under `StratumThemeApplication`, and so under `StratumApplication`, the app writes no setup for the scope. An app
  with neither wraps itself: `MaterialApp(builder: (context, child) => KeyboardVisibilityScope(child: child!))`. A
  read with no scope throws "No KeyboardVisibilityScope found in context".
- Tests need no setup: under `flutter test` the scope reads false and opens no platform channel. To drive it, call
  `KeyboardVisibilityScope.setVisibleForTesting(true)`, then `await tester.pump()`. The value wins on every platform
  and holds across tests, so add `addTearDown(() => KeyboardVisibilityScope.setVisibleForTesting(false))`. Never
  import `flutter_keyboard_visibility`.
