extends "base.gd"
# tempo 90
# variante: calena o umbra (senza, tutte e due)
# le vicende di Calena (i tre ceri, l'otto settembre) e della Foresta Umbra (il campanaccio, al pastore o a Nunziata)
func persona(id): return Terreno.gioco().gente.filter(func(w): return w.id==id)[0]
func segno(id): return Terreno.gioco().segni.filter(func(w): return w.id==id)[0]
func parla(id:String,scelta:=""):
	var q=persona(id); vai(q.x,q.z-1.5,0.0); solo(null); await aspetta(.2); var a=G.azione_ora; G.premi("act"); await sec(.6); await foto("p_"+id+scelta.left(4)); var dd:bool=G.modo=="dialogo"; var n:=0; var t:=""
	while G.modo=="dialogo" and n<12:
		n+=1
		if scelta and G.M.R.find_children("*","Carta",true,false).any(func(c): return c.chiave.begins_with(scelta)): carta(scelta); scelta=""
		else: G.M._prossima()
		await fr(2)
	ok("  parla "+id,dd and G.modo=="gioco",a[0] if a else "nessuna azione")
func tocca_segno(id:String,testo:String): var q=segno(id); vai(q.x,q.z-1.2,0.0); solo(null); await aspetta(.2); var a=G.azione_ora; ok(testo,a!=null and a[0]==testo,a[0] if a else ""); G.premi("act"); await aspetta(.2)
func scena(id:String):
	ok("scena "+id,await fino(func(): return G.modo=="scena",9)); var n:int=Terreno.gioco().scene[id].size()
	for i in n: await fino(func(): return G.nero<.05 and G.passo_f==null,5); await sec(1.1); await foto("s_%s%d"%[id,i]); G.M._avanti()
	await sec(.2); await libero(); await fino(func(): return G.modo=="gioco",5)
func conta(t:String)->int: return G.E.filter(func(e): return e.tipo==t).size()
func prova():
	nuova(); G.S.items=range(Terreno.gioco().items.size())
	if variante!="umbra": await calena()
	if variante!="calena": await umbra()
func calena():
	vai(0,3613); G.popola(); ok("frati a Calena",conta("frate")==6,conta("frate")); await parla("converso"); ok("  la vicenda parte",G.S.npc.converso==1)
	await tocca_segno("cero_vecchia","Accendi il cero"); await foto("cero"); await tocca_segno("cero_nuova","Accendi il cero"); ok("due ceri",Gente.ceri(G.C)==2 and not G.S.scene.has("otto")); await parla("converso"); G.popola(); ok("  restano accesi",Gente.ceri(G.C)==2)
	await tocca_segno("cero_elia","Accendi il cero"); await scena("otto"); G.popola(); ok("i frati non sono piu' nemici",conta("frate")==0,conta("frate")); ok("  e stanno in fila",G.C.seg.fr.size()==6); ok("  la porta e' aperta",G.S.porte.has("torre") and G.T.dist(0,3667.3)>.3,G.T.dist(0,3667.3)); vai(21.5,3659.5,PI); await sec(.6); await foto("fila"); vai(0,3676,PI); await sec(.6); await foto("porta")
	await parla("converso"); ok("il cero in dono",await fino(func(): return G.S.robe.has("cero"),6)); await sec(.5); await foto("dono"); await parla("converso")
func umbra(): # la foresta: prima il pastore, poi si torna indietro e si sceglie Nunziata
	vai(0,4212); G.popola(); ok("dodici masnadieri",conta("masnadiero")==12,conta("masnadiero")); await parla("pastore"); await parla("nunziata"); await tocca_segno("campanaccio","Raccogli il campanaccio"); await sec(.4); await foto("campanaccio"); ok("in tasca",Gente.campanaccio(G.C)==1 and G.C.seg.L.is_empty())
	await parla("nunziata","Ci devo"); ok("  ci si puo' pensare",Gente.campanaccio(G.C)==1); var prima=JSON.stringify(G.S)
	await parla("pastore","È tuo"); await scena("gregge"); ok("il gregge torna",Gente.campanaccio(G.C)==2 and G.C.seg.pe.size()==7); ok("  il collare",await fino(func(): return G.S.robe.has("guida"),6)); G.popola(); ok("  i masnadieri restano",conta("masnadiero")==12); vai(-40,4327,-.5); solo(null); await sec(.6); await foto("gregge"); await parla("nunziata"); await parla("pastore")
	G.S=Salva.aggiusta(JSON.parse_string(prima)); vai(0,4212); G.popola(); ok("salvataggio a meta'",Gente.campanaccio(G.C)==1 and not G.S.robe.has("guida")); await parla("nunziata","Tieni"); await scena("banda"); G.popola(); ok("i masnadieri si coricano",Gente.campanaccio(G.C)==3 and conta("masnadiero")==0,conta("masnadiero")); ok("  l'ultima cartuccia",await fino(func(): return G.S.robe.has("cartuccia"),6)); await parla("pastore"); await parla("nunziata"); G.S.mini.append("carbonaio"); var l:int=G.S.tears; await parla("pastore"); ok("  il pastore paga il debito anche dopo",G.S.tears==l+350,G.S.tears-l)
