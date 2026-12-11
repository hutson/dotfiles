#!/usr/bin/env bash

set -o errexit -o nounset -o noglob -o pipefail
readonly _trace_start_time_us=${EPOCHREALTIME//./}
PS4='[DEBUGLEVEL:${SHLVL} SUBSHELL:${BASH_SUBSHELL} LINE:${LINENO} DIFF:$(us=$(( ${EPOCHREALTIME//./} - _trace_start_time_us )); ms=$(( us / 1000 )); printf "%d.%03d" $((ms / 1000)) $((ms % 1000)) )s SOURCE:${BASH_SOURCE}] '

# This file exists to install a minimum shell environment within a Dev Container environment.
# It deploys the dotfiles and installs only the OpenCode harness: the Dev Container image ships
# no compiler, so tools that build from source cannot install here.

# DevSy runs this script through a non-login, non-interactive 'su' that never sources '.profile'., and sourcing '.profile' would abort
# shellcheck source=/dev/null
source "$(dirname "${BASH_SOURCE[0]}")/.paths"

if [ -z "${XDG_CONFIG_HOME:-}" ]; then
	export XDG_CONFIG_HOME="${HOME}/.config"
fi

bash deploy.sh

readonly OPENCODE_VERSION="2.4.6"
# dynamically against the musl loader, which neither this image nor the host provides.
readonly OPENCODE_ARCHIVE_URL="https://github.com/anomalyco/opencode/releases/download/v${OPENCODE_VERSION}/opencode-linux-x64.tar.gz"
readonly OPENCODE_ARCHIVE_SHA256="fea03236fe825c9fcdebe879dc227d88031580656769fb38742ccdd7cce90fa9"

# Skip the download when the pinned version is already present, so re-running this script
# (Devsy runs it on every workspace up) stays fast and offline-friendly.
if [ -x "${HOME}/.local/bin/opencode" ] &&
	[ "$("${HOME}/.local/bin/opencode" --version 2>/dev/null)" = "opencode v${OPENCODE_VERSION}" ]; then
	echo "> OpenCode ${OPENCODE_VERSION} already installed; skipping download."
else
	opencode_archive="$(mktemp)"
	opencode_extract_dir="$(mktemp -d)"
	if ! {
		curl --fail --silent --show-error --location "${OPENCODE_ARCHIVE_URL}" -o "${opencode_archive}" &&
			echo "${OPENCODE_ARCHIVE_SHA256}  ${opencode_archive}" | sha256sum --check --strict &&
			tar -xzf "${opencode_archive}" -C "${opencode_extract_dir}"
	}; then
		echo "ERROR: OpenCode download failed or did not match its pinned digest; nothing was installed." >&2
		rm -f "${opencode_archive}"
		rm -rf "${opencode_extract_dir}"
		exit 1
	fi
	rm -f "${opencode_archive}"
	mkdir -p "${HOME}/.local/bin"
	install -m 755 "${opencode_extract_dir}/opencode" "${HOME}/.local/bin/opencode"
	rm -rf "${opencode_extract_dir}"
fi
