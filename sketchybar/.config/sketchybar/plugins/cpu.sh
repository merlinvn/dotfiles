#!/usr/bin/env bash

PLUGIN_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}/plugins"

usage=$("$PLUGIN_DIR/cpu_helper" 2>/dev/null) || exit 0

[[ "$usage" =~ ^[0-9]+$ ]] || exit 0

color=0xFFE6EAF2
(( usage >= 70 )) && color=0xFFEED49F
(( usage >= 90 )) && color=0xFFED8796

sketchybar --set "${NAME:-cpu}" \
  label="${usage}%" \
  label.color="$color"
