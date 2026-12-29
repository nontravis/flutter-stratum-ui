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
