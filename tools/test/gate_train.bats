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
# A plain `! on_master` never fails a test: bats runs under `set -e`, which skips it.
not_on_master() { if on_master "$1"; then return 1; fi; }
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

# A test file that fails, as the content of a file under T.
T=flutter_stratum_ui/test

reruns() { grep -c '^rerun' "${LOG}" || true; }

@test "a red branch leaves the run and the others land" {
  change a a.txt a
  change b "${T}/b_test.dart" false
  change c c.txt c
  train_together a b c
  on_master a.txt
  on_master c.txt
  not_on_master "${T}/b_test.dart"
  [[ "$(output_of a)" == *"EXIT=0" ]]
  [[ "$(output_of b)" == *"it breaks the gate"*"EXIT=1" ]]
  [[ "$(output_of c)" == *"EXIT=0" ]]
  [ "$(gates)" = 2 ]
  [ "$(marks)" = 0 ]
}

@test "a branch that was taken out lands once it is fixed" {
  change a "${T}/a_test.dart" false
  run train a
  [ "${status}" -eq 1 ]
  change a "${T}/a_test.dart" true
  run train a
  [ "${status}" -eq 0 ]
}

@test "five branches: the one at fault is found by rerunning only the failed file" {
  local branch
  for branch in a b c d e; do change "${branch}" "${branch}.txt" "${branch}"; done
  change d "${T}/d_test.dart" false
  train_together a b c d e
  for branch in a b c e; do on_master "${branch}.txt"; done
  not_on_master d.txt
  [ "$(gates)" = 2 ]
  [ -z "$(grep '^rerun' "${LOG}" | grep -v 'rerun test/d_test.dart')" ]
  [ "$(reruns)" -le 7 ]
}

@test "of two branches that break only together, the later one leaves" {
  change a "${T}/pair_test.dart" '[ ! -e ../b.txt ]'
  change b b.txt b
  train_together a b
  on_master "${T}/pair_test.dart"
  not_on_master b.txt
  [[ "$(output_of b)" == *"EXIT=1" ]]
}

@test "two branches at fault for different files both leave" {
  change a "${T}/a_test.dart" false
  change b "${T}/b_test.dart" false
  change c c.txt c
  train_together a b c
  on_master c.txt
  [[ "$(output_of a)" == *"EXIT=1" ]]
  [[ "$(output_of b)" == *"EXIT=1" ]]
}

@test "a branch that holds the commits of the one at fault leaves with it" {
  change a "${T}/a_test.dart" false
  change b b.txt b
  git -C "${BATS_TEST_TMPDIR}/b" merge -q --no-edit a
  train_together a b
  not_on_master b.txt
  [[ "$(output_of b)" == *"holds the commits of a"*"EXIT=1" ]]
}

@test "a red master stops the run once, keeps every mark, and stops the branch that waits" {
  echo false >"${REPO}/${T}/base_test.dart"
  git -C "${REPO}" commit -qam red
  change a a.txt a
  change b b.txt b
  train_together a b
  [[ "$(output_of a)" == *"fails on master"*"EXIT=4" ]]
  [[ "$(output_of b)" == *"fails on master"*"EXIT=4" ]]
  [ "$(gates)" = 1 ]
  [ "$(marks)" = 2 ]
}

@test "a branch that mends a red master lands" {
  echo false >"${REPO}/${T}/base_test.dart"
  git -C "${REPO}" commit -qam red
  change a "${T}/base_test.dart" true
  run train a
  [ "${status}" -eq 0 ]
}

@test "a file that fails once is flaky: the gate runs again and the branch lands" {
  change a "${T}/a_test.dart" "[ -e '${BATS_TEST_TMPDIR}/ran' ] || { touch '${BATS_TEST_TMPDIR}/ran'; false; }"
  run train a
  [ "${status}" -eq 0 ]
  [[ "${output}" == *flaky* ]]
  [ "$(gates)" = 2 ]
}

