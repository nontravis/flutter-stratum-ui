# Accessibility

## Built-in labels

- **Thai labels** — Stratum's own labels hold English and Thai, and read English for any other language. The menu
  action a screen reader offers on a tap surface with `onSecondaryTap` takes the app's material localizations'
  tooltip first when present, so with the global material delegates a Japanese app hears the Japanese material
  tooltip, not Stratum's English fallback; otherwise it reads Stratum's built-in label, Thai for a Thai locale. List
  `Locale('th')` in the app's `supportedLocales` to show them in Thai. Stratum's built-in labels need no delegate of
  their own: an app that lists `Locale('th')` in `supportedLocales` still adds Flutter's
  `GlobalMaterialLocalizations.delegates` (from `material_ui`, which the Stratum barrel exports), as any Thai Flutter
  app does, for its own material widgets; Stratum reads
  the resulting locale without registering a delegate of its own. Above `MaterialApp` the platform locale picks the
  language. A component's label prop, such as `StratumInkWell.secondaryTapSemanticsLabel`, replaces its built-in
  label; an empty one asserts in debug builds.
- **Theme toggle labels** — `StratumThemeToggleButton` reads the built-in label "Theme" ("ธีม" in Thai) and the mode
  name "Light", "Dark", or "System" ("สว่าง", "มืด", "ตามระบบ") as its value. Its `semanticLabel` replaces the label,
  and `lightModeLabel`, `darkModeLabel`, and `systemModeLabel` each replace one mode name; an empty one asserts in
  debug builds.
- **Connect wallet labels** — `StratumConnectWalletButton` reads the built-in connect phrase "Connect {name}"
  ("เชื่อมต่อ {name}" in Thai), filled with the wallet record's `name`, as its screen reader name, whatever its
  visible label shows. Its `semanticLabel` replaces the phrase; an empty one asserts in debug builds.
- **Media player labels** — the media players read built-in words such as "Play", "Mute", "Volume", and "Loading" in
  English or Thai. `MediaPlayerLabels` replaces any of them, and an empty word asserts in debug builds. The
  `semanticLabel` of a player is the app's own and is required.
- **Media viewer keys on a clip** — with the focus anywhere in the viewer, Space or K plays and pauses, M mutes, and C
  turns captions on or off. F opens a video full screen once it was started; before the first play it does nothing. On a
  clip that is not zoomed, Up and Down change the volume by 5% and Left and Right page. With the focus on the scrubber all
  four arrows seek 5 s, and on the volume slider, on a desktop or the web, they change the volume. With the focus
  elsewhere on a zoomed clip all four arrows pan. Space on a button presses that button, and in an open
  menu none of these keys reaches the viewer. Escape leaves full screen first, and the next one closes the viewer.

## Reduced motion

- **Reduced motion** — `ReduceMotionScope(reduceMotion: ...)` turns reduced motion on for everything below it; see the
  Reduced motion bullet in `style.md`.
