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

# Tests for issue #410: bare citations containing '+' must retain the complete
# filename. The unanchored bare-citation regex in
# repolens_extract_citations used to drop the path prefix up to '+', so
# 'src/routes/+page.svelte:1' was extracted as the unrelated root citation
# 'page.svelte:1'. Both consumers then validated the wrong file:
# branch_scope_verify_body accepted the truncated path when the root twin is
# allowlisted, and filing_verify_cluster_citations stats the root twin instead
# of the cited route file.
#
# Behavioral contract pinned here:
#   1. Bare citations preserve the complete supported filename, including
#      'src/routes/+page.svelte'; the truncated twin suffix is never emitted.
#   2. Branch scope rejects the route citation when only the root twin file is
#      allowlisted, even though that root file exists.
#   3. When the full route is allowlisted and the cited line exists in the
#      route file, both checks pass — and neither check can be satisfied by
#      the wrong-file twin (asserted in both line-count directions).
#   4. Tokens with unsupported characters (e.g. '@') are rejected whole; they
#      cannot yield a valid suffix citation for either consumer.
#   5. Existing supported forms are preserved: backtick-quoted paths (with
#      spaces and with '+'), conventional root filenames, line ranges, and
#      the exclusion of URLs and timestamps.
#   6. A bare token starting with '+' (e.g. +page.svelte:1) is rejected whole:
#      the suffix after '+' never becomes a root-file citation for either
#      consumer, even when that root twin exists and is allowlisted.
#   7. Punctuation-delimited citations (comma-adjacent lists, parenthesized
#      line ranges, start of a later line in multi-line bodies) keep their
#      exact paths; the boundary delimiter is stripped, never part of the
#      citation.
#   8. A citation to a '+' route that is absent on disk fails verification
#      even when a longer root twin exists — the verifier stats only the
#      named file, and its failure reason names the complete '+' path.
#   9. '~' home-path tokens are rejected whole like other unsupported
#      characters: nothing is extracted, so both consumers fail closed even
#      when the suffix path exists and is allowlisted.
#  10. Citations glued together by '+' (e.g. a.sh:1+b.sh:2) are rejected whole:
#      neither half becomes a citation for either consumer.
#
# No real agent, forge, or network call is performed; fixtures are plain
# files under a temporary directory.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/lib/filing.sh"

PASS=0
FAIL=0
TOTAL=0

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

pass_with() {
  PASS=$((PASS + 1))
  echo "  PASS: $1"
}

fail_with() {
  local desc="$1" detail="${2:-}"
  FAIL=$((FAIL + 1))
  echo "  FAIL: $desc"
  if [[ -n "$detail" ]]; then
    printf '    %s\n' "$detail"
  fi
}

assert_success() {
  local desc="$1" actual="$2"
  TOTAL=$((TOTAL + 1))
  if [[ "$actual" -eq 0 ]]; then
    pass_with "$desc"
  else
    fail_with "$desc" "Expected exit 0, got $actual"
  fi
}

assert_failure() {
  local desc="$1" actual="$2"
  TOTAL=$((TOTAL + 1))
  if [[ "$actual" -ne 0 ]]; then
    pass_with "$desc"
  else
    fail_with "$desc" "Expected non-zero exit"
  fi
}

assert_eq() {
  local desc="$1" expected="$2" actual="$3"
  TOTAL=$((TOTAL + 1))
  if [[ "$expected" == "$actual" ]]; then
    pass_with "$desc"
  else
    fail_with "$desc" "Expected '$expected', got '$actual'"
  fi
}

# Exact whole-line membership assertions for multi-line extractor output, so a
# truncated suffix can never hide inside a longer path line.
assert_has_line() {
  local desc="$1" expected="$2" actual="$3"
  TOTAL=$((TOTAL + 1))
  if printf '%s\n' "$actual" | grep -qxF -- "$expected"; then
    pass_with "$desc"
  else
    fail_with "$desc" "Expected line '$expected' in: ${actual:0:300}"
  fi
}

assert_lacks_line() {
  local desc="$1" unwanted="$2" actual="$3"
  TOTAL=$((TOTAL + 1))
  if printf '%s\n' "$actual" | grep -qxF -- "$unwanted"; then
    fail_with "$desc" "Unexpected line '$unwanted' in: ${actual:0:300}"
  else
    pass_with "$desc"
  fi
}

finish() {
  echo ""
  echo "Results: $PASS passed, $FAIL failed, $TOTAL total"
  if [[ "$FAIL" -gt 0 ]]; then
    exit 1
  fi
}

# shellcheck disable=SC2034 # Read by branch_scope_verify_body in sourced lib/branch-scope.sh.
MODE=branch-review
unset REPOLENS_MODE
SCOPE_FILE="$TMP/scope.json"
# shellcheck disable=SC2034 # Read by branch_scope_verify_body in sourced lib/branch-scope.sh.
BRANCH_SCOPE_FILE="$SCOPE_FILE"

