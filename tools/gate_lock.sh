#!/usr/bin/env bash
# The lock that lets one full gate run on the machine at a time. Source it.

# Waits for the machine-wide gate lock, then holds it as <who> until the last
# process this shell started ends. A caller that already holds it sets
# GATE_LOCK_HELD=1. lockf locks the open descriptor, which each child inherits:
# `lockf <file> <command>` would free it as soon as lockf itself is killed.
# Where lockf does not exist, gates do not wait for each other.
take_gate_lock() {
  local who="$1" lock="${HOME}/.cache/flutter_stratum_ui/gate.lock"
  [[ -n "${GATE_LOCK_HELD:-}" ]] && return 0
  command -v lockf >/dev/null || return 0
  mkdir -p "$(dirname "${lock}")"
  exec 9>>"${lock}"
  if ! lockf -s -t 0 9; then
    echo "waiting for the gate that runs now: $(cat "${lock}")" >&2
    lockf -s 9
  fi
  echo "${who}, process $$, since $(date '+%F %H:%M')" >"${lock}"
  export GATE_LOCK_HELD=1
}
