#!/bin/bash
# Copies this Mac's current settings back into the repo, ready to commit.
set -euo pipefail
cd "$(dirname "$0")"
cp "$HOME/.config/ubuntu-terminal.zsh" zsh/
cp "$HOME/Library/Application Support/iTerm2/DynamicProfiles/ubuntu.json" iterm2/
cp "$HOME/.vimrc" vim/vimrc
cp "$HOME/.vim/colors/ubuntu-warm.vim" vim/colors/
cp "$HOME/.config/fastfetch/config.jsonc" fastfetch/
cp "$HOME/.config/btop/themes/ubuntu.theme" btop/themes/
if grep -rnEI --exclude-dir=.git --exclude=sync.sh 'ghp_|github_pat_|sk-[A-Za-z0-9_-]{16}|AKIA[0-9A-Z]{16}|xox[bap]-|PRIVATE KEY|(TOKEN|SECRET|PASSWORD)=["'\'']?[A-Za-z0-9]' .; then
  echo; echo "Stopped: the lines above look like secrets. Move them to ~/.config/ubuntu-terminal.local.zsh, which is never copied here."; exit 1
fi
if [[ -z "$(git status --porcelain)" ]]; then echo "Already up to date."
else git status --short; echo; echo 'To upload: save "what changed", then push'; fi
