class_name Gente
# Chi e' rimasto sveglio: quando c'e', cosa dice, cosa regala. C e' l'oggetto Cose
static func passi(C,id:String)->int: return C.S().npc.get(id,0)
static func avanza(C,id:String,n:int): C.S().npc[id]=maxi(passi(C,id),n)
static func c_e(C,id:String)->bool:
	match id:
		"mena2": return passi(C,"mena")>0
		"cristalda": return not C.S().boss.get("pizzomunno",false)
		"cristalda2": return C.S().boss.get("pizzomunno",false)
		"masciara": return passi(C,"masciara")>0 or C.g.ha("masciaro")
		"campanaro2": return passi(C,"campanaro")>1
		"rosetta","fiordaliso": return passi(C,"fiordaliso")>2
	return true
# avanza la storia di una persona e consegna il suo regalo
static func dono(C,id:String,n:int,k:="",q:=1,t:=""):
	avanza(C,id,n)
	if k=="oil": C.fiasca()
	elif k=="tears": C.lacrime(q)
	elif k: C.dai(k,q)
	if t: C.g.msg(t)
static func compra(C,k:String,p:int):
	if C.S().tears<p: return
	C.S().tears-=p
	if k=="oil": avanza(C,"ampolla",1); C.fiasca()
	else: C.dai(k)
	C.g.sfx("pick"); C.g.salva(); C.g.M.dialogo({n="Donato, pescatore",r=["L'ultima buona. Non farla cadere." if k=="oil" else "Affare fatto."],s=baratto.bind(C),resta=1})
static func baratto(C)->Array:
	var L:=[]
	for q in [["frisella",90],["pepe",120],["sale",120]]: L.append(["%s, %d lacrime"%[C.D.usi[q[0]].n,q[1]],func(): compra(C,q[0],q[1]),C.S().tears<q[1]])
	if passi(C,"ampolla")==0: L.append(["Ampolla d'olio, 500 lacrime",func(): compra(C,"oil",500),C.S().tears<500])
	return L
static func anello(C,t:String): avanza(C,"cristalda",2); C.g.M.dialogo({n="Cristalda",r=[t],f=C.trova.bind("anello")})
static func forse(C): avanza(C,"cristalda",1); C.g.M.dialogo({n="Cristalda",r=["Nemmeno il mare promette. Però torna."]})
static func ungi(C):
	C.S().oil-=1; C.g.P.oil=mini(C.g.P.oil,C.S().oil); avanza(C,"masciara",2); C.g.M.dialogo({n="La masciara",r=["Sop'a spine e ssop'a saremìinde, m'àgghi'acchìa a Millevìinde.","Ecco. Adesso è olio masciaro. Non farti venire voglia di buttarti da un muro: a te non cresce il pelo."],f=C.trova.bind("masciaro")})
static func non_ungere(C): C.g.M.dialogo({n="La masciara",r=["Allora tienilo. Io non ho fretta: ho solo questo sole."]})
# il campanaccio della guida: 1 in tasca, 2 al pastore, 3 a Nunziata
static func campanaccio(C)->int: return passi(C,"campanaccio")
static func ceri(C)->int: return C.D.segni.filter(func(q): return q.k=="cero" and passi(C,q.id)>0).size()
static func rendi(C,a:int): # a chi lo si da', la foresta cambia
	avanza(C,"campanaccio",a); C.saluta(); C.g.sfx("bell",.62,-2); C.g.quando_libero(.2,vicenda.bind(C,"gregge" if a==2 else "banda",g_amuleto.bind(C,"guida" if a==2 else "cartuccia")))
# la serraglia del trullo: 1 in tasca, 2 a mastro Cataldo, 3 all'esattore del Conte
static func chiudi_conto(C,a:int):
	avanza(C,"serraglia",a); C.saluta(); C.g.sfx("grind",.6); C.g.quando_libero(.2,vicenda.bind(C,"trullo" if a==2 else "macerie",g_amuleto.bind(C,"chiancarella" if a==2 else "bolletta")))
static func vicenda(C,id:String,f:Callable): C.g.popola(); C.g.scena(id,f) # il luogo cambia prima della scena, cosi' la scena lo mostra
static func g_amuleto(C,id:String): # nella partita piu' dura l'amuleto c'e' gia': restano le lacrime
	if C.S().robe.has(id): C.lacrime(500)
	else: C.veste(id)