# Project A: the cited route file is DEEPER than the unrelated root twin, so a
# citation to the route's own line 2 can only verify against the real route.
PROJECT_A="$TMP/project-a"
mkdir -p "$PROJECT_A/src/routes" "$PROJECT_A/scope"
printf 'actual unchanged source\nsecond route line\n' > "$PROJECT_A/src/routes/+page.svelte"
printf 'unrelated changed source\n' > "$PROJECT_A/page.svelte"
printf 'export const x = 1\n' > "$PROJECT_A/scope/file.sh"

# Project B: the root twin is DEEPER than the cited route file, so accepting
# the truncated twin would wrongly validate a citation the route cannot back.
PROJECT_B="$TMP/project-b"
mkdir -p "$PROJECT_B/src/routes"
printf 'actual unchanged source\n' > "$PROJECT_B/src/routes/+page.svelte"
printf 'unrelated changed source\ntwin line two\ntwin line three\n' > "$PROJECT_B/page.svelte"

echo ""
echo "=== Case 1: extractor preserves the complete '+' path ==="

body='The regression is at src/routes/+page.svelte:1'
extracted="$(repolens_extract_citations "$body")"
assert_has_line "bare citation keeps the full src/routes/+page.svelte path" \
  'src/routes/+page.svelte:1' "$extracted"
assert_lacks_line "extractor never emits the truncated page.svelte twin" \
  'page.svelte:1' "$extracted"

echo ""
echo "=== Case 2: issue fixture — root twin allowlisted, route must be rejected ==="

printf '["page.svelte"]\n' > "$SCOPE_FILE"
branch_scope_verify_body "$body" >/dev/null 2>&1
assert_failure "branch scope rejects the route citation when only the root twin is allowlisted" "$?"

echo ""
echo "=== Case 3: citation verifier targets the named file, never the root twin ==="

entry_line2="$(jq -n --arg body 'The regression is at src/routes/+page.svelte:2' '{body:$body}')"
filing_verify_cluster_citations "$PROJECT_A" "$entry_line2" >/dev/null 2>&1
assert_success "route's own second line verifies when the root twin is shorter" "$?"
filing_verify_cluster_citations "$PROJECT_B" "$entry_line2" >/dev/null 2>&1
assert_failure "citation beyond the route's length fails even when the root twin is longer" "$?"

echo ""
echo "=== Case 4: full route allowlisted — both checks accept the real file ==="

printf '["src/routes/+page.svelte"]\n' > "$SCOPE_FILE"
branch_scope_verify_body "$body" >/dev/null 2>&1
assert_success "branch scope accepts the allowlisted route citation" "$?"
entry_range="$(jq -n --arg body 'The regression spans src/routes/+page.svelte:1-2' '{body:$body}')"
filing_verify_cluster_citations "$PROJECT_A" "$entry_range" >/dev/null 2>&1
assert_success "line-range citation against the route file verifies" "$?"

echo ""
echo "=== Case 5: unsupported characters cannot yield a valid suffix citation ==="

at_body='Importer lives at src/@scope/file.sh:1'
at_extracted="$(repolens_extract_citations "$at_body")"
assert_lacks_line "unsupported '@' token never yields the suffix citation" \
  'scope/file.sh:1' "$at_extracted"
printf '["scope/file.sh"]\n' > "$SCOPE_FILE"
branch_scope_verify_body "$at_body" >/dev/null 2>&1
assert_failure "scope check rejects a body whose only citation uses an unsupported character" "$?"
at_entry="$(jq -n --arg body "$at_body" '{body:$body}')"
filing_verify_cluster_citations "$PROJECT_A" "$at_entry" >/dev/null 2>&1
assert_failure "citation check rejects a body whose only citation uses an unsupported character" "$?"

echo ""
echo "=== Case 6: previously supported citation forms are preserved ==="

quoted="$(repolens_extract_citations 'See `src/with spaces.sh:1` for context')"
assert_has_line "backtick-quoted path with spaces still extracts" \
  'src/with spaces.sh:1' "$quoted"
quoted_plus="$(repolens_extract_citations 'See `src/routes/+page.svelte:1`')"
assert_has_line "backtick-quoted '+' path still extracts" \
  'src/routes/+page.svelte:1' "$quoted_plus"
root_file="$(repolens_extract_citations 'Makefile:2 needs a fix')"
assert_has_line "conventional root filename still extracts" 'Makefile:2' "$root_file"
range="$(repolens_extract_citations 'src/changed.sh:2-4 is wrong')"
assert_has_line "line-range citations still extract" 'src/changed.sh:2-4' "$range"
url="$(repolens_extract_citations 'browse https://example.com/src/a.sh:10 later')"
assert_eq "URLs are not source citations" "" "$url"
timestamp="$(repolens_extract_citations 'failed at 12:34:56 yesterday')"
assert_eq "timestamps are not source citations" "" "$timestamp"

