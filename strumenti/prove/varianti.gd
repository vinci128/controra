extends "base.gd"
# tempo 100
# la stessa gente in un altro posto (voce varianti di gioco.json): nome, corpo, mosse in piu' (variante: zone separate da virgola)
func prova():
	Engine.time_scale=2; nuova("murgia"); var V:Dictionary=Terreno.gioco().varianti
	for k in V:
		var tp:String=k.get_slice("@",0); var z:String=k.get_slice("@",1); if variante and not z in variante.split(","): continue
		var p=null; var n:=0
		for q in Terreno.gioco().spawn: if q[0]==tp and Terreno.zona_di(q[2])==z and q.size()<5: n+=1; if p==null: p=q
		ok("%s: c'e' nel mondo"%k,p!=null,n)
		if p==null: continue
		if G.zona!=z: G.entra(z)
		G.popola(); solo(null); var o:=Vector2(0,3); for q in [Vector2(3,0),Vector2(-3,0),Vector2(0,-3),Vector2(0,3)]: if G.T.dentro(p[1]+q.x,p[2]+q.y): o=q
		G.metti(p[1],p[2],0); var e:=Nemico.new(); G.add_child(e); e.nasci(G,tp,Vector3(p[1]+o.x,0,p[2]+o.y),atan2(-o.x,-o.y),false,99); G.E.append(e); e.ai="chase"; e.cd=99; G.P.inv=99; G.cy=atan2(o.x,o.y); await sec(.5); await foto(k.replace("@","_"))
		ok("  ha il suo nome e le sue mosse",e.d.n==V[k].n and e.figura==k and V[k].piu.all(func(a): return e.d.atk.has(a)),[e.d.n,e.figura]); var male:=[]; var i:=0
		for a in V[k].piu:
			e.set_st("move"); e.cd=99; e.metti(Vector3(p[1]+o.x,0,p[2]+o.y),atan2(-o.x,-o.y)); G.metti(p[1],p[2],0); G.P.inv=99; e.attacca(a); await aspetta(a.hits[-1].t+.12); await foto("%s_%d"%[k.replace("@","_"),i]); i+=1
			if not await fino(func(): return e.st!="atk",a.dur+2): male.append(i)
			G.X.pulisci()
		ok("  mosse finite",male.is_empty(),male); e.inv=0; e.ferisci(9999,1,false,false); await fr(3); ok("  conta come %s nel taccuino"%tp,G.S.best.has(tp) and not G.S.best.has(k))
	var c:=Nemico.new(); G.add_child(c); c.nasci(G,"contadino",Vector3(0,0,-40),0,false,98); ok("nel suo posto resta com'e'",c.d.n==Terreno.gioco().et.contadino.n and c.figura==""); c.queue_free()
