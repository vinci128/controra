extends "base.gd"
# tempo 75
# i sogni. Varianti: piazza, specchio, albero, colle (la pelle del montone), peso (scazzamurill sul petto), monti (miraggio)
func risp(k:String):
	for i in 8:
		if G.modo!="dialogo": return
		var c:Array=G.M.R.find_children("*","Carta",true,false).map(func(q): return q.chiave)
		if k and c.any(func(x): return x.begins_with(k)): carta(k); return
		for x in ["Avanti","Addio","Basta"]: if c.any(func(y): return y.begins_with(x)): carta(x); break
		await fr(3)
func dorme(f:int,id:String):
	G.S.seen[f]=true; G.S.fire=f; G.entra(Terreno.zona_di(G.F(f).z)); G._rinasci(); G.torna(); G.riposa(f); await libero(); await sec(.3); await foto("menu_"+id); ok("si puo' dormire: "+id,G.M.R.find_children("*","Carta",true,false).any(func(c): return c.chiave=="pelle"))
	carta("pelle"); await fr(2); await libero(); await sec(.3); ok("  si sogna",G.vi!=null and G.vi.q.id==id and G.modo=="gioco",[G.modo,G.zona]); ok("  niente nemici del luogo",G.E.size()==(1 if G.vi.q.has("mini") else 0) and G.C.ogg.is_empty(),G.E.size())
func sveglio(f:int): ok("  ci si sveglia alla focara",await fino(func(): return G.vi==null,25) and await libero() and Vector2(G.P.position.x-G.F(f).x,G.P.position.z-G.F(f).z).length()<4,G.P.position)
func prova(): Engine.time_scale=2; await call(variante if variante else "piazza")
func piazza():
	nuova(); var r=Terreno.gioco().rel.filter(func(q): return q.id=="pelle")[0]; vai(r.x+1,r.z); G.popola(); solo(null); await aspetta(.2); await foto("pelle"); G.premi("act"); await aspetta(.2); ok("la pelle si raccoglie",G.ha("pelle")); G.S.tears=300; G.S.npc.folletto=3; var e0:float=G.amb.tonemap_exposure; var l0:float=G.base_l.a
	# piazza
	await dorme(5,"piazza"); await sec(1); await foto("piazza"); var V=G.vi; G.metti(-24,-483.2,PI); await sec(.5); await foto("piazza2"); ok("quattro seduti",V.L.size()==4)
	for e in V.L:
		if e.p.has("falsa"): continue
		G.metti(lerpf(e.p.x,-24,.35),lerpf(e.p.z,-486.5,.35),0); await aspetta(.15); ok("  si parla: "+e.p.id,G.azione_ora!=null,G.azione_ora); G.premi("act"); await sec(.6); await foto("d_"+e.p.id); await risp("Questa sedia"); await fr(3); ok("    accusa sbagliata",V.vuota==null and G.M.DL.r.size()==1); await risp(""); await fr(3); ok("    resta seduto",G.modo=="gioco" and e.a.an.fermo==&"Sitting_Idle")
	var e=V.L[3]; G.metti(lerpf(e.p.x,-24,.35),lerpf(e.p.z,-486.5,.35),0); await aspetta(.15); G.premi("act"); await sec(.5); await foto("d_falsa"); await risp("Questa sedia"); await fr(3); await risp(""); await fr(4); ok("la falsa Mena sparisce",V.vuota!=null and e.a==null and G.modo=="gioco",G.modo)
	await aspetta(.2); ok("  la sedia e' libera",G.azione_ora!=null and G.azione_ora[0]=="Siediti"); G.premi("act"); await aspetta(1.6); await foto("seduto"); await sveglio(5); await aspetta(4); ok("  premio",G.S.robe.has("paglia") and G.S.tears==700 and G.S.npc.get("v_piazza")==1,[G.S.robe,G.S.tears])
	ok("  tornano i nemici e le cose",G.E.size()>3 and G.P.an.fermo==&"Sword_Idle")
	# dal monte non risponde ancora; poi la spiaggia
	G.S.seen[13]=true; G.viaggia_focara(13); await libero(); await sec(.2); ok("la luce torna com'era",absf(G.amb.tonemap_exposure-e0)<.01 and G.base_l.a==l0,[G.amb.tonemap_exposure,e0]); G.riposa(13); await libero(); await sec(.2); ok("Calcante vuole due sogni",not G.M.R.find_children("*","Carta",true,false).any(func(c): return c.chiave=="pelle")); await foto("menu_chiuso"); G.alzati(); await fr(3)
