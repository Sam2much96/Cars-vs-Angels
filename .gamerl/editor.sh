#!/bin/sh
# The editor target: the Godot web editor (installed by environment/Dockerfile in /opt/godot-web-editor, the same release as the game's Godot), .gamerl/editor/index.html, which loads the project into the tab and starts the editor on it, and the project itself with its import cache, so the browser imports nothing.
set -eu
godot --headless --import
cp -R /opt/godot-web-editor/. "$GAMERL_OUT/"
rm -f "$GAMERL_OUT/godot.editor.html" "$GAMERL_OUT/service.worker.js" "$GAMERL_OUT/offline.html" "$GAMERL_OUT/manifest.json"
cp .gamerl/editor/index.html "$GAMERL_OUT/index.html"
tar -czf "$GAMERL_OUT/project.tar.gz" --exclude=./.git --exclude=./.gamerl --exclude=./build .
