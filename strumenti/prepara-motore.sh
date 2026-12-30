#!/bin/bash
# Scarica Godot e i modelli di esportazione in strumenti/motore (1,4 GB da scaricare, 300 MB su disco). Non tocca quello che c'e' gia'.
# Le impronte sono quelle pubblicate con Godot 4.8 (SHA512-SUMS.txt): se si cambia versione vanno cambiate anche loro.
set -e
V=4.8-stable; D="$(cd "$(dirname "$0")" && pwd)/motore"; U=https://github.com/godotengine/godot/releases/download/$V
MOTORE=3b56f9fe8f0ea24c9af9ed820d6f7897664aef4aa0fba5fa8cfc2ed6022782bba1a7a1ca69b940e680b0e942b3e154c651db1609c9eb9c96f31f2fad8352193b
MODELLI=1a9f118018565249d83751c9278940b08c1c00bf5c02951a55741a122cefed497fe7178832ec3818b3887f7adab03b0e4f07b0526080325292d2a08679f7e307
mkdir -p "$D/modelli"; touch "$D/.gdignore"; T=$(mktemp -d -p "$D"); trap 'rm -rf "$T"' EXIT
prendi(){ curl -fL --retry 5 --no-progress-meter -o "$T/f.zip" "$U/$1"; echo "$2  $T/f.zip" | sha512sum -c --quiet; }
if [ ! -x "$D/godot" ]; then
	prendi Godot_v${V}_linux.x86_64.zip $MOTORE; unzip -q "$T/f.zip" -d "$T/m"; mv "$T/m/Godot_v${V}_linux.x86_64" "$D/godot"; chmod +x "$D/godot"
fi
if [ ! -f "$D/modelli/windows_release_x86_64.exe" ] || [ ! -f "$D/modelli/linux_release.x86_64" ]; then
	prendi Godot_v${V}_export_templates.tpz $MODELLI; unzip -qoj "$T/f.zip" templates/windows_release_x86_64.exe templates/linux_release.x86_64 templates/version.txt -d "$D/modelli"
fi
"$D/godot" --version