static func dopo_otto(C): C.g.hud.banner("Otto settembre",4); C.g.msg("I frati di Calena si sono messi in fila. Fra' Matteo, al pozzo, ha lasciato la corda.",7); C.g.salva()
static func otto(S)->bool: return Terreno.gioco().segni.all(func(q): return q.k!="cero" or S.npc.get(q.id,0)>0)
# chi non si trova piu' addosso: i frati dopo l'otto settembre, i masnadieri svegliati
static func via(S,tipo:String,z:float)->bool:
	return tipo=="frate" and z>3500 and z<4100 and otto(S) or tipo=="masnadiero" and (z>4100 and S.npc.get("campanaccio",0)==3 or z<400 and S.npc.get("serraglia",0)==3)
# r = battute, f = cosa succede alla fine, s = scelte, resta = ci si puo' fermare a barattare
static func dice(C,id:String)->Dictionary:
	var B=C.S().boss; var p:=passi(C,id); var D:=func(a,n,k="",q=1,t=""): return func(): dono(C,a,n,k,q,t)
	match id:
		"mena":
			if p==0: return {r=["Uno sveglio! Io la controra non la dormo più, da sette anni. Dicevano che a quest'ora gira il diavolo. Io l'ho aspettato tante volte, e non è mai venuto.","Da quando il sole si è fermato dormono tutti, e quello che sognano se ne va in giro. Su al Recinto Baronale una ragazza di pietra chiama suo padre. Non è cattiva. È che nessuno è tornato a prenderla.","Tieni, figlio di mamma tua: due friselle. Bagnale, e ti rimetti in piedi.","E questa è la chiave del Recinto Baronale. Il cancello l'ho chiuso io, perché nessuno ci entrasse senza sapere chi c'è dentro. Adesso lo sai. Sta sotto il castello, in fondo alla piazza."],f=func(): dono(C,"mena",1,"frisella",2,"Due friselle."); C.trova("recinto")}
			if passi(C,"rete")==2: return rete(C)
			if Sogno.suonata(C.S()): return {r=["Hai sentito? Una, due. Le ho contate con le dita. Mi sono affacciata, e non si è affacciato nessun altro.","La risata, quella, la conosco. Sette anni fa, su questa sedia, trovai un fagotto. L'avevano lasciato all'una, quando non sente nessuno, e io mi svegliai alle due. L'acqua non serviva più. Gli misi uno zucchetto rosso, per non lasciarlo senza niente.","Da allora la controra non la dormo, e lui mi sposta le sedie. È lui che li tiene giù, seduto sul petto, uno per uno. Pesa quanto pesava allora: per questo nessuno si è accorto.","Da sveglio non lo trovi. Siediti qui, al posto mio, e chiudi gli occhi. Io guardo la strada."] if passi(C,"sogno")<1 else ["Ti sei agitato nel sonno. Hai detto: un'altra volta. Siediti, figlio, la sedia è ancora calda."],s=func(): return [["Siediti e chiudi gli occhi.",C.g.so.dormi],["Non ancora.",C.saluta]]}
			if not B.get("dama") and not C.g.ha("recinto"): return {r=["Aspetta, figlio, che mi dimenticavo. Il cancello del Recinto Baronale è chiuso, e la chiave ce l'ho io.","Tieni. L'ho chiuso perché nessuno ci entrasse senza sapere chi c'è dentro. Tu lo sai."],f=func(): C.trova("recinto")}
			if passi(C,"coda")==1: return {r=["Figlio... che tieni in fronte? No, non toccarla. È una coda d'asino.","Sei stato dalla Baborca, e le hai risposto male. Mia nonna ci mandava i superbi apposta. Torna giù alla cisterna, falle la casa, e chiedi scusa."]}
			if passi(C,"folletto")==1: return {r=["Te l'ha fatta, eh? È lo scazzamurill, il folletto. Una creatura morta prima del battesimo: né di qua né di là. A me sposta le sedie da sette anni, e io gliele lascio spostare. Lo so io perché.","Corrigli dietro, che è quello che vuole. Ogni volta riparte più piano. Prendigli lo zucchetto rosso e ti dà retta."]}
			if p==1: return {r=["Guarda in su. Quella con la paglia nuova è di Carmela. Quella zoppa è di mastro Nicola, che diceva sempre: domani l'aggiusto.","Stavano davanti alle porte, per il fresco della sera. Una sedia è il posto di uno, nella strada. Se quello dorme e non torna, non la tiene giù nessuno.","La mia è qui, vedi? È ancora per terra. Finché mi ci siedo io."],f=func(): avanza(C,"mena",2)}
			if B.get("dama"): return {r=["Si è zittita. Stanotte, se fosse notte, dormirebbe pure lei.","La strada buona adesso passa sotto terra, fino a Calena, e poi per la costa a Vieste. A mio cugino Donato, se è ancora al porto, digli che gli devo una rete."],f=func(): avanza(C,"rete",1)}
			return {r=["Quando vedi il bagliore rosso non fare l'eroe: o pari giusto giusto, o ti togli di mezzo.","Li senti, dal mare? Non sono neonati. Sono le berte delle Tremiti: piangono il loro re da tremila anni. Ci si va in barca, ma il remo l'ha preso il gigante di Vieste."]}
		"mena2":
			if passi(C,"rete")==2: return rete(C)
			if p>0 and Sogno.suonata(C.S()): return {r=["Le due sono suonate, e il sole è ancora lì. Torna su, figlio, a Largo Chiesa Madre. Una sedia a terra c'è ancora, ed è la mia."]}
			if p==0: return {r=["Mi hai seguita, o ti ho seguito io? Ho preso la via vecchia, quella delle greggi. Alla mia età si cammina piano ma non ci si ferma.","Volevo vedere il sole che nasce, prima che chiunque altro. Non nasce. Allora aspetto.","Prendi quest'olio. È dell'anno buono, prima che si seccasse tutto."],f=D.call("mena2",1,"oil",1,"Un'ampolla d'olio in più.")}
			return {r=["Se arrivi fino a Leuca e senti cantare, non rispondere. Mia nonna diceva così, e mia nonna è morta vecchia."]}
		"donato":
			if p==0: return {r=["Fermo lì! ... Ah, ma tu sudi. I morti non sudano. Benvenuto a Vieste.","I marinai sono diventati di pietra uno dopo l'altro, da quando le sirene sono salite in paese. Cercano lei, Cristalda. Se l'erano portata a fondo con le catene, e lei le ha sciolte.","Lacrime d'ulivo ne hai? Io ho ancora qualcosa in barca. Facciamo a cambio."],f=D.call("donato",1),s=baratto.bind(C),resta=1}
			if passi(C,"rete")==1: return {r=["Ti manda Mena? Una rete, dice. Quella era bucata: gliel'avevo data perché la buttasse, e lei me l'ha tenuta quarant'anni da rammendare.","Dille che siamo pari. Anzi no, dille che la rivoglio: così deve scendere a portarmela."],f=func(): avanza(C,"rete",2),s=baratto.bind(C),resta=1}
			if Sogno.suonata(C.S()): return {r=["Due colpi, da sud. Li ho contati sulle dita, e poi ho guardato l'ombra dello scoglio. Ferma.","Una campana che suona e non sveglia nessuno non è rotta. È che qualcuno tiene le orecchie agli altri."],s=baratto.bind(C),resta=1}
			if B.get("diomede"): return {r=["Sei tornato dalle Tremiti! Da noi si dice che là dorme un re, e che chi lo sveglia non torna.","Le berte non piangono più. Quarant'anni che le sento, e adesso il silenzio non mi fa dormire. Meglio così."],s=baratto.bind(C),resta=1}
			return {r=["Ho visto la schiuma arrivare fino ai piedi dello scoglio e fermarsi lì. In quarant'anni di mare, mai vista. Il remo ce l'hai tu, adesso. Sulla spiaggia dello scoglio c'è un gozzo: va alle Tremiti, dove piangono gli uccelli." if B.get("pizzomunno") else "Lui sta in fondo alla spiaggia, sotto il castello. Aspetta. Aspetta da prima di mio nonno."],s=baratto.bind(C),resta=1}
		"eremita":
			if B.get("diomede"): return {r=["Senti? Non piangono più. Tremila anni di pianto, e adesso dormono sull'erba come galline.","L'oro della tomba lascialo dov'è. Con quello ci hanno fatto una chiesa, e guarda quanta gente è venuta a prendersela."],f=D.call("eremita",2,"tears",600) if p<2 else Callable()}
			if p==0: return {r=["Non gridare. Qui gridano già loro, tutta la notte. Tutto il giorno, volevo dire. È uguale.","Le berte erano i soldati di Diomede. Quando è morto si sono messe a piangere, e una dea le ha fatte uccelli perché non smettessero. Con i forestieri sono feroci. I Greci li lasciano passare.","Tu greco non sei. Tieni il sale: brucia, ma chiude."],f=D.call("eremita",1,"sale",2)}
			return {r=["La tomba è in fondo al pianoro, dove finisce l'isola. La Madonna mi mandò a scavare lì, e trovai ossa grandi e una corona. Non dovevo svegliarlo."]}
		"cristalda":
			if p==0: return {r=["Non sono come loro. Guarda i polsi: il segno delle catene è mio.","Una notte ogni cento anni potevo risalire e trovarlo di nuovo uomo. Una notte sola. Ma il sole si è fermato, e la notte non viene.","Aspetta da così tanto che ha dimenticato il mio viso. Colpirà chiunque scenda sulla spiaggia, anche me."],s=func(): return [["Gli dirò che sei qui.",func(): anello(C,"Allora portagli questo. È l'anello che ho spezzato. Se resta qualcosa di lui, lo riconoscerà.")],["Non posso prometterti niente.",func(): forse(C)]]}
			if p==1: return {r=["Hai cambiato idea?"],s=func(): return [["Gli dirò che sei qui.",func(): anello(C,"Allora portagli questo. È l'anello che ho spezzato.")],["No.",C.saluta]]}
			return {r=["La spiaggia è sotto il castello. Fagli abbassare il remo, non spezzarlo."]}
		"cristalda2":
			if p==0: return {r=["Ha guardato l'anello, e poi me. Ha detto il mio nome. Uno solo, ma giusto.","Adesso è di nuovo pietra, e io resto qui, all'asciutto. Prima aspettavo in catene, adesso aspetto seduta. È già un'altra cosa.","Quella che canta a Leuca la sentivo dal fondo. Anche lei amava qualcuno che non si è voltato. Prendi le mie lacrime: sono di mare, ma valgono."] if C.g.ha("anello") else ["Sono arrivata tardi. Era già pietra.","Ma dormiva, capisci? Per la prima volta dormiva. Prendi, e va' verso sud. Quella che canta a Leuca aspetta come me, ma nessuno le ha mai risposto."],f=D.call("cristalda2",1,"tears",600 if C.g.ha("anello") else 250)}
			if Sogno.suonata(C.S()): return {r=["Le ho sentite, le due. Sott'acqua ho imparato ad ascoltare. Ma la sera non viene.","C'è qualcuno che la tiene, e non è il mare. Il mare, prima o poi, lascia."]}
			return {r=["Quando suoneranno le due verrà anche la sera. E poi, un giorno, la notte dei cento anni."]}
		"campanaro":
			if p<2 and C.g.ha("corda"): return {r=["Fammi vedere. ... È la mia. L'ho tirata per trent'anni, la conosco dai nodi.","Tagliata di netto, e sa di sale. Allora è vero: il batacchio l'ha preso il mare. L'ha preso lei, a Leuca, per farlo suonare quando vuole.","Senza batacchio una campana è un secchio. Portamelo laggiù, e io la suono. Intanto prendi la mia fiasca."],f=D.call("campanaro",2,"oil",1,"Un'ampolla d'olio in più.")}
			if p==0: return {r=["Non guardarmi così. Lo so che è colpa mia.","Dormono tutti, e aspettano me. Ero salito per suonare le due. Ho tirato la corda e mi è rimasta in mano, leggera leggera. Il resto era sparito, col batacchio.","L'ho buttata via qui tra gli ulivi, per la vergogna. Se la ritrovi, almeno capiamo chi l'ha tagliata."],f=D.call("campanaro",1)}
			return {r=["La corda dev'essere tra gli ulivi, da qualche parte. Cerca la luce azzurra." if p<2 else "Ci vediamo dove finisce la terra. Io cammino piano, tu fatti largo."]}
		"campanaro2":
			if Sogno.suonata(C.S()): return {r=["L'ho suonata. Tutt'e due i colpi, puliti. Trent'anni che lo faccio, e una campana così non l'avevo mai sentita.","Non si è svegliato nessuno. Allora non era la campana. C'è qualcuno che li tiene."]}
			if p: return {r=["Ho già le mani sulla corda. Vai."]}
			return {r=["Sono arrivato. La campana del santuario è lì, muta come le altre.","La senti? Canta piano, adesso. Quando pianta il batacchio a terra, il suono ti corre incontro: buttatici attraverso. E se scompare, non restare fermo: guarda dove hai i piedi.","Riprendiglielo. Alle due ci penso io."],f=D.call("campanaro2",1,"sale",2,"Due manciate di sale grosso.")}
		"baborca": return C.bab.dice()
		"cataldo":
			var h:=passi(C,"serraglia")
			if h==3: return {r=["L'hai data a lui. Non dico niente. Ho raccolto le pietre, che quelle servono sempre.","Domani, se viene domani, ricomincio. Io so fare solo questo."]}
			if h==2: return {r=["Senti che fresco, dentro. È la prima volta che arrivo in cima.","Se viene l'esattore gli dico: butta giù tu, se ci riesci. Le pietre sono tue quanto mie."],f=D.call("cataldo",2,"frisella",2,"Due friselle, tenute al fresco.") if p<2 else Callable()}
			if h==1: return {r=["Fammi vedere. È lei. È la serraglia mia, c'è ancora la croce che le ho fatto.","Dammela, e finisco. Poi venga chi vuole a contare le case."],s=func(): return [["Tieni. Chiudi il tetto.",chiudi_conto.bind(C,2)],["Ci devo pensare.",C.saluta]]}
			if p==0: return {r=["Non ti appoggiare, che non è finito. Non finisce mai.","Il Conte ci ha fatto fare le case senza calce, pietra sopra pietra. Una casa paga la tassa al re, un mucchio di pietre no. Quando arriva l'ispezione si butta giù tutto, e quando se ne va si ricomincia.","Io dormo, e in sogno l'ispezione arriva ogni pomeriggio. Arrivo all'ultimo filare e sento il cavallo. Così la serraglia, la pietra che tiene tutte le altre, l'ho nascosta. Sta sotto terra, al frantoio della masseria. Ma se scendo io, chi guarda la strada?"],f=D.call("cataldo",1)}
			return {r=["Al frantoio, sotto la masseria. È una pietra tonda con una croce di calce. Senza quella, il tetto cade appena ti volti."]}
		"esattore":
			var h:=passi(C,"serraglia")
			if h==2: return {r=["Case ad Alberobello? No. Ho controllato, c'era scritto: pietre.","Poi ne ho vista una col fumo. L'ho segnata, e la penna non scriveva. Hai idea di che cosa vuol dire, per uno come me?"]}
			if h==3: return {r=["Conto chiuso. Nessuna casa, nessuna tassa, nessuna persona.","Le guardie le ho mandate a dormire. Io no: devo ricontare."]}
			if h==1: return {r=["Ah. Quella è una serraglia. Dove c'è una serraglia c'è un tetto, e dove c'è un tetto c'è il re che aspetta.","Dalla a me, e il conto torna. Ti pago bene, e le guardie del Conte non ti daranno più fastidio. Il vecchio? Ricomincerà, ricomincia sempre."],s=func(): return [["Prendila. Chiudi il conto.",chiudi_conto.bind(C,3)],["Ci devo pensare.",C.saluta]]}
			return {r=["Nome? Non importa. Case possedute? Nessuna, bravo. È la risposta giusta.","Sono mandato a contare le case di Alberobello. Il Conte giura che non ce ne sono. Io le vedo, le conto, e quando torno sono sassi. Trecento anni che non mi torna il conto.","Mi basterebbe una prova. Una pietra sola, purché sia quella giusta."],f=D.call("esattore",1) if p==0 else Callable()}
		"nunzia":
			if B.get("tauro"): return {r=["Ha smesso di muggire. Lo senti? Si sentono solo le rane.","Il mio non torna, lo so. Il filo è arrivato dove è arrivato. Però adesso là sotto dormono, e prima affogavano da capo, ogni volta.","Il gomitolo tienilo. Io ne comincio un altro: con l'acqua non si sa mai."],f=D.call("nunzia",2,"tears",400) if p<2 else Callable()}
			if p==0: return {r=["Piano, che perdo il conto dei giri. Sono l'unica che l'acqua non si è presa. Stavo filando.","Là sotto c'era Uria. Ricca, grande, e cattiva come il suo re. Una notte il cielo si è aperto, e la mattina c'era il lago. Io ho tirato il gomitolo addosso all'acqua, e l'acqua si è fermata qui, davanti alla porta.","Ma il gomitolo è ancora giù, e il re sogna che piove. E ogni volta che lo sogna, l'acqua sale di un dito. Segui il filo: non ti perdi.","Il cancello suo si apre con le campane. Sono tre: una in piazza, una al Bagno, una fra le canne. Nelle notti di luna le suonano i pesci, ma ai pesci non risponde nessuno."],f=D.call("nunzia",1,"frisella",2,"Due friselle, asciutte.")}
			return {r=["Il filo va alla piazza, e dalla piazza a ogni campana. Poi al cancello.","Se fra le canne senti muggire e non è un bue, è il prelato. Vendeva il posto in paradiso, e adesso non trova la strada."]}
		"rosetta":
			if passi(C,"fiordaliso")==3: return {r=["Là dentro non è buio come si pensa. Dopo un poco si vede. Ho visto barche, ancore, un campanile. Ho contato i colpi del cuore, del suo e dei miei.","Sono nati lì, tutti e due. Non hanno ancora visto il sole, e il primo che vedono è questo. Gli dirò che di solito è meglio.","Lui ti ha portato, o tu hai portato lui? Tieni. In quella pancia c'era di tutto, e a me non serve."],f=D.call("fiordaliso",4,"tears",600)}
			return {r=["Aspetto che torni la sera. Poi li porto a casa, tutti e tre."]}
		"fiordaliso": return {r=["Ho ancora voglia d'erba, ma passa.","Se trovi una fonte col cartello, leggilo. Poi fai come ti pare: io ho fatto così."]}
		"masciara":
			if C.g.ha("masciaro") and Sogno.suonata(C.S()): return {r=["Le due sono passate, e la luna non si è mossa. Allora non è la campana: è uno che sta seduto sopra a tutti.","Da svegli non si vede, quello. Una volta bisognava sedersi al posto giusto, e chiudere gli occhi."]}
			if C.g.ha("masciaro"): return {r=["Quando suonano le due, alza gli occhi. Se una gatta passa davanti alla luna, sono io che torno a Benevento."]}
			var pa:=func(): return [["Prendi un'ampolla, e ungi le altre.",ungi.bind(C)],["L'olio mi serve.",non_ungere.bind(C)]]
			if p>1: return {r=["Allora, quest'olio? Un'ampolla a me, e le altre te le ungo."],s=pa}
			var viste:=passi(C,"gatta_peschici")+passi(C,"gatta_vieste")
			return {r=["Ti guardo da Peschici. A Vieste ti sei accorto di me e sono dovuta scappare. Pochi guardano le gatte. Pochissimi le accarezzano." if viste>1 else "Una gatta nera non si accarezza, lo sanno anche i bambini. Tu l'hai fatto lo stesso.","Di notte ci ungevamo e ci buttavamo nel vuoto, sopra le spine e sopra i sarmenti, fino al noce di Benevento. Da quando il sole è fermo, chi si butta cade. Così sono rimasta a terra.","Mi resta l'olio. Se vuoi ungo il tuo: ti ridarà il fiato, e per un poco le braccia andranno da sole. Ma un'ampolla la tengo io, per la prima notte che viene."],s=pa}
		"puparo":
			var n:int=C.pupi()
			if p>1 and Sogno.suonata(C.S()): return {r=["Alle due ho aperto il sipario, come avevo promesso. Dormivano tutti, dalla prima fila all'ultima.","L'ho richiuso piano. I pupi non si sono mossi: almeno loro hanno capito che è finita."]}
			if p>1: return {r=["Li senti? Niente. Un pupo appeso non fa rumore. È così che si riconosce uno sveglio: quando non c'è lui, il pupo sta fermo.","Quando suonano le due apro il sipario. Tu entri gratis."]}
			if n>=3: return {r=["Rinaldo. Orlando. E il saraceno, che mi scappava pure prima. Tutti e tre.","Dalle parti nostre hanno gli occhi di cristallo, e il cristallo non si chiude. Per questo il sonno non se li è potuti prendere: gli è entrato dentro, e li ha fatti camminare.","Tieni. È di Angelica, che non ha più scena. Guardaci attraverso: i colpi li vedi arrivare un poco prima."],f=func(): avanza(C,"puparo",2); C.trova("occhio"); g_veste(C,"corazza")}
			if p==0: return {r=["Piano col ferro, che qui è tutto legno. Sono puparo, vengo da Canosa. Un carretto, un fondale, tre paladini alti quanto un ragazzo.","Stavo facendo la rotta di Roncisvalle quando si sono addormentati tutti, dalla prima fila all'ultima. Qualcuno, dormendo, ha continuato la storia. E i pupi sono scesi dal ponte, coi fili ancora attaccati a niente.","Sono tre: uno nei campi, uno sotto Sant'Antonio, uno verso il mare. Non sono cattivi, recitano. Buttali giù e riportameli." if n==0 else "Erano tre. Uno lo vedo già sulla tua spalla. Riportami gli altri: non sono cattivi, recitano."],f=D.call("puparo",1)}
			return {r=["Uno nei campi, uno sotto Sant'Antonio, uno verso il mare. %s"%["Ascolta: la latta fa rumore prima del passo.","Uno è tornato. Guardalo, sembra che non sia mai sceso.","Ne manca uno solo. Senza di lui la battaglia non finisce."][mini(n,2)]]}
		"custode":
			if B.get("gargano"): return {r=["Si è voltata anche l'ultima, allora. Ottocento volte l'ho sentita fischiare, da quassù.","Lascia in pace il toro. Era venuto a pregare, lui."]}
			if B.get("diomede") and p==1: return {r=["Hai addosso un bronzo più vecchio di questa grotta. Diomede, allora, dorme davvero.","Tienilo stretto. Le frecce di Gargano, sul bronzo, fanno meno strada."],f=D.call("custode",2)}
			if p==0: return {r=["Piano, che ti sentono. I pellegrini non si voltano mai, ma le orecchie ce le hanno.","Nell'anno della peste l'Arcangelo disse di benedire i sassi della grotta. Una croce, due lettere, e il male passava oltre. Io li custodisco. Tieni: alzane uno, e chi ti sta addosso vacilla.","Laggiù c'è Gargano. Tira a chiunque, come tirò al toro. E la freccia, da allora, torna sempre indietro. Schivala, e poi ricordati che torna."],f=D.call("custode",1,"pietra",2,"Due pietre della grotta.")}
			return {r=["Ottantasei gradini. A scendere li contano tutti. A salire, nessuno."]}
		"converso":
			var n:=ceri(C)
			if p>1 and Sogno.suonata(C.S()): return {r=["Le due, sì. Ho chiuso la porta, e poi l'ho riaperta: in fila ci stanno ancora, e non si è svegliato nessuno.","Prega tu, che sei sveglio. O dormi tu, che forse è meglio."]}
			if p>1: return {r=["Per dormire dormono ancora. Ma adesso stanno in fila, e nessuno tira niente a nessuno.","Quando suonano le due richiudo la porta. Fino all'altr'anno."]}
			if n>2: return {r=["Li hai sentiti? Cantavano. Ho lasciato la corda, senza pensarci, per farmi la croce.","Il secchio è venuto su da solo. Era pieno, e nell'acqua c'era una sera di settembre.","Questo l'ha lasciato una vecchia, passando. Ha detto: per quello sveglio."],f=func(): avanza(C,"converso",2); C.g.quando_libero(.3,g_amuleto.bind(C,"cero"))}
			if p==0: return {r=["Non mi far girare, che tengo la corda. Io non sono frate, sono converso: loro pregavano, io tiravo su l'acqua. Il secchio di mezzogiorno è ancora giù.","Questa porta si apre un giorno solo, l'otto settembre. Vengono da Peschici a piedi, coi ceri in mano, e la Madonna esce a guardare la piana. Io li aspetto. Ma l'otto settembre non arriva.","Quando un giorno non arriva, si va a prenderlo. Accendi tre ceri: uno nella chiesa vecchia, uno nella nuova, uno sul colle di Sant'Elia, che si veda dal paese."],f=D.call("converso",1)}
			return {r=[["Tre ceri. Nella chiesa vecchia, nella nuova, e sul colle di Sant'Elia.","Uno è acceso. Lo sento dall'odore. Ne mancano due.","Ne manca uno. Sbrigati, che la cera non aspetta."][n]]}
		"nunziata":
			var h:=campanaccio(C)
			if h==3: return {r=["Dormono da cristiani, finalmente. Coricati, e senza schioppo.","Se passi di là non ti succede niente. Gli ho detto che sei dei nostri. Il cambio, però, me lo devi ancora."]}
			if h==2: return {r=["L'ho sentito, sì. Andava allo jazzo.","Non fa niente. Le pecore non sparano, gli uomini sì, e tu hai scelto le pecore. Resto io, di guardia. Il turno tuo me lo faccio io, come sempre."]}
			if h==1: return {r=["Quello è il campanaccio. Dammelo, e sveglio i miei: poi si coricano, e la foresta la passi tranquillo.","Il pastore dirà che è suo. Ha ragione. Ma lui ha perso delle pecore, io dodici uomini."],s=func(): return [["Tieni. Svegliali.",func(): avanza(C,"nunziata",1); rendi(C,3)],["Ci devo pensare.",C.saluta]]}
			if p==0: return {r=["Giù la testa. ... Fatti vedere in faccia. Tu!","Uno guarda e gli altri dormono, e poi ci si dà il cambio. Eri sceso a dormire alla grotta sul mare, e alle due dovevi risalire. Il cambio eri tu. Sto ancora aspettando.","Nel sonno parli, lo sai? Da quando sei arrivato da noi, sette anni fa, coi soldati dietro e le braccia vuote. Dici sempre la stessa cosa: alle due, alle due qualcuno si sveglia.","Gli altri sono dodici. Dormono in piedi, con lo schioppo in mano, e in sogno arrivano sempre i soldati. Per questo sparano.","Uno di loro aveva rubato un campanaccio al pastore dello jazzo. È giù alla grotta, sotto il masso. Fa un rumore che sveglia i morti: portamelo."],f=D.call("nunziata",1)}
			return {r=["La grotta è a mezza strada, sotto un masso grande. Il campanaccio sta lì, col caffè dentro.","Eravamo tredici, con te. E l'unico che si è svegliato è quello che doveva darmi il cambio."]}
		"pastore":
			var h:=campanaccio(C)
			if C.g.S.mini.has("carbonaio") and p==1: return {r=["Non esce più fumo, laggiù. Allora si è svegliato, o ha smesso.","Gli portavo il latte. Mi pagava in carbone. Tieni quello che mi doveva."],f=D.call("pastore",2,"tears",350)}
			if p>0 and h==1: return {r=["Fammi sentire. ... È quello della guida. Me l'hanno preso i briganti, e da allora le altre girano nella foresta e non trovano la strada.","Se lo suono, tornano. Quella alla macchia lo vuole per i suoi, lo so. A te la scelta: suona per uno solo."],s=func(): return [["È tuo. Chiamale.",rendi.bind(C,2)],["Ci devo pensare.",C.saluta]]}
			if h==2: return {r=["Trecentododici. No, aspetta. Trecento... Niente, a metà mi addormento sempre.","Fa' piano. È la prima volta che dormono con me, e non al posto mio."]}
			if h==3: return {r=["L'ho sentito, poco fa. Andava in giù, col passo degli uomini.","Hai fatto bene, forse. Le pecore dormono dove si trovano. Gli uomini no."]}
			if p==0: return {r=["Fermo, che le spaventi. Ah, no. Le pecore non ci sono più, ci sono solo i campanacci. Suonano da soli quando passa il vento.","Questo tratturo scende a Calena. I frati ci davano il pane, noi gli davamo il formaggio, e nessuno chiedeva niente. Il cancello in fondo si apre da questa parte.","Alla carbonaia non dormire. Ci ha provato uno prima di te. Prendi il pepe: tenuto sotto la lingua, gli occhi restano aperti."],f=D.call("pastore",1,"pepe",2,"Due peperoncini.")}
			return {r=["Il faggio grande lo senti? Quando respira forte, le foglie cadono tutte insieme.","Le pecore non le ho perse io. La guida aveva un campanaccio, e i briganti se lo sono portato alla grotta. Senza quello, le altre non sanno dove tornare."]}
		"biancal":
			if p==0: return {r=["Sei un messo dell'imperatore? No. Hai le scarpe rotte.","Mi chiamava il suo tesoro, e i tesori si chiudono a chiave. Contavo gli inverni dalla finestra. Adesso l'inverno non viene, e io ho perso il conto.","Le ho piante qui, una per una. A me non servono più."],f=D.call("biancal",1,"tears",350)}
			return {r=["Se incontri un inverno, digli che lo aspetto."]}
		"rocco":
			if p==2 and B.get("tarantata") and not C.S().robe.has("corona"): return {r=["Ha smesso. L'ho sentita smettere da qui.","Tre colpi corti, e poi quello che si fa aspettare. Io non ci sono mai arrivato, all'ultimo. Gliel'hai suonato tu.","Questa gliel'avevo intrecciata per quando guariva. Tienila. Io adesso dormo un poco, se ci riesco."],f=func(): D.call("rocco",3,"tears",400).call(); g_veste(C,"corona")}
			if p<2 and B.get("tarantata"): return {r=["Ha smesso. L'ho sentita smettere da qui. Era mia sorella.","Non dire niente. Suonavo io per lei, e mi sono fermato perché avevo le mani spaccate. Tu invece l'hai accompagnata fino alla fine."],f=func(): D.call("rocco",3,"tears",400).call(); g_veste(C,"corona")}
			if p<2 and C.g.ha("tamburello"): return {r=["Il mio tamburello. La pelle è andata, ma i sonagli tengono.","Era mia sorella, quella che balla là in fondo. Ho suonato tre giorni e tre notti, poi mi si sono spaccate le mani. È colpa mia se non ha trovato la fine.","Senti il ritmo: tre colpi corti, poi uno che si fa aspettare. È l'ultimo che fa male. Ti do il peperoncino che tenevo per restare sveglio."],f=D.call("rocco",2,"pepe",3,"Tre peperoncini.")}
			if B.get("tarantata"): return {r=["Adesso dorme. Ogni tanto muove un piede, ma dorme.","Io ho rimesso la pelle al tamburello. Vieni a Torrepaduli per San Rocco: se torna agosto, si suona."]}
			if p==0: return {r=["Hai visto un tamburello, qui in giro? L'ho lasciato cadere e non trovo il coraggio di cercarlo."],f=D.call("rocco",1)}
			return {r=["Il tamburello. Era vicino all'inizio della scogliera." if p<2 else "Quando avrai finito, vieni a Torrepaduli per San Rocco. Se torna agosto, si suona."]}
	return {r=["..."]}
static func rete(C)->Dictionary: return {r=["La rivuole? Bucata, me l'aveva data. Ci ho messo quarant'anni a chiuderla, un nodo ogni volta che non tornava qualcuno.","Allora gliela porto io, appena si sveglia la gente. Tieni, questo era per il viaggio: a me adesso basta camminare."],f=func(): dono(C,"rete",3,"frisella",2,"Due friselle.")}
static func g_veste(C,id:String): C.g.poi(8.0,C.veste.bind(id)) # dopo il riquadro del premio
