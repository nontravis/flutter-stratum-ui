#!/usr/bin/env bats
# Runs test_cpu_limit.sh with a stub flutter that reports the CPU time written
# in the measured file. Run from any directory: bats tools/test/test_cpu_limit.bats

setup() {
  PKG="${BATS_TEST_TMPDIR}/a package"
  STORE="${BATS_TEST_TMPDIR}/store"
  export LOG="${BATS_TEST_TMPDIR}/runs.log"
  mkdir -p "${PKG}/test/a" "${STORE}" "${BATS_TEST_TMPDIR}/bin"
  : >"${LOG}"
  cat >"${BATS_TEST_TMPDIR}/bin/flutter" <<'STUB'
#!/usr/bin/env bash
wrapper="${*: -1}"
echo "${wrapper}" >>"${LOG}"
measured="$(dirname "${wrapper}")/$(sed -n "s/^import '\(.*\)' as measured;/\1/p" "${wrapper}")"
echo "00:01 +1: a test"
grep -E '^[0-9:.]+$' "${measured}" | sed 's/^/cpu time: /'
[[ -z "${TESTS_FAIL:-}" ]]
STUB
  chmod +x "${BATS_TEST_TMPDIR}/bin/flutter"
  PATH="${BATS_TEST_TMPDIR}/bin:${PATH}"
}

limit() { "${BATS_TEST_DIRNAME}/../test_cpu_limit.sh" "${PKG}" "${STORE}" "$@"; }
runs() { wc -l <"${LOG}" | tr -d ' '; }

@test "a recorded long file over the limit fails and is named, and leaves no file behind" {
  echo "2:00.50" >"${PKG}/test/a/ok_test.dart"
  echo "2:01.00" >"${PKG}/test/a/slow_test.dart"
  echo "9:00.00" >"${PKG}/test/a/short_test.dart"
  echo '{"a/ok_test.dart":900000,"a/slow_test.dart":900000,"a/short_test.dart":95000,"gone_test.dart":900000}' >"${STORE}/durations.json"
  run limit
  [ "${status}" -eq 1 ]
  [ "${output}" = "cpu_limit: test/a/slow_test.dart needs 121 s of CPU, over the limit of 120 s" ]
  [ "$(runs)" = 2 ]
  [ -z "$(find "${PKG}" -name 'cpu_limit_*')" ]
}

@test "a file that passed is measured again only after it changes" {
  echo "1:00.00" >"${PKG}/test/a/ok_test.dart"
  limit test/a/ok_test.dart
  limit test/a/ok_test.dart
  [ "$(runs)" = 1 ]
  echo "1:01.00" >"${PKG}/test/a/ok_test.dart"
  limit test/a/ok_test.dart
  [ "$(runs)" = 2 ]
}

@test "a file over the limit is measured again each time" {
  echo "1:02:00.00" >"${PKG}/test/a/slow_test.dart"
  run limit test/a/slow_test.dart
  [ "${status}" -eq 1 ]
  run limit test/a/slow_test.dart
  [ "${status}" -eq 1 ]
  [[ "${output}" == *"needs 3720 s"* ]]
}

@test "a file that cannot be measured fails" {
  : >"${PKG}/test/a/broken_test.dart"
  run limit test/a/broken_test.dart
  [ "${status}" -eq 1 ]
  [[ "${output}" == *"could not be measured"* ]]
}

@test "no recorded times, or a file the package does not have, pass" {
  limit
  limit test/a/none_test.dart
  [ "$(runs)" = 0 ]
}

@test "a file is measured again after a helper it imports changes, near or far" {
  printf "import 'suite.dart';\n1:00.00\n" >"${PKG}/test/a/ok_test.dart"
  printf "import '../far.dart'\n    show far;\n" >"${PKG}/test/a/suite.dart"
  echo one >"${PKG}/test/far.dart"
  limit test/a/ok_test.dart
  limit test/a/ok_test.dart
  [ "$(runs)" = 1 ]
  echo two >"${PKG}/test/far.dart"
  limit test/a/ok_test.dart
  [ "$(runs)" = 2 ]
}

@test "a file whose tests fail is measured again" {
  echo "1:00.00" >"${PKG}/test/a/ok_test.dart"
  TESTS_FAIL=1 limit test/a/ok_test.dart
  limit test/a/ok_test.dart
  [ "$(runs)" = 2 ]
}

@test "recorded times that cannot be read fail" {
  echo '{"a/ok_test.dart":9' >"${STORE}/durations.json"
  run limit
  [ "${status}" -ne 0 ]
}

@test "what a killed run left behind is removed" {
  touch "${PKG}/test/a/cpu_limit_ok_test.dart"
  limit
  [ ! -e "${PKG}/test/a/cpu_limit_ok_test.dart" ]
}
