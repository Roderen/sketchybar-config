PROFILE="$1"

/usr/bin/osascript - "$PROFILE" <<'EOF'
on run argv
    set profileName to item 1 of argv

    tell application "iTerm2"
        repeat with w in windows
            if is hotkey window of w then
                if hotkey window profile of w is profileName then
                    tell w to reveal hotkey window
                    return
                end if
            end if
        end repeat

        create hotkey window with profile profileName
    end tell
end run
EOF
