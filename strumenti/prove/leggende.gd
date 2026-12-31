extends "base.gd"
# tempo 100
# lo scazzamurill (furto, inseguimento, le due scelte, tesoro) e la masciara (gatte, patto, olio)
func piazza(tears:=1000): nuova(); vai(-24,-481.5,PI); G.popola(); solo(null); G.S.tears=tears; await sec(.4)
# insegue come farebbe chi gioca: corre dritto, col fiato che ha
func insegui(mx:=40.0)->bool:
	var f=G.C.foll; var t:float=G.now
	while G.modo=="gioco" and G.now<t+mx and f.st in ["scappa","ride"]:
		var y:float=G.P.verso(f.a); G.cy=y; G.I.x=0; G.I.y=1; G.I.run=G.P.stm>15
		if G.azione_ora and G.azione_ora[0].begins_with("Strappagli"): G.premi("act"); await fr(2)
		await process_frame
	G.I.x=0; G.I.y=0; G.I.run=false; return G.modo=="dialogo"
func avanti(k:String):
	for i in 6:
		if G.modo!="dialogo": return
		if G.M.R.find_children("*","Carta",true,false).any(func(c): return c.chiave.begins_with(k)): break
		carta("Avanti") if G.M.R.find_children("*","Carta",true,false).any(func(c): return c.chiave.begins_with("Avanti")) else carta("Addio"); await fr(3)
	if k: carta(k); await fr(3)
func finisci():
	for i in 6:
		if G.modo!="dialogo": return
		var c=G.M.R.find_children("*","Carta",true,false).filter(func(q): return q.chiave in ["Avanti","Addio"]); if c.is_empty(): return
		c[0].scelta.emit(); await fr(3)
func prova():
	await piazza(); var f=G.C.foll; ok("lo scazzamurill e' in piazza",f!=null and f.st=="attesa"); G.metti(-23,-484,PI); await sec(.1); ok("si avvicina a rubare",await fino(func(): return f.st=="ruba",3)); await foto("ruba")
	ok("ruba un quinto, al massimo 150",await fino(func(): return Gente.passi(G.C,"folletto")==1,5) and G.S.tears==850 and G.S.npc.refurtiva==150,[G.S.tears,G.S.npc]); await fino(func(): return f.st=="ride",6); await sec(.25); await foto("ride")
	var t:float=G.now; ok("si riesce a prenderlo correndo",await insegui(),"in %.1f s, %d salti"%[G.now-t,f.salti]); ok("  le lacrime tornano",G.S.tears==1000 and G.S.npc.refurtiva==0); await sec(.7); await foto("preso")
	G.M.indietro(); await fr(3); ok("uscendo senza scegliere resta li'",G.modo=="gioco" and f.st=="fermo"); G.C.prepara(); f=G.C.foll; ok("  anche dopo aver ricaricato",f!=null and f.st=="fermo" and f.a.tipo=="scalzo"); G.metti(f.a.position.x+1.2,f.a.position.z,0); await aspetta(.2); G.premi("act"); await fr(3)
	await avanti("Ridagli"); ok("reso",Gente.passi(G.C,"folletto")==3 and f.a.tipo=="folletto"); await sec(.6); await foto("reso"); await finisci(); ok("  sparisce",await fino(func(): return f.a==null,4) and G.modo=="gioco")
	var o:int=G.S.oil; var q=Terreno.gioco().tesoro; G.C.prepara(); G.metti(q.x-1.3,q.z,PI/2); await sec(.7); await foto("tesoro"); ok("il tesoro c'e'",G.azione_ora!=null and G.azione_ora[0]=="Scava",G.azione_ora); G.premi("act"); await aspetta(.2); ok("  500 lacrime e un'ampolla",G.S.tears==1500 and G.S.oil==o+1); G.C.prepara(); ok("  una volta sola",G.C.tes==null and G.C.foll==null)
	await piazza(0); f=G.C.foll; G.metti(-23,-484,PI); await fino(func(): return Gente.passi(G.C,"folletto")==1,6); ok("senza lacrime non ruba niente",G.S.tears==0 and G.S.npc.refurtiva==0)
	G.C.prepara(); f=G.C.foll; await aspetta(.1); ok("dopo un riposo e' ancora in piazza",f!=null and f.st=="attesa"); f.fuggi(); await insegui(); await avanti("Tieniti"); await finisci(); ok("zucchetto tenuto",G.ha("zucchetto") and Gente.passi(G.C,"folletto")==4 and G.modo=="gioco"); await sec(.8); await foto("zucchetto")
	# lo zucchetto accorcia la vista dei nemici
	for z in [false,true]:
		G.S.rel=["zucchetto"] if z else []; vai(-24,-490,0); solo(null); var e:=Nemico.new(); G.add_child(e); e.nasci(G,"contadino",Vector3(-24,0,-480.5-.0),PI,false,98); G.E.append(e); G.metti(-26,-490,0); await aspetta(.4); ok("vista a 9,7 m, zucchetto %s"%z,(e.ai=="idle")==z,e.ai); solo(null)
	# gatte e masciara
	nuova()
	for c in Terreno.gioco().gatte:
		vai(c.x,c.z+7.5 if c.id=="peschici" else c.z+4,PI); G.popola(); solo(null); await sec(.2); var n=G.C.gatte[0]; if c.id=="peschici": G.metti(c.x,c.z-6.5,0); await sec(.5); await foto("gatta_"+c.id)
		G.metti(c.x-3.5,c.z,PI/2); await aspetta(.35); await foto("scappa_"+c.id); ok("la gatta scappa: "+c.id,G.S.npc.get("gatta_"+c.id)==1); await aspetta(1.2); ok("  e non torna",G.C.gatte.is_empty()); G.C.prepara(); ok("  nemmeno dopo",G.C.gatte.is_empty())
	var m=Terreno.gioco().gente.filter(func(x): return x.id=="masciara")[0]; vai(m.x+1.2,m.z+1.2,-2.3); G.popola(); solo(null); await sec(.6); await foto("gatta_ulivi"); ok("tra gli ulivi si accarezza",G.azione_ora!=null and G.azione_ora[0]=="Accarezza la gatta",G.azione_ora); G.premi("act"); await sec(1); await foto("masciara"); ok("  ed e' la masciara",G.modo=="dialogo" and G.M.DL.r[0].begins_with("Ti guardo da Peschici"),G.modo)
	await avanti("L'olio mi serve"); await finisci(); ok("si puo' rifiutare",G.modo=="gioco" and G.S.oil==3 and not G.ha("masciaro")); G.C.prepara(); await aspetta(.2); G.premi("act"); await fr(3); await avanti("Prendi un'ampolla"); await finisci(); ok("patto: un'ampolla per l'olio",G.S.oil==2 and G.P.oil==2 and G.ha("masciaro") and G.modo=="gioco",[G.S.oil,G.P.oil,G.S.rel]); await sec(.5); await foto("masciaro")
	var d0:float=G.danno(); G.P.hp=30; G.P.stm=5; G.premi("heal"); await aspetta(.7); ok("olio masciaro: fiato e forza",G.P.stm>90 and absf(G.danno()/d0-1.2)<.01,[G.P.stm,G.danno()/d0]); await aspetta(10); ok("  finisce",absf(G.danno()/d0-1)<.01)
	G.piu_dura(); await libero(); ok("partita piu' dura: niente doppioni",G.ha("masciaro") and not Gente.dice(G.C,"masciara").has("s"))
	var s=Salva.aggiusta(JSON.parse_string(JSON.stringify(G.S))); ok("il salvataggio regge",s.rel.has("masciaro") and s.oil is int)
