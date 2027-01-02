# Controra

Soulslike 3D low poly in una Puglia oscura, dal Gargano al Salento. Fatto con Godot 4.8. La prima versione, in Three.js, è archiviata in [controra-threejs](https://github.com/vinci128/controra-threejs), con le app fino alla 1.1.2.

- `./gioca.sh` avvia il gioco.
- `./apri-editor.sh` apre il progetto nell'editor. I luoghi sono in `scene/zone/` (peschici, segrete, vieste, tremiti, monte, terra, salento, calena, umbra, sogno, uria).
- Il motore non è nel repo: `strumenti/prepara-motore.sh` lo scarica in `strumenti/motore` (Linux, 1,4 GB con i modelli di esportazione).

Partita e opzioni stanno in `~/.local/share/godot/app_userdata/Controra` (`partita.json`, `opzioni.json`). `partita.json.bak` è il salvataggio prima, usato se quello buono si rovina; `partita-precedente.json` è la partita sostituita da una nuova. Con `CONTRORA_DATI=<cartella>` si usa un'altra cartella.

## Com'è fatto
- `dati/gioco.json`: numeri, mosse, nemici, oggetti, pagine, scene. `dati/griglia_*.bin`: dove si cammina e a che altezza.
- `script/gioco.gd`: ciclo a 120 passi al secondo, zone, boss, telecamera, comandi, musica. `menu.gd`, `hud.gd`, `carta.gd`: interfaccia. `salva.gd`: partita, opzioni, tasti.
- `script/giocatore.gd`, `nemico.gd`, `attore.gd`, `tiri.gd`, `zampe.gd`: combattimento. `mosse.gd`, `animatore.gd`, `pose.gd`, `corpo.gd`, `mantello.gd`: animazioni e corpi.
- `script/aria.gd`: luci, cielo e aria di ogni luogo (voce `luci` di `gioco.json`), sedie e imposte sospese, luce che si stringe sui boss, fili dei tre pupi.
- `script/cose.gd`, `gente.gd`: oggetti, passaggi, personaggi e dialoghi. `folletto.gd`, `peso.gd`, `gatta.gd`: scazzamurill (in piazza e sul petto) e gatta nera. `visione.gd`: i sogni nella pelle del montone (`visioni` di `gioco.json`). `strummolo.gd`: la trottola col filo. `baborca.gd`: la casa in fondo alla cisterna. `fiordaliso.gd`, `capretto.gd`: le tre fonti, il capretto e Rosetta. `uria.gd`: campane, pesci e aria della città sotto il lago. `segni.gd`: ceri, campanaccio, frati in fila e gregge (`segni` di `gioco.json`).
- `script/sogno.gd`: il finale con lo scazzamurill. `modelli.gd`, `icone.gd`: oggetti da raccogliere e le loro icone, prese dai modelli.
- `script/lingua.gd`, `dati/inglese.json`: la versione inglese. L'italiano resta nel codice e in `gioco.json`, il dizionario abbina a ogni frase italiana quella inglese.
- `script/robe.gd`, `specchio.gd`: vesti, amuleti e tempra; figura dal vivo di zaino e bestiario. I mini boss sono in `mini` di `gioco.json`, le casse le scrive `strumenti/casse.py`.
- `strumenti/costruisci_monte.gd` costruisce Monte Sant'Angelo (scena, griglia e risorse `monte_*`) da una pianta scritta nello script. **Sovrascrive** quella scena, le altre non le tocca.
- `strumenti/costruisci_terra.gd` (ulivi, trulli, Cattedrale di Trani) e `costruisci_salento.gd` (Otranto, cava, Leuca) fanno lo stesso per le loro zone, con i pezzi comuni in `costruttore.gd`. **Sovrascrivono** `terra.tscn` e `salento.tscn`. Con `-- griglia` rifanno solo la griglia.
- `strumenti/costruisci_tremiti.gd` (San Nicola, alle Tremiti) fa lo stesso per `tremiti.tscn`, e disegna anche il mosaico.
- `strumenti/costruisci_calena.gd` e `costruisci_umbra.gd` (Foresta Umbra) fanno lo stesso per le loro zone.
- `strumenti/costruisci_uria.gd` fa lo stesso per `uria.tscn`, la città sotto il lago di Varano.
- `strumenti/costruisci_sogno.gd` fa lo stesso per `sogno.tscn`, la piazza sospesa del finale.
- `strumenti/costruisci_vieste.gd` fa lo stesso per `vieste.tscn`, tranne la spiaggia.
- `strumenti/costruisci_borgo.gd` (porto e vicoli di Peschici) e `costruisci_cisterna.gd` (galleria della cisterna, nelle segrete) aggiungono un pezzo a una zona che c'è già, in una scena a parte.
- `strumenti/video/` fa il video di presentazione: `gira.sh <cartella> <ripresa>` registra dal gioco, `monta.py` monta con musica e titoli.
- `strumenti/costruisci_mondo.gd` rigenera le altre zone dall'esportazione e **sovrascrive** le modifiche fatte a mano.

## Licenze
- Controra: GPL-3.0 (`LICENSE`).
- Animazioni: Universal Animation Library 1 e 2 di Quaternius, CC0 (`modelli/LICENZA-Quaternius.txt`).
- Caratteri: Alegreya Sans e Grenze Gotisch, OFL (`font/`).
- Musiche: melodie tradizionali pugliesi riarrangiate e sintetizzate da `strumenti/musica.py`; fonti in `note/musiche.md`.
- Suoni: resi dalla versione Three.js di Controra. Versi dei nemici, mare e vento: sintetizzati da `strumenti/suoni.py`.

## Pacchetti e release
A ogni push su `main` GitHub prepara i pacchetti Windows e Linux, controlla che i due programmi partano (senza schermo) e li lascia tra gli allegati dell'esecuzione (`.github/workflows/pacchetti.yml`).

Per pubblicare una versione:
1. Cambiare il numero in `project.godot` (`config/version`), `export_presets.cfg` (due volte, con `.0` in fondo) e nei due `strumenti/leggimi-*.txt`.
2. Scrivere le novità in `note/<versione>.md`.
3. Dopo il push su `main`, `git tag v<versione> && git push origin v<versione>`: la release esce da sola se tutte le prove passano.

In locale: `strumenti/prepara-motore.sh` scarica Godot e i modelli di esportazione, `strumenti/esporta.sh` crea i pacchetti in `dist/`.

## Prove
In `strumenti/prove/` ci sono le prove automatiche: giocano davvero su uno schermo virtuale, con una cartella dati a parte. Servono `kwin_wayland` e una scheda video.

- `strumenti/prove/tutte.sh` le lancia tutte, due alla volta (circa 12 minuti).
- `strumenti/prove/prova.sh <nome> [variante]` ne lancia una. Foto e registro restano in `/tmp/controra-prove/`. Girano a fotogrammi fissi (`--fixed-fps 60`), più veloci del tempo vero; quelle con `# al naturale` in testa usano l'orologio. Con `TUTTO=1` stampa ogni controllo.

| Prova | Cosa controlla |
|---|---|
| `combattimento` | danni, guardia, parata, schivata, Arti, oggetti, morte e rinascita |
| `nemici <tipo,tipo>` | ogni mossa dei nemici indicati |
| `boss <nome>` | arena, nebbia, fasi, premio (cavaliere, tarantata, dama, leucasia, pizzomunno, gargano, diomede, scazzamurill, tauro) |
| `finale <nome\|resta>` | dalla campana di Leuca ai due finali, morte nel sogno, partite già finite |
| `storia` | passaggi, scene, dialoghi, salvataggio, finale |
| `salvataggi` | premi dei boss, partita rovinata o messa da parte, opzioni |
| `lame` | lame da trovare, indole e Arti, effetti degli oggetti chiave, suoni e avvisi |
| `colpi [lame]` | Colpi, Forte e attacco di corsa di ogni lama, con una foto per colpo |
| `vicende [calena\|umbra]` | i tre ceri e l'otto settembre, il campanaccio e le due scelte |
| `baborca` | la cisterna e la casa della Baborca: stella, coda d'asino, perdono, occhi bassi |
| `rosetta` | le tre fonti, il capretto fino alla baia, il pescecane, Rosetta |
| `sud` | mastro Cataldo, l'esattore, la serraglia, le due scelte, gente nuova a Trani e nelle cave |
| `equilibrio` | boss che crescono, bagno della lama, partita più dura, chi si è aiutato nel finale |
| `lingua` | ogni frase ha l'inglese e passa da `Lingua.t()`, segnaposto uguali, schermate e dialoghi in inglese, cambio di lingua a partita aperta |
| `voci` | coerenza dei dialoghi: la rete, Rocco, il cambio di Nunziata, chi aspetta la campana |
| `uria` | sandalo, Nunzia, discesa nel lago, tre campane, cancello del re, gomitolo, ritorno |
| `leggende` | scazzamurill, tesoro, gatta nera, masciara e i loro oggetti |
| `visioni [piazza\|specchio\|albero\|colle\|peso\|monti]` | sogni nella pelle del montone, scazzamurill sul petto, miraggio d'Albania |
| `porte` | cancelli che si aprono da una parte sola o alla caduta di un boss, lacrime perse in luoghi rifatti, lume nel frantoio |
| `calate` | scorciatoie che si aprono dal fondo (botole, porte, barche): chiuse da fuori, poi si va e si torna |
| `cariche` | ogni mossa nemica lascia il tempo di parare; foto della carica di forche e lance |
| `nodi` | dall'ingresso al boss non si saltano Mena, Cristalda, Dragut, il Carceriere, Piazza Castello e il castello delle Tremiti (senza schermo) |
| `pupi` | i tre paladini di legno, il puparo, l'occhio di Angelica, la Quarantana |
| `monte` | Monte Sant'Angelo: frecce che tornano, toro, spada dell'Arcangelo, pietre della grotta |
| `strummolo` | trottola: lancio, giro, richiamo, tiriteppola, tasti |
| `tremiti` | isole Tremiti: barca, chiesa, eremita, lancia, stormo e compagni di Diomede, premio, focara e ritorno |
| `musica` | un brano per luogo e per boss, secondo strato in combattimento |
| `zaino` | vesti, amuleti, aspetto, tempra, casse, bestiario, schede dello zaino |
| `mini <tipo,tipo>` | mini boss: risveglio, metà vita, ritirata, premio |
| `comandi` | tastiera, controller, tasti riassegnati, comandi doppi, menu |
| `varianti [zone]` | la stessa specie in un altro posto: nome, corpo, mosse in più |
| `pose` | nessun nemico con le braccia aperte, a qualunque distanza |
| `buchi [zone]` | pavimento sotto i piedi, terreno di fianco alle vie, ostacoli che si attraversano (senza schermo) |
| `muri [zone]` | il corpo non entra in muri, massi e colonne (senza schermo); li corregge `strumenti/ripara_muri.gd` |
| `quadri` | ogni quadro della campana e dei finali: niente muri davanti alla telecamera, rintocchi |
| `raggiungibili`, `percorsi` | oggetti, persone e focare si raggiungono a piedi (senza schermo) |
| `prestazioni [zone]` | millisecondi per fotogramma, da lanciare da sola |
