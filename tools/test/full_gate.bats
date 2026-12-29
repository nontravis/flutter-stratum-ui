#!/usr/bin/env bats
# Runs full_gate.sh with stub steps. Run from any directory: bats tools/test/full_gate.bats

setup() {
  REPO="${BATS_TEST_TMPDIR}/a repo"
  export HOME="${BATS_TEST_TMPDIR}/home"
  mkdir -p "${REPO}/tools" "${HOME}"
  cp "${BATS_TEST_DIRNAME}/../full_gate.sh" "${BATS_TEST_DIRNAME}/../gate_lock.sh" "${REPO}/tools/"
  LOG="${BATS_TEST_TMPDIR}/steps.log"
  export LOG
  unset GATE_LOCK_HELD
  stub lint_gate.sh 'echo "lint start" >>"${LOG}"; sleep "${LINT_SECONDS:-0}"; echo "lint end" >>"${LOG}"'
  stub elek_gate.sh 'echo "elek $*" >>"${LOG}"'
}

stub() {
  printf '#!/usr/bin/env bash\n%s\n' "$2" >"${REPO}/tools/$1"
  chmod +x "${REPO}/tools/$1"
}

gate() {
  "${REPO}/tools/full_gate.sh" "$@"
}

wait_for_log() {
  local i
  for ((i = 0; i < 50; i++)); do
    [ -e "${LOG}" ] && return 0
    sleep 0.1
  done
  return 1
}

@test "--only runs that step alone" {
  run gate --only "elek widgetbook"
  [ "${status}" -eq 0 ]
  [ "$(cat "${LOG}")" = "elek apps/widgetbook" ]
}

@test "--only with a name no step has exits 2 and runs nothing" {
  run gate --only "no such step"
  [ "${status}" -eq 2 ]
  [ ! -e "${LOG}" ]
}

@test "a second gate waits until the first ends" {
  LINT_SECONDS=2 gate --only "lint gate" 3>&- &
  wait_for_log
  run gate --only "elek widgetbook"
  wait
  [ "${status}" -eq 0 ]
  [[ "${output}" == *"waiting for the gate"* ]]
  [ "$(sed -n 2,3p "${LOG}")" = $'lint end\nelek apps/widgetbook' ]
}

@test "a gate whose caller holds the lock does not wait for it" {
  LINT_SECONDS=2 gate --only "lint gate" 3>&- &
  wait_for_log
  GATE_LOCK_HELD=1 gate --only "elek widgetbook"
  [ "$(sed -n 2p "${LOG}")" = "elek apps/widgetbook" ]
  wait
}
