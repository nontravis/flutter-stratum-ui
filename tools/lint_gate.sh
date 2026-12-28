#!/usr/bin/env bash
# Resolves the dependencies of the stratum_lint package, the repo root, and the
# catalog, checks the package (analyze, test), runs its lint runner over the
# package, the catalog, and the example app, then runs plugin-free flutter
# analyze in each of the three.
# Usage: tools/lint_gate.sh [--no-cache]
# --no-cache makes the lint runner analyze without its cache.
# Stops when a dependency step fails, since an unresolved import hides
# violations. Else runs every step. Names each failed step on stderr and exits 1
# when any failed.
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

report_failures() {
  local name
  for name in "${FAILED[@]}"; do
    echo "lint_gate: failed: ${name}" >&2
  done
}

main() {
  if [[ $# -gt 1 || ( $# -eq 1 && "$1" != "--no-cache" ) ]]; then
    echo "usage: lint_gate.sh [--no-cache]" >&2
    return 2
  fi
  local lint_run=(dart run bin/stratum_lint.dart)
  if [[ $# -eq 1 ]]; then
    lint_run+=(--no-cache)
  fi

  local script_dir root plugin_dir
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  root="$(dirname "${script_dir}")"
  plugin_dir="tools/stratum_lint"

  run_step "${root}" "${plugin_dir}" dart pub get
  run_step "${root}" . flutter pub get
  run_step "${root}" apps/widgetbook flutter pub get
  if [[ ${#FAILED[@]} -gt 0 ]]; then
    report_failures
    echo "lint_gate: dependencies did not resolve, so nothing was linted." \
      "Check access to the private git dependencies, then run it again." >&2
    return 1
  fi

  run_step "${root}" "${plugin_dir}" dart analyze
  run_step "${root}" "${plugin_dir}" dart test
  run_step "${root}" "${plugin_dir}" "${lint_run[@]}"
  run_step "${root}" flutter_stratum_ui flutter analyze
  run_step "${root}" apps/widgetbook flutter analyze
  run_step "${root}" apps/example flutter analyze

  if [[ ${#FAILED[@]} -gt 0 ]]; then
    report_failures
    return 1
  fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
