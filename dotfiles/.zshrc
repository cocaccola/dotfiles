# for pbcopy you will need something that replicates its functionality on non macOS systems
# see the following for ideas:
# https://www.techtronic.us/pbcopy-pbpaste-for-wsl/
# https://lloydrochester.com/post/unix/wsl-pbcopy-pbpaste/
# https://garywoodfine.com/use-pbcopy-on-ubuntu/

# Catppuccin Colors
# https://github.com/catppuccin/catppuccin#-palette

# gum theme
export GUM_FILTER_INDICATOR_FOREGROUND="#f5bde6"
export GUM_FILTER_CURSOR_TEXT_FOREGROUND="#f5bde6"
export GUM_FILTER_MATCH_FOREGROUND="#e78284"
export GUM_CHOOSE_CURSOR_FOREGROUND="#f5bde6"

# General Behaviors
setopt autocd
setopt globdots

# History
HISTFILE=~/.zsh_history
# HISTFILESIZE is a bash-only variable and has no effect in zsh; HISTSIZE and
# SAVEHIST are the zsh equivalents. (kept commented for reference)
# HISTFILESIZE=1000000000
HISTSIZE=1000000000
SAVEHIST=1000000000
setopt extendedhistory
setopt incappendhistorytime
setopt histfindnodups
setopt histignorealldups
# histignorealldups already removes older duplicates, making these redundant:
# setopt histexpiredupsfirst
# setopt histignoredups
setopt histreduceblanks
# do not enable these
# see: https://zsh.sourceforge.io/Doc/Release/Options.html#History
# setopt sharehistory
# setopt incappendhistory
setopt histignorespace
setopt histverify
setopt histsavenodups

# fc docs
# https://zsh.sourceforge.io/Doc/Release/Shell-Builtin-Commands.html
# this command will show the last 10,000 entries
alias history='fc -li -10000 -1'
alias h='history'

# neovim as man pager
export MANPAGER='nvim +Man!'


# Path addons
# keep PATH entries unique so repeated prepends (e.g. volta below) don't stack up
typeset -U path PATH
if [[ -d $HOME/go/bin ]]; then
    export PATH=$PATH:$HOME/go/bin
fi

if [[ -d $HOME/bin ]]; then
    export PATH=$PATH:$HOME/bin
fi

if [[ -d /usr/local/go/bin ]]; then
    export PATH=$PATH:/usr/local/go/bin
fi

if [[ -d /opt/nvim-linux-x86_64/bin ]]; then
    export PATH=$PATH:/opt/nvim-linux-x86_64/bin
fi

# keep for example purposes
# # GKE
#
# # The next line updates PATH for the Google Cloud SDK.
# if [[ -f $HOME/google-cloud-sdk/path.zsh.inc ]]; then
#     source $HOME/google-cloud-sdk/path.zsh.inc
# fi
#
# # The next line enables shell command completion for gcloud.
# if [[ -f $HOME/google-cloud-sdk/completion.zsh.inc ]]; then
#     source $HOME/google-cloud-sdk/completion.zsh.inc
# fi
#
# # https://cloud.google.com/blog/products/containers-kubernetes/kubectl-auth-changes-in-gke
# export USE_GKE_GCLOUD_AUTH_PLUGIN=True

bindkey -v
export KEYTIMEOUT=20
# bindings:
# https://zsh.sourceforge.io/Doc/Release/Zsh-Line-Editor.html
bindkey jk vi-cmd-mode
bindkey "^H" backward-delete-char
bindkey "^?" backward-delete-char
bindkey "^P" up-history
bindkey "^N" down-history

# See: https://superuser.com/questions/1421423/how-to-bind-option-delete-to-backward-delete-word-in-zsh-vi-mode-in-tmux-and-ala
WORDCHARS=${WORDCHARS/\/}
bindkey '^[^?' backward-kill-word

# Enable Ctrl-x-e to edit command line
export EDITOR=nvim
zstyle :zle:edit-command-line editor nvim -c 'set filetype=zsh'
autoload -U edit-command-line
zle -N edit-command-line
bindkey '^xe' edit-command-line
bindkey '^x^e' edit-command-line

