# Install the latest Bash shell for access to modern features.
brew "bash"

# Install bash-completion to leverage bash completion scripts installed by our brew-installed packages. Version @2 is required for Bash > 2.
brew "bash-completion@2"

# Install ncdu, a command-line tool for displaying disk usage information.
brew "ncdu"

# Output file contents with syntax highlighting and Git integration.
brew "bat"

# Fancy cross-shell command-line prompt.
brew "starship"

# Interactive command line harness for working with LLMs.
brew "anomalyco/tap/opencode-v2", trusted: true

# Install Git version control.
brew "git"

# GnuPG (gnupg2) comes from the distribution so gpgconf is available for Git commit signing and
# SSH operations. Not from Homebrew: the brew build's scdaemon drives the smart card directly over
# usbfs and loses the device whenever pcscd runs (for example as a dependency of OpenSC), while the
# distro scdaemon is backed by pcsc-lite and shares the card through pcscd.

# Install command-line text editor.
brew "neovim"
brew "ripgrep"

# Programming Language Runtimes
brew "go" # Install Go compiler and development stack.
brew "python" # Install Python interpreter and development stack.

# Language Servers
brew "marksman" # Language server for Markdown.
brew "lua-language-server" # Language server for Lua.
brew "bash-language-server" # Language server for Bash.
brew "gopls" # Language server for Go.
brew "ansible-language-server" # Language server for Ansible.

# Linters and Formatters
brew "shellcheck" # Linter for shell scripts, including Bash.
brew "shfmt" # Shell script formatter.
brew "hadolint" # Linter for Containerfiles.
brew "yamllint" # Linter for YAML files.
brew "ansible-lint" # Linter for Ansible files.
brew "golangci-lint" # Metalinter for Go files.
brew "biome" # Linter, formatter, and LSP server for TypeScript, JavaScript, and JSON/JSONC files.

# Security Scanners
brew "gitleaks" # Secret scanner with embedded rules.
brew "checkov" # Security scanner for container files and CI pipeline definitions.

# Test Runners
brew "bats-core" # Test runner for Bash scripts, providing the `bats` command.

brew "forgejo-cli" # Command line tool for Forgejo instances.
brew "gh" # Command line tool for GitHub instances.

# Static site generator and build tool.
brew "hugo"

# Configuration manage tool for infrastructure
brew "ansible"

# Tool for managing offline video archives.
brew "yt-dlp"

# Install CLI to manage Dev Container compliant environments.
brew "devsy-org/homebrew-tap/devsy", trusted: true
