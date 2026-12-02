---
name: Devsy
description: Facts about the devsy Dev Container runner (command shape, workspace lifecycle, wrapper output, marker contract for final-line checks). Load when a brief or task runs tests or gates through `devsy ci`, or composes any check that asserts on a command's final output line.
---

# Devsy

Devsy runs a command inside a Dev Container workspace: `devsy ci [flags] [workspace-path] -- <command>`, for example `devsy ci . -- bash .tools/test.sh`. The container's pinned toolchain is the authoritative environment for gates; a host-tool-version failure on content the change did not touch is an artifact of the host, not a finding.

## Workspace lifecycle

- A `devsy ci` run tears its workspace down when the run ends, so nothing persists between runs; capture anything you need into the run directory during the run.
- A first run that exits 127 with missing files is the stale-workspace signature. The supported recovery is a rebuild without cache (`devsy workspace build --no-cache`) followed by re-running the command; a `--no-cache` flag on `ci` itself does not force the rebuild. Recovery is build-only: never delete, rename, or overwrite workspace or project files to "clean up" after a failed run.

## Wrapper output

`devsy ci` wraps the entry point's output with host-side lines of its own (padded stage labels such as `[RUN]  ci:` and `[OK]   ci:`, bare `{"kind":"status",...}` JSON lines, `{"kind":"result",...}` JSON, and teardown lines after the entry point's own output). Consequences:

- The entry point's final output line is not the transcript's final line, so a final-line equality check must scope to the entry point's own section, tolerate the wrapper tail, or use the marker contract below (preferred).
- Any check that parses wrapper output is endorsed against captured transcript evidence (a saved run log), never a prose rendering. The grammar beyond the shapes above is unverified; capture a real transcript before relying on anything narrower.
- Suppression flags: `-q, --quiet` ("Suppress all log output except errors") and `--no-status` are exposed by `devsy ci` (help checked 2026-12-01). Observed under `--quiet` (capture `/tmp/opencode/dotfiles-hide-supervisor/rev-2026-12-01/i1-quiet.out`): stage lines present, result JSON present, container stdout present. The marker contract therefore also works under `--quiet`; no flag makes the transcript's last line the entry point's last line, so final-line checks still need the marker.

## Marker contract for final-line checks

When a check needs "the command exited 0 and its own final output line is X", wrap the command so it emits a marked final line and assert on the marker; unknown wrapper line types can neither forge the marker nor change a marker verdict, so wrapper-grammar drift cannot flip the verdict:

    devsy ci . -- bash -c 'out=$(<cmd> 2>&1); s=$?; printf "%s\n" "${out}"; printf "ENTRYPOINT-LAST:%s\n" "$(printf "%s\n" "${out}" | tail -n1)"; exit ${s}'

Assert: exit 0 AND exactly one line starts with `ENTRYPOINT-LAST:` AND that line equals `ENTRYPOINT-LAST:` plus the expected final line, judged against captured output bytes (a saved run log), never a rendering. Verified against a live wrapper run 2026-12-01: capture `/tmp/opencode/dotfiles-hide-supervisor/rev-2026-12-01/i1-entrypoint-plain.out`, sha256 d3678f3ca18e055f73f1b469ae93e990e0b29301edc03dadc97d14105ca9e9e0, marker line ENTRYPOINT-LAST:==================== ALL CHECKS PASSED ===============.
