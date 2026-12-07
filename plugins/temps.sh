#!/bin/bash

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

TEMP=$(macmon pipe -s 1 | jq -er '.temp.cpu_temp_avg | numbers | round')

if [ -z "$TEMP" ]; then
    sketchybar --set "${NAME:-temp}" label="--°C"
    exit 0
fi

if [ "$TEMP" -ge 85 ]; then
    COLOR="0xFFed8796"
elif [ "$TEMP" -ge 75 ]; then
    COLOR="0xFFeed49f"
else
    COLOR="0xFF91d7e3"
fi

sketchybar --set "${NAME:-temp}" \
    label="${TEMP}°C" \
    icon.color="$COLOR"
