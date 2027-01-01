extends "base.gd"
# tempo 110
# lame da trovare, indole e Arte di ognuna, effetti degli oggetti chiave, lacrime a terra, suoni e avvisi
var b
func pronto(d:=1.6):
	b.set_st("move"); b.an.az=null; b.cd=99; b.sg=0; b.sgt=0; b.rdy=0; b.hp=b.mx; b.inv=0; b.metti(Vector3(0,0,2232+d),PI); G.P.metti(Vector3(0,0,2232),0); G.P.libero(); G.P.hp=100; G.P.reg=0; G.P.stm=100; G.P.inv=0; G.P.fab=100; G.P.ritmo=0; G.P.combo_t=0; G.P.combo=0; G.P.schT=-9; G.I.buf=""; G.I.guard=false; G.now+=1; await aspetta(.15)
func colpo(d:=1.6,prima:=Callable())->float:
	await pronto(d); if prima.is_valid(): prima.call()
	var h:float=b.hp; G.premi("light"); await aspetta(.55); return h-b.hp
func usa(w): G.S.w=w; G.P.lama(w)
func prova():
	nuova(); await sec(.3); ok("si parte con tre lame",G.S.lame.size()==3)
	var v:=Salva.nuova(); v.erase("lame"); v.boss={tarantata=true}; ok("partite vecchie: tre lame, piu' quella della Tarantata",Salva.aggiusta(v).lame==["normanna","saracena","murgia","falce"])
	for q in Terreno.gioco().lame:
		vai(q.x,q.z-1.5); G.S.items=range(Terreno.gioco().items.size()); solo(null); if q.has("dopo"): G.S.boss[q.dopo]=true
		G.C.prepara(); await sec(.8); await foto("terra_"+q.id); ok("a terra "+q.id,G.azione_ora!=null and G.azione_ora[0]=="Raccogli la lama",G.azione_ora); G.premi("act"); await sec(.5); await foto("presa_"+q.id); ok("  presa",G.S.lame.has(q.id) and G.C.lam.is_empty()); G.C.prepara(); ok("  una volta sola",G.C.lam.is_empty()); if q.has("dopo"): G.S.boss.erase(q.dopo)
	vai(19,-1130); G.popola(); var c=null
	for e in G.E: if e.capo and e.tipo=="galeotto": c=e
	solo(c); c.ferisci(99999,1,false,false); await aspetta(.3); ok("il capo dei galeotti lascia il ceppo",G.S.lame.has("ceppo"))
	vai(0,2215); await sec(.2); G.metti(0,2229,0); await sec(.4); b=G.boss; solo(b); b.sveglia(); b.d.spd=0
	for w in Terreno.gioco().armi:
		usa(w); var x:=await colpo(); await foto("lama_"+w); await pronto(); b.hp=b.mx; var h:float=b.hp; G.premi("art"); await fino(func(): return G.P.st=="atk",1); await aspetta(.7); await foto("arte_"+w); await fino(func(): return G.P.st=="move",4); var y:float=h-b.hp; ok("%s: Colpo e Arte"%w,x>8 and y>40,[x,y])
	usa("fiocina"); var vic:=await colpo(1.5); var lon:=await colpo(3.6); ok("fiocina piu' forte da lontano",lon>vic*1.2,[vic,lon])
	usa("coltello"); var sen:=await colpo(); var dop:=await colpo(1.6,func(): G.P.schT=G.now); ok("coltello dopo la schivata",dop>sen*1.6,[sen,dop])
	usa("falce"); var fr:=await colpo(); var cal:=await colpo(1.6,func(): G.P.ritmo=20); ok("falce a ritmo",cal>fr*1.25,[fr,cal])
	var gua=func(): b.set_st("guard"); b.gd=9
	usa("murgia"); var p1:=await colpo(1.6,gua); usa("ceppo"); var p2:=await colpo(1.6,gua); ok("il ceppo passa la guardia",p2>p1*4,[p1,p2]); usa("normanna")
	# oggetti chiave
	var P=G.P; var A=b.d.atk[0]; G.S.rel=["ala"]; await pronto(); P.fab=0; P.set_st("dodge"); P.schOk=false; P.subisci(b,20); P.subisci(b,20); ok("ala",P.fab==16 and P.hp==100,P.fab)
	G.S.rel=["pinnacolo"]; await pronto(); P.scampo=false; P.subisci(b,500); ok("pinnacolo regge",P.hp==1 and P.st!="dead"); P.inv=0; G.S.rel=["tessera"]; G.S.tears=101; P.subisci(b,500); ok("tessera",P.st=="dead" and G.S.tears==50 and G.S.lost.n==51,[G.S.tears,G.S.lost]); await fino(func(): return G.modo=="gioco" and P.st=="move" and G.nero<.05,10); ok("rinascita",P.hp>50 and not P.scampo)
	vai(0,2215); await sec(.2); G.metti(0,2229,0); await sec(.4); b=G.boss; solo(b); b.sveglia(); b.d.spd=0
	G.S.rel=["conchiglia"]; await pronto(); P.hp=10; P.oil=3; G.premi("heal"); await aspetta(1); ok("conchiglia",absf(P.hp-62)<1,P.hp)
	G.S.rel=["ferro"]; var q1:=await colpo(1.6,func(): P.fresca=G.now); var q2:=await colpo(); ok("ferro: piu' forte dopo il cambio di lama",absf(q1/q2-1.3)<.01,[q1,q2])
	G.S.rel=["anello"]; var pie:=await colpo(); var poca:=await colpo(1.6,func(): P.hp=20); ok("anello",absf(poca/pie-1.2)<.01,[pie,poca])
	G.S.rel=["tamburello"]; var t3:=await colpo(1.6,func(): P.combo=1; P.combo_t=G.now+1); G.S.rel=[]; var t0:=await colpo(1.6,func(): P.combo=1; P.combo_t=G.now+1); ok("tamburello",absf(t3/t0-1.25)<.01,[t0,t3])
	G.S.rel=["corda"]; await pronto(); var e:=Nemico.new(); G.add_child(e); e.nasci(G,"pescatore",Vector3(1.8,0,2232),0,false,98); G.E.append(e); e.ai="chase"; e.cd=99; G.premi("guard"); P.subisci(b,20); ok("corda",e.st=="hit" and P.hp==100,e.st); G.lascia("guard")
	G.S.rel=["chiave"]; await pronto(); P.hp=50; e.metti(Vector3(0,0,2233.4),0); b.metti(Vector3(0,0,2240),PI); e.ai="idle"; e.set_st("move"); G.premi("light"); await aspetta(1.0); ok("chiave",absf(P.hp-62)<1 and e.st=="dead",[P.hp,e.st])
	# suoni e avvisi
	await pronto(); b.metti(Vector3(1.5,0,2224.5),0); G.cy=0; G.mira=null; b.attacca(A); b.verso_suo(); await aspetta(.3); ok("avviso alle spalle",G.hud.minaccia(b)); await aspetta(.35); await foto("avviso"); var vi:=false
	for s in G.voci3: vi=vi or s.stream!=null and s.position.distance_to(b.position)<4
	ok("i suoni del nemico partono da lui",vi); b.metti(Vector3(0,0,2236),PI); b.attacca(A); await aspetta(.2); ok("davanti nessun avviso",not G.hud.minaccia(b))
	ok("lacrime a terra",[Cose.lacrime_a_terra(-600),Cose.lacrime_a_terra(2050),Cose.lacrime_a_terra(90),Cose.lacrime_a_terra(1120)]==[220,330,440,770])
	G.boss=null; solo(null); G.S.lame=Terreno.gioco().armi.keys(); G.S.rel=Terreno.gioco().rel.map(func(r): return r.id); G.pausa("taccuino"); await sec(.4); G.M.sc.scroll_vertical=250; await fr(3); await foto("zaino"); G.torna()
	await sec(2); var z0:float=G.mare.volume_db; vai(0,-1130); await sec(3); ok("il mare tace nelle segrete",z0>-30 and G.mare.volume_db<-55,[z0,G.mare.volume_db])
	G.piu_dura(); await libero(); ok("le lame restano nella partita piu' dura",G.S.lame.size()==Terreno.gioco().armi.size())
