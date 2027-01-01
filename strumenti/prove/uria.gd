extends "base.gd"
# tempo 110
# Uria: sandalo dalla baia, Nunzia, discesa nell'acqua, tre campane, cancello del re, gomitolo di bronzo, filo che riporta alla riva
func parla()->bool:
	G.premi("act"); await sec(.4); var d:bool=G.modo=="dialogo"
	for i in 12: if G.modo=="dialogo": G.M._prossima(); await fr(2)
	return d
func prova():
	nuova(); G.S.items=range(Terreno.gioco().items.size()); G.S.scene=[]; vai(54.4,-641.6,1.2); solo(null); await sec(.6); ok("prima del Pizzomunno il sandalo si guarda",G.azione_ora!=null and G.azione_ora[0]=="Guarda il sandalo",G.azione_ora); await foto("sandalo")
	G.S.boss.pizzomunno=true; await aspetta(.2); ok("  dopo si parte",G.azione_ora!=null and "Varano" in G.azione_ora[0],G.azione_ora); G.premi("act"); ok("  scena",await fino(func(): return G.modo=="scena",8)); G.M._fine_scena(); await libero(); await sec(.8)
	ok("  sulla riva",G.zona=="uria" and G.P.position.y>.5,[G.zona,G.P.position]); await foto("riva"); ok("  aria della sera",G.C.uri.dentro>.9,G.C.uri.dentro); ok("  campanile fuori dall'acqua",G.T.quota(0,5410)>0)
	vai(3.2,5409.6,.8); solo(null); await aspetta(.3); var b0:int=G.S.bag.get("frisella",0); ok("Nunzia parla",await parla()); ok("  e da' le friselle",G.S.bag.get("frisella",0)==b0+2,G.S.bag); await foto("nunzia")
	vai(0,5421,0); solo(null); await sec(.8); await foto("pelo"); vai(0,5436,0); solo(null); await sec(1); ok("sotto si cambia aria",G.C.uri.dentro<.05,G.C.uri.dentro); await foto("sotto")
	vai(0,5540.4,0); solo(null); await aspetta(.3); ok("il cancello del re e' chiuso",G.azione_ora!=null and G.azione_ora[0]=="Spingi il cancello",G.azione_ora); G.I.y=1; G.cy=0; await aspetta(1.5); G.I.y=0; ok("  e non si passa",G.P.position.z<5542,G.P.position.z)
	for i in 3:
		var c:Array=Uria.CAMPANE[i]; vai(c[0],c[1]-1.5,0); solo(null); await sec(.5); ok("campana %d"%i,G.azione_ora!=null and G.azione_ora[0]=="Suona la campana",G.azione_ora); G.premi("act"); await aspetta(.35); await foto("campana%d"%i); ok("  suonata",G.C.uri.suonate()==i+1); ok("  cancello",G.S.porte.has("uria")==false); await aspetta(.3)
	await fino(func(): return G.S.porte.has("uria"),6); ok("alla terza si apre",G.S.porte.has("uria")); vai(0,5540.4,0); solo(null); await sec(.6); await foto("cancello"); G.I.y=1; G.cy=0; await aspetta(1.6); G.I.y=0; ok("  e si passa",G.P.position.z>5543,G.P.position.z)
	var x:=Salva.aggiusta(JSON.parse_string(JSON.stringify(G.S))); ok("  anche dopo il salvataggio",x.porte.has("uria") and x.npc.uria_2==1); G.entra("peschici"); G.entra("uria"); G.popola(); vai(0,5543.5); ok("  e tornando",G.T.libero(0,5542.0) if G.T.has_method("libero") else true)
	# il gomitolo: le lacrime perse si sommano
	vai(0,5462); solo(null); G.S.tears=300; G.S.lost=null; G.P.set_st("dead"); G.morte(); ok("senza gomitolo si perdono",G.S.lost.n==300 and G.S.tears==0,G.S.lost); await sec(.3); G._rinasci(); G.torna(); G.nero=0; G.neroT=0; G.passo_f=null; await aspetta(.3); vai(0,5469); solo(null); G.S.tears=50; G.P.set_st("dead"); G.morte(); ok("  e le prime svaniscono",G.S.lost.n==50,G.S.lost)
	await sec(.3); G._rinasci(); G.torna(); G.nero=0; G.neroT=0; G.passo_f=null; await aspetta(.3); G.S.rel.append("gomitolo"); vai(0,5476); solo(null); G.S.tears=70; G.P.set_st("dead"); G.morte(); ok("col gomitolo si sommano",G.S.lost.n==120,G.S.lost); await sec(.3); G._rinasci(); G.torna(); G.nero=0; G.neroT=0; G.passo_f=null; await aspetta(.3)
	# il ritorno
	G.S.boss.tauro=true; G.S.scene.append("tauro"); vai(0,5579.4,0); solo(null); G.C.prepara(); await aspetta(.3); ok("il filo riporta alla riva",G.azione_ora!=null and G.azione_ora[0]=="Riavvolgi il filo",G.azione_ora); G.premi("act"); await sec(1.4); await libero(); ok("  da Nunzia",G.zona=="uria" and G.P.position.z<5415,G.P.position)
	var t0:int=G.S.tears; vai(3.2,5409.6,.8); solo(null); await aspetta(.3); ok("Nunzia ringrazia",await parla() and G.S.tears==t0+400,G.S.tears); vai(0,5404.2,PI); solo(null); await aspetta(.3); ok("si torna a Peschici",G.azione_ora!=null and "Peschici" in G.azione_ora[0],G.azione_ora); G.premi("act"); await sec(1.2); await libero(); ok("  alla baia",G.zona=="peschici" and G.P.position.z<-630,[G.zona,G.P.position])
