extends "base.gd"
# tempo 100
# il conto del Conte: mastro Cataldo, l'esattore, la serraglia al frantoio, le due scelte e quello che cambia a Largo Martellotta; gente nuova a Trani e nelle cave
func parla(id:String,scelta:=""):
	var q=null; for w in Terreno.gioco().gente: if w.id==id: q=w
	vai(q.x+sin(q.yaw)*1.4,q.z+cos(q.yaw)*1.4,q.yaw+PI); solo(null); G.C.prepara(); await sec(.4); G.premi("act"); await sec(.4); ok("parla "+id,G.modo=="dialogo",G.azione_ora); await foto(id)
	for i in 14:
		if G.modo!="dialogo": break
		if scelta and G.M.R.find_children("*","Carta",true,false).any(func(c): return c.chiave.begins_with(scelta)): carta(scelta); break
		G.M._prossima(); await fr(3)
	await fr(3)
func scena(id:String): ok("scena "+id,await fino(func(): return G.modo=="scena",6)); await sec(1.3); await foto("s_"+id); G.M._fine_scena(); await fr(3); await libero()
func conta(t:String)->int: return G.E.filter(func(e): return e.tipo==t).size()
func prova():
	nuova(); G.S.items=range(Terreno.gioco().items.size()); vai(-9,19.5,PI); G.popola(); ok("guardie del Conte",conta("masnadiero")==4,conta("masnadiero")); ok("  si chiamano cosi'",G.E.filter(func(e): return e.tipo=="masnadiero")[0].d.n=="Guardia del Conte"); ok("  pellegrini",conta("pellegrino")==3,conta("pellegrino"))
	solo(null); vai(-8.4,19.6,PI*.8); await sec(.6); await foto("largo0"); ok("il trullo ferma il passo",not G.T.dentro(-12.8,14.6)); await parla("cataldo"); ok("  la vicenda parte",G.S.npc.cataldo==1); await parla("esattore")
	vai(34.4,-4.0,0); solo(null); await sec(.4); ok("la serraglia",G.azione_ora!=null and G.azione_ora[0]=="Raccogli la serraglia",G.azione_ora); await foto("pietra"); G.premi("act"); await sec(.6); await foto("presa"); ok("  in tasca",G.S.npc.serraglia==1); G.torna(); var prima=JSON.stringify(G.S)
	await parla("cataldo","Tieni"); await scena("trullo"); ok("  finito",G.S.npc.serraglia==2); ok("  chiancarella",await fino(func(): return G.S.robe.has("chiancarella"),6)); G.popola(); ok("  le guardie restano",conta("masnadiero")==4); await sec(4); G.torna(); vai(-8.4,19.6,PI*.8); solo(null); await sec(.6); await foto("largo2"); await parla("cataldo"); ok("  ringrazia",G.S.npc.cataldo==2); await parla("esattore")
	G.S=Salva.aggiusta(JSON.parse_string(prima)); G.popola(); ok("si torna indietro",G.S.npc.serraglia==1); await parla("esattore","Prendila"); await scena("macerie"); ok("  conto chiuso",G.S.npc.serraglia==3); ok("  bolletta",await fino(func(): return G.S.robe.has("bolletta"),6)); vai(0,20); G.popola(); ok("  le guardie dormono",conta("masnadiero")==0,conta("masnadiero")); await sec(4); G.torna(); vai(-8.4,19.6,PI*.8); solo(null); await sec(.6); await foto("largo3"); await parla("cataldo"); await parla("esattore")
	vai(0,1105); G.popola(); ok("pietrefitte nelle cave",conta("stele")==3,conta("stele"))
