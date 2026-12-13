# Changelog

All notable changes to RepoLens will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- `--agent pi` / `--agent pi/<model>`: native support for the [pi coding agent](https://pi.dev). RepoLens drives it non-interactively with `pi -p --mode text --no-session --no-approve -- "<prompt>"` (plain-text output for the DONE-streak detector, no saved sessions, and project-local `.pi/` resources of the audited repository ignored). `pi/<model>` adds `--model <model>` and accepts pi's `provider/id[:thinking]` form; the provider prefix and thinking suffix are stripped for cost estimation, and bare `pi` is priced as a Sonnet-class `pi-default`. New `REPOLENS_AGENT_TIMEOUT_PI` sets a pi-specific timeout, and both forms are valid `--agent-override` targets.

### Fixed

- Use GNU `gnutimeout` for agent timeouts on Ubuntu 26.04+, whose default uutils `timeout` sends the kill-grace SIGKILL only to the agent and left its TERM-ignoring child processes running.

- Preserve meta prompt failure details when diagnostic writes fail, and restore lens completion tracking before the between-round handoff (#432).

- Log lens prompt-render abort-marker write failures (#431).

- Allocate the task-hours test run directory with `mktemp` and arm its cleanup only after allocation succeeds, so the test can no longer delete a pre-existing run directory with a similar name (#430).

- Preserve local finding file permissions, including special mode bits, when dedupe rewrites metadata and receipts, using GNU/BSD-compatible mode copying; leave the original unchanged if mode lookup or application fails (#568).

- Restore the saved polish issue limit on resume unless an explicit replacement is supplied, preventing previously withheld shortlists from exceeding the run cap (repolens-r18-p4-2).

- Terminate finding-registry validation on incomplete input reads, preserving prior JSONL and CSV output instead of looping on a stale valid record (repolens-r18-p11-1).

- Keep failed live-verifier body reads retryable, including failures after partial output, instead of permanently retiring a valid finding or accepting an incompletely read body (repolens-r18-p10-3).

- Preserve branch-review candidates and rejection reports when manifest entry input fails, returning a retryable error instead of publishing an empty successful batch. Report retained private-stage paths if cleanup also fails (repolens-r18-p4-3, repolens-r18-p10-2).

- Reject failed live-snippet input as retryable instead of admitting unverified citations for publication (repolens-r18-p4-1).

- Keep failed live-citation list input retryable, preventing skipped source verification from approving a finding (repolens-r18-p10-1).

- Fail filing admission and completion when manifest length or cluster-ID reads fail, preserving retry eligibility instead of accepting a partial or empty batch (repolens-r18-p2-1).

- Preserve custom local status values beginning with `duplicate` during dedupe and canonical promotion; retire only the complete managed scalar while retaining its spaced-key compatibility (repolens-r16-p10-2).

- Retain round-digest rendering write failures even when later output succeeds, preserving the previous complete digest and permitting a repaired retry instead of publishing partial findings (repolens-r16-p10-1).

- Preserve trailing content quotes and apostrophes in plain Generic delivery titles, keeping the complete title in exported Markdown and the finding registry (repolens-r16-p9-2).

- Stream manifest entries into registry serialization instead of passing their complete evidence bodies as command arguments, so valid large findings retain JSONL and CSV output (repolens-r16-p7-1).

- Preserve a previous scope-rejection diagnostic when quarantine publication fails, restoring its saved bytes and retaining a recovery copy with its path if restoration itself fails (repolens-r16-p6-2).

- Bind relative local-finding roots to the caller’s working directory before registry ingestion, so Markdown reports resolve their source links from the report location, including paths with spaces, URL-special characters and trailing newlines in the working directory. Keep dedupe’s canonical and contributor links relative to that root, and avoid URL host links when called from `/` (repolens-r16-p5-4).

- Publish round digests at their exact path, rejecting directory and directory-symlink destinations with cleaned stages and a repaired retry. Stage hard-capped output before the same portable publisher, preserving normal digest permissions and the previous report on cap preparation failures (repolens-r16-p5-3).

- Preserve commas and spaces within each round-digest source path by formatting complete array members before joining; retain the three-source display limit and empty-source representation (repolens-r16-p5-2).

- Fail registry validation when its input cannot be opened, preserving the previous readable JSONL, CSV and triage reports instead of promoting an unvalidated candidate (repolens-r16-p5-1).

- Require exactly one array of path strings in persisted branch scope; reject multi-document JSON streams before filtering findings or manifests, preserving their evidence for a repaired retry (repolens-r16-p3-3).

- Preserve the complete registry and duplicate provenance when the duplicate-presence staging read fails, including failures after partial output; readable inventories without duplicates remain publishable (repolens-r16-p3-2).

- Preserve literal template expressions in bug reports and specifications when composing prompts, including the original scope passed to between-round orchestration, while still expanding the surrounding template slots (repolens-r16-p3-1).

- Preserve Generic delivery and triage reports when an existing rounds root is unavailable or loses its symlink target during enumeration, including finalization after failed rounds; repaired and genuinely empty inventories remain publishable (repolens-r16-p9-1).

- Treat citation-scanner, sorting and scope-membership execution errors (including shell input setup failures) as retryable, preserving valid synthesis candidates and saved results instead of publishing false rejections. Keep scanner failures and action-evidence serialization errors retryable through mandatory live citation/snippet revalidation and cross-link action classification, including output filtering when the caller disables `pipefail`, preserving saved receipts and preventing duplicate posts after repair (repolens-r16-p8-2).

- Preserve published synthesis results and the complete pending candidate when the initial scope-filter manifest read fails; keep genuinely invalid input rejected (repolens-r16-p8-1).

- Preserve non-ASCII text in registry finding identities using frozen Unicode 3.2 NFC and fixed ASCII rules, so independent findings retain JSONL/CSV records across Python versions and locales. Existing ASCII IDs remain stable, including boundary punctuation; malformed UTF-8 title bytes become separators without blocking local registry refreshes. Non-ASCII case and punctuation remain literal, and existing non-ASCII IDs may change on rebuild (repolens-r16-p7-3).

- Preserve the last round digest when its findings inventory root is a dangling or looping symlink, or a non-directory, including roots that become unavailable between validation and enumeration (repolens-r16-p7-2).

- Retire spaced managed duplicate-status keys when a local finding becomes canonical, including quoted values, so registry rebuilding retains exactly one actionable finding (repolens-r15-pr534-fn-1).

- Preserve custom local status metadata without duplicate YAML keys; derive duplicate classification from complete owned receipts and validated current links, including quoted status keys, legacy notes, promotion and stale-link recovery. Bound receipt ownership to its closing sentinel so appended user notes remain intact and do not cancel duplicate classification (repolens-r15-pr536-custom-status).

- Journal Generic delivery preparation before copying finding content, so retries reclaim backups and staged projections left by process death; catchable preparation failures trigger immediate cleanup. Recover pending preparation with this revision or newer before downgrading to an older reader (repolens-r15-p8-5).

- Preserve the last complete round digest when final finding sorting or sorted-input redirection fails, including sort failures after producing output (repolens-r15-p7-3).

- Replace spaced local contributor-provenance keys during dedupe, removing stale root contributors while preserving nested user metadata (repolens-r15-pr534-fn-2).

- Replace stale local duplicate links whose YAML keys have whitespace before the colon, preventing duplicate actionable findings after registry rebuilding (repolens-r15-p7-2).

- Retire stale triage reports after a successful empty non-local registry rebuild; preserve saved registry/reports after failures before current synthesis acceptance, retain accepted findings after filing/accounting failures, and restore the report set on catchable interruption during retirement (repolens-r15-p7-1).

- Reject directory and directory-symlink CSV destinations with portable exact-path publication, propagate projection failure to the registry caller, and remove failed stages for a repaired retry (repolens-r15-p5-2).

- Decode single-line double-quoted YAML escapes before publishing Generic titles, preserving terminal newlines and Unicode separators, excluding trailing comments, and retaining literal backslashes in other scalar styles. Keep admission metadata and digest/verifier identities unchanged, and retain prior deliveries if decoding fails (repolens-r15-p4-1).

- Reject directory and symlink obstructions for saved Cross-Link payloads, and use portable exact-path replacement for promotion and rollback so candidates and recovery bytes cannot be nested outside their artifact paths (repolens-r15-p3-1).

- Exclusively allocate Polish URL receipt stages to avoid pre-existing predictable symlink collisions and reject staged sources observed to be non-regular or symlinks; keep uncertain POST reservations on staging failure. Run directories must remain trusted against concurrent stage replacement (repolens-r15-p8-4).

- Treat quoted empty domain/lens attribution with YAML comments as missing metadata, preserving directory fallback and preventing incomplete drafts from exhausting the local issue budget (repolens-r15-p8-2).

- Preserve verification, synthesis manifests and actions when an existing rounds root is a dangling or looping symlink, resolves to a non-directory, or becomes unavailable during inventory enumeration; only absent or readable empty roots publish empty results (repolens-r15-p8-1).

- Replace synthesis manifests at their exact path on both empty and model-result publication, rejecting directory obstructions while retaining the previous publication in recovery until a repaired retry succeeds (repolens-r15-p7-4).

- Fail dispatch and meta-handoff parsing on unreadable or failed lens-registry enumeration or prompt lookup errors (including empty registry input and denied directory traversal) instead of silently dropping requested lenses; preserve accepted work for a repaired resume (repolens-r15-p6-4).

- Propagate failed root-frontmatter scalar reads through Generic delivery and round digests, preserving delivered findings, ownership receipts and the last complete digest on empty or partial parser failures (repolens-r15-p6-3).
  Round digests also reject failed category and suspect-file list reads before replacing the saved digest.

- Treat failed branch-scope body extraction as retryable IO instead of rejecting or silently accepting a finding from partial output; preserve saved publications and the complete pending proposal (repolens-r15-p6-2).

- Preserve saved synthesis manifest, actions and rejection report on accepted-scope staging, serialization, aggregation, candidate replacement and stream cleanup failures; restore the previous report if candidate replacement fails, and keep the complete candidate pending for retry (repolens-r15-p6-1, repolens-r15-p8-3).

- Exclusively allocate Human Review report stages so pre-existing predictable symlinks cannot redirect report output or become the published report (repolens-r15-p5-1).

- Ignore unterminated lens-completion receipts in resume, status and attempt counts; lock readers during tail repair, support long dispatch identities, normalize padded platform line counts, and roll back partial appends before retry (repolens-r15-p2-1).

- Retain Generic delivery journals through terminal cleanup, so process death after commit or successful rollback cannot orphan owned backup stages; resume cleans only the recorded stages without changing public files (repolens-r14-p4-2).

- Fail Polish issue emission on a missing or incomplete staged group inventory, retaining completed receipts for retry while preserving deliberate budget stops and interruption status (repolens-r14-p4-1).

- Quarantine and restore ordinary and Cross-Link receipts with exact-path replacement so directory races at either rename boundary cannot nest or replace the saved receipt (repolens-r14-p3-1).
  Release the ordinary receipt's read-only governor even when cancellation rollback fails, allowing reattestation after receipt repair without repeating the POST.

- Reject non-regular or symlink Polish URL markers before recovering budget or resolving uncertain POST attempts; preserve saved state until the receipt is reconciled and refuse directory races during exact-path receipt publication (repolens-r14-p2-2).

- Publish complete branch-scope rejection reports atomically using uniquely created rejection/report stages and retain the retryable candidate, saved manifest and actions on report staging/aggregation/publication failure, cleaning stages for a repaired retry (repolens-r14-p7-2).

- Ignore documentation and incomplete ordinary finding metadata, including YAML-null or empty attribution with comments, when reconciling the local issue budget, preserving directory fallback, quoted values and severity filtering so investigations are not skipped by a README or draft (repolens-r14-p6-1).

- Traverse an explicitly symlinked rounds directory in verification and synthesis so readable findings cannot be replaced by false empty results (repolens-r14-p5-4).

- Preserve the previous round digest when finding source reads or the segment parser fail with an IO error, while continuing to skip readable malformed drafts (repolens-r14-p5-2).

- Preserve the previous round digest when finding enumeration fails or its staged inventory is incomplete, keeping filesystem paths intact through NUL framing (repolens-r14-p5-1).

- Preserve finding registries and CSV output when SHA-256 identity generation fails or returns a malformed digest (repolens-r14-p2-1).
  Skip triage and human-review rendering until the current invocation successfully rebuilds the registry, including on non-local resumes.

- Preserve full out-of-scope manifest proposals above exec argument limits and fail safely if their rejection report cannot be serialized (repolens-r13-p6-4).

- Count per-round lens completion receipts in attempt totals and resume deltas for multi-round runs, discarding partial counts from failed receipt reads.

- Clear recovered LENS/GENERIC dispatch-read stop reasons on explicit resume while preserving previous attempt history, allowing successful completed runs to leave the incomplete-run retention set (repolens-r13-p1-1).

- Keep saved synthesis results recoverable until a validated replacement is published, including branch reviews. Cancellation before publication restores the previous files, including prior absence after cross-link staging, cancellation after publication preserves the replacement and returns the signal status, and failed attempts retain a recovery snapshot until a successful retry. Obsolete backup cleanup failures warn without blocking a valid result (repolens-r13-p5-1).

- Fail round-digest generation on failed or partial lens-registry reads, preserving the last digest for a repaired retry instead of publishing a false empty findings inventory (repolens-r13-p6-5).

- Replace indentless root `also_reported_by` sequences completely during local dedupe, preserving nested provenance, canonical metadata and idempotent retries instead of leaving orphan YAML list items (repolens-r13-p6-3).

- Preserve ordinary and cross-link success receipts when their quarantine marker is a directory or symlink, retaining the completed-POST guard and allowing saved receipt reattestation on resume instead of restoring a container as a receipt. Fail dispatch when quarantining a saved ordinary or cross-link receipt fails, so later actions left pending are not silently reported as completed. An ordinary quarantine failure releases queued reservations and stops cross-link admission (repolens-r13-p3-2).

- Normalize Generic source frontmatter root indentation before adding projection headers, preserving high severity, explicit type and complexity through registry/CSV/report publication and retry while retaining nested provenance and body content (the segment parser adds a missing final newline; source evidence stays unchanged) (repolens-r12-p4-1, repolens-r12-p6-1).

- Quarantine branch-scope rejections to exact file destinations, refusing existing directories, symlinks and same-inode hard links so rejected findings cannot be recursively re-ingested or moved outside the selected tree; preserve sources for a repaired retry (repolens-r13-p3-1/p4-1/p6-1).

- Preserve separate nonlocal bugreport finding files for attributed investigations of the same lens, so completed dispatches cannot overwrite each other (repolens-r13-p2-1). Pass the actual run log root to verification and synthesis so separate project checkouts consume the preserved findings. JSON-escape that root in verifier and synthesizer schema examples so backslashes, quotes and control characters preserve the same paths.

- Read Generic delivery and round-digest metadata only from the root frontmatter mapping, so nested provenance cannot lower severity, override trusted lens identity, or remove an existing high-priority projection on resume. Nested ownership markers no longer block delivery retries (repolens-r12-p4-2).

- Promote certified handoffs and private parser outputs to their exact paths, refusing directory races instead of silently placing dispatch files inside directories and falling back to old investigations (repolens-r12-p3-2).

- Reject incomplete saved dispatch reads across LENS, CUSTOM, GENERIC and directive-presence parsing before executing any entry, stopping rounds safely on EIO and retaining resumable handoffs without parent-side read loops or source-sized here-string temporary files (repolens-r12-p1-1).

- Refuse symlinked scope-rejection diagnostic destinations and publish diagnostics atomically on GNU and BSD/macOS, staging beside each finding across nested mount boundaries and preserving external files and pending findings for retry (repolens-r12-p5-5).

- Read local canonical metadata only from the root frontmatter mapping, preserving directory fallbacks and stable finding identities when dedupe adds nested contributor provenance. Preserve root indentation when replacing dedupe fields so indented findings also rebuild correctly, and leave files intact if their frontmatter delimiters become incomplete before marking (repolens-r11-p5-1).

- Bind static round-digest trust to registered domain/lens pairs, requiring explicit dispatch for Generic/Custom investigators with colliding static names (repolens-r11-p4-4).

- Reject directory and directory-symlink destinations in standalone local registry building, preserving the target and cleaning staging files. Keep standalone library imports working after a caller changes directories (repolens-r11-p3-1).

- Retire saved verification decisions before synthesis when resuming with `--no-verifier`, and stop safely if cleanup fails (repolens-r11-p5-2).

- Apply the shared local finding cap to Generic segments, stop additional investigators when it is spent, retain the cap on resume, and recover ordinary usage from the explicit destination. Keep incomplete drafts resumable, admit accounting from the delivery plan before publication, and isolate temporary plans from overlapping output scans during parallel runs, including when TMPDIR points inside the scanned tree. Failed requested Generic delivery now reports failure with a nonzero exit and a resume hint while preserving completed work and previous reports (repolens-r11-p4-5).

- Distinguish verifier IDs for multiple findings with identical metadata and citations in the same source, retaining existing first-block IDs and independent verdicts (repolens-r11-p4-3).

- Reject incomplete Branch-Scope manifest streams before filtering or publication, preserving the complete manifest, saved rejection report and cross-link actions through synthesis failures for retry (repolens-r11-p4-2).

- Abort Generic delivery on failed or partial private snapshot reads, preserving delivered findings, receipts and local reports until a successful retry (repolens-r11-p4-1).

- Preserve local registry and action reports when required multi-round synthesis fails, including retries that retain an older manifest, preventing rejected raw findings from becoming new tasks (repolens-r11-p2-1).

- Preserve canonical duplicate paths with quotes, whitespace and line breaks through YAML-safe serialization and JSON-string decoding, retaining one actionable finding and contributor provenance. Preserve decoded trailing line feeds so unindexed targets cannot suppress a different finding (repolens-r10-p3-2, repolens-r10-p5-1).

- Reject staged-source appends that report read errors when assembling the registry, including after partial output, preserving the last JSONL, CSV and triage reports for a successful retry (repolens-r10-p2-1).

- Fail verification and synthesis on incomplete finding inventories, retaining saved results until successful enumeration and preserving legitimate empty-run behavior (repolens-r10-p4-1).
  Stop before synthesis when verifier preparation fails with saved decisions, check saved-result cleanup, and retain synthesis output on interruption during enumeration.
  Restore saved synthesis output when retiring either the manifest or cross-link actions fails.

- Abort local registry rebuilding on private snapshot read failures, retaining the last complete publication while still skipping readable malformed frontmatter (repolens-r10-p3-1).

- Reject failed or partial source reads during citation verification before admitting publication, while preserving valid unterminated lines ending in spaces (repolens-r10-p1-1).

- Apply branch-scope filtering through an explicit symlink finding root, matching registry ingestion without following nested symlinks (repolens-r9-p3-3).

- Preserve empty contributor fields and literal filename bytes in canonical local-dedupe provenance, including relative paths under backslash-containing output roots and YAML-safe escapes for Unicode controls and line breaks (repolens-r9-p3-2).

- Encode finding and contributor paths in all Markdown report links so spaces and special filename characters resolve to their original files; keep label markup literal and flatten label line breaks without changing destinations (repolens-r9-p2-3).

- Reject directory and directory-symlink destinations for HUMAN_REVIEW.md, preserving the target and reporting write failure instead of placing reports inside it. Standalone rendering also works after sourcing the library by a relative path and changing directories, retaining the source repository's security-domain configuration (repolens-r9-p2-2).

- Include actually dispatched generated Custom investigators in round digests while retaining exact domain/lens trust checks (repolens-r9-p2-1).

- Keep opaque URL tokens out of citation-list validation for uppercase and custom URI schemes, allowing independently grounded findings and cross-link comments to publish (repolens-r9-p1-1).

- Deliver each Generic investigator finding into explicit local output, with source/segment provenance, stable identities and retryable publication; respect severity and dispatch eligibility, handle large evidence, roll back cancellation at mutation boundaries, recover process-interrupted publication on resume, and keep overlapping-output resumes idempotent without duplicate private-manifest representations (repolens-r9-p4-2).

- Reserve Polish remote attempts before POST, atomically save complete URL receipts, and stop retries without a saved URL receipt, preventing duplicate shortlist creation and run-wide cap overruns after receipt-write failure (repolens-r9-p4-1).

- Preserve valid Markdown findings, synthesized manifest proposals, saved filing receipts and existing reports when branch scope is missing, invalid or unreadable. Verify the complete finding directory before quarantining rejections; retain pending synthesis evidence and retry from current drafts after scope repair without permanent filing failures (repolens-r9-p4-3).

- Preserve the local finding registry, CSV and reports when a staged file list disappears or cannot be fully read, and allow a repaired resume to refresh them (repolens-r9-p3-1).

- Stop resume on unreadable lens completion receipts (including path lookup failures), preserving accepted meta handoffs and preventing repeated agent work. Receipt matching also works when temporary-file writes are unavailable (repolens-r9-p1-2).

- Propagate every meta-dispatch write failure before promoting a restored handoff, preserving the accepted dispatch, hypotheses and success certificate for retry after ENOSPC (repolens-r8-p3-2). Saturated handoffs also reject a failed header write.

- Reject incomplete Branch-Scope file enumeration before filtering or rebuilding local reports, preserving the previous registry and reports until a successful retry (repolens-r8-p3-1).
  Also reject an unavailable or incompletely read staged list before checking findings and save quarantine reasons before moving findings, keeping failed writes retryable.

- Run startup receipt reconciliation in the signal-receiving parent, preserving saved success receipts and summary counts and stopping further reads on cancellation, including signals at the final startup handoff (repolens-r8-p2-4).

- Reject Generic runtime destinations with filename limits below 128 bytes before investigator invocation, preserving pending work for resume. Bound Generic heartbeat keys on supported smaller filesystems and enforce simulated limits across runtime artifact tests.

- Verify nested Generic findings recursively and distinguish their verifier IDs by relative source path, preserving separate verdicts for dispatches that cite the same code.

- Preserve separate Generic findings for distinct dispatch tuples that share a canonical slug, including different anchors, exclusions and normalized focus text.

- Bound generated Generic artifact names by the destination filesystem limits, reserving the findings file extension and using a stable hash of the complete slug. Preserve full investigation attributes and resume identity; keep rounds pending when identity generation fails (repolens-r8-p2-3).

- Give Generic investigators their generated ID and exact findings path, and include their dispatched findings in round digests while continuing to reject undispatched generated IDs.

- Keep shortened Generic IDs valid so round digests retain their findings.

- Keep every explicitly requested specification required during prompt composition, so a disappearing file stops the next lens and remains resumable in audit and spec-change as well as greenfield (repolens-r8-p1-3).

- Preserve successful Polish issue receipts and counters across sequential HUP/INT/TERM, and restore the run-wide issue budget from saved receipts on resume (repolens-r8-p2-1, repolens-r8-p2-2).
- Recover interrupted Polish summary counts from saved receipts on resume, including when the issue cap is exhausted or the shortlist is empty.

- Preserve parsed citation and complete code-span boundaries when binding snippets, including emphasized and repeated quoted references, so embedded reference text cannot skip evidence checks.

- Verify each same-line citation against its own attached code snippet, including repeated references, before publishing issues or cross-links (repolens-r8-p1-2).

- Respect complete inline backtick-span boundaries when extracting citations, preventing unrelated path suffixes from passing branch scope while retaining double-backtick and fenced supporting references for validation (repolens-r8-p1-1).

- Keep local duplicate links relative and preserve actionable status and contributor provenance when library callers supply trailing slashes or a symlinked output root (repolens-r7-p2-3).

- Keep certified meta restoration streaming while checking complete producer reads, avoiding response-sized shell buffers and repeated resume allocation failures; stage derived files until reads and parsing succeed.

- Preserve accepted meta dispatch, hypotheses and saturation across parse-time output read failures; parse a verified private snapshot with checked complete reads, reject late content changes and keep failed restores pending without extra model calls or rounds. Reject failed hypothesis writes before publishing partial results (repolens-r7-p3-2).

- Preserve the complete local finding registry, CSV and reports when an individual Markdown finding cannot be read, including during branch-review scope filtering. Parse each successfully read file from an owner-only temporary snapshot (repolens-r7-p2-2, repolens-r7-p3-1).

- Propagate rate-limit and no-progress lens failures even when their abort marker cannot be written, keeping failed rounds resumable (repolens-r7-p1-1, repolens-r7-p2-1).

- Keep the default-rounds baseline test portable to BSD date by using its native parsing options when GNU date parsing is unavailable, and preserve numeric result summaries for test runners (repolens-r6-p3-3).

- Report failure and clean staged Markdown when a triage report output path is a directory or a symlink to one, preserving existing directory contents even if a directory appears during promotion; check the Python report prerequisite before starting sequential audits (repolens-r6-p2-5).

- Restore ordinary success receipts when quarantine is cancelled, reserve historical attempts before quarantine so failed restoration cannot repeat a POST, release read-only governors after failed quarantine moves, and stop saved-response reconciliation before admitting a new remote read after cancellation (repolens-r6-p3-1, repolens-r6-p3-2).

- Stop cancelled meta calls before dispatch even when rendering fails, retain accepted handoffs on output/certificate read errors while regenerating missing output, and preserve quoted dispatch attributes (including rationale separators and embedded attribute text) and distinct pipe-valued tuples (repolens-r6-p1-1, repolens-r6-p2-2, repolens-r6-p2-3, repolens-r6-p2-4).

- Preserve the previous local finding registry and triage reports when finding-tree enumeration fails (repolens-r6-p2-1).

- Preserve saved cross-link success receipts and stage both body and banner payloads during interrupted reattestation, rolling back interrupted quarantine and failed or cancelled payload promotion; release fresh unsent reopen reservations even when banner generation fails; quarantine completed validation failures and stop final receipt recount reads after cancellation (repolens-r5-p1-2, repolens-r5-p2-1).

- Stop prompt composition on failed spec, explicit file-backed context, or remote-execution partial reads, including a required greenfield spec that disappears during composition; discard partial content and leave failed dispatches resumable (repolens-r5-p1-4).

- Keep default-round dry-run baselines independent of calendar-driven pricing warnings by pinning the test pricing clock; retain the production freshness checks.

- Preserve fallback finding metadata, types and IDs when local report directories are supplied with trailing slashes or through a symlinked root, including nested dispatch findings.

- Keep completion receipts per full lens dispatch so different role, focus, anchor, or exclusion investigations of the same lens run and resume independently; isolate their captures, local findings and heartbeats, serialize long receipt writes, propagate receipt persistence failures, allocate captures portably on macOS, and retire stale canonical heartbeats from older attributed runs (repolens-r5-p1-1).

- Propagate persistent lens agent failures through the callback even when the abort marker cannot be written, and keep unstarted lenses visible as skipped after sequential callback or parallel admission failures (repolens-r5-p1-3).

- Resolve relative manifest source and contributor links from the audited project so generated reports work when RepoLens is launched from another directory.

- Keep synthesized local manifests authoritative for default round output so verified-away findings do not return through raw Markdown, preserve custom-output findings and manifest source links/duplicate provenance, and remove stale triage reports after successful empty local rebuilds (repolens-r4-p2-3, repolens-r4-p2-4).

- Stop receipt reconciliation after parent cancellation, including sequential runs and interrupted preflight validation, without quarantining saved success receipts or reading later issues (repolens-r4-p2-2).

- Keep semaphore reservations independent for short dispatch tuples whose punctuation sanitizes to the same filename (repolens-r4-p2-1).

- Keep saved meta-handoff fingerprints independent of the invocation directory's Git object format and inherited Git repository variables, including existing SHA-1/SHA-256 success certificates, avoiding repeated model calls on resume (repolens-r3-p1-1).

- Check cancellation between local registry JSON assembly and duplicate grouping, preserving the previous complete output and the accepted signal's exit code.

- Restore local duplicate marks to actionable registry records when title edits or current similarity thresholds no longer place them with their live canonical. Reuse transitive grouping, preserve markdown evidence, and omit unsupported contributor claims.

- Omit retained duplicate-report links from the human-review digest when current report generation fails. Report failed triage-report replacements accurately and remove their temporary files.

- Generate triage reports before the opted-in human-review digest so fresh runs and resumes include the available duplicate-report link.

- Preserve contributor evidence from colliding canonical registry records so duplicate reports retain every validated group while keeping the winning record's other fields.

- Keep finalization guards compatible with the existing triage and forge-rollup regression checks while preserving cancellation checks, and describe generated reports without triggering the README draft-marker check.

- Install returning HUP/INT/TERM handlers before final artifact and summary persistence so early cancellation still publishes the reconciled attempt, latest-result pointer and single Cursor completion event (repolens-r3-p2-2).

- Stop optional finalization work at cancellation boundaries, including receipt readback and local dedupe loops. Preserve previous accounting counts when recounting is interrupted, keep saved receipts intact, and regenerate deferred artifacts on resume.

- Check cancellation before local duplicate grouping. Rebuild the local finding registry before review artifacts so fresh runs and the first successful resume generate current reports; preserve markdown duplicate marks in the registry and actionable lists.

- Retain canonical findings when identical registry IDs collapse. Exclude marked duplicates from human-review budgets with explicit provenance accounting, and skip local review consumers after a failed registry rebuild.

- Restore local findings to actionable review when their duplicate mark has no live direct canonical in the current tree, including after scope filtering. Preserve the markdown evidence and accept contributor links only to parsed non-duplicate findings.

- Keep post-round filing in the parent process so cancellation stops later callbacks and cleans up the owned workers (repolens-r3-p2-1). Guard setup and polling against returning signal traps, stop sequential and cross-link admission after cancellation, release fresh cross-link reservations when dispatch observes cancellation before POST (including interrupted body-write failures), and return a failed dispatch on cross-link cancellation. Document that immediate sequential signal exits can retain unsent reservations for manual reconciliation. Skip the cgroup regressions on unsupported local hosts while requiring both setup and parent-filing cancellation in containment CI.

- Preserve attempt-start diagnostics when a late signal requires reconciliation and the later ledger write fails.

- Retain accepted finalization signals across concurrent quota or child-sleep recovery, preserving the parent signal outcome and stop reason.

- Reconcile every accepted finalization signal, including sequences that return to the original signal, so attempt stop reasons agree with the summary and exit code.

- Preserve HUP/INT/TERM outcomes through final rendering and result persistence, reconciling one attempt entry and the latest-result pointer before freezing the outcome for a single Cursor completion event and process exit. Continuation notices reflect persisted history, including after write failures (repolens-r2-p1-4).

- Stop before lens dispatch when heartbeat path hashing fails, keeping the lens pending without writing temporary files outside the run directory. Disabled heartbeats skip path hashing.

- Bound semaphore filenames by bytes so custom dispatches with multibyte focus text remain usable in parallel rounds.

- Retire legacy long-lens heartbeats when completed rounds skip their lens callbacks, and separate hashed semaphore keys from short caller-supplied IDs.

- Retire legacy heartbeat files when resuming long lens IDs, and hash long custom-lens and bookkeeping filenames with standard SHA-256 tools so sequential runs do not require Python.

- Keep long custom-lens collision filenames within the destination filesystem limit while preserving existing valid IDs on resume; use bounded internal keys for their semaphore and heartbeat files.

- Preserve custom investigation IDs when reordered categories have no ASCII slug, reusing matching legacy fallback IDs across numbering gaps.

- Avoid SIGPIPE false failures in changelog mode checks when the document grows.

- Reuse custom-lens IDs on resume without losing distinct same-category prompts or dispatch attributes; propagate materialization failures so requested investigations cannot disappear into a completed round, and clear the failure reason on retry. Atomic staging accepts long valid lens filenames (repolens-r2-p1-2, repolens-r2-p1-3).

- Stop polish ranking, later shortlist posts/drafts and verifier admission after a parent interruption, including signals during rendering, body promotion or prompt preparation. Preserve successful in-flight issue receipts and signal exit codes through empty batches and failed operations (repolens-r2-p1-1).

- Preserve parent interruption through post-round synthesis and filing failures, and prevent a new filing batch after cancelled synthesis (repolens-r1-p1-2).

- Stop prompt composition on failed or partial lens reads, preventing agent dispatch and keeping the lens resumable (repolens-r1-p1-1).

- Scope callback fail-fast behavior to lens rounds, preserving governed filing batches. Clear previous interruption diagnostics on explicit resume, stop interrupted saved-handoff recovery, and retain a run-failure reason when diagnostics cannot be saved (#438).

- Preserve the current parent interruption through final rate-limit resolution and filing-accounting errors, including signals during diagnostic I/O; recover child sleep signals only when the parent has no interruption.

- Retire an older accepted handoff before running newly pending lenses so interruption cannot reuse stale selection or saturation on the next resume (review of #438).

- Stop interrupted rounds after successful parallel cleanup and preserve signal-specific attempt diagnostics over concurrent prompt or rate-limit failures, even when summary writes fail (review of #438).

- Stop lens and meta agent dispatch when a base template cannot be read, discard partial reads, and retain failed lens status for retry with `--resume` (review of #427/#429, #428). Keep callback and collection failures authoritative when diagnostics cannot persist, and retry missing between-round handoffs before completing a round. Reuse verified successful handoffs after partial completion writes, preserve saturation and signal stop reasons, and match attributed dispatches against canonical lens completions.

- Reject unsupported file-like citations in cross-link actions including conventional root files and references alongside valid anchors, even when independent parent evidence is valid. Preserve citation-free prose, opaque URLs, comma-terminated timestamps, and backtick samples across lines when they contain no recognized source citations. Recognized citations inside fences still undergo live-source and branch-scope checks (review of #418, #437).

- Reject unsupported bare citation tokens and malformed comma/semicolon lists as a whole, preventing unrelated suffix files from validating. Malformed lists containing citations fail validation even with a separate valid anchor or a failed alternative formatting interpretation. Preserve nested formatting around lists and their members, validate supporting references in mixed bare/backtick lists, and prevent excluded inline spans from joining into fabricated paths (review of #418, #436).

- Reuse one fresh open-issue snapshot per reopen-suggestion enact pass, including lookup failures, while preserving comment actions, exact-title deduplication, creation budgets, and receipt verification (#423).
- Use a short, dedicated scratch path for parallel filing test fixtures, and exercise recursion guards with isolated suites that verify skipped meta-tests, failure reporting, and exit status (#426).
- Keep parallel process-scope control sockets usable with long temporary-directory paths. Recursion-guard orphan checks now distinguish actual test/make processes from command arguments that mention them.
- Make GitHub issue and comment URL comparisons locale-independent while preserving case-insensitive scheme, host and repository matching and exact `/issues/` and `#issuecomment-` literals. Cross-link tests now exercise the real comment validator (#422).
- Keep test-runner child stdin separate from its suite-discovery stream, preventing skipped suites and missed failures.

- Direct template rendering now uses the one-hour default for invalid `TASK_HOURS` values, matching the polish renderer. CLI arguments and saved resume values still require positive integers (#424).
- Correct contributor instructions to distinguish the frozen agent inventory from the live lens registry and update test-suite size and runtime estimates (#414).
- Bare `file:line` citations containing `+` (e.g. SvelteKit's `src/routes/+page.svelte:1`) are now extracted with their complete path instead of being truncated to the suffix after `+`, and bare tokens carrying any other unsupported character are rejected whole rather than validated as a suffix citation — branch-scope and citation verification can no longer accept a finding against a different file than the one named ([#410](https://github.com/TheMorpheus407/RepoLens/issues/410)).

- Reopen suggestions now run a fresh, complete exact-title dedup check against the repository's open issues before reserving new-issue budget or posting, so a `suggest-reopen` run no longer files a second `[reopen-candidate] consider re-opening #N` issue when one from a prior run already exists. A hit suppresses the create without charging `MAX_ISSUES` or claiming the existing issue as newly created, lookup failures or malformed/truncated results fail closed, and the one-shot create with exact readback (never retrying an ambiguous POST) is unchanged when no candidate exists ([#412](https://github.com/TheMorpheus407/RepoLens/issues/412)).

- Accept canonical GitHub repository casing when verifying created issues and cross-link comments, while keeping repository and issue identity checks (#411).

- Grouped polish issue acceptance criteria now honor the configured task-hours budget, including resumed runs (#413).

- Keep remote branch-review drafts separate from verified issue counts, enforce creation limits in the filing governor (including uncertain attempts and reopen suggestions), and reconcile counts and deferred work on resume.

- Resolve remote branch-review refs and revision expressions through local aliases in the temporary clone, retaining both resolved commits before checkout so `HEAD`-relative refs keep their original meaning. Qualified branch refs, tags, and commit SHAs use Git's normal resolution rules.

- Resume branch reviews of remote URLs at the saved commit before applying read-only isolation, including when refs are omitted or the remote branch has advanced. Preserve explicit ref checks, the original delta, and the saved task-hour cap.

- Keep process-scope supervisors alive when an RPC client disconnects or cannot receive its reply, preserving worker cleanup and parent-death monitoring; completed scope destruction still shuts down cleanly without a delivered reply.

- Clear inherited parent EXIT cleanup before parallel worker enrollment, so default heartbeat trap restoration cannot delete a shared remote clone while sibling lenses are still running. Callback cleanup and parent-owned scope collection remain active.

- Restore log-lens test fixtures to the required existing-run resume contract, retain core utilities in the CI-like agent-free PATH on NixOS, and run CI on harness integration branches before publication (#405).

- Branch reviews of remote project URLs clone full history and all branches, then check out an explicit review head before analysis, so merge-base resolution works (#400).

- OpenCode invocations use `--auto` so non-interactive lenses can write findings to output directories outside the audited repository; explicit permission denials remain enforced (#409).

- Parallel workers now use verified Linux cgroup v2 scopes with gated self-enrollment, retained kernel identities, pidfd TERM, shared-grace recursive KILL, and confirmed empty-scope cleanup. GNU timeout groups, new sessions, early wrapper exits, and inherited output writers remain contained; unsupported hosts fail before callbacks unless explicit sequential fallback was selected. Required Linux containment CI covers system Bash and Bash 4.0 ([#407](https://github.com/TheMorpheus407/RepoLens/issues/407), [#408](https://github.com/TheMorpheus407/RepoLens/issues/408)).

- Synthesized filing now uses a deterministic governor: live citation verification, fresh duplicate checks, exact provider readbacks, atomic reservations, and permanent attempt markers replace the privileged filing agent. Invalid or stale success markers cannot bypass the gate; unsupported structured adapters fail before mutation ([#406](https://github.com/TheMorpheus407/RepoLens/issues/406)).
- Branch-review findings are mechanically filtered against the pinned changed-file set before counting and synthesis and again before publication. Remote branch lenses produce drafts for governed filing; rejected proposals remain available with scope diagnostics ([#403](https://github.com/TheMorpheus407/RepoLens/issues/403)).

- `branch-review --local` now preserves the regression finding contract—`[REGRESSION][SEVERITY]` titles, `Introduced By` / `Before / After`, exact complexity metadata, and validation evidence—instead of also presenting the generic `[SEVERITY]` audit-file contract; ordinary local audit output is unchanged ([#402](https://github.com/TheMorpheus407/RepoLens/issues/402))
- `branch-review` regression findings now use the same implementation-effort routing contract as audit findings: each issue selects exactly one 1-5 complexity tier, applies the matching `repolens/complexity/<n>` label, and records `- **Complexity:** <n> (<Descriptor>)` in its body, while RepoLens pre-creates the five labels for branch-review runs ([#404](https://github.com/TheMorpheus407/RepoLens/issues/404))
- `branch-review` resume now fails fast when a non-empty run's persisted review head is not the checked-out commit, preventing its frozen delta from being paired with a different working tree. Check out the persisted head or start a new branch review; matching-head and empty-delta resumes are unchanged ([#398](https://github.com/TheMorpheus407/RepoLens/issues/398))
- `branch-review` resume now restores the persisted head ref in provenance output and rejects an explicitly supplied `--branch-head` whose ref spelling differs from the manifest, matching `--branch-base` drift handling. Omitting the flag restores the persisted spelling; repeating that spelling passes the ref check, while an alternate name for the same commit is rejected ([#399](https://github.com/TheMorpheus407/RepoLens/issues/399))
- `config/agent-pricing.json` refreshed to current Anthropic pricing (2026-05-24): corrected `claude-opus-4-6` from $15/$75 to $5/$25 per MTok, added `claude-sonnet-4-6` ($3/$15) and `claude-opus-4-7` ($5/$25), and updated the default model for `--agent claude` from `claude-sonnet-4-5` to `claude-sonnet-4-6`. Cost estimates shown by `--dry-run` and the confirmation prompt are now within ±10% of current published pricing ([#249](https://github.com/TheMorpheus407/RepoLens/issues/249))
- Parallel rate-limit aborts now preserve operator-visible terminal state: lens-level provider quota aborts finish as `status.json.state: "rate-limit-pending"` with CLI exit `3`, while SIGHUP, SIGINT, or SIGTERM during a rate-limit retry sleep finish as `interrupted` with the corresponding stopped reason and exit code `129`, `130`, or `143` ([#276](https://github.com/TheMorpheus407/RepoLens/issues/276))
- Greenfield planning now refreshes current backlog state before every planner iteration: forge runs read all currently open issues, `--local` runs read current draft markdown files, and planning stops instead of filing blind when forge backlog checks are unavailable ([#285](https://github.com/TheMorpheus407/RepoLens/issues/285))

### Changed

- `--resume` now accepts **no run id** and auto-selects the run to continue: it picks the most recent interrupted run under `logs/` (by directory mtime) and resumes it, logging `Auto-resuming latest interrupted run: <run-id>`, so you no longer have to hunt for the id among near-empty rate-limited attempt dirs. Only genuine resume candidates qualify — completed/clean runs and retired (`supersede`d) runs are never auto-picked — and when none exists RepoLens stops with `No interrupted run found to resume; pass an explicit run id or start a fresh run.` (non-zero exit, no fresh run dir created). Explicit `--resume <run-id>` is unchanged, and `--resume --dry-run` now previews the auto-selected run instead of mis-parsing the flag as the run id ([#373](https://github.com/TheMorpheus407/RepoLens/issues/373))
- `clean` (and the `REPOLENS_AUTO_CLEAN` startup prune) now also protects a run from age-based pruning when its **most recent continuation attempt did not finish cleanly** — i.e. the run was rate-limited, interrupted, or failed on its last attempt — even when its `status.json`/`summary.json` would otherwise look clean. This stops a mid-continuation run from being silently pruned out from under an in-progress `--resume`, and such a run also becomes eligible for `--resume` with no run id (auto-select of the latest interrupted run). A run whose most recent attempt finished cleanly stays prunable by age as before, older runs that predate the continuation ledger are unaffected, and `--remove-incomplete` still overrides this to remove resume candidates ([#376](https://github.com/TheMorpheus407/RepoLens/issues/376))
- The default `--max-parallel` is now nproc-aware when the flag is unset: it resolves to `clamp(detected CPU cores, 8, 32)`, so small and CI hosts keep today's `8` while many-core machines scale up to `32` for a faster fan-out. An explicit `--max-parallel` is always authoritative and is never re-clamped — you can deliberately run below `8` or above `32` — and an invalid value (non-positive-integer) is now rejected at startup with a clear error instead of misbehaving deep in execution. Because a higher default trips provider rate limits sooner, pin the value down on small account tiers. The new `REPOLENS_NPROC` environment variable pins the detected core count (`clamp(REPOLENS_NPROC, 8, 32)`, parsed base-10) for deterministic runs, estimates, and tests; when unset, RepoLens detects cores via `nproc`/`getconf` and falls back to a floor of `8` ([#367](https://github.com/TheMorpheus407/RepoLens/issues/367))
- Polish mode now collects structured JSON suggestions, writes `logs/<run-id>/polish/ranked-suggestions.json`, and emits one `[POLISH]` lens-scoped polishing shortlist per lens with ranked top-N suggestions (default 3) and a voice-fit justification for each listed item. Forge runs create remote shortlist issues; `--local` runs write grouped markdown drafts under `logs/<run-id>/polish/filed/` ([#301](https://github.com/TheMorpheus407/RepoLens/issues/301), [#302](https://github.com/TheMorpheus407/RepoLens/issues/302))

### Added

- `--task-hours <n>` configures the target maximum human implementation effort per issue (default: 1 hour), including local output and synthesized findings; resumed runs retain the saved value (#397).

- `--agent copilot`: native support for the GitHub Copilot CLI as an agent, invoked through `gh copilot` (the `gh` CLI auto-downloads the Copilot CLI on first run if it isn't already on `PATH`, so only `gh` itself plus an active Copilot subscription is required). RepoLens drives it non-interactively with `gh copilot -- -p "<prompt>" --allow-all-tools --allow-all-paths --allow-all-urls --no-ask-user --no-color -s`, reusing the same DONE-streak, timeout, and cost-estimate machinery as every other agent. `copilot/<model>` pins a specific model via `--model`, the new `REPOLENS_AGENT_TIMEOUT_COPILOT` environment variable sets a Copilot-specific per-invocation timeout with the usual precedence, `--dry-run` prices bare `copilot` as a Sonnet-class model (actual model varies by plan), and `copilot`/`copilot/<model>` are also accepted as `--agent-override` targets.
- `--mode branch-review`: a regression-only review pass over a branch. It takes `--branch-base <ref>` (required; `--branch-head <ref>` defaults to `HEAD` and must be the checked-out commit, since lenses read the working tree) and reviews exactly what the head introduced on top of the merge base it shares with the base ref. The delta uses **three-dot** semantics — `git diff <merge-base> <head>`, equivalent to `base...head` — so commits that exist only on the base are never reported as branch changes, which a two-dot diff would surface as phantom "the branch deleted this" regressions. Lenses must clear a two-part discriminator before filing: the defect fails at the head *and* passed at the merge base, so pre-existing problems stay out of scope no matter how severe they look. Findings are filed with a `[REGRESSION]` title prefix and a `regression:<domain>/<lens>` label, keep `--min-severity` active, and see the full code-analysis lens fleet (the same set as `audit`). The full patch is persisted once to `logs/<run-id>/branch-diff.txt` and a bounded provenance manifest (base/head/merge-base SHAs, name-status, diffstat) to `logs/<run-id>/branch-manifest.md`; only the manifest is transported into prompts, as UNTRUSTED escaped data, so a multi-MB branch never inflates every lens prompt. An empty delta is a valid, successful no-op run that files nothing, and unresolvable refs, unrelated histories (no merge base, with a shallow-clone hint), and a non-checked-out `--branch-head` all fail fast with actionable messages ([#396](https://github.com/TheMorpheus407/RepoLens/issues/396))
- Native Cursor backends: `--agent cursor` runs unattended through Cursor CLI with subscription-backed Auto routing, while `cursor/<model>` pins a plan model. `--agent cursor-ide` covers the distinct Cursor IDE/Composer use case through an explicit local filesystem handoff—random request ids, atomic hashed completion markers, invocation-private response snapshots, substantive lens-evidence validation, durable machine events, timeout detection, and normal RepoLens resume state—without requiring `cursor-agent`. Validation and downstream consumption use the same snapshotted bytes, and project citations cannot escape through symlinked path components. IDE handoffs require `--local` and run sequentially because Cursor exposes no supported unattended Composer API. All Cursor variants receive the subscription quota/cost view; the design is informed by the linked RepoLens Cursor Edition fork ([#390](https://github.com/TheMorpheus407/RepoLens/issues/390))
- `okf-compliance` content lens for focused audits of coherent documentation corpora against OKF v0.2. It distinguishes strict conformance defects from version migration and optional readiness improvements, and requires a concrete cataloging, reuse, provenance, navigation, or maintenance benefit before recommending adoption ([#387](https://github.com/TheMorpheus407/RepoLens/issues/387))
- Multi-file specifications for `greenfield` and `spec-change`: use `--spec-dir` with repeatable or comma-separated `--spec-glob` and `--spec-exclude` filters plus an optional `--spec-entry`. RepoLens defaults to recursive Markdown selection, resolves a deterministic entry-first/file-sorted bundle, preserves source paths for planning provenance and conflict reporting, shows the resolved set under `--dry-run`, and persists a manifest and combined snapshots under `logs/<run-id>/`. Bundle resume restores only frozen specification selection: authorization and output routing must be repeated through the current `--mode`, `--local`/`--forge`, optional `--output`, and `--yes` flags, which interruption hints now include. The existing `--spec <file>` workflow remains supported and is mutually exclusive with `--spec-dir` ([#389](https://github.com/TheMorpheus407/RepoLens/issues/389))
- Task-complexity estimation (1-5) and routing labels on findings: the audit model now estimates the **implementation effort to fix** each finding on a 1-5 scale (`1` Trivial, `2` Easy, `3` Medium, `4` High, `5` Critical/Complex) — orthogonal to severity, since a `critical` leaked secret may be a one-line fix (1) while a `low` cross-cutting refactor may be a major change (4). Audit findings (single-pass `audit` and multi-round `bugreport` synthesis) and `branch-review` regression findings carry a `repolens/complexity/<1-5>` label and a `- **Complexity:** <n> (<Descriptor>)` body line, and the finding registry gains an optional `complexity` field (integer 1-5 or `null`) in `findings.jsonl` plus a `complexity` column appended at the end of `findings.csv`. This lets downstream automation route each fix to a cost/capability model tier by label (e.g. `gh issue list --label repolens/complexity/1`) instead of guessing from the domain. The value is authored by the model, never computed by RepoLens; an absent or out-of-range estimate is stored as `null` (rejected, never clamped). No mode outside `audit`, `bugreport`, and `branch-review` emits a complexity estimate ([#385](https://github.com/TheMorpheus407/RepoLens/issues/385), [#404](https://github.com/TheMorpheus407/RepoLens/issues/404))
- `<agent>/<model>` model pinning for the native agents: `claude/<model>`, `codex/<model>`, and `antigravity/<model>` now select a specific model the same way `opencode/<model>` always has, so you can run a cheap, fast model (e.g. `--agent claude/claude-haiku-4-5`) or target a newly released one without waiting for RepoLens to hardcode it. The model string is passed straight to the underlying CLI, the `/<model>` forms are also valid `--agent-override` targets, and the `spark`/`sparc` presets keep no suffix (use `codex/<model>` to choose a Codex model). Cost estimation no longer falls back to an arbitrary high default for an unknown model: a model RepoLens has exact pricing for is priced directly, and any other is approximated from keywords in its name — `flash`/`haiku`/`mini`/`8b`/`lite`/`nano` price as cheap, `opus`/`ultra`/`preview` as premium, everything else as standard ([#384](https://github.com/TheMorpheus407/RepoLens/issues/384))
- `--flat-rate` flag (with `REPOLENS_FLAT_RATE` env fallback): cost a run as a flat-rate subscription or free tier (Claude Pro, ChatGPT Plus, Gemini Advanced, Google AI Studio free tier, …) rather than pay-as-you-go tokens. Because the marginal per-token cost for these plans is `$0.00`, the confirmation prompt and `--dry-run` preview show `Estimated cost: ~$0.00` plus the expected number of LLM calls and how much of a typical 3-hour message cap or free-tier rate budget (e.g. Google AI Studio 15 RPM / 1500 RPD) the run will consume, so subscription users can pace or split a large audit instead of locking themselves out mid-run. It suppresses the per-token dollar estimate and the "2–5× higher" disclaimer; with a `$0.00` estimate the `--max-cost` guardrail never trips. Truthy env values (`true`/`1`/`yes`) enable it, and the CLI flag also enables it ([#384](https://github.com/TheMorpheus407/RepoLens/issues/384))
- `--agent antigravity`: native support for the official Google Antigravity CLI as a flagship agent alongside `claude`, `codex`, `spark`/`sparc`, and `opencode`. Install the `agy` binary with `curl -fsSL https://antigravity.google/cli/install.sh | bash` and authenticate via Google sign-in; RepoLens then drives it with the same DONE-streak, timeout, and cost-estimate machinery as every other agent. Its large context window (up to 1M tokens) suits auditing large codebases without splitting them across runs. The new `REPOLENS_AGENT_TIMEOUT_ANTIGRAVITY` environment variable sets an Antigravity-specific per-invocation timeout with the usual precedence (agent-specific > `REPOLENS_AGENT_TIMEOUT` > mode-specific > mode default), `--dry-run` prices it as Gemini 2.5 Pro, and `antigravity` is also accepted as an `--agent-override` target. This supersedes the earlier `--agent gemini` support ([#382](https://github.com/TheMorpheus407/RepoLens/issues/382)), which Google's deprecation of the standalone Gemini CLI for individual users made unusable; `--agent gemini` is no longer accepted ([#383](https://github.com/TheMorpheus407/RepoLens/issues/383))
- `--agent-override <csv>`: route specific domains or individual lenses to a different agent than the global `--agent`, so you can run a cheap model by default and spend a flagship model only where reasoning depth matters — the cost-vs-logic trade-off where a cheap model misses complex cross-file findings while a flagship model is wasteful on trivial domains. Takes comma-separated `key=agent` pairs, where `key` is a domain id or a fully-qualified `domain/lens` (a bare lens id is rejected as ambiguous, since one lens id can appear in multiple domains) and `agent` is any value `--agent` accepts. Precedence is `domain/lens` > `domain` > global `--agent`; the flag may be repeated and its pairs accumulate. Meta agents (synthesis, triage, verification, validation, issue filing) stay on the global `--agent`. An unknown key or invalid agent aborts startup with the offending token named, and when overrides are active the estimated cost shown by `--dry-run` and the confirmation prompt is partitioned per agent alongside the active routing map. Example: `--agent opencode --agent-override security=claude,architecture=claude` ([#380](https://github.com/TheMorpheus407/RepoLens/issues/380))
- `--validate <file>`: a decoupled post-audit validation pass that re-verifies an existing findings artifact with a flagship agent and drops its false positives, without re-running the expensive `DONE×3` lens scan. This lets you scan a large repo cheaply with a "Radar" agent (a local LLM, MiniMax via `opencode`, etc.) and then pay a flagship "Filter" `--agent` only for a fast verification pass. It ingests the RepoLens finding registry `findings.jsonl`, a `manifest.json` JSON array, or a single JSON finding object; sends each finding to the flagship with the repository on disk for context; keeps the confirmed findings (findings judged stale are kept but downranked — only false positives are dropped); and writes the cleaned set to `logs/<validate-run>/validated-findings.jsonl`, printing explicit `Findings validated` / `Verified (survivors)` / `Dropped (false positives)` counts. `--validate` short-circuits the run before the lens fan-out and synthesizer and requires `--agent` (the flagship filter) and `--project` (the repo re-read for context). A missing, unreadable, or malformed input errors loudly without dispatching the agent; an empty artifact is a graceful no-op; and an agent failure exits non-zero rather than silently reporting that every finding was a false positive. This first slice emits the cleaned findings file only — it does not yet file the survivors as issues ([#379](https://github.com/TheMorpheus407/RepoLens/issues/379))
- `repolens.sh status <run-id>` and `status.json` now surface the **parent-run + attempts** model, so a run that took several passes reads as one parent that owns multiple attempts rather than a pile of look-alike directories. `status.json` carries a new `attempts` array — each entry has `attempt_id`, `status`, `why_stopped`, and `lenses_completed_this_attempt`, projected from `logs/<run-id>/attempts.json`; an absent, corrupt, or non-array record degrades to `[]` with no error. The human `status` render adds an `attempts:  N  (latest: <status>)` line when a run has taken more than one pass, and a run that finishes after more than one attempt prints a one-line end-of-run note — `This run took N attempts (latest: <status>). Full continuation history: logs/<run-id>/attempts.json`. A single-attempt run shows no attempts line and no note, the flat `logs/<run-id>/` directory layout is unchanged (resume still reuses the same dir), and `--json` status output gains only the additive `attempts` field ([#377](https://github.com/TheMorpheus407/RepoLens/issues/377))
- Resume hint on abort: every resumable exit now prints a single stderr line telling you how to continue the run — beginning with `To resume this run: ./repolens.sh --project <path> --agent <agent> --resume <run-id>` — with the real run id, project path, and agent filled in, followed by the current mode, local/forge boundary, output path, and `--yes` authorization when known. It appears on an interrupted run (SIGHUP/SIGINT/SIGTERM, exit `129`/`130`/`143`), a `rate-limit-pending` finalize (exit `3`) or phase rate-limit abort (exit `1`), and a no-progress or systemic-failure abort (exit `1`). A clean `finished`/`finished-empty` run and the degenerate-broken exit (`2`, a config/quality problem rather than a resumable one) print no hint, and the line is shown at most once per run. This surfaces the existing `--resume` flag at the moment it is needed instead of leaving a rate-limited or interrupted user to discover resume in the docs ([#372](https://github.com/TheMorpheus407/RepoLens/issues/372))
- Startup wall-clock estimate: the confirmation prompt and `--dry-run` preview now print an estimated wall-clock line for a full run — e.g. `Estimated wall-clock: ~4h 30m at --max-parallel 8` — so you can tell how long a fan-out will take before launching it (full runs have taken days, leaving users unsure whether a run was wedged or simply huge). When the estimate exceeds a threshold (default 24h, overridable via `REPOLENS_EST_WARN_HOURS`; `0` disables the warning), RepoLens prints a loud warning listing concrete levers to cut it down: raise `--max-parallel`, pick a faster/cheaper `--agent`, lower `--depth`, scope with `--domain`/`--focus`, or use `--max-issues N` for a spot check. The per-iteration guess feeding the estimate is tunable via `REPOLENS_EST_PER_ITER_SECS` (default `90` seconds). The line is omitted gracefully when no lenses are queued ([#359](https://github.com/TheMorpheus407/RepoLens/issues/359))
- Near-duplicate title-similarity thresholds are now operator-tunable via two environment variables, `DEDUPE_TITLE_SIM_PRIMARY` (default `8500` = 0.85) and `DEDUPE_TITLE_SIM_SECONDARY` (default `6000` = 0.60), both on the Jaccard ×10000 integer scale (`0`–`10000`). Lowering a threshold deduplicates more aggressively; a value above `10000` effectively disables that bar; non-numeric or negative values fall back to the default with a warning instead of crashing. `DEDUPE_TITLE_SIM_SECONDARY` applies only when two findings share the same non-empty location. When both are unset, behavior is byte-for-byte identical to before ([#353](https://github.com/TheMorpheus407/RepoLens/issues/353))
- `repolens.sh status <run-id>` human output now includes a `timing:` line, just after `progress:`, that surfaces the already-computed run timing: how long the run has been going and how much is estimated to remain, with a projected completion timestamp — e.g. `timing:    ~1h 23m elapsed  |  ~4h 12m remaining  (ETA 2026-04-17 11:39:00 UTC)`. So a user watching a multi-day run can tell roughly when it ends without reading `status.json` by hand. When the remaining time is not computable — nothing has completed, the run is in a terminal state, or the snapshot predates ETA tracking — the line shows `remaining unknown` (and `elapsed unknown` for an older snapshot with no timing data) instead of a bogus number. `--json` output is unchanged ([#352](https://github.com/TheMorpheus407/RepoLens/issues/352))
- `--local` runs now also write the canonical finding registry — `logs/<run-id>/final/findings.jsonl` and the flat `findings.csv` — indexing the `NNN-<slug>.md` finding files RepoLens dumps into the output directory. Previously a `--local` audit produced an unindexed tree of markdown with no machine-readable manifest; now each registry record's `markdown_path` resolves to its source file, the registry is written under `final/` (the output directory stays markdown-only), the build is non-fatal (a failure warns and the run still succeeds), and the end-of-run summary prints the index path ([#349](https://github.com/TheMorpheus407/RepoLens/issues/349))
- Per-lens wall-clock timing in `summary.json`: each non-skipped lens object now carries `started_at` and `completed_at` (ISO-8601 UTC) plus an integer `duration_seconds`, so you can tell which lenses dominate a multi-hour run. Skipped lenses report `null` timestamps and `0` duration ([#337](https://github.com/TheMorpheus407/RepoLens/issues/337))
- End-of-run time breakdown: every run now prints a `Time breakdown` section to stdout, just before the `=== RepoLens Run Summary ===` JSON dump, that rolls up the per-lens `duration_seconds`. It reports total wall time, total lens-seconds, the 10 slowest individual lenses, and per-domain duration totals (descending), all human-formatted (e.g. `2h 13m`). Runs whose `summary.json` predates per-lens timing degrade gracefully to a single `Time breakdown: no timing data` line instead of erroring ([#340](https://github.com/TheMorpheus407/RepoLens/issues/340))
- `--human-review` flag (with `REPOLENS_HUMAN_REVIEW` env fallback): the entry point for a forthcoming curated, noise-budgeted human-review digest that renders at finalize time instead of dumping every finding (a full run can emit hundreds). The flag takes no argument, accepts truthy/falsy values via the env fallback (`1`/`true`/`yes`/`on` enable, `0`/`false`/`no`/`off`/empty disable, any other value aborts startup with an error mentioning `REPOLENS_HUMAN_REVIEW`), honors CLI-over-env precedence, and shows the resolved value in `--dry-run` as `Human review: <bool>`. No digest is rendered yet — the bucketing, renderer, and held-back accounting land in follow-up issues ([#325](https://github.com/TheMorpheus407/RepoLens/issues/325))
- `--mode greenfield`: a spec-led backlog planning mode that requires `--spec`, runs the new Greenfield Planning domain, avoids repository code inspection, stays locked to `--rounds 1`, and creates one implementation-sized `[P0]`-`[P3]` issue per invocation until existing issues sufficiently cover the specification ([#283](https://github.com/TheMorpheus407/RepoLens/issues/283))
- `repolens.sh clean` subcommand: removes old run directories under `logs/` by age (`--older-than <dur>`, default `30d`) and count (`--keep-last <n>`, default `50`), with `--dry-run`, `--force`, and `--remove-incomplete`. It uses a strictly positive selector — only run-id-named children of `logs/` carrying `summary.json` or `status.json` are ever considered — keeps resume candidates by default, and always keeps currently-live runs. The confirmation prompt is auto-skipped when stdin is not a terminal. Opt-in startup auto-retention runs the same prune in the background when `REPOLENS_AUTO_CLEAN=true` (`REPOLENS_RETENTION_DAYS` default `30`, `REPOLENS_KEEP_LAST` default `50`) and logs the resolved retention settings at INFO; off by default. Per-lens forensic `iteration-N-TIMESTAMP.txt` captures are now gzipped after a lens finishes, keeping the most recent `REPOLENS_ITERATION_KEEP` (default `3`) uncompressed — this data is never read by synthesis, verification, or `--resume` ([#251](https://github.com/TheMorpheus407/RepoLens/issues/251))
- Pricing staleness warning: when `config/agent-pricing.json` is more than 60 days old, the confirmation prompt and `--dry-run` output emit `[WARN] Pricing data is N days old — estimates may be inaccurate`. The warning is informational and does not block execution ([#249](https://github.com/TheMorpheus407/RepoLens/issues/249))
- `repolens.sh supersede <run-id>` subcommand: explicitly retires a run by writing a `.superseded` marker into `logs/<run-id>/`. A superseded run is skipped by `status` no-arg auto-selection (even when it is the newest) and becomes eligible for `clean` removal without `--remove-incomplete`, while a currently-live run is still never removed. The run id must be a direct `logs/` child and a genuine run dir; ids containing `/`, `.`, or `..` are rejected ([#312](https://github.com/TheMorpheus407/RepoLens/issues/312))
- GitLab support via `--forge glab`, including GitLab.com and custom HTTPS/SSH hosts, subgroup namespaces, issue filing and comments, labels, and paginated backlog reads ([#282](https://github.com/TheMorpheus407/RepoLens/pull/282)).

## [0.2.0] — 2026-05-24

### Security

- `--spec` file content is now sanitized to prevent prompt injection via `<spec>`/`</spec>` tag breakout — a malicious spec file could previously close the content boundary early and inject arbitrary top-level instructions into the agent prompt ([#50](https://github.com/TheMorpheus407/RepoLens/issues/50))

### Fixed

- Runs that create zero findings and mostly end at the per-lens `max-iterations` safety cap are now classified as broken instead of clean: `summary.json` records `health: "broken"` and `stopped_reason: "degenerate-no-findings"`, `status.json` reports `state: "failed"`, and the CLI exits `2` unless `REPOLENS_ALLOW_DEGENERATE=true`. Clean zero-finding runs now report `health: "no-findings"` with final state `finished-empty`; tune the broken-run percentage with `REPOLENS_DEGENERATE_THRESHOLD` ([#220](https://github.com/TheMorpheus407/RepoLens/issues/220)).
- Persistent agent failures that do not match the rate-limit detector now stop early through a no-progress circuit breaker instead of burning the full per-lens iteration cap. Configure it with `REPOLENS_NO_PROGRESS_LIMIT` and `REPOLENS_NO_PROGRESS_MIN_BYTES`; affected lenses remain resumable with status `agent-no-progress`, and systemic failures report `stopped_reason=agent-degraded` ([#212](https://github.com/TheMorpheus407/RepoLens/issues/212)).
- Agent rate-limit messages with parseable resume times now sleep within `REPOLENS_RATE_LIMIT_MAX_SLEEP`, retry the same lens once, and record `rate_limit_sleep_seconds`; unparseable, stale, too-far, or repeated rate limits still abort cleanly ([#115](https://github.com/TheMorpheus407/RepoLens/issues/115))
- Concurrent runs against the same repository now coordinate remote label setup, create only missing labels when supported, and reuse fresh matching bootstrap results while preserving normal issue-count behavior ([#186](https://github.com/TheMorpheus407/RepoLens/issues/186))
- Ctrl-C/TERM cleanup during parallel runs now returns after a bounded grace period, force-stopping unresponsive workers instead of waiting indefinitely. Configure the grace period with `REPOLENS_CLEANUP_GRACE` ([#114](https://github.com/TheMorpheus407/RepoLens/issues/114))
- `--hosted` service discovery now uses Docker Compose internal/container TCP ports for DAST URLs, falls back to exposed container ports when needed, and keeps published host ports as secondary context instead of pointing scanner containers at host-only NAT ports ([#83](https://github.com/TheMorpheus407/RepoLens/issues/83))
- `trademark-branding` lens (`--mode opensource`) no longer searches for hardcoded author-specific brand names when auditing third-party repositories — it now dynamically derives search terms from the audited repo's owner and name, plus any additional brand terms the agent discovers from the README or package manifest

### Changed

- Agent invocation timeouts now use a layered resolver instead of one 6000-second fallback: agent-specific overrides (`REPOLENS_AGENT_TIMEOUT_CLAUDE`, `REPOLENS_AGENT_TIMEOUT_CODEX`, `REPOLENS_AGENT_TIMEOUT_OPENCODE`, `REPOLENS_AGENT_TIMEOUT_SPARK`, and `REPOLENS_AGENT_TIMEOUT_SPARC`) win over `REPOLENS_AGENT_TIMEOUT`, which wins over mode-specific `REPOLENS_AGENT_TIMEOUT_<MODE>` values; every supported mode now defaults to 1800 seconds. `opencode/<model>` uses the OpenCode override, and the Spark/SPARC aliases fall back to each other when only one alias variable is set ([#110](https://github.com/TheMorpheus407/RepoLens/issues/110), [#184](https://github.com/TheMorpheus407/RepoLens/issues/184))

### Added

- README and METHODOLOGY now document remote deploy mode end-to-end, including `--remote` examples, SSH key and ControlMaster behavior, remote troubleshooting, workstation-local forge actions, and the remote deploy security warning ([#201](https://github.com/TheMorpheus407/RepoLens/issues/201)).
- Remote deploy authorization and normal pre-run confirmation prompts now show the selected `--remote` target before the operator starts the run. Labelled targets show both `Remote target: <label>` and `Raw target: <ssh-target>`, and remote prompts include the SSH wrapper preview `ssh -S <socket> <target> '...'` ([#199](https://github.com/TheMorpheus407/RepoLens/issues/199)).
- `--remote <ssh-target>`, `--remote-key <path>`, and `--remote-label <text>` deploy-mode support. Remote targets accept `host`, `host:port`, `user@host`, or `user@host:port`, default to port `22`, require server deploy mode, reject `--hosted` and Android deploy targets, validate key paths as regular files, and appear in deploy `--dry-run` output ([#196](https://github.com/TheMorpheus407/RepoLens/issues/196)).
- `--deploy-target auto|server|android` for deploy mode. `auto` remains the default and falls back to live-server deployment lenses unless an APK or shallow Android source marker is found; `server` skips Android detection and build handling; `android` requires an APK or shallow Android source tree ([#188](https://github.com/TheMorpheus407/RepoLens/issues/188)).
- Android deploy fallback now reuses discovered APKs or, with `--build-android-apk`, builds a debug APK via `./gradlew assembleDebug` only after deploy authorization and normal run confirmation; deploy prompts receive `REPOLENS_DEPLOY_TARGET_KIND` and `REPOLENS_ANDROID_APK_PATH`, APK paths are sanitized for deploy log display, and default `--deploy-target auto` still falls back to live-server deploy when no Android target exists ([#87](https://github.com/TheMorpheus407/RepoLens/issues/87), [#192](https://github.com/TheMorpheus407/RepoLens/issues/192)).
- `--strategy <fanout|waves>` flag for `--mode bugreport`: selects the round-1 dispatch shape. `fanout` (default) keeps the existing behavior — every lens runs in round 1. `waves` dispatches a narrow set of triage-seeded GENERIC investigators in round 1; subsequent rounds fall back to the existing role-aware dispatch. `--strategy waves` requires `--mode bugreport` and rejects on any other mode with a clear error. The resolved value is shown by `--dry-run` under `--mode bugreport`. Env fallback: `REPOLENS_STRATEGY`. Wave width is controlled by `REPOLENS_WAVE_WIDTH` (default `7`, clamped to `1..50`) ([#226](https://github.com/TheMorpheus407/RepoLens/issues/226))
- `--relevant-domains <csv>` flag: comma-separated allowlist of domain ids — the "missing middle" between `--focus` (1 lens) and full fan-out. Intersects with the mode-filtered lens list; unknown or wrong-mode ids abort startup with the offending token named. Whitespace and empty tokens in the CSV are tolerated. Bypassed when `--focus` or `--domain` is set (those win). Composes with `--scope-by-keywords` and with the triage-side relevant-domains filter using AND semantics ([#228](https://github.com/TheMorpheus407/RepoLens/issues/228))
- `--scope-by-keywords` flag: deterministic, LLM-free pruning for `--mode bugreport`. Case-insensitive substring-matches the bug-report text against each domain's optional `keywords` field in `config/domains.json`; matching domains are kept, non-matching domains are dropped. Domains without a `keywords` field are always kept (back-compat), and a zero-match result falls through with no pruning so the lens list never goes empty. Only effective in `--mode bugreport`. Env fallback: `REPOLENS_SCOPE_BY_KEYWORDS=1`. Initial `keywords` populated on `security`, `error-handling`, `performance`, `database`, and `concurrency` ([#228](https://github.com/TheMorpheus407/RepoLens/issues/228))
- `--depth <n>` flag: within-lens iteration depth control — the DONE-streak length the agent must reach before a lens is considered complete. Defaults to `3` for `audit`, `feature`, and `bugfix`; defaults to `1` for every other mode (including `bugreport`). Must be between `1` and `19`. Supersedes the legacy `DONE_STREAK_REQUIRED` env var (honored as a fallback when `--depth` is unset).
- `bugreport` mode: symptom-driven multi-round bug-investigation pipeline. Requires `--bug-report <file|text>`; defaults to `--rounds 3` with the triage prefix phase enabled and the synthesizer's `--cross-link comment` strategy.
- `--cross-link <mode>` flag: synthesizer cross-link strategy (`off` | `comment` | `suggest-reopen`) for linking related findings across lenses/domains in the synthesized output. Defaults to `comment` for `bugreport`, `off` for every other mode. Env fallback: `REPOLENS_CROSS_LINK`.
- `--rounds <n>` now accepts a validated cross-lens round count, honors `REPOLENS_ROUNDS` as a fallback with CLI precedence, applies per-mode caps (`audit`, `feature`, `bugfix`, `custom`, and `bugreport` up to `10`; `deploy`, `opensource`, `content`, and `discover` locked to `1`), refuses to launch at `--rounds >= 4` unless `--i-know-this-is-expensive` (or `--max-cost <dollars>` + `--yes`) is set, and shows the resolved value in `--dry-run` ([#140](https://github.com/TheMorpheus407/RepoLens/issues/140))
- Runs now create an inspectable round artifact layout under `logs/<run-id>/rounds/round-N/` with round metadata, per-round lens outputs, completion barriers, and a top-level `final/` directory reserved for synthesis output ([#147](https://github.com/TheMorpheus407/RepoLens/issues/147))
- `logs/lifecycle-violations` lens for detecting out-of-order lifecycle pairs, duplicate starts, duplicate terminals, swapped timestamps, and cross-worker lifecycle reordering in runtime logs supplied through `--logs` ([#141](https://github.com/TheMorpheus407/RepoLens/issues/141))
- `logs/state-machine-violations` lens for detecting illegal, skipped, regressed, incompatible, or cross-component lifecycle states in runtime logs supplied through `--logs` ([#139](https://github.com/TheMorpheus407/RepoLens/issues/139))
- `repolens.sh status [run-id]` now renders the newest or named `logs/<run-id>/status.json` snapshot with human-readable progress, raw `--json`, `--watch`, `--stale-after`, `--no-color`, stale worker exit code `2`, and no normal `--project` / `--agent` requirement ([#122](https://github.com/TheMorpheus407/RepoLens/issues/122))
- Aggregated run status snapshots under `logs/<run-id>/status.json` now expose whole-run state, queued/active/completed lenses, issue totals, completion percentage, and final `finished`/`interrupted` state for operators and monitoring tools; configure refreshes with `REPOLENS_STATUS_INTERVAL` (default `10`) ([#121](https://github.com/TheMorpheus407/RepoLens/issues/121))
- Per-lens heartbeat files under `logs/<run-id>/.heartbeat/<domain>__<lens-id>.json` now expose active lens liveness, current iteration, timestamps, and worker PID for operators and status tooling; configure file heartbeats with `REPOLENS_LENS_HEARTBEAT_INTERVAL` or the shared `REPOLENS_HEARTBEAT_INTERVAL` fallback ([#120](https://github.com/TheMorpheus407/RepoLens/issues/120))
- Android APK deploy targets now show the resolved APK path, package name, device status, `android` domain, queued lens count, and selected agent in the confirmation preview before `Proceed? [y/N]` ([#90](https://github.com/TheMorpheus407/RepoLens/issues/90))
- `--hosted` now surfaces detected OpenAPI/Swagger JSON/YAML schemas, or useful docs UI hints, in a `Detected API specs` prompt block for DAST agents ([#85](https://github.com/TheMorpheus407/RepoLens/issues/85))
- `--hosted` service details now include Docker/HTTP health labels for discovered DAST targets and warn before scanning when every discovered HTTP service is unhealthy or unreachable ([#84](https://github.com/TheMorpheus407/RepoLens/issues/84))
- `iac/iac-compliance` lens for auditing IaC backups, monitoring alarms, tagging policy, automatic upgrades, CloudTrail, S3 versioning, server-side encryption, lifecycle, access logging, replication, WAF, cost alerts, SNS alerting, service logging, maintenance windows, and disaster recovery controls ([#82](https://github.com/TheMorpheus407/RepoLens/issues/82))
- `iac/iac-networking` lens for auditing VPC design, subnet topology, NAT gateways, VPC Flow Logs, route tables, security groups, NACLs, peering, transit gateways, DNS, VPN, load balancer placement, and database subnet exposure across Terraform, CloudFormation, Pulumi, and CDK ([#81](https://github.com/TheMorpheus407/RepoLens/issues/81))
- `llm-security/agent-isolation` lens for auditing agent sandbox boundaries, container privilege, writable host mounts, network reach, subprocess fallbacks, resource limits, and process cleanup ([#75](https://github.com/TheMorpheus407/RepoLens/issues/75))
- `llm-security/prompt-injection` lens for auditing prompt composition, instruction hierarchy, RAG/tool/chat-history injection, multi-step agent propagation, output validation, and prompt template management ([#74](https://github.com/TheMorpheus407/RepoLens/issues/74))
- `llm-security/output-sanitization` lens for treating LLM-generated content as untrusted data across HTML rendering, Markdown/external system forwarding, dangerous URL handling, filesystem/command sinks, and structured output validation ([#73](https://github.com/TheMorpheus407/RepoLens/issues/73))
- `kubernetes/secrets-management` lens for Kubernetes-native secret manifests, SealedSecrets, SOPS, External Secrets Operator references, secret RBAC, ServiceAccount token mounting, ConfigMap secret leakage, and rotation evidence ([#72](https://github.com/TheMorpheus407/RepoLens/issues/72))
- `kubernetes/ingress-tls` lens for Ingress TLS coverage, cert-manager evidence, HSTS, SSL redirect, NGINX Ingress hardening annotations, host/path conflicts, backend protocol checks, and TLS Secret cross-checking ([#70](https://github.com/TheMorpheus407/RepoLens/issues/70))
- `kubernetes/image-security` lens for deterministic image tags, explicit pull policies, registry trust, image pull secret coverage, and admission signature verification evidence ([#69](https://github.com/TheMorpheus407/RepoLens/issues/69))
- `kubernetes/resource-management` lens for HPA coverage, PodDisruptionBudget effectiveness, resource requests/limits, request-to-limit ratios, namespace LimitRange/ResourceQuota guardrails, and single-replica StatefulSet risk ([#68](https://github.com/TheMorpheus407/RepoLens/issues/68))
- Gitea `tea` backend for remote forge operations: RepoLens can authenticate with `tea login list`, create labels with `tea labels create --name ...`, and count matching open issues with `tea issues list --limit 1000 --output json` when `--forge tea` is selected or a Gitea origin is detected
- Forgejo/Codeberg `fj` backend for remote forge operations: RepoLens can authenticate with `fj -H <host> whoami`, create labels with `fj -H <host> repo labels ...`, and count matching open issues with `fj -H <host> issue search` when Codeberg is detected or `--forge fj` is selected for a Forgejo origin
- `--local` flag: write findings as local markdown files instead of creating remote issues — no forge CLI required
- `--output <path>` flag: custom output directory for local markdown files (requires `--local`; omitted output now defaults to `logs/<run-id>/rounds/round-1/lens-outputs/`)

### Deprecated

- `DONE_STREAK_REQUIRED` env var: superseded by `--depth`. The env var continues to work for the current release cycle (honored as a fallback when `--depth` is unset) and emits a deprecation warning at startup. Scheduled for removal in a future minor release (target removal: v0.3.0).

### Backward compatibility

- Defaults preserve all prior behavior: `--depth` defaults to the prior `3` for `audit` / `feature` / `bugfix` and `1` for every other mode (including the new `bugreport`); `--rounds` defaults to `1` for every pre-existing mode (single round, identical to pre-rounds runs), with `bugreport` defaulting to `3`; `bugreport` mode is opt-in; `--cross-link` defaults to `off` outside `bugreport`; `--strategy` defaults to `fanout` so today's `--mode bugreport` invocations dispatch every lens in round 1 exactly as before; `--relevant-domains` and `--scope-by-keywords` are both opt-in, and domains without a `keywords` field are always kept by the keyword pruner. Existing invocations work identically without any flag changes.

### Documentation

- "Adding a Lens" section in README now links to CONTRIBUTING.md for the full contribution workflow (fork, branch, PR process)
- `GOVERNANCE.md` documenting project leadership (BDFL model), decision-making, contribution acceptance criteria, conflict resolution, and governance evolution
- Governance section in README linking to `GOVERNANCE.md`
- New "Advanced controls" section in README covering `--depth`, `--rounds`, three realistic example invocations (deep audit, focused single-lens deep-dive, full bugreport pipeline), a cost-discipline note pointing at `--max-cost` / `--i-know-this-is-expensive` / `--dry-run`, and a pointer to METHODOLOGY.md
- "Warnings & Limits → Cost" section now documents multiplicative `depth × rounds` scaling and the `--rounds >= 4` cost-acknowledgement gate (with the separate `REPOLENS_MAX_ROUNDS` hard ceiling)

### Compliance

- All `.sh` source files now include the standard Apache 2.0 license header (copyright, license grant, and disclaimer) after the shebang line, per the Apache License 2.0 APPENDIX recommendation. This ensures individual files remain license-identifiable when extracted or redistributed outside the full repository context

### Security

- `.gitignore` now covers common sensitive file patterns (`.env`, `.env.*`, `*.pem`, `*.key`, `*.p12`, `*.jks`, `*.keystore`, `*.pfx`, `key.properties`, `google-services.json`, `GoogleService-Info.plist`, `credentials.json`, `secrets.yaml`, `secrets.yml`) to prevent accidental secret commits. `.env.example` is excluded so contributors can commit environment variable templates

### Infrastructure

- Docker-backed remote deploy integration coverage now runs in CI with `REPOLENS_TEST_DOCKER=1`, exercising the `--remote` deploy path against a disposable SSH container ([#202](https://github.com/TheMorpheus407/RepoLens/issues/202)).
- GitHub Actions CI workflow: ShellCheck linting and test suite (`make check`) run on every push to `master` and pull request
- CI status badge in README
- `.github/CODEOWNERS` for automatic reviewer assignment on pull requests
- `.github/FUNDING.yml` to activate the GitHub "Sponsor" button linking to GitHub Sponsors and Patreon

## [0.1.0] - 2026-04-14

### Added

- Multi-lens code audit engine with 280 expert analysis agents
  - 192 code analysis lenses across 22 domains
  - 18 tool gate lenses for static/dynamic analysis
  - 14 product discovery lenses
  - 26 deployment/server audit lenses
  - 13 open-source readiness lenses
  - 17 content quality lenses
- Eight operational modes: audit, feature, bugfix, discover, deploy, custom, opensource, content
- Agent-agnostic design: supports claude, codex, spark/sparc, opencode
- Parallel execution with configurable concurrency (`--parallel`)
- DONE x3 streak detection for autonomous agent completion
- Resume support (`--resume <run-id>`) for interrupted runs
- Cost estimation display before run confirmation
- Deploy mode with live server investigation (read-only)
- Automatic GitHub issue creation for findings
- Domain and lens filtering (`--domain`, `--lens`)
- Maximum issue cap (`--max-issues`)
- `--hosted` Docker Compose integration for DAST scanning
- Spec file support (`--spec`) for focused analysis
- Prompt composition via template engine
- Structured logging with severity levels

_This is the first public release. Previous development was private._

### Infrastructure

- Apache 2.0 license
- Contributor Covenant 2.1 Code of Conduct
- Comprehensive README with CLI reference and shields.io badges (license, version, stars)
- AUTHORS.md with project credits and contributor listing
- CONTRIBUTING.md with lens contribution workflow, domain taxonomy, and DCO sign-off guide
- GitHub issue template for community lens proposals
- Pull request template with lens checklist and DCO sign-off reminder
- Test suite with 17 test suites
- Modular library architecture (`lib/`)

[Unreleased]: https://github.com/TheMorpheus407/RepoLens/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/TheMorpheus407/RepoLens/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/TheMorpheus407/RepoLens/releases/tag/v0.1.0