func albero(): # Otranto: cinque tessere, chi le perde si sveglia
	nuova("murgia"); G.S.rel=["pelle"]; G.S.tears=0; G.S.npc.v_piazza=1; await dorme(9,"albero"); var V=G.vi; await foto("albero"); G.P.inv=9999; ok("cinque tessere",V.tess.size()==5); G.metti(0,1004.6,0); await aspetta(.2); G.premi("act"); await sec(.5); await foto("monaco"); await risp(""); await fr(3); ok("  non e' finita",not V.vinta)
	for i in 5:
		var e=V.tess[0]; G.metti(e.x,e.z-.8,0); await aspetta(.15); ok("  tessera %d"%i,G.azione_ora!=null and G.azione_ora[0]=="Raccogli la tessera",G.azione_ora); G.premi("act"); await aspetta(.4); ok("    si sveglia qualcuno",G.E.size()==i+1,G.E.size()); if i==3: await foto("elefante")
	for e in G.E: e.cd=99; e.inv=0; e.ferisci(99999,1,false,false)
	await sec(1.5); G.metti(0,1004.6,0); await aspetta(.2); G.premi("act"); await sec(.5); await risp(""); ok("  finita",V.vinta); await sveglio(9); await aspetta(4); ok("  premio",G.S.robe.has("squadra") and G.S.npc.get("v_albero")==1,[G.S.robe,G.S.tears])
func specchio():
	nuova("murgia"); G.S.rel=["pelle"]; G.S.tears=700; await dorme(12,"specchio"); var n=G.E[0]; await aspetta(.3); ok("il doppio ha la tua lama",n.tipo=="doppio" and n.d.atk.size()==5 and n.d.reach==Terreno.gioco().armi.murgia.reach); await foto("specchio"); var x0:Vector2=G.su_schermo(n.mid()); G.metti(0,2236.5,0); G.P.inv=9999; await aspetta(.6); ok("  si sveglia",n.ai=="chase" and G.mini==n); await foto("doppio"); n.cd=99; n.set_st("move")
	for i in n.d.atk.size(): n.metti(G.P.position+Vector3(0,0,2.6),PI); n.attacca(n.d.atk[i]); await aspetta(n.d.atk[i].hits[0].t+.02); await foto("doppio_%d"%i); await fino(func(): return n.st!="atk",6); ok("  mossa %d"%i,n.st=="move" or n.st=="hit",n.st); n.cd=99
	G.P.metti(Vector3(0,0,2236)+Vector3(0,0,-16),0); await aspetta(.3); ok("  non si esce mentre ti insegue",G.vi!=null and not G.vi.finita and G.P.position.z>2220.5,G.P.position)
	G.metti(0,2236,0); n.set_st("move"); n.cd=99; n.hp=n.mx*.45; var h0:float=n.hp; await aspetta(.5); ok("  a meta' beve",n.lit and n.hp>h0)
	G.P.inv=0; G.P.hp=1; var d0:int=G.S.deaths; G.P.subisci(n,50,{fury=true}); await aspetta(.3); ok("  in sogno non si muore",G.P.st=="dead" and G.S.deaths==d0 and G.S.tears>=700 and G.S.lost==null,[G.P.st,G.S.tears]); await sveglio(12); ok("  e si puo' rifare",G.S.npc.get("v_specchio",0)==0)
	await dorme(12,"specchio"); n=G.E[0]; n.sveglia(); G.P.inv=9999; n.inv=0; n.st="move"; n.cd=99; n.hp=1; n.ferisci(50,0,false,false); await aspetta(5); await foto("doppio_fine"); await sveglio(12); await aspetta(3.5); ok("doppio battuto",G.S.npc.get("v_specchio")==1 and G.S.robe.has("coccio") and G.S.ferro==2,[G.S.npc,G.S.ferro])
