#!/usr/bin/env bash
# Prints the next Miyazaki/Ghibli quote, rotating every 10 minutes.
quotes=(
  "The wind is rising! We must try to live.|The Wind Rises"
  "Le vent se lève, il faut tenter de vivre.|Paul Valéry"
  "Once you've met someone, you never really forget them.|Spirited Away"
  "You must see with eyes unclouded by hate.|Princess Mononoke"
  "Airplanes are beautiful dreams.|The Wind Rises"
  "Always believe in yourself. Do this and no matter where you are, you will have nothing to fear.|The Cat Returns"
  "We each need to find our own inspiration.|Kiki's Delivery Service"
  "Trying to live without friends is like milking a bear to get cream for your morning coffee.|Whisper of the Heart"
)
n=$(( $(date +%s) / 600 % ${#quotes[@]} ))
IFS='|' read -r text src <<< "${quotes[$n]}"
printf '{"text":"%s","src":"%s"}\n' "$text" "$src"