@test "a gate that is red twice on what passes when run again stops" {
  # Fails in a gate, whose shell is the stub, and passes in a rerun.
  change a "${T}/a_test.dart" '! grep -q full_gate <(ps -o command= -p $PPID)'
  run train a
  [ "${status}" -eq 4 ]
  [ "$(gates)" = 2 ]
  [ "$(marks)" = 1 ]
}

@test "the failed files are read from a real gate's log, and a step with none is run again" {
  source "${REPO}/tools/gate_train.sh"
  cat >"${BATS_TEST_TMPDIR}/gate.log" <<'LOG'
full_gate: start: gate scripts
# full_gate: start: lint gate
# full_gate: done: lint gate: exit 1, 0s
full_gate: done: gate scripts: exit 1, 9s
full_gate: start: lint gate
full_gate: done: lint gate: exit 1, 608s
full_gate: start: elek media_actions
Failing tests:
  /a b/flutter_stratum_ui_media_actions/test/.bundle/shard_3.dart: x_test.dart a name
1 bundled test files failed; rerunning them alone
00:00 +0: /a b/flutter_stratum_ui_media_actions/test/y_test.dart: passes
Failing tests:
  /a b/flutter_stratum_ui_media_actions/test/x_test.dart: a name
elek: 1 failing test
  test/x_test.dart :: a name
    Expected: true
full_gate: done: elek media_actions: exit 1, 130s
full_gate: start: elek media
elek: 1 failing test
  test/z_test.dart :: a name
full_gate: done: elek media: exit 1, 90s
full_gate: start: elek flutter_stratum_ui
elek: 1 failing test
  test/src/a_test.dart :: a name
cpu_limit: test/src/slow_test.dart needs 130 s of CPU, over the limit of 120 s
full_gate: done: elek flutter_stratum_ui: exit 1, 81s
full_gate: start: elek flutter_stratum_ui
elek: the tests are red
cpu_limit: test/src/slow_test.dart needs 130 s of CPU, over the limit of 120 s
full_gate: done: elek flutter_stratum_ui: exit 1, 81s
full_gate: start: elek widgetbook
elek: build_runner rewrote these generated files; run 'dart run build_runner build -d' and commit them:
full_gate: done: elek widgetbook: exit 1, 81s
full_gate: start: test example
full_gate: done: test example: exit 0, 144s
LOG
  run failed_checks "${BATS_TEST_TMPDIR}/gate.log"
  [ "${output}" = $'step\tgate scripts\nstep\tlint gate\nfiles\tflutter_stratum_ui_media_actions\ttest/x_test.dart\nfiles\tflutter_stratum_ui_media\ttest/z_test.dart\ncpu\tflutter_stratum_ui\ttest/src/slow_test.dart\nfiles\tflutter_stratum_ui\ttest/src/a_test.dart\ncpu\tflutter_stratum_ui\ttest/src/slow_test.dart\nstep\telek flutter_stratum_ui\ngenerated\tapps/widgetbook' ]
}