# Directory Stacks
# https://zsh.sourceforge.io/Intro/intro_6.html
# https://thevaluable.dev/zsh-install-configure-mouseless/
export DIRSTACKSIZE=10
setopt autopushd pushdminus pushdsilent pushdtohome pushdignoredups
alias d='dirs -v'
for index ({1..9}) alias "$index"="cd -${index}"; unset index

# cache `uname` once and reuse it for the OS checks below (saves a few forks)
os=$(uname)

# homebrew on macOS arm64
if [[ $os == "Darwin" ]] && [[ $(uname -m) == "arm64" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi
# homebrew on Linux x86_64
#elif [[ $(uname) == "Linux" ]] && [[ $(uname -m) == "x86_64" ]]; then
#    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
#fi

export HOMEBREW_NO_ANALYTICS=1

# Glamor theme
# https://github.com/charmbracelet/glamour#styles
export GLAMOUR_STYLE=~/.config/glamour/catppuccin/mocha.json

# Completions
# https://thevaluable.dev/zsh-completion-guide-examples/
# Homebrew completions (must be before compinit)
# https://docs.brew.sh/Shell-Completion#configuring-completions-in-zsh
# from the docs:
# You may also need to forcibly rebuild zcompdump:
# rm -f ~/.zcompdump; compinit
# Additionally, if you receive “zsh compinit: insecure directories” warnings
# when attempting to load these completions, you may need to run this:
# chmod -R go-w "$(brew --prefix)/share"

if type brew &>/dev/null; then
  # brew shellenv (run above) already exports HOMEBREW_PREFIX; fall back to the
  # (slower) subshell only if it isn't set
  export FPATH="${HOMEBREW_PREFIX:-$(brew --prefix)}/share/zsh/site-functions:${FPATH}"
fi


zmodload zsh/complist
autoload -Uz compinit

# Rebuild the completion dump at most once a day, otherwise load the cached one.
# The glob qualifier (N.mh-24) matches ~/.zcompdump only when it exists AND was
# modified less than 24h ago. This is pure zsh, so it works on both macOS and
# Linux with no stat/date forks, and it still rebuilds when the dump is missing
# or stale.
zcompdump_fresh=(~/.zcompdump(N.mh-24))
if (( $#zcompdump_fresh )); then
    compinit -C
else
    compinit
fi
unset zcompdump_fresh

# Previous approach (macOS/BSD `stat` only — forced a full rebuild every startup
# on Linux, kept for reference):
# if [[ "$(date +%j)" != "$(stat -f %Sm -t %j ~/.zcompdump 2>&-)" ]]; then
#     compinit
# else
#     compinit -C
# fi

# promptinit disabled — starship (initialized at the bottom of this file) owns
# the prompt, so the zsh prompt system isn't needed:
# autoload -Uz promptinit && promptinit

# enable auto rehash
# this may have a performance penalty
# disable if slow
zstyle ':completion:*' rehash true

# I have no idea what verbose yes actually does
#zstyle ':completion:*' verbose yes
zstyle ':completion:*' file-sort modification reverse
zstyle ':completion:*' use-cache on

# just use the default
#zstyle ':completion:*' cache-path "~/.zcompcache"
zstyle ':completion:*' file-list all

# add completion for special dirs '.' and '..'
zstyle ':completion:*' special-dirs true

# this may be needed in the future (seems to do the correct thing in the default config)
# this makes it so where if there's a single autocompletion candidate hitting tab once will just
# fill in the completion (like it does in bash)
# zstyle '*' single-ignored complete

# this doesn't work on macOS with BSD ls :(
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}

# https://zsh.sourceforge.io/Doc/Release/Completion-System.html#Standard-Styles
# other values to try in place of 'search' are 'interactive' and 'search-backward'
# vi keybindings for menuselect do not play nicely with search/search-backward/interactive

# I really don't like this feature
#zstyle ':completion:*' menu select interactive


zstyle ':completion:*' expand yes

# this is a cool idea and looks nice, however the non-grouped way of doing this works better for me
#zstyle ':completion:*:*:*:*:descriptions' format '%F{49}-- %d --%f'
#zstyle ':completion:*:*:*:*:corrections' format '%F{yellow}!- %d (errors: %e) -!%f'
#zstyle ':completion:*:messages' format ' %F{purple} -- %d --%f'
#zstyle ':completion:*:warnings' format ' %F{red}-- no matches found --%f'

#zstyle ':completion:*' group-name ''
# the ordering does not appear to working 100% correctly...
# There isn't a tag for aliases sadly
# https://zsh.sourceforge.io/Doc/Release/Completion-System.html#Initialization
#zstyle ':completion:*:*:-command-:*:*' group-order alias builtins functions commands

# vi keybindings for menuselect do not play nicely with search/search-backward/interactive
# use the default gnu readline / emacs shortcuts for this
#bindkey -M menuselect 'h' vi-backward-char
#bindkey -M menuselect 'k' vi-up-line-or-history
#bindkey -M menuselect 'j' vi-down-line-or-history
#bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect '^xi' vi-insert
bindkey -M menuselect '^x^i' vi-insert
# '/' is really annoying for autocomplete as we type / in paths all the time
#bindkey -M menuselect '/' history-incremental-search-forward
#bindkey -M menuselect '?' history-incremental-search-backward
bindkey -M menuselect '?' history-incremental-search-forward

# disable the really annoying zsh autocomplete behavior
# make it behave more like bash
setopt noautomenu
setopt nomenucomplete

setopt autoparamslash
unsetopt completealiases

# Setup OS specific aliases
# left here as note for what the below eza aliases do
# if [[ $(uname) == "Linux" ]]; then
#     alias ls='ls -F --color=auto'
#     alias ll='ls -l'
#     alias la='ls -la'
#     alias l.='ls -ld .*'
#     alias l1='ls -1'
# elif [[ $(uname) == "Darwin" ]]; then
#     alias ls='ls -GF'
#     alias ll='ls -l'
#     alias la='ls -la'
#     alias l.='ls -ld .*'
#     alias l1='ls -1'
# #    alias grep='grep --colour=always'
# else
#     echo "You are not on macOS or Linux, please check .zshrc for ls color support" >&2
# fi

# Aliases

# if we are on macOS create aliases for compatibility with linux configs on wayland
if [[ $os == "Darwin" ]]; then
    alias wl-copy='pbcopy'
    alias wl-paste='pbpaste'
fi

case $os in
Darwin) alias copy='pbcopy' ;;
Linux)  alias copy='wl-copy -n' ;;
esac

# assumes installation of https://github.com/ryanoasis/nerd-fonts
alias ls='eza -F --icons=auto'
alias ll='ls --long --header --binary --smart-group --links --git'
alias la='ls --long --header --binary --all --smart-group --links --git'
alias laa='ls --long --header --binary --all --all --group --links --git'
alias l.='ls --long --header --binary --smart-group --list-dirs --links --git .*'
alias l1='ls --oneline'
alias tree='eza --icons --tree'

alias wh='which'
alias cat='bat'
alias brewup='brew update && brew outdated'
alias less='less -R'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

alias vi='nvim'
alias vim='nvim'
alias vh="fc -l -n -50 -1 | nvim -c 'set filetype=zsh' -"

alias glow='glow -s $GLAMOUR_STYLE'
alias todo='test -f .todo.md && glow .todo.md || echo "no todo file found"'

alias ddev='cd ~/Development'
alias ghpr='gh pr create --draft --title'

# trying out a few draft aliases
alias nrdy='gh pr ready --undo'
alias draft='gh pr ready --undo'

alias g='git'
alias grv='git remote -v'
alias gw='git worktree'
alias gwrf='git worktree remove -f'
alias gwp='git worktree prune'
alias gwl='git worktree list'
alias gf='git fetch'
alias gs='git status'
alias ga='git add'
alias gaa='git add -A'
alias gr='git restore'
alias gb='git branch'
alias gco='git checkout'
alias gtcln='git clone' # use gcln (below) instead
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit -am'
alias gp='git push'
alias gd='DELTA_FEATURES=+side-by-side git diff'
alias gdi='git diff'
alias gdc='DELTA_FEATURES=+side-by-side git diff --cached'
alias gdci='git diff --cached'
alias gpl='git pull'
alias gplu='gfo && git pull'
alias gsha='git rev-parse --verify HEAD'
alias gl="git log --pretty='format:%C(yellow)%h | %ad%Cred%d | %Creset%s%Cblue [%cn]' --decorate --date=iso --graph"
alias glr="git log --pretty='format:%C(yellow)%h | %ad%Cred%d | %Creset%s%Cblue [%cn]' --decorate --date=relative --reverse"
alias gst='git stash'
alias gstm='git stash -m'
alias gstl='git stash list'
alias gstp='git stash pop'
alias gmc='nvim $(git diff --name-only --diff-filter=U --relative)'
alias gubp='gub && gp'
alias branch='git branch --show-current'
alias repo='basename -s .git "$(git remote get-url origin 2>/dev/null)"'

alias ghwr='gh workflow run'
alias ghwrc='gh workflow run -r $(git branch --show-current)'

alias k='kubectl'
alias kg='kubectl get'
alias ka='kubectl apply -f'
alias kdel='kubectl delete'
alias kdelf='kubectl delete -f'
alias kd='kubectl describe'
alias kc='kubectx'
alias kn='kubens'
alias k9='k9s'

alias tf='terraform'
alias tg='terragrunt'

alias p='pulumi'
alias pup='pulumi up'
alias pw='pulumi whoami -v'

alias rg='rg --smart-case'
alias rgh='rg -uuu'

alias dltai='delta'
alias dlta='DELTA_FEATURES=+side-by-side delta'

alias zlj='zellij'
alias zjs='zellij -s'
alias zjls='zellij list-sessions'
alias zjk='zellij kill-session'
alias zjka='zellij kill-all-sessions'
alias zja='zellij attach'
alias zjr='zellij run'
alias zje='zellij edit'
alias zjda='zellij delete-all-sessions'

alias uvr='uv run'

# wsl2
alias exp='explorer.exe'

# tmux
alias tls='tmux list-sessions'
alias ta='tmux attach -t'


# Others

# volta
export VOLTA_HOME="$HOME/.volta"
export PATH="$VOLTA_HOME/bin:$PATH"

# dotnet
export DOTNET_ROOT="/usr/local/share/dotnet"

# homebrew ssh agent on macOS
test -S ~/.ssh/agent && export SSH_AUTH_SOCK=$HOME/.ssh/agent

# keychain
if command -v keychain >&-; then
    eval $(keychain --quick --quiet --eval --noask --nogui)
fi

# GPG agent
# https://www.gnupg.org/documentation/manuals/gnupg/Invoking-GPG_002dAGENT.html
# $TTY is set by zsh, so this avoids forking tty(1)
export GPG_TTY=$TTY


# https://github.com/junegunn/fzf/releases/tag/0.48.0
# Set up fzf key bindings and fuzzy completion
eval "$(fzf --zsh)"

# https://github.com/junegunn/fzf#key-bindings-for-command-line
# CTRL-T - Paste the selected files and directories onto the command-line
# CTRL-R - Paste the selected command from history onto the command-line
# ALT-C - cd into the selected directory

# see https://betterprogramming.pub/boost-your-command-line-productivity-with-fuzzy-finder-985aa162ba5d
# Toggle preview window visibility with '?'
#--bind '?:toggle-preview'
# Select all entries with 'CTRL-A'
#--bind 'ctrl-a:select-all'
# Copy the selected entries to the clipboard with 'CTRL-Y'
#--bind 'ctrl-y:execute-silent(echo {+} | pbcopy)'
# Open the selected entries in vim with 'CTRL-E'
#--bind 'ctrl-e:execute(echo {+} | xargs -o vim)'
#Open the selected entries in neovim with 'CTRL-V'
#--bind 'ctrl-v:execute(nvim {+})'

# bat themeing
# see https://github.com/catppuccin/bat#adding-the-themes

export BAT_THEME="Catppuccin Mocha"

# fzf's execute bindings run a *non-interactive* shell, so aliases/functions
# from this file aren't available — pick a real clipboard binary by OS
if [[ $os == "Darwin" ]]; then
    clipboard_cmd="pbcopy"
else
    clipboard_cmd="wl-copy"
fi

export FZF_DEFAULT_OPTS="
-m
--height 80%
--layout=reverse
--preview-window=right,70%:hidden
--preview '([[ -f {} ]] && (bat --style=numbers --color=always {} || cat {})) || ([[ -d {} ]] && (eza --icons --tree --color=always {} | less)) || echo {} 2> /dev/null | head -200'
--prompt=''
--pointer='▶'
--marker='⚑'
--bind '?:toggle-preview'
--bind 'ctrl-a:select-all'
--bind 'ctrl-y:execute-silent(echo {+} | $clipboard_cmd)'
--bind 'ctrl-e:execute(echo {+} | xargs -o nvim)'
--bind 'ctrl-v:execute(nvim {+})'
--bind 'ctrl-alt-k:preview-page-up'
--bind 'ctrl-alt-j:preview-page-down'
--color=bg+:#313244,bg:-1,gutter:-1,spinner:#f5e0dc,hl:#f38ba8
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8
--color=selected-bg:#45475a
--multi
"

# default is **
export FZF_COMPLETION_TRIGGER="'"

# https://github.com/junegunn/fzf#settings
# Use fd (https://github.com/sharkdp/fd) instead of the default find
# command for listing path candidates.
# - The first argument to the function ($1) is the base path to start traversal
# - See the source code (completion.{bash,zsh}) for the details.
function _fzf_compgen_path() {
    fd --hidden --follow --exclude ".git" . "$1"
}

# Use fd to generate the list for directory completion
function _fzf_compgen_dir() {
    fd --type d --hidden --follow --exclude ".git" . "$1"
}

function _fzf_comprun() {
    local command=$1
    shift

    case "$command" in
        cd)           fzf "$@" --preview 'eza --icons --tree --color=always {} | head -200' ;;
        v|vi|vim|nvim|open)    fzf "$@" --preview 'bat --style=numbers --color=always --line-range :500 {}' ;;
        export|unset) fzf --preview "eval 'echo \$'{}"         "$@" ;;
        ssh)          fzf --preview 'dig {}'                   "$@" ;;
        *)            fzf --preview 'bat -n --color=always {}' "$@" ;;
    esac
}

