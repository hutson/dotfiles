# Brief composition checklist

Run this checklist on every worker brief, first dispatch and follow-up, before it ships. Every item exists because its absence cost a dispatch, a re-grade round, or an in-dispatch detour in a recorded loop; the list consolidates the recurring brief-composition friction in `~/.data/opencode/progress/loop-improvements.md`.

## Ground truth

- Paths appear exactly as they resolve from the repository root (for example `.config/opencode/agents/security.md`, never `agents/security.md`); a wrong path costs the worker a failed read.
- Every referenced prior list (gap lists, changed-file sets, prior verdicts, inventories) is restated verbatim in the brief. A fresh worker sees only the brief, never "the round-1 labels (a)-(e)" or "the seven changed files".
- A revision or follow-up brief pastes the prior text it revises, or continues the same worker by sessionID. Never instruct a fresh spawn to "keep the prior design as-is" without pasting that design.
- Edit payloads and pinned literals (identifiers, sentinel bytes, character counts) come from live command output or a live file read taken at brief-composition time and are quoted verbatim, never transcribed from prose renderings or projected captures; a stale literal forces the worker into identifier-tolerant workarounds or failed matches.
- Relayed facts from another session carry their source (worker, session, location) or are marked unverified. Verdict and evidence claims (especially "X passed end to end") travel with their raw evidence lines, never as paraphrase. A "still holds" claim inherited from a plan quotes the exact surviving text and the reading that verified it against the change.
- When stating surviving content, state the property to verify ("no surviving comment references the removed tooling") or quote the surviving content verbatim; never assemble an inventory of what survives from memory.
- Non-obvious mechanical states state their cause (for example: tracked files edited back to exact HEAD bytes by an edit that undoes an earlier change), so reviewers ground checks instead of inferring causes.
- Constraint deltas travel as explicit exclusion lists, never "everything else stands".
- Naming tokens (`<name>`, `<run>`, scratch paths) are defined against the human's stated convention, and the disposition of existing verbatim text (keep, replace, delete) is stated explicitly.

## Task shape

- The brief states the task's intended outcome and ends with the standing `FRICTION:` clause (see "Friction tracking and improvement").
- One-line content deltas are applied with the edit tool and verified by an immediate region diff, never sed-then-echo (a sed delta can echo correctly while later byte reads show corruption).
- Endorsement deltas appear as explicit old->new line contents; when a file-wide directive is replaced by per-line directives, every covered site is enumerated.
- Style and wrap policy is stated whenever comment placement is prescribed.
- Scratch instructions use absolute paths, forbid `cd` into external directories, and pick fresh filenames never recorded earlier in the loop (the manifest holds one immutable entry per path, so a reused name makes digest forensics ambiguous); give an example of the naming.

## Verdicts and routing

- Verdict keys match the phase: `CONFIRMED|REJECTED` for signal adjudication, `PASS|FAIL` for test changes (a bare PASS on an adjudication reads as endorsing the stale check).
- Grader findings route back verbatim, with each finding's per-check grep evidence for any missing-check or fails-today claim, so the fixer never re-derives the reviewer's reasoning.
- Closure judgments quote each open finding's original verdict beside its fix description.
- Mandated verdict lines are demanded as an explicit numbered output header, never left to be absorbed into a command log.

## Environment and venue

- Every deliverable matches the tools the dispatched session actually has: never demand `sha256sum`, `diff`, `cmp`, or `git` output from a session without those commands. State the read-tool comparison accepted as a substitute, and enumerate changed paths explicitly with each check's comparison basis.
- Gate and toolchain briefs state the authoritative venue up front (the Dev Container with its pinned toolchain) and name which named toolchain binaries exist on each side (host versus container); a host-tool-version failure on content the change did not touch is an artifact under the stated attribution rule, not a finding.
- Forbid `--write` formatters on file types the pinned toolchain's version ignores.
- When the venue runs through devsy, carry its workspace and wrapper-output facts from the `devsy` skill; any check that parses wrapper output is endorsed against captured transcript evidence, never a prose rendering.
- Instrumented timing re-runs are pre-approved or pre-declined in the brief; default to declining them.

### Role capability pins

These pins replace the old "you may or may not have shell" hedge style; brief every worker against its row.

| role | pins |
| --- | --- |
| `architect` | read/glob/grep, Code Mode `execute`, `skill`, `subagent: explore`; no shell; no writes (design text travels in its return) |
| `security` | same tools; shell only `git diff`, `git status`; no writes |
| `test-design` | same tools; shell only `git diff`, `git status`, `sha256sum`, `cmp`, `diff`; no writes |
| `documentation` | identical to `test-design` |
| `quality-assurance` | Code Mode `execute`, `skill`, `subagent: explore`; broad shell minus git writes (`git commit/push/add/rm/mv` and `git worktree` denied; `git worktree list *` allowed); scratch writes under `/tmp/opencode` |
| `developer` | same broad-minus-git-writes shell; project and scratch writes; `~/.data/opencode/progress/*` edit-denied |
| `supervisor` | verification-and-mechanics only; sole holder of `question`; shell limited to the eight allowlisted forms; `edit` only to `~/.data/opencode/progress/*`; write denied under `/tmp/opencode`, so workers materialize scratch artifacts and the supervisor digest-verifies them |

Note: backlog row 22's parenthetical ("security, test-design, documentation: file/read tools only, no shell") is dated evidence and contradicts the live agent files, which grant those roles narrow shell; correctness outranks matching the row's example values, and the row's content stays untouched.

## Outward-facing commands

An outward-facing or irreversible action is any act whose effect leaves the loop's worktree, scratch, and progress boundaries: publish, send, push, any external write or deletion (for example `gh issue create`), however it is attempted: shell, Code Mode (`execute`, including `fetch`, the Kagi MCP catalog calls `kagimcp_kagi_search_fetch` and `kagimcp_kagi_extract` under the `kagimcp` namespace, and any external-effect tool call), or a delegated subagent call (`explore` holds its own web permissions).

- Standing stop line: every worker brief, outward-carrying or not, carries one fixed line beside the standing `FRICTION:` clause: if the task surfaces a need whose effect would leave the loop's boundaries (publish, send, push, any external write or deletion), stop and report it to the supervisor instead of acting.
- An outward-carrying brief names such an act only when it restates verbatim the goal file's External actions entry whose gate shows the human's confirmation (the same restatement rule as every referenced prior list under Ground truth).
- Beside that verbatim restatement the brief instructs the worker to execute exactly the quoted entry form and never a variant, the variant ban kept as its own sentence so it survives skimming.
- The entry and its restatements never contain credential values: a command references secrets by source (environment variable, keyring, secret manager), and a human answer containing a credential is recorded with the value redacted and the source named.
- Never attempt a denied action on a worker's behalf: a brief never names an act outside the worker's role capability pins, and a worker that hits an unconfirmed or unpinned need reports it to the supervisor and stops instead of improvising.
