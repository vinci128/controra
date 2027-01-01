extends "base.gd"
# tempo 80
# boss che crescono, bagno della lama, partita piu' dura (nemici di altri posti, mosse in piu'), chi si e' aiutato nel finale
func boss(t:String)->Nemico: var e:=Nemico.new(); G.add_child(e); e.nasci(G,t,Vector3(0,0,5204),PI,false,99); return e
func prova():
	nuova(); vai(0,5190); G.popola(); solo(null); G.boss=null; var a:=boss("gargano"); G.S.boss={dama=true,pizzomunno=true,cavaliere=true}; var b:=boss("gargano"); ok("tre boss caduti: +24% di vita",absf(b.mx/a.mx-1.24)<.001 and b.dk>a.dk,[a.mx,b.mx]); G.S.boss.gargano=true; var c:=boss("gargano"); ok("  se' stesso non conta",c.mx==b.mx)
	ok("nella prima partita niente mosse in piu'",b.d.atk.all(func(x): return not x.has("ng")))
	for e in [a,b,c]: e.queue_free()
	G.S.ng=1; G.S.boss={}; var z0:=Engine.time_scale
	for t in ["dama","pizzomunno","gargano","diomede","tauro","cavaliere","tarantata","leucasia"]:
		var e:=boss(t); G.E=[e]; G.boss=e; e.ai="chase"; e.cd=99; var M:Array=e.d.atk.filter(func(x): return x.has("ng")); ok(t+": una mossa in piu'",M.size()==1); G.metti(0,5200,0); G.P.inv=99; Engine.time_scale=2; await aspetta(.2); e.attacca(M[0]); await aspetta(M[0].hits[-1].t+.1); await foto("ng_"+t); ok("  finisce",await fino(func(): return e.st!="atk",5),e.st); Engine.time_scale=z0; G.X.pulisci(); G.E=[]; G.boss=null; e.queue_free(); await fr(2)
	G.S.npc={}; var L:Array=Terreno.gioco().spawn
	for z in Terreno.gioco().scambi: # ogni zona ha gente di altri posti, e si carica senza errori
		G.entra(z); G.popola(); var n:int=G.E.filter(func(e): return e.id>=0 and e.id<1000 and e.tipo!=L[e.id][0]).size(); ok("piu' dura, "+z+": gente nuova",n>0,n); var n0:int=G.E.size(); G.S.ng=0; G.popola(); ok("  tanti quanti prima",G.E.size()==n0 and G.E.all(func(e): return e.id<0 or e.id>=1000 or e.tipo==L[e.id][0]),[n0,G.E.size()]); G.S.ng=1
	# il bagno
	nuova("murgia"); G.S.ferro=20; G.S.tears=9000; vai(-24,-488); solo(null); G.riposa(5); await sec(.4); var H:=func(k): return G.M.R.find_children("*","Carta",true,false).any(func(q): return q.chiave==k)
	ok("senza tempra niente bagno",not H.call("bagno sale")); G.S.temp.murgia=2; G.M.apri("fuoco"); await fr(3); ok("  alla seconda si'",H.call("bagno sale")); await foto("bagni"); carta("bagno sale"); await fr(3); ok("  fatto",G.S.bagni.murgia=="sale" and G.S.ferro==16 and G.S.tears==8400 and Robe.eff(G.S,"stag")==18,[G.S.ferro,Robe.eff(G.S,"stag")]); G.impugna("normanna"); ok("  solo per quella lama",Robe.eff(G.S,"stag")==0)
	var s:Dictionary=JSON.parse_string(JSON.stringify(G.S)); s.erase("bagni"); ok("  partita vecchia",Salva.aggiusta(s).bagni=={}); ok("  nel salvataggio",Salva.partita().bagni.murgia=="sale"); G.torna()
	# gli aiuti
	ok("nessun aiuto, nessuno",Sogno.aiutati(G.S).is_empty()); G.S.npc={baborca=4,fiordaliso=4,campanaccio=2,nunzia=2,serraglia=2,rocco=3,puparo=2,masciara=2,cristalda=2,converso=2,nunziata=1}; var A:=Sogno.aiutati(G.S); ok("dieci aiutati",A.size()==10,A.size()); G.S.npc.campanaccio=3; ok("  le scelte si distinguono",Sogno.aiutati(G.S).any(func(q): return q.n=="Nunziata") and not Sogno.aiutati(G.S).any(func(q): return q.n=="il pastore"))
	for k in [3,4]: G.S.npc.baborca=k; ok("  la Baborca, gentile subito o dopo (%d)"%k,Sogno.aiutati(G.S).any(func(q): return q.n=="la Baborca"))
	G.S.npc.sogno=2; vai(0,5190); G.popola(); G.S.npc.finale=1; G.S.npc.nome=2; G.so.chiudi(); ok("scena",await fino(func(): return G.modo=="scena",6)); ok("  i sogni e la gente, in due quadri",G.M.SQ.size()==8 and G.M.SQ[2].has("svanisce") and G.M.SQ[6].has("giu"),G.M.SQ.size())
	for i in 24:
		await libero(); await sec(.35)
		if G.modo!="scena" or G.M.si>=7: break
		if G.M.si in [2,6]: ok("  quadro %d"%G.M.si,G.so.folla.size()>=5,G.so.folla.size()); await foto("fin_%d"%G.M.si)
		if G.M.si==2: await sec(6.5); await foto("fin_2_svanisce"); await sec(3); ok("  i sogni svaniscono",G.so.folla[0].find_children("*","GeometryInstance3D",true,false).all(func(m): return m.transparency>.98))
		G.M._avanti(); await fr(3)
	await sec(.5); await foto("fin_7"); ok("  l'ultimo quadro",G.M.si==7,G.M.si); G.M._fine_scena(); await libero(); G.torna()
	for fin in [1,2]: # chi ha conosciuto Nunziata ma non l'ha aiutata: il cambio
		var R:Array=Terreno.gioco().scene["risveglio" if fin==1 else "resta"].duplicate(true); G.S.npc={nunziata=1,campanaccio=2,finale=fin}; G.so.quadri(R,fin==1); var k:=R.size()-2; ok("  il cambio (%d)"%fin,R[k].p[1]>4000,R[k].p); G.M.scena([R[k]],G.torna); await libero(); await sec(1.0); await foto("turno_%d"%fin); G.M._fine_scena(); await libero()
