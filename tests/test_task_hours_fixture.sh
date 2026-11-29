#!/usr/bin/env bash
# Copyright 2025-2026 Bootstrap Academy
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# #430: test_task_hours.sh owns its fixture directories. It starts here under a
# PID that already names a run directory in its former predictable form; that
# directory's sentinel must survive a normal run and a failed allocation.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)" || exit 1
trap 'rm -rf "$WORK"' EXIT
failed=0
# run_fixture <case> <expected rc: 0|nonzero> [env assignments...]
run_fixture() {
  local name="$1" expect="$2" rc dir
  shift 2
  rm -f "$WORK/sentinel-dir"
  # shellcheck disable=SC2016 # Expanded by the child shell, whose $$ the test inherits via exec.
  env "$@" bash -c '
    dir="$1/logs/test-task-hours-$$"
    mkdir -p "$1/logs" && mkdir "$dir" && printf "keep\n" > "$dir/sentinel" \
      && printf "%s\n" "$dir" > "$2" || exit 90
    exec bash "$1/tests/test_task_hours.sh"
  ' _ "$SCRIPT_DIR" "$WORK/sentinel-dir" > "$WORK/out" 2>&1
  rc=$?
  if ! dir="$(cat "$WORK/sentinel-dir" 2>/dev/null)"; then
    printf 'FAIL: %s: sentinel setup failed (rc %s)\n' "$name" "$rc"
    failed=1
    return
  fi
  if [[ "$expect" == 0 ]] && (( rc != 0 )); then
    cat "$WORK/out"
    printf 'FAIL: %s: fixture exited %s\n' "$name" "$rc"
    failed=1
  elif [[ "$expect" == nonzero ]] && { (( rc == 0 )) || grep -q '^Results:' "$WORK/out"; }; then
    printf 'FAIL: %s: fixture ran despite failed allocation (rc %s)\n' "$name" "$rc"
    failed=1
  fi
  if [[ "$(cat "$dir/sentinel" 2>/dev/null)" != keep ]]; then
    printf 'FAIL: %s: pre-existing run directory was removed\n' "$name"
    failed=1
  fi
  rm -rf "$dir"
}
run_fixture 'collision' 0
run_fixture 'allocation failure' nonzero TMPDIR="$WORK/missing"
if (( failed == 0 )); then
  printf 'PASS: task-hours fixture keeps pre-existing run data\n'
fi
(( failed == 0 ))
