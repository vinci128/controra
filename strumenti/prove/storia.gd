extends "base.gd"
# tempo 150
# storia: passaggi, scene, persone, oggetti, salvataggio
func passaggio(i:int): 
	var c=G.C.cunicoli()[i]; var z=G.C.cunicoli()[i][5]; vai(c[0],c[1]); await aspetta(.1); G.premi("act"); await fr(3)
	var sc:=false
	for k in 400:
		if G.modo=="scena": sc=true; await sec(.5); G.M._fine_scena()
		if G.modo=="gioco" and G.passo_f==null and G.neroT==0 and Terreno.zona_di(z[1])==G.zona and Vector2(G.P.position.x-z[0],G.P.position.z-z[1]).length()<2: break
		await fr()
	await sec(.6); ok("passaggio %d %s"%[i,c[3]],Vector2(G.P.position.x-z[0],G.P.position.z-z[1]).length()<2.5 and G.T.dentro(G.P.position.x,G.P.position.z),["scena" if sc else "",G.zona,G.P.position])
func parla(id:String,scelta:=""):
	var q=null
	for w in Terreno.gioco().gente: if w.id==id: q=w
	vai(q.x,q.z-1.4); solo(null); G.C.prepara(); await aspetta(.15); var a=G.azione_ora; G.premi("act"); await sec(.5); await foto("p_"+id); var dd:bool=G.modo=="dialogo"; var n:=0
	while G.modo=="dialogo" and n<12:
		n+=1
		if scelta and G.M.R.find_children("*","Carta",true,false).any(func(c): return c.chiave.begins_with(scelta)): carta(scelta); scelta=""
		else: G.M._prossima()
		await fr(2)
	ok("parla "+id,dd and G.modo=="gioco",[a[0] if a else "nessuna azione",G.S.npc,G.S.bag,G.S.oil,G.S.tears,G.S.rel])
func prova():
	nuova(); var it=Terreno.gioco().items[0]; vai(it[0],it[1]); await aspetta(.2); var o0=G.S.oil; G.premi("act"); await aspetta(.1); ok("ampolla presa",G.S.oil==o0+1 and G.S.items==[0]); G.S.items=range(Terreno.gioco().items.size()) # le altre raccolte: vicino a una persona si raccoglie prima di parlare
	nuova(); G.S.items=range(Terreno.gioco().items.size()); G.S.boss={dama=true}; await sec(.2)
	await passaggio(0); await foto("segrete"); await passaggio(1); await passaggio(2); await foto("calena"); await passaggio(14); await passaggio(15); await foto("vieste"); await passaggio(3); G.S.boss.pizzomunno=true; await passaggio(4); await foto("umbra"); await passaggio(16); await passaggio(17); await foto("monte"); await passaggio(5); await passaggio(18); await passaggio(19); G.S.boss.gargano=true; await passaggio(6); await foto("tremiti"); await passaggio(7); await passaggio(8); await passaggio(9); G.S.boss.tarantata=true; await passaggio(10); await passaggio(11); await passaggio(12); await passaggio(13)
	G.S.boss={}; G.S.rel=[]; G.S.tears=700; await parla("mena"); await parla("mena"); ok("Mena dice di chi sono le sedie",Gente.passi(G.C,"mena")==2)
	for z in ["peschici","vieste","monte","terra","salento","segrete","umbra","calena","tremiti"]: G.entra(z); ok("sedie in cielo solo sui paesi: "+z,(G.aria.sogni!=null)==(z in ["peschici","vieste","monte","terra","salento"]))
	await parla("mena2"); await parla("donato","Peperoncino"); await parla("cristalda","Gli dirò"); ok("anello",G.ha("anello")); G.S.boss.pizzomunno=true; await parla("cristalda2"); await parla("campanaro"); G.S.rel.append("corda"); await parla("campanaro"); await parla("campanaro2"); G.S.rel.append("tamburello"); await parla("rocco"); await parla("custode"); ok("due pietre",G.S.bag.get("pietra",0)==2); await parla("biancal"); await parla("pastore"); ok("pepe del pastore",G.S.bag.get("pepe",0)>=2)
	for r in Terreno.gioco().rel: if r.id=="corda": vai(r.x,r.z)
	for r in Terreno.gioco().rel: if r.id=="pinnacolo": vai(r.x,r.z)
	await aspetta(.2); await foto("reliquia0"); G.premi("act"); await sec(.4); ok("reliquia presa",G.ha("pinnacolo")); await foto("reliquia")
	var pg=Terreno.gioco().pag[0]; vai(pg.x,pg.z+1); await aspetta(.2); ok("pagina",G.S.letti.has("trabucco")); G.salva(); var s=Salva.partita(); ok("salvataggio uguale",JSON.stringify(s)==JSON.stringify(Salva.aggiusta(JSON.parse_string(JSON.stringify(G.S)))),s.tears); G.titolo(); await sec(3); await foto("titolo"); G.continua(Salva.partita()); G.M.chiudi(); await libero(); ok("continua",G.modo=="gioco" and G.ha("pinnacolo"),G.zona)
	# il monte tra le focare: prima dice come arrivarci, poi ci porta
	var c13=func(): return G.M.R.find_children("*","Carta",true,false).filter(func(c): return c.chiave=="Rione Junno")
	G.S.scene.append("pizzomunno"); G.S.boss.pizzomunno=true; G.S.seen[13]=false; G.riposa(4); await libero(); await sec(.3); G.M.apri("viaggia"); await sec(.2); var v13:Array=c13.call(); ok("monte: come arrivarci",v13.size()==1 and v13[0].spenta); await foto("viaggia")
	G.S.seen[13]=true; G.M.apri("viaggia"); await sec(.2); carta("Rione"); await sec(.2); await libero(); await sec(.3); ok("viaggio al monte",G.zona=="monte" and G.modo=="gioco",G.zona)
	G.S.seen[9]=true; G.viaggia_focara(9); var l9=await libero(); await sec(.3); ok("viaggio a Otranto",G.zona=="salento",[G.zona,G.modo,l9,G.passo_f,G.nero]); G.S.boss.leucasia=true; G.S.npc.finale=1; G.S.npc.nome=1; G.scena("risveglio",G.fine); await sec(1.5); await foto("finale"); G.M._fine_scena(); await libero(); await sec(4); await foto("fine"); ok("fine",G.modo=="fine"); carta("Ricomincia"); await sec(2); ok("piu' dura",G.modo=="gioco" and G.S.ng==1 and G.S.boss.is_empty(),G.zona); await foto("ng")
