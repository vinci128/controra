#!/bin/sh
# Apre il progetto nell'editor di Godot (scene/spiaggia.tscn e' il livello)
cd "$(dirname "$0")" && exec strumenti/motore/godot --path . --editor "$@"
