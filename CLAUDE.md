# Controra

Soulslike 3D low poly in una Puglia oscura, dal Gargano al Salento. Godot 4.8, solo GDScript. Panoramica dei file e licenze: @README.md

La versione Three.js (`../controra-threejs`) è archiviata: si consulta, non si modifica. Il suo README ha le fonti su luoghi e leggende e le licenze poetiche.

## Comandi
Godot non è nel PATH: si usa `strumenti/motore/godot` (fuori dal repo).

- Gioco: `./gioca.sh`. Editor: `./apri-editor.sh`.
- Prova veloce, senza finestra: `CONTRORA_DATI=<cartella temporanea> CONTRORA_PROVA=1 strumenti/motore/godot --headless --path . --quit-after 300`. Contano gli errori di script. Con `--quit-after` qualche avviso all'uscita su suoni ancora in uso è normale; chiudendo dal gioco (`Gioco.esci()`) non deve restare niente.
- Dopo aver aggiunto risorse o `class_name`: `strumenti/motore/godot --headless --path . --import`.
- Pacchetti Windows e Linux: `strumenti/esporta.sh`, risultato in `dist/`.
- Prove automatiche: `strumenti/prove/tutte.sh` (circa 12 minuti, meglio in sottofondo) o `strumenti/prove/prova.sh <nome> [variante]`. Elenco nel README. La serie intera solo dopo modifiche sostanziali e prima di una release; per il resto bastano quelle che riguardano la modifica, e per testi e numeri nessuna.

