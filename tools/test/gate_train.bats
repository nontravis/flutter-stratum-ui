#!/usr/bin/env bats
# Runs gate_train.sh in a throwaway repo. Run from any directory:
# bats tools/test/gate_train.bats
#
# The repo's full_gate.sh and flutter are stubs. A test file there is a shell
# script that passes or fails, so the merged tree decides what is red. LOG gets
# one line per full gate and one per rerun of test files.

setup() {
  export HOME="${BATS_TEST_TMPDIR}/home"
  export LOG="${BATS_TEST_TMPDIR}/runs.log"
  export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL="${HOME}/.gitconfig"
  unset GATE_LOCK_HELD
  LOCK="${HOME}/.cache/flutter_stratum_ui/gate.lock"
  REPO="${BATS_TEST_TMPDIR}/a repo"
  mkdir -p "${HOME}/bin" "$(dirname "${LOCK}")" "${REPO}/tools" "${REPO}/flutter_stratum_ui/test"
  : >"${LOG}"
  git config --global user.name t
  git config --global user.email t@example.com
  git config --global init.defaultBranch master

  cp "${BATS_TEST_DIRNAME}/../gate_train.sh" "${BATS_TEST_DIRNAME}/../gate_lock.sh" "${REPO}/tools/"
  cp "${BATS_TEST_DIRNAME}/../../.gitattributes" "${REPO}/"
  cat >"${REPO}/tools/full_gate.sh" <<'STUB'
#!/usr/bin/env bash
echo "gate $*" >>"${LOG}"
[[ -z "${GATE_HOOK:-}" ]] || eval "${GATE_HOOK}"
name="elek flutter_stratum_ui"
echo "full_gate: start: ${name}"
status=0
cd flutter_stratum_ui
for f in test/*_test.dart; do
  bash "${f}" || { status=1; echo "  ${f} :: a test"; }
done
echo "full_gate: done: ${name}: exit ${status}, 1s"
exit "${status}"
STUB
  cat >"${HOME}/bin/flutter" <<'STUB'
#!/usr/bin/env bash
[[ "$1" == test ]] || exit 0
shift 2
echo "rerun $*" >>"${LOG}"
for f in "$@"; do bash "${f}" || exit 1; done
STUB
  chmod +x "${REPO}/tools/"*.sh "${HOME}/bin/flutter"
  PATH="${HOME}/bin:${PATH}"
  printf '# Changelog\n\n- old\n' >"${REPO}/flutter_stratum_ui/CHANGELOG.md"
  echo base >"${REPO}/shared.txt"
  echo true >"${REPO}/flutter_stratum_ui/test/base_test.dart"
  printf '.worktrees\ntmp\n' >"${REPO}/.gitignore"
  git init -q "${REPO}"
  cd "${REPO}"
  git add -A
  git commit -qm base
}

teardown() {
  rm -f "${BATS_TEST_TMPDIR}/hold"
  wait
}

# Commits <content> as <file> on <branch>, in a worktree of its own.
change() {
  local branch="$1" file="$2" content="$3" dir="${BATS_TEST_TMPDIR}/${1//\//-}"
  [[ -d "${dir}" ]] || git -C "${REPO}" worktree add -q -b "${branch}" "${dir}" master
  mkdir -p "$(dirname "${dir}/${file}")"
  echo "${content}" >"${dir}/${file}"
  git -C "${dir}" add -A
  git -C "${dir}" commit -qm "${branch}"
}

# Runs gate_train.sh on <branch>.
train() {
  (cd "${BATS_TEST_TMPDIR}/${1//\//-}" && tools/gate_train.sh 3>&-)
}

# Runs it in the background; its output and exit code land in <branch>.out.
train_later() {
  local out="${BATS_TEST_TMPDIR}/${1//\//-}.out"
  (
    status=0
    train "$1" >"${out}" 2>&1 || status=$?
    echo "EXIT=${status}" >>"${out}"
  ) 3>&- &
  until_true "[ -n \"\$(git -C '${REPO}' for-each-ref 'refs/gate/ready/*/$1')\" ]"
}

output_of() { cat "${BATS_TEST_TMPDIR}/${1//\//-}.out"; }

until_true() {
  local i
  for ((i = 0; i < 100; i++)); do
    eval "$1" && return 0
    sleep 0.1
  done
  return 1
}

# Another gate holds the lock until release_lock.
hold_lock() {
  touch "${BATS_TEST_TMPDIR}/hold"
  bash -c 'exec 9>>"$1"; lockf -s 9; touch "$2.held"; while [ -e "$2" ]; do sleep 0.1; done' \
    _ "${LOCK}" "${BATS_TEST_TMPDIR}/hold" 3>&- &
  until_true "[ -e '${BATS_TEST_TMPDIR}/hold.held' ]"
}

release_lock() { rm "${BATS_TEST_TMPDIR}/hold"; }

# Marks each <branch> while the lock is held, then lets one run take them all.
train_together() {
  local branch
  hold_lock
  for branch in "$@"; do
    train_later "${branch}"
    sleep 1.1
  done
  release_lock
  wait
}

