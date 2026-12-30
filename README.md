# Controra

Soulslike 3D low poly in una Puglia oscura, dal Gargano al Salento. Fatto con Godot 4.8. La prima versione, in Three.js, è archiviata in [controra-threejs](https://github.com/vinci128/controra-threejs), con le app fino alla 1.1.2.

- `./gioca.sh` avvia il gioco.
- `./apri-editor.sh` apre il progetto nell'editor. I luoghi sono in `scene/zone/` (peschici, segrete, vieste, terra, salento).
- Il motore non è nel repo: va messo in `strumenti/motore/godot` (Godot 4.8 stable).

Partita e opzioni stanno in `~/.local/share/godot/app_userdata/Controra` (`partita.json`, `opzioni.json`). Con `CONTRORA_DATI=<cartella>` si usa un'altra cartella.

## Com'è fatto
- `dati/gioco.json`: numeri, mosse, nemici, oggetti, pagine, scene. `dati/griglia_*.bin`: dove si cammina e a che altezza.
- `script/gioco.gd`: ciclo a 120 passi al secondo, zone, boss, telecamera, comandi, musica. `menu.gd`, `hud.gd`, `carta.gd`: interfaccia. `salva.gd`: partita, opzioni, tasti.
- `script/giocatore.gd`, `nemico.gd`, `attore.gd`, `tiri.gd`, `zampe.gd`: combattimento. `mosse.gd`, `animatore.gd`, `pose.gd`, `corpo.gd`, `mantello.gd`: animazioni e corpi.
- `script/cose.gd`, `gente.gd`: oggetti, passaggi, personaggi e dialoghi.
- `strumenti/costruisci_mondo.gd` rigenera le zone dall'esportazione e **sovrascrive** le modifiche fatte a mano.

## Licenze
- Controra: GPL-3.0 (`LICENSE`).
- Animazioni: Universal Animation Library 1 e 2 di Quaternius, CC0 (`modelli/LICENZA-Quaternius.txt`).
- Caratteri: Alegreya Sans e Grenze Gotisch, OFL (`font/`).
- Suoni e musiche: resi dalla versione Three.js di Controra.

## Preparare i file per gli altri
`strumenti/esporta.sh` crea in `dist/` lo zip per Windows e il tar.gz per Linux. Servono in `strumenti/motore/modelli/` i file `windows_release_x86_64.exe` e `linux_release.x86_64` dei modelli di esportazione ufficiali di Godot 4.8. La versione si cambia in `project.godot` (`config/version`), in `export_presets.cfg` e nei due `strumenti/leggimi-*.txt`.

## Prove
In `strumenti/prove/` ci sono le prove automatiche: giocano davvero su uno schermo virtuale, con una cartella dati a parte. Servono `kwin_wayland` e una scheda video.

- `strumenti/prove/tutte.sh` le lancia tutte, due alla volta (circa 8 minuti).
- `strumenti/prove/prova.sh <nome> [variante]` ne lancia una. Foto e registro restano in `/tmp/controra-prove/`. Con `TUTTO=1` stampa ogni controllo.

| Prova | Cosa controlla |
|---|---|
| `combattimento` | danni, guardia, parata, schivata, Arti, oggetti, morte e rinascita |
| `nemici <tipo,tipo>` | ogni mossa dei nemici indicati |
| `boss <nome>` | arena, nebbia, fasi, premio (cavaliere, tarantata, dama, leucasia, pizzomunno) |
| `storia` | passaggi, scene, dialoghi, salvataggio, finale |
| `comandi` | tastiera, controller, tasti riassegnati, comandi doppi, menu |
| `pose` | nessun nemico con le braccia aperte, a qualunque distanza |
| `raggiungibili`, `percorsi` | oggetti, persone e focare si raggiungono a piedi (senza schermo) |
| `prestazioni [zone]` | millisecondi per fotogramma, da lanciare da sola |
