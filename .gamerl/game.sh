#!/bin/sh
# The game target: imports the assets, then exports the "Web" preset into $GAMERL_OUT.
set -eu
godot --headless --import
godot --headless --export-release Web "$GAMERL_OUT/index.html"
