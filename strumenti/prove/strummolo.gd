extends "base.gd"
# tempo 90
# lo strummolo: si trova nei vicoli di Peschici, spago corto e lungo, gira, si richiama, tasti di prima
func tieni(s:float): G.premi("lancio"); await aspetta(s); G.lascia("lancio")
func nemico(x,z)->Nemico: var e:=Nemico.new(); G.add_child(e); e.nasci(G,"galeotto",Vector3(x,0,z),PI,false,99); G.E.append(e); e.ai="chase"; e.cd=99; e.d.spd=0; e.mx=900; e.hp=900; return e
func prova():
	nuova(); await sec(.3); solo(null); G.premi("lancio"); await aspetta(.1); ok("senza strummolo non succede niente",G.P.st=="move" and not G.ST.visible,G.P.st); G.lascia("lancio")
	var r:Dictionary=G.C.scheda("strummolo"); vai(r.x-1.2,r.z,1.5); solo(null); await sec(.5); await foto("a_terra"); ok("e' nel vicolo",G.azione_ora!=null and G.azione_ora[0]=="Raccogli l'oggetto",G.azione_ora); G.premi("act"); await sec(.5); await foto("preso"); ok("  preso",G.ha("strummolo"))
	vai(0,-402); G.S.boss.dama=true; G.popola(); solo(null); G.hud.rqT=0; await sec(.4); await foto("in_cintura"); var P=G.P; P.inv=99; var e:=nemico(0,-396.5); P.metti(Vector3(0,0,-402),0); G.cy=.5
	G.premi("lancio"); await aspetta(.35); ok("avvolge",P.st=="fila",P.st); await foto("avvolge"); await aspetta(.35); G.lascia("lancio"); ok("  vola",await fino(func(): return G.ST.st=="vola",2)); await foto("vola"); await fino(func(): return G.ST.st=="gira",2); var h:float=e.hp; ok("colpo pieno",h<e.mx-10,e.mx-h); await aspetta(.5); await foto("gira"); await aspetta(1.2)
	ok("  girando punge",e.hp<h-5,h-e.hp); ok("  senza bloccarlo",e.st=="move",e.st); h=e.hp; P.metti(Vector3(0,0,-402),0); e.metti(Vector3(0,0,-399),PI); G.ST.pos=Vector3(0,G.T.quota(0,-395),-395); G.premi("lancio"); await aspetta(.08); await foto("torna"); ok("richiamato colpisce chi sta in mezzo",await fino(func(): return G.ST.pronto(),2) and e.hp<h-10,h-e.hp); G.lascia("lancio")
	ok("  non riparte da solo",P.st=="move",P.st); await aspetta(.3); solo(null)
	await tieni(.2); await fino(func(): return G.ST.st=="gira",2); ok("spago corto: va vicino",P.dist(G.ST)>=0 and Vector2(G.ST.pos.x-P.position.x,G.ST.pos.z-P.position.z).length()<3.6 and not G.ST.piena); await aspetta(.6); await foto("tiriteppola"); ok("  e cade presto",await fino(func(): return G.ST.pronto(),4))
	await tieni(.7); await fino(func(): return G.ST.st=="gira",2); var t0:float=G.now; await fino(func(): return G.ST.pronto(),9); ok("tutto avvolto gira a lungo",G.now-t0>4 and G.now-t0<7,G.now-t0)
	await aspetta(.4); G.premi("lancio"); await aspetta(.3); G.premi("dodge"); await aspetta(.05); ok("si puo' schivare avvolgendo",P.st=="dodge",P.st); G.lascia("lancio"); await aspetta(.9); ok("  e non parte",G.ST.pronto() and P.st=="move",[G.ST.st,P.st])
	await tieni(.7); await fino(func(): return G.ST.st=="gira",2); vai(0,-60); ok("cambiando luogo torna in cintura",G.ST.pronto())
	Salva.O.pad={guard="A4",light="B10"}; ok("non ruba un tasto gia' scelto",Salva.tasti("pad").lancio=="B7",Salva.tasti("pad").lancio); Salva.O.pad={}; ok("  di suo e' L2",Salva.tasti("pad").lancio=="A4"); Salva.applica_tasti()
	var ev:=InputEventJoypadMotion.new(); ev.axis=JOY_AXIS_TRIGGER_LEFT; ev.axis_value=1; Input.parse_input_event(ev); await sec(.3); ok("L2 vero avvolge",P.st=="fila",P.st); ev=ev.duplicate(); ev.axis_value=0; Input.parse_input_event(ev); await sec(.3); ok("  e lasciandolo parte",not G.ST.pronto(),G.ST.st)
