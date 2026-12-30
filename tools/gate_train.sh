#!/usr/bin/env bash
# Lands this branch on local master through a full gate it shares with every
# other branch that is ready.
# Usage: tools/gate_train.sh, on the finished branch, with nothing uncommitted.
#
# It marks the branch's commit as ready, waits for the machine's gate lock, and
# then either finds its commit landed by another run, or runs one full gate over
# master plus every marked commit, oldest first. Green lands them all. Red finds
# the branch at fault by running only what failed, takes it out, and goes on.
# It never pushes.
#
# Exit codes: 0 landed; 1 taken out, for the printed reason; 2 bad usage; 3 the
# branch conflicts with one that is ready, and is not marked; 4 the run stopped
# for a reason outside the branches, and every mark is kept.
set -euo pipefail

# shellcheck source=tools/gate_lock.sh
source "$(dirname "${BASH_SOURCE[0]}")/gate_lock.sh"

# A ready mark is a ref <READY>/<UTC time>/<branch> on the commit to land.
# <OUT>/<branch>/reason and <STOP> hold their reason as a blob.
readonly READY=refs/gate/ready OUT=refs/gate/out STOP=refs/gate/stop
readonly EXIT_OUT=1 EXIT_USAGE=2 EXIT_CONFLICT=3 EXIT_STOPPED=4
# What full_gate.sh --only exits with when it has no step of that name.
readonly NO_SUCH_STEP=3
readonly MAX_FLAKY_RUNS=2

MAIN_DIR="" TRAIN_DIR="" LOG_DIR=""
# The first is master, each next one merges the mark of the same index.
CHAIN=() CHAIN_REFS=()
# Marks whose commit the chain already holds, and marks that conflict with it.
CONTAINED=() CONFLICTED=()
FLAKY_RUNS=0
FIRST_BAD=0

say() { echo "gate_train: $*" >&2; }

