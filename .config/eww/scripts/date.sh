#!/usr/bin/env bash
# Prints the date and a greeting based on the time of day.
h=$((10#$(date +%H)))
if   (( h < 5 ));  then greet="Good night"
elif (( h < 12 )); then greet="Good morning"
elif (( h < 18 )); then greet="Good afternoon"
elif (( h < 22 )); then greet="Good evening"
else                    greet="Good night"
fi
printf '{"greet":"%s","day":"%s","date":"%s"}\n' \
    "$greet" "$(LC_TIME=C date +%A)" "$(LC_TIME=C date '+%B %-d, %Y')"
