extends "base.gd"
# tempo 90
# mini boss indicati (variante): si svegliano nel loro posto, barra, meta' vita, ritirata, premio, non tornano
func prova():
	Engine.time_scale=2
	for q in Terreno.gioco().mini:
		if not q.t in variante.split(","): continue
		nuova(); G.S.boss={pizzomunno=true}; if q.has("se"): G.S.npc[q.se]=2; G.popola()
		vai(q.x,q.z-q.r-1.5) if Terreno.di(Terreno.zona_di(q.z)).dentro(q.x,q.z-q.r-1.5) else vai(q.x,q.z-3); var e=null
		for x in G.E: if x.mini and x.tipo==q.t: e=x
		ok("%s c'e'"%q.t,e!=null and e.d.has("raro")); solo(e); G.P.inv=9999; G.metti(q.x,q.z-2.5,0); await aspetta(.6); ok("si sveglia",e.ai=="chase",e.ai); ok("barra col nome",G.mini==e); ok("visto nel bestiario",G.grado_di(q.t)==1); await foto(q.t)
		e.cd=99; e.set_st("move"); e.hp=e.mx*.45; await aspetta(.5); ok("a meta' cambia",e.lit and e.st=="phase",e.st); await aspetta(3.4); ok("riprende",e.st!="phase",e.st)
		if q.t=="almissa": ok("si rialza saltando",e.mem.any(func(A): return A.has("finto")),e.mem.size())
		e.set_st("move"); e.cd=99
		if q.t=="serpe":
			e.metti(Vector3(q.x,0,q.z),PI); G.metti(q.x,q.z-2,0); G.P.inv=0; G.P.hp=100; G.P.oil=3; e.attacca(e.d.atk[0]); await aspetta(1.0); ok("beve l'olio",G.P.oil==2,G.P.oil); G.P.inv=9999; G.P.set_st("move"); e.set_st("move"); e.cd=99
		e.sveglia(); var c:Vector3=G.P.position; G.P.position+=Vector3(0,0,-60); G.P.p0=G.P.position; await aspetta(.3); ok("non insegue fuori",e.ai!="chase",e.ai); await aspetta(7); G.P.position=c; G.P.p0=c; await aspetta(.5); ok("torna in forze",e.hp==e.mx and not e.lit,[e.hp,e.mx])
		if q.t=="locusta": ok("chiama le figlie",G.E.filter(func(x): return x.tipo=="cavalletta").size()==2)
		solo(e); G.P.inv=9999; var l0:int=G.S.tears; e.inv=0; e.st="move"; e.hp=1; e.ferisci(50,0,false,false); await aspetta(4.2); G.P.inv=9999; ok("premio",G.S.mini.has(q.t) and G.S.robe.has(q.d.veste) and G.S.ferro==int(q.d.ferro) and G.S.tears>l0,[G.S.mini,G.S.ferro,G.S.robe,G.S.tears,l0]); ok("nel bestiario",G.grado_di(q.t)==4); ok("barra tolta",G.mini==null)
		G.popola(); await fr(3); ok("non torna",not G.E.any(func(x): return x.mini and x.tipo==q.t)); G.lento=0; G.attese=[]
