#!/bin/zsh

target_directories=()
are_following_arguments_ignored=0
for argument in "$@"; do
    if (( are_following_arguments_ignored )); then
        target_directories+=("$argument")
    elif [[ "$argument" == "--" ]]; then
        are_following_arguments_ignored=1
    elif [[ "$argument" != -* ]]; then
        target_directories+=("$argument")
    fi
done

if (( ${#target_directories} > 1 )) || { (( ${#target_directories} == 1 )) && [[ ! -d "${target_directories[1]}" ]]; }; then
    exa --grid --classify=always --follow-symlinks --absolute=off --colour=always --icons=always --hyperlink=always --almost-all "$@"
    exit $?
fi

target="${target_directories[1]:-.}"
non_empty_directories=( "$target"/*(N/FD) )
if (( ${#non_empty_directories} == 0 )); then # If all folders in the current working directory are empty, then there is no need for a tree view.
    exa --grid --classify=always --follow-symlinks --absolute=off --colour=always --icons=always --hyperlink=always --almost-all "$@"
    print -P "%F{yellow}\nShortened exa output by switching to a grid view.%f"
else
    TREE_OUTPUT=$(exa --oneline --tree --classify=always --level 2 --follow-symlinks --absolute=off --colour=always --icons=always --hyperlink=always --almost-all "$@")
    if (( ${#${(f)TREE_OUTPUT}} > 36 )); then # If the number of lines in TREE_OUTPUT is more than 36
        exa --grid --classify=always --follow-symlinks --absolute=off --colour=always --icons=always --hyperlink=always --almost-all "$@"
        print -P "%F{yellow}\nShortened exa output by switching to a grid view.%f"
    else
        print -r -- "$TREE_OUTPUT"
    fi
fi