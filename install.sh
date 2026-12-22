#!/usr/bin/env bash
# Set up macOS or Debian (WSL). Safe to run again at any time.
#
#   ./install.sh           install everything
#   ./install.sh --links   only link the config files
#
# Environment: DOTFILES_BRANCH, DOTFILES_REPO, DOTFILES_NO_START=1 (do not start apps)
set -euo pipefail

BRANCH="${DOTFILES_BRANCH:-2027}"
REPO="${DOTFILES_REPO:-https://github.com/utiiz/.dotfiles.git}"
CLONE_DIR="$HOME/.dotfiles"
OS="$(uname -s)"
LINKS_ONLY=""
WARNINGS=()

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!!  %s\033[0m\n' "$*"; WARNINGS+=("$*"); }
die() { printf '\033[1;31mxx  %s\033[0m\n' "$*" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }

for arg in "$@"; do
  case "$arg" in
    --links) LINKS_ONLY=1 ;;
    *) die "Unknown option: $arg" ;;
  esac
done

load_brew() {
  local brew
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$brew" ]; then eval "$("$brew" shellenv)"; return 0; fi
  done
  return 1
}

# ---- Packages ---------------------------------------------------------
install_prerequisites() {
  if [ "$OS" = Darwin ]; then
    if ! load_brew; then
      step "Homebrew (asks for your password, also installs git)"
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      load_brew || die "Homebrew is not available"
    fi
  elif has apt-get; then
    if ! has git || ! has curl; then
      step "git and curl"
      sudo -E apt-get update -qq
      sudo -E apt-get install -y -qq git curl ca-certificates
    fi
  else
    die "Unsupported system: macOS or Debian only"
  fi
}

install_packages() {
  if [ "$OS" = Darwin ]; then
    step "Homebrew packages"
    brew bundle --file "$DOTFILES/macos/Brewfile" ||
      warn "Some Homebrew packages failed: run 'brew bundle --file ~/.dotfiles/macos/Brewfile'"
  else
    step "Debian packages"
    sudo -E apt-get update -qq
    # shellcheck disable=SC2046
    sudo -E env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq $(cat "$DOTFILES/debian/packages.txt")
    has mise || [ -x "$HOME/.local/bin/mise" ] || curl -fsSL https://mise.run | sh
  fi
  export PATH="$HOME/.local/bin:$PATH"

  step "Tools (mise)"
  mise install --yes || warn "Some mise tools failed: run 'mise install' again (GitHub limits anonymous downloads)"
  mise reshim || true
}

clone_plugin() {
  [ -d "$2" ] || git clone -q --depth 1 "https://github.com/$1" "$2" || warn "Could not clone $1"
}

install_plugins() {
  step "zsh and tmux plugins"
  mkdir -p "$HOME/.zsh" "$HOME/.tmux/plugins"
  clone_plugin zsh-users/zsh-autosuggestions "$HOME/.zsh/zsh-autosuggestions"
  clone_plugin zsh-users/zsh-syntax-highlighting "$HOME/.zsh/zsh-syntax-highlighting"
  clone_plugin tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"

  # A private tmux server, so that running sessions are not touched
  (
    TMUX_TMPDIR="$(mktemp -d)"
    export TMUX_TMPDIR
    unset TMUX
    tmux -f /dev/null new-session -d -s install
    tmux set-environment -g TMUX_PLUGIN_MANAGER_PATH "$HOME/.tmux/plugins/"
    "$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null
    result=$?
    tmux kill-server
    exit "$result"
  ) || warn "tmux plugins: open tmux, then press Ctrl-A and I"
}

# ---- Links ------------------------------------------------------------
# link <file in the repo> <target>: an existing file is kept as <target>.bak-<date>
link() {
  local source="$DOTFILES/$1" target="$2"
  [ -e "$source" ] || die "Missing file: $source"
  if [ -L "$target" ]; then
    [ "$(readlink "$target")" = "$source" ] && return 0
    rm "$target"
  elif [ -e "$target" ]; then
    mv "$target" "$target.bak-$(date +%Y%m%d%H%M%S)"
    echo "    saved: $target.bak-*"
  fi
  mkdir -p "$(dirname "$target")"
  ln -s "$source" "$target"
  echo "    $target"
}

# create <target>: write stdin to a private file, only if it does not exist
create() {
  if [ -e "$1" ]; then cat >/dev/null; return 0; fi
  mkdir -p "$(dirname "$1")"
  (umask 077; cat >"$1")
  echo "    $1"
}

