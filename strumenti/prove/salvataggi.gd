extends "base.gd"
# tempo 100
# premi dei boss uscendo subito, partita rovinata, partita messa da parte, opzioni
func continua():
	G.pausa("pausa"); await fr(3); G.titolo(); await sec(.3); G.continua(Salva.partita()); G.M.chiudi()
func prova():
	await sec(.3)
	for q in [["dama",-402.0],["cavaliere",140.0],["tarantata",250.0],["pizzomunno",2232.0],["leucasia",1208.0]]:
		var b:String=q[0]; nuova("murgia"); G.S.time=100; vai(0,q[1],0); G.popola(); await fino(func(): return G.boss!=null,4); var e=G.boss; ok(b+" parte",e!=null)
		if e==null: continue
		G.P.inv=99; e.inv=0; e.lit=true; e.f3=true; e.ph2=true; e.set_st("move"); e.ferisci(99999,1,false,false); await fr(3); ok("  premio subito nel salvataggio",Salva.leggi("partita.json").rel==[G.REL_BOSS[b]]); await continua()
		var sc:bool=b in ["pizzomunno","leucasia"]
		if sc:
			ok("  la scena arriva lo stesso",await fino(func(): return G.modo=="scena",8)); G.M._fine_scena(); await fr(2); ok("  poi",await fino(func(): return G.modo=="gioco",8),G.modo); await sec(.8)
			await continua(); await sec(4); ok("  una volta sola",G.modo=="gioco",G.modo)
		else: await libero(); ok("  si torna in gioco",G.modo=="gioco",G.modo)
		ok("  premio tenuto",G.S.rel==[G.REL_BOSS[b]],G.S.rel)
	var v:=Salva.nuova(); v.boss={dama=true}; ok("premio reso alle partite vecchie",Salva.aggiusta(v).rel==["vitello"])
	v=Salva.nuova(); v.lame=["normanna","saracena"]; v.w="saracena"; v.erase("w2"); ok("seconda lama alle partite vecchie",Salva.aggiusta(v).w2=="normanna",v)
	Salva.scrivi("opzioni.json",{q=2,pad={grind="B3",uso="B12",scegli="B13",cambia="B14",art="B11"},kb={uso="K3",grind="KG",scegli="KZ"}}); Salva.opzioni(); var tp:Dictionary=Salva.tasti("pad"); var tk:Dictionary=Salva.tasti("kb"); ok("tasti vecchi: la croce nuova",tp.pepe=="B3" and tp.art=="B11" and tp.cambio=="B14" and tk.pepe=="KG" and tk.cambio=="KZ" and not tp.has("grind") and not tk.has("uso"),[tp,tk]); ok("  nessun tasto doppio",tp.values().all(func(k): return tp.values().count(k)==1) and tk.values().all(func(k): return tk.values().count(k)==1)); Salva.O.pad={}; Salva.O.kb={}; Salva.applica_tasti(); Salva.tieni_opzioni()
	nuova(); G.S.time=100; G.S.tears=11; G.salva(); G.S.tears=22; G.salva(); var f:=FileAccess.open(Salva.file("partita.json"),FileAccess.WRITE); f.store_string("{rotto"); f.close(); var p=Salva.partita(); ok("partita rovinata: vale quella prima",p!=null and p.tears==11,p.tears if p else null)
	G.salva(); G.titolo(); await sec(.3); G.M.apri("lama"); await sec(.3); G.comincia("saracena"); await sec(.5); G.M._fine_scena(); await libero(); ok("nuova partita",G.S.w=="saracena" and Salva.partita().tears==0); ok("quella di prima e' da parte",Salva.partita(Salva.PRIMA).tears==22)
	G.S.time=30; G.salva(); Salva.metti_da_parte(); ok("una di pochi secondi non la scaccia",Salva.partita(Salva.PRIMA).tears==22); G.S.time=90; G.salva()
	G.titolo(); await sec(.3); G.M.apri("lama"); await sec(.3); await foto("lama"); carta("Riprendi"); await libero(); ok("ripresa",G.modo=="gioco" and G.S.tears==22,G.S.tears); ok("l'altra e' da parte",Salva.partita(Salva.PRIMA).w=="saracena")
	Salva.O.mus=0.0; Salva.O.eff=.5; G.volume(); ok("volumi separati",AudioServer.is_bus_mute(AudioServer.get_bus_index("Musica")) and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Effetti"))+6.02)<.1 and G.mus["titolo"].bus==&"Musica" and G.voci[0].bus==&"Effetti")
	Salva.O.campo=75.0; await sec(1.5); ok("campo visivo",absf(G.cam.fov-75)<1,G.cam.fov)
	for t in [1.0,1.2,1.4]:
		Salva.O.testo=t; G.grandezza(); await sec(.3); await foto("gioco_%d"%(t*100)); G.pausa("pausa"); G.M.apri("opzioni"); await sec(.4); ok("opzioni dall'alto",G.M.sc.scroll_vertical==0,G.M.sc.scroll_vertical); await foto("opzioni_%d"%(t*100)); G.M.sc.scroll_vertical=9999; await fr(3); await foto("opzioni_giu_%d"%(t*100)); G.M.apri("comandi"); await sec(.3); await foto("comandi_%d"%(t*100)); G.torna(); G.riposa(4); await sec(1.6); await foto("fuoco_%d"%(t*100)); G.alzati(); await fr(3)
	Salva.O.testo=1.4; Salva.tieni_opzioni(); Salva.O.testo=1.0; Salva.opzioni(); ok("opzioni salvate",Salva.O.testo==1.4 and Salva.O.campo==75.0); G.titolo(); await sec(1); await foto("titolo_140")
