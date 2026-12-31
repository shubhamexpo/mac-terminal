# Ubuntu-style terminal, loaded from ~/.zshrc
# Settings for one Mac only go in ~/.config/ubuntu-terminal.local.zsh

_ut_name='shubham@macbook'      # name shown in the prompt
_ut_brew=/opt/homebrew; [[ -d $_ut_brew ]] || _ut_brew=/usr/local     # Apple Silicon or Intel
(( $+commands[brew] )) || { [[ -x $_ut_brew/bin/brew ]] && eval "$($_ut_brew/bin/brew shellenv)" }
[[ -r ~/.config/ubuntu-terminal.local.zsh ]] && source ~/.config/ubuntu-terminal.local.zsh

# --- Colours: `theme warm` or `theme classic` -------------------------------
_ut_state=~/.config/ubuntu-terminal.theme
_ut_apply() {
  if [[ $1 == classic ]]; then
    _ut_user=10 _ut_path=12 _ut_git=11
    export LSCOLORS=ExGxFxdaCxDaDahbadacec
    export EZA_COLORS='reset:di=1;94:ex=1;92:ln=36:or=31:sn=38;5;245:sb=38;5;245:da=38;5;245:xx=38;5;240:ga=32:gm=33:gd=31:gv=33'
  else
    _ut_user='#ff7f50' _ut_path='#ffd0a1' _ut_git=13
    export LSCOLORS=DxGxFxdaCxDaDahbadacec
    export EZA_COLORS='reset:di=1;33:ex=38;2;255;127;80:ln=36:or=31:sn=38;5;245:sb=38;5;245:da=38;5;245:xx=38;5;240:ga=32:gm=33:gd=31:gv=33'
  fi
}
_ut_profile() {
  [[ $TERM_PROGRAM == iTerm.app && -t 1 ]] || return 0
  if [[ $1 == classic ]]; then printf '\e]1337;SetProfile=Ubuntu Classic\a'
  else printf '\e]1337;SetProfile=Ubuntu\a'; fi
}
theme() {
  case $1 in
    warm|classic) print -r -- $1 >| $_ut_state; _ut_apply $1; _ut_profile $1 ;;
    *) print "usage: theme warm | theme classic"; return 1 ;;
  esac
}
_ut_now=warm; [[ -r $_ut_state ]] && _ut_now=$(<$_ut_state)
_ut_apply $_ut_now
[[ $_ut_now == classic ]] && _ut_profile classic

# --- Prompt: user@host:folder (branch*)$ ------------------------------------
setopt prompt_subst
[[ $COLORTERM == (truecolor|24bit) || $TERM_PROGRAM == iTerm.app ]] || zmodload zsh/nearcolor     # older Macs: closest of 256 colours
ZSH_THEME_TERM_TAB_TITLE_IDLE='%1~'      # tabs show the folder name
ZSH_THEME_GIT_PROMPT_PREFIX=' ('
ZSH_THEME_GIT_PROMPT_SUFFIX=')'
ZSH_THEME_GIT_PROMPT_DIRTY='*'
ZSH_THEME_GIT_PROMPT_CLEAN=''
PROMPT='%B%F{$_ut_user}${_ut_name}%f%b:%B%F{$_ut_path}%~%f%b%F{$_ut_git}$(git_prompt_info)%f$ '
RPROMPT='%(?..%F{red}exit %?%f )%F{8}${_ut_took}%f'

# --- Time long commands; notify when one over 30s finishes ------------------
zmodload zsh/datetime
autoload -Uz add-zsh-hook
_ut_preexec() { _ut_prev=$_ut_line; _ut_line=$1; _ut_start=$EPOCHREALTIME; _ut_cmd=${1%% *} }
_ut_precmd() {
  _ut_took=''
  [[ -n $_ut_start ]] || return 0
  local -i s=$(( EPOCHREALTIME - _ut_start )); _ut_start=''
  if (( s >= 60 )); then _ut_took="$(( s / 60 ))m $(( s % 60 ))s"
  elif (( s >= 2 )); then _ut_took="${s}s"; fi
  if (( s >= 30 )); then
    case $_ut_cmd in
      vi|vim|nvim|nano|less|man|ssh|top|htop|btop|monitor|claude|tmux|fg|awake|commits|dev|serve|dlogs|dsh) ;;
      *) if [[ $TERM_PROGRAM == iTerm.app ]]; then printf '\e]9;%s finished (%s)\a' "$_ut_cmd" "$_ut_took"
         else ( osascript -e 'on run a' -e 'display notification (item 1 of a) with title "Terminal"' -e 'end run' -- "$_ut_cmd finished ($_ut_took)" >/dev/null 2>&1 & ); fi ;;
    esac
  fi
}
add-zsh-hook preexec _ut_preexec
add-zsh-hook precmd _ut_precmd

# --- Ubuntu commands --------------------------------------------------------
apt() {   # apt, backed by Homebrew
  local c=$1; (( $# )) && shift
  case $c in
    install|search|update|upgrade) brew $c "$@" ;;
    remove|purge) brew uninstall "$@" ;;
    autoremove)   brew autoremove "$@" ;;
    show)         brew info "$@" ;;
    list)         brew list "$@" ;;
    *) print "usage: apt install|remove|search|show|list|update|upgrade|autoremove [package]"; return 1 ;;
  esac
}
alias xdg-open='open'
alias sysinfo='fastfetch'

