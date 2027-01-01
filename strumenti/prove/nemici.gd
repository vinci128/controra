extends "base.gd"
# tempo 100
# ogni mossa dei nemici indicati (variante: tipi separati da virgola), poi combattimento libero e morte
const POSTI={contadino=[0,18],fantoccio=[0,18],bandista=[0,71],cavaliere=[0,140],tarantata=[0,250],musiva=[0,1005],elefante=[0,1010],dama=[0,-402],leucasia=[0,1213],pizzomunno=[0,2236]}
func prova():
	Engine.time_scale=2; nuova(); var tipi=Terreno.gioco().et.keys();
	for t in tipi:
		if not t in variante.split(","): continue
		print(t)
		var p=null
		for q in Terreno.gioco().spawn:
			if q[0]==t: p=[q[1],q[2]]; break
		for q in Terreno.gioco().mini: if q.t==t: p=[q.x,q.z-1]
		if p==null: p=POSTI.get(t); print("senza spawn ",t)
		var z:=Terreno.zona_di(p[1]); G.entra(z); G.S.boss={cavaliere=1,tarantata=1,dama=1,leucasia=1,pizzomunno=1,gargano=1,diomede=1,scazzamurill=1}; G.popola(); solo(null); G.metti(p[0],p[1],0)
		var o:=Vector2(0,3); for q in [Vector2(3,0),Vector2(-3,0),Vector2(0,-3),Vector2(0,3)]: if G.T.dentro(p[0]+q.x,p[1]+q.y): o=q # nei vicoli stretti ci si mette lungo la via
		var e:=Nemico.new(); G.add_child(e); e.nasci(G,t,Vector3(p[0]+o.x,0,p[1]+o.y),PI,t in ["dama","leucasia","pizzomunno","cavaliere","tarantata","gargano","diomede","scazzamurill"],99); G.E.append(e); e.ai="chase"; e.cd=99; G.P.inv=99; G.boss=e if e.boss else null; G.hud.nome_boss=e.d.n; G.cy=0; await sec(.4); await foto(t+"_0"); var n:=0; var male:=[]
		for k in ["atk","p2","p3","f3"]:
			for a in e.d.get(k,[]):
				if not (a is Dictionary and a.has("hits")): continue
				n+=1
				if e.st=="dead": break
				e.set_st("move"); e.cd=99; e.metti(Vector3(p[0]+o.x,0,p[1]+o.y),PI); G.metti(p[0],p[1],0); G.P.inv=99; G.P.stm=100; e.attacca(a); var d:float=a.dur; await aspetta(a.hits[0].t+.05)
				if n<4: await foto("%s_%d"%[t,n])
				var fin=await fino(func(): return e.st!="atk",d+3)
				if not fin: male.append([k,a.get("n",n)])
				if not e.position.is_finite() or not G.T.dentro(e.position.x,e.position.z): male.append(["fuori",k,n,e.position])
		ok("%s: %d mosse"%[t,n],male.is_empty(),male)
		# libero di combattere per qualche secondo contro un giocatore fermo
		e.set_st("move"); e.cd=0; G.metti(p[0],p[1],0); G.P.inv=0; G.P.hp=99999; await aspetta(4); ok(t+" colpisce da solo",G.P.hp<99999,99999-G.P.hp); G.P.hp=100
		e.inv=0; e.hp=1; e.lit=true; e.f3=true; e.ph2=true; e.ferisci(99,1,false,false); await aspetta(1); print("     morte: ",e.st," tele a terra ",G.X.L.size()); await foto(t+"_m"); G.lento=0; G.attese=[]; G.S.scene=Terreno.gioco().scene.keys()
