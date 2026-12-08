#!/usr/bin/env bash

set -o errexit -o nounset -o noglob -o pipefail
readonly _trace_start_time_us=${EPOCHREALTIME//./}
PS4='[DEBUGLEVEL:${SHLVL} SUBSHELL:${BASH_SUBSHELL} LINE:${LINENO} DIFF:$(us=$(( ${EPOCHREALTIME//./} - _trace_start_time_us )); ms=$(( us / 1000 )); printf "%d.%03d" $((ms / 1000)) $((ms % 1000)) )s SOURCE:${BASH_SOURCE}] '

# This file exists to install a minimum shell environment within a Dev Container environment.
# The user environment should only contain those aliases, tools, and configuration, needed to
# simplify the user's experience. No tools should be installed that might conflict with the
# tooling pre-installed by the Dev Container environment responsible for building and testing
# the given project.

# Export the Homebrew and Go environment here rather than sourcing '.profile': DevSy runs this
# script through a non-login, non-interactive 'su' that never sources '.profile', and sourcing it
# would abort under 'nounset' (its '${SSH_CLIENT}' has no default). The values mirror '.profile',
# minus display-only, host-specific, and XDG variables that installation does not need.
export HOMEBREW_PREFIX="${HOME}/.local"
export HOMEBREW_CELLAR="${HOMEBREW_PREFIX}/Cellar"
export HOMEBREW_REPOSITORY="${HOMEBREW_PREFIX}/Homebrew"
export GOPATH="${HOMEBREW_PREFIX}/share/go"
export PATH="${HOMEBREW_PREFIX}/bin:${HOMEBREW_PREFIX}/sbin:${GOPATH}/bin:${PATH}"

if [ -z "${XDG_CONFIG_HOME:-}" ]; then
	export XDG_CONFIG_HOME="${HOME}/.config"
fi

bash deploy.sh

# '~/.bash_functions' is a symlink deployed into the home directory by 'deploy.sh', so its
# location is not resolvable from the repository; the source file is still covered by
# '.tools/test.sh' on its own.
# shellcheck source=/dev/null
source ~/.bash_functions

setupHomeBrew

# Keep `brew` at the version pinned by `setupHomeBrew()`. `brew` otherwise self-updates to the latest release on every invocation.
# TODO: Enable once we can consistently upgrade to the latest via code changes.
# export HOMEBREW_NO_AUTO_UPDATE=1

brew bundle

# Plugin sync is a nice-to-have; a failure (network, a tool's go install, an
# init.lua error) must not trip errexit and take the OpenCode install down with it.
if ! nvim --headless -c "lua vim.pack.update(nil, { force = true, target = 'lockfile' })" -c "qa!"; then
	echo "WARNING: neovim plugin sync failed; continuing without it." >&2
fi
