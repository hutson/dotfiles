#!/usr/bin/env bash

set -o errexit -o nounset -o noglob -o pipefail
readonly _trace_start_time_us=${EPOCHREALTIME//./}
PS4='[DEBUGLEVEL:${SHLVL} SUBSHELL:${BASH_SUBSHELL} LINE:${LINENO} DIFF:$(us=$(( ${EPOCHREALTIME//./} - _trace_start_time_us )); ms=$(( us / 1000 )); printf "%d.%03d" $((ms / 1000)) $((ms % 1000)) )s SOURCE:${BASH_SOURCE}] '

# This file exists to install a minimum shell environment within a Dev Container environment.
# The user environment should only contain those aliases, tools, and configuration, needed to
# simplify the user's experience. No tools should be installed that might conflict with the
# tooling pre-installed by the Dev Container environment responsible for building and testing
# the given project.

if [ -z "${XDG_CONFIG_HOME:-}" ]; then
	export XDG_CONFIG_HOME="${HOME}/.config"
fi

# The Devsy in-memory secret mount only exists inside a Devsy workspace, where the
# 'workspaceUp' alias provisions it via `--secret OPENCODE_KEY,type=mount,target=opencode.key`.
# OpenCode substitutes `{file:...}` references only in config files, never in auth.json, so the
# key is referenced from a workspace-only config file that merges over the dotfiles-managed
# `opencode.jsonc`. The key is never written to disk in plaintext, keeping it out of workspace
# snapshots.
mkdir -p "${XDG_CONFIG_HOME}/opencode"
cat <<-'EOF' >"${XDG_CONFIG_HOME}/opencode/opencode.json"
	{
	  "provider": {
	    "opencode-go": {
	      "options": {
	        "apiKey": "{file:/run/secrets/opencode.key}"
	      }
	    }
	  }
	}
EOF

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
