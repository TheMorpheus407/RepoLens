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

#
# Behavioural contract for `--agent pi`: native support for the pi coding agent
# (https://pi.dev). Mirrors tests/test_copilot_agent.sh and locks the same choke
# points (validate_agent, require_agent_cmd, resolve_agent_timeout, run_agent
# dispatch, cost resolution, --help sync).
#
# Dispatch shape under test (plain-text path, like codex/opencode/copilot):
#
#     pi -p --mode text --no-session --no-approve [--model <model>] -- "$prompt"
#
# NO REAL MODEL IS EVER INVOKED (CLAUDE.md::Tests). `pi` and `timeout` are PATH
# shims that record their argv and emit canned output; the integration sections
# drive repolens.sh under --dry-run / --local with shims only.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CORE="$SCRIPT_DIR/lib/core.sh"
REPOLENS_SH="$SCRIPT_DIR/repolens.sh"
PRICING="$SCRIPT_DIR/config/agent-pricing.json"

PASS=0
FAIL=0
TOTAL=0

TMPDIR="$(mktemp -d)"
CREATED_RUN_IDS=()
cleanup() {
  local run_id
  rm -rf "$TMPDIR"
  for run_id in "${CREATED_RUN_IDS[@]:-}"; do
    [[ -n "$run_id" ]] && rm -rf "$SCRIPT_DIR/logs/$run_id"
  done
}
trap cleanup EXIT

pass_with() { PASS=$((PASS + 1)); echo "  PASS: $1"; }
fail_with() {
  local desc="$1" detail="${2:-}"
  FAIL=$((FAIL + 1)); echo "  FAIL: $desc"
  [[ -n "$detail" ]] && printf '    %s\n' "$detail"
}
assert_eq() {
  local desc="$1" expected="$2" actual="$3"; TOTAL=$((TOTAL + 1))
  if [[ "$expected" == "$actual" ]]; then pass_with "$desc"
  else fail_with "$desc" "expected='$expected' actual='$actual'"; fi
}
assert_success() {
  local desc="$1" actual="$2"; TOTAL=$((TOTAL + 1))
  if [[ "$actual" -eq 0 ]]; then pass_with "$desc"
  else fail_with "$desc" "expected exit 0, got $actual"; fi
}
assert_failure() {
  local desc="$1" actual="$2"; TOTAL=$((TOTAL + 1))
  if [[ "$actual" -ne 0 ]]; then pass_with "$desc"
  else fail_with "$desc" "expected non-zero exit, got 0"; fi
}
assert_contains() {
  local desc="$1" needle="$2" haystack="$3"; TOTAL=$((TOTAL + 1))
  if [[ "$haystack" == *"$needle"* ]]; then pass_with "$desc"
  else fail_with "$desc" "expected to find '$needle' in: '$haystack'"; fi
}
assert_not_contains() {
  local desc="$1" needle="$2" haystack="$3"; TOTAL=$((TOTAL + 1))
  if [[ "$haystack" != *"$needle"* ]]; then pass_with "$desc"
  else fail_with "$desc" "did NOT expect '$needle' in: '$haystack'"; fi
}

# --------------------------------------------------------------------------
# Hermetic shims.
# --------------------------------------------------------------------------
FAKE_BIN="$TMPDIR/bin"
mkdir -p "$FAKE_BIN"

# pi shim: one argv element per line so assertions can check exact ordering.
cat > "$FAKE_BIN/pi" <<'SHIM'
#!/usr/bin/env bash
if [[ -n "${PI_ARGS_MARKER:-}" ]]; then
  printf '%s\n' "$@" >> "$PI_ARGS_MARKER"
fi
[[ -n "${REPOLENS_OVERRIDE_INVOKE_LOG:-}" ]] && printf 'pi %s\n' "$*" >> "$REPOLENS_OVERRIDE_INVOKE_LOG"
printf '%s\n' "${PI_STDOUT_TEXT:-DONE}"
exit "${PI_EXIT_CODE:-0}"
SHIM
chmod +x "$FAKE_BIN/pi"

cat > "$FAKE_BIN/timeout" <<'SHIM'
#!/usr/bin/env bash
if [[ -n "${FAKE_TIMEOUT_MARKER:-}" ]]; then
  printf '%s\n' "$*" >> "$FAKE_TIMEOUT_MARKER"
fi
shift 2
exec "$@"
SHIM
chmod +x "$FAKE_BIN/timeout"

