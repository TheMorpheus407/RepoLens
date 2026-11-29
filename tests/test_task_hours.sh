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

# #397: task sizing propagates without rewriting repository/spec evidence.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/lib/template.sh"
TEST_DIR="$(mktemp -d)" || exit 1
trap 'rm -rf "$TEST_DIR"' EXIT
mkdir -p "$SCRIPT_DIR/logs" || exit 1
RUN_DIR="$(mktemp -d "$SCRIPT_DIR/logs/test-task-hours.XXXXXX")" || exit 1
trap 'rm -rf "$TEST_DIR" "$RUN_DIR"' EXIT
RUN_ID="${RUN_DIR##*/}"
mkdir -p "$TEST_DIR/bin"
printf '#!/usr/bin/env bash\nexit 99\n' > "$TEST_DIR/bin/claude"
chmod +x "$TEST_DIR/bin/claude"
export PATH="$TEST_DIR/bin:$PATH"
cat > "$TEST_DIR/lens.md" <<'LENS'
---
id: sizing
domain: testing
name: Sizing
role: tester
---
Observe runtime data for at least 1 hour.
LENS
printf 'The imported spec says 1 hour and {{TASK_HOURS}} verbatim.\n' > "$TEST_DIR/spec.md"
passed=0
failed=0
check() {
  if "$@"; then passed=$((passed + 1)); else failed=$((failed + 1)); printf 'FAIL: %s\n' "$*"; fi
}
contains() { [[ "$1" == *"$2"* ]]; }
for mode in audit branch-review bugfix feature discover deploy opensource content custom polish greenfield spec-change synthesize; do
  template="$SCRIPT_DIR/prompts/_base/$mode.md"
  export TASK_HOURS=1
  output="$(compose_prompt "$template" "$TEST_DIR/lens.md" '' "$TEST_DIR/spec.md" "$mode" '' '' false true "$TEST_DIR/one-hour 1 hour ~1h")"
  check contains "$output" 'approximately 1 hour'
  export TASK_HOURS=6
  output="$(compose_prompt "$template" "$TEST_DIR/lens.md" '' "$TEST_DIR/spec.md" "$mode" '' '' false true "$TEST_DIR/one-hour 1 hour ~1h")"
  check contains "$output" 'approximately 6 hours'
  if [[ "$mode" != synthesize ]]; then
    check contains "$output" "$TEST_DIR/one-hour 1 hour ~1h"
    check contains "$output" 'Observe runtime data for at least 1 hour.'
    check contains "$output" 'The imported spec says 1 hour and {{TASK_HOURS}} verbatim.'
  fi
  check test "$(printf '%s' "$output" | grep -c 'approximately 1 hour')" -eq 0
  check test "$(printf '%s' "$output" | grep -c '~1 Hour Rule')" -eq 0
done
# Real shipped lenses must defer to the base cap, including specialized modes.
# Keep operational lookback windows and evidence thresholds independent of it.
for pair in \
  'spec-change:spec-change/spec-change-planning' \
  'greenfield:greenfield/backlog-planning' \
  'content:content-quality/okf-compliance' \
  'audit:logs/race-condition-signals' \
  'deploy:android/apk-overview'; do
  mode="${pair%%:*}"
  lens="${pair#*:}"
  for hours in 1 6; do
    export TASK_HOURS="$hours"
    output="$(compose_prompt "$SCRIPT_DIR/prompts/_base/$mode.md" \
      "$SCRIPT_DIR/prompts/lenses/$lens.md" '' '' "$mode")"
    check contains "$output" "approximately $hours hour"
    check contains "$output" 'configured human implementation-hour limit'
  done
done
export TASK_HOURS=6
output="$(compose_prompt "$SCRIPT_DIR/prompts/_base/deploy.md" \
  "$SCRIPT_DIR/prompts/lenses/deployment/log-analysis.md" '' '' deploy)"
check contains "$output" 'journalctl -u <unit> --since "1 hour ago"'
output="$(compose_prompt "$SCRIPT_DIR/prompts/_base/audit.md" \
  "$SCRIPT_DIR/prompts/lenses/logs/resource-leaks.md" '' '' audit)"
check contains "$output" 'at least 5 `(timestamp, value)` samples spanning at least 1 hour'
for value in 0 -1 1.5 abc 01 '1;touch unsafe'; do
  output="$(bash "$SCRIPT_DIR/repolens.sh" --task-hours "$value" 2>&1)"
  check test "$?" -ne 0
  check contains "$output" '--task-hours requires a positive integer'
done
output="$(bash "$SCRIPT_DIR/repolens.sh" --task-hours 2>&1)"
check test "$?" -ne 0
check contains "$output" '--task-hours requires a positive integer'
run_preview() {
  bash "$SCRIPT_DIR/repolens.sh" --project "$SCRIPT_DIR" --agent claude --local \
    --yes --focus injection --resume "$RUN_ID" --output "$TEST_DIR/output" --dry-run "$@" 2>&1
}
unset TASK_HOURS
output="$(run_preview)"
check test "$?" -eq 0
check contains "$output" 'Task scope: up to 1 human implementation hour(s)'
output="$(run_preview --task-hours 6)"
check test "$?" -eq 0
check contains "$output" 'Task scope: up to 6 human implementation hour(s)'
check test "$(cat "$RUN_DIR/task-hours")" = 6
output="$(run_preview)"
check test "$?" -eq 0
check contains "$output" 'Task scope: up to 6 human implementation hour(s)'
printf 'invalid\n' > "$RUN_DIR/task-hours"
output="$(run_preview)"
check test "$?" -ne 0
check contains "$output" 'Persisted task hours must be a positive integer'
# Issue #424: the renderer boundary must share the polish fallback policy —
# unusable TASK_HOURS coerces to the one-hour default instead of failing.
sample_text='Keep each task to 1 hour of work.'
default_render="$(TASK_HOURS=1 _template_task_scope "$sample_text")"
export TASK_HOURS=6
check test "$(_template_task_scope "$sample_text")" = 'Keep each task to 6 hours of work.'
for value in 06 0 -1 1.5 abc '' '1;touch unsafe'; do
  export TASK_HOURS="$value"
  output="$(_template_task_scope "$sample_text" 2>/dev/null)"
  rc=$?
  check test "$rc" -eq 0
  check test "$output" = "$default_render"
  check contains "$output" '1 hour'
done
# Pin the same adversarial value at both renderer boundaries, in an owned cwd.
# shellcheck source=/dev/null
source "$SCRIPT_DIR/lib/polish.sh"
export TASK_HOURS='1;touch unsafe'
(
  cd "$TEST_DIR" || exit 1
  _template_task_scope "$sample_text" > renderer.txt
  _polish_render_issue_body '{"domain":"fluency","lens_id":"spacing-consistency","items":[]}' polish.md probe ranked.json
  test ! -e unsafe && ! grep -q 'touch unsafe' renderer.txt polish.md \
    && grep -q 'approximately one hour' polish.md
)
check test "$?" -eq 0
unset TASK_HOURS
# Cover the remaining replacement variants in _template_task_scope: the
# capitalized "1 Hour", compact "~1h", and hyphenated "one-hour" forms.
export TASK_HOURS=4
variant_text='Spend 1 Hour per task, roughly ~1h, as a one-hour unit.'
check test "$(_template_task_scope "$variant_text")" = 'Spend 4 Hours per task, roughly ~4h, as a 4-hour unit.'
export TASK_HOURS=0
check test "$(_template_task_scope "$variant_text")" = "$variant_text"
unset TASK_HOURS
printf 'Results: %s passed, %s failed\n' "$passed" "$failed"
(( failed == 0 ))
