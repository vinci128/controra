#!/bin/sh
# Apre il progetto nell'editor di Godot (i luoghi sono in scene/zone)
cd "$(dirname "$0")" && exec strumenti/motore/godot --path . --editor "$@"
