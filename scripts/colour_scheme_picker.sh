#!/usr/bin/env bash

# Print log messages when the script is called from a TTY, and send the log as a notification elsewhere.
log() {
    if [[ -t 1 ]]; then
        if [[ "$1" == "error" ]]; then
            printf '\033[31m\n%s\033[0m\n' "$3" >&2
        else
            printf '\n%s\n' "$3"
        fi
    else
        if [[ "$1" == "error" ]]; then
            notify-send "$2" "$3" --icon "dialog-error"
        else
            notify-send "$2" "$3" --icon "dialog-positive"
        fi
    fi
}


ZEN_SYNC_DATABASE="$HOME/.config/zen/zazj0q2n.test/storage-sync-v2.sqlite"
COLOURS="$HOME/.cache/wallust/darkreader_colours.json"

if [[ -f "$ZEN_SYNC_DATABASE" ]] && ! pgrep --exact "zen-bin" >/dev/null 2>&1; then # Modifying zen's database while it is running can cause problems.

    if [[ -n "$1" ]]; then
        if [[ -f "$1" ]]; then
            THEME="$1"
        else
            log error "Failed to change colour scheme" "Theme not found: $1."
            exit 1
        fi

    else
        shopt -s nullglob
        THEMES=("$HOME/themes"/*.json "$HOME/custom_themes"/*.json)
        THEME=$(shuf --echo "${THEMES[@]}" --head-count=1)
    fi

    printf "\nApplied %s\n" "$THEME" >> "$HOME/system_log.txt"
    log info "Colour scheme changed" "Applied $THEME."

    wallust cs "$THEME" --skip-sequences


    # Modifying dark reader's database to apply the same colour scheme to websites.
    if [[ ! -f "$ZEN_SYNC_DATABASE.bak" ]]; then
        cp "$ZEN_SYNC_DATABASE" "$ZEN_SYNC_DATABASE.bak"
    fi

    CURRENT_DATA=$(sqlite3 "$ZEN_SYNC_DATABASE" "SELECT data FROM storage_sync_data WHERE ext_id='addon@darkreader.org';")
    if [[ -n "$CURRENT_DATA" ]]; then
        UPDATED_DATA=$(jq --compact-output --slurpfile colors "$COLOURS" '
            .syncSettings = true |
            .enabled = true |
            .detectDarkTheme = ($colors[0].detectDarkTheme // false) |
            .theme = (((.theme // {}) | del(.theme, .detectDarkTheme)) + ($colors[0].theme // $colors[0]))
        ' <<< "$CURRENT_DATA")

        if [[ -n "$UPDATED_DATA" ]]; then
            sqlite3 "$ZEN_SYNC_DATABASE" "UPDATE storage_sync_data SET data = '${UPDATED_DATA//\'/\'\'}', sync_change_counter = sync_change_counter + 1 WHERE ext_id='addon@darkreader.org';"
        fi
    fi

    swaync-client --reload-css

else
    log error "Failed to change colour scheme" "Close zen before changing the colour scheme."
fi