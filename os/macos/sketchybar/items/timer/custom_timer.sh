#!/usr/bin/env bash

# Asks for the minutes of a timer and starts it.
minutes=$(osascript -e 'text returned of (display dialog "Minutes:" with title "Timer" default answer "25" buttons {"Cancel", "Start"} default button "Start" cancel button "Cancel")' 2>/dev/null) || exit 0
if [[ $minutes =~ ^[1-9][0-9]{0,3}$ ]]; then
  exec python3 "$(dirname "$0")/timer.py" down $((minutes * 60))
fi
osascript -e 'display alert "Timer" message "Enter a whole number of minutes, such as 25."' >/dev/null
