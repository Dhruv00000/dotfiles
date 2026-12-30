setopt NO_FLOW_CONTROL


export VIRTUAL_ENV_DISABLE_PROMPT=1 # Stops the python venv activation script from overriding the custom starship prompt.


export EDITOR="/usr/bin/codium"


if [[ "$TERM_PROGRAM" == "vscode" && -z "$VSCODE_INJECTION" ]]; then
    source "$(codium --locate-shell-integration-path zsh)"
fi


export PATH="$PATH:/home/dhruv/.local/bin"


# FZF
source /usr/share/fzf/key-bindings.zsh
source /usr/share/fzf/completion.zsh
export PATH="$PATH:/usr/share/fzf/"


# Zsh options
unsetopt AUTO_CD

setopt COMPLETE_IN_WORD
setopt LIST_TYPES
unsetopt REC_EXACT
setopt HASH_LIST_ALL
setopt HASH_CMDS

setopt CORRECT
setopt CORRECT_ALL

unsetopt MAIL_WARNING

unsetopt PRINT_EXIT_VALUE

unsetopt RM_STAR_SILENT

setopt PROMPT_SP


# Command history
export HISTFILE=~/.zsh_history
export HISTSIZE=10000
export SAVEHIST=10000

setopt INC_APPEND_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
unsetopt EXTENDED_HISTORY

typeset -g _LAST_HISTORY_LINE=""
zshaddhistory() {
    _LAST_HISTORY_LINE="${1%%$'\n'}"
    return 1
}

precmd() {
    local -i exit_status=$?
    if [[ -n "$_LAST_HISTORY_LINE" ]]; then # _LAST_HISTORY_LINE can be empty on shell startup or when Enter is pressed with an empty prompt.
        if (( exit_status != 127 && exit_status != 16 )); then
            print -sr -- "$_LAST_HISTORY_LINE"
        fi
        _LAST_HISTORY_LINE="" # Need to reset _LAST_HISTORY_LINE because otherwise, executing a command, and then pressing enter on an empty prompt messes with the if condition above.
    fi
}


# Plugins
zstyle ':antidote:*' zcompile 'yes'
source /usr/share/zsh-antidote/antidote.zsh
antidote load

export warhol_ignore_ls=1
export warhol_ignore_diff=1

export ET_NOTIFY_TIMEOUT=15000
export ET_NOTIFY_COMMAND="$HOME/scripts/notification_plugin_hook.sh $$"

export COLORED_MAN_THEME=ansi # Matches plugin colours to the terminal's current colour scheme.

export ABBR_SET_EXPANSION_CURSOR=1

unset LS_COLORS # Stops warhol from messing with exa's colourization

zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.zsh/cache

zstyle ':completion:*:(all-|)files' ignored-patterns '(|*/).git'
zstyle ':completion:*:cd:*' ignored-patterns '(|*/).git'

zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

zstyle ':fzf-tab:complete:cd:*' fzf-preview 'exa --oneline --tree --classify=always --level 2 --follow-symlinks --absolute=off --colour=always --icons=always --hyperlink=always --almost-all $realpath'

export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=30
export ZSH_AUTOSUGGEST_MANUAL_REBIND=1
export ZSH_AUTOSUGGEST_HISTORY_IGNORE="?(#c50,)"

zstyle ':completion:*:*:*:*:descriptions' format '-- %d --'

bindkey '^[[A' history-substring-search-up 
bindkey '^[[B' history-substring-search-down


source /usr/share/doc/pkgfile/command-not-found.zsh


# Aliases and wrappers
modded_rm() {
    for file in "$@"; do

        if [[ ! -e "$file" && ! -L "$file" ]]; then
            echo "rm: cannot remove '$file': No such file or directory" >&2
            continue
        fi

        local base="${file:t}"
        local destination_file="$HOME/.local/share/Trash/files/$base"
        local info_file="$HOME/.local/share/Trash/info/${base}.trashinfo"

        if [[ -e "$destination_file" || -e "$info_file" ]]; then # Handling duplicate file names in the trash.
            local suffix="_$(date +%Y-%m-%d_%H:%M:%S)_$RANDOM"
            base="${base}${suffix}"
            destination_file="$HOME/.local/share/Trash/files/$base"
            info_file="$HOME/.local/share/Trash/info/${base}.trashinfo"
        fi

        cat <<EOF > "$info_file"
[Trash Info]
Path=${file:A}
DeletionDate=$(date +%Y-%m-%dT%H:%M:%S)
EOF

        mv "$file" "$destination_file"

    done
}
alias rm='modded_rm'
alias rm_default='command rm'

modded_mkdir() {
    command mkdir "$1" && cd $(dirname "$1")
}
alias "mkdir"="modded_mkdir"

modded_touch() {
  for argument in "$@"; do
    local dir=$(dirname "$argument")
    if [ "$dir" != "." ]; then
        mkdir --parents "$dir"
    fi
    command touch "$argument"
  done
}
alias "touch"="modded_touch"

unarchive() {
    for file in "$@"; do
        local dir="$file"
        dir="${dir%.tar.*}"
        dir="${dir%.*}"
        mkdir -p "$dir" && bsdtar -xf "$file" -C "$dir" && modded_rm "$file"
    done
}

diff_wrapper() {
    diff --recursive --unified $1 $2 | diff-so-fancy
}
alias diff='diff_wrapper'

alias cat='bat'

alias fzf='fzf --style full --preview "fzf-preview.sh {}" --bind "focus:transform-header:file --brief {}"'

alias archive='tar -czvf'

alias ls='~/scripts/ls_alias_decider.sh' # Script for automatically picking one of 2 exa commands to replace ls
chpwd() {
    ls
}

alias song_download='yt-dlp -x --audio-quality 0 -t mp3'


_evalcache starship init zsh
_evalcache zoxide init zsh --cmd cd


# Widgets
replace_dots () {
    local dots=$LBUFFER[-3,-1]
    if [[ $dots =~ "^[ //\"']?\.\.$" ]]; then
        LBUFFER=$LBUFFER[1,-3]'../.'
    fi
    zle self-insert
}
zle -N replace_dots 
bindkey '.' replace_dots

toggle-sudo () {
    if [[ $BUFFER == sudo\ * ]]; then
        LBUFFER="${LBUFFER#sudo }"
    else
        LBUFFER="sudo $LBUFFER"
    fi
}
zle -N toggle-sudo
bindkey "^S" toggle-sudo # Ctr + S


# Keybinds
bindkey "^[[H" beginning-of-line # Home
bindkey "^[[F" end-of-line # End

bindkey "^[[1;5D" backward-word # Ctrl + Left
bindkey "^[[1;5C" forward-word # Ctrl + Right

bindkey '^H' backward-kill-word # Ctrl + Backspace
bindkey '^[[1;2' backward-kill-line # Alt + Backspace

bindkey '^z' undo
bindkey '^y' redo


if [[ ! -f ~/.zshrc.zwc || ~/.zshrc -nt ~/.zshrc.zwc ]]; then
    zcompile ~/.zshrc
fi


fastfetch