function tns () {
    # tns - tmux new session

    if [[ -z "$1" ]]; then
        echo "you need a session name" >&2
        return 1
    fi

    tmux new-session -d -s "$1" "$HOME/bin/layouts.sh tns"
    tmux switch-client -t "$1"
}

function tks () {
    # tks - tmux kill session
    local selected_session
    selected_session=$(\
        tmux list-sessions -F '#{session_attached} #S' \
            | awk '{ if($1 == 0) print $2 }' \
            | gum filter --limit=1 --indicator=">")

    if [ -z "$selected_session" ]; then
        echo "nothing selected" >&2
        return 1
    fi

    tmux kill-session -t "$selected_session"
}


# Helper Functions
function _primary_branch () {
    # _primary_branch fetches the primary branch name
    local primary_branch_ret_val=$1

    #determine main branch
    if git rev-parse --abbrev-ref main &> /dev/null; then
        eval $primary_branch_ret_val="main"
    else
        eval $primary_branch_ret_val="master"
    fi
}

function _change_to_bare () {
    if [ ! -d .bare ]; then
        local bare_dir
        bare_dir=$(git worktree list 2>/dev/null | awk '/\(bare\)/ { sub(/\.bare/, "", $1); print $1}')
        # guard: an empty result would make `cd` jump to $HOME
        if [ -z "$bare_dir" ]; then
            echo "not inside a bare-repo worktree" >&2
            return 1
        fi
        cd "$bare_dir"
    fi
}

