#!/bin/sh
# Avvia la prova di Controra in Godot
cd "$(dirname "$0")" && exec strumenti/motore/godot --path . "$@"
