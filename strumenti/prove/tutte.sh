#!/bin/bash
# Tutte le prove, N alla volta: ./tutte.sh [N], di norma 2 (con 2 circa 8 minuti). Con troppe insieme il computer rallenta e scadono.
# Le prestazioni si misurano a parte, da sole: TUTTO=1 ./prova.sh prestazioni
cd "$(dirname "$0")"
printf '%s\n' raggiungibili percorsi pose comandi combattimento storia salvataggi lame leggende monte musica "nemici cavaliere" "nemici leucasia" "nemici pizzomunno,pescatore" "nemici schermidore,galeotto" "nemici musiva,frate" "nemici elefante,dama" "nemici tarantata,contadino" "nemici pietra,fantoccio" "nemici sirena,bandista" "boss cavaliere" "boss tarantata" "boss dama" "boss leucasia" "boss pizzomunno" "boss gargano" "nemici pellegrino,longobardo" "nemici gargano" | xargs -P "${1:-2}" -I{} bash -c './prova.sh {}' && echo "TUTTO BENE" || { echo "QUALCOSA NON VA"; exit 1; }
