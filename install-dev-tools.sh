#!/usr/bin/env bash
#
# install-dev-tools.sh
# Bootstrap a Mac with common developer tools.
#
# Usage:
#   bash install-dev-tools.sh            # install everything
#   bash install-dev-tools.sh core       # only core CLI tools
#   bash install-dev-tools.sh apps       # only GUI apps (casks)
#   bash install-dev-tools.sh languages  # only language runtimes
#   bash install-dev-tools.sh --dry-run  # show what would be installed
#
# Safe to re-run: each step checks before installing.

set -euo pipefail

DRY_RUN=0
GROUP="all"

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    core|apps|languages|all) GROUP="$arg" ;;
    -h|--help)
      sed -n '2,15p' "$0"
      exit 0
      ;;
  esac
done

# ---------- helpers ----------

log()  { printf "\033[1;34m==>\033[0m %s\n" "$*"; }
ok()   { printf "\033[1;32m  ok\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m  !!\033[0m %s\n" "$*"; }
err()  { printf "\033[1;31m  xx\033[0m %s\n" "$*" >&2; }

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf "  [dry-run] %s\n" "$*"
  else
    eval "$@"
  fi
}

have() { command -v "$1" >/dev/null 2>&1; }

brew_install() {
  local pkg="$1"
  if brew list --formula --versions "$pkg" >/dev/null 2>&1; then
    ok "$pkg already installed"
  else
    log "installing $pkg"
    run "brew install $pkg"
  fi
}

cask_install() {
  local pkg="$1"
  if brew list --cask --versions "$pkg" >/dev/null 2>&1; then
    ok "$pkg (cask) already installed"
  elif [ -d "/Applications/$2" ] 2>/dev/null; then
    ok "$pkg already in /Applications"
  else
    log "installing $pkg (cask)"
    run "brew install --cask $pkg"
  fi
}

# ---------- prerequisites ----------

if [[ "$(uname)" != "Darwin" ]]; then
  err "this script is for macOS"
  exit 1
fi

# Xcode Command Line Tools (provides git, cc, make, etc.)
if ! xcode-select -p >/dev/null 2>&1; then
  log "installing Xcode Command Line Tools (a GUI prompt will appear)"
  run "xcode-select --install"
  warn "re-run this script after the CLT installation completes"
  [ "$DRY_RUN" -eq 0 ] && exit 0
else
  ok "Xcode Command Line Tools present"
fi

# Homebrew
if ! have brew; then
  log "installing Homebrew"
  run '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
  # Add brew to PATH for current shell (Apple Silicon vs Intel)
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
else
  ok "Homebrew present"
fi

if [ "$DRY_RUN" -eq 0 ]; then
  log "updating Homebrew"
  brew update >/dev/null
fi

# ---------- core CLI tools ----------

install_core() {
  log "== core CLI tools =="
  local pkgs=(
    git            # version control
    gh             # github cli
    curl
    wget
    jq             # json processor
    yq             # yaml processor
    ripgrep        # fast grep (rg)
    fd             # fast find
    fzf            # fuzzy finder
    bat            # cat with syntax highlighting
    eza            # modern ls
    tree
    htop
    tmux
    zsh
    starship       # shell prompt
    direnv         # per-directory env
    gnupg          # gpg
    openssh
    coreutils
    make
    cmake
    pkg-config
    docker         # docker cli (use Docker Desktop or OrbStack for engine)
    docker-compose
  )
  for p in "${pkgs[@]}"; do brew_install "$p"; done
}

# ---------- language runtimes ----------

install_languages() {
  log "== language runtimes =="

  # Node via fnm + bun
  brew_install fnm
  brew_install node          # baseline node + npm
  brew_install bun           # bun runtime + package manager
  brew_install pnpm
  brew_install yarn

  # Python
  brew_install python
  brew_install pyenv
  brew_install pipx
  brew_install uv            # fast python package manager

  # Other common runtimes — comment out anything you don't want
  brew_install go
  brew_install rustup-init
  if have rustup-init && ! have rustc; then
    log "initializing rustup toolchain"
    run "rustup-init -y --no-modify-path"
  fi
  brew_install deno
}

# ---------- GUI apps (casks) ----------

install_apps() {
  log "== GUI applications =="
  cask_install visual-studio-code "Visual Studio Code.app"
  cask_install cursor             "Cursor.app"
  cask_install iterm2             "iTerm.app"
  cask_install ghostty            "Ghostty.app"
  cask_install rectangle          "Rectangle.app"   # window manager
  cask_install raycast            "Raycast.app"
  cask_install google-chrome      "Google Chrome.app"
  cask_install firefox            "Firefox.app"
  cask_install slack              "Slack.app"
  cask_install notion             "Notion.app"
  cask_install postman            "Postman.app"
  cask_install tableplus          "TablePlus.app"
  cask_install orbstack           "OrbStack.app"    # docker desktop alternative
  cask_install figma              "Figma.app"
  cask_install spotify            "Spotify.app"
  cask_install vlc                "VLC.app"
  cask_install the-unarchiver     "The Unarchiver.app"
  cask_install font-jetbrains-mono ""               # nerd fonts
  cask_install font-fira-code     ""
}

# ---------- dispatch ----------

case "$GROUP" in
  core)      install_core ;;
  apps)      install_apps ;;
  languages) install_languages ;;
  all)
    install_core
    install_languages
    install_apps
    ;;
esac

log "done. you may need to open a new terminal for PATH changes to take effect."
