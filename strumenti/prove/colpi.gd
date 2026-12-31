extends "base.gd"
# tempo 150
# variante: le lame da provare, separate da virgola (senza, tutte)
# i Colpi, il Forte e l'attacco di corsa di ogni lama: numero, ordine, danno, chi resta fermo e chi arretra
var b
func pronto(d:=1.6):
	b.set_st("move"); b.an.az=null; b.cd=99; b.sg=0; b.sgt=0; b.rdy=0; b.hp=b.mx; b.inv=0; b.metti(Vector3(0,0,2232+d),PI); var P=G.P; P.metti(Vector3(0,0,2232),0); P.libero(); P.hp=100; P.reg=0; P.stm=100; P.inv=0; P.fab=0; P.dur=100; P.ritmo=0; P.combo_t=0; P.combo=0; P.schT=-9; G.vuota(); G.I.x=0.0; G.I.y=0.0; G.now+=1; G.cy=PI/2; await aspetta(.15)
func scatti(n:String): # una foto a ogni colpo della mossa in corso
	var a=G.P.a
	for i in a.hits.size():
		if not await fino(func(): return G.P.a!=a or G.P.t>=a.hits[i].t,3): return
		G.cy=PI/2; await foto("%s_%d"%[n,i])
func prova():
	nuova(); vai(0,2215); await sec(.2); G.metti(0,2229,0); await sec(.4); b=G.boss; solo(b); b.sveglia(); b.d.spd=0; b.mx=99999.0; b.hp=b.mx; var P=G.P; var firme:={}; var quali:Array=variante.split(",") if variante else Terreno.gioco().armi.keys()
	for w in quali:
		G.S.w=w; P.lama(w); var L=P.mossa("l"); await pronto(); var visti:=[]; var buoni:=0
		for i in L.size()+1: # uno in piu': la fila ricomincia
			await fino(func(): return P.st=="move" or P.st=="atk" and P.t>P.a.can,3); P.stm=100; b.metti(P.position+Vector3(0,0,1.6),PI); b.set_st("move"); b.cd=99; b.sg=0; b.sgt=0; b.rdy=0; var h:float=b.hp; G.premi("light"); await fino(func(): return P.st=="atk" and P.t<.1,1); visti.append(P.combo if P.a==L[P.combo] else -1); await scatti("%s_l%d"%[w,i]); await aspetta(.06); buoni+=int(b.hp<h)
		ok(w+": la fila",visti==range(L.size())+[0],visti); ok("  tutti a segno",buoni==L.size()+1,buoni)
		await pronto(); var h0:float=b.hp; G.premi("heavy"); G.lascia("heavy"); await fino(func(): return P.st=="atk",1); var suo:bool=P.a==P.mossa("h"); await scatti(w+"_h"); await fino(func(): return P.st=="move",3); var secco:float=h0-b.hp; ok("  Forte",suo and secco>20,secco); var d:float=P.dist(b)
		await pronto(); h0=b.hp; G.premi("heavy"); await aspetta(.7); await foto(w+"_carica"); ok("  caricando non colpisce",b.hp==h0); await aspetta(.5); G.lascia("heavy"); await fino(func(): return P.st=="move",3); ok("  caricato fa di piu'",(h0-b.hp)>secco*1.4,h0-b.hp)
		if w=="coltello": ok("  pugnala e arretra",d>2.6,d)
		# di corsa: si parte da lontano tenendo premuto schiva
		await pronto(9); G.I.run=true; G.cy=0; G.I.y=1.0; var via=await fino(func(): G.I.run=true; G.I.y=1.0; G.cy=0; return P.dist(b)<3.6,4); h0=b.hp; var sp:float=P.sp; G.premi("light"); await fino(func(): return P.st=="atk",1); suo=P.a==P.mossa("c"); await scatti(w+"_c"); G.vuota(); G.I.y=0.0; await aspetta(.1); ok("  di corsa",suo and b.hp<h0,[via,sp,P.st,h0-b.hp]); await fino(func(): return P.st=="move",3)
		firme[str(P.mossa("l").map(func(A): return A.hits.map(func(q): return q.k)))+str(P.mossa("h").hits.map(func(q): return q.k))]=1
	ok("ogni lama colpisce a modo suo",firme.size()==quali.size(),firme.size())
