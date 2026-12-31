#!/usr/bin/env bash
# Runs one package's tests through elek's result cache.
# Usage: tools/elek_gate.sh <package dir> [--no-cache | --generated-only]
# --generated-only checks the committed generated files and runs no test.
# <package dir> is `flutter_stratum_ui`, `flutter_stratum_ui_media_actions`, `flutter_stratum_ui_media`, or
# `apps/widgetbook`, relative to the working directory.
set -euo pipefail

readonly SHARDS=6
readonly CACHE_ROOT="${HOME}/.cache/flutter_stratum_ui/elek"

main() {
  local usage="usage: elek_gate.sh <package dir> [--no-cache | --generated-only]"
  local package_dir="${1:?${usage}}"
  local no_cache=false generated_only=false
  case "$#:${2:-}" in
    1:) ;;
    2:--no-cache) no_cache=true ;;
    2:--generated-only) generated_only=true ;;
    *)
      echo "${usage}" >&2
      return 2
      ;;
  esac

  local script_dir root
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  root="$(dirname "${script_dir}")"
  package_dir="$(cd "${package_dir}" && pwd)"

  local name prefix outside_inputs=()
  if [[ "${package_dir}" == "${root}/flutter_stratum_ui" ]]; then
    name=main
    prefix="flutter_stratum_ui/"
  elif [[ "${package_dir}" == "${root}/flutter_stratum_ui_media_actions" ]]; then
    name=media_actions
    prefix="flutter_stratum_ui_media_actions/"
    # Read by its viewer tests from the main package, and the faces one measures a label in from an app; elek
    # fingerprints none of them.
    outside_inputs=(../flutter_stratum_ui/assets/themes/default/theme.yaml
      ../apps/test_perf/assets/google_fonts/inter/Inter-Regular.ttf
      ../apps/test_perf/assets/google_fonts/inter/Inter-SemiBold.ttf)
  elif [[ "${package_dir}" == "${root}/flutter_stratum_ui_media" ]]; then
    name=media
    prefix="flutter_stratum_ui_media/"
    # Read by its player tests from the main package; elek does not fingerprint it.
    outside_inputs=(../flutter_stratum_ui/assets/themes/default/theme.yaml)
  elif [[ "${package_dir}" == "${root}/apps/widgetbook" ]]; then
    name=widgetbook
    prefix="apps/widgetbook/"
    # Read by its catalog tests from the package, and the faces they measure in; elek fingerprints none of them.
    outside_inputs=(../../flutter_stratum_ui/assets/themes/default/theme.yaml ../../flutter_stratum_ui/pubspec.yaml
      ../../flutter_stratum_ui/test/fixtures/fonts/InterVariable.ttf
      ../example/assets/google_fonts/inter/Inter-Regular.ttf
      ../example/assets/google_fonts/inter/Inter-SemiBold.ttf
      ../example/assets/google_fonts/kanit/Kanit-Regular.ttf
      ../example/assets/google_fonts/kanit/Kanit-SemiBold.ttf)
  else
    echo "elek: unknown package dir ${package_dir}" >&2
    return 2
  fi
  cd "${package_dir}"
  # The media actions and media packages generate no file and have no build_runner.
  [[ "${name}" == media_actions || "${name}" == media ]] || check_generated_files || return 1
  [[ "${generated_only}" == true ]] && return 0

  # elek fingerprints neither outside input, so the store is keyed by their digest: a green marker made under
  # other contents can never be reused, and checkouts that differ there do not share or invalidate each other.
  local store="${CACHE_ROOT}/${name}"
  if [[ ${#outside_inputs[@]} -gt 0 ]]; then
    store="${store}-$(shasum "${outside_inputs[@]}" | shasum | cut -c1-12)"
  fi
  mkdir -p "${store}"

  if [[ "${no_cache}" == true ]]; then
    local no_cache_status=0
    dart run elek --no-cache --shards "${SHARDS}" --store "${store}" || no_cache_status=$?
    rm -rf "${store}/cpu-limit"
    check_cpu_limit "${script_dir}" "${name}" "${store}" || no_cache_status=$?
    return "${no_cache_status}"
  fi

  local list="${root}/tools/elek_always_run.txt"
  if [[ ! -r "${list}" ]]; then
    echo "elek: cannot read ${list}" >&2
    return 1
  fi
  check_always_run_list "${list}" || return 1
  local always_run=()
  local file
  while IFS= read -r file; do
    always_run+=("${file}")
  done < <(always_run_files "${list}" "${prefix}")

  local dry_run pending
  dry_run="$(dart run elek --dry-run --store "${store}")"
  pending="$(pending_count "${dry_run}")"
  if [[ "${pending}" == 0 && ${#always_run[@]} -eq 0 ]]; then
    echo "elek: all cached, nothing to run"
    check_cpu_limit "${script_dir}" "${name}" "${store}"
    return
  fi

  local status=0
  if [[ "${pending}" != 0 ]]; then
    dart run elek --shards "${SHARDS}" --store "${store}" || status=$?
  fi
  # A listed file elek just ran already ran on this tree's inputs.
  local not_run=()
  if [[ ${#always_run[@]} -gt 0 ]]; then
    while IFS= read -r file; do
      not_run+=("${file}")
    done < <(not_pending "${dry_run}" "${always_run[@]}")
  fi
  if [[ ${#not_run[@]} -gt 0 ]]; then
    flutter test --no-pub "${not_run[@]}" || status=$?
  fi
  # Tells this failure from one of the limit.
  [[ "${status}" -eq 0 ]] || echo "elek: the tests are red"
  check_cpu_limit "${script_dir}" "${name}" "${store}" || status=$?
  return "${status}"
}

# Fails when a test file of the package in the working directory is over the CPU limit. The catalog is left out:
# its render files each open a whole section, and grow with it.
check_cpu_limit() {
  local script_dir="$1" name="$2" store="$3"
  [[ "${name}" == widgetbook ]] || "${script_dir}/test_cpu_limit.sh" . "${store}"
}

# Fails naming each generated file a fresh build_runner build changes, adds, or removes, so a stale committed
# output fails the gate. It compares file digests, not git state, so a dirty working tree still checks.
check_generated_files() {
  local before after
  before="$(generated_digests)"
  if ! dart run build_runner build -d >/dev/null; then
    echo "elek: build_runner build failed" >&2
    return 1
  fi
  after="$(generated_digests)"
  [[ "${before}" == "${after}" ]] && return 0
  echo "elek: build_runner rewrote these generated files; run 'dart run build_runner build -d' and commit them:" >&2
  diff <(echo "${before}") <(echo "${after}") | sed -n 's/^[<>] [0-9a-f]*  /  /p' | sort -u >&2
  return 1
}

generated_digests() {
  find lib test -type f \( -name '*.g.dart' -o -name '*.freezed.dart' \) -print0 | LC_ALL=C sort -z | xargs -0 shasum
}

# Fails naming the first listed path that starts with no package prefix, which would otherwise never run.
check_always_run_list() {
  local list="$1" line
  while IFS= read -r line || [[ -n "${line}" ]]; do
    [[ -z "${line}" || "${line}" == \#* ]] && continue
    [[ "${line}" == flutter_stratum_ui/* || "${line}" == flutter_stratum_ui_media/* \
      || "${line}" == apps/widgetbook/* ]] && continue
    echo "elek: ${list}: line has no package prefix: ${line}" >&2
    return 1
  done <"${list}"
  return 0
}

# Prints the listed paths of one package, relative to that package, one per line.
always_run_files() {
  local list="$1" prefix="$2"
  local line
  while IFS= read -r line || [[ -n "${line}" ]]; do
    [[ -z "${line}" || "${line}" == \#* ]] && continue
    [[ "${line}" == "${prefix}"* ]] && echo "${line#"${prefix}"}"
  done <"${list}"
  return 0
}

# Prints how many test files elek would run, read from the header of its dry-run output.
pending_count() {
  local dry_run="$1" header
  header="$(grep -m1 -E '^[0-9]+/[0-9]+ test files to run' <<<"${dry_run}" || true)"
  if [[ -z "${header}" ]]; then
    echo "elek: dry run printed no count" >&2
    return 1
  fi
  echo "${header%%/*}"
}

# Prints each package-relative test file not listed in elek's dry-run output, one per line, in input order.
not_pending() {
  local listed file
  listed="$(tail -n +2 <<<"$1")"
  shift
  for file in "$@"; do
    grep -Fxq -- "${file#test/}" <<<"${listed}" || echo "${file}"
  done
  return 0
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