on_master() { git -C "${REPO}" cat-file -e "master:$1" 2>/dev/null; }
gates() { grep -c '^gate' "${LOG}" || true; }
marks() { git -C "${REPO}" for-each-ref refs/gate/ready | wc -l | tr -d ' '; }

@test "one branch lands after one gate, and the main checkout follows" {
  change a a.txt a
  run train a
  [ "${status}" -eq 0 ]
  [ -f "${REPO}/a.txt" ]
  [ "$(gates)" = 1 ]
  [ "$(marks)" = 0 ]
}

@test "two ready branches land in one gate" {
  change feat/a a.txt a
  change feat/b b.txt b
  train_together feat/a feat/b
  on_master a.txt
  on_master b.txt
  [ "$(gates)" = 1 ]
  [[ "$(output_of feat/a)" == *"EXIT=0" ]]
  [[ "$(output_of feat/b)" == *"EXIT=0" ]]
}

@test "a branch marked during a gate lands in the next one" {
  change a a.txt a
  change b b.txt b
  export GATE_HOOK="until [ -e '${BATS_TEST_TMPDIR}/go' ]; do sleep 0.1; done"
  train_later a
  until_true '[ "$(gates)" = 1 ]'
  train_later b
  touch "${BATS_TEST_TMPDIR}/go"
  wait
  on_master a.txt
  on_master b.txt
  [ "$(gates)" = 2 ]
}

@test "a second mark replaces the first" {
  change a a.txt a
  hold_lock
  train_later a
  change a a2.txt a2
  sleep 1.1
  (train a >/dev/null 2>&1 || true) 3>&- &
  until_true "git -C '${REPO}' cat-file -e \"\$(git -C '${REPO}' for-each-ref --format='%(refname)' refs/gate/ready)\":a2.txt 2>/dev/null"
  [ "$(marks)" = 1 ]
  release_lock
  wait
  on_master a2.txt
  [ "$(gates)" = 1 ]
}

@test "uncommitted work is refused" {
  change a a.txt a
  echo more >"${BATS_TEST_TMPDIR}/a/new.txt"
  run train a
  [ "${status}" -eq 2 ]
  [ "$(marks)" = 0 ]
}

@test "a conflict with a ready branch is named and not marked, and merging that branch clears it" {
  change a shared.txt a
  change b shared.txt b
  hold_lock
  train_later a
  run train b
  [ "${status}" -eq 3 ]
  [[ "${output}" == *"of a into it"*"shared.txt"* ]]
  [ "$(marks)" = 1 ]
  cd "${BATS_TEST_TMPDIR}/b"
  git merge -q "refs/heads/a" >/dev/null 2>&1 || true
  echo both >shared.txt
  git commit -qam merged
  sleep 1.1
  train_later b
  release_lock
  wait
  [ "$(git -C "${REPO}" show master:shared.txt)" = both ]
  [ "$(gates)" = 1 ]
}

@test "two changelog entries at the same place do not conflict" {
  change a flutter_stratum_ui/CHANGELOG.md $'# Changelog\n\n- a\n- old'
  change b flutter_stratum_ui/CHANGELOG.md $'# Changelog\n\n- b\n- old'
  train_together a b
  [ "$(git -C "${REPO}" show master:flutter_stratum_ui/CHANGELOG.md | grep -cE '^- (a|b|old)$')" = 3 ]
}

@test "a master that moves during the gate is merged in and gated again" {
  change a a.txt a
  export GATE_HOOK="[ -e '${BATS_TEST_TMPDIR}/moved' ] || { touch '${BATS_TEST_TMPDIR}/moved'; echo m >'${REPO}/m.txt'; git -C '${REPO}' add m.txt; git -C '${REPO}' commit -qm moved; }"
  run train a
  [ "${status}" -eq 0 ]
  on_master a.txt
  on_master m.txt
  [ "$(gates)" = 2 ]
}

@test "an uncommitted file in the main checkout that the run changes stops it before the gate" {
  change a shared.txt a
  echo mine >"${REPO}/shared.txt"
  run train a
  [ "${status}" -eq 4 ]
  [[ "${output}" == *"shared.txt"* ]]
  [ "$(gates)" = 0 ]
  [ "$(marks)" = 1 ]
  [ "$(cat "${REPO}/shared.txt")" = mine ]
}

@test "after a stop, a branch that waited stops too, and runs no gate" {
  change a shared.txt a
  change b b.txt b
  echo mine >"${REPO}/shared.txt"
  train_together a b
  [[ "$(output_of a)" == *"EXIT=4" ]]
  [[ "$(output_of b)" == *"EXIT=4" ]]
  [ "$(gates)" = 0 ]
  [ "$(marks)" = 2 ]
}

@test "the branch of a killed run lands with the next one" {
  change a a.txt a
  change b b.txt b
  # The lock file names the process of gate_train.sh.
  GATE_HOOK="kill -9 \$(sed 's/.*process \\([0-9]*\\).*/\\1/' '${LOCK}') \$PPID \$\$" train_later a
  until_true '[ "$(gates)" = 1 ]'
  sleep 1.1
  run train b
  [[ "$(output_of a)" != *"stopped"* ]]
  [ "${status}" -eq 0 ]
  on_master a.txt
  on_master b.txt
}