echo ""
echo "=== Case 7: bare '+'-leading token is rejected whole, never a root-file citation ==="

plus_leading_body='The bug is in +page.svelte:1 today'
plus_leading="$(repolens_extract_citations "$plus_leading_body")"
assert_eq "bare '+'-leading token yields no citation at all" "" "$plus_leading"
printf '["page.svelte"]\n' > "$SCOPE_FILE"
branch_scope_verify_body "$plus_leading_body" >/dev/null 2>&1
assert_failure "scope rejects '+'-leading citation even when the root twin is allowlisted" "$?"
plus_leading_entry="$(jq -n --arg body "$plus_leading_body" '{body:$body}')"
filing_verify_cluster_citations "$PROJECT_A" "$plus_leading_entry" >/dev/null 2>&1
assert_failure "citation check rejects '+'-leading citation even when the root twin exists" "$?"

echo ""
echo "=== Case 8: punctuation-delimited citations keep their exact paths ==="

adjacent="$(repolens_extract_citations 'fix src/a.sh:1,src/b.sh:2 now')"
assert_has_line "first comma-adjacent citation extracts" 'src/a.sh:1' "$adjacent"
assert_has_line "second comma-adjacent citation extracts" 'src/b.sh:2' "$adjacent"
assert_lacks_line "boundary delimiter is stripped from the citation" \
  ',src/b.sh:2' "$adjacent"
paren="$(repolens_extract_citations 'see (src/foo.sh:10-12) here')"
assert_has_line "parenthesized line-range citation extracts without the delimiter" \
  'src/foo.sh:10-12' "$paren"
multiline="$(repolens_extract_citations "$(printf 'first line\nsrc/late.sh:5 trailing')")"
assert_has_line "citation at the start of a later line extracts" \
  'src/late.sh:5' "$multiline"

echo ""
echo "=== Case 9: missing '+' route on disk — verifier never falls back to the root twin ==="

# Project C: only the unrelated root twin exists, with enough lines to satisfy
# the citation if the truncated twin were stat'ed instead of the named route.
PROJECT_C="$TMP/project-c"
mkdir -p "$PROJECT_C"
printf 'twin line one\ntwin line two\ntwin line three\n' > "$PROJECT_C/page.svelte"
missing_entry="$(jq -n --arg body 'The regression is at src/routes/+page.svelte:2' '{body:$body}')"
missing_reason="$(filing_verify_cluster_citations "$PROJECT_C" "$missing_entry" 2>/dev/null)"
missing_rc=$?
assert_failure "citation to a missing '+' route fails even when a longer root twin exists" "$missing_rc"
assert_eq "failure reason names the complete '+' path, never the twin" \
  'src/routes/+page.svelte:2 file not found' "$missing_reason"

echo ""
echo "=== Case 10: '~' home-path tokens are rejected whole, never a suffix citation ==="

# The suffix path exists on disk and is allowlisted, so only whole-token
# rejection of the unsupported '~' character keeps both consumers closed.
mkdir -p "$PROJECT_C/src"
printf 'echo hi\n' > "$PROJECT_C/src/a.sh"
printf '["src/a.sh"]\n' > "$SCOPE_FILE"
tilde_body='Try ~/src/a.sh:1 for the fix'
tilde_extracted="$(repolens_extract_citations "$tilde_body")"
assert_eq "'~' token yields no citation at all" "" "$tilde_extracted"
branch_scope_verify_body "$tilde_body" >/dev/null 2>&1
assert_failure "scope rejects '~' citation even when the suffix path is allowlisted" "$?"
tilde_entry="$(jq -n --arg body "$tilde_body" '{body:$body}')"
filing_verify_cluster_citations "$PROJECT_C" "$tilde_entry" >/dev/null 2>&1
assert_failure "citation check rejects '~' citation even when the suffix file exists" "$?"

echo ""
echo "=== Case 11: unsupported bare token characters cannot validate suffix twins ==="
printf '["page.svelte"]\n' > "$SCOPE_FILE"
for bad_path in 'src/$route/page.svelte' 'src/routes/!page.svelte' \
    'src/routes/&page.svelte' 'src/routes/?page.svelte' \
    'src/routes/*page.svelte' 'src/routes/épage.svelte' \
    'src/routes/[page.svelte' 'src/routes/(page.svelte' \
    'src/100%page.svelte' 'src/a#page.svelte' 'src/x=page.svelte'; do
  bad_body="The regression is at $bad_path:1"
  assert_eq "$bad_path yields no suffix citation" "" "$(repolens_extract_citations "$bad_body")"
  branch_scope_verify_body "$bad_body" >/dev/null 2>&1
  assert_failure "$bad_path cannot pass scope using the root twin" "$?"
  bad_entry="$(jq -n --arg body "$bad_body" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_C" "$bad_entry" >/dev/null 2>&1
  assert_failure "$bad_path cannot pass citation verification using the root twin" "$?"