link_configs() {
  step "Config files"
  local script
  link common/zsh/zshrc "$HOME/.zshrc"
  link common/zsh/zshenv "$HOME/.zshenv"
  link common/tmux/tmux.conf "$HOME/.tmux.conf"
  link common/tmux/cht-languages "$HOME/.config/tmux-cht/languages"
  link common/tmux/cht-command "$HOME/.config/tmux-cht/command"
  link common/git/gitconfig "$HOME/.gitconfig"
  link common/git/ignore "$HOME/.config/git/ignore"
  link common/git/gitmoji.json "$HOME/.config/git/gitmoji.json"
  link common/starship/starship.toml "$HOME/.config/starship.toml"
  link common/mise/config.toml "$HOME/.config/mise/config.toml"
  link common/nvim "$HOME/.config/nvim"
  for script in "$DOTFILES"/common/bin/*; do
    link "common/bin/$(basename "$script")" "$HOME/.local/bin/$(basename "$script")"
  done

  if [ "$OS" = Darwin ]; then
    link macos/ghostty "$HOME/.config/ghostty"
    link macos/sketchybar "$HOME/.config/sketchybar"
    link macos/spaceman/config.toml "$HOME/Library/Application Support/Spaceman/config.toml"
  fi

  step "Private files (never committed)"
  create "$HOME/.zshrc.local" </dev/null
  create "$HOME/.config/dotfiles/snippets.txt" </dev/null
  create "$HOME/.config/dotfiles/nvim.lua" <<'LUA'
-- Settings private to this machine, loaded before the plugins. Example:
-- vim.g.gitblame_remote_domains = { ['ssh.gitlab.example.com'] = 'gitlab.example.com' }
LUA
  (umask 077; mkdir -p "$HOME/.ssh")
  create "$HOME/.ssh/config" <<'SSH'
# One block per mission, for example:
# Host gitlab.example.com
#     User git
#     IdentityFile ~/.ssh/id_ed25519_work
#     IdentitiesOnly yes

# The passphrase is asked on the first use of a key, then the agent keeps it
# (on macOS, the Keychain remembers it for good)
Host *
    AddKeysToAgent yes
    IgnoreUnknown UseKeychain
    UseKeychain yes
SSH
  grep -qi '^[[:space:]]*AddKeysToAgent' "$HOME/.ssh/config" ||
    warn "Add 'AddKeysToAgent yes' under 'Host *' in ~/.ssh/config, or the passphrase is asked on every use"
  if [ "$OS" = Darwin ]; then
    create "$HOME/.config/dotfiles/.env" <"$DOTFILES/.env.example"
    create "$HOME/.gitconfig.local" <<'GIT'
[credential]
  helper = osxkeychain
# [user]
#   email = you@work.example
GIT
  else
    create "$HOME/.gitconfig.local" <<'GIT'
[credential]
  helper = store
# [user]
#   email = you@work.example
GIT
  fi
}

# ---- System -----------------------------------------------------------
configure_debian() {
  local zsh_path
  zsh_path="$(command -v zsh)"
  if [ "$(getent passwd "$(id -un)" | cut -d: -f7)" != "$zsh_path" ]; then
    step "zsh as the default shell"
    sudo chsh -s "$zsh_path" "$(id -un)"
  fi
  if ! locale -a | grep -qi '^en_US.utf-\?8$'; then
    step "en_US.UTF-8 locale"
    echo 'en_US.UTF-8 UTF-8' | sudo tee -a /etc/locale.gen >/dev/null
    sudo locale-gen >/dev/null
    sudo update-locale LANG=en_US.UTF-8
  fi
}

start_macos_apps() {
  if has aerospace; then
    warn "AeroSpace is installed: two window managers fight each other. Run 'brew uninstall --cask aerospace'"
    aerospace enable off >/dev/null 2>&1 || true
  fi
  [ -z "${DOTFILES_NO_START:-}" ] || return 0
  step "sketchybar and Spaceman"
  brew services restart sketchybar || warn "sketchybar did not start: 'brew services restart sketchybar'"
  open -a Spaceman || warn "Spaceman did not start: open it from Applications"
}

# ---- Main -------------------------------------------------------------
[ "$(id -u)" -ne 0 ] || die "Run as your normal user, not as root"

# Started with `bash -c "$(curl ...)"`: get the repository, then run its own copy
SELF="${BASH_SOURCE[0]:-}"
if [ -z "$SELF" ] || [ ! -f "$(dirname "$SELF")/common/zsh/zshrc" ]; then
  install_prerequisites
  if [ ! -d "$CLONE_DIR" ]; then
    step "Cloning into $CLONE_DIR"
    git clone -q -b "$BRANCH" "$REPO" "$CLONE_DIR"
  elif [ ! -f "$CLONE_DIR/install.sh" ]; then
    die "$CLONE_DIR exists on another branch. Run: git -C $CLONE_DIR fetch && git -C $CLONE_DIR switch $BRANCH"
  fi
  exec bash "$CLONE_DIR/install.sh" "$@"
fi
DOTFILES="$(cd "$(dirname "$SELF")" && pwd)"

if [ -n "$LINKS_ONLY" ]; then
  link_configs
  exit 0
fi

install_prerequisites
link_configs
install_packages
install_plugins
if [ "$OS" = Darwin ]; then start_macos_apps; else configure_debian; fi

step "Done"
if [ "${#WARNINGS[@]}" -gt 0 ]; then
  printf '    - %s\n' "${WARNINGS[@]}"
fi
echo "    Open a new terminal, run 'nvim' once, then follow 'After the install' in README.md"
