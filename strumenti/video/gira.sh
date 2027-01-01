#!/bin/bash
# gira.sh <cartella> <scene>: registra le riprese (1600x900, 60 al secondo) in <cartella>/<scene>.avi, su uno schermo virtuale
cd "$(dirname "$0")/../.."; U=$1; mkdir -p "$U/d-$2"; N=v-$$-$2; kwin_wayland --virtual --width 1600 --height 900 --no-lockscreen --socket $N >/dev/null 2>&1 & K=$!
for i in $(seq 40); do [ -S "$XDG_RUNTIME_DIR/$N" ] && break; sleep .1; done
export SDL_GAMECONTROLLER_IGNORE_DEVICES_EXCEPT=0x0000/0x0001 SDL_JOYSTICK_HIDAPI=0
WAYLAND_DISPLAY=$N DISPLAY= CONTRORA_PROVA=1 CONTRORA_DATI=$U/d-$2 USCITA=$U VARIANTE=$2 timeout 900 strumenti/motore/godot --path . --display-driver wayland --resolution 1600x900 --write-movie "$U/$2.avi" --fixed-fps 60 --disable-vsync -s strumenti/video/riprese.gd > "$U/$2.txt" 2>&1 & P=$!
while kill -0 $P 2>/dev/null; do grep -q "^FINE" "$U/$2.txt" && { sleep 3; break; }; sleep .5; done; pkill -9 -f "write-movie $U/$2.avi"; kill $K # a volte resta appeso alla chiusura
 grep -E "PEZZO|SCRIPT|ERROR" "$U/$2.txt"
