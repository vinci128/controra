# Piano della 3.1

Obiettivo: cambiare lama deve cambiare il modo di giocare; Calena e la Foresta Umbra devono avere una storia come le altre zone.

## Tappe
- [x] 1. Mosse diverse per ogni lama: in `pa` di `dati/gioco.json`, `l_<lama>` Colpi, `h_<lama>` Forte, `c_<lama>` attacco di corsa (senza, valgono `l`, `h` e `c` della normanna). Prova: `colpi`. Da giocare.
- [x] 2. Storia di Calena e della Foresta Umbra: `script/segni.gd` (ceri, campanaccio, frati in fila, gregge), dialoghi in `gente.gd`, posti in `segni` di `gioco.json`. Prova: `vicende`. Da giocare.
- [x] 2b. Mosse, portamento e passo diversi per ogni nemico, mini boss e boss (figure in `Mosse.FIG`, `stile` e `atk` in `et` di `gioco.json`); mappe senza buchi (prova `buchi`). Da giocare.
- [x] 2c. Il sogno: sedie solo sui paesi, pelle del montone (`visione.gd`), peso sul petto (`peso.gd`), miraggio (`aria.gd`). Prova: `visioni`. Da giocare.
- [x] 3. Varianti dei nemici: `varianti` di `gioco.json`, pezzi addosso in `Corpo.segno()`. Prova: `varianti`. Da giocare.
- [x] 4. Finale: lo scazzamurill è l'ultimo boss (`script/sogno.gd`, zona `sogno`), due scelte in `npc.finale`. Prove: `finale`, `boss scazzamurill`. Da giocare.
- [x] 4b. Croce direzionale (due lame, tre oggetti), filo tolto, oggetti e icone in 3D (`modelli.gd`, `icone.gd`), compenetrazioni (`ingombro()` in `costruttore.gd`). Da giocare.
- [x] 5. Scatti: il picco da 47 ms era la lettura delle zone in sottofondo appena partiti (ora si aspetta al buio, `Gioco._anticipa()`), quello da 67 ms la prima apertura del taccuino (ora 25, `Specchio.scalda()`). In combattimento il massimo misurato è 16,5 ms.
- [x] 6. Numero di versione, prove intere, pacchetti.

## Il finale: fonti e invenzioni
- **Vero**: lo scazzamurill è l'anima di un bambino morto senza battesimo, porta un berretto rosso e si siede sul petto di chi dorme (fonti in `idee.md`).
- **Inventato**: che tenga ferma lui la controra, che abbia parlato con Leucasia, la piazza sospesa, il nome dato con le lacrime d'ulivo, i due finali.
- Le scelte del campanaccio non cambiano ancora il finale.

## Equilibrio delle lame
Danno al secondo coi soli Colpi, dalle mosse in `gioco.json` (tra parentesi, prima): normanna 45 (45), scimitarra 42 (43), spadone 49 (56), fiocina 38 (38), ceppo 47 (55), Tarantata 44 (47), coltello 44 (41), Arcangelo 47 (49). Non conta gli effetti propri di ogni lama.

## Calena e la foresta: fonti e invenzioni
- **Vero**: Calena è sempre chiusa e apre solo l'8 settembre, quando i peschiciani ci vanno in processione ([FAI](https://fondoambiente.it/luoghi/abbazia-di-kalena)). Nella foresta passavano boscaioli, carbonai, pastori e briganti ([opuscolo](https://rgpbio.it/wp-content/uploads/2021/08/OPUSCOLO-FORESTA-UMBRA_Optimizer.pdf)).
- **Inventato**: Fra' Matteo, i tre ceri, Nunziata e i suoi dodici, il campanaccio rubato. Leggende proprie dei due luoghi ne abbiamo cercate e non ne abbiamo trovate.
- **Conseguenze**: dopo l'otto settembre a Calena non ci sono più frati nemici e la porta grande è aperta (`Gente.via()`, `Gente.otto()`). Col campanaccio a Nunziata spariscono i masnadieri, col pastore tornano le pecore. Le scelte restano in `npc.campanaccio` (2 pastore, 3 Nunziata), pronte per i finali.

## Dopo la 3.1
- Prove accorciate (2027-01-01). Il tempo se ne andava soprattutto in attese a vuoto: a prova finita il motore ogni tanto resta appeso alla chiusura (circa una volta su cinque, anche con l'audio vero) e si aspettava il limite. Ora `prova.sh` lo chiude un secondo dopo `FINE`. In più girano a fotogrammi fissi.
- Il blocco alla chiusura è del motore: il programma aspetta un suo thread interno. Può capitare anche uscendo dal gioco, a partita già salvata. Da rivedere con la prossima versione di Godot.
