#!/bin/sh

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

# Playlist
PLAYLIST="spotify:playlist:3iZE3j6t6385bHrM4Sfman"

# Icons
ICON_SPOTIFY=""
ICON_PLAY=""
ICON_PAUSE=""

play_playlist() {
    osascript - "$PLAYLIST" <<'EOF'
on run argv
    set playlistURI to item 1 of argv

    tell application "Spotify"
        launch
        set shuffling to true
        play track playlistURI
    end tell

    delay 0.5

    tell application "System Events"
        set visible of process "Spotify" to false
    end tell
end run
EOF
}

# Check if Spotify is running
if ! pgrep -x Spotify >/dev/null 2>&1; then
    if [ "$SENDER" = "mouse.clicked" ] &&
       [ "$NAME" = "now_playing" ]; then

        play_playlist || exit 1
    else
        sketchybar --set now_playing \
            label="Play something" \
            icon="$ICON_SPOTIFY" \
            scroll_texts=off

        exit 0
    fi
fi

# Handle mouse clicks
if [ "$SENDER" = "mouse.clicked" ]; then
    case "$NAME" in
        now_playing.prev)
            osascript -e 'tell application "Spotify" to previous track'
            ;;
        now_playing.next)
            osascript -e 'tell application "Spotify" to next track'
            ;;
        now_playing.toggle)
            osascript -e 'tell application "Spotify" to playpause'
            ;;
        now_playing)
            STATE=$(osascript -e \
                'tell application "Spotify" to player state as string')

            if [ "$STATE" = "playing" ]; then
                open -a Spotify
            else
                play_playlist
            fi
            ;;
    esac
fi

# Get player state
STATE=$(osascript -e \
    'tell application "Spotify" to player state as string') || exit 1

# Get current track
TRACK=$(osascript -e '
    tell application "Spotify"
        return artist of current track & " — " & name of current track
    end tell
') || exit 1

# Update playback state
if [ "$STATE" = "playing" ]; then
    TOGGLE_ICON="$ICON_PAUSE"
    SCROLL="on"
else
    TOGGLE_ICON="$ICON_PLAY"
    SCROLL="off"
fi

# Update SketchyBar
sketchybar --set now_playing \
    icon="$ICON_SPOTIFY" \
    label="$TRACK" \
    scroll_texts="$SCROLL" \