# Functions
function zj () {
    # run zellij's welcome layout from $HOME without changing the caller's cwd
    ( cd && zellij -l welcome )
}

function v () {
    # no args: edit the current directory
    if (( $# == 0 )); then
        nvim .
        return
    fi

    # a directory: open nvim rooted in it (subshell restores cwd on exit)
    if [ -d "$1" ]; then
        ( cd "$1" && nvim . )
        return
    fi

    # a file: open it with nvim rooted in its directory
    ( cd "$(dirname "$1")" && nvim "$(basename "$1")" )
}

function dev () {
    # change between repos in ~/Development

    local selected
    selected=$(\
        fd -t d -d 1 -H -x echo {/} \; . ~/Development \
        | gum filter --limit=1 --indicator=">")

    if [ -z "$selected" ]; then
        echo "nothing selected" >&2
        return 1
    fi

    cd ~/Development/"$selected"
    gws
}

# NOTE: don't use this unless you need nvm for some reason
# function nvm () {
#     # this function is a wrapper for nvm that lazy loads nvm
#
#     [[ -d "$HOME/.nvm" ]] || mkdir $HOME/.nvm
#     export NVM_DIR="$HOME/.nvm"
#
#     # This loads nvm
#     [[ -s "$(brew --prefix nvm)/nvm.sh" ]] && source $(brew --prefix nvm)/nvm.sh
#
#     # This loads nvm bash_completion
#     [[ -s "$(brew --prefix nvm)/etc/bash_completion.d/nvm" ]] && source $(brew --prefix nvm)/etc/bash_completion.d/nvm
#
#     nvm "$@"
# }

function pyenv () {
    # this function is a wrapper for pyenv that lazy loads pyenv
    export PYENV_ROOT="$HOME/.pyenv"
    export PATH="$PYENV_ROOT/bin:$PATH"

    # guard against infinite recursion if pyenv isn't actually installed
    # ($+commands bypasses this function; also check the pyenv-installer path)
    if [[ ! -x $PYENV_ROOT/bin/pyenv ]] && (( ! ${+commands[pyenv]} )); then
        echo "pyenv is not installed" >&2
        return 1
    fi

    eval "$(command pyenv init - zsh)"

    pyenv "$@"
}

function _gwclean () {
    # _gwclean - delete worktrees and branches
    # remove worktrees over a month and a half old
    # remove branches with no commits in over 6 months

    local dry_run=""
    if [[ -n "$1" ]]; then
        dry_run="true"
    fi

    # cross-platform command to print a file's mtime as a unix timestamp
    local stat_cmd="stat -c %Y"
    [[ $os == "Darwin" ]] && stat_cmd="stat -f %m"

    git worktree list --porcelain | awk -v dry_run="$dry_run" -v stat_cmd="$stat_cmd" '
    function is_excluded(worktree_path) {
        n = split(worktree_path, parts, "/")
        if (parts[n] ~ /^(\.bare|main|master)$/) {
            return 1
        }
        return 0
    }

    BEGIN {
        "date +%s" | getline now
        day=86400
        ndays=47
    }

    /worktree/ {
        (stat_cmd " " $2) | getline mtime
        close(stat_cmd " " $2)
        if(now-mtime >= (day*ndays) && is_excluded($2) == 0) {
            if(dry_run) {
                print "would run: git worktree remove "$2
            } else {
                system("git worktree remove "$2)
            }
        }
    }'

    local day=86400
    local month=$((31*day))
    local some_time_ago=$(($(date +%s) - 6*month))

    git for-each-ref \
        --sort=committerdate \
        --format="%(refname:short) %(committerdate:unix)" \
        refs/heads \
    | while read -r branch date; do
        if (( date < some_time_ago )) && [[ "$branch" != "main" && "$branch" != "master" ]]; then
            [[ -n "$dry_run" ]] && echo "would run: git branch -D $branch"
            [[ -z "$dry_run" ]] && git branch -D "$branch"
        fi
    done
}

function gwdryclean () {
    _gwclean "dry_run"
}

function gwclean () {
    _gwclean
}

function gcln () {
    # gcln - clone a bare repo and setup main branch with git worktrees
    # based on ideas from https://morgan.cugerone.com/blog/workarounds-to-git-worktree-using-bare-repository-and-cannot-fetch-remote-branches/

    if [ -z "$1" ]; then
        echo "usage: gcln <repo-url>" >&2
        return 1
    fi

    local repo_dir=${${1##*/}%.git}

    mkdir "$repo_dir" && cd "$repo_dir" || return 1

    git clone --bare "$1" .bare
    echo "gitdir: ./.bare" > .git

    # set the remote origin fetch so we can fetch remote branches
    git config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"

    # get all branches from origin
    # use git fetch origin to update the bare repo
    git fetch origin

    local branch_name
    _primary_branch branch_name

    git worktree add "$branch_name"
    git branch --set-upstream-to=origin/"$branch_name" "$branch_name"

    cd ..
}

function gwco () {
    # gwco - checkout branch using worktrees

    _change_to_bare

    local _branch=$(git branch -a \
        | gum filter --limit=1 --indicator=">" \
        | awk '{ if($1 ~ /[+*]/) { print $2 } else { print $1 } }')

    if [ -z "$_branch" ]; then
        echo "nothing selected" >&2
        return 1
    fi

    local branch=$_branch
    if [[ $_branch == *remotes/origin/* ]]; then
        branch=${_branch#remotes/origin/}
    fi

    if [ -d "$branch" ]; then
        echo "branch is already checked out" >&2
        return 1
    fi

    git worktree add "$branch" "$branch"
    git branch --set-upstream-to=origin/"$branch" "$branch"
    cd "$branch"
}

function gdm () {
    # gdm - git diff main / master
    local primary
    _primary_branch primary

    git diff $primary
}

function gwr () {
    # gwr - git worktree remove
    local worktrees
    local selected
    local wt_path

    _change_to_bare

    if [ -n "$1" ]; then
        git worktree remove "$1"
        return
    fi

    worktrees=$(git worktree list \
        | awk '/\[.*\]/ { if ($NF !~ /\[main\]|\[master\]|bare|prunable/) { gsub(/[\[\]]/, "", $NF); print $NF } }')

    if [ -z "$worktrees" ]; then
        echo "no worktrees to remove" >&2
        return 1
    fi

    selected=$(echo $worktrees | gum filter --limit=1 --indicator=">")

    if [ -z "$selected" ]; then
        echo "nothing selected" >&2
        return 1
    fi

    # fetch path of selected worktree
    wt_path=$(\
        git worktree list \
            | awk -v selected="$selected" '$NF ~ selected { print $1; exit }')

    if [ ! -d "$wt_path" ]; then
        # this shouldn't happen
        echo "the directory does not exist" >&2
        return 1
    fi

    git worktree remove "$wt_path"
    git branch -D "$selected"
}

function gcob () {
    # gcob - Git CheckOut Branch (worktrees)
    _change_to_bare

    local branch_suffix="unnamed-$RANDOM"
    if [ -n "$1" ]; then
        branch_suffix=$1
    fi

    git worktree add -b caccola/$branch_suffix $branch_suffix
    cd $branch_suffix
}

function gnub () {
    # gnub - git new updated branch
    # create a new branch from an updated primary branch
    gfo
    gcob "$1"
}

function gws () {
    # gws - git worktree switch
    local selected
    local selected_dir

    # determine if we are in a repo with worktrees
    if ! git worktree list &> /dev/null; then
        return 1
    fi

    selected=$(git worktree list \
        | awk '
            {
                if ($0 !~ /\((bare|detached HEAD)\)/) {
                    gsub(/[\[\]]/, "", $NF)
                    print $NF
                }
                if ($0 ~ /\(detached HEAD\)/) {
                    len = split($1, path, "/")
                    print path[len]" detached @"$2
                }
            }' \
        | gum filter --limit=1 --select-if-one --indicator=">")

    if [ -z "$selected" ]; then
        echo "nothing selected" >&2
        return 1
    fi

    if [[ "$selected" =~ 'detached @' ]]; then
        selected_dir=$(git worktree list \
            | awk -v selected=$(echo $selected | tr " " "-") 'BEGIN { sub(/.*@/, "", selected) } $2 ~ selected { print $1 }')
    else
        selected_dir=$(git worktree list \
            | awk -v selected=$selected '{ s = "\\["selected"\\]"; if ($NF ~ s) print $1 }')
    fi

    cd "$selected_dir"
}

function gfo () {
    # gfo - git fetch origin
    # update worktree branches
    local current_dir=$(pwd)

    _change_to_bare
    git fetch origin

    local branch_name
    _primary_branch branch_name

    cd "$branch_name"
    if ! git diff HEAD --quiet --exit-code; then
        echo "!!!! Stashing Changes on $branch_name !!!!"
        git stash -m "stashed on $branch_name"
    fi

    git merge origin/$branch_name

    cd "$current_dir"
}

function gub () {
    # gub - git update branch
    local branch_name
    _primary_branch branch_name
    gfo
    git merge $branch_name
}

function grm () {
    # grm - Git Rebase current branch from Main/Master
    local current=$(git branch --show-current)
    gfo

    local branch_name
    _primary_branch branch_name

    git rebase $branch_name $current
}

function gdf () {
    # gdf - Git Diff Files between commits
    # example:
    #   % gdf 1bae4c1 3e7cf49
    #   A       Makefile
    #   M       dotfiles/.zshrc
    git diff --name-status ${1}..${2}
}

function gdfm () {
    # gdfm - Git Diff Files against Main/Master
    local branch_name
    _primary_branch branch_name

    git diff --name-status $branch_name
}

function gla () {
    # gla - Git Log by Author
    gl --author=$1
}

function glar () {
    # glar - Git Log by Author (reverse)
    glr --author=$1
}

function gacp () {
    # gacp - git add / commit / push
    if [ -z "$1" ]; then
        echo "commit message needed" >&2
        return 1
    fi
    # git add -A already stages everything, so plain `commit -m` is enough;
    # && chaining stops the sequence if a step fails
    git add -A &&
    git commit -m "$1" &&
    git push
}

function gacpr () {
    # gacpr - git add / commit / push / create pr
    if [ -z "$1" ]; then
        echo "commit message needed" >&2
        return 1
    fi
    gacp "$1" &&
    gh pr create --draft --title "$1"
}

function rdy () {
    # rdy - mark a pr as ready
    # for now we are going to be super lazy and just use a single set of reviwers
    if [ -z "$DEFAULT_REVIEWERS" ]; then
        echo "DEFAULT_REVIEWERS is not set in the env" >&2
        return 1
    fi

    gh pr ready

    gh pr edit --add-reviewer $DEFAULT_REVIEWERS
}

function gham () {
    # gham - github auto merge
    # enables auto merge on a pr
    gh pr merge --auto --squash
}

function ghdam () {
    # ghdam - github disable auto merge
    # disables auto merge on a pr
    gh pr merge --disable-auto
}

function woof () {
    # woof - wonderful one off
    if [ -z "$1" ]; then
        echo "commit message needed" >&2
        return 1
    fi
    gacpr "$1" &&
    rdy &&
    gham
}

function zz () {
    zellij run \
        --in-place \
        --close-on-exit \
        --name "Select Tab" \
        -- \
        zellij action go-to-tab-name \
        "$(zellij action query-tab-names | gum filter --limit=1 --indicator=">")"
}

function kpn () {
    # kpn - Kubernetes Pods on Node
    kubectl get pods --all-namespaces -o wide --field-selector spec.nodeName=$1
}

function cronfmt () {
    echo ' ┌───────────── minute (0–59)'
    echo ' │ ┌───────────── hour (0–23)'
    echo ' │ │ ┌───────────── day of the month (1–31)'
    echo ' │ │ │ ┌───────────── month (1–12)'
    echo ' │ │ │ │ ┌───────────── day of the week (0–6) (Sunday to Saturday;'
    echo ' │ │ │ │ │                                   7 is also Sunday on some systems)'
    echo ' │ │ │ │ │'
    echo ' │ │ │ │ │'
    echo ' * * * * * <command to execute>'
}

function asn () {
    # asn - asn lookup
    whois -h whois.cymru.com " -v $1"
}

function moo () {
    # only run if both tools exist so machines without them don't error on startup
    if (( ${+commands[cowsay]} && ${+commands[lolcat]} )); then
        cowsay Moooooooooo | lolcat
    fi
}

#### User supplied zshrc config ####
export ZSHRC_USER_CONFIG_DIR="$HOME/.zsh/user/"
if [ -d ~/.zsh/user ]; then
    # https://zsh.sourceforge.io/Doc/Release/Expansion.html#Glob-Qualifiers
    for config in ~/.zsh/user/*(.N); do
        source $config
    done
else
    echo "The user config dir (~/.zsh/user) is missing." >&2
fi

#### plugins ####
source ~/.zsh/catppuccin/catppuccin_mocha-zsh-syntax-highlighting.zsh
source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh


# direnv
# run silently
# see https://github.com/direnv/direnv/blob/master/internal/cmd/log.go#L36-L44
export DIRENV_LOG_FORMAT=""
eval "$(direnv hook zsh)"

# prompt
eval "$(starship init zsh)"

# fx
# source <(fx --comp zsh)

# motd
moo
