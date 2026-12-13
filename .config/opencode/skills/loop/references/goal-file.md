# Goal/state file format

Write to `~/.data/opencode/progress/<project>-<slug>.md`. One file per loop. Update it in place.
Refresh `- Updated:` on every write. It is the recency signal `/resume` ranks a project's
goal files by, because the supervisor's shell is allowlisted to eight forms that cannot list
files by modification time and its one clock read reports the current time, never a file's
age. The field is date-granular (the ranking rule parses `YYYY-MM-DD`), so a tie routes to
the human instead of a guess. A stamp that does not parse as `YYYY-MM-DD`, or that is later
than today, is treated exactly like a missing field and never ranks; `/resume` proceeds
when exactly one candidate holds the strictly newest ranking stamp and names every candidate
whose stamp never ranks in its summary, while a tie or no ranking stamp among a non-empty
match list routes to the human and an empty match list reports and stops. Keep the slug in
`^[A-Za-z0-9_-]+$` so name-based resolution cannot widen.
The `supervisor` agent owns this file: a session under Plan-mode restrictions cannot write
outside the plan directory, so the loop never maintains state as `plan` (see the skill's
Plan-mode guard).

    # Loop: <slug>
    - Session: <the id of the supervisor session maintaining this file, from `printenv
      OPENCODE_SESSION_ID`; written when the file is created and updated whenever the loop
      resumes in a new session, not on every write; the `loop-state` sidebar plugin links the
      goal file to the loop's session family through this field, so the diagram still resolves
      when the file's name does not match the session's working directory (a loop started at an
      umbrella directory spanning sibling repositories); a value outside `^ses_[A-Za-z0-9]+$`
      links nothing, and the plugin then shows its "no goal file" warning instead of guessing>
    - Worktree: <absolute path of this loop's git worktree, recorded at initialization from
      `worktree_create`'s returned directory (or the current working directory when the human
      already started the session inside a worktree) before the session moves into it; `/resume`
      re-enters exactly this path and never mints a new worktree; the loop never removes the
      worktree, because only the human can `git add` and `git commit` in it first; a goal file
      without this field predates worktree support and `/resume` asks the human where to run>
    - Updated: <YYYY-MM-DD, refreshed on every write; the newest ranking stamp among this
      project's goal files is the loop `/resume` continues; a missing, unparseable, or
      future-dated stamp never ranks>
    - State: <node-id, refreshed on every write alongside `Updated:`; the current phase,
      one of clarify | plan | design | secure-design | write-tests | review-tests |
      implement | grade-qa | grade-security | grade-docs | report; the grade-* ids name
      the active gate so a status display reads the loop's position instead of re-deriving
      it from the sections below; the `loop-state` sidebar plugin consumes this field, so
      a phase change in `SKILL.md` must update the vocabulary here and the plugin's node
      table together; the timeline stamps additionally couple this section's `## Timeline`
      block, `SKILL.md`'s recording rule, and `agents/supervisor.md`'s `date`
      permission>
    - Objective: <the testable goal>
    - Acceptance criteria: <observable outcomes, mechanically checkable>
    - Constraints: <the phase-0 answers that shape the deliverable (stack, interface
      surface, invocation and distribution, presentation) plus any answer inferred from
      the request or repo instead of asked, so fresh workers brief from it and the human
      can correct the assumption>
    - Must not break: <regression boundary>
    - Verify: <the single test entry point command, taken from the project's readme.md>
    - Stop rule: tests green AND all graders PASS, max 4 rounds
    - Human review required before touching: <billing, auth, migrations, ...>
    - Already tried: <what failed and why, so fresh workers do not repeat it>
    - Meta-task: <any human-injected meta-task for this loop (for example: track a class
      of effort and analyze it at exit); recorded as a first-class Effort log row so
      /resume keeps honoring it>

    ## Plan
    1. <ordered step: worker -> deliverable>

    ## Design
    <architect output; no lines of code>

    ## Test baseline
    Append-only log of revision blocks; a prior revision is never edited. Record revision 1
    at step 5 on PASS; append a later revision only after a verified sanctioned change or
    human direction; quality-assurance verifies the newest revision before every run.

    ### Revision <n>
    - Recorded: <stamp> (<reason: step-5 endorsement | sanctioned test change | human
      direction>)
    - Sanction: <the test-design verdict line naming the exact file-level delta and the
      acceptance criterion it preserves, or the human direction; a developer return is
      never a sanction; revision 1's sanction is the step-5 test-design PASS verdict>
    - Inventory: <path-prefix patterns over the full test surface: test directories, test
      tooling, fixtures, static-analysis config>
    - Digest algorithm: sha256
    - Files: <one `path` + `digest` line per inventoried file>
    - Verify: <the recorded single test entry point command>
    - Applied digests: <note that the supervisor read the changed test files and verified
      the applied state matches the sanction, before this revision was appended; revision
      1's note reads "initial baseline">
    - Snapshots: <slug>-baseline/, a supervisor-written-only subdirectory of the progress
      path holding the content of every inventoried file; each re-baseline refreshes it in
      full to match the appended revision, so prior content persists only in the digest log

    ## Scratch manifest
    The section is optional: a goal file that predates it has no manifest, so every scratch
    artifact is unrecorded and nothing is executable until it is re-derived (fail-closed).
    The supervisor owns it, recording each entry at creation with the digest it computes
    itself; entries are immutable, one per path.
    Workers report `sha256sum` output lines and never edit it; an entry's recorded digest is
    verified before its script is ever executed.
    Append-only log of per-run blocks; a prior entry is never edited.

    ### Run <n>
    - Run directory: <absolute path of the current run's /tmp/opencode/<name>/<run>/>
    - Digest algorithm: sha256
    - Files: <one `path` + `digest` line per scratch script>

    ## Status
    - PASS|FAIL <check>: <reason>   (one line per check, updated each round)
    - Round <n>: <gate entered> -> <gate that failed, or chain PASS> | files changed: <list>
      (written on gate-chain entry with the entered gate and the arrow left open, and
      completed when the traversal ends, so the round cap and the no-progress circuit
      breaker recount deterministically after /resume; the `loop-state` sidebar plugin
      counts these lines for its grade-round display but marks gates only from the
      newest line with a completed outcome, with the cap taken from the header's
      `max <n> rounds` phrase in `Stop rule:`)

    ## Pending question
    Optional and transient: the `question` round currently with the human, recorded
    (question text and options) before the round is dispatched and cleared when the
    answer lands. A resumed session re-asks a recorded pending round exactly once
    from this record instead of losing or re-deriving it, so a restart-dropped round
    costs one re-ask instead of a lost round trip.

    ## External actions
    Optional and transient: one entry per outward-facing or irreversible action
    under way, written before its confirmation question is dispatched and cleared
    when its outcome is final. The supervisor alone writes, advances, and clears
    entries; workers never edit this section. An entry whose gate shows the human's
    recorded confirmation is the only authority a worker brief may carry such an
    action under (see the skill's Outward-facing actions gate). Entries and their
    restatements never contain credential values: a command references secrets by
    source (environment variable, keyring, secret manager), and a human answer
    containing a credential is recorded with the value redacted and the source
    named. A goal file that predates this section simply has no entries.

    - Action: <the exact proposed act, naming its route: shell command form (for
      example `gh issue create ...`), Code Mode call, or delegated subagent call>
    - Effect: <what changes outside the loop's worktree, scratch, and progress
      boundaries>
    - Gate: <proposed | confirmed | declined | executed>
    - Confirmation: <the recorded human answer and its question-round reference,
      or `none` while proposed>
    - Outcome: <who performed it and what happened; the supervisor folds the
      outcome into `## Status` at the terminal state>

    ## Timeline
    Append-only stage clock; one line per `State:` change and one `end` line per exit; a
    prior line is never edited. The stamp is the verbatim output of exactly
    `date -u +%Y-%m-%dT%H:%M:%SZ` (the loop's only clock read), written in the same
    goal-file write that refreshes `State:`. Every re-entry after a FAIL appends again, and
    an on-demand `test-design` run records `review-tests` so its cost lands on the right
    stage. A final `- end | <stamp>` line lands on every exit before the retrospective,
    closing the open window so post-exit conversation cannot accrue into the last stage;
    entries after an `end` reopen recording for a resumed run. The `loop-state` sidebar
    plugin derives per-stage active time and token totals from these windows for its
    display and for the `<slug>-stage-usage.json` sidecar the exit retrospective reads.

    - <node-id | end> | <YYYY-MM-DDTHH:MM:SSZ>

    ## Effort log
    One row per friction event, appended as it happens; no narrative. The buckets and the
    exit analysis live in `references/improvement.md`.

    | # | Item | Bucket | Cost | Resolution/prevention |
    | --- | --- | --- | --- | --- |
    | 1 | <what was ambiguous, drifted, conflicted, or redone> | <bucket> | <round trips, dispatches, or rework rounds spent> | <how it resolved, and what would have prevented it> |
