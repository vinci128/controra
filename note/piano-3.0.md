# Piano della 3.0

Obiettivo: portare Controra a uno standard professionale, senza cambiare tema (il sogno), luoghi riconoscibili e voce delle leggende.

## Regole prese dalle ricerche
**Immagine**
- Prima le masse e i valori (chiaro e scuro), poi il dettaglio: se una scena non si legge in bianco e nero e in piccolo, si correggono i valori e non si aggiunge dettaglio. ([80.lv](https://80.lv/articles/creating-visual-interest-in-low-poly-artworks), [Gamespace](https://gamespace.com/all-articles/news/stylized-3d-renders-that-pop-a-practical-playbook-for-game-teams/), [Kill Knight](https://unity.com/en/blog/how-playside-studios-built-kill-knight-visual-identity))
- Un punto d'attenzione per ogni vista: la meta, una luce, un edificio.
- Giocatore e nemici sempre staccati dal fondo, per contrasto e non per tinta.
- Semplicità voluta: densità uguale ovunque, meno dettaglio lontano, niente misto di stili. ([Bugnet](https://bugnet.io/blog/low-poly-3d-a-style-guide-for-small-teams))

**Livelli**
- Una strada principale e deviazioni che tornano indietro con una scorciatoia; il premio è rivedere la focara. ([Game Developer](https://www.gamedeveloper.com/design/loopy-design-encourages-longer-play-sessions))
- Un punto di riferimento visibile da lontano in ogni zona. ([Understanding flow](https://medium.com/@wolfzzyy/understanding-flow-in-level-design-d1dbbbb7a9b9))
- Il rischio sta fuori strada, col premio in fondo. Mai un vicolo cieco vuoto.

**Combattimento**
- Ogni colpo si annuncia con posa, suono e luce insieme, e la stessa forma vuol dire sempre la stessa cosa. ([Telegraphing](https://gamedeveloper.com/design/enemy-attacks-and-telegraphing), [Readability in ARPGs](https://www.gamedeveloper.com/game-platforms/designing-for-difficulty-readability-in-arpgs))
- Un mini boss insegna una cosa sola, e il boss della zona la riprende.

**Gioco di ruolo**
- Scambi, non potenziamenti: ogni veste dà qualcosa e toglie qualcosa. Poche voci e chiare, niente muri di numeri. ([Game Wisdom](https://game-wisdom.com/?p=8499), [upgrade e scelte](https://gamedeveloper.com/design/upgrades-equipment-and-skill-trees), [i menu di God of War](https://www.tuni.fi/playlab/menu-madness-in-god-of-war))

## Tappe
- [x] 1. Equipaggiamento: vesti, mantelli, amuleti, tempra delle lame, quinta dote, aspetto del personaggio, zaino a schede col personaggio dal vivo, casse nel mondo.
- [x] 2. Taccuino: bestiario con modello dal vivo e note che si aprono combattendo, luoghi, boss.
- [x] 3. Mini boss. Sono otto: madre delle cavallette (Calena), carbonaio (Foresta Umbra), Carceriere (segrete), Dragut (Vieste), Rotari (monte), Nanni Orcu (masseria), Serpe (castello di Otranto), morto di Almissa (Tremiti).
- [x] 4. Mappe più grandi. Fatte due zone nuove, Calena all'aperto e Foresta Umbra, con due nemici nuovi e il tratturo che le collega. Dopo la prova dell'utente Vieste è stata rifatta da Google Maps (via la strada a pelo d'acqua, che faceva saltare Dragut) e Peschici allargata con porto, vicoli e Via le Ripe. Le segrete hanno la galleria della cisterna, che dal fondo riporta alla focara: si apre dal basso.
- [ ] 5. Immagine: misurato lo stacco delle figure in ogni zona, contorni di luce (`orlo` in `luci`), ombre aperte, lago fermo, Rotari dipinto. Manca il controllo finale con tutte le prove.
- [x] 5b. Dettaglio dei modelli in tutte le zone, sui personaggi, sulle armi e sugli oggetti comuni; materiali con grana da vicino. A 1600×900 sulla GTX 980 Ti la media sta fra 7 e 15 ms per fotogramma (prima circa 7-11, misurati solo in alcune zone).
- [ ] 6. Equilibrio, prove intere, note, pacchetti. L'utente gioca, poi decide su commit e release.

## Mini boss: fonti e invenzioni
- Serpe: [Torre del Serpe](https://travel.thewom.it/italia/puglia/leggenda-torre-del-serpe.html), il serpente che beveva l'olio della lanterna. Spostata nel cortile del castello di Otranto.
- Nanni Orcu e la Striara: [Massi della Vecchia](https://sigecweb.beniculturali.it/sigec/item/print/ICCD16297608), Salento. Che la specchia l'abbia fatta lui è inventato.
- Dragut: [sacco di Vieste, 15 luglio 1554](https://wikiwand.com/en/Sack_of_Vieste) e Chianca Amara.
- Morto di Almissa: corsari di Omiš, 1334, entrati nell'abbazia fingendo un funerale ([Tremiti](https://en.wikipedia.org/wiki/Tremiti_Islands)). Che il morto si alzi dalla bara non l'ho trovato nelle fonti lette.
- Rotari: la cosiddetta tomba di Rotari è un battistero.
- Carceriere: inventato.
- Per Peschici: [Sant'Elia e le cavallette](https://www.lonelyplanet.fr/poi/pouilles-promontoiredugarganopouillescg-chiesa-di-santelia).
- Madre delle cavallette: Sant'Elia (fonte qui sopra: una sola, e parla della fine del Cinquecento). La madre rimasta a terra è inventata.
- Carbonaio addormentato: inventato. Il mestiere è vero, la leggenda no: nella foresta ne abbiamo cercate e non ne abbiamo trovate.

## Zone nuove
- **Calena**: due chiese, chiostro, pozzo del 1561, dormitori, mura; la chiesa vecchia col tetto, divisa in due stanze e usata per gli attrezzi, la nuova a cielo aperto ([petizione](https://www.change.org/p/l-abbazia-di-kàlena-non-deve-morire), [FAI](https://fondoambiente.it/luoghi/abbazia-di-kalena), [Vieste](https://www.visitvieste.com/labbazia-di-kalena/)). Inventati: la pianta, l'aia, la cappella di Sant'Elia sul colle.
- **Foresta Umbra**: faggi alti, laghetto, carbonai, pastori e briganti ([opuscolo](https://rgpbio.it/wp-content/uploads/2021/08/OPUSCOLO-FORESTA-UMBRA_Optimizer.pdf), [italia.it](https://www.italia.it/it/puglia/foggia/foresta-umbra), [Parallelozero](https://parallelozero.com/?p=101913)). Inventati: la pianta, la grotta, il faggio grande cavo.
- Il tratturo dalla foresta scende a Calena: il cancello si apre solo arrivando dalla foresta.
- **Vieste**: pianta da Google Maps, a poco più di un terzo; vie, chiese, trabucco, Chianca, Piazzetta Petrone, castello, spiaggia e faro stanno nelle posizioni vere fra loro ([Wikivoyage](https://it.wikivoyage.org/wiki/Vieste), [centro storico](https://www.visitvieste.com/centro-storico-vieste/), [Touring](https://www.touringclub.it/destinazioni/vieste), [italia.it](https://www.italia.it/it/puglia/vieste)). Inventati: la porta di Dragut, il sentiero a tornanti sotto il castello, l'arco verso Calena, il disegno delle singole case. La spiaggia col Pizzomunno è quella di prima.
- **Cattedrale di Trani** (il Cavaliere, tra i trulli e la scogliera): facciata a ponente rialzata, doppia scala, portale di bronzo, rosone, campanile di 59 m su un arco a punta, transetto e tre absidi verso il mare, colonne a due a due, matronei, chiesa di sotto ([Wikipedia](https://it.wikipedia.org/wiki/Cattedrale_di_Trani), [italia.it](https://www.italia.it/it/puglia/cattedrale-trani), foto su [Commons](https://commons.wikimedia.org/wiki/Category:Cathedral_(Trani))). Inventati: il tetto sparito, la piazza chiusa dalle case, i due cancelli, la scala in mezzo alla navata, la porta sotto l'abside; misure ridotte e a occhio.
- Le case sulla falesia sopra il Pizzomunno sono inventate: prolungano il paese verso sud con lo stesso stile.
- **Peschici**: aggiunte da Google Maps porto, molo, Via Marina, Via Porta di Basso, Vico Storto e Via le Ripe ([castello](https://www.italia.it/it/puglia/peschici/musei/castello-di-peschici), [cosa vedere](https://travel.thewom.it/italia/puglia/peschici-cosa-vedere.html), [scheda ICCD](https://sigecweb.beniculturali.it/sigec/item/print/ICCD15414859)). Inventati: i tornanti di Via Marina e il cancello in cima, l'andamento preciso dei vicoli, lo spago della pagina su Via le Ripe. Da far controllare all'utente, che è di lì.
- **La cisterna del castello**: inventata, con la galleria che riporta dal cunicolo alla focara delle segrete.
