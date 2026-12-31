# Mac terminal

My iTerm2, Apple Terminal, zsh and Vim setup: Ubuntu purple with orange and sand.

![Terminal showing the welcome panel, the state of every project, and the git branch in the prompt](screenshots/terminal.png)

## Screenshots

**Files with icons and git state** (`ll` and `lt`)

![File list and folder tree with icons](screenshots/files.png)

**Coloured git diffs** (`changes`)

![Git diff with added lines in green and removed lines in red](screenshots/changes.png)

**Vim** with matching colours, git markers and indent guides

![JavaScript file open in Vim](screenshots/vim.png)

**Find any file in Vim** (Ctrl+P)

![File finder in Vim with a preview of the selected file](screenshots/vim-find.png)

The projects shown are made up. iTerm2 also adds a status bar and a faint project name, not shown here.

## Set up a new Mac

In Apple's Terminal, with iTerm2 closed:

```sh
xcode-select --install        # only if git isn't installed yet; wait for it to finish
git clone https://github.com/shubhamexpo/mac-terminal.git ~/Development/mac-terminal
cd ~/Development/mac-terminal
./install.sh
```

Then open iTerm2 or Apple's Terminal and type `features`. In Vim, press Space then `?`.

### Only using Apple's Terminal

You don't need iTerm2. Run this instead of `./install.sh`:

```sh
./install.sh --no-iterm
```

It adds an **Ubuntu** profile to Terminal and makes it the default. To add only the colours, with no other changes,
open `terminal/Ubuntu.terminal`; the font needs `brew install --cask font-jetbrains-mono-nerd-font`.

To go back to the normal look: Terminal → Settings → Profiles → Basic → Default.

### Good to know

The installer is safe to run again. Anything it replaces is saved in `~/.terminal-backup`.

If iTerm2 opens with a different look: Settings → Profiles → Ubuntu → Other Actions → Set as Default.

## The clever bits

- **Plain English to a command.** Type `show the 3 biggest files here`, press **Ctrl+G**, and it becomes the right
  command. Nothing runs until you press Enter.
- **`rewind`** goes back in time, even if you never committed. Projects in `~/Development` are snapshotted every
  5 minutes while you work and kept for 7 days in `~/.local/share/rewind`, separate from your own git history.
  Ignored files, `.env` files, keys and `node_modules` are left out. To turn it off, put `_ut_rewind=off` in
  `~/.config/ubuntu-terminal.local.zsh`.
- **`phone`** shows a code to scan, which opens the site you're building on your phone.

## iTerm2 or Apple's Terminal?

Both get the same colours, prompt, commands and icons. Only iTerm2 has the status bar, the project name in
the corner, Cmd+arrow keys, and full `theme classic` colours. `show` opens images in the window in iTerm2 and in a
preview in Terminal, and `side` opens a split in iTerm2 and a new window in Terminal.

Ctrl+G, `please`, `ask`, `why`, `explain` and `save` without a message use [Claude Code](https://claude.com/claude-code), which you
install and sign in to separately. Everything else works without it.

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
| `terminal/` | The Ubuntu profile for Apple's Terminal |
| `vim/` | Vim settings and colours |
| `fastfetch/`, `btop/` | Welcome panel and system monitor |
| `screenshots/` | Pictures for this page |

## Not included

Your projects, SSH keys, git name and email, other apps' settings, and extra lines in `~/.zshrc`
such as the Android and Java paths.
