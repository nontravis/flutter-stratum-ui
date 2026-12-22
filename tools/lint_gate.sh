#!/usr/bin/env bash
# Checks the stratum_lint package (pub get, analyze, test), runs its lint runner
# over the package, the catalog, and the example app, then runs plugin-free
# flutter analyze in each of the three.
# Usage: tools/lint_gate.sh
# Runs every step, names each failed step on stderr, and exits 1 when any failed.
set -euo pipefail

FAILED=()

# Runs <command...> in <dir> (relative to the repo root); records a failure.
run_step() {
  local root="$1" dir="$2"
  shift 2
  if ! (cd "${root}/${dir}" && "$@"); then
    FAILED+=("$* in ${dir}")
  fi
}

main() {
  if [[ $# -ne 0 ]]; then
    echo "usage: lint_gate.sh" >&2
    return 2
  fi

  local script_dir root plugin_dir
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  root="$(dirname "${script_dir}")"
  plugin_dir="flutter_stratum_ui/tools/stratum_lint"

  run_step "${root}" "${plugin_dir}" dart pub get
  run_step "${root}" "${plugin_dir}" dart analyze
  run_step "${root}" "${plugin_dir}" dart test
  run_step "${root}" "${plugin_dir}" dart run bin/stratum_lint.dart
  run_step "${root}" flutter_stratum_ui flutter analyze
  run_step "${root}" apps/widgetbook flutter analyze
  run_step "${root}" apps/example flutter analyze

  if [[ ${#FAILED[@]} -gt 0 ]]; then
    local name
    for name in "${FAILED[@]}"; do
      echo "lint_gate: failed: ${name}" >&2
    done
    return 1
  fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