done
quoted_bad="$(repolens_extract_citations 'See `src/routes/!page.svelte:1`')"
assert_has_line "backticks preserve punctuation in a complete path" \
  'src/routes/!page.svelte:1' "$quoted_bad"

# Both files exist and are allowlisted, so only rejecting the whole '+'-glued
# token keeps its valid-looking halves from passing either consumer.
printf '["src/a.sh","page.svelte"]\n' > "$SCOPE_FILE"
glued_body='See src/a.sh:1+page.svelte:2 for the fix'
assert_eq "'+'-glued citations yield neither half" "" \
  "$(repolens_extract_citations "$glued_body")"
branch_scope_verify_body "$glued_body" >/dev/null 2>&1
assert_failure "scope rejects '+'-glued citations even when both files are allowlisted" "$?"
glued_entry="$(jq -n --arg body "$glued_body" '{body:$body}')"
filing_verify_cluster_citations "$PROJECT_C" "$glued_entry" >/dev/null 2>&1
assert_failure "citation check rejects '+'-glued citations even when both files exist" "$?"

echo ""
echo "=== Case 12: formatted citations remain visible to both consumers ==="
printf '["page.svelte"]\n' > "$SCOPE_FILE"
for formatted in "'page.svelte:1'" '**page.svelte:1**' '*page.svelte:1*' \
    '_page.svelte:1_' '__page.svelte:1__' '~~page.svelte:1~~' \
    '<page.svelte:1>' 'page.svelte:1:' 'page.svelte:1!' 'page.svelte:1?' '("**page.svelte:1**")'; do
  assert_eq "$formatted extracts the complete citation" 'page.svelte:1' \
    "$(repolens_extract_citations "See $formatted")"
  branch_scope_verify_body "$formatted" >/dev/null 2>&1
  assert_success "$formatted passes scope for its actual path" "$?"
  formatted_entry="$(jq -n --arg body "$formatted" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_C" "$formatted_entry" >/dev/null 2>&1
  assert_success "$formatted verifies the actual line" "$?"

  # A formatted supporting citation must not disappear behind a valid anchor.
  supporting="${formatted//page.svelte:1/src\/routes\/+page.svelte:999}"
  mixed_body="page.svelte:1 and $supporting"
  branch_scope_verify_body "$mixed_body" >/dev/null 2>&1
  assert_failure "$formatted cannot hide an out-of-scope supporting path" "$?"
  mixed_entry="$(jq -n --arg body "$mixed_body" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_A" "$mixed_entry" >/dev/null 2>&1
  assert_failure "$formatted cannot hide an out-of-range supporting line" "$?"
  missing="${formatted//page.svelte:1/src\/missing.sh:1}"
  missing_entry="$(jq -n --arg body "page.svelte:1 and $missing" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_A" "$missing_entry" >/dev/null 2>&1
  assert_failure "$formatted cannot hide a missing supporting file" "$?"
done

echo ""
echo "=== Case 13: separators cannot expose an unsupported path suffix ==="
printf '["page.svelte"]\n' > "$SCOPE_FILE"
for bad_token in 'src/routes/,page.svelte:1' 'src/routes/;page.svelte:1' \
    'src/routes/,;page.svelte:1' 'src/routes/,**page.svelte:1**' \
    'page.svelte:1,src/routes/;page.svelte:1' \
    '~page.svelte:1~' '**src/routes/*page.svelte:1**' "'src/routes/!page.svelte:1'"; do
  assert_eq "$bad_token yields no suffix citation" "" \
    "$(repolens_extract_citations "$bad_token")"
  branch_scope_verify_body "$bad_token" >/dev/null 2>&1
  assert_failure "$bad_token cannot pass scope using the root twin" "$?"
  bad_entry="$(jq -n --arg body "$bad_token" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_C" "$bad_entry" >/dev/null 2>&1
  assert_failure "$bad_token cannot verify using the root twin" "$?"
