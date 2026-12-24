#!/bin/bash

LOG="$HOME/.config/aerospace/telegram-workspace.log"
PREV="$1"
CURRENT="$2"

echo "$(date '+%F %T') $PREV -> $CURRENT" >> "$LOG"

case "$CURRENT" in
    Telegram)
        # Only reopen if we are still in Telegram workspace
        sleep 0.3

        FOCUSED=$(aerospace list-workspaces --focused)

        if [[ "$FOCUSED" == "Telegram" ]]; then
            /usr/bin/osascript \
                -e 'tell application id "ru.keepcoder.Telegram" to activate' \
                >> "$LOG" 2>&1

            echo "OPEN requested" >> "$LOG"
        fi
        ;;

    *)
        if [[ "$PREV" == "Telegram" ]]; then
            sleep 0.3

            FOCUSED=$(aerospace list-workspaces --focused)

            # Avoid closing if user already returned
            if [[ "$FOCUSED" != "Telegram" ]]; then
                /usr/bin/osascript <<'APPLESCRIPT' >> "$LOG" 2>&1
tell application "System Events"
    tell process "Telegram"
        repeat with w in (get windows)
            try
                click (first button of w whose subrole is "AXCloseButton")
            end try
        end repeat
    end tell
end tell
APPLESCRIPT
                echo "CLOSE requested" >> "$LOG"
            fi
        fi
        ;;
esac