# Other agent binaries: logged so an unexpected routing choice is observable.
for _agent_bin in claude codex opencode agy; do
  cat > "$FAKE_BIN/$_agent_bin" <<'SHIM'
#!/usr/bin/env bash
[[ -n "${REPOLENS_OVERRIDE_INVOKE_LOG:-}" ]] && printf '%s\n' "$(basename "$0")" >> "$REPOLENS_OVERRIDE_INVOKE_LOG"
echo DONE
SHIM
  chmod +x "$FAKE_BIN/$_agent_bin"
done
unset _agent_bin

PI_ARGS_MARKER="$TMPDIR/pi-args"
TIMEOUT_MARKER="$TMPDIR/timeout-args"

if [[ -f "$CORE" ]]; then
  # shellcheck disable=SC1090,SC1091
  source "$CORE"
else
  echo "  FAIL: missing $CORE"; exit 1
fi

echo ""
echo "=== Section 1: validate_agent accepts pi ==="

out="$(validate_agent pi 2>&1)"; rc=$?
assert_success "validate_agent pi is accepted" "$rc"

out="$(validate_agent pi/anthropic/claude-sonnet-4-6:high 2>&1)"; rc=$?
assert_success "validate_agent pi/<provider>/<model>:<thinking> is accepted" "$rc"

out="$(validate_agent pi/ 2>&1)"; rc=$?
assert_failure "validate_agent pi/ (empty model) is rejected" "$rc"
assert_contains "empty-model rejection names the missing model" "missing model after" "$out"

out="$(validate_agent not-a-real-agent 2>&1)"; rc=$?
assert_failure "a bogus agent is still rejected" "$rc"
assert_contains "reject message advertises pi as a valid agent" "copilot, pi," "$out"

echo ""
echo "=== Section 2: require_agent_cmd maps pi -> the pi binary ==="

out="$(PATH="$FAKE_BIN:$PATH" require_agent_cmd pi 2>&1)"; rc=$?
assert_success "require_agent_cmd pi succeeds when the pi binary exists" "$rc"

out="$(PATH="$FAKE_BIN:$PATH" require_agent_cmd pi/openai/gpt-5 2>&1)"; rc=$?
assert_success "require_agent_cmd pi/<model> succeeds when the pi binary exists" "$rc"

NO_PI_BIN="$TMPDIR/nopi"
mkdir -p "$NO_PI_BIN"
out="$(PATH="$NO_PI_BIN" require_agent_cmd pi 2>&1)"; rc=$?
assert_failure "require_agent_cmd pi fails when the pi binary is missing" "$rc"
assert_contains "missing binary is reported via require_cmd" "Missing required command: pi" "$out"

echo ""
echo "=== Section 3: resolve_agent_timeout honours REPOLENS_AGENT_TIMEOUT_PI ==="

out="$(REPOLENS_AGENT_TIMEOUT_PI=17 resolve_agent_timeout audit pi)"
assert_eq "REPOLENS_AGENT_TIMEOUT_PI is honoured for pi" "17" "$out"

out="$(REPOLENS_AGENT_TIMEOUT_PI=17 REPOLENS_AGENT_TIMEOUT=99 resolve_agent_timeout audit pi/openai/gpt-5)"
assert_eq "pi-specific timeout wins over the global override (pi/<model>)" "17" "$out"

out="$(REPOLENS_AGENT_TIMEOUT_PI='' REPOLENS_AGENT_TIMEOUT=88 resolve_agent_timeout audit pi)"
assert_eq "empty pi timeout falls back to the global override" "88" "$out"

out="$(unset REPOLENS_AGENT_TIMEOUT REPOLENS_AGENT_TIMEOUT_PI REPOLENS_AGENT_TIMEOUT_AUDIT
       resolve_agent_timeout audit pi)"
assert_eq "pi uses the hardcoded 1800 default when no timeout env is set" "1800" "$out"

echo ""
echo "=== Section 4: run_agent pi dispatches the non-interactive plain-text call ==="

AGENT_PROJECT="$TMPDIR/agent-proj"
mkdir -p "$AGENT_PROJECT"

: > "$PI_ARGS_MARKER"; : > "$TIMEOUT_MARKER"
out="$(PATH="$FAKE_BIN:$PATH" \
       FAKE_TIMEOUT_MARKER="$TIMEOUT_MARKER" \
       PI_ARGS_MARKER="$PI_ARGS_MARKER" \
       PI_STDOUT_TEXT="hello from pi" \
       run_agent pi "-SAFE_PROMPT_MARKER" "$AGENT_PROJECT" 5 1 2>&1)"
