---
agent: plan
description: Refresh an old plan document so it matches the current repo, skills, and project rules.
subagent: false
---

Read the plan document at this path:

$ARGUMENTS

If there is no path, or the path is not a file, ask me for a valid path with the `question` tool. Do not start work without one. If the path is outside ~/.opencode/plan, tell me before you write anything, because this agent can only write plan files.

Your job is to make an old plan useful again. That means three things: every fact in it is still true, the layout matches the planning skill, and the steps match how this project works today.

Start with the `planning` skill. Compare the plan to it. Fix the layout if the plan uses sections the skill does not name. Keep every decision, open question, and acceptance criterion unless one of the checks below proves it wrong. Ask me before you change what the plan is meant to do.

Now check the facts. Re-run the read-only checks the plan cites and re-read the files it quotes. For a cited command that would change state, do not run it; treat its claim as unverified and put it in an investigation step. When a check means reading several files or running a read-only command, send that work to an @explore sub-agent and use what it reports back. Make it return evidence: file paths and exact output. Any fact that fails the check comes out and becomes an investigation step instead. Every file path, name, and command the stages reference must still exist; where one does not, fix the stage or add an investigation step. Also read this project's `readme.md` for the real test command, and fix the Validation section to match it.

If most of the checks fail, stop and tell me. A mostly-wrong plan is a job for /generate-plan, not an update.

Write the draft now to the plan path. Every reviewer below reads that draft.

Send the draft, plus the list of languages and tools its stages use, to three reviewers at the same time. Name that list in each brief so each reviewer loads its own skill. You load no stack skill yourself; you only apply what they tell you.

- @architect reads the whole document. It checks the layout, the facts, the constraints, and the stack conventions the steps must follow. Every finding must say exactly what to change: the stage, path, name, or command, plus the skill it came from. For example: "stage 3 writes cmd/server/main.go; the Go skill puts this under internal/." A vague approval is not useful.
- @test-design reads the acceptance criteria and the validation steps. It checks that each criterion can be proven by running something, and that every command in the plan really exists.
- @security reads the implementation steps. It looks for security problems the plan does not handle, and each finding names the plan text to change.

Treat every finding as an instruction. Change the paths, names, and commands each one names. Do not swap in your own idea of the convention. Ask me when a finding contradicts what I asked for or a decision the plan records.

When that is done, send the updated document to @documentation. Give it two jobs: fix the plan's own wording for tone, consistency, clarity, and accuracy, and review any stage that adds inline code comments or edits documentation files so those follow the docs conventions too.

Reply with the plan path and one line per change: facts fixed, layout fixed, conventions applied (name the reviewer and skill), wording fixed. If nothing needed to change, say so.
