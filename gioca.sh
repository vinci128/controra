#!/bin/sh
# Avvia Controra
cd "$(dirname "$0")" && exec strumenti/motore/godot --path . "$@"