rc=$?
timeout_args="$(cat "$TIMEOUT_MARKER")"
pi_args="$(cat "$PI_ARGS_MARKER" | tr '\n' ' ')"

assert_success "run_agent pi exits 0 on a successful run" "$rc"
assert_contains "pi is wrapped in timeout --kill-after=1s 5s" "--kill-after=1s 5s pi" "$timeout_args"
assert_eq "bare pi argv is exact (no --model, prompt after --)" \
  "-p --mode text --no-session --no-approve -- -SAFE_PROMPT_MARKER " "$pi_args"
assert_contains "pi stdout is passed through as plain text" "hello from pi" "$out"

: > "$PI_ARGS_MARKER"
out="$(PATH="$FAKE_BIN:$PATH" PI_ARGS_MARKER="$PI_ARGS_MARKER" \
       run_agent pi/anthropic/claude-sonnet-4-6:high "p" "$AGENT_PROJECT" 5 1 2>&1)"
pi_args="$(cat "$PI_ARGS_MARKER" | tr '\n' ' ')"
assert_contains "pi/<model> passes the full provider/id:thinking to --model" \
  "--model anthropic/claude-sonnet-4-6:high -- p" "$pi_args"

out="$(PATH="$FAKE_BIN:$PATH" \
       PI_STDOUT_TEXT='{"result":"WRONG_EXTRACTED","response":"real answer"}' \
       run_agent pi "p" "$AGENT_PROJECT" 5 1 2>&1)"
assert_contains "JSON-shaped pi output is not collapsed to .result" '"response":"real answer"' "$out"

out="$(PATH="$FAKE_BIN:$PATH" PI_EXIT_CODE=42 run_agent pi "p" "$AGENT_PROJECT" 5 1 2>&1)"
rc=$?
assert_eq "run_agent pi propagates a failing exit code" "42" "$rc"

echo ""
echo "=== Section 5: cost model resolution ==="

# resolve_agent_model lives in repolens.sh; extract just that function.
eval "$(sed -n '/^resolve_agent_model() {/,/^}/p' "$REPOLENS_SH")"
assert_eq "bare pi resolves to pi-default" "pi-default" "$(resolve_agent_model pi "$PRICING")"
assert_eq "pi/<provider>/<known-model>:<thinking> is priced as the known model" \
  "claude-sonnet-4-6" "$(resolve_agent_model pi/anthropic/claude-sonnet-4-6:high "$PRICING")"
assert_eq "pi/<unknown haiku model> buckets as flash" \
  "generic-flash-default" "$(resolve_agent_model pi/anthropic/claude-haiku-9 "$PRICING")"

echo ""
echo "=== Section 6: --dry-run --agent pi is accepted and priced ==="

GIT_PROJECT="$TMPDIR/dry-proj"
mkdir -p "$GIT_PROJECT"
git -C "$GIT_PROJECT" init -q
printf '# pi dry-run test\nprint("x")\n' > "$GIT_PROJECT/a.py"
git -C "$GIT_PROJECT" -c user.email=t@t -c user.name=t add -A >/dev/null 2>&1 || true
git -C "$GIT_PROJECT" -c user.email=t@t -c user.name=t commit -q -m init >/dev/null 2>&1 || true

DRY_OUT="$TMPDIR/dry-out.txt"
PATH="$FAKE_BIN:$PATH" \
  bash "$REPOLENS_SH" --project "$GIT_PROJECT" --agent pi --mode audit --domain security \
    --dry-run --yes --local --output "$TMPDIR/issues-pi" >"$DRY_OUT" 2>&1
rc=$?
run_id="$(grep -oE 'RepoLens run [^ ]+ starting' "$DRY_OUT" 2>/dev/null | head -1 | awk '{print $3}')"
[[ -n "$run_id" ]] && CREATED_RUN_IDS+=("$run_id")
model_line="$(grep -iE '^[[:space:]]*model:' "$DRY_OUT" | head -1)"
assert_success "--dry-run --agent pi exits 0" "$rc"
assert_contains "pi dry-run reaches completion" "Dry run complete" "$(cat "$DRY_OUT")"
assert_contains "cost estimate uses the pi label" "pi coding agent" "${model_line,,}"

