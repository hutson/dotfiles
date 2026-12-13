#!/usr/bin/env bats

# Contract tests for the `/loop` supervisor's deferral change: the capability pin and the
# `Never attempt a denied action` rule across the supervisor agent, the loop skill, and its brief
# reference, plus the recorded human-confirmation gate for outward-facing or irreversible actions.
# Assertions only grep the repository files in place, so this suite stays offline, non-destructive,
# and fast, and it keeps passing unchanged after the files are committed. Every literal is pinned
# at exactly one match: the wording is security reviewed (the capability boundary and the
# confirmation gate are the controls), so rewording, duplicating, or hiding it behind a `##`
# cross-reference must fail loudly here. A cross-reference must therefore name a section in prose
# (for example "the External actions section") with no `##` prefix. The cases that pin new wording
# are RED until the implementation phase lands the document edits; that failing-first order is
# intended.

# Two acceptance criteria run outside bats and need no TODO gap comment. AC6 is the full Verify run
# (`bash .tools/test.sh` in the Dev Container, `devsy ci . -- bash .tools/test.sh` on the host)
# executed by quality-assurance at the grade gate. AC7 is the supervisor's own exit read of the
# backlog row in `~/.data/opencode/progress/loop-improvements.md`.

bats_require_minimum_version 1.5.0

setup() {
	supervisor_file="${BATS_TEST_DIRNAME}/../.config/opencode/agents/supervisor.md"
	skill_file="${BATS_TEST_DIRNAME}/../.config/opencode/skills/loop/SKILL.md"
	brief_file="${BATS_TEST_DIRNAME}/../.config/opencode/skills/loop/references/brief.md"
	goal_file="${BATS_TEST_DIRNAME}/../.config/opencode/skills/loop/references/goal-file.md"
	resume_file="${BATS_TEST_DIRNAME}/../.config/opencode/commands/resume.md"
}

@test "AC1: supervisor prose below the frontmatter carries the capability pin and the denied-action rule" {
	run grep -cF 'capabilities are verification-and-mechanics only' "${supervisor_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	run grep -cF 'Never attempt a denied action' "${supervisor_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	# The second whole-line `---` closes the frontmatter; both rules must sit below it as prose
	# that steers the supervisor, where a reader actually sees them.
	frontmatter_end="$(grep -nFx -- '---' "${supervisor_file}" | sed -n '2p' | cut -d: -f1)"
	capability_line="$(grep -nF 'capabilities are verification-and-mechanics only' "${supervisor_file}" | cut -d: -f1)"
	denied_line="$(grep -nF 'Never attempt a denied action' "${supervisor_file}" | cut -d: -f1)"
	[ "${capability_line}" -gt "${frontmatter_end}" ]
	[ "${denied_line}" -gt "${frontmatter_end}" ]
}

@test "AC2: SKILL.md gains the outward-facing section, the machine-mechanics phrase, and the hard-boundaries bullet" {
	run grep -cE '^## Outward-facing actions$' "${skill_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	run grep -cF 'never attempt the write' "${skill_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	# The phrase belongs with the machine-mechanics command list, before the stop rules that close
	# that section. The stop-rules header carries a parenthetical suffix in the live file, so the
	# anchor matches its stable prefix instead of the whole line.
	machine_mechanics_line="$(grep -nE '^## Machine mechanics$' "${skill_file}" | cut -d: -f1)"
	attempt_line="$(grep -nF 'never attempt the write' "${skill_file}" | cut -d: -f1)"
	stop_rules_line="$(grep -nE '^## Stop rules' "${skill_file}" | cut -d: -f1)"
	[ "${machine_mechanics_line}" -lt "${attempt_line}" ]
	[ "${attempt_line}" -lt "${stop_rules_line}" ]

	run grep -cE '^- Never run an outward-facing or irreversible command yourself\.?$' "${skill_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	hard_boundaries_line="$(grep -nE '^## Hard boundaries$' "${skill_file}" | cut -d: -f1)"
	boundary_bullet_line="$(grep -nE '^- Never run an outward-facing or irreversible command yourself\.?$' "${skill_file}" | cut -d: -f1)"
	[ "${hard_boundaries_line}" -lt "${boundary_bullet_line}" ]
}

@test "AC3: brief.md gains the role capability pins table and the outward-facing commands section" {
	run grep -cE '^### Role capability pins$' "${brief_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	run grep -cE '^## Outward-facing commands$' "${brief_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	# The pins table must name every role the loop dispatches, so each of the seven role names is
	# counted on a `|`-row inside the region bounded by the pins header and the next `## `/`### `
	# header. A missing row would leave that role's capability unpinned.
	pins_region="$(awk '/^### Role capability pins$/ { in_pins = 1; next } in_pins && (/^## / || /^### /) { exit } in_pins { print }' "${brief_file}")"
	for role in architect security test-design documentation quality-assurance developer supervisor; do
		run grep -cE "^\|.*${role}" <<<"${pins_region}"
		[ "$status" -eq 0 ]
		[ "${output}" -ge 1 ]
	done
}

@test "AC4: goal-file.md gains the External actions section between Pending question and Timeline" {
	run grep -cE '^[[:space:]]*## External actions$' "${goal_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	# The template indents its section headers, so the anchors use the same indented form. The new
	# section must slot between the pending question and the timeline to keep the template's
	# reading order.
	pending_question_line="$(grep -nE '^[[:space:]]*## Pending question$' "${goal_file}" | cut -d: -f1)"
	external_actions_line="$(grep -nE '^[[:space:]]*## External actions$' "${goal_file}" | cut -d: -f1)"
	timeline_line="$(grep -nE '^[[:space:]]*## Timeline$' "${goal_file}" | cut -d: -f1)"
	[ "${pending_question_line}" -lt "${external_actions_line}" ]
	[ "${external_actions_line}" -lt "${timeline_line}" ]
}

@test "AC5: no regression in the supervisor permission block and the eight-forms couplings" {
	# Whole-file counts on purpose: a prose mention of any of these literals would change what a
	# reader sees, so it must fail here instead of slipping in quietly.
	run grep -c -- '- action: ' "${supervisor_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 31 ]

	run grep -c -- '- action: shell' "${supervisor_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 8 ]

	run grep -c -- 'effect: deny' "${supervisor_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	run grep -cF 'eight command forms' "${skill_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	run grep -cF 'eight forms' "${resume_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	run grep -cF 'eight forms' "${goal_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]
}

@test "objective-mandated placement: Never attempt a denied action lands in SKILL.md and brief.md too" {
	run grep -cF 'Never attempt a denied action' "${skill_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	run grep -cF 'Never attempt a denied action' "${brief_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]
}

@test "guard: goal-file.md keeps its one State field and gains one Gate field" {
	# The template's own `- State:` line is the goal-file parser's single refresh anchor, so the
	# gate field must add one `- Gate:` line while leaving the State count at one.
	run grep -cE '^[[:space:]]*- State:' "${goal_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]

	run grep -cE '^[[:space:]]*- Gate: <proposed \| confirmed \| declined \| executed>' "${goal_file}"
	[ "$status" -eq 0 ]
	[ "${output}" -eq 1 ]
}
