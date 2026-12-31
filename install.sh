#!/bin/bash
# Sets up the terminal on a Mac. Safe to run again: it backs up what it replaces.
#   ./install.sh                 everything
#   ./install.sh --no-iterm      for Apple's Terminal only, without iTerm2
#   ./install.sh --files-only    only copy settings (no Homebrew, Node or app changes)
set -euo pipefail
cd "$(dirname "$0")"

FILES_ONLY=0 ITERM=1
for arg in "$@"; do
  case "$arg" in
    --files-only) FILES_ONLY=1 ;;
    --no-iterm) ITERM=0 ;;
    *) echo "usage: ./install.sh [--no-iterm] [--files-only]"; exit 1 ;;
  esac
done
[[ "$(uname)" == Darwin ]] || { echo "This is for macOS only."; exit 1; }

BACKUP="$HOME/.terminal-backup/$(date +%Y%m%d-%H%M%S)"
step() { printf '\n\033[1;38;5;209m%s\033[0m\n' "$1"; }
keep() {   # back up a file before changing it
  [[ -e "$1" ]] || return 0
  mkdir -p "$BACKUP$(dirname "${1#"$HOME"}")"; cp -p "$1" "$BACKUP${1#"$HOME"}"
}
put() {    # put SOURCE TARGET
  cmp -s "$1" "$2" && return 0
  keep "$2"; mkdir -p "$(dirname "$2")"; cp "$1" "$2"; echo "  ${2/#$HOME/~}"
}
clone() {  # clone URL FOLDER [TAG]
  [[ -d "$2" ]] && return 0
  git clone -q --depth 1 ${3:+--branch "$3"} -c advice.detachedHead=false "$1" "$2"; echo "  ${2/#$HOME/~}"
}

if (( ! FILES_ONLY )); then
  step "Homebrew and apps"
  if ! command -v brew >/dev/null; then
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [[ -x $b ]] && eval "$($b shellenv)"; done
  fi
  if ! command -v brew >/dev/null; then
    echo "Installing Homebrew. It will ask for your Mac password."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [[ -x $b ]] && eval "$($b shellenv)"; done
  fi
  if (( ! ITERM )); then
    grep -vE '^cask "(iterm2|font-jetbrains-mono|font-meslo-lg-nerd-font)"' Brewfile | brew bundle --no-upgrade --file=-
  # An iTerm2 that was downloaded by hand is fine; don't install a second one
  elif [[ -d /Applications/iTerm.app ]] && ! brew list --cask iterm2 >/dev/null 2>&1; then
    grep -v '^cask "iterm2"' Brewfile | brew bundle --no-upgrade --file=-
  else
    brew bundle --no-upgrade --file=Brewfile
  fi
fi

step "Oh My Zsh, nvm and the Vim plugin"
clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
clone https://github.com/nvm-sh/nvm.git "$HOME/.nvm" v0.42.0
clone https://github.com/airblade/vim-gitgutter.git "$HOME/.vim/pack/plugins/start/vim-gitgutter"

step "Settings"
put zsh/ubuntu-terminal.zsh   "$HOME/.config/ubuntu-terminal.zsh"
(( ! ITERM )) || put iterm2/ubuntu.json "$HOME/Library/Application Support/iTerm2/DynamicProfiles/ubuntu.json"
put vim/vimrc                 "$HOME/.vimrc"
put vim/colors/ubuntu-warm.vim "$HOME/.vim/colors/ubuntu-warm.vim"
put fastfetch/config.jsonc    "$HOME/.config/fastfetch/config.jsonc"
put btop/themes/ubuntu.theme  "$HOME/.config/btop/themes/ubuntu.theme"
[[ -e "$HOME/.config/btop/btop.conf" ]] || put btop/btop.conf "$HOME/.config/btop/btop.conf"
mkdir -p "$HOME/.vim/undo" "$HOME/.vim/swap"; chmod 700 "$HOME/.vim/undo" "$HOME/.vim/swap"

step "~/.zshrc"
Z="$HOME/.zshrc"
if [[ ! -e "$Z" ]]; then
  printf 'export ZSH="$HOME/.oh-my-zsh"\nZSH_THEME=""\nplugins=(git sudo extract colored-man-pages)\nsource $ZSH/oh-my-zsh.sh\n' > "$Z"
  echo "  created"
fi
if grep -q 'ubuntu-terminal.zsh' "$Z"; then echo "  already loads the theme"
else
  keep "$Z"
  if ! grep -q 'oh-my-zsh.sh' "$Z"; then
    printf '\nexport ZSH="$HOME/.oh-my-zsh"\nZSH_THEME=""\nplugins=(git sudo extract colored-man-pages)\nsource $ZSH/oh-my-zsh.sh\n' >> "$Z"
  else
    sed -i '' -E -e 's/^ZSH_THEME=.*/ZSH_THEME=""/' -e 's/^plugins=\(git\)$/plugins=(git sudo extract colored-man-pages)/' "$Z"
  fi
  printf '\n# >>> terminal customisation >>>\n[[ -r ~/.config/ubuntu-terminal.zsh ]] && source ~/.config/ubuntu-terminal.zsh\n# <<< terminal customisation <<<\n' >> "$Z"
  echo "  now loads the theme"
fi

if (( ! FILES_ONLY )); then
  step "Node 22 (switched on by projects with an .nvmrc)"
  bash -c 'export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh" --no-use; [[ "$(nvm version 22)" != N/A ]] || nvm install 22 --no-progress; [[ -s "$NVM_DIR/alias/default" && "$(cat "$NVM_DIR/alias/default")" == system ]] || nvm alias default system' || echo "  Skipped. Later, run: nvm install 22"

  if (( ITERM )); then
  step "iTerm2"
  if pgrep -xq iTerm2; then
    echo "  iTerm2 is open, so its app settings were left alone."
    echo "  Quit it, then run ./install.sh again from Apple's Terminal."
  else
    defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string 6F0E3C52-8A1D-4B7E-9C35-CA7B0CC1A001
    defaults write com.googlecode.iterm2 TabStyleWithAutomaticOption -int 3
    defaults write com.googlecode.iterm2 StatusBarPosition -int 1
    defaults write com.googlecode.iterm2 TerminalMargin -int 14
    defaults write com.googlecode.iterm2 TerminalVMargin -int 10
    echo "  Ubuntu is the default profile"
  fi
  fi
fi

if (( ! FILES_ONLY )); then
  step "Apple's Terminal"
  has_profile() { [[ "$(osascript -e 'tell application "Terminal" to exists settings set "Ubuntu"' 2>/dev/null)" == true ]]; }
  if ! has_profile; then
    open -a Terminal terminal/Ubuntu.terminal      # imports it, and opens a window with it
    for _ in 1 2 3 4 5 6 7 8 9 10; do has_profile && break; sleep 0.5; done
  fi
  if has_profile && osascript -e 'tell application "Terminal"' -e 'set default settings to settings set "Ubuntu"' \
       -e 'set startup settings to settings set "Ubuntu"' -e 'end tell' >/dev/null 2>&1; then
    echo "  Ubuntu is the default profile"
  else
    echo "  To finish: Terminal > Settings > Profiles > Ubuntu > Default"
  fi
fi

step "Done"
[[ -d "$BACKUP" ]] && echo "Replaced files are saved in ${BACKUP/#$HOME/~}"
(( ITERM )) && app="iTerm2 or Terminal" || app="Terminal"
echo "Open a new $app window and type: features"