echo ""
echo "=== Section 7: a real scan dispatches a lens to the pi binary ==="

e2e_make_project() {
  local project="$1"
  mkdir -p "$project"
  git -C "$project" init -q
  printf '# pi e2e dispatch test\n' > "$project/README.md"
  git -C "$project" -c user.email=t@t -c user.name=t add -A >/dev/null 2>&1 || true
  git -C "$project" -c user.email=t@t -c user.name=t commit -q -m init >/dev/null 2>&1 || true
}
e2e_register_run_id() {
  local run_id
  run_id="$(grep -oE 'RepoLens run [^ ]+ starting' "$1" 2>/dev/null | head -1 | awk '{print $3}')"
  [[ -n "$run_id" ]] && CREATED_RUN_IDS+=("$run_id")
}

# The real `timeout` is used here: drop the fake one from this PATH.
E2E_BIN="$TMPDIR/e2e-bin"
mkdir -p "$E2E_BIN"
for _b in pi claude codex opencode agy; do cp "$FAKE_BIN/$_b" "$E2E_BIN/$_b"; done

E2E_PROJ_A="$TMPDIR/e2e-proj-a"; e2e_make_project "$E2E_PROJ_A"
E2E_LOG_A="$TMPDIR/e2e-invoke-a.log"; : > "$E2E_LOG_A"
E2E_OUT_A="$TMPDIR/e2e-out-a.txt"
PATH="$E2E_BIN:$PATH" REPOLENS_OVERRIDE_INVOKE_LOG="$E2E_LOG_A" \
  REPOLENS_AGENT_TIMEOUT=5 REPOLENS_AGENT_KILL_GRACE=1 \
  bash "$REPOLENS_SH" --project "$E2E_PROJ_A" --agent pi --mode audit --depth 1 \
    --local --yes --focus authorization --output "$TMPDIR/e2e-issues-a" >"$E2E_OUT_A" 2>&1
rc=$?
e2e_register_run_id "$E2E_OUT_A"
e2e_invoked_a="$(cat "$E2E_LOG_A")"
assert_success "--agent pi end-to-end scan exits 0" "$rc"
assert_contains "the lens is actually run through pi" "pi -p" "$e2e_invoked_a"
assert_not_contains "no other agent binary runs the lens under --agent pi" "codex" "$e2e_invoked_a"

E2E_PROJ_B="$TMPDIR/e2e-proj-b"; e2e_make_project "$E2E_PROJ_B"
E2E_LOG_B="$TMPDIR/e2e-invoke-b.log"; : > "$E2E_LOG_B"
E2E_OUT_B="$TMPDIR/e2e-out-b.txt"
PATH="$E2E_BIN:$PATH" REPOLENS_OVERRIDE_INVOKE_LOG="$E2E_LOG_B" \
  REPOLENS_AGENT_TIMEOUT=5 REPOLENS_AGENT_KILL_GRACE=1 \
  bash "$REPOLENS_SH" --project "$E2E_PROJ_B" --agent codex --mode audit --depth 1 \
    --local --yes --agent-override security=pi/openai/gpt-5 --focus authorization \
    --output "$TMPDIR/e2e-issues-b" >"$E2E_OUT_B" 2>&1
rc=$?
e2e_register_run_id "$E2E_OUT_B"
e2e_invoked_b="$(cat "$E2E_LOG_B")"
assert_success "--agent-override security=pi/<model> scan exits 0" "$rc"
assert_contains "the overridden security lens is routed through pi with its model" \
  "--model openai/gpt-5" "$e2e_invoked_b"
assert_not_contains "the global codex does NOT run the overridden security lens" "codex" "$e2e_invoked_b"

echo ""
echo "=== Section 8: --help advertises pi and its timeout env var ==="

help_out="$(bash "$REPOLENS_SH" --help 2>&1)"
agent_usage_line="$(printf '%s\n' "$help_out" | grep -E '^[[:space:]]*--agent ' | head -1)"
assert_contains "--help --agent usage line lists pi/<model>" "pi/<model>" "$agent_usage_line"
assert_contains "--help documents REPOLENS_AGENT_TIMEOUT_PI" "REPOLENS_AGENT_TIMEOUT_PI" "$help_out"

echo ""
echo "=== Results: $PASS passed, $FAIL failed, $TOTAL total ==="
if [[ "$FAIL" -gt 0 ]]; then
  exit 1
fi
