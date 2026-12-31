# Mac terminal

My iTerm2, zsh and Vim setup: Ubuntu purple with orange and sand.

## Set up a new Mac

In Apple's Terminal, with iTerm2 closed:

```sh
xcode-select --install        # only if git isn't installed yet; wait for it to finish
git clone https://github.com/shubhamexpo/mac-terminal.git ~/Development/mac-terminal
cd ~/Development/mac-terminal
./install.sh
```

This repo is private, so git will ask you to sign in to GitHub. The password it asks for is a
[personal access token](https://github.com/settings/tokens), not your GitHub password.

Then open iTerm2 and type `features`. In Vim, press Space then `?`.

The installer is safe to run again. Anything it replaces is saved in `~/.terminal-backup`.

If iTerm2 opens with a different look: Settings → Profiles → Ubuntu → Other Actions → Set as Default.

## Change something

1. Edit the files on your Mac as usual, such as `~/.config/ubuntu-terminal.zsh` or `~/.vimrc`.
2. In this folder, run `./sync.sh` to copy the changes here.
3. Run `save what changed`, then `push`.

On another Mac, run `pull`, then `./install.sh --files-only`.

## Settings for one Mac only

Put them in `~/.config/ubuntu-terminal.local.zsh`. It's never copied to this repo, so it's the place
for API keys, or a different name in the prompt:

```sh
_ut_name='shubham@work'
```

## What's here

| Path | What it is |
|---|---|
| `install.sh` | Sets up a Mac |
| `sync.sh` | Copies this Mac's settings into the repo |
| `Brewfile` | Apps, fonts and tools to install |
| `zsh/` | Prompt, colours, commands and shortcuts |
| `iterm2/` | The Ubuntu and Ubuntu Classic profiles |
| `vim/` | Vim settings and colours |
| `fastfetch/`, `btop/` | Welcome panel and system monitor |

## Not included

Your projects, SSH keys, git name and email, other apps' settings, and extra lines in `~/.zshrc`
such as the Android and Java paths.
