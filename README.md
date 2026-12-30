# Controra, prova in Godot

Una sola zona di Controra rifatta in Godot 4.8 per confrontarla con la versione Three.js: la spiaggia del Pizzomunno, con tre marinai di pietra e il boss.

- `./gioca.sh` avvia la prova.
- `./apri-editor.sh` apre il progetto nell'editor. Il livello è `scene/spiaggia.tscn`: si spostano oggetti, luci e punti di partenza (`Partenza`, `Boss`, `Marinaio1`...) e si salva.
- `strumenti/costruisci_spiaggia.gd` rigenera il livello da zero e **sovrascrive** le modifiche fatte a mano.

Il motore non è nel repo: va messo in `strumenti/motore/godot` (Godot 4.8 stable).

## Com'è fatto
- `script/mosse.gd`: numeri e mosse, gli stessi della versione attuale; ogni figura punta a una clip e ne deforma il tempo.
- `script/animatore.gd`, `pose.gd`: mescolano passo, guardia e azione. `corpo.gd`: corpi low poly con pelle. `mantello.gd`: stoffa.
- `script/giocatore.gd`, `nemico.gd`, `gioco.gd`, `hud.gd`: regole a 120 passi al secondo, telecamera, comandi, interfaccia.
- `shader/`: cielo col sole nero, mare, terra, fuoco, nebbia.

## Licenze
- Animazioni: Universal Animation Library 1 e 2 di Quaternius, CC0 (`modelli/LICENZA-Quaternius.txt`).
- Caratteri: Alegreya Sans e Grenze Gotisch, OFL (`font/`).
- Suoni e musiche: resi dalla versione attuale di Controra.
