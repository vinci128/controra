extends "base.gd"
# tempo 110
# Monte Sant'Angelo: le frecce di Gargano, il toro, la spada dell'Arcangelo, le pietre della grotta
func boss():
	solo(null); var e:=Nemico.new(); G.add_child(e); e.nasci(G,"gargano",Vector3(6,0,2789),PI,false,99); G.E.append(e); G.boss=e; e.ai="chase"; e.cd=99; return e
func freccia(e): # una freccia sola, dritta sul brigante
	G.X.pulisci(); e.cd=99; e.set_st("move"); e.inv=0; e.metti(Vector3(6,0,2789),PI); G.P.libero(.01); G.X.spara(e,{proj=1,freccia=1},20.0); return G.X.L[0]
func prova():
	nuova(); G.S.boss={pizzomunno=true}; vai(0,2604); await sec(.3); ok("zona",G.zona=="monte" and G.Z.get_node("Focare").get_child_count()==3)
	ok("partita vecchia: focare in piu'",Salva.aggiusta({lv={v=0,r=0,f=0,t=0},npc={},bag={},boss={},items=[],rel=[],lame=[],seen=range(13).map(func(_i): return true),tears=1.0,fire=11.0,oil=3.0,deaths=0.0,ng=0.0}).seen.size()==Terreno.gioco().focare.size())
	vai(6,2778); await sec(.4); ok("nella grotta fa buio",G.sotto()); var e=boss(); G.mira=null; var P=G.P; P.inv=0; await aspetta(1.2)
	# parata perfetta: torna a lui
	var h0:float=e.hp; var s=freccia(e); P.yaw=0; await fino(func(): return s.n.position.distance_to(P.position+Vector3.UP*1.1)<3.0,3); G.I.guard=true; G.I.gT=G.now; await fino(func(): return s.own or P.hp<100,2); ok("freccia respinta",s.own,P.hp); await foto("respinta"); await aspetta(.8); G.I.guard=false; ok("  colpisce Gargano",e.hp<h0,[h0,e.hp]); var d1:float=h0-e.hp
	G.S.rel.append("freccia"); h0=e.hp; e.sg=0; e.rdy=0; s=freccia(e); P.metti(Vector3(6,0,2778),0); P.inv=0; await fino(func(): return s.n.position.distance_to(P.position+Vector3.UP*1.1)<3.0,3); G.I.guard=true; G.I.gT=G.now; await aspetta(.9); G.I.guard=false; ok("  col ricordo fa il doppio",absf((h0-e.hp)/d1-2)<.1,[d1,h0-e.hp])
	# schivata: si volta e ferisce chi trova
	P.metti(Vector3(6,0,2778),0); P.hp=100; h0=e.hp; e.sg=0; e.rdy=0; s=freccia(e); P.metti(Vector3(9,0,2778),0); e.cd=99; ok("schivata, si volta",await fino(func(): return s.torna,4)); await foto("si_volta"); P.metti(Vector3(6,0,2792.5),PI); s.v=(P.position+Vector3.UP*1.1-s.n.position).normalized()*14; await aspetta(1.5); ok("  Gargano in mezzo la prende",e.hp<h0,[h0,e.hp,s.l]); 
	# il toro
	G.X.pulisci(); e.metti(Vector3(6,0,2789),PI); P.metti(Vector3(6,0,2780),0); P.inv=0; P.hp=100; G.X.cavalcata(e,20.0); ok("il toro carica tre volte",G.X.L.size()==3,G.X.L.size()); await aspetta(1.25); await foto("toro"); await aspetta(3.2); ok("  chi sta fermo le prende",P.hp<100,P.hp); ok("  e poi se ne va",G.X.L.is_empty(),G.X.L.size())
	# le pietre
	solo(null); G.boss=null; P.libero(.01); P.hp=100; var a:=Nemico.new(); G.add_child(a); a.nasci(G,"longobardo",Vector3(6,0,2783),PI,false,99); G.E.append(a); a.ai="chase"; a.cd=99; await aspetta(.3); G.C.dai("pietra",1); G.S.uso="pietra"; G.premi("uso"); await aspetta(.45); await foto("pietra"); ok("la pietra fa vacillare",a.sg>30 and a.st=="hit" and G.S.bag.pietra==0,[a.sg,a.st]); solo(null)
	# la spada compare solo dopo
	G.C.prepara(); ok("prima, niente spada",not G.C.lam.any(func(q): return q.q.id=="michele")); G.S.boss.gargano=true; G.C.prepara(); vai(6,2794.4); await aspetta(.3); await foto("spada_a_terra"); G.premi("act"); await aspetta(.3); ok("la spada si raccoglie",G.S.lame.has("michele")); G.S.w="michele"; P.lama("michele")
	P.luceT=-9; var k0:float=P.indole(1); P.a={}; P.luceT=G.now+2; ok("dopo una parata brucia",is_equal_approx(P.indole(1),k0*1.5),[k0,P.indole(1)]); P.a=null
	G.hud.rqT=0; P.fab=300; P.libero(.01); G.premi("art"); await aspetta(.4); await foto("arte"); ok("Arte Folgore",P.st=="atk" and P.a.has("art"),P.st)
