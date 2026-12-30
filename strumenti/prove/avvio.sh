#!/bin/bash
# avvio.sh <programma esportato>: parte davvero? Lo avvia senza schermo per qualche secondo, con una cartella dati a parte (Linux e Windows)
P=$1; U=$(mktemp -d); W=$U; command -v cygpath >/dev/null && W=$(cygpath -m "$U")
CONTRORA_DATI=$W CONTRORA_PROVA=1 timeout 120 "$P" --headless --log-file "$W/registro.txt" --quit-after 300 >/dev/null 2>&1; R=$?
grep -v "^$" "$U/registro.txt" | head -20
if [ $R = 0 ] && grep -q "^Godot Engine v" "$U/registro.txt" && ! grep -q "SCRIPT ERROR\|Failed loading\|Cannot open" "$U/registro.txt"; then echo "bene   avvio"; else echo "MALE   avvio (uscita $R)"; exit 1; fi