## Attenzione
- **Partita dell'utente**: sta in `~/.local/share/godot/app_userdata/Controra`. Nelle prove impostare sempre `CONTRORA_DATI` su un'altra cartella esistente. Non toccare nemmeno `~/.config/Controra`, la partita della versione Three.js.
- **Salvataggi compatibili**: un campo nuovo va in `Salva.nuova()`, così `Salva.aggiusta()` lo aggiunge alle partite vecchie. JSON restituisce float: gli interi vanno riconvertiti in `aggiusta()`. `items` e `seen` si riferiscono alle voci di `dati/gioco.json` per indice: aggiungere in fondo, non riordinare.
- **`strumenti/costruisci_mondo.gd` e `costruisci_spiaggia.gd` riscrivono le scene**, comprese le modifiche fatte a mano nell'editor. Lanciarli solo se richiesto. Richiedono la scheda video, quindi niente `--headless`.
- **Monte Sant'Angelo** nasce da `strumenti/costruisci_monte.gd`: la lista `forme()` dà insieme griglia, pavimenti e muretti. Riscrive solo `scene/zone/monte.tscn`, `dati/griglia_monte.bin` e `risorse/zone/monte_*`, quindi anche lì le modifiche fatte nell'editor si perdono.
- **Ulivi, trulli e Salento** nascono da `strumenti/costruisci_terra.gd` e `costruisci_salento.gd` (base comune: `costruttore.gd`), con la stessa regola: `forme()` dà griglia, pavimenti e muretti, e rilanciarli riscrive la scena. Servono la scheda video e poi `--import`. Non usare `costruisci_mondo.gd` per `terra` e `salento`: rimetterebbe le zone vecchie. Le griglie di prima, da cui viene la cattedrale, sono in `strumenti/origine/`.
- **Le Tremiti** nascono da `strumenti/costruisci_tremiti.gd`, con la stessa regola. Riscrive `scene/zone/tremiti.tscn`, `dati/griglia_tremiti.bin`, `risorse/zone/tremiti_*` e il mosaico (`risorse/mosaico_tremiti.res`, `materiali/mosaico_tremiti.tres`).
- **Calena e la Foresta Umbra** nascono da `strumenti/costruisci_calena.gd` e `costruisci_umbra.gd`, con la stessa regola. Le casse si scrivono in `strumenti/casse.py`, da rilanciare se cambia una griglia.
- **Vieste** nasce da `strumenti/costruisci_vieste.gd`, con la stessa regola di ulivi e Salento: `forme()` dà griglia, pavimenti e muretti. La spiaggia resta `scene/spiaggia.tscn` (falesia e case di quella scena sono spente: le rifa' lo script, `sopra_spiaggia()`), la sua griglia viene da `strumenti/origine/griglia_vieste.bin`. Non usare `costruisci_mondo.gd` per `vieste`. Alla spiaggia si passa solo da Piazza Castello: la porta (`porte`, voce con `mini`) si apre quando cade Dragut.
- **I vicoli nuovi di Peschici** (porto e molo, Via Marina, Via Porta di Basso, Vico Storto, Via le Ripe, Piazza del Popolo col Purgatorio, Via Castello, Arco Zaffarano, Vico Bello, Vico Stella) e la scalinata nascono da `strumenti/costruisci_borgo.gd`: `scene/zone/borgo.tscn`, caricata insieme a Peschici. Riscrive `dati/griglia_peschici.bin` e apre i varchi in `risorse/zone/peschici_*`, sempre a partire dagli originali in `strumenti/origine/`. **Le altezze di Peschici** stanno in `LIV` e `dislivello()`: la Chiesa Madre è il punto più alto (27), poi il Purgatorio (25) e il castello (22). Lo script sposta le mesh vecchie (case intere, terra e gradini piegati), la griglia, l'erba e, in `peschici.tscn`, solo le quote dei nodi elencati in `SCENA`. Le quote di focare e telecamere della piazza, in `gioco.json` e `sogno.gd`, vanno cambiate a mano. La scalinata dal porto al castello (`scalinata()`, nodi in `NODI`) e Piazza del Popolo (`purgatorio()`, `piazza()`) sono rifatte dallo script: della strada vecchia resta solo quello che dice `resta()`. La facciata del Purgatorio viene dalle foto: vela e orologio stanno a destra.
- **Le uscite di zona** sono `uscita()` in `costruttore.gd`: cancelletto, cartello e sentiero che prosegue (`prosegui()`, dopo `terreno()`). Va chiamata prima di `ripari()`. Un confine senza niente di visibile è un muro invisibile: `riparo()` deve restituire `{}` solo dove c'è già un muro.
- **La cisterna sotto il castello** nasce da `strumenti/costruisci_cisterna.gd`: `scene/zone/cisterna.tscn`, caricata insieme alle segrete. Riscrive `dati/griglia_segrete.bin` e apre due brecce in `segrete_mondo_m1_m25`, `_m24` e `_m23`, sempre a partire dagli originali in `strumenti/origine/`. Lo stesso script fa la casa della Baborca (x da -51 a -39): ci si arriva solo dalle due scale, quindi niente `items` o `gente` di `gioco.json` lì dentro. Storia e cose che si muovono sono in `script/baborca.gd`, stato in `npc` (`cesta`, `bab_*`, `baborca`, `coda`).
- **Uria** (sotto il lago di Varano) nasce da `strumenti/costruisci_uria.gd`, con la stessa regola di Calena e Umbra. Il pelo dell'acqua è a quota zero (`materiali/mare_uria.tres`, `shader/pelo.gdshader`); `script/uria.gd` cambia l'aria quando lo passa la telecamera, coi valori `fuori` di `luci.uria`. Il cancello del re (porta 20, `porte` con `campane`) lo aprono le tre campane, stato in `npc.uria_0..2`. Ci si arriva dalla baia di Peschici (`cunicoli()` in `cose.gd`).
- **Rosetta e Fiordaliso**: `script/fiordaliso.gd` e `capretto.gd`, stato in `npc.fiordaliso` (0-4). Le fonti sono `acque` di `gioco.json`, i loro effetti passano da `Robe.bevuta`. Un mini boss con `se` compare solo quando quella voce di `npc` vale 2.
- **L'equilibrio**: i boss con `cresce` in `et` salgono con i boss già caduti (`Nemico.passo()`). Nella partita più dura `scambi` di `gioco.json` mette nelle zone gente di altri posti (`Gioco.altro()`), e valgono le mosse con `ng`. Il bagno delle lame è in `bagni`, scelto in `S.bagni`.
- **Chi si è aiutato** è in `aiuti` di `gioco.json` (voce di `npc` e valori che contano): chiama nell'ultimo combattimento e scende in piazza nel finale (`script/sogno.gd`). Con `sogno` è una leggenda: saluta dalla piazza sospesa e svanisce; senza, è gente vera e arriva a Largo Chiesa Madre. Una storia nuova con una scelta va aggiunta lì.
- **Coerenza**: è sempre l'una del pomeriggio, quindi niente «stanotte» o «stamattina» nei dialoghi. Chi aspetta le due deve avere una battuta per quando `Sogno.suonata()` (lo controlla la prova `voci`). Il protagonista è il tredicesimo della banda di Nunziata: dormiva alla grotta e doveva darle il cambio.
- **Il finale ha un segreto**: il repo è pubblico, quindi qui non si scrive qual è (sta nella memoria di lavoro, fuori dal repo). Si scopre solo dopo l'ultimo combattimento: niente che lo anticipi in dialoghi, bestiario, note di versione, pagina del gioco, video e messaggi di commit.
- **Il trullo di Cataldo** (Largo Martellotta) lo disegna `script/segni.gd` secondo `npc.serraglia` (1 in tasca, 2 a Cataldo, 3 all'esattore); nella griglia è il `buco_t` in `forme()` di `costruisci_terra.gd`.
- **Le case** di Vieste e Otranto sono `casa_piana()` e `casa_giro()` in `costruttore.gd`: infissi, balconi, tetti e cornicioni si cambiano lì, poi si rilanciano le due zone. I dettagli vanno nei pezzi `sfondo`, senza collisioni; quelli minuti e numerosi (coppi, lastre, corteccia) in `fino`, senza ombra e invisibili oltre 80 m. Le case vecchie di Peschici le veste `rifinisci()` in `costruisci_borgo.gd`: cornici e gronde stanno in `borgo.tscn`.
- **I corpi** sono in `script/corpo.gd`: `testa()`, `arto()`, `sartoria()` (colletti, bottoni, cinture, suole) valgono per tutti; `Geo.fine` raddoppia gli anelli dei tubi.
- **La Cattedrale di Trani** (il Cavaliere) sta in `costruisci_terra.gd`, funzioni `trani()`, `transetto()` e `campanile()`: navata a 3,6 m (`HN`), chiesa di sotto a quota zero. Dal mondo di prima restano la piazza e la scogliera (`resta()`).
- **Il portamento dei nemici** è `stile` in `et` di `gioco.json`: `fermo` e `passi` (clip), `tieni` (busto), `onda`, `scatti`, `modo` (dritto, largo, scherma). Una specie nuova deve avere figure e portamento suoi.
- **La collina di Peschici** è stata corretta da `strumenti/ripara_prato.gd`: va rilanciato se si rifanno le risorse `peschici_mondo_*`.
- **I cancelli** che si aprono da una parte sola sono in `porte` di `gioco.json`: `g` è il numero scritto nella griglia (da 8 in su), quelli aperti stanno in `S.porte`. Con `mini` o `boss` li apre solo la caduta di quel nemico.
- **Le luci** di ogni zona stanno in `luci` di `gioco.json` e le applica `script/aria.gd`: i valori nelle scene non contano.
- **Il terreno percorribile non viene dalle mesh**: sta in `dati/griglia_*.bin` (distanza dal bordo, cancello, quota). Spostare la geometria in una scena non cambia dove si cammina.
- **Le musiche** (`suoni/musica_*.ogg`) nascono da `strumenti/musica.py`: si cambia lì e si rende di nuovo il brano (`python3 strumenti/musica.py <nome>`, poi `--import`). I due strati di un brano devono restare lunghi uguali. Solo melodie tradizionali, con la fonte in `note/musiche.md`; garganiche sul Gargano.
- **Le visioni** (i sogni nella pelle del montone) usano le zone che ci sono già: `visioni` e `visione_luce` in `gioco.json`, `script/visione.gd`. Il mondo è allo specchio (`shader/visione.gdshader`), quindi comandi e punti sullo schermo si girano: usare `Gioco.su_schermo()`, non `cam.unproject_position()`.
- **Le varianti** dei nemici sono in `varianti` di `gioco.json`, chiave `specie@zona`: `col` e `cambi` (colori), `segno` (pezzo in `Corpo.segno()`), `num`, `piu`/`togli` (mosse). `e.tipo` resta quello della specie, quindi taccuino e salvataggi non cambiano; i capi non hanno varianti.
- **Il finale** è in `script/sogno.gd`: dopo Leucasia si dorme da Mena e si va nella zona `sogno`, che nasce da `strumenti/costruisci_sogno.gd` (stessa regola: rilanciarlo riscrive la scena) e non ha focare. `npc.finale` 1 nome, 2 restare. Il boss cambia taglia con `taglie` e `portata` in `et`.
- **Oggetti da raccogliere e icone** sono modelli di `script/modelli.gd`; `script/icone.gd` li fotografa all'avvio. Un oggetto nuovo va aggiunto lì.
- **`arco()` scende di 2 m sotto la sua base**: se poggia su colonne o sta davanti a una porta va passato `piede` a 0, altrimenti il piede resta appeso nel varco.
- **Barche, anfore, carretti, pozzi**: i costruttori stampano `TOCCA ...` (`ingombro()` in `costruttore.gd`) quando tagliano un muretto o si toccano: va risolto.
- **Android** (di prova, non pubblicato): `strumenti/motore/android/apk.sh` crea l'APK. Gli shader hanno un ramo `RENDERER_MOBILE`, con poche letture di texture e senza copia dello schermo; nel cielo niente `TIME`, o la luce d'ambiente si rifà a ogni fotogramma (35 ms). I tagli a ombre e dettagli sono in `_telefono()` di `gioco.gd`, i comandi touch in `script/tocco.gd`. Sul PC si vede con `CONTRORA_TOCCO=1` e `--rendering-method mobile`.
- **La versione** si cambia in `project.godot`, `export_presets.cfg` e `strumenti/leggimi-*.txt`, con le novità in `note/<versione>.md`: `strumenti/esporta.sh` si ferma se i numeri non coincidono.

## Codice
- Nomi, commenti, testi e messaggi di commit in italiano.
- Stile compatto: tabulazioni, più istruzioni per riga con `;`, tipi dedotti con `:=`, commenti brevi. Seguirlo, senza riformattare il codice esistente.
- Numeri, mosse, nemici, oggetti e testi vanno in `dati/gioco.json`, non negli script.
- La logica gira a 120 passi al secondo, il disegno alla frequenza dello schermo.
- `Gioco` (`script/gioco.gd`) tiene lo stato: `P` giocatore, `E` nemici, `S` partita, `Z` scena della zona, `T` terreno, `modo` schermata. Gli altri oggetti lo raggiungono con `g`.

## Contenuti
- Il tema è il **sogno**: la campana non ha suonato le due, tutti dormono, e le leggende sono ciò che sognano. I burattini sono solo estetica (legno, stoffa, cartapesta): i fili li hanno solo i pupi di Canosa (`PUPI` in `script/aria.gd`).
- Low poly curato. Luoghi riconoscibili: Peschici soprattutto, dove gli errori si notano subito. Basarsi su foto e fonti e dichiarare le parti inventate.
- Lore dalle leggende pugliesi, musica dal repertorio popolare.

## Pubblicazione
L'utente gioca una versione prima di decidere. Niente push né release senza un suo sì esplicito. Un tag `v*` pubblica la release da solo (GitHub Actions): non crearlo né caricarlo senza quel sì.
