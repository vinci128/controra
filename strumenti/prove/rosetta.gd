extends "base.gd"
# tempo 90
# Rosetta e Fiordaliso: le tre fonti della Foresta Umbra, il capretto fino alla baia, il pescecane, la liberazione
func F(): return G.C.fio
func bevi(i:int):
	var q:Dictionary=G.C.D.acque[i]; vai(q.x,q.z,atan2([18.8,-39.2,-29.6][i]-q.x,[4250.8,4291.7,4311.0][i]-q.z)); solo(null); await sec(.5); await foto("fonte_"+q.id); ok("  "+q.id+": bevi",G.azione_ora!=null and G.azione_ora[0]=="Bevi",G.azione_ora); G.premi("act"); await aspetta(.4); ok("  "+q.id+": fa effetto",Robe.bevuta==q.id); ok("  "+q.id+": si vede",G.P.vestito.contains(q.id),G.P.vestito); G.cam.position=G.P.mid(1.5)+Vector3(sin(G.P.yaw+.7),.1,cos(G.P.yaw+.7))*2.2; await foto("addosso_"+q.id)
func prova():
	ok("nessun controller vero",Input.get_connected_joypads().is_empty(),Input.get_connected_joypads())
	nuova(); G.S.items=range(Terreno.gioco().items.size()); vai(0,4217); await libero(); var v0:String=G.P.vestito; var d0:float=Robe.eff(G.S,"danno")
	ok("prima: Fiordaliso e Rosetta non ci sono",not Gente.c_e(G.C,"rosetta") and not Gente.c_e(G.C,"fiordaliso"))
	await bevi(0); ok("  belva: piu' danno",Robe.eff(G.S,"danno")==d0+18,Robe.eff(G.S,"danno")); await bevi(1); ok("  una sola alla volta",Robe.eff(G.S,"danno")==d0-12,Robe.eff(G.S,"danno"))
	G.bevT=G.now; await aspetta(.3); ok("l'acqua passa",Robe.bevuta=="" and G.P.vestito==v0,G.P.vestito)
	var q:Dictionary=G.C.D.acque[2]; ok("il capretto sta alla terza fonte",F().cap!=null); await bevi(2); vai(q.x+q.dx+.2,q.z+q.dz+1.4,PI); solo(null); await aspetta(.3); await foto("capretto"); ok("si puo' parlare",G.azione_ora!=null and G.azione_ora[0]=="Parla col capretto",G.azione_ora); G.premi("act"); await sec(.5); await foto("parla")
	ok("dialogo",G.modo=="dialogo"); for i in 2: G.M._prossima(); await fr(2)
	F().prendi(); await fr(3); ok("viene dietro",G.S.npc.fiordaliso==1 and G.modo=="gioco",G.modo); G.P.position=Vector3(-24,G.T.quota(-24,4314),4314); G.P.p0=G.P.position; await aspetta(1.6); ok("cammina",F().cap.lontano(G.P)<4,F().cap.lontano(G.P)); await foto("segue")
	G.S=Salva.aggiusta(JSON.parse_string(JSON.stringify(G.S))); G.entra("vieste"); G.popola(); await fr(5); ok("segue anche altrove",F().cap!=null and F().cap.lontano(G.P)<4)
	vai(44,-620); solo(null); await aspetta(.3); ok("il pescecane non c'e' ancora",not G.E.any(func(e): return e.tipo=="pescecane")); G.P.position=Vector3(40,G.T.quota(40,-606),-606); G.P.p0=G.P.position; await aspetta(1.2); await foto("chiama"); ok("grida verso il mare",F().chiama)
	ok("esce il pescecane",await fino(func(): return G.S.npc.fiordaliso==2,14)); await aspetta(.8); var e=null
	for x in G.E: if x.tipo=="pescecane": e=x
	ok("  e attacca",e!=null and e.ai=="chase" and G.mini==e); await foto("pescecane"); G.P.inv=9999
	for i in e.d.atk.size(): e.set_st("move"); e.cd=99; G.P.inv=9999; e.attacca(e.d.atk[i]); await aspetta(e.d.atk[i].hits[0].t); await foto("mossa%d"%i); await aspetta(1.9); e.emergi()
	# chi muore lo ritrova li'
	G.popola(); await fr(3); ok("chi muore lo ritrova",G.E.any(func(x): return x.tipo=="pescecane") and F().cap!=null)
	for x in G.E: if x.tipo=="pescecane": e=x
	G.P.inv=9999; e.inv=0; e.st="move"; e.hp=1; e.ferisci(50,0,false,false); ok("premio",await fino(func(): return G.S.robe.has("fiocco"),10) and G.S.npc.fiordaliso==3);
	ok("la scena",await fino(func():
		if G.modo!="gioco" and G.modo!="scena": G.torna()
		return G.modo=="scena",16),G.modo); var k:=0
	for i in 2: await fino(func(): return G.nero<.05 and G.passo_f==null,5); await sec(1.1); await foto("scena%d"%i); G.M._avanti()
	ok("  finisce",await fino(func(): return G.modo=="gioco",20),G.modo); await libero(); await aspetta(.3); ok("ci sono tutti e due, senza capretto",Gente.c_e(G.C,"rosetta") and Gente.c_e(G.C,"fiordaliso") and F().cap==null); vai(40.0,-608.0,0); solo(null); await sec(.6); await foto("insieme"); var l0:float=G.S.tears; G.premi("act"); await sec(.4); await foto("rosetta"); k=0
	while G.modo=="dialogo" and k<9: k+=1; G.M._prossima(); await fr(2)
	ok("ringrazia",G.S.npc.fiordaliso==4 and G.S.tears==l0+600,[G.S.npc.fiordaliso,G.S.tears-l0])
