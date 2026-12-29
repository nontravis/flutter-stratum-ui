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
  stub lint_gate.sh 'echo "lint start" >>"${LOG}"; while [ -e "${HOLD:-/none}" ]; do sleep 0.1; done; echo "lint end" >>"${LOG}"'
  stub elek_gate.sh 'echo "elek $*" >>"${LOG}"'
}

stub() {
  printf '#!/usr/bin/env bash\n%s\n' "$2" >"${REPO}/tools/$1"
  chmod +x "${REPO}/tools/$1"
}

gate() {
  "${REPO}/tools/full_gate.sh" "$@"
}

wait_for() {
  local i
  for ((i = 0; i < 100; i++)); do
    [ -e "$1" ] && return 0
    sleep 0.1
  done
  return 1
}

@test "--only runs that step alone" {
  run gate --only "elek widgetbook"
  [ "${status}" -eq 0 ]
  [ "$(cat "${LOG}")" = "elek apps/widgetbook" ]
}

@test "--only with a name no step has exits 3 and runs nothing" {
  run gate --only "no such step"
  [ "${status}" -eq 3 ]
  [ ! -e "${LOG}" ]
}

@test "--only without a name exits 2" {
  run gate --only
  [ "${status}" -eq 2 ]
}

# Starts a gate that holds the lock until release_gate.
hold_gate() {
  touch "${BATS_TEST_TMPDIR}/hold"
  HOLD="${BATS_TEST_TMPDIR}/hold" gate --only "lint gate" 3>&- &
  wait_for "${LOG}"
}

release_gate() { rm "${BATS_TEST_TMPDIR}/hold"; }

teardown() {
  rm -f "${BATS_TEST_TMPDIR}/hold"
  wait
}

@test "a second gate waits until the first ends" {
  hold_gate
  local out="${BATS_TEST_TMPDIR}/second.out"
  gate --only "elek widgetbook" >"${out}" 2>&1 3>&- &
  for _ in {1..100}; do
    grep -q "waiting for the gate" "${out}" 2>/dev/null && break
    sleep 0.1
  done
  grep "waiting for the gate" "${out}"
  release_gate
  wait
  [ "$(sed -n 2,3p "${LOG}")" = $'lint end\nelek apps/widgetbook' ]
}

@test "a gate whose caller holds the lock does not wait for it" {
  hold_gate
  GATE_LOCK_HELD=1 gate --only "elek widgetbook"
  [ "$(sed -n 2p "${LOG}")" = "elek apps/widgetbook" ]
}

@test "the icons tool gets its packages before it is analyzed" {
  mkdir -p "${REPO}/flutter_stratum_ui/tools/icons" "${HOME}/bin"
  printf '#!/usr/bin/env bash\necho "dart $*" >>"${LOG}"\n' >"${HOME}/bin/dart"
  chmod +x "${HOME}/bin/dart"
  PATH="${HOME}/bin:${PATH}" gate --only "analyze icons tool"
  [ "$(cat "${LOG}")" = $'dart pub get\ndart analyze' ]
}

@test "the gate scripts are tested again only after a change, a failure, or with --no-cache" {
  mkdir -p "${HOME}/bin" "${REPO}/tools/test"
  touch "${REPO}/.gitattributes" "${REPO}/tools/test/a.bats"
  printf '#!/usr/bin/env bash\necho "bats $*" >>"${LOG}"\nexit "${BATS_EXIT:-0}"\n' >"${HOME}/bin/bats"
  chmod +x "${HOME}/bin/bats"
  PATH="${HOME}/bin:${PATH}"
  runs() { wc -l <"${LOG}" | tr -d ' '; }

  BATS_EXIT=1 run gate --only "gate scripts"
  [ "${status}" -eq 1 ]
  gate --only "gate scripts"
  [ "$(runs)" = 2 ]
  gate --only "gate scripts"
  [ "$(runs)" = 2 ]
  gate --no-cache --only "gate scripts"
  [ "$(runs)" = 3 ]
  echo "# a change" >>"${REPO}/tools/test/a.bats"
  gate --only "gate scripts"
  [ "$(runs)" = 4 ]
}
