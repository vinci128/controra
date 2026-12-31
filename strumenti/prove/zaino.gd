extends "res://strumenti/prove/base.gd"
# tempo 80
# vesti, amuleti, aspetto, tempra, casse, bestiario, schede dello zaino
func prova():
	nuova(); G.S.boss={dama=true}; vai(-9,-391.8,PI); solo(null); await sec(.5); var D:=Terreno.gioco()
	ok("ogni veste ha effetti noti",D.vesti.all(func(q): return q.eff.keys().all(func(k): return D.effetti.has(k)) and q.svg and q.m))
	ok("ogni creatura e' nel bestiario",D.et.keys().all(func(k): return D.best.any(func(q): return q.id==k))); ok("ogni pagina ha un luogo",D.pag.all(func(p): return not p.has("id") or D.luoghi.any(func(l): return l.a==p.a)))
	var dov:={}; for q in D.casse: if q.d.has("veste"): dov[q.d.veste]=1
	ok("ogni veste nelle casse esiste",dov.keys().all(func(k): return Robe.di(k).size()>0))
	# cassa
	var a=G.C.azione(); ok("la cassa si apre",a!=null and a[0]=="Apri la cassa",a); a[1].call(); await aspetta(1); ok("ferro e lacrime",G.S.ferro==1 and G.S.tears==250,[G.S.ferro,G.S.tears]); ok("resta aperta",G.C.azione()==null or G.C.azione()[0]!="Apri la cassa"); G.popola(); await fr(3); ok("anche dopo",G.C.cas.any(func(q): return q.q.id=="corte" and q.ap))
	# vesti: numeri e corpo
	var v0:float=G.vita(); var m0=G.P.vis.get_node("Skeleton3D/Corpo").mesh; G.C.veste("catene"); G.S.eq.busto="catene"; G.P.vesti(); ok("casacca: piu' vita",G.vita()==v0+16,G.vita()); ok("il corpo cambia",G.P.vis.get_node("Skeleton3D/Corpo").mesh!=m0); ok("recupero ridotto",is_equal_approx(G.per("regen"),.93),G.per("regen"))
	var ma:Array=D.vesti.filter(func(q): return q.s in ["testa","busto"]); for q in ma: G.S.eq[q.s]=q.id; G.P.vesti(); ok("corpo %s"%q.id,G.P.vis.get_node("Skeleton3D/Corpo").mesh.get_surface_count()>0)
	G.S.eq.manto="nessuno"; G.P.vesti(); ok("senza mantello",not G.P.mantello.visible); G.S.eq.manto="vela"; G.P.vesti(); ok("con la vela",G.P.mantello.visible); G.S.eq={testa="cappellaccio",busto="giubba",manto="rosso",am=["","",""]}; G.P.vesti()
	# amuleti: posti che crescono
	for q in D.vesti: if not G.S.robe.has(q.id): G.S.robe.append(q.id)
	G.S.boss={}; G.S.eq.am=["santino","lupo",""]; ok("un posto solo all'inizio",Robe.posti(G.S)==1 and G.per("parata")>1 and Robe.eff(G.S,"sangue")==0); G.S.boss={dama=true}; ok("due dopo un boss",Robe.posti(G.S)==2 and Robe.eff(G.S,"sangue")==5)
	Robe.metti(G.S,"am","santino",1); ok("un amuleto sta in un posto solo",G.S.eq.am==["","santino",""],G.S.eq.am)
	# colpi
	G.S.eq.am=["","",""]; var d0:float=G.danno(); G.S.temp.normanna=2; ok("tempra",is_equal_approx(G.danno()/d0,1.16),G.danno()/d0); G.S.w="murgia"; ok("solo per quella lama",is_equal_approx(G.danno(),d0)); G.S.w="normanna"; G.S.temp={}
	var e:=Nemico.new(); G.add_child(e); e.nasci(G,"contadino",G.P.position+Vector3(0,0,2),PI,false,900); G.E.append(e); ok("mai visto",G.grado_di("contadino")==0); e.sveglia(); ok("visto",G.grado_di("contadino")==1); e.hp=1; e.ferisci(50,0,false,false); await aspetta(.3); ok("battuto",G.grado_di("contadino")==2 and G.S.best.contadino==1,G.S.best); G.S.best.contadino=12; ok("conosciuto",G.grado_di("contadino")==4)
	# menu
	G.S.boss={dama=true}; G.S.tears=5000; G.S.ferro=3; await aspetta(1); G.E.clear(); G.hud.pagT=0; G.pausa("taccuino"); await sec(.4); ok("si apre su Addosso",G.M.scheda=="addosso"); await foto("addosso"); carta("posto busto"); await sec(.2); ok("scelta",G.M.posto=="busto"); carta("veste corazza"); await sec(.3); ok("indossata",G.S.eq.busto=="corazza" and G.M.posto=="")
	carta("posto am1"); await sec(.2); carta("veste seppia"); await sec(.2); ok("amuleto messo",G.S.eq.am[1]=="seppia",G.S.eq.am)
	for s in ["zaino","aspetto","creature","luoghi"]: G.M.gira_scheda(1); await sec(.5); ok("scheda "+s,G.M.scheda==s and G.M.primo!=null,G.M.scheda); await foto(s)
	G.M._scheda("aspetto"); await sec(.2); carta("asp corpo 1"); await sec(.2); carta("asp cap 4"); await sec(.2); ok("aspetto salvato",Salva.partita().asp.corpo==1 and Salva.partita().asp.cap==4,G.S.asp); G.M._scheda("creature"); await sec(.2); carta("best elefante"); await sec(.2); ok("creatura scelta",G.M.chi=="elefante"); await foto("ignota")
	G.M.indietro(); await sec(.3); ok("si torna al gioco",G.modo=="gioco",G.modo); G.riposa(8); await libero(); await sec(.3); carta("tempra"); await sec(.2); ok("lama temprata",G.S.temp.normanna==1 and G.S.ferro==2 and G.S.tears==4750,[G.S.temp,G.S.ferro,G.S.tears]); carta("lv i"); await sec(.2); ok("Ingegno",G.S.lv.i==1 and G.ingegno()>1); await foto("fuoco")
	# partite vecchie
	var o=Salva.nuova(); for k in ["robe","eq","asp","temp","ferro","casse","best"]: o.erase(k)
	o.lv.erase("i"); o.boss={dama=true}; var n:=Salva.aggiusta(JSON.parse_string(JSON.stringify(o))); ok("partita vecchia",n.eq.busto=="giubba" and n.lv.i==0 and n.best.dama==1 and n.asp.pelle is int,n.best)
	G.piu_dura(); await libero(); ok("la partita piu' dura tiene tutto",G.S.eq.busto=="corazza" and G.S.temp.normanna==1 and G.S.robe.size()==D.vesti.size() and G.S.casse==[])