main() {
  if [[ $# -ne 0 ]]; then
    say "usage: tools/gate_train.sh, on the branch to land"
    return "${EXIT_USAGE}"
  fi
  local branch commit stamp
  if ! branch="$(git symbolic-ref --short -q HEAD)" || [[ "${branch}" == master ]]; then
    say "run it on the branch to land, not on master or a detached commit"
    return "${EXIT_USAGE}"
  fi
  if [[ -n "$(git status --porcelain)" ]]; then
    say "the gate tests commits: commit or remove these first"
    git status --short >&2
    return "${EXIT_USAGE}"
  fi
  commit="$(git rev-parse HEAD)"
  stamp="$(date -u +%Y%m%dT%H%M%SZ)"
  MAIN_DIR="$(git worktree list --porcelain | sed -n '1s/^worktree //p')"
  TRAIN_DIR="${MAIN_DIR}/.worktrees/gate-train"

  mark "${branch}" "${commit}" "${stamp}" || return
  # The session may remove its own worktree while this process waits.
  cd "${MAIN_DIR}"
  take_gate_lock "gate_train.sh for ${branch}"
  drive "${branch}" "${commit}" "${stamp}"
}

# --- Marks ---

ready_refs() { git for-each-ref --sort=refname --format='%(refname)' "${READY}"; }

# Prints the branch of <ready ref>.
branch_of() {
  local rest="${1#"${READY}"/}"
  echo "${rest#*/}"
}

# Prints the ready ref of <branch>, if any.
mark_of() {
  local ref
  while IFS= read -r ref; do
    [[ -n "${ref}" && "$(branch_of "${ref}")" == "$1" ]] && echo "${ref}"
  done < <(ready_refs)
  return 0
}

write_reason() { git update-ref "$1" "$(git hash-object -w --stdin <<<"$2")"; }

# Marks <commit> of <branch> as ready at <stamp>, in place of an older mark of
# the branch, unless it conflicts with master or a branch that is ready.
mark() {
  local branch="$1" commit="$2" stamp="$3" ref others=()
  while IFS= read -r ref; do
    [[ -n "${ref}" && "$(branch_of "${ref}")" != "${branch}" ]] && others+=("${ref}")
  done < <(ready_refs)
  build_chain "${others[@]}"
  for ref in $(mark_of "${branch}"); do
    git update-ref -d "${ref}"
  done
  local status=0
  merge_tree "${CHAIN[-1]}" "${commit}" >/dev/null || status=$?
  if [[ "${status}" -eq 1 ]]; then
    say "${branch} conflicts, so no commit of it is marked as ready:"
    describe_conflicts "${commit}" "${others[@]}" >&2
    return "${EXIT_CONFLICT}"
  fi
  if [[ "${status}" -ne 0 ]] ||
    ! git update-ref "${READY}/${stamp}/${branch}" "${commit}"; then
    say "git failed, so ${branch} is not marked as ready"
    return "${EXIT_STOPPED}"
  fi
  git update-ref -d "${OUT}/${branch}/reason"
  say "${branch} is ready at ${commit:0:9}"
}

# Prints what <commit> conflicts with, of master and the <ready refs>, and the
# files.
describe_conflicts() {
  local commit="$1" ref files found=false
  shift
  for ref in refs/heads/master "$@"; do
    files="$(conflict_files "${ref}" "${commit}")"
    [[ -z "${files}" ]] && continue
    found=true
    if [[ "${ref}" == refs/heads/master ]]; then
      echo "merge master into it, then run this again. Files:"
    else
      echo "merge $(git rev-parse --short "${ref}") of $(branch_of "${ref}") into it, then run this again. Files:"
    fi
    echo "${files}"
  done
  if [[ "${found}" == false ]]; then
    echo "merge every ready branch into it, then run this again:"
    for ref in "$@"; do
      echo "  $(git rev-parse --short "${ref}") of $(branch_of "${ref}")"
    done
  fi
}

# Keeps <reason> for the session of the mark <ref>, then removes the mark.
take_out() {
  say "$(branch_of "$1") leaves the run: $2"
  write_reason "${OUT}/$(branch_of "$1")/reason" "$2" || git_failed
  git update-ref -d "$1"
}

# --- The chain of merges ---

# Prints the merge of <a> and <b> as a tree. Exits 1 on a conflict, and more when
# git could not tell.
merge_tree() {
  local listing status=0
  listing="$(git --attr-source="$1" merge-tree --write-tree --no-messages "$1" "$2")" || status=$?
  [[ -n "${listing}" ]] || return 128
  echo "${listing%%$'\n'*}"
  return "${status}"
}

conflict_files() {
  local listing
  listing="$(git --attr-source="$1" merge-tree --write-tree --name-only --no-messages "$1" "$2")" && return 0
  tail -n +2 <<<"${listing}"
}

is_ancestor() { git merge-base --is-ancestor "$1" "$2"; }

# Merges the commit of each <ready ref> onto master, in memory. Skips a mark its
# session removed meanwhile.
build_chain() {
  local ref commit tip tree status
  tip="$(git rev-parse refs/heads/master)" || git_failed
  CHAIN=("${tip}")
  CHAIN_REFS=("")
  CONTAINED=()
  CONFLICTED=()
  for ref in "$@"; do
    commit="$(git rev-parse -q --verify "${ref}")" || continue
    tip="${CHAIN[-1]}"
    if is_ancestor "${commit}" "${tip}"; then
      CONTAINED+=("${ref}")
      continue
    fi
    status=0
    tree="$(merge_tree "${tip}" "${commit}")" || status=$?
    case "${status}" in
      0)
        commit="$(git commit-tree "${tree}" -p "${tip}" -p "${commit}" \
          -m "Merge branch '$(branch_of "${ref}")'")" || git_failed
        CHAIN+=("${commit}")
        CHAIN_REFS+=("${ref}")
        ;;
      1) CONFLICTED+=("${ref}") ;;
      *) git_failed ;;
    esac
  done
}

# Ends the script when git itself fails, as on a full disk: what it would say of
# a branch from there on is not true. Every mark stays.
git_failed() {
  stop_run "a git command failed; see the lines above" || exit
}

# --- The run ---

