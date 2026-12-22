# Inspect the artwork a release build ships

A release build must carry only the flags and bank logos the app names, plus each set whose lookup or list it uses. This
inspection counts, in a web release build of the probe app `apps/test_app/lib/artwork_release_probe.dart`, how many distinct
artworks of each set the compiled `main.dart.js` holds. The count works because each constant's data is a base64 text,
and dart2js prints that text only for a constant the app reaches.

Constants that share one data text count once, since the compiler prints the text once. The sets hold 252, 252, and 31
constants but 249, 245, and 31 distinct texts, so the totals are circle 249, rectangle 245, bank 31.

## Steps

Run each build from `apps/test_app/`, one per probe, each redirected to a log. Each build writes to its own `--output` folder,
so no build overwrites another:

    flutter build web --release -t lib/artwork_release_probe.dart --dart-define=PROBE=one_flag --output build/artwork_one_flag
    flutter build web --release -t lib/artwork_release_probe.dart --dart-define=PROBE=banks_only --output build/artwork_banks_only
    flutter build web --release -t lib/artwork_release_probe.dart --dart-define=PROBE=circle_lookup --output build/artwork_circle_lookup
    flutter build web --release -t lib/artwork_release_probe.dart --dart-define=PROBE=rectangle_lookup --output build/artwork_rectangle_lookup
    flutter build web --release -t lib/artwork_release_probe.dart --dart-define=PROBE=bank_lookup --output build/artwork_bank_lookup
    flutter build web --release -t lib/artwork_release_probe.dart --dart-define=PROBE=circle_list --output build/artwork_circle_list
    flutter build web --release -t lib/artwork_release_probe.dart --dart-define=PROBE=rectangle_list --output build/artwork_rectangle_list
    flutter build web --release -t lib/artwork_release_probe.dart --dart-define=PROBE=bank_list --output build/artwork_bank_list
    flutter build web --release -t lib/artwork_release_probe.dart --dart-define=PROBE=first_frame --output build/artwork_first_frame

Count the artwork of each build, from `tools/icons/`:

    dart run bin/count_artwork.dart ../../../apps/test_app/build/artwork_one_flag/main.dart.js
    dart run bin/count_artwork.dart ../../../apps/test_app/build/artwork_banks_only/main.dart.js
    dart run bin/count_artwork.dart ../../../apps/test_app/build/artwork_circle_lookup/main.dart.js
    dart run bin/count_artwork.dart ../../../apps/test_app/build/artwork_rectangle_lookup/main.dart.js
    dart run bin/count_artwork.dart ../../../apps/test_app/build/artwork_bank_lookup/main.dart.js
    dart run bin/count_artwork.dart ../../../apps/test_app/build/artwork_circle_list/main.dart.js
    dart run bin/count_artwork.dart ../../../apps/test_app/build/artwork_rectangle_list/main.dart.js
    dart run bin/count_artwork.dart ../../../apps/test_app/build/artwork_bank_list/main.dart.js
    dart run bin/count_artwork.dart ../../../apps/test_app/build/artwork_first_frame/main.dart.js

Each output line is `<set> <found>/<total>`: `circle`, `rectangle`, `bank`. A marker is one constant's `data: ` text from
the committed generated files, so the count is exactly the artwork the package ships. The tool stops with an error
naming the file when a generated file holds fewer `data: ` lines than constants, so a changed emit shape never reads
as 0.

## What each probe must show

Counts are distinct data texts, from the committed generated files. A lookup reaches the constants that have a code: 251
of the 252 in each flag set (one flag has no code), 30 of the 31 banks (the `none` fallback has no code). A list
reaches every listed constant: 252 in each flag set, 30 banks (`none` is named, never listed).

- `one_flag`: names `StratumCircleFlags.thailand` and uses no lookup or list. The build holds that flag alone: circle 1,
  rectangle 0, bank 0.
- `banks_only`: names `StratumBankLogos.baac` and no flag. The build carries 0 flag artwork: circle 0, rectangle 0,
  bank 1.
- `circle_lookup`: calls `StratumCircleFlags.byCode` with a code known only at run time. Circle 248, rectangle 0,
  bank 0.
- `rectangle_lookup`: the same on `StratumRectangleFlags.byCode`. Circle 0, rectangle 244, bank 0.
- `bank_lookup`: the same on `StratumBankLogos.byCode`. Circle 0, rectangle 0, bank 30.
- `circle_list`: reads `StratumCircleFlags.all` at a run-time index. Circle 249, rectangle 0, bank 0.
- `rectangle_list`: reads `StratumRectangleFlags.all` at a run-time index. Circle 0, rectangle 245, bank 0.
- `bank_list`: reads `StratumBankLogos.all` at a run-time index. Circle 0, rectangle 0, bank 30.
- `first_frame`: the check that the one-frame draw holds in a dart2js release. It pumps a first frame with no
  artwork, then mounts `VectorGraphic` with the package's `ConstantBytesLoader` for `StratumCircleFlags.thailand` and a
  `placeholderBuilder` that records a hit, and after the next frame prints `first-frame: drawn` or
  `first-frame: placeholder`. The expected line is `first-frame: drawn`. The count of its build is circle 1,
  rectangle 0, bank 0. Read the line from the browser console: serve `apps/test_app/build/artwork_first_frame/` and open it
  in Chrome, or run
  `flutter run -d chrome --release -t lib/artwork_release_probe.dart --dart-define=PROBE=first_frame` from `apps/test_app/`
  and read the terminal.

## Results

| Probe | Circle | Rectangle | Bank | Expected (circle / rectangle / bank) |
|---|---|---|---|---|
| one_flag | 1 | 0 | 0 | 1 / 0 / 0 |
| banks_only | 0 | 0 | 1 | 0 / 0 / 1 |
| circle_lookup | 248 | 0 | 0 | 248 / 0 / 0 |
| rectangle_lookup | 0 | 244 | 0 | 0 / 244 / 0 |
| bank_lookup | 0 | 0 | 30 | 0 / 0 / 30 |
| circle_list | 249 | 0 | 0 | 249 / 0 / 0 |
| rectangle_list | 0 | 245 | 0 | 0 / 245 / 0 |
| bank_list | 0 | 0 | 30 | 0 / 0 / 30 |
| first_frame | 1 | 0 | 0 | 1 / 0 / 0, console `first-frame: drawn` (got `first-frame: drawn`) |

Recorded by main on web release builds of `apps/test_app`.
