#!/usr/bin/env bats
# Runs elek_gate.sh with a stub dart. Run from any directory: bats tools/test/elek_gate.bats

setup() {
  REPO="${BATS_TEST_TMPDIR}/a repo"
  export HOME="${BATS_TEST_TMPDIR}/home"
  export LOG="${BATS_TEST_TMPDIR}/dart.log"
  mkdir -p "${REPO}/tools" "${REPO}/flutter_stratum_ui/lib" "${REPO}/flutter_stratum_ui/test" "${HOME}/bin"
  cp "${BATS_TEST_DIRNAME}/../elek_gate.sh" "${REPO}/tools/"
  echo old >"${REPO}/flutter_stratum_ui/lib/a.g.dart"
  printf '#!/usr/bin/env bash\necho "$*" >>"${LOG}"\n[[ -z "${REWRITES:-}" ]] || echo new >lib/a.g.dart\n' >"${HOME}/bin/dart"
  chmod +x "${HOME}/bin/dart"
  PATH="${HOME}/bin:${PATH}"
  cd "${REPO}"
}

@test "--generated-only passes on fresh generated files and runs no test" {
  run tools/elek_gate.sh flutter_stratum_ui --generated-only
  [ "${status}" -eq 0 ]
  [ "$(cat "${LOG}")" = "run build_runner build -d" ]
}

@test "--generated-only fails and names a stale generated file" {
  REWRITES=1 run tools/elek_gate.sh flutter_stratum_ui --generated-only
  [ "${status}" -eq 1 ]
  [[ "${output}" == *"lib/a.g.dart"* ]]
}

# Stubs an elek with <count> files to run, and a CPU limit that fails.
over_the_limit() {
  printf '#!/usr/bin/env bash\necho "$*" >>"${LOG}"\n[[ "$*" != *--dry-run* ]] || echo "%s/1 test files to run"\n' "$1" >"${HOME}/bin/dart"
  printf '#!/usr/bin/env bash\necho "limit $1 $2" >>"${LOG}"\nexit 1\n' >"${REPO}/tools/test_cpu_limit.sh"
  chmod +x "${REPO}/tools/test_cpu_limit.sh"
  echo "# none" >"${REPO}/tools/elek_always_run.txt"
}

@test "a file over the CPU limit fails the gate, whether elek ran files or had none to run" {
  local count
  for count in 0 1; do
    over_the_limit "${count}"
    : >"${LOG}"
    run tools/elek_gate.sh flutter_stratum_ui
    [ "${status}" -eq 1 ]
    [ "$(tail -1 "${LOG}")" = "limit . ${HOME}/.cache/flutter_stratum_ui/elek/main" ]
  done
}

@test "the catalog's cache changes with each face its tests measure in" {
  over_the_limit 0
  local package="${REPO}/flutter_stratum_ui" face
  local fonts="${REPO}/apps/example/assets/google_fonts"
  local faces=("${package}/test/fixtures/fonts/InterVariable.ttf" "${fonts}/inter/Inter-Regular.ttf"
    "${fonts}/inter/Inter-SemiBold.ttf" "${fonts}/kanit/Kanit-Regular.ttf" "${fonts}/kanit/Kanit-SemiBold.ttf")
  mkdir -p "${REPO}/apps/widgetbook/lib" "${REPO}/apps/widgetbook/test" "${package}/assets/themes/default" \
    "${package}/test/fixtures/fonts" "${fonts}/inter" "${fonts}/kanit"
  echo a >"${REPO}/apps/widgetbook/lib/a.g.dart"
  echo yaml >"${package}/assets/themes/default/theme.yaml"
  echo name >"${package}/pubspec.yaml"
  for face in "${faces[@]}"; do echo old >"${face}"; done
  tools/elek_gate.sh apps/widgetbook
  for face in "${faces[@]}"; do
    echo new >"${face}"
    tools/elek_gate.sh apps/widgetbook
  done
  [ "$(grep -o 'elek/widgetbook.*' "${LOG}" | sort -u | wc -l)" -eq 6 ]
}