# Runs shared gates until <commit> of <branch>, marked at <stamp>, has landed,
# is taken out, or a run stops.
drive() {
  local branch="$1" commit="$2" stamp="$3" stopped refs=()
  while true; do
    if is_ancestor "${commit}" refs/heads/master; then
      delete_marks "${READY}/${stamp}/${branch}"
      say "${branch} is on local master"
      return 0
    fi
    if ! git rev-parse -q --verify "${READY}/${stamp}/${branch}" >/dev/null; then
      say "${branch} did not land: $(git cat-file -p "${OUT}/${branch}/reason" 2>/dev/null || echo 'its mark was removed')"
      return "${EXIT_OUT}"
    fi
    # A run that stopped while this one waited would stop here again.
    stopped="$(git cat-file -p "${STOP}" 2>/dev/null || true)"
    if [[ -n "${stopped}" && ! "${stopped%%$'\n'*}" < "${stamp}" ]]; then
      say "the last run stopped: ${stopped#*$'\n'}"
      return "${EXIT_STOPPED}"
    fi
    mapfile -t refs < <(ready_refs)
    run_train "${refs[@]}" || return
  done
}

# Runs one gate over <ready refs>, then lands them or finds the one at fault.
run_train() {
  local ref status=0
  build_chain "$@"
  for ref in "${CONFLICTED[@]}"; do
    take_out "${ref}" "it conflicts: $(describe_conflicts "$(git rev-parse "${ref}")" "${CHAIN_REFS[@]:1}")"
  done
  if [[ ${#CHAIN[@]} -eq 1 ]]; then
    delete_marks "${CONTAINED[@]}"
    return 0
  fi
  check_main_checkout || return
  LOG_DIR="${MAIN_DIR}/tmp/gate-train/$(date +%Y%m%dT%H%M%S)-$$"
  mkdir -p "${LOG_DIR}"
  say "one gate for $((${#CHAIN[@]} - 1)): $(for ref in "${CHAIN_REFS[@]:1}"; do echo -n "$(branch_of "${ref}") "; done)"
  say "log: ${LOG_DIR}/gate.log"
  checkout_at "${CHAIN[-1]}"
  (cd "${TRAIN_DIR}" && tools/full_gate.sh --no-pub) >"${LOG_DIR}/gate.log" 2>&1 || status=$?
  if [[ "${status}" -eq 0 ]]; then
    land
  else
    blame "${LOG_DIR}/gate.log"
  fi
}

# Fails when the main checkout could not take the run's changes.
check_main_checkout() {
  if [[ "$(git -C "${MAIN_DIR}" symbolic-ref --short -q HEAD)" != master ]]; then
    stop_run "${MAIN_DIR} is not on master"
    return
  fi
  local blocked
  blocked="$(comm -12 \
    <(git diff --name-only --no-renames -z "${CHAIN[0]}" "${CHAIN[-1]}" | tr '\0' '\n' | sort) \
    <(git -C "${MAIN_DIR}" status --porcelain --no-renames -uall -z | tr '\0' '\n' | cut -c4- | sort))"
  [[ -z "${blocked}" ]] && return 0
  stop_run "uncommitted changes in ${MAIN_DIR} are in the way of: ${blocked//$'\n'/, }"
}

# Puts the run's own worktree at <commit>, clean, with its packages resolved.
# Ends the script when it cannot: that is no branch's fault.
checkout_at() {
  if ! reset_worktree "$1" >>"${LOG_DIR}/checkout.log" 2>&1; then
    # A git that was killed leaves its lock behind. Only the process that holds
    # the gate lock uses this worktree, so it can be made again.
    remake_worktree "$1" >>"${LOG_DIR}/checkout.log" 2>&1 || checkout_failed
  fi
  pub_get "${TRAIN_DIR}"
}

reset_worktree() {
  [[ -e "${TRAIN_DIR}/.git" ]] &&
    git -C "${TRAIN_DIR}" checkout --force --detach "$1" &&
    git -C "${TRAIN_DIR}" clean -fd
}

remake_worktree() {
  git worktree remove --force --force "${TRAIN_DIR}" || rm -rf "${TRAIN_DIR}"
  git worktree prune
  git worktree add --detach "${TRAIN_DIR}" "$1"
}

pub_get() {
  (cd "$1" && { flutter pub get || flutter pub get --offline; }) \
    >>"${LOG_DIR}/checkout.log" 2>&1 || checkout_failed
}

checkout_failed() {
  stop_run "the run's worktree ${TRAIN_DIR} could not be prepared; see ${LOG_DIR}/checkout.log" || exit
}

# Fast-forwards local master to the gated chain, unless master moved meanwhile:
# the next turn of the loop then gates the marks on the new master.
land() {
  if [[ "$(git rev-parse refs/heads/master)" != "${CHAIN[0]}" ]]; then
    say "master moved during the gate; gating again on top of it"
    return 0
  fi
  check_main_checkout || return
  if ! git -C "${MAIN_DIR}" merge --ff-only --quiet "${CHAIN[-1]}"; then
    stop_run "git could not fast-forward master in ${MAIN_DIR}"
    return
  fi
  delete_marks "${CHAIN_REFS[@]:1}" "${CONTAINED[@]}"
}

delete_marks() {
  local ref
  for ref in "$@"; do
    git update-ref -d "${ref}"
  done
}

# Keeps every mark, and tells each process that waits why the run stopped.
stop_run() {
  say "stopped: $1"
  write_reason "${STOP}" "$(date -u +%Y%m%dT%H%M%SZ)"$'\n'"$1" || true
  return "${EXIT_STOPPED}"
}

# --- A red run ---

# Takes the branches at fault for the red gate of <log> out of the run, by
# running only what failed on the merges of the chain. The next turn of the loop
# gates the rest; elek skips each file that passed on the same inputs.
blame() {
  local checks=() left=() bad ref failed
  mapfile -t checks < <(failed_checks "$1")
  if [[ ${#checks[@]} -eq 0 ]]; then
    stop_run "the gate failed outside its steps; see $1"
    return
  fi
  failed="$(printf '%s; ' "${checks[@]//$'\t'/ }")"
  say "red: ${failed}"

  if check_at "${CHAIN[-1]}" "${checks[@]}"; then
    gate_again "${failed}" "$1"
    return
  fi
  while true; do
    first_bad "${checks[@]}"
    bad="${FIRST_BAD}"
    if [[ "${bad}" -eq 0 ]]; then
      stop_run "it fails on master without any of the branches: ${failed}see $1"
      return
    fi
    # One rerun that dies would accuse the wrong branch: ask both sides again.
    if check_at "${CHAIN[bad]}" "${checks[@]}" || ! check_at "${CHAIN[bad - 1]}" "${checks[@]}"; then
      gate_again "${failed}" "$1"
      return
    fi
    take_out_with_dependents "${CHAIN_REFS[bad]}" "it breaks the gate: ${failed}see $1"
    left=()
    for ref in "${CHAIN_REFS[@]:1}" "${CONTAINED[@]}"; do
      git rev-parse -q --verify "${ref}" >/dev/null && left+=("${ref}")
    done
    mapfile -t left < <(printf '%s\n' "${left[@]}" | sort)
    [[ -z "${left[0]:-}" ]] && return 0
    build_chain "${left[@]}"
    [[ ${#CHAIN[@]} -eq 1 ]] && return 0
    check_at "${CHAIN[-1]}" "${checks[@]}" && return 0
  done
}

# Lets the loop gate the same marks again after <failed> gave two answers on the
# same commit, or stops the run when that happened before.
gate_again() {
  FLAKY_RUNS=$((FLAKY_RUNS + 1))
  if [[ "${FLAKY_RUNS}" -ge "${MAX_FLAKY_RUNS}" ]]; then
    stop_run "the gate is flaky, ${FLAKY_RUNS} times now: $1see $2"
    return
  fi
  say "flaky, since it both failed and passed on one commit; gating again"
}

# Prints a check for each failed step of <log>, its fields split by tabs:
# "files <package dir> <test file>..." when the step names the files that
# failed, "generated <package dir>" when it names stale generated files, "cpu
# <package dir> <test file>..." when it names files over the CPU limit, else
# "step <name>".
failed_checks() {
  awk '
    function flush_step(   dir) {
      dir = substr(step, 6)
      if (dir == "media_actions") dir = "flutter_stratum_ui_media_actions"
      if (dir == "media") dir = "flutter_stratum_ui_media"
      if (dir == "widgetbook") dir = "apps/widgetbook"
      if (over != "") print "cpu\t" dir over
      if (step ~ /^elek / && files != "") print "files\t" dir files
      else if (step ~ /^elek / && generated) print "generated\t" dir
      else if (over == "" || red) print "step\t" step
    }
    # Only at the start of a line: bats prints the output of a failed test of
    # full_gate.sh behind a "# ".
    /^full_gate: start: / {
      step = $0; sub(/^full_gate: start: /, "", step)
      files = ""; over = ""; red = 0; generated = 0; listed = 0; split("", seen)
      next
    }
    /^full_gate: done: / { if ($0 !~ /: exit 0, [0-9]+s$/) flush_step(); step = ""; next }
    /^elek: build_runner rewrote/ { generated = 1 }
    /^elek: the tests are red$/ { red = 1 }
    /^cpu_limit: test\/.*_test\.dart / {
      file = $0; sub(/^cpu_limit: /, "", file); sub(/_test\.dart .*/, "_test.dart", file)
      over = over "\t" file
    }
    # The list of flutter test: up to five lines, each indented by two spaces.
    /Failing tests:/ { listed = 1; next }
    listed && !/^  / { listed = 0 }
    /^  test\/.*_test\.dart :: / || (listed && /^  [^:]*_test\.dart: /) {
      file = $0
      sub(/_test\.dart.*/, "_test.dart", file)
      sub(/^ */, "", file); sub(/^.*\/test\//, "test/", file)
      if (!(file in seen)) { seen[file] = 1; files = files "\t" file }
    }
  ' "$1"
}

# Sets FIRST_BAD to the index of the first merge of the chain that fails a
# <check>, or to 0 when master itself does. The last merge is known to fail.
first_bad() {
  local good=0 bad=$((${#CHAIN[@]} - 1)) middle
  while [[ $((bad - good)) -gt 1 ]]; do
    middle=$(((good + bad) / 2))
    if check_at "${CHAIN[middle]}" "$@"; then good="${middle}"; else bad="${middle}"; fi
  done
  if [[ "${good}" -eq 0 ]] && ! check_at "${CHAIN[0]}" "$@"; then bad=0; fi
  FIRST_BAD="${bad}"
}

# Whether <commit> passes each <check>. A test file or a step the commit does not
# have yet passes there.
check_at() {
  local commit="$1" check dir
  shift
  say "running what failed at ${commit:0:9}"
  checkout_at "${commit}"
  for check in "$@"; do
    # The catalog has packages of its own.
    IFS=$'\t' read -r _ dir _ <<<"${check}"
    [[ "${check}" == @(files|cpu)* && -e "${TRAIN_DIR}/${dir}/pubspec.lock" ]] && pub_get "${TRAIN_DIR}/${dir}"
    run_check "${check}" >>"${LOG_DIR}/blame-${commit:0:9}.log" 2>&1 || return 1
  done
}

run_check() {
  local fields=() file files=() status=0
  IFS=$'\t' read -r -a fields <<<"$1"
  case "${fields[0]}" in
    step)
      (cd "${TRAIN_DIR}" && tools/full_gate.sh --no-pub --only "${fields[1]}") || status=$?
      [[ "${status}" -eq 0 || "${status}" -eq "${NO_SUCH_STEP}" ]]
      ;;
    generated) (cd "${TRAIN_DIR}" && tools/elek_gate.sh "${fields[1]}" --generated-only) ;;
    cpu)
      [[ -e "${TRAIN_DIR}/tools/test_cpu_limit.sh" ]] || return 0
      # A store of its own: what passed at another merge may be slow at this one.
      (cd "${TRAIN_DIR}" && tools/test_cpu_limit.sh "${fields[1]}" "$(mktemp -d "${LOG_DIR}/cpu.XXXXXX")" "${fields[@]:2}")
      ;;
    files)
      for file in "${fields[@]:2}"; do
        [[ -e "${TRAIN_DIR}/${fields[1]}/${file}" ]] && files+=("${file}")
      done
      [[ ${#files[@]} -eq 0 ]] && return 0
      (cd "${TRAIN_DIR}/${fields[1]}" && flutter test --no-pub "${files[@]}")
      ;;
  esac
}

# Takes out <ref> for <reason>, and each mark of the run that holds its commit.
take_out_with_dependents() {
  local bad="$1" commit ref
  commit="$(git rev-parse "${bad}")"
  for ref in "${CHAIN_REFS[@]:1}" "${CONTAINED[@]}"; do
    [[ "${ref}" == "${bad}" ]] && continue
    git rev-parse -q --verify "${ref}" >/dev/null || continue
    is_ancestor "${commit}" "${ref}" || continue
    take_out "${ref}" "it holds the commits of $(branch_of "${bad}"), which breaks the gate"
  done
  take_out "${bad}" "$2"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