# --- Search with previews: Ctrl+R history, Ctrl+T files, Option+C folders ---
if [[ -o interactive && -t 0 ]]; then
  export BAT_THEME=ansi
  export FZF_DEFAULT_OPTS="--height=50% --layout=reverse --border=rounded --color=16,bg+:0,gutter:-1"
  export FZF_CTRL_T_OPTS="--preview 'if [ -d {} ]; then ls -A {}; else bat --style=numbers --color=always --line-range=:200 {}; fi'"
  export FZF_ALT_C_OPTS="--preview 'ls -A {}'"
  (( $+commands[fzf] )) && source <(fzf --zsh)
  bindkey 'ç' fzf-cd-widget     # macOS sends ç for Option+C
fi
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"       # z <part-of-folder-name>

# --- Welcome panel in new windows (delete this block to turn it off) -
if [[ -o interactive && -t 1 && $TERM_PROGRAM == (iTerm.app|Apple_Terminal) && $SHLVL -eq 1 ]] && (( $+commands[fastfetch] )); then
  fastfetch
fi

[[ -t 0 ]] && stty -ixon       # lets Vim use Ctrl+S and Ctrl+Q

# --- Everyday commands (type `features` for the list) -----------------------
proj() {            # pick a project in ~/Development and go there
  local d
  d=$(print -rl -- ~/Development/*(N/:t) | fzf --query="$*" --select-1 --prompt='project> ' \
      --preview 'git -C ~/Development/{} log --oneline --color=always -8 2>/dev/null; ls -A ~/Development/{}') || return 0
  cd ~/Development/"$d"
}
branch() {          # pick a git branch and switch to it
  local b
  b=$(git branch --sort=-committerdate --format='%(refname:short)') || return 1
  b=$(print -r -- "$b" | fzf --query="$*" --prompt='branch> ' --preview 'git log --oneline --color=always -15 {} --') || return 0
  git switch "$b"
}
up() { local -i n=${1:-1}; local p=; while (( n-- > 0 )); do p+=../; done; cd "${p:-.}" }
ports() { lsof -nP -iTCP -sTCP:LISTEN | awk 'NR==1 || !seen[$2 $9]++ {printf "%-18s %-8s %s\n", $1, $2, $9}' }
killport() {        # stop whatever is listening on a port, after asking
  [[ $1 == <1-65535> ]] || { print "usage: killport 3000"; return 1 }
  local -a pids; pids=(${(f)"$(lsof -nP -tiTCP:$1 -sTCP:LISTEN)"})
  (( $#pids )) || { print "Nothing is listening on port $1"; return 1 }
  ps -o pid=,command= -p ${(j:,:)pids}
  read -q "?Stop this? [y/N] " || { print; return 1 }
  print; kill $pids
}
fkill() {           # pick processes to stop (Tab selects several)
  local -a pids
  pids=(${(f)"$(ps -u $UID -o pid=,%cpu=,comm= | sort -k2 -rn | fzf --multi --prompt='stop> ' | awk '{print $1}')"})
  (( $#pids )) && kill $pids
}
serve() { print "http://localhost:${1:-8000}  (Ctrl+C to stop)"; python3 -m http.server ${1:-8000} --bind 127.0.0.1 }
localip() { ipconfig getifaddr en0 || ipconfig getifaddr en1 || print "Not connected" }
note() {            # note some text = save it; note = show them all
  if (( $# )); then print -r -- "- $(date '+%Y-%m-%d %H:%M')  $*" >> ~/.terminal-notes.md && print saved
  elif [[ -s ~/.terminal-notes.md ]]; then command cat ~/.terminal-notes.md
  else print "No notes yet. Try: note call the bank"; fi
}
alias note='noglob note'
del() { (( $# )) || { print "usage: del file..."; return 1 }; /usr/bin/trash "$@" && print "Moved to Trash" }
bak() { [[ -e $1 ]] || { print "usage: bak file"; return 1 }; local t="${1%/}.$(date +%Y%m%d-%H%M%S).bak"; cp -Rpn "${1%/}" "$t" && print -r -- "$t" }
features() {
  local r sec
  for r in 'GO|' 'proj [name]|pick a project and go there' 'z name|jump to a folder you have visited' 'up 2|go up two folders' 'mkcd name|make a folder and enter it' \
    'MAGIC|' 'Ctrl+G|turn plain English into a command' 'please do x|same, as a command' 'rewind [file]|go back in time, even without commits' 'snap|save a snapshot now' 'phone [port]|open your dev site on your phone' 'qr text|make a QR code' \
    'PROJECT|' 'dev|start the project you are in' 'run [script]|pick any project script' 'search text|find text in files, open in VS Code' 'envcheck|settings missing from .env' 'side dev|run it next to this window' 'get url|call an API, coloured JSON' \
    'LOOK|' 'll|details with icons and git state' 'lt|folder tree' 'show file|view an image, Markdown or code' 'changes|coloured git diff' 'monitor|live system graphs, q to exit' \
    'FILES|' 'del file|move to Trash' 'bak file|make a dated copy' 'extract file.zip|unpack an archive' 'big|largest folders here' 'nodeclean|delete old node_modules, asks first' 'cpath [file]|copy the full path' 'copy file|copy the contents' \
    'GIT|' 'branch|pick a branch and switch' 'save [message]|commit everything; no message = Claude suggests one' 'commits|browse history with a preview' 'standup [days]|what you committed since yesterday' 'undo|take back the last commit, keep changes' 'push|push this branch, asks first' 'pull|get the latest changes' 'repos|state of all your projects' 'web|open the repo page' 'ignore file|add to .gitignore' \
    'DOCKER|' 'dps|running containers' 'dlogs [name]|follow logs' 'dsh [name]|open a shell inside' \
    'SYSTEM|' 'ports|what is listening on which port' 'killport 3000|stop what is using a port' 'fkill|pick a process to stop' 'serve [port]|share this folder in your browser' 'localip|your address on this network' 'sysinfo|system panel' 'apt install x|install software' \
    'HELP|' 'ask question|ask Claude in plain English' 'why|explain why the last command failed' 'explain command|what a command would do' 'tldr tar|short examples for a command' \
    'OTHER|' 'note text|save a note; note shows them all' 'remind 10m tea|notification later' 'awake 2h|stop the Mac sleeping' 'nvm install 22|add a Node version (switches by itself)' 'theme warm/classic|switch colours' \
    'KEYS|' 'features git|search this list' 'Tab|pick completions from a list' 'Ctrl+R|search history' 'Ctrl+T|find a file' 'Option+C|find a folder' 'Esc Esc|add sudo'; do
    if [[ -n $1 ]]; then
      [[ $r == *'|' ]] && { sec=${(L)r%|}; continue }
      [[ $sec == *${(L)1}* || ${(L)r} == *${(L)1}* ]] || continue
    fi
    if [[ $r == *'|' ]]; then print -P "\n%B%F{$_ut_user}${r%|}%f%b"
    else print -P "  %F{$_ut_path}${(r:20:)${r%%|*}}%f ${r#*|}"; fi
  done
  print
}
HISTSIZE=100000 SAVEHIST=100000
setopt hist_find_no_dups hist_reduce_blanks

# --- Visuals: icons, diffs, images, project badge ---------------------------
unalias ls ll la l 2>/dev/null
function ls {       # icons for plain `ls`; any flags use the standard ls
  if [[ "$*" == -* || "$*" == *' -'* ]]; then command ls -G "$@"
  else eza --icons=auto --group-directories-first "$@"; fi
}
alias ll='eza -la --icons=auto --group-directories-first --git --time-style=relative --no-user'
alias la='eza -a --icons=auto --group-directories-first'
alias l='ls'
alias lt='eza --tree --level=2 --icons=auto --group-directories-first --git-ignore'
changes() {         # what changed in git, side by side when the window is wide
  local -a o; (( COLUMNS >= 140 )) && o=(--side-by-side)
  [[ -n $(git ls-files --others --exclude-standard 2>/dev/null) ]] && print -P "%F{8}New files aren't shown here; see: git status%f"
  git diff --color=always HEAD "$@" | delta --line-numbers --syntax-theme=ansi --file-style='bold #ff7f50' --file-decoration-style='#ff7f50 ul' \
    --hunk-header-style='#ffd0a1' --hunk-header-decoration-style='none' --line-numbers-zero-style='#ab949f' \
    --minus-style='syntax #5c1a2b' --minus-emph-style='syntax #8a2740' --plus-style='syntax #1f4430' --plus-emph-style='syntax #2f6b49' $o
}
show() {            # show an image, Markdown or code file nicely
  [[ -f $1 ]] || { print "usage: show photo.png | README.md | app.js"; return 1 }
  case ${1:l} in
    *.png|*.jpg|*.jpeg|*.gif|*.webp|*.heic|*.pdf)
      [[ $TERM_PROGRAM == iTerm.app ]] || { qlmanage -p "$1" >/dev/null 2>&1; return 0 }     # a preview window; Space or Esc closes it
      printf '\e]1337;File=inline=1;width=auto;height=60%%;preserveAspectRatio=1:%s\a\n' "$(base64 -i "$1" | tr -d '\n')" ;;
    *.md|*.markdown) TERM=screen-256color CLICOLOR_FORCE=1 COLORTERM=truecolor glow -s dark -w $(( COLUMNS < 100 ? COLUMNS : 100 )) "$1" </dev/null | command cat ;;
    *) bat --style=numbers,header "$1" ;;
  esac
}
alias monitor='btop'
_ut_badge() {       # faint project name in the window's top-right corner
  [[ $TERM_PROGRAM == iTerm.app && -t 1 ]] || return 0
  local d=$PWD; while [[ $d != / && ! -e $d/.git ]]; do d=${d:h}; done
  local n=; [[ $d != / ]] && n=${d:t}
  [[ $n == $_ut_badge_now ]] && return 0; _ut_badge_now=$n
  printf '\e]1337;SetBadgeFormat=%s\a' "$(print -rn -- "$n" | base64 | tr -d '\n')"
}
add-zsh-hook chpwd _ut_badge
_ut_badge

# --- Node versions: nvm, switched automatically by a project's .nvmrc -------
export NVM_DIR=~/.nvm
_ut_nvm_load() { unfunction nvm 2>/dev/null; source $NVM_DIR/nvm.sh --no-use }
nvm() { _ut_nvm_load; nvm "$@" }     # loaded on first use, so new windows open fast
_ut_nvm_auto() {
  local d=$PWD want have
  while [[ $d != / && ! -f $d/.nvmrc ]]; do d=${d:h}; done
  if [[ -f $d/.nvmrc ]]; then
    [[ $d == $_ut_nvm_dir ]] && return 0
    (( $+functions[nvm_find_nvmrc] )) || _ut_nvm_load
    want=$(<$d/.nvmrc); want=${want//[[:space:]]/}; _ut_nvm_dir=$d
    have=$(nvm version "$want")
    if [[ $have == N/A ]]; then print -P "%F{yellow}This project needs Node $want. Run: nvm install%f"
    else nvm use --silent "$want" && print -P "%F{8}Node $have%f"; fi
  elif [[ -n $_ut_nvm_dir ]]; then
    _ut_nvm_dir=; nvm deactivate --silent >/dev/null 2>&1; print -P "%F{8}Node $(node -v)%f"
  fi
}
add-zsh-hook chpwd _ut_nvm_auto
_ut_nvm_auto

# --- Projects: `dev` starts one, `run` picks any script ---------------------
_ut_js_root() { local d=$PWD; while [[ $d != / ]]; do [[ -f $d/package.json ]] && { print -r -- $d; return }; d=${d:h}; done; print -u2 "No package.json here or above"; return 1 }
_ut_js_pm() {
  local d=$1
  while [[ $d != / ]]; do
    [[ -f $d/pnpm-lock.yaml ]] && { print pnpm; return }
    [[ -f $d/yarn.lock ]] && { print yarn; return }
    [[ -f $d/package-lock.json ]] && { print npm; return }
    [[ -e $d/.git ]] && break
    d=${d:h}
  done
  print npm
}
run() {             # run a package.json script; no name = pick from a list
  local root pm s want have
  root=$(_ut_js_root) || return 1; pm=$(_ut_js_pm $root); s=$1; (( $# )) && shift
  if [[ -z $s ]]; then
    s=$(jq -r '.scripts // {} | to_entries[] | "\(.key)\t\(.value)"' $root/package.json | fzf --delimiter='\t' --prompt="$pm run> " | cut -f1); [[ -n $s ]] || return 0
  fi
  if [[ -f $root/.nvmrc ]]; then
    want=${$(<$root/.nvmrc)#v}; have=${$(node -v)#v}
    [[ $want == <->* && ${want%%.*} != ${have%%.*} ]] && print -P "%F{yellow}Note: this project asks for Node $want, you have $have%f"
  fi
  if [[ ! -d $root/node_modules ]] && jq -e '(.dependencies // {}) + (.devDependencies // {}) | length > 0' $root/package.json >/dev/null; then
    read -q "?Packages aren't installed. Run $pm install first? [y/N] " && { print; (cd $root && $pm install) || return 1 }; print
  fi
  print -P "%F{8}$pm run $s%f"
  local sp=; [[ $_ut_rewind != off && $PWD == ~/Development/* ]] && { ( trap 'kill $! 2>/dev/null; exit' TERM; while true; do sleep 300 & wait $!; _ut_snap; done ) >/dev/null 2>&1 </dev/null &!; sp=$! }
  { if [[ $pm == npm ]] && (( $# )); then (cd $root && npm run $s -- "$@"); else (cd $root && $pm run $s "$@"); fi
  } always { [[ -n $sp ]] && kill $sp 2>/dev/null }
}
dev() {             # start the project you're in
  local root s; root=$(_ut_js_root) || return 1
  for s in dev start serve; do jq -e --arg s $s '.scripts[$s]' $root/package.json >/dev/null && { run $s "$@"; return }; done
  print "No dev or start script. Pick one:"; run
}

# --- Search text inside files; Enter opens it in VS Code ---------------------
search() {
  (( $# )) || { print "usage: search some text"; return 1 }
  local hit
  hit=$(rg --line-number --with-filename --no-heading --color=always --smart-case --fixed-strings -- "$*" . | fzf --ansi --delimiter=: --prompt='found> ' \
    --preview 'bat --style=numbers --color=always --highlight-line {2} {1}' --preview-window='up,55%,+{2}/2') || return 0
  code --goto "${hit%%:*}:${${hit#*:}%%:*}"
}

# --- Git: save and undo -----------------------------------------------------
save() {            # commit everything, after showing it and asking (never pushes)
  local root f; root=$(git rev-parse --show-toplevel) || return 1
  local msg="$*"
  [[ -n $(git -C $root status --porcelain) ]] || { print "Nothing to save"; return 0 }
  local -a risky
  for f in ${(0)"$(git -C $root ls-files -z --others --exclude-standard)"}; do
    case ${f:t:l} in
      *.example|*.sample) ;;
      .env|.env.*|*.pem|*.key|*.p12|*.keystore|*.jks|id_rsa*|id_ed25519*|*recovery*code*|credentials*|*secret*) risky+=$f ;;
    esac
  done
  if (( $#risky )); then
    print -P "%F{red}Stopped: these look like secrets. Add them to .gitignore first:%f"; print -rl -- "  "$^risky; return 1
  fi
  git -C $root status --short
  if [[ -z $msg ]]; then
    read -q "?Send these changes to Claude to suggest a message? [y/N] " || { print; print "Or write your own: save what I changed"; return 1 }; print
    msg=$({ git -C $root status --short; git -C $root diff HEAD } | head -c 30000 | _ut_claude "Write a git commit message for the changes on stdin: one line, at most 65 characters, imperative mood, no quotes, no trailing full stop. Reply with only that line.") || return 1
    msg=${msg%%$'\n'*}; [[ -n $msg ]] || { print "No suggestion came back"; return 1 }
    print -P "%B${msg//\%/%%}%b"
  fi
  read -q "?Save all of this on $(git branch --show-current)? [y/N] " || { print; return 1 }
  print; git -C $root add -A && git -C $root commit -m "$msg"
}
undo() {            # take back the last commit, keeping the changes
  git rev-parse -q --verify HEAD~1 >/dev/null 2>&1 || { print "No earlier commit to go back to"; return 1 }
  [[ -z $(git branch -r --contains HEAD) ]] || { print "That commit is already pushed, so I left it alone"; return 1 }
  git --no-pager log --oneline -1
  read -q "?Undo this commit and keep the changes? [y/N] " || { print; return 1 }
  print; git reset --soft HEAD~1 && git status --short
}

# --- All projects, push/pull, repo page -------------------------------------
repos() {           # state of every git project in ~/Development
  local d l br up n ab
  for d in ~/Development/*(N/); do
    [[ -e $d/.git ]] || continue
    br= up= n=0 ab=
    for l in ${(f)"$(GIT_OPTIONAL_LOCKS=0 git -C $d status --porcelain=v2 --branch 2>/dev/null)"}; do
      case $l in
        '# branch.head '*) br=${l#\# branch.head } ;;
        '# branch.ab '*) ab=${l#\# branch.ab }; [[ $ab == '+0 -0' ]] && ab= || { ab=${ab/+0 /}; ab=${ab/ -0/}; ab=${${ab/+/to push: }/-/to pull: } } ;;
        '#'*) ;;
        *) (( ++n )) ;;
      esac
    done
    print -Pn "%F{$_ut_path}${(r:30:)${d:t}}%f "; print -rn -- "${(r:28:)br} "
    (( n )) && print -Pn "%F{$_ut_user}$n unsaved%f  " || print -Pn "%F{8}clean%f  "
    print -r -- "$ab"
  done
}
push() {            # push this branch, after showing what will go
  local b r out; b=$(git branch --show-current) || return 1
  [[ -n $b ]] || { print "You're not on a branch"; return 1 }
  if git rev-parse -q --verify '@{upstream}' >/dev/null 2>&1; then
    out=$(git --no-pager log --oneline '@{upstream}..HEAD'); [[ -n $out ]] || { print "Nothing to push"; return 0 }
  else
    git remote get-url origin >/dev/null 2>&1 || { print "This project has no origin remote"; return 1 }
    out="New branch on origin:"$'\n'$(git --no-pager log --oneline -5); r=1
  fi
  print -r -- "$out"
  read -q "?Push $b? [y/N] " || { print; return 1 }; print
  if [[ -n $r ]]; then git push -u origin "$b"; else git push; fi
}
pull() { git pull --ff-only "$@" }   # never creates surprise merges
web() {             # open this repo's page in the browser
  local u; u=$(git remote get-url origin 2>/dev/null) || { print "This project has no origin remote"; return 1 }
  [[ $u == (ssh://|)git@* ]] && { u=${u#ssh://}; u=${u#git@}; u=https://${u/:/\/} }
  open "${u%.git}"
}
ignore() {          # add a file or pattern to .gitignore
  (( $# )) || { print "usage: ignore dump.rdb"; return 1 }
  local root p; root=$(git rev-parse --show-toplevel) || return 1
  for p in "$@"; do
    if git check-ignore -q --no-index -- "$p"; then print -r -- "$p is already ignored"
    else
      [[ -s $root/.gitignore && -n $(tail -c1 $root/.gitignore) ]] && print >> $root/.gitignore
      print -r -- "$p" >> $root/.gitignore; print -r -- "Added $p to .gitignore"
    fi
    [[ -n $(git ls-files -- "$p") ]] && print "Git already tracks it, so also run: git rm --cached $p"
  done
  return 0
}
envcheck() {        # settings in .env.example that .env is missing (names only)
  local ex f=.env; for ex in .env.example .env.sample .env.template; do [[ -f $ex ]] && break; done
  [[ -f $ex ]] || { print "No .env.example here"; return 1 }
  [[ -f $f ]] || { [[ -f .env.local ]] && f=.env.local || { print "No .env yet. Start with: cp $ex .env"; return 1 } }
  local -a a b miss; local re='s/^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=.*/\2/p'
  a=(${(f)"$(sed -nE $re $ex)"}); b=(${(f)"$(sed -nE $re $f)"}); miss=(${a:|b})
  if (( $#miss )); then print "Missing from $f:"; print -rl -- "  "$^miss; return 1; else print "$f has everything in $ex"; fi
}

# --- Docker -----------------------------------------------------------------
_ut_docker() { docker info >/dev/null 2>&1 || { print "Docker isn't running. Start it first."; return 1 } }
_ut_pick() { docker ps --format '{{.Names}}\t{{.Image}}\t{{.Status}}' | fzf --query="$1" --select-1 --prompt='container> ' | cut -f1 }
dps()   { _ut_docker && docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' }
dlogs() { local c; _ut_docker && c=$(_ut_pick "$1") && [[ -n $c ]] && docker logs -f --tail 100 "$c" }
dsh()   { local c; _ut_docker && c=$(_ut_pick "$1") && [[ -n $c ]] && docker exec -it "$c" sh -c 'command -v bash >/dev/null && exec bash || exec sh' }

# --- Reminders and disk space -----------------------------------------------
_ut_remind() {      # remind 10m check the oven
  local t=$1 m; local -i s
  [[ $t == <1->[smh] && $# -ge 2 ]] || { print "usage: remind 10m check the oven   (s, m or h)"; return 1 }
  shift; m="$*"
  case $t in *s) s=${t%s} ;; *m) s=$(( ${t%m} * 60 )) ;; *h) s=$(( ${t%h} * 3600 )) ;; esac
  ( sleep $s; osascript -e 'on run a' -e 'display notification (item 1 of a) with title "Reminder" sound name "Glass"' -e 'end run' -- "$m" ) >/dev/null 2>&1 </dev/null &!
  print "OK, in $t: $m"
}
alias remind='noglob _ut_remind'
nodeclean() {       # free disk space: pick node_modules folders to delete
  local -a picks; local p
  print "Measuring..."
  picks=(${(f)"$(find ~/Development -maxdepth 4 -name node_modules -type d -prune -exec du -sh {} + | sort -rh | fzf --exact --multi --delimiter='\t' --prompt='delete (Tab selects)> ' | cut -f2)"})
  picks=(${(M)picks:#*/node_modules}); (( $#picks )) || return 0
  print -rl -- $picks
  read -q "?Delete these? You can reinstall them later. [y/N] " || { print; return 1 }; print
  for p in $picks; do command rm -rf -- "$p" && print -r -- "Deleted $p"; done
}

# --- Claude helpers (can only read what they're given, never run anything) --
_ut_claude() {      # _ut_claude PROMPT < extra text
  local err=$(mktemp) rc
  command claude -p "$1" --tools "" 2>$err; rc=$?
  (( rc )) && command cat $err >&2
  command rm -f $err; return $rc
}
_ut_explain() {     # what a command would do, without running it
  (( $# )) || { print "usage: explain tar -xzvf file.tgz   (put quotes around pipes)"; return 1 }
  _ut_claude "Explain this macOS zsh command in at most 5 short plain-text lines, one per part. End with a line starting 'Risk:' saying what it could change or delete. Command: $*" </dev/null
}
alias explain='noglob _ut_explain'
why() {             # run the last command again and have Claude explain the error
  local c=$_ut_prev out
  [[ -n $c && $c != why* ]] || { print "Run a command first, then type: why"; return 1 }
  print -r -- "Last command: $c"
  read -q "?Run it again and send its output to Claude? [y/N] " || { print; return 1 }; print
  out=$( (eval "$c") 2>&1 </dev/null | tail -80)
  print -r -- "$out" | _ut_claude "This command gave a problem on macOS zsh: $c
Its output is on stdin. In plain text, at most 6 short lines: what went wrong, then the exact fix."
}

# --- Side by side, history, summaries, APIs ----------------------------------
side() {            # run something next to this: a split in iTerm2, a window in Terminal
  local c="cd ${(q)PWD}"; (( $# )) && c+=" && $*"
  if [[ $TERM_PROGRAM == iTerm.app ]]; then
    osascript -e 'on run a' -e 'tell application "iTerm" to tell current session of current window' \
      -e 'set s to (split vertically with same profile)' -e 'tell s to write text (item 1 of a)' -e 'end tell' -e 'end run' -- "$c" >/dev/null
  else osascript -e 'on run a' -e 'tell application "Terminal" to do script (item 1 of a)' -e 'end run' -- "$c" >/dev/null; fi
}
commits() {         # browse commits with a preview; Enter shows the whole one
  local h; git rev-parse --git-dir >/dev/null || return 1
  h=$(git log --color=always --format='%C(yellow)%h%C(reset) %s %C(brightblack)%an, %ar' "$@" | fzf --ansi --no-sort --prompt='commit> ' \
    --preview 'git show --color=always --stat --patch {1} | delta --syntax-theme=ansi' --preview-window='down,60%') || return 0
  git show --color=always ${h%% *} | delta --syntax-theme=ansi --line-numbers
}
standup() {         # your commits since yesterday (since Friday, on a Monday)
  local since='yesterday 00:00' d out me; [[ $(date +%u) == 1 ]] && since='3 days ago 00:00'
  [[ -n $1 ]] && since="$1 days ago 00:00"
  local -i n=0
  for d in ~/Development/*(N/); do
    [[ -e $d/.git ]] || continue
    me=$(git -C $d config user.email) || continue
    out=$(git -C $d --no-pager log --all --no-merges --since="$since" --author="$me" --format='  %s  (%ar)' 2>/dev/null)
    [[ -n $out ]] && { print -P "%B%F{$_ut_user}${d:t}%f%b"; print -r -- "$out"; (( ++n )) }
  done
  (( n )) || print "No commits since $since"
}
_ut_get() {         # get localhost:3000/api/users [jq filter]
  [[ -n $1 ]] || { print "usage: get localhost:3000/api/users [.name]"; return 1 }
  local u=$1 f=$(mktemp) info
  [[ $u == *://* ]] || { [[ $u == (localhost|127.*|192.168.*|10.*)* ]] && u=http://$u || u=https://$u }
  info=$(curl -sSL --max-time 30 -o $f -w '%{http_code}  %{time_total}s  %{content_type}' -- "$u") || { command rm -f $f; return 1 }
  [[ $info == [23]* ]] && print -P "%F{green}${info//\%/%%}%f" || print -P "%F{red}${info//\%/%%}%f"
  jq -C "${2:-.}" $f 2>/dev/null || head -c 4000 $f; print; command rm -f $f
}
alias get='noglob _ut_get'
awake() {           # keep the Mac awake: awake, or awake 2h
  [[ -z $1 || $1 == <1->[smh] ]] || { print "usage: awake 2h"; return 1 }
  local -i s=0; case $1 in *s) s=${1%s} ;; *m) s=$(( ${1%m} * 60 )) ;; *h) s=$(( ${1%h} * 3600 )) ;; esac
  print "Staying awake${1:+ for $1}. Press Ctrl+C to stop."
  if (( s )); then caffeinate -di -t $s; else caffeinate -di; fi
}

# --- Plain English to a command: type it, then press Ctrl+G -----------------
_ut_to_cmd() {      # prints one command; nothing is ever run here
  local r
  r=$(_ut_claude "Turn this request into one zsh command for macOS (BSD tools; also available: rg, fzf, jq, bat, eza, ffmpeg if installed, git, brew). Current folder: ${PWD:t}. Prefer safe options, and moving to Trash with /usr/bin/trash over rm. Reply with only the command on a single line: no explanation, no backticks. If it can't be done, reply with # and a short reason. Request: $1" </dev/null) || return 1
  r=${r//\`\`\`(zsh|bash|sh|)/}; r=${r##[[:space:]]#}; r=${r%%[[:space:]]#}
  print -rn -- "${r//$'\n'/; }"
}
_ut_english() {
  [[ -n ${BUFFER// /} ]] || { zle -M "Type what you want in plain English, then press Ctrl+G"; return 0 }
  local r; zle -R "Asking Claude..."
  if r=$(setopt extendedglob; _ut_to_cmd "$BUFFER" 2>/dev/null) && [[ -n $r ]]; then
    zle split-undo; BUFFER=$r; CURSOR=$#BUFFER; zle -M "Check it, then press Enter to run. Ctrl+_ brings your words back."
  else zle -M "Claude couldn't answer. Are you online and signed in?"; fi
}
if [[ -o interactive ]]; then zle -N _ut_english; bindkey '^G' _ut_english; fi
_ut_please() {      # please find the biggest files  -> puts the command on your prompt
  (( $# )) || { print "usage: please find files changed today"; return 1 }
  local r; r=$(setopt extendedglob; _ut_to_cmd "$*") && [[ -n $r ]] && print -rz -- "$r"
}
alias please='noglob _ut_please'

# --- Rewind: automatic snapshots of your projects, even without commits ------
# Kept for 7 days in ~/.local/share/rewind. Your own git history is never touched.
# To turn it off: put  _ut_rewind=off  in ~/.config/ubuntu-terminal.local.zsh
_ut_snap_env() {    # sets root and gd in the caller
  root=$(git rev-parse --show-toplevel 2>/dev/null) || return 1
  gd=~/.local/share/rewind/${root//\//%}.git
}
_ut_snap() (
  local root gd tree last c old r; _ut_snap_env || return 1
  if [[ ! -d $gd ]]; then
    mkdir -p -m 700 ~/.local/share/rewind; git init -q --bare "$gd"
    print -rl -- node_modules '.env*' '*.pem' '*.key' '*.p12' '*.keystore' '*recovery*code*' 'credentials*' '*.rdb' '*.dump' '*.sqlite*' '*.zip' '*.dmg' '*.mp4' '*.mov' dist build .next > "$gd/info/exclude"
  fi
  local name=$(git -C "$root" branch --show-current 2>/dev/null)
  export GIT_DIR=$gd GIT_WORK_TREE=$root; cd -q "$root" || return 1
  git add -A 2>/dev/null; tree=$(git write-tree) || return 1
  last=$(git for-each-ref --sort=-refname --count=1 --format='%(refname)' refs/snaps)
  [[ -n $last && $(git rev-parse "$last^{tree}") == $tree ]] && return 0
  c=$(GIT_AUTHOR_NAME=rewind GIT_AUTHOR_EMAIL=rewind@localhost GIT_COMMITTER_NAME=rewind GIT_COMMITTER_EMAIL=rewind@localhost git commit-tree $tree -m "${name:-no branch}") || return 1
  git update-ref refs/snaps/$EPOCHSECONDS $c
  old=0; for r in $(git for-each-ref --format='%(refname)' refs/snaps); do
    (( ${r:t} < EPOCHSECONDS - 604800 )) && git update-ref -d $r && old=1; done
  (( old )) && git gc -q --prune=now 2>/dev/null
  return 0
)
snap() { git rev-parse --git-dir >/dev/null && _ut_snap && print "Snapshot saved. To go back: rewind" }
typeset -gA _ut_snap_at
_ut_snap_auto() {   # at most every 5 minutes, in the background, only in ~/Development
  [[ $_ut_rewind != off && $PWD == ~/Development/* ]] || return 0
  local p=${${PWD#~/Development/}%%/*}
  (( EPOCHSECONDS - ${_ut_snap_at[$p]:-0} >= 300 )) || return 0
  _ut_snap_at[$p]=$EPOCHSECONDS; _ut_snap >/dev/null 2>&1 </dev/null &!
}
add-zsh-hook precmd _ut_snap_auto
rewind() {          # rewind, or rewind src/file.js
  local root gd now pick ref file=. list r; _ut_snap_env || { print "Not in a git project"; return 1 }
  if [[ -n $1 ]]; then file=${${1:a}#$root/}; fi
  _ut_snap || return 1
  local -a g; g=(git --git-dir=$gd --work-tree=$root)
  now=$($g for-each-ref --sort=-refname --count=1 --format='%(refname)' refs/snaps)
  list=$(for r in ${(f)"$($g for-each-ref --sort=-refname --format='%(refname)' refs/snaps)"}; do
    [[ $r == $now ]] && continue
    [[ -n $1 ]] && ! $g cat-file -e "$r:$file" 2>/dev/null && continue
    $g diff --quiet --diff-filter=d $now $r -- $file && continue      # nothing would change
    print -r -- "${r}"$'\t'"$(strftime '%a %d %b %H:%M:%S' ${r:t})  $($g log -1 --format='%ar on %s' $r)  $($g diff --shortstat --diff-filter=d $now $r -- $file)"
  done)
  [[ -n $list ]] || { print "No earlier version yet. Snapshots are saved every 5 minutes while you work."; return 0 }
  pick=$(print -r -- "$list" | fzf --delimiter='\t' --with-nth=2 --no-sort --prompt='go back to> ' --header='green = comes back, red = goes away' --preview-window='down,65%' \
    --preview "git --git-dir=${(qq)gd} diff --color=always --diff-filter=d ${now} {1} -- ${(qq)file} | delta --syntax-theme=ansi") || return 0
  ref=${pick%%$'\t'*}
  read -q "?Put ${file/#%./all files} back to $(strftime '%H:%M:%S on %a' ${ref:t})? You can rewind this too. [y/N] " || { print; return 1 }; print
  (cd -q $root && $g checkout -q $ref -- $file) && print "Done. Files created since then were kept."
}

# --- Open your dev site on your phone ---------------------------------------
qr() { (( $# )) || { print "usage: qr https://example.com"; return 1 }; print -rn -- "$*" | qrencode -t ANSIUTF8 -m 2 }
phone() {           # phone, or phone 3000
  local p=$1 ip l; ip=$(localip)
  [[ $ip == <->.* ]] || { print "Connect to Wi-Fi first"; return 1 }
  if [[ -z $p ]]; then for p in 3000 5173 4321 8080 4200 8000 3001 ''; do [[ -n $p ]] && lsof -nP -tiTCP:$p -sTCP:LISTEN >/dev/null && break; done; fi
  [[ -n $p ]] || { print "No dev site is running. Start one, or give the port: phone 3000"; return 1 }
  l=$(lsof -nP -iTCP:$p -sTCP:LISTEN 2>/dev/null) || { print "Nothing is running on port $p"; return 1 }
  if [[ $l != *'*:'$p* && $l != *$ip:$p* ]]; then
    print "Port $p only answers this Mac. Restart it so your phone can reach it, usually: dev --host"; return 1
  fi
  qr "http://$ip:$p"; print "http://$ip:$p   (phone must be on the same Wi-Fi)"
}

# --- Help and small conveniences --------------------------------------------
_ut_ask() {         # ask Claude a terminal question
  (( $# )) || { print "usage: ask how do I find large files"; return 1 }
  local err=$(mktemp) rc
  command claude -p "Answer for zsh on macOS. Give the command first, then at most two short plain-text sentences. Question: $*" --tools "" </dev/null 2>$err
  rc=$?
  (( rc )) && command cat $err >&2     # only show warnings if it failed
  command rm -f $err
  return $rc
}
alias ask='noglob _ut_ask'
big() { du -hd1 "${1:-.}" 2>/dev/null | sort -rh | head -15 }
cpath() { local p=${1:-.}; print -rn -- ${p:A} | pbcopy && print -r -- "Copied ${p:A}" }
copy() { if [[ -n $1 ]]; then pbcopy < "$1" && print "Copied contents of $1"; else pbcopy; fi }
for _ut_h in $_ut_brew/Library $_ut_brew/Homebrew/Library; do
  [[ -r $_ut_h/Homebrew/command-not-found/handler.sh ]] && source $_ut_h/Homebrew/command-not-found/handler.sh
done     # "command not found: install it with..."
unset _ut_h

# --- Tab completion as a searchable list ------------------------------------
if [[ -o interactive && -t 0 && -r $_ut_brew/share/fzf-tab/fzf-tab.zsh ]]; then
  zstyle ':completion:*' menu no
  zstyle ':completion:*:descriptions' format '[%d]'
  zstyle ':fzf-tab:*' fzf-flags --color=16,bg+:0,gutter:-1 --border=rounded
  zstyle ':fzf-tab:complete:(cd|z):*' fzf-preview 'ls -A $realpath'
  source $_ut_brew/share/fzf-tab/fzf-tab.zsh
fi

# --- Suggestions and highlighting (keep last) -------------------------------
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
[[ -r $_ut_brew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source $_ut_brew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r $_ut_brew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source $_ut_brew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[path]='none'
for _ut_k in command builtin alias function precommand hashed-command suffix-alias global-alias arg0; do
  ZSH_HIGHLIGHT_STYLES[$_ut_k]='fg=white,bold'
done; unset _ut_k
ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=yellow'
