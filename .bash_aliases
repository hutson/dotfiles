#!/usr/bin/env bash

# Do not allow deletion of content at the root level, /, and prompt the user once before removing more than three files or when removing files and directories recursively.
alias rm='rm -I -v --preserve-root'

# Enable common command confirmations with additional verbosity.
alias mv='mv -iv'
alias cp='cp -iv'
alias ln='ln -i'

# Enable color output on common commands.
alias ip='ip --color=auto'
alias ls='ls --color=auto'
alias dir='dir --color=auto'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# List content, including hidden files and folders, of a directory in long format.
alias ll='ls -A -F -b -h -l -v --time-style=long-iso'

# Enable a traditional login shell when using sudo or su.
alias root='sudo -i'
alias su='sudo -i'

# Clear out the bash history and clear the screen.
alias scram='history -c; clear; /usr/bin/env rm -rf --preserve-root -- "${XDG_DATA_HOME:?XDG_DATA_HOME is empty or unset}/nvim/shada/" "${XDG_DATA_HOME:?XDG_DATA_HOME is empty or unset}/nvim/undo/" "${XDG_CACHE_HOME:?XDG_CACHE_HOME is empty or unset}/"'

# Find the top 5 largest files within the current, and sub, directories.
alias findbig='find . -type f -exec ls -lha {} \; | sort --stable --parallel=2 -t" " -k5rh | head -5'

# Quickly find and print the top five processes consuming CPU cycles.
alias pscpu='ps aux | sort --stable --parallel=2 -k3rh | head -n 5'

# Quickly find and print the top five processes consuming memory.
alias psmem='ps aux | sort --stable --parallel=2 -k4rh | head -n 5'

# Show a tree view of all processes owned by the current user.
alias processes='ps xf'

# Create and launch a Debian-based development environment to house most day-to-day development work.
# TODO: Switch from Ubuntu to Debian when it is natively supported in Toolbox.
# TODO: Switch to Ubuntu 26.04 once sudo works as expected in this environment (https://github.com/containers/toolbox/issues/1807)
alias home='toolbox enter --distro ubuntu --release 24.04'

# Update system packages.
alias updateSystem='sudo apt update && sudo apt full-upgrade && sudo apt autoremove'

# Reset our GPG environment to work with a different Yubikey (One Yubikey was removed from the system and another Yubikey key was plugged in.)
alias yubiset='rm -rf ~/.gnupg/private-keys-v1.d/ && gpgconf --kill gpg-agent && gpgconf --launch gpg-agent'

# List file extensions in use, starting at the current working directory and searching recursively.
alias fileExtensions='find . -type f | egrep -i -E -o "\.{1}\w*$" | sort | uniq -c | sort -n'

# Convert each zip file in the current, and sub, directories to a compressed Tar archive.
alias convertDirectoryZips='export -f convertZip && find . -type f -name "*.zip" -not -path "*/.*" -print | xargs -I % bash -c "convertZip \"%\""'

# Create a personal copy of a DVD onto my primary device as backup in case the legally acquired disk is lost or destroyed.
alias backupMyDVD='dvdbackup --mirror --input /dev/dvd --output ~/Videos/ --progress --verbose'

# Shortcut to query LLM via OpenCode in the current directory.
alias agent='opencode run'

# Provision Dev Container workspace from `.devcontainer/` configuration file in the current working directory.
# The `--secret` flag mounts the Devsy-managed OpenCode and Kagi API keys into the workspace as in-memory files, which `opencode.jsonc` references via `{file:...}`, keeping the plaintext keys off the container filesystem.
# The `--dotfiles` flag installs from this repository at a pinned reference and must be updated on upstream code changes.
# Debug a failed setup: re-run `workspaceUp` with `--log-level=debug`, then inspect `devsy workspace logs dotfiles --source setup --run latest`.
alias workspaceUp='devsy workspace build . --verbose && devsy workspace up . --verbose --dotfiles https://codeberg.org/hutson/dotfiles.git@sha256:acac771ce9fe5365a08cb5a300231b3d2a09ae65 --secret OPENCODE_KEY,type=mount,target=opencode.key --secret KAGI_KEY,type=mount,target=kagi.key'

# Shutdown and delete the Dev Container workspace for the current working directory.
alias workspaceDown='devsy workspace stop . --verbose && devsy workspace delete . --verbose'

# Shortcut to invoke project's tests inside isolated Dev Container using Devsy.
alias verify='devsy ci --no-status --log-level=warn . -- bash .tools/test.sh'

# Kali Linux rolling release pulled following Kali's guide for Podman (https://www.kali.org/docs/containers/using-kali-podman-images/).
# Container: podman create --name kali registry-1.docker.io/kalilinux/kali-rolling:latest
alias kali='podman start kali && podman attach kali && podman stop kali'