func colle():
	nuova(); G.S.rel=["pelle"]; G.S.npc={v_piazza=1,v_specchio=1}; await dorme(13,"colle"); var n=G.E[0]; await aspetta(.3); await foto("colle"); G.P.inv=9999; G.metti(55,2660,PI/2); await aspetta(.8); ok("Calcante si sveglia",n.ai=="chase",n.ai); n.cd=99; n.set_st("move"); await foto("calcante")
	for i in n.d.atk.size():
		n.lit=true; n.metti(Vector3(59,0,2660),-PI/2); G.metti(55.5,2660,PI/2); G.P.inv=9999; n.set_st("move"); n.attacca(n.d.atk[i]); await aspetta(n.d.atk[i].hits[-1].t+.02); await foto("calcante_%d"%i)
		if i==7: await aspetta(1.15); await foto("gregge")
	await fino(func(): return n.st!="atk",6); n.metti(Vector3(58,0,2660),-PI/2); G.metti(55.5,2660,PI/2); G.P.inv=9999; var vis:=0; n.gian=0
	for i in 3:
		n.cd=99; G.premi("light"); await aspetta(.15)
		if n.balzo: vis=i+1
		await aspetta(.35)
	ok("il terzo Colpo di fila lo vede arrivare",vis==3,[vis,n.gian,n.gia]); await aspetta(1); n.inv=0; n.exec=false; n.st="move"; n.cd=99; n.hp=1; n.ferisci(50,0,false,false); await aspetta(6.5); await foto("risposta"); await sveglio(13); await aspetta(3.5); ok("Calcante battuto",G.S.npc.get("v_colle")==1 and G.S.robe.has("montone") and G.S.ferro==3)
	G.S.eq.testa="montone"; G.P.vesti(); await sec(.3); await foto("corna"); G.riposa(13); await libero(); await sec(.2); await foto("menu_fine"); G.alzati(); await fr(2); G.pausa("taccuino"); G.M.scheda="creature"; G.M.chi="calcante"; G.M.apri("taccuino"); await sec(.4); await foto("bestiario"); G.torna()
	G.sogna("piazza"); await fr(2); await libero(); G.titolo(); await sec(.6); ok("dal sogno si torna al titolo",G.vi==null and G.modo=="titolo"); await foto("titolo")
	var s=Salva.aggiusta(JSON.parse_string(JSON.stringify(Salva.partita()))); ok("il salvataggio regge",s.npc.v_colle==1 and s.npc.v_colle is int)
func riposo(f:int): G.morti={1:1}; G.riposa(f); await libero(); await sec(.1); G.alzati(); await fr(3); await libero()
func acchiappa(mx:=40.0)->bool:
	var t:float=G.now
	while G.now<t+mx and G.modo=="gioco" and G.S.npc.get("peso",0)==1 and G.C.peso and G.C.peso.a:
		var y:float=G.P.verso(G.C.peso.a); G.cy=y; G.I.x=0; G.I.y=1; G.I.run=G.P.stm>15
		if G.azione_ora and G.azione_ora[0]=="Acchiappalo": G.premi("act"); await fr(2)
		await process_frame
	G.I.x=0; G.I.y=0; G.I.run=false; return G.S.npc.peso==0
