extends "base.gd"
# tempo 60
# si fa in tempo a parare? Tempi minimi di ogni mossa (prima del primo colpo, e fra un colpo e l'altro), poi la carica delle punte vista da chi la riceve: tre foto per nemico
func tempi():
	var D=Terreno.gioco(); var L:=[]; var male:=[]; var n:=0
	for k in D.et: for A in D.et[k].atk: L.append([k,A])
	for k in D.varianti: for A in D.varianti[k].piu: L.append([k.split("@")[0],A])
	for q in L:
		var b:bool=D.et[q[0]].has("boss"); var H:Array=q[1].hits; var i:=1 if H[0].has("finta") else 0; var t0:float=H[0].t if i else 0.0; n+=1
		if i>=H.size(): continue
		if H[i].t-t0<((.64 if b else .8) if H[i].k=="punta" else .52 if b else .56 if D.et[q[0]].has("raro") else .66)-.006: male.append([q[0],H[i].k,H[i].t])
		for j in range(i+1,H.size()): if H[j].t-H[j-1].t<(.38 if b else .42)-.006: male.append([q[0],H[j].k,"raffica",H[j].t-H[j-1].t])
	ok("%d mosse, tutte con il tempo di parare"%n,male.is_empty(),male)
func prova():
	tempi()
	nuova(); vai(0,18); G.S.boss={}
	for t in (variante if variante else "pescatore,fantoccio,uriano,contadino").split(","):
		solo(null); G.metti(0,18,0); var e:=Nemico.new(); G.add_child(e); e.nasci(G,t,Vector3(0,0,21),PI,false,99); G.E.append(e); e.ai="chase"; e.cd=99; G.P.inv=99; G.cy=0; await aspetta(.5); await foto(t+"_0")
		var A=null
		for a in e.d.atk: if a.hits[0].k in ["punta","falcia"] and A==null: A=a
		e.attacca(A); var h:float=A.hits[0].t
		for q in [h*.5,h-.2,h]: await fino(func(): return e.t>=q-.01 or e.st!="atk",3); await foto("%s_%d"%[t,int(q*100)])
		ok(t+" colpisce",e.st=="atk",e.t)
