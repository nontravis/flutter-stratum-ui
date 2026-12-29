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

# A ready mark is a ref <READY>/<UTC time>/<branch> on the commit to land. The
# other two refs hold their reason as a blob.
readonly READY=refs/gate/ready OUT=refs/gate/out STOP=refs/gate/stop
readonly EXIT_OUT=1 EXIT_USAGE=2 EXIT_CONFLICT=3 EXIT_STOPPED=4
readonly MAX_FLAKY_RUNS=2

MAIN_DIR="" TRAIN_DIR="" LOG_DIR=""
# The first is master, each next one merges the mark of the same index.
CHAIN=() CHAIN_REFS=()
# Marks whose commit the chain already holds, and marks that conflict with it.
CONTAINED=() CONFLICTED=()
FLAKY_RUNS=0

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
  local tree
  if ! tree="$(merge_tree "${CHAIN[-1]}" "${commit}")"; then
    say "${branch} conflicts, so it is not marked as ready:"
    name_conflicts "${commit}" "${others[@]}"
    return "${EXIT_CONFLICT}"
  fi
  for ref in $(mark_of "${branch}"); do
    git update-ref -d "${ref}"
  done
  git update-ref -d "${OUT}/${branch}"
  git update-ref "${READY}/${stamp}/${branch}" "${commit}"
  say "${branch} is ready at ${commit:0:9}"
}

# Prints what <commit> conflicts with: master, or each of the <ready refs>.
name_conflicts() {
  local commit="$1" ref files found=false
  shift
  for ref in refs/heads/master "$@"; do
    files="$(conflict_files "${ref}" "${commit}")"
    [[ -z "${files}" ]] && continue
    found=true
    if [[ "${ref}" == refs/heads/master ]]; then
      say "merge master into it, then run this again. Files:"
    else
      say "merge $(git rev-parse --short "${ref}") of $(branch_of "${ref}") into it, then run this again. Files:"
    fi
    echo "${files}" >&2
  done
  if [[ "${found}" == false ]]; then
    say "merge every ready branch into it, then run this again:"
    for ref in "$@"; do
      say "  $(git rev-parse --short "${ref}") of $(branch_of "${ref}")"
    done
  fi
}

# Removes the mark <ref> and keeps <reason> for its session.
take_out() {
  say "$(branch_of "$1") leaves the run: $2"
  write_reason "${OUT}/$(branch_of "$1")" "$2"
  git update-ref -d "$1"
}

# --- The chain of merges ---

# Prints the merge of <a> and <b> as a tree; fails on a conflict.
merge_tree() {
  git --attr-source="$1" merge-tree --write-tree --no-messages "$1" "$2" | head -1
}

conflict_files() {
  local listing
  listing="$(git --attr-source="$1" merge-tree --write-tree --name-only --no-messages "$1" "$2")" && return 0
  tail -n +2 <<<"${listing}"
}

is_ancestor() { git merge-base --is-ancestor "$1" "$2"; }

# Merges the commit of each <ready ref> onto master, in memory.
build_chain() {
  CHAIN=("$(git rev-parse refs/heads/master)")
  CHAIN_REFS=("")
  CONTAINED=()
  CONFLICTED=()
  local ref commit tip tree
  for ref in "$@"; do
    commit="$(git rev-parse "${ref}")"
    tip="${CHAIN[-1]}"
    if is_ancestor "${commit}" "${tip}"; then
      CONTAINED+=("${ref}")
    elif tree="$(merge_tree "${tip}" "${commit}")"; then
      CHAIN+=("$(git commit-tree "${tree}" -p "${tip}" -p "${commit}" \
        -m "Merge branch '$(branch_of "${ref}")'")")
      CHAIN_REFS+=("${ref}")
    else
      CONFLICTED+=("${ref}")
    fi
  done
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
      say "${branch} did not land: $(git cat-file -p "${OUT}/${branch}" 2>/dev/null || echo 'its mark was removed')"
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
    take_out "${ref}" "it conflicts with master or a branch marked before it; merge those and run this again"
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
  checkout_at "${CHAIN[-1]}" || {
    stop_run "the run's worktree ${TRAIN_DIR} could not be prepared; see ${LOG_DIR}/checkout.log"
    return
  }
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
    <(git diff --name-only "${CHAIN[0]}" "${CHAIN[-1]}" | sort) \
    <(git -C "${MAIN_DIR}" status --porcelain --no-renames | cut -c4- | sort))"
  [[ -z "${blocked}" ]] && return 0
  stop_run "uncommitted changes in ${MAIN_DIR} are in the way of: ${blocked//$'\n'/, }"
}

# Puts the run's own worktree at <commit>, clean, with its packages resolved.
checkout_at() {
  {
    [[ -e "${TRAIN_DIR}/.git" ]] || git worktree add --detach "${TRAIN_DIR}" "$1"
    git -C "${TRAIN_DIR}" checkout --force --detach "$1" &&
      git -C "${TRAIN_DIR}" clean -fd &&
      pub_get "${TRAIN_DIR}"
  } >>"${LOG_DIR}/checkout.log" 2>&1
}

pub_get() { (cd "$1" && { flutter pub get || flutter pub get --offline; }); }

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

# Red gate: TASK 3.
blame() { stop_run "the gate is red; see $1"; }

# Keeps every mark, and tells each process that waits why the run stopped.
stop_run() {
  say "stopped: $1"
  write_reason "${STOP}" "$(date -u +%Y%m%dT%H%M%SZ)"$'\n'"$1"
  return "${EXIT_STOPPED}"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
