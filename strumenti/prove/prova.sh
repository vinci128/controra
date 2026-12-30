#!/bin/bash
# prova.sh <nome> [variante]: lancia una prova su uno schermo virtuale, con una cartella dati a parte.
# "tempo" in testa a ogni prova e' il limite in secondi, non la durata. Le foto e il registro restano in /tmp/controra-prove/<nome>. Esce con errore se qualcosa non va.
Q=$(cd "$(dirname "$0")" && pwd); R=$(cd "$Q/../.." && pwd); G=$R/strumenti/motore/godot
U=${TMPDIR:-/tmp}/controra-prove/$1${2:+-$2}; rm -rf "$U"; mkdir -p "$U"; export CONTRORA_DATI=$U CONTRORA_PROVA=1 USCITA=$U VARIANTE=$2
if grep -q "^# senza schermo" "$Q/$1.gd"; then nice timeout -k 2 90 "$G" --headless --path "$R" -s "$Q/$1.gd" >"$U/registro.txt" 2>&1
else
	S=$(sed -n 's/^# tempo //p' "$Q/$1.gd"); N=controra-$$
	nice timeout -k 2 $((S+8)) kwin_wayland --virtual --width 1280 --height 720 --no-lockscreen --socket $N >"$U/kwin.txt" 2>&1 & K=$!
	for i in $(seq 40); do [ -S "$XDG_RUNTIME_DIR/$N" ] && break; sleep .1; done
	WAYLAND_DISPLAY=$N DISPLAY= nice timeout -k 2 $S "$G" --path "$R" --display-driver wayland --audio-driver Dummy -s "$Q/$1.gd" >"$U/registro.txt" 2>&1
	kill $K 2>/dev/null; wait $K 2>/dev/null
fi
M=$(grep "^NO \|SCRIPT ERROR\|^NON \|^FERMO" -A2 "$U/registro.txt"); grep -q "^FINE" "$U/registro.txt" || M="$M
non e' arrivata in fondo"
[ -n "$TUTTO" ] && grep "^OK\|gpu" "$U/registro.txt"
if [ -z "$M" ]; then echo "bene   $1 $2 ($(grep -c '^OK' "$U/registro.txt") controlli)"; else echo "MALE   $1 $2"; echo "$M"; exit 1; fi
