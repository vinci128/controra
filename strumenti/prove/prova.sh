#!/bin/bash
# prova.sh <nome> [variante]: lancia una prova su uno schermo virtuale, con una cartella dati a parte.
# "tempo" in testa a ogni prova e' il limite in secondi, non la durata. Le foto e il registro restano in /tmp/controra-prove/<nome>. Esce con errore se qualcosa non va.
Q=$(cd "$(dirname "$0")" && pwd); R=$(cd "$Q/../.." && pwd); G=$R/strumenti/motore/godot
U=${TMPDIR:-/tmp}/controra-prove/$1${2:+-$2}; rm -rf "$U"; mkdir -p "$U"; export CONTRORA_LINGUA=${CONTRORA_LINGUA:-it} CONTRORA_DATI=$U CONTRORA_PROVA=1 USCITA=$U VARIANTE=$2
if grep -q "^# senza schermo" "$Q/$1.gd"; then nice timeout -k 2 90 "$G" --headless --path "$R" -s "$Q/$1.gd" >"$U/registro.txt" 2>&1
else
	S=$(sed -n 's/^# tempo //p' "$Q/$1.gd"); N=controra-$$
	nice timeout -k 2 $((S+8)) kwin_wayland --virtual --width 1280 --height 720 --no-lockscreen --socket $N >"$U/kwin.txt" 2>&1 & K=$!
	for i in $(seq 40); do [ -S "$XDG_RUNTIME_DIR/$N" ] && break; sleep .1; done
	# a fotogrammi fissi il gioco va veloce quanto puo' la scheda video e i tempi non dipendono dal carico. Chi ha "# al naturale" in testa usa l'orologio vero (tasti tenuti, millisecondi)
	# il controller vero non deve entrare nelle prove: quelle che lo usano lo fingono
	export SDL_GAMECONTROLLER_IGNORE_DEVICES_EXCEPT=0x0000/0x0001 SDL_JOYSTICK_HIDAPI=0
	: >"$U/registro.txt"; F="--fixed-fps 60 --disable-vsync"; grep -q "^# al naturale" "$Q/$1.gd" && F=
	WAYLAND_DISPLAY=$N DISPLAY= nice "$G" $F --path "$R" --display-driver wayland --audio-driver Dummy -s "$Q/$1.gd" >>"$U/registro.txt" 2>&1 & P=$!
	# il motore ogni tanto resta appeso alla chiusura, a prova finita: dopo FINE ha un secondo, poi lo si chiude. Senza FINE vale il limite di tempo
	I=$SECONDS; while kill -0 $P 2>/dev/null; do grep -q "^FINE" "$U/registro.txt" && { sleep 1; break; }; [ $((SECONDS-I)) -ge $S ] && break; sleep .2; done
	kill -9 $P 2>/dev/null; wait $P 2>/dev/null
	kill $K 2>/dev/null; wait $K 2>/dev/null
fi
M=$(grep "^NO \|SCRIPT ERROR\|^NON \|^FERMO" -A2 "$U/registro.txt"); grep -q "^FINE" "$U/registro.txt" || M="$M
non e' arrivata in fondo"
[ -n "$TUTTO" ] && grep "^OK\|gpu" "$U/registro.txt"
if [ -z "$M" ]; then echo "bene   $1 $2 ($(grep -c '^OK' "$U/registro.txt") controlli, $SECONDS s)"; else echo "MALE   $1 $2 ($SECONDS s)"; echo "$M"; exit 1; fi
