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

# #432: retry a failed meta prompt through the real two-round bugreport CLI.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$SCRIPT_DIR/logs"
TEST_DIR="$(mktemp -d "$SCRIPT_DIR/logs/test-pending-meta.XXXXXX")" || exit 1
CASE_DIRS=()
trap 'touch "$TEST_DIR/release"; wait; rm -rf "$TEST_DIR" "${CASE_DIRS[@]}"' EXIT
mkdir "$TEST_DIR/bin"
export REAL_CAT
REAL_CAT="$(command -v cat)"
cat > "$TEST_DIR/bin/cat" <<'CAT'
#!/usr/bin/env bash
set -uo pipefail
if [[ "$#" -eq 1 && "$1" == "${FAIL_TEMPLATE:-}" ]]; then
  if [[ "$CONTEND" == true ]]; then
    : > "$CASE_DIR/lock-request"
    deadline=$((SECONDS + 10))
    until [[ -f "$CASE_DIR/lock-held" ]]; do
      (( SECONDS < deadline )) || exit 99
      sleep 0.01
    done
  fi
  printf 'Partial meta template.'
  exit 42
fi
exec "$REAL_CAT" "$@"
CAT
cat > "$TEST_DIR/bin/codex" <<'AGENT'
#!/usr/bin/env bash
set -uo pipefail
prompt="${!#}"
if [[ "$prompt" == *META-ORCHESTRATOR* ]]; then
  printf 'meta\n' >> "$CASE_DIR/agent-calls"
  printf 'LENS: xss-csrf\nHYPOTHESES_TO_VERIFY:\n- Distinctive recovered handoff 432.\n'
elif [[ "$prompt" == *'You are a **Injection Vulnerabilities**'* ]]; then
  printf 'initial\n' >> "$CASE_DIR/agent-calls"
  printf 'DONE\n'
elif [[ "$prompt" == *'You are a **XSS & CSRF Protection**'* ]]; then
  printf 'replacement\n' >> "$CASE_DIR/agent-calls"
  printf '%s\n' "$prompt" > "$CASE_DIR/replacement-prompt"
  printf 'DONE\n'
else
  printf 'DONE\n'
fi
AGENT
cat > "$TEST_DIR/bin/gh" <<'FORGE'
#!/usr/bin/env bash
printf '[]\n'
FORGE
chmod +x "$TEST_DIR/bin/"*
export PATH="$TEST_DIR/bin:$PATH"
export CASE_DIR CONTEND FAIL_TEMPLATE
passed=0 failed=0
check() {
  if "$@"; then passed=$((passed + 1)); else failed=$((failed + 1)); printf 'FAIL: %s\n' "$*"; fi
}
json_matches() { jq -e "$@" >/dev/null; }
# shellcheck source=/dev/null
source "$SCRIPT_DIR/lib/clean.sh"
is_complete() { ! _clean_is_incomplete "$@"; }
run_cli() {
  env -u TASK_HOURS -u REPOLENS_ROUNDS -u DONE_STREAK_REQUIRED \
    REPOLENS_AGENT_TIMEOUT=5 REPOLENS_AGENT_KILL_GRACE=1 \
    REPOLENS_LENS_HEARTBEAT_INTERVAL=0 REPOLENS_STATUS_INTERVAL=1 \
    REPOLENS_SUMMARY_STOP_REASON_LOCK_TIMEOUT=0 REPOLENS_SUMMARY_LOCK_TIMEOUT=0 \
    bash "$SCRIPT_DIR/repolens.sh" --project "$SCRIPT_DIR" --agent codex --yes \
      --mode bugreport --bug-report 'Investigate missing test output.' \
      --resume "$RUN_ID" --rounds 2 --depth 1 --focus injection \
      --local --output "$CASE_DIR/output"
}
hold_summary_lock() {
  local deadline=$((SECONDS + 60))
  until [[ -f "$CASE_DIR/lock-request" ]]; do
    [[ ! -f "$TEST_DIR/release" ]] && (( SECONDS < deadline )) || return 1
    sleep 0.01
  done
  (
    flock -x 9 || exit 1
    : > "$CASE_DIR/lock-held"
    until [[ -f "$CASE_DIR/release" || -f "$TEST_DIR/release" ]]; do
      (( SECONDS < deadline )) || exit 1
      sleep 0.01
    done
  ) 9>> "$CASE_DIR/summary.json.lock"
}

for fault in normal lock blocked-marker blocked-marker-lock primary legacy both; do
  RUN_ID="${TEST_DIR##*/}-$fault"
  CASE_DIR="$SCRIPT_DIR/logs/$RUN_ID"
  mkdir "$CASE_DIR" || exit 1
  CASE_DIRS+=("$CASE_DIR")
  CONTEND=false
  locker=""
  if [[ "$fault" == *lock ]]; then
    CONTEND=true
    hold_summary_lock &
    locker=$!
  fi
  if [[ "$fault" == blocked-marker* ]]; then mkdir "$CASE_DIR/.systemic-failure-abort"; fi
  FAIL_TEMPLATE="$SCRIPT_DIR/prompts/_base/meta_orchestrator.md"
  run_cli > "$CASE_DIR/failed.out" 2>&1
  check test "$?" -ne 0
  if [[ -n "$locker" ]]; then
    check test -f "$CASE_DIR/lock-held"
    touch "$CASE_DIR/release"
    wait "$locker" || exit 1
  fi
  check test "$(cat "$CASE_DIR/agent-calls")" = initial
  check test ! -e "$CASE_DIR/rounds/round-1/meta-orchestrator-prompt.md"
  check test ! -e "$CASE_DIR/rounds/round-1/.completed"
  check test ! -e "$CASE_DIR/.rounds/round-1.completed"
  check grep -qxF security/injection "$CASE_DIR/.rounds/round-1.lenses.completed"
  check json_matches '.state == "failed"' "$CASE_DIR/status.json"
  check json_matches '.[-1].status == "failed" and .[-1].exit_code != 0 and .[-1].why_stopped == "prompt-render-failed"' "$CASE_DIR/attempts.json"
  if [[ "$CONTEND" == true ]]; then
    check json_matches '.stopped_reason == null' "$CASE_DIR/summary.json"
  else
    check json_matches '.stopped_reason == "prompt-render-failed"' "$CASE_DIR/summary.json"
  fi
  if [[ "$fault" == blocked-marker* ]]; then
    check grep -qF 'Unable to persist systemic-abort marker' "$CASE_DIR/failed.out"
    rmdir "$CASE_DIR/.systemic-failure-abort"
  fi
  check _clean_is_incomplete "$CASE_DIR"
  case "$fault" in
    primary|both) touch "$CASE_DIR/rounds/round-1/.completed" ;;&
    legacy|both) touch "$CASE_DIR/.rounds/round-1.completed" ;;
  esac
  FAIL_TEMPLATE=""
  run_cli > "$CASE_DIR/resumed.out" 2>&1
  check test "$?" -eq 0
  check test "$(cat "$CASE_DIR/agent-calls")" = $'initial\nmeta\nreplacement'
  check grep -qF 'Distinctive recovered handoff 432.' "$CASE_DIR/replacement-prompt"
  check json_matches '.state == "finished-empty"' "$CASE_DIR/status.json"
  check json_matches '.stopped_reason == null' "$CASE_DIR/summary.json"
  check json_matches 'length == 2 and .[0].status == "failed" and .[-1].exit_code == 0 and .[-1].why_stopped == ""' "$CASE_DIR/attempts.json"
  check is_complete "$CASE_DIR"
done
printf 'Results: %s passed, %s failed\n' "$passed" "$failed"
(( failed == 0 ))
