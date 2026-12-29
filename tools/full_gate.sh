#!/usr/bin/env bash
# Runs the full gate: the tests of the gate scripts (needs bats), lint, analyze,
# the VM tests of the packages and the catalog through elek, the tests of the
# other apps, and the browser tests.
# Usage: tools/full_gate.sh [--no-pub] [--no-cache] [--only <step name>]
#   --no-pub    add it to the app and Chrome test steps, for when `flutter pub get`
#               fails on the private git dependencies.
#   --no-cache  add it to each elek step and the lint run, as before a release.
#   --only      run the one step of that name, as printed after "start:".
# One gate runs on the machine at a time: a second one waits. A caller that holds
# the lock sets GATE_LOCK_HELD=1.
# An elek step skips each test file that passed last time with the same inputs,
# so an unchanged tree reruns only the files in tools/elek_always_run.txt.
# Runs every step, prints each one's exit code and duration on stderr, names
# the failed steps at the end, and exits 1 when any failed, 2 on a bad
# option, 3 when no step has the name --only gives.
set -euo pipefail

# shellcheck source=tools/gate_lock.sh
source "$(dirname "${BASH_SOURCE[0]}")/gate_lock.sh"

readonly USAGE="usage: full_gate.sh [--no-pub] [--no-cache] [--only <step name>]"
# Matches the annotation of a test file that runs only in a browser.
readonly BROWSER_ONLY="^@TestOn\(['\"][^'\"]*(browser|chrome)"

FAILED=()
# The one step to run, or empty for every step, and whether a step had its name.
ONLY=""
ONLY_FOUND=false

# Runs <command...> in <dir> (relative to the repo root) as the step <name>;
# reports its exit code and duration, and records a failure.
run_step() {
  local root="$1" name="$2" dir="$3"
  shift 3
  [[ -n "${ONLY}" && "${name}" != "${ONLY}" ]] && return 0
  ONLY_FOUND=true
  local status=0 start="${SECONDS}"
  echo "full_gate: start: ${name}" >&2
  (cd "${root}/${dir}" && "$@") || status=$?
  echo "full_gate: done: ${name}: exit ${status}, $((SECONDS - start))s" >&2
  if [[ "${status}" -ne 0 ]]; then
    FAILED+=("${name} (exit ${status})")
  fi
}