done
for list in 'page.svelte:1,src/routes/+page.svelte:2' \
    'page.svelte:1;src/routes/+page.svelte:2' \
    "'page.svelte:1',**src/routes/+page.svelte:2**" \
    '(page.svelte:1,src/routes/+page.svelte:2)' \
    '**page.svelte:1,src/routes/+page.svelte:2**' \
    'page.svelte:1,;'; do
  expected='page.svelte:1'
  if [[ "$list" == *src/routes/* ]]; then
    expected="$(printf 'page.svelte:1\nsrc/routes/+page.svelte:2')"
  fi
  assert_eq "$list preserves complete citation-list members" "$expected" \
    "$(repolens_extract_citations "$list")"
done

echo ""
echo "=== Case 14: excluded inline spans cannot fabricate a bare path ==="
printf '["page.svelte","src/routes/+page.svelte"]\n' > "$SCOPE_FILE"
for fabricated in 'page.svelte:1`note`' 'src/routes/`note`+page.svelte:1' \
    'page.svelte:1https://example.com/note'; do
  assert_eq "$fabricated cannot join text around an excluded span" "" \
    "$(repolens_extract_citations "$fabricated")"
  branch_scope_verify_body "$fabricated" >/dev/null 2>&1
  assert_failure "$fabricated cannot pass scope with a fabricated path" "$?"
  fabricated_entry="$(jq -n --arg body "$fabricated" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_A" "$fabricated_entry" >/dev/null 2>&1
  assert_failure "$fabricated cannot verify a fabricated path" "$?"
done
# Unsupported filename characters remain usable in complete backtick citations.
for separator in ',' ';'; do
  quoted_path="src/routes/${separator}page.svelte"
  printf 'actual separator filename\n' > "$PROJECT_A/$quoted_path"
  printf '["%s"]\n' "$quoted_path" > "$SCOPE_FILE"
  quoted_body="\`$quoted_path:1\`"
  assert_eq "quoted $separator filename remains complete" "$quoted_path:1" \
    "$(repolens_extract_citations "$quoted_body")"
  branch_scope_verify_body "$quoted_body" >/dev/null 2>&1
  assert_success "quoted $separator filename passes its own scope" "$?"
  quoted_entry="$(jq -n --arg body "$quoted_body" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_A" "$quoted_entry" >/dev/null 2>&1
  assert_success "quoted $separator filename verifies its actual source" "$?"
done

echo ""
echo "=== Case 15: mixed quoted/bare lists validate every supporting citation ==="
for separator in ',' ';'; do
  for list in "\`page.svelte:1\`${separator}src/routes/+page.svelte:2" \
      "src/routes/+page.svelte:2${separator}\`page.svelte:1\`" \
      "**\`page.svelte:1\`${separator}src/routes/+page.svelte:2**" \
      "\`src/routes/,page.svelte:1\`${separator}src/routes/+page.svelte:2"; do
    supporting='src/routes/+page.svelte:2'
    assert_has_line "$list preserves its bare supporting reference" "$supporting" \
      "$(repolens_extract_citations "$list")"
    printf '["page.svelte","src/routes/,page.svelte"]\n' > "$SCOPE_FILE"
    branch_scope_verify_body "$list" >/dev/null 2>&1
    assert_failure "$list cannot hide an out-of-scope supporting path" "$?"
    mixed_entry="$(jq -n --arg body "$list" '{body:$body}')"
    filing_verify_cluster_citations "$PROJECT_A" "$mixed_entry" >/dev/null 2>&1
    assert_success "$list verifies both actual sources" "$?"
    printf '["page.svelte","src/routes/,page.svelte","src/routes/+page.svelte"]\n' > "$SCOPE_FILE"
    branch_scope_verify_body "$list" >/dev/null 2>&1
    assert_success "$list passes scope when both paths are allowlisted" "$?"

    for invalid in 'src/missing.sh:1' 'src/routes/+page.svelte:999'; do
      invalid_list="${list//$supporting/$invalid}"
      assert_has_line "$invalid_list retains the invalid supporting citation" "$invalid" \
        "$(repolens_extract_citations "$invalid_list")"
      invalid_entry="$(jq -n --arg body "$invalid_list" '{body:$body}')"
      filing_verify_cluster_citations "$PROJECT_A" "$invalid_entry" >/dev/null 2>&1
      assert_failure "$invalid_list cannot hide invalid supporting evidence" "$?"
    done
  done
done

# A quoted path containing spaces or punctuation is one complete list member.
printf 'quoted source\n' > "$PROJECT_A/file with spaces"
mixed_body='`file with spaces:1`,page.svelte:1;`src/routes/;page.svelte:1`'
assert_eq "quoted spaces and separators preserve all mixed-list members" \
  "$(printf 'file with spaces:1\npage.svelte:1\nsrc/routes/;page.svelte:1')" \
  "$(repolens_extract_citations "$mixed_body")"

# Excluded spans and marker-like user text must still reject the complete token.
for invalid_list in '`note`,page.svelte:1' '`12:30`,page.svelte:1' \
    '`12:30-40`;page.svelte:1' '`https://example.com/a.sh:1`,page.svelte:1' \
    '`ssh://example.com/a.sh:1`,page.svelte:1' \
    '`ftp://example.com/a.sh:1`;page.svelte:1' \
    '@quoted@,page.svelte:1' '@quoted`note`,page.svelte:1' \
    'src/`scope/file.sh:1`,page.svelte:1'; do
  assert_lacks_line "$invalid_list cannot expose a bare suffix" 'page.svelte:1' \
    "$(repolens_extract_citations "$invalid_list")"
done

echo ""
echo "=== Case 16: malformed supporting lists invalidate the whole finding ==="
printf '["page.svelte"]\n' > "$SCOPE_FILE"
for malformed in 'src/missing.sh:1,garbage' 'src/routes/+page.svelte:999;garbage' \
    'garbage,src/missing.sh:1' '`src/missing.sh:1`,garbage' \
    '`page.svelte:1`,garbage' '**src/missing.sh:1,garbage**' \
    'src/routes/,page.svelte:1' 'src/`scope/file.sh:1`,page.svelte:1'; do
  malformed_body="page.svelte:1 and $malformed"
  repolens_extract_citations "$malformed_body" >/dev/null 2>&1
  assert_failure "$malformed reports an extraction error despite a valid anchor" "$?"
  branch_scope_verify_body "$malformed_body" >/dev/null 2>&1
  assert_failure "$malformed cannot bypass scope with a separate anchor" "$?"
  malformed_entry="$(jq -n --arg body "$malformed_body" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_A" "$malformed_entry" >/dev/null 2>&1
  assert_failure "$malformed cannot bypass live-source checks with a separate anchor" "$?"
done
prose_body='page.svelte:1 and ordinary,prose;lists plus step:1,notes'
branch_scope_verify_body "$prose_body" >/dev/null 2>&1
assert_success "ordinary prose lists do not invalidate a finding" "$?"
prose_entry="$(jq -n --arg body "$prose_body" '{body:$body}')"
filing_verify_cluster_citations "$PROJECT_A" "$prose_entry" >/dev/null 2>&1
assert_success "ordinary prose lists preserve live-source verification" "$?"

mkdir -p "$TMP/malformed-findings"
printf 'page.svelte:1 and src/missing.sh:1,garbage\n' > "$TMP/malformed-findings/invalid.md"
branch_scope_filter_directory "$TMP/malformed-findings"
assert_eq "malformed evidence remains preserved for inspection" \
  'page.svelte:1 and src/missing.sh:1,garbage' \
  "$(cat "$TMP/malformed-findings/invalid.md.out-of-scope")"
assert_eq "quarantine records the malformed-list reason" 'malformed citation list in body' \
  "$(cat "$TMP/malformed-findings/invalid.md.out-of-scope.reason")"

echo ""
echo "=== Case 17: failed whole-list normalization preserves malformed evidence ==="
printf '["page.svelte"]\n' > "$SCOPE_FILE"
for separator in ',' ';'; do
  for format in "'%s'" '"%s"' '*%s*' '**%s**' '_%s_' '__%s__' '~~%s~~' '<%s>'; do
    supporting_path='src/missing.sh:1'
    supporting="${format//%s/$supporting_path}"
    notes="${format//%s/notes}"
    for malformed in "$supporting$separator$notes" "$notes$separator$supporting"; do
      malformed_body="page.svelte:1 and $malformed"
      repolens_extract_citations "$malformed_body" >/dev/null 2>&1
      assert_failure "$malformed retains an extraction error after normalization" "$?"
      branch_scope_verify_body "$malformed_body" >/dev/null 2>&1
      assert_failure "$malformed cannot hide out-of-scope evidence behind an anchor" "$?"
      malformed_entry="$(jq -n --arg body "$malformed_body" '{body:$body}')"
      filing_verify_cluster_citations "$PROJECT_A" "$malformed_entry" >/dev/null 2>&1
      assert_failure "$malformed cannot hide a missing supporting file" "$?"
    done
  done
  for supporting in '**src/routes/+page.svelte:999**' '**`src/missing.sh:1`**'; do
    malformed_body="page.svelte:1 and $supporting${separator}**notes**"
    repolens_extract_citations "$malformed_body" >/dev/null 2>&1
    assert_failure "$supporting reports malformed supporting evidence" "$?"
    malformed_entry="$(jq -n --arg body "$malformed_body" '{body:$body}')"
    filing_verify_cluster_citations "$PROJECT_A" "$malformed_entry" >/dev/null 2>&1
    assert_failure "$supporting cannot bypass line/quoted-file checks" "$?"
  done

  # The first interpretation sees an unformatted middle citation and unmatched
  # outer wrappers. A valid whole-list interpretation must still be accepted.
  printf '["page.svelte","src/routes/+page.svelte","scope/file.sh"]\n' > "$SCOPE_FILE"
  expected="$(printf 'page.svelte:1\nscope/file.sh:1\nsrc/routes/+page.svelte:2')"
  for format in "'%s'" '"%s"' '*%s*' '**%s**' '_%s_' '__%s__' '~~%s~~' '<%s>'; do
    list_body="page.svelte:1${separator}src/routes/+page.svelte:2${separator}scope/file.sh:1"
    list="${format//%s/$list_body}"
    extracted="$(repolens_extract_citations "$list")"
    assert_success "$list accepts complete whole-list formatting" "$?"
    assert_eq "$list retains all three citation identities" "$expected" "$extracted"
    branch_scope_verify_body "$list" >/dev/null 2>&1
    assert_success "$list verifies every allowlisted path" "$?"
    formatted_entry="$(jq -n --arg body "$list" '{body:$body}')"
    filing_verify_cluster_citations "$PROJECT_A" "$formatted_entry" >/dev/null 2>&1
    assert_success "$list verifies all actual sources" "$?"
  done
  printf '["page.svelte"]\n' > "$SCOPE_FILE"
done

malformed_body='page.svelte:1 and **src/missing.sh:1**,**notes**'
printf '%s\n' "$malformed_body" > "$TMP/malformed-findings/formatted.md"
branch_scope_filter_directory "$TMP/malformed-findings"
assert_eq "formatted malformed evidence is preserved verbatim" "$malformed_body" \
  "$(cat "$TMP/malformed-findings/formatted.md.out-of-scope" 2>/dev/null)"
assert_eq "formatted malformed evidence retains its rejection reason" 'malformed citation list in body' \
  "$(cat "$TMP/malformed-findings/formatted.md.out-of-scope.reason" 2>/dev/null)"

echo ""
echo "=== Case 18: nested formatting follows the citation behavior table ==="
# docs/citation-validation.md rows N1-N6: both member orders, both separators,
# and each outer/member formatting composition must retain every citation.
formats=("'%s'" '"%s"' '*%s*' '**%s**' '_%s_' '__%s__' '~~%s~~' '<%s>' '(%s)' '[%s]')
for outer in "${formats[@]}"; do
  for inner in "${formats[@]}"; do
    for separator in ',' ';'; do
      first="${inner//%s/src\/missing.sh:1}"
      second="${inner//%s/page.svelte:1}"
      for members in "$first$separator$second" "$second$separator$first"; do
        list="${outer//%s/$members}"
        assert_has_line "N1 $list preserves the supporting reference" 'src/missing.sh:1' \
          "$(repolens_extract_citations "$list")"
      done
    done
  done
done

# Check real consumers on representative compositions; parser checks above
# cover the full wrapper cross-product without repeating filesystem work.
printf '["page.svelte"]\n' > "$SCOPE_FILE"
while IFS='|' read -r row body expected extract_status scope_status live_status; do
  rc=0
  extracted="$(repolens_extract_citations "$body")" || rc=$?
  assert_eq "$row extraction status" "$extract_status" "$rc"
  if [[ "$expected" != error ]]; then
    assert_eq "$row complete citations" "${expected//;/$'\n'}" "$extracted"
  fi
  rc=0
  branch_scope_verify_body "$body" >/dev/null 2>&1 || rc=$?
  assert_eq "$row scope status" "$scope_status" "$rc"
  rc=0
  entry="$(jq -n --arg body "$body" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_A" "$entry" >/dev/null 2>&1 || rc=$?
  assert_eq "$row live-source status" "$live_status" "$rc"
done <<'CASES'
N2|"**page.svelte:1**,**page.svelte:1**"|page.svelte:1|0|0|0
N3|page.svelte:1 and "**src/missing.sh:1**,**page.svelte:1**"|page.svelte:1;src/missing.sh:1|0|1|1
N4|"**page.svelte:1**;**src/missing.sh:1**" and page.svelte:1|page.svelte:1;src/missing.sh:1|0|1|1
N5|page.svelte:1 and <__src/routes/+page.svelte:999__;__page.svelte:1__>|page.svelte:1;src/routes/+page.svelte:999|0|1|1
N6|page.svelte:1 and ("**src/routes/+page.svelte:2**,**page.svelte:1**")|page.svelte:1;src/routes/+page.svelte:2|0|1|0
N7|page.svelte:1 and "**src/missing.sh:1**,**notes**"|error|1|1|1
N8|'__notes__;__src/missing.sh:1__' and page.svelte:1|error|1|1|1
N9|page.svelte:1 and <**`src/missing.sh:1`**,**notes**>|error|1|1|1
N10|page.svelte:1 and "**`page.svelte:1`**,**src/missing.sh:1**"|page.svelte:1;src/missing.sh:1|0|1|1
N11|page.svelte:1 and '**src/routes/;page.svelte:1**'|error|1|1|1
N12|page.svelte:1 and "**ordinary**,**prose**"|page.svelte:1|0|0|0
N13|page.svelte:1 and "**src/routes/!page.svelte:1**"|page.svelte:1|0|0|0
N14|page.svelte:1 and "**src/`note`missing.sh:1**"|page.svelte:1|0|0|1
CASES

# N15: scope rejection preserves the exact evidence and names the actual path.
nested_body='page.svelte:1 and "**src/missing.sh:1**,**page.svelte:1**"'
printf '%s\n' "$nested_body" > "$TMP/malformed-findings/nested.md"
branch_scope_filter_directory "$TMP/malformed-findings"
assert_eq "N15 nested evidence is preserved verbatim" "$nested_body" \
  "$(cat "$TMP/malformed-findings/nested.md.out-of-scope" 2>/dev/null)"
assert_eq "N15 nested rejection names the supporting path" 'out-of-scope citation: src/missing.sh' \
  "$(cat "$TMP/malformed-findings/nested.md.out-of-scope.reason" 2>/dev/null)"

# repolens-r8-p1-1: closing/opening ticks from distinct spans are not a quote.
printf '["page.svelte"]\n' > "$SCOPE_FILE"
for body in 'src/routes/`note`page.svelte:1`detail`' '`note`page.svelte:1`detail`'; do
  extracted="$(repolens_extract_citations "$body")"
  assert_eq "distinct code spans cannot manufacture a suffix citation" "" "$extracted"
  rc=0
  branch_scope_verify_body "$body" >/dev/null 2>&1 || rc=$?
  assert_failure "manufactured suffix cannot pass branch scope" "$rc"
  rc=0
  entry="$(jq -n --arg body "$body" '{body:$body}')"
  filing_verify_cluster_citations "$PROJECT_A" "$entry" >/dev/null 2>&1 || rc=$?
  assert_failure "manufactured suffix cannot pass live verification" "$rc"
done
assert_eq "an independent actual quoted citation survives earlier code spans" \
  'page.svelte:1' "$(repolens_extract_citations 'src/`note`page.svelte:1`detail` and `page.svelte:1`')"

# Delimiters are whole runs: shorter ticks inside a span are literal text.
for ticks in '`' '``' '```' '````'; do
  body="See ${ticks}src/routes/+page.svelte:1-2${ticks}"
  assert_eq "complete citation survives $ticks delimiters" \
    'src/routes/+page.svelte:1-2' "$(repolens_extract_citations "$body")"
  printf '["src/routes/+page.svelte"]\n' > "$SCOPE_FILE"
  rc=0
  branch_scope_verify_body "$body" >/dev/null 2>&1 || rc=$?
  assert_success "whole-run quote passes scope: $ticks" "$rc"
  entry="$(jq -n --arg body "$body" '{body:$body}')"
  rc=0
  filing_verify_cluster_citations "$PROJECT_A" "$entry" >/dev/null 2>&1 || rc=$?
  assert_success "whole-run quote verifies its own lines: $ticks" "$rc"

  body="${ticks}src/routes/+page.svelte:1${ticks} and ${ticks}src/missing.sh:1${ticks}"
  assert_eq "whole-run quotes retain supporting reference: $ticks" \
    $'src/missing.sh:1\nsrc/routes/+page.svelte:1' "$(repolens_extract_citations "$body")"
  rc=0
  branch_scope_verify_body "$body" >/dev/null 2>&1 || rc=$?
  assert_failure "whole-run support fails scope: $ticks" "$rc"
  entry="$(jq -n --arg body "$body" '{body:$body}')"
  reason="$(filing_verify_cluster_citations "$PROJECT_A" "$entry" 2>/dev/null)"
  assert_eq "whole-run support verifies the missing file: $ticks" \
    'src/missing.sh:1 file not found' "$reason"
done
for body in 'src/routes/``note`page.svelte:1`detail``' \
    'src/routes/```note``page.svelte:1``detail```' \
    'src/routes/````note```page.svelte:1```detail````'; do
  printf '["page.svelte"]\n' > "$SCOPE_FILE"
  assert_eq "shorter interior ticks cannot fabricate a citation: $body" \
    '' "$(repolens_extract_citations "$body")"
  rc=0
  branch_scope_verify_body "$body" >/dev/null 2>&1 || rc=$?
  assert_failure "literal interior ticks cannot pass scope" "$rc"
  entry="$(jq -n --arg body "$body" '{body:$body}')"
  reason="$(filing_verify_cluster_citations "$PROJECT_A" "$entry" 2>/dev/null)"
  assert_eq "literal interior ticks cannot verify a suffix file" \
    'no citations found in body' "$reason"
done

finish