func peso():
	for f in [[13,1],[12,4],[16,1],[20,4]]:
		nuova(); G.S.seen[f[0]]=true; G.S.fire=f[0]; G._rinasci(); G.torna(); G.S.npc.folletto=f[1]; if f[1]==4: G.S.rel.append("zucchetto")
		G.S.npc.petto=1 if f[0]!=13 else 0; var f0:float=G.fiato(); G.S.npc.riposi=(3 if f[1]==4 or f[0]==13 else 7)-1; await riposo(f[0]); ok("peso alla focara %d"%f[0],G.C.peso!=null and G.S.npc.peso==1 and absf(G.fiato()-f0*.75)<.1,Peso.posti(G).size()); await aspetta(1.0); await foto("petto_%d"%f[0]); G.E.map(func(e): e.cd=99); solo(null)
		await fino(func(): return G.P.st=="move",8); await foto("scappa_%d"%f[0]); var t:float=G.now; ok("  si acchiappa",await acchiappa(),"in %.1f s"%(G.now-t)); ok("  il fiato torna",G.fiato()==f0)
		if f[1]==4: await sec(.5); await foto("zucchetto_%d"%f[0]); ok("  lo richiede",G.modo=="dialogo"); await risp("Ridagli" if f[0]==12 else "Tieniti"); await fr(3); await risp(""); await fr(3); ok("  scelta",G.modo=="gioco" and G.ha("zucchetto")==(f[0]==20) and G.S.npc.folletto==(3 if f[0]==12 else 4),[G.modo,G.S.npc])
	nuova(); G.S.fire=13; G._rinasci(); G.torna(); G.S.npc.folletto=5; G.S.npc.riposi=2; await riposo(13); ok("una volta viene anche da chi gliel'ha reso",G.C.peso!=null and G.S.npc.petto==1); await aspetta(1.0); G.E.map(func(e): e.cd=99); solo(null); await fino(func(): return G.P.st=="move",8); ok("  si acchiappa",await acchiappa()); await sec(.3); ok("  e si scusa",G.modo=="dialogo"); await foto("caldi"); for i in 3: if G.modo=="dialogo": G.M._prossima(); await fr(3)
	ok("  poi se ne va",G.modo=="gioco" and G.S.npc.peso==0,G.modo); await aspetta(3); G.C.peso=null
	G.S.npc.riposi=4; await riposo(13); ok("chi l'ha reso trova un regalo",G.S.bag.values().any(func(n): return n>0) and G.C.peso==null,G.S.bag); G.S.npc.folletto=0; G.S.npc.riposi=2; await riposo(13); ok("non capita a ogni riposo",G.C.peso==null)
	nuova(); G.S.fire=5; G.S.npc.folletto=3; G.S.npc.riposi=9; G._rinasci(); G.torna(); ok("a Peschici la prima volta non viene",not Peso.viene(G)); G.S.fire=6; G._rinasci(); ok("  nelle segrete si'",Peso.viene(G),Peso.posti(G).size())
	G.S.npc.petto=1; G.S.npc.pettoz=Peso.luogo(G); G.S.npc.riposi=9; G.S.npc.folletto=4; ok("  non torna nello stesso posto",not Peso.viene(G)); G.S.fire=12; G._rinasci(); ok("  nel posto dopo si'",Peso.viene(G))
	G.S.npc.peso=1; G.S.npc.riposi=0; G.S.npc.pettoz=Peso.luogo(G); await riposo(12); ok("chi non l'ha preso se ne libera riposando",G.S.npc.peso==0 and G.C.peso==null)
	nuova(); G.S.fire=13; G._rinasci(); G.torna()
	G.S.npc.riposi=0; G.morti={}; G.riposa(13); await libero(); ok("senza aver combattuto non conta",G.S.npc.riposi==0); G.alzati(); await fr(3)
func monti():
	nuova(); vai(33,990,PI/2); G.popola(); solo(null); G.cy=PI; G.cp=.1; await sec(.5); ok("il miraggio c'e'",G.aria.mir!=null and G.aria.mv>.9); G.cy=PI/2-.45; await sec(.4); await foto("miraggio"); G.cy=PI/2; await sec(.3); await foto("miraggio2"); await aspetta(7.5); ok("chi lo fissa lo perde",G.aria.mv<.05,[G.aria.mv,G.aria.fisso]); await foto("miraggio_via"); G.cy=-PI/2; await aspetta(20); ok("poi torna",G.aria.mv>.9,G.aria.mv); G.cy=PI/2-.45; G.metti(12,1192,PI/2); G.cy=PI/2-.45; await sec(.4); await foto("miraggio_leuca")