# Commits a full_gate.sh with the steps <name> <command>... on <branch>. As the
# real one, it exits 3 when --only names a step it does not have.
gate_with_steps() {
  local branch="$1" script
  shift
  script='#!/usr/bin/env bash
echo "gate $*" >>"${LOG}"
only=""; [[ "${2:-}" == --only ]] && only="$3"; found=false; failed=0
step() {
  [[ -n "${only}" && "$1" != "${only}" ]] && return 0
  found=true; echo "full_gate: start: $1"; local s=0; bash -c "$2" || s=$?
  echo "full_gate: done: $1: exit ${s}, 1s"; [[ ${s} -eq 0 ]] || failed=1
}'
  while [[ $# -gt 0 ]]; do
    script+=$'\n'"step '$1' '$2'"
    shift 2
  done
  script+=$'\n[[ "${found}" == true ]] || exit 3\nexit "${failed}"'
  change "${branch}" tools/full_gate.sh "${script}"
}

@test "a branch that adds a failing gate step leaves, and the others land" {
  gate_with_steps seed old true
  git -C "${REPO}" merge -q --ff-only seed
  change a a.txt a
  gate_with_steps b old true new false
  change c c.txt c
  train_together a b c
  on_master a.txt
  on_master c.txt
  [[ "$(output_of b)" == *"step new"*"EXIT=1" ]]
}

@test "a file the run renames, one in an untracked folder, and one with a space block it before the gate" {
  change a new/a.txt a
  git -C "${BATS_TEST_TMPDIR}/a" mv shared.txt moved.txt
  echo x >"${BATS_TEST_TMPDIR}/a/a name.txt"
  git -C "${BATS_TEST_TMPDIR}/a" add -A
  git -C "${BATS_TEST_TMPDIR}/a" commit -qm more

  echo mine >"${REPO}/shared.txt"
  run train a
  [ "${status}" -eq 4 ]
  git -C "${REPO}" checkout -q shared.txt

  mkdir "${REPO}/new"
  echo mine >"${REPO}/new/a.txt"
  run train a
  [ "${status}" -eq 4 ]
  rm -r "${REPO}/new"

  echo mine >"${REPO}/a name.txt"
  run train a
  [ "${status}" -eq 4 ]
  [ "$(gates)" = 0 ]
}

@test "a git that cannot write stops the run and takes out nobody" {
  change a a.txt a
  change b b.txt b
  change c c.txt c
  hold_lock
  train_later a
  sleep 1.1
  train_later b
  sleep 1.1
  train_later c
  # As on a full disk.
  chmod -R a-w "${REPO}/.git/objects"
  release_lock
  wait
  chmod -R u+w "${REPO}/.git/objects"
  [ "$(marks)" = 3 ]
  [ "$(gates)" = 0 ]
  [[ "$(output_of b)" == *"EXIT=4" ]]
}

@test "one rerun that dies does not take out an innocent branch" {
  echo true >"${REPO}/${T}/old_test.dart"
  git -C "${REPO}" add -A
  git -C "${REPO}" commit -qm old
  change a a.txt a
  change b b.txt b
  # The first rerun at a merge without c dies.
  cat >"${HOME}/bin/flutter" <<STUB
#!/usr/bin/env bash
[[ "\$1" == test ]] || exit 0
shift 2
if [[ -e test/old_test.dart && ! -e '${BATS_TEST_TMPDIR}/died' && ! -e ../c.txt ]]; then touch '${BATS_TEST_TMPDIR}/died'; exit 137; fi
for f in "\$@"; do bash "\${f}" || exit 1; done
STUB
  change c c.txt c
  change c "${T}/old_test.dart" false
  train_together a b c
  on_master a.txt
  on_master b.txt
  not_on_master c.txt
  [ -e "${BATS_TEST_TMPDIR}/died" ]
}

@test "packages that cannot be resolved stop the run and take out nobody" {
  change a a.txt a
  change b "${T}/b_test.dart" false
  printf '#!/usr/bin/env bash\n[[ "$1" == test ]] && exit 1\n[[ "$(git rev-list --count HEAD)" -gt 3 ]]\n' >"${HOME}/bin/flutter"
  train_together a b
  [ "$(marks)" = 2 ]
  [[ "$(output_of a)" == *"checkout.log"*"EXIT=4" ]]
}

@test "a run worktree that a killed git left broken is made again" {
  change a a.txt a
  run train a
  change b b.txt b
  touch "${REPO}/.git/worktrees/gate-train/index.lock"
  run train b
  [ "${status}" -eq 0 ]
  change c c.txt c
  rm -rf "${REPO}/.worktrees/gate-train"
  run train c
  [ "${status}" -eq 0 ]
}

@test "a new commit that conflicts also takes back the older mark of its branch" {
  change a a.txt a
  change b shared.txt b
  hold_lock
  train_later a
  sleep 1.1
  train_later b
  change a shared.txt a
  run train a
  [ "${status}" -eq 3 ]
  release_lock
  wait
  not_on_master a.txt
  [ "$(git -C "${REPO}" show master:shared.txt)" = b ]
}

@test "the session learns which files failed, or which branch it conflicts with" {
  change a "${T}/a_test.dart" false
  run train a
  [[ "${lines[-1]}" == *"test/a_test.dart"* ]]
  change b shared.txt b
  hold_lock
  train_later b
  echo moved >"${REPO}/shared.txt"
  git -C "${REPO}" commit -qam moved
  release_lock
  wait
  [[ "$(output_of b)" == *"did not land"*"merge master into it"*"shared.txt"*"EXIT=1" ]]
}

@test "a branch whose worktree is gone while it waits still lands" {
  change a a.txt a
  hold_lock
  train_later a
  sleep 0.5
  git -C "${REPO}" worktree remove --force "${BATS_TEST_TMPDIR}/a"
  release_lock
  wait
  on_master a.txt
  [[ "$(output_of a)" == *"EXIT=0" ]]
}

@test "the reason kept for a deleted branch does not hide that of a branch below its name" {
  change a "${T}/a_test.dart" false
  run train a
  git -C "${REPO}" worktree remove --force "${BATS_TEST_TMPDIR}/a"
  git -C "${REPO}" branch -qD a
  change a/x "${T}/a_test.dart" false
  run train a/x
  [ "${status}" -eq 1 ]
  [[ "${output}" == *"did not land: it breaks the gate"* ]]
}

@test "a branch with a test file over the CPU limit leaves, and the others land" {
  # Tests pass; the limit script fails for a file that says it is slow.
  cat >"${REPO}/tools/test_cpu_limit.sh" <<'STUB'
#!/usr/bin/env bash
cd "$1"
shift 2
for f in "$@"; do [[ -e "${f}" ]] && grep -q slow "${f}" && exit 1; done
exit 0
STUB
  chmod +x "${REPO}/tools/test_cpu_limit.sh"
  perl -pi -e 's/^(  bash "\$\{f\}" .*)$/$1\n  grep -q slow "\${f}" \&\& { status=1; echo "cpu_limit: \${f} needs 130 s of CPU, over"; }/' "${REPO}/tools/full_gate.sh"
  git -C "${REPO}" add -A
  git -C "${REPO}" commit -qm limit
  change a a.txt a
  change b "${T}/b_test.dart" 'true # slow'
  change c c.txt c
  train_together a b c
  on_master a.txt
  on_master c.txt
  not_on_master "${T}/b_test.dart"
  [[ "$(output_of b)" == *"cpu flutter_stratum_ui test/b_test.dart"*"EXIT=1" ]]
}

@test "a branch that makes an unchanged test file slow leaves" {
  cp "${BATS_TEST_DIRNAME}/../test_cpu_limit.sh" "${REPO}/tools/"
  cat >"${HOME}/bin/flutter" <<'STUB'
#!/usr/bin/env bash
[[ "$1" == test ]] && echo "cpu time: $(cat speed)"
exit 0
STUB
  echo "1:00.00" >"${REPO}/flutter_stratum_ui/speed"
  perl -pi -e 's/^(  bash "\$\{f\}" .*)$/$1\n  grep -q ^9 speed \&\& { status=1; echo "cpu_limit: \${f} needs 540 s of CPU, over"; }/' "${REPO}/tools/full_gate.sh"
  git -C "${REPO}" add -A
  git -C "${REPO}" commit -qm limit
  change a a.txt a
  change b flutter_stratum_ui/speed "9:00.00"
  train_together a b
  on_master a.txt
  [[ "$(output_of b)" == *"cpu flutter_stratum_ui test/base_test.dart"*"EXIT=1" ]]
}
