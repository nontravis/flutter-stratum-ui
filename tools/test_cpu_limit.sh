#!/usr/bin/env bash
# Fails when a test file of a package needs more than LIMIT seconds of CPU, and
# names it. Split such a file, or find what its seconds go to.
# Usage: tools/test_cpu_limit.sh <package dir> <elek store> [<test file>...]
#
# <test file> is relative to <package dir>. With none, it checks the files that
# elek recorded as long. The recorded time is no measure by itself: on a busy
# machine it was up to 9 times the CPU time. So each such file runs once more,
# alone, and only its CPU counts. A file that passed is not run again until it or
# a test helper it imports changes, so one that only a change under lib/ made
# slow is not seen.
set -euo pipefail

# Twice the heaviest file of 2026-12-30, since load adds up to 70% of CPU time.
readonly LIMIT="${TEST_CPU_LIMIT:-120}"
# elek's recorded time was never under 0.9 of the CPU time.
readonly RECORDED_SHARE=0.8

main() {
  if [[ $# -lt 2 ]]; then
    echo "usage: test_cpu_limit.sh <package dir> <elek store> [<test file>...]" >&2
    return 2
  fi
  local store
  store="$(cd "$2" && pwd)"
  cd "$1"
  shift 2
  # What a killed run left behind: elek would run it as a test.
  find test -name 'cpu_limit_*_test.dart' -delete
  local files=("$@") file list
  if [[ $# -eq 0 ]]; then
    list="$(long_files "${store}")"
    mapfile -t files < <(printf '%s' "${list}")
  fi
  mkdir -p "${store}/cpu-limit"

  local status=0 passed measured seconds
  for file in "${files[@]}"; do
    [[ -e "${file}" ]] || continue
    passed="${store}/cpu-limit/$(digest "${file}")"
    [[ -e "${passed}" ]] && continue
    measured=true
    seconds="$(cpu_seconds "${file}")" || measured=false
    if [[ -z "${seconds}" ]]; then
      echo "cpu_limit: ${file} could not be measured" >&2
      status=1
    elif [[ "${seconds}" -gt "${LIMIT}" ]]; then
      echo "cpu_limit: ${file} needs ${seconds} s of CPU, over the limit of ${LIMIT} s" >&2
      status=1
    elif [[ "${measured}" == true ]]; then
      echo "${file} ${seconds} s" >"${passed}"
    fi
  done
  return "${status}"
}

# Prints the test files that elek recorded as long in <store>.
long_files() {
  [[ -e "$1/durations.json" ]] || return 0
  jq -r --argjson least "$(jq -n "${LIMIT} * ${RECORDED_SHARE} * 1000")" \
    'to_entries[] | select(.value > $least) | "test/" + .key' "$1/durations.json"
}

# Prints a digest of <test file>, the files it imports by a relative path, theirs
# in turn, and the limit.
digest() {
  local queue=("$1") i path target
  local -A seen=(["$1"]=1)
  for ((i = 0; i < ${#queue[@]}; i++)); do
    while IFS= read -r path; do
      target="$(realpath -q "$(dirname "${queue[i]}")/${path}")" || continue
      [[ -n "${seen[${target}]:-}" ]] && continue
      seen["${target}"]=1
      queue+=("${target}")
    done < <(sed -nE "s/^(import|export|part) '([^':]+)'.*/\\2/p" "${queue[i]}")
  done
  { echo "$1 ${LIMIT}"; cat "${queue[@]}"; } | shasum | cut -c1-40
}

# Runs <test file> alone and prints the CPU seconds of its test process, or
# nothing when it did not get to its end. Fails when a test does: a file that
# stops early needs less.
cpu_seconds() {
  local file="$1" wrapper
  # Beside the file, so that it runs under the same flutter_test_config.dart.
  wrapper="$(dirname "${file}")/cpu_limit_$(basename "${file}")"
  # shellcheck disable=SC2064
  trap "rm -f '${wrapper}'" EXIT
  trap 'exit 1' HUP INT TERM
  cat >"${wrapper}" <<DART
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '$(basename "${file}")' as measured;

void main() {
  tearDownAll(() {
    final time = Process.runSync('ps', ['-o', 'time=', '-p', '\$pid']).stdout;
    // ignore: avoid_print
    print('cpu time: \${(time as String).trim()}');
  });
  measured.main();
}
DART
  flutter test --no-pub "${wrapper}" 2>&1 |
    sed -n 's/.*cpu time: \([0-9:.]*\).*/\1/p' | tail -1 |
    awk -F: '{ s = 0; for (i = 1; i <= NF; i++) s = s * 60 + $i; printf "%d\n", s }'
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
