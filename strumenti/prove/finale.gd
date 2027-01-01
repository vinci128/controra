extends "base.gd"
# tempo 100
# dopo Leuca: la campana suona e non si sveglia nessuno, la sedia di Mena, la piazza sospesa, le due scelte (variante: nome, resta)
func opzione(t:String)->bool: return carta(t)
func avanti(n:=12): # tutte le righe, fino alle scelte o alla fine
	for i in n:
		if G.modo!="dialogo" or G.M.di>=G.M.DL.r.size()-1 and G.M.DL.has("s"): return
		G.M._prossima(); await fr(3)
func prova():
	var resta:=variante=="resta"; nuova("murgia"); G.S.time=100; G.S.boss.leucasia=true; G.S.scene.append_array(["pizzomunno","finale"]); G.S.npc.mena=3; G.S.npc.mena2=1; G.S.npc.folletto=4; G.S.fire=9; G.salva() # partita finita prima della 3.1
	G.titolo(); await sec(.3); G.continua(Salva.partita()); G.M.chiudi(); ok("partita vecchia: la campana",await fino(func(): return G.modo=="scena",10)); await sec(1); await foto("campana"); G.M._fine_scena(); await fr(3); await libero(); await sec(.3); ok("  si continua a giocare",G.modo=="gioco" and G.S.scene.has("campana"),G.modo)
	G.continua(Salva.partita()); await libero(); await sec(3); ok("  una volta sola",G.modo=="gioco",G.modo)
	var me=null; for q in Terreno.gioco().gente: if q.id=="mena": me=q
	vai(me.x,me.z+1.3); await sec(.5); await foto("mena"); G.premi("act"); await sec(.5); ok("Mena parla",G.modo=="dialogo",G.modo); await avanti(); await foto("mena_scelta"); opzione("Siediti"); ok("ci si addormenta",await fino(func(): return G.modo=="scena",6)); await sec(1); await foto("sogno"); G.M._fine_scena(); await fr(3); await libero(); await sec(.3); ok("  nella piazza",G.zona=="sogno" and G.modo=="gioco",[G.zona,G.modo])
	# chi muore si sveglia da Mena, e al ritorno non ripete i discorsi
	G.metti(0,5187.4,0); G.I.y=1; G.cy=0; ok("entrando parla",await fino(func(): return G.modo=="dialogo",8),G.P.position); G.I.y=0; await avanti(); ok("  poi si gioca",await fino(func(): return G.boss!=null,4)); ok("  nebbia chiusa",G.T.chiusi!=0); G.P.inv=0; G.P.hp=1; G.P.subisci(G.boss,9999); ok("  morto: a Largo Chiesa Madre",await fino(func(): return G.zona=="peschici" and G.modo=="gioco",12),[G.zona,G.modo]); await libero()
	G.so.dormi(); await fr(3); await libero(); ok("  si riaddormenta senza scena",G.zona=="sogno" and G.modo=="gioco",[G.zona,G.modo]); G.metti(0,5190.5,0); ok("  subito il boss",await fino(func(): return G.boss!=null,4))
	if G.boss==null: return
	var e=G.boss; var f0:float=G.fiato(); G.P.inv=99; e.inv=0; e.ferisci(e.mx*.35,1,false,false); await sec(2.6); ok("due: grande e pesante",e.scala>2.4 and G.fiato()<f0,[e.scala,f0,G.fiato()]); e.inv=0; G.P.inv=99; e.ferisci(e.mx*.34,1,false,false); await sec(2.6); ok("tre: il fiato torna",e.scala<1.6 and G.fiato()==f0,[e.scala,G.fiato()])
	e.inv=0; e.ferisci(99999,1,false,false); await fr(3); ok("vinto e salvato",Salva.partita().boss.has("scazzamurill"))
	G.titolo(); await sec(.3); G.continua(Salva.partita()); G.M.chiudi() # uscendo subito, la scelta aspetta
	ok("la scelta",await fino(func(): return G.modo=="dialogo",12),G.modo); await avanti(); ok("  il ricordo",await fino(func(): return G.modo=="scena",6) and G.M.SQ.size()==3)
	for i in 3: await libero(); await sec(1.6); ok("    quadro %d"%i,G.zona=="peschici" and G.so.folla.size()==1 and is_instance_valid(G.so.fagotto)); await foto("ricordo_%d"%i); G.M._avanti(); await fr(3)
	ok("  e poi chiede",await fino(func(): return G.modo=="dialogo",12) and G.zona=="sogno" and G.giorno==0,[G.modo,G.zona,G.giorno]); await avanti(); await foto("scelta")
	if resta: opzione("Resto"); await fr(3)
	else: opzione("Ti do"); await fr(3); await avanti(); await foto("nomi"); opzione("Michele"); await fr(3)
	await avanti(); ok("ultima scena",await fino(func(): return G.modo=="scena",6)); await sec(1.2); await foto("ultima_0"); G.M._prossima_scena() if G.M.has_method("_prossima_scena") else null; await sec(1); G.M._fine_scena(); ok("fine",await fino(func(): return G.modo=="fine",8),G.modo); await sec(3); await foto("fine")
	ok("finale tenuto",Salva.partita().npc.finale==(2 if resta else 1) and (resta or Sogno.nome(G.S)=="Michele")); G.titolo(); await sec(.3); G.continua(Salva.partita()); G.M.chiudi(); ok("rientrando: la fine",await fino(func(): return G.modo=="fine",8),G.modo)
	await libero(); await sec(.5); carta("Ricomincia"); await sec(2); ok("piu' dura, da capo",G.modo=="gioco" and G.S.ng==1 and G.S.npc.get("finale",0)==0 and G.S.npc.get("sogno",0)==0 and not G.S.scene.has("campana") and G.P.vis.visible,[G.modo,G.S.npc,G.S.scene]); await foto("ng")
