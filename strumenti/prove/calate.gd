extends "base.gd"
# tempo 60
# le scorciatoie che si aprono dal fondo: chiuse da una parte, si aprono dall'altra, poi si va e si torna
func prova():
	for q in Terreno.gioco().calate:
		nuova(); var a:Array=q.a; var b:Array=q.da; vai(a[0],a[1],a[2]); solo(null); G.S.items=range(Terreno.gioco().items.size()); G.C.prepara(); await sec(.4)
		ok(q.id+": da fuori non si apre",(G.azione_ora==null if q.tipo=="barca" else G.azione_ora!=null and G.azione_ora[0].begins_with("S")),G.azione_ora); await foto(q.id+"_a")
		G.metti(b[0],b[1],b[2]); G.cy=b[2]; await sec(.4); ok("  dal fondo si apre",G.azione_ora!=null and (G.azione_ora[0].begins_with("Togli") or G.azione_ora[0].begins_with("Sciogli")),G.azione_ora); await foto(q.id+"_b"); G.premi("act"); await sec(1.6); ok("  aperta e salvata",Salva.partita().porte.has(q.id)); await foto(q.id+"_c")
		for v in [a,b]: G.premi("act"); await sec(.5); await libero(); await sec(.3); ok("  si arriva",Vector2(G.P.position.x-v[0],G.P.position.z-v[1]).length()<1.0,G.P.position); ok("  e si cammina",G.T.dist(v[0],v[1])>.35,G.T.dist(v[0],v[1]))
		G.metti(a[0],a[1],a[2]); G.cy=a[2]; await sec(.3); await foto(q.id+"_d")
	ok("partita vecchia coi cancelli tolti",Salva.aggiusta({porte=["fossato","marina"]}).porte.size()==2)
