#!/usr/bin/env bash

set -o errexit -o nounset -o noglob -o pipefail
readonly _trace_start_time_us=${EPOCHREALTIME//./}
PS4='[DEBUGLEVEL:${SHLVL} SUBSHELL:${BASH_SUBSHELL} LINE:${LINENO} DIFF:$(us=$(( ${EPOCHREALTIME//./} - _trace_start_time_us )); ms=$(( us / 1000 )); printf "%d.%03d" $((ms / 1000)) $((ms % 1000)) )s SOURCE:${BASH_SOURCE}] '

project_name="$(basename "$(pwd)")"

echo "==================== TESTING ${project_name^^} ====================="
echo "Starting comprehensive code quality checks..."
echo

echo "==================== HADOLINT ======================="
echo "Running hadolint to lint Containerfile..."
hadolint \
	.devcontainer/Containerfile
echo "✓ 'hadolint' passed"
echo

echo "==================== SHELL FORMAT CHECK ==============="
echo "Checking if shell files are properly formatted..."
unformatted_files=$(find . -path ./.git -prune -o -type f -exec sh -c 'file "$1" | grep -q "shell script" && shfmt -d "$1"' _ {} \; 2>&1 | grep -v "No such file or directory" || true)
if [ -n "$unformatted_files" ]; then
	echo "✗ Some files were not properly formatted:"
	echo "$unformatted_files"
	echo "Files need to be formatted with 'shfmt -w'"
	exit 1
fi
echo "✓ All shell files are properly formatted"
echo

echo "==================== SHELLCHECK ======================"
echo "Running shellcheck for static analysis..."
shellcheck_errors=$(find . -path ./.git -prune -o -type f -exec sh -c 'file "$1" | grep -q "shell script" && shellcheck -x "$1"' _ {} \; 2>&1 || true)
if [ -n "$shellcheck_errors" ]; then
	echo "✗ 'shellcheck' reported issues:"
	echo "$shellcheck_errors"
	exit 1
fi
echo "✓ 'shellcheck' passed"
echo

echo "==================== BATS =========================="
echo "Running bats for dynamic tests of the shell scripts..."
if ! bats_output="$(bats --formatter tap tests/ 2>&1)"; then
	echo "✗ 'bats' reported failures:"
	# Show only failures by dropping each passing test's 'ok' line; the TAP formatter is forced because the
	# filter relies on TAP's stable 'ok <n> <name>' line format, and success is already reported by the '✓' line below.
	# Absorb any non-zero 'grep' exit status (such as printing no lines) because this branch exits 1 regardless.
	grep --invert-match '^ok ' <<<"${bats_output}" || true
	exit 1
fi
echo "✓ 'bats' passed"
echo

echo "==================== SECRET SCANNING ==================="
echo "Running gitleaks to scan the working tree for leaked secrets..."
gitleaks dir . --no-banner
echo "✓ 'gitleaks' passed"
echo

echo "==================== BIOME =========================="
echo "Running biome to lint and format-check TypeScript and JSONC files..."
biome check --error-on-warnings .
echo "✓ 'biome' passed"
echo

echo "==================== ALL CHECKS PASSED ==============="
