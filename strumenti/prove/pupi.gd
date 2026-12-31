extends "base.gd"
# tempo 70
# i tre pupi di Canosa: fili solo a loro, battuti tornano appesi al teatrino, il puparo da' l'occhio. E la Quarantana sul Monte
func avanti():
	for i in 8:
		if G.modo!="dialogo": return
		var c=G.M.R.find_children("*","Carta",true,false).filter(func(q): return q.chiave in ["Avanti","Addio"]); if c.is_empty(): return
		c[0].scelta.emit(); await fr(3)
func appesi()->int: return G.C.tea.find_children("*","Skeleton3D",true,false).size()
func prova():
	nuova(); vai(12,60); G.P.inv=99; G.morti={}; G.popola(); var P=G.E.filter(func(e): return e.tipo=="paladino"); ok("tre pupi in giro",P.size()==3)
	var fi:=0; for e in G.E: if G.aria._attacchi(e).size()>0: fi+=1
	ok("i fili li hanno solo loro",fi==3,fi); ok("teatrino vuoto",appesi()==0)
	for e in G.E.duplicate(): if not e in P: G.E.erase(e); e.queue_free()
	for q in Terreno.gioco().gente: if q.id=="puparo": vai(q.x-1.6,q.z,PI/2)
	await aspetta(.4); ok("il puparo parla",G.azione_ora!=null and "puparo" in G.azione_ora[0],G.azione_ora); G.premi("act"); await fr(4); await foto("puparo"); await avanti(); ok("  e chiede i pupi",Gente.passi(G.C,"puparo")==1 and G.modo=="gioco")
	var ids:=[]
	for e in P: ids.append(e.id); e.inv=0; e.hp=1; e.ferisci(99,1,false,false); await fr(2)
	ok("battuti e contati",G.C.pupi()==3,G.S.npc); await aspetta(.6); ok("  appesi al teatrino",await fino(func(): return appesi()==3,4),appesi()); await foto("appesi")
	G.morti={}; G.popola(); ok("dopo un riposo non tornano",not G.E.any(func(e): return e.tipo=="paladino")); solo(null)
	var j=JSON.parse_string(JSON.stringify(G.S)); G.S=Salva.aggiusta(j); G.C.prepara(); ok("  nemmeno da un salvataggio",G.C.pupi()==3)
	await aspetta(.3); G.premi("act"); await fr(4); await avanti(); await fr(4); ok("l'occhio di Angelica",G.ha("occhio") and Gente.passi(G.C,"puparo")==2); await sec(1); await foto("occhio")
	# parare costa meno
	var c:=[]
	for z in [false,true]:
		nuova(); G.S.rel=["occhio"] if z else []; vai(0,24,0); solo(null); await aspetta(.2); var P2=G.P; P2.inv=0; P2.st="guard"; P2.stm=90; G.I.guard=true; G.I.gT=-9
		var s0:float=P2.stm; P2.subisci(P2,20.0,{src=P2.position+Vector3(sin(P2.yaw),0,cos(P2.yaw))*2}); c.append(s0-P2.stm); G.I.guard=false
	ok("con l'occhio parare costa il 30% in meno",c[0]>10 and absf(c[1]-c[0]*.7)<.1,c)
	vai(0,2611,0); await sec(.6); ok("la Quarantana e' appesa",is_instance_valid(G.C.qua)); await foto("quarantana")
