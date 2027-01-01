extends "base.gd"
# tempo 100
# danni, guardia, parata, schivata, Arti, oggetti, un boss fino alla morte, morte e rinascita
func pronto(e):
	e.set_st("move"); e.an.az=null; e.cd=99; e.sg=0; e.sgt=0; e.rdy=0; e.position=Vector3(0,0,2236); e.metti(Vector3(0,0,2234.6),PI); G.P.metti(Vector3(0,0,2232),0); G.P.libero(); G.P.hp=100; G.P.reg=0; G.P.stm=100; G.P.inv=0; G.P.fab=100; G.I.buf=""; G.now+=1; await aspetta(.15)
func prova():
	nuova(); vai(0,2215); await sec(.3); G.metti(0,2229,0); await sec(.5); var P=G.P; var b=G.boss; ok("boss parte",b!=null and b.tipo=="pizzomunno")
	if b==null: return
	ok("nebbia chiusa",G.T.dist(0,2216.5)<0); solo(b); b.sveglia()
	var A=b.d.atk; var F0=A[0]
	for q in A:
		if q.has("fury") and q.hits.size()<=2: F0=q; break
	var N=A[0]; print("mosse ",A.map(func(q): return [q.get("n",""),q.hits.size(),q.hits[0].t,q.get("fury",false),q.get("min"),q.get("max")]))
	var tt:float=N.hits[0].t
	await pronto(b); b.attacca(N); await aspetta(tt+.12); ok("colpo a segno",P.hp<100 and P.st=="hit",P.hp); var danno:float=100-P.hp
	await pronto(b); b.attacca(N); G.premi("guard"); await aspetta(tt+.12); ok("guardia dimezza",absf(100-P.hp-danno*.5)<1 and P.reg>0,P.hp); G.lascia("guard")
	await pronto(b); b.attacca(N); await fino(func(): return b.t>=tt-.12); G.premi("guard"); await aspetta(.2); ok("parata perfetta",P.hp==100 and b.sg>10,b.sg); G.lascia("guard")
	await pronto(b); b.attacca(N); await fino(func(): return b.t>=tt-.12); G.premi("dodge"); await aspetta(.2); ok("schivata",P.hp==100,P.hp)
	await pronto(b); var h0:float=b.hp; G.premi("light"); await aspetta(.6); ok("leggero 18",absf(h0-b.hp-18)<.1,h0-b.hp)
	await pronto(b); h0=b.hp; G.premi("heavy"); await aspetta(1.0); G.lascia("heavy"); await aspetta(.5); ok("forte caricato",h0-b.hp>45,h0-b.hp)
	await pronto(b); b.metti(Vector3(b.position.x,0,b.position.z+6),PI); var pc:Vector3=G.P.position; G.premi("heavy"); await aspetta(1.0); ok("caricando resta fermo",G.P.position.distance_to(pc)<.05,G.P.position.distance_to(pc)); G.lascia("heavy"); await aspetta(.4); ok("  avanza quando lascia",G.P.position.distance_to(pc)>.4,G.P.position.distance_to(pc))
	for w in ["normanna","saracena","murgia"]:
		G.S.w=w; P.lama(w); await pronto(b); h0=b.hp; G.premi("art"); await fino(func(): return P.st=="atk",1); await aspetta(1.3); await foto("arte_"+w); await fino(func(): return P.st=="move",3); ok("arte "+w,h0-b.hp>40,h0-b.hp)
	G.S.w="normanna"; P.lama("normanna"); await pronto(b); b.hp=b.mx*.7; b.stordisci(9999); ok("barra piena",b.rdy>0 or b.st=="groggy",[b.rdy,b.st]); b.set_st("groggy"); h0=b.hp; await aspetta(.3); G.premi("light"); await aspetta(1.7); ok("esecuzione",h0-b.hp>90,h0-b.hp)
	G.S.bag={frisella=1,pepe=1,sale=1}; await pronto(b); P.hp=40; P.oil=0; G.premi("heal"); await aspetta(.8); ok("senz'olio si mangia la frisella",P.hp>70 and not G.S.bag.frisella,P.hp); G.premi("pepe"); await aspetta(.8); G.premi("sale"); await aspetta(.8); ok("pepe e sale",P.pepe>G.now and P.sale>G.now and not G.S.bag.pepe and not G.S.bag.sale); G.premi("pietra"); await aspetta(.3); ok("senza pietre non succede niente",P.st=="move",P.st); await foto("croce")
	await pronto(b); P.hp=30; P.oil=3; G.premi("heal"); await aspetta(1.1); ok("olio",P.hp>70 and P.oil==2,P.hp); G.S.w="normanna"; G.S.w2="murgia"; G.premi("cambio"); await aspetta(.6); ok("cambia lama al volo",G.S.w=="murgia" and G.S.w2=="normanna" and P.st=="move",[G.S.w,G.S.w2,P.st]); await foto("cambio"); G.premi("cambio"); await aspetta(.6); ok("  e torna",G.S.w=="normanna",G.S.w)
	await pronto(b); P.pepe=0; b.hp=5; b.lit=true; G.premi("light"); await aspetta(.8); print("dopo il colpo: ",b.st," hp ",b.hp)
	for i in 6:
		if b.st=="dead": break
		await aspetta(3); await pronto(b); b.inv=0; b.hp=5; G.premi("light"); await aspetta(.8)
	ok("boss morto",b.st=="dead" and G.S.boss.get("pizzomunno",false),G.S.tears); ok("scena dopo il boss",await fino(func(): return G.modo=="scena",12)); await sec(1.5); await foto("scena"); G.M._fine_scena(); await libero(); ok("torna in gioco, rete presa",G.modo=="gioco" and G.ha("remo"),G.S.rel); await foto("dopo")
	P.hp=1; P.inv=0; G.S.tears=50; P.subisci(null,50,{src=P.position+Vector3.RIGHT}); await sec(6); ok("morte e rinascita",G.modo=="gioco" and P.hp>50 and G.S.lost!=null,[P.st,P.hp,G.S.lost])