# Runs <command...> with every browser-only test file under test/ appended.
# Fails when there is none, since `flutter test` would then run without them.
test_browser_only_files() {
  local files=() file
  while IFS= read -r file; do
    files+=("${file}")
  done < <(grep -rlE --include='*_test.dart' "${BROWSER_ONLY}" test)
  if [[ ${#files[@]} -eq 0 ]]; then
    echo "full_gate: no browser-only test file found in ${PWD}/test" >&2
    return 1
  fi
  "$@" "${files[@]}"
}

# Runs <command...> with every test file that checks the mouse cursor appended:
# a *_test.dart file that names such a check, or that imports a *_suite.dart
# file that does. Fails when there is none, since `flutter test` would then run
# every test file.
test_mouse_cursor_files() {
  local patterns=(-e 'mouse cursor:') file
  while IFS= read -r file; do
    patterns+=(-e "${file##*/}")
  done < <(grep -rl --include='*_suite.dart' 'mouse cursor:' test)

  local candidates=()
  while IFS= read -r file; do
    candidates+=("${file}")
  done < <(grep -rlF --include='*_test.dart' "${patterns[@]}" test)

  # A file with `dart:io` does not compile for a browser, and one that mounts
  # the chat view fails at teardown there (`Cache disposed during open`, from
  # flutter_chat_ui).
  local files=()
  if [[ ${#candidates[@]} -gt 0 ]]; then
    while IFS= read -r file; do
      files+=("${file}")
    done < <(grep -L "import 'dart:io'\|chat_conversation_host\|StratumChatView" "${candidates[@]}")
  fi
  if [[ ${#files[@]} -eq 0 ]]; then
    echo "full_gate: no mouse cursor test file found in ${PWD}/test" >&2
    return 1
  fi
  "$@" "${files[@]}"
}

# Tests the gate scripts, unless they passed before as they are now and
# <no cache> is false.
test_gate_scripts() {
  local no_cache="$1" digest passed
  digest="$(shasum .gitattributes tools/*.sh tools/test/*.bats | shasum | cut -c1-40)"
  passed="${HOME}/.cache/flutter_stratum_ui/gate-scripts/${digest}"
  if [[ "${no_cache}" == false && -e "${passed}" ]]; then
    echo "the gate scripts are unchanged since they passed"
    return 0
  fi
  bats tools/test || return
  mkdir -p "$(dirname "${passed}")"
  touch "${passed}"
}

# Resolves the packages first: no other step does it for a package of its own.
analyze_with_packages() {
  { dart pub get || dart pub get --offline; } && dart analyze
}

main() {
  local no_pub=false no_cache=false
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --no-pub) no_pub=true ;;
      --no-cache) no_cache=true ;;
      --only)
        if [[ -z "${2:-}" ]]; then
          echo "${USAGE}" >&2
          return 2
        fi
        ONLY="$2"
        shift
        ;;
      *)
        echo "${USAGE}" >&2
        return 2
        ;;
    esac
    shift
  done
  take_gate_lock "full_gate.sh in ${PWD}"

  local script_dir root
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  root="$(dirname "${script_dir}")"

  local lint=(tools/lint_gate.sh)
  local elek_main=(tools/elek_gate.sh flutter_stratum_ui)
  local elek_media_actions=(tools/elek_gate.sh flutter_stratum_ui_media_actions)
  local elek_media=(tools/elek_gate.sh flutter_stratum_ui_media)
  local elek_widgetbook=(tools/elek_gate.sh apps/widgetbook)
  if [[ "${no_cache}" == true ]]; then
    lint+=(--no-cache)
    elek_main+=(--no-cache)
    elek_media_actions+=(--no-cache)
    elek_media+=(--no-cache)
    elek_widgetbook+=(--no-cache)
  fi
  local flutter_test=(flutter test)
  if [[ "${no_pub}" == true ]]; then
    flutter_test+=(--no-pub)
  fi
  local chrome=("${flutter_test[@]}" --platform chrome)

  # First, since these scripts decide what lands.
  run_step "${root}" "gate scripts" . test_gate_scripts "${no_cache}"
  # The lint package's own checks, the lint run, and `flutter analyze` of the
  # package, the catalog, and the example app.
  run_step "${root}" "lint gate" . "${lint[@]}"
  # Outside the lint run: it imports the main package's barrel, as an app does.
  run_step "${root}" "analyze media_actions" \
    flutter_stratum_ui_media_actions flutter analyze
  run_step "${root}" "analyze media" flutter_stratum_ui_media flutter analyze
  run_step "${root}" "elek flutter_stratum_ui" . "${elek_main[@]}"
  run_step "${root}" "elek media_actions" . "${elek_media_actions[@]}"
  run_step "${root}" "elek media" . "${elek_media[@]}"
  run_step "${root}" "elek widgetbook" . "${elek_widgetbook[@]}"
  # These apps do not depend on elek, so each run tests every file.
  local app
  for app in example test_app test_perf; do
    run_step "${root}" "test ${app}" "apps/${app}" "${flutter_test[@]}"
  done
  # test/src/animations/ has no @TestOn and runs both on the VM and here.
  run_step "${root}" "chrome flutter_stratum_ui browser-only and animations" \
    flutter_stratum_ui \
    test_browser_only_files "${chrome[@]}" test/src/animations/
  # The VM shows the desktop arrow where a browser shows the hand.
  run_step "${root}" "chrome flutter_stratum_ui mouse cursor" \
    flutter_stratum_ui \
    test_mouse_cursor_files "${chrome[@]}" --name 'mouse cursor:'
  # Browser-only tests that the VM tests above skip.
  run_step "${root}" "chrome widgetbook browser-only" \
    apps/widgetbook test_browser_only_files "${chrome[@]}"
  run_step "${root}" "chrome media_actions browser-only" \
    flutter_stratum_ui_media_actions test_browser_only_files "${chrome[@]}"
  run_step "${root}" "chrome media browser-only" \
    flutter_stratum_ui_media test_browser_only_files "${chrome[@]}"
  # The package analyze excludes this tool: it needs xml ^6, the package ^7.
  run_step "${root}" "analyze icons tool" \
    flutter_stratum_ui/tools/icons analyze_with_packages

  if [[ "${ONLY_FOUND}" == false ]]; then
    echo "full_gate: no step is named '${ONLY}'" >&2
    return 3
  fi

  if [[ ${#FAILED[@]} -gt 0 ]]; then
    local name
    for name in "${FAILED[@]}"; do
      echo "full_gate: failed: ${name}" >&2
    done
    return 1
  fi
  echo "full_gate: every step passed" >&2
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
