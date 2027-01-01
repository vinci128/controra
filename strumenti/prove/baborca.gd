extends "base.gd"
# tempo 90
# la Baborca nella cisterna del castello: la stella a chi le fa la casa, la coda d'asino a chi prende la cesta e se ne va, e il perdono
func B(): return G.C.bab
func fai(x:float,z:float,testo:String,y:=0.0):
	await fino(func(): return G.modo=="gioco" and G.passo_f==null and not B().ferma and not B().is_queued_for_deletion(),8); vai(x,z,y); solo(null); await aspetta(.25); var a=G.azione_ora; ok("  "+testo,a!=null and a[0]==testo,a[0] if a else "niente"); G.premi("act"); await aspetta(.35)
func parla(n:String):
	await fai(-44.8,-1141.9,"Parla con la Baborca",PI); await sec(.5); await foto("p_"+n); var k:=0
	while G.modo=="dialogo" and k<9: k+=1; G.M._prossima(); await fr(2)
	ok("  si torna a giocare",G.modo=="gioco")
func casa(): await fino(func(): return G.P.position.x<-35,8); await libero()
func fuori_(): await fino(func(): return G.P.position.x>-35,8); await libero()
func cade(): await foto("cesta"); await fai(-20.4,-1141,"Guarda nella cestarella",PI/2); ok("  le scale spuntano",await fino(func(): return not B().ferma and G.S.npc.cesta==1,9)); vai(-19.8,-1138.6,2.3); await sec(.6); await foto("scale")
func lavori(f:=""):
	for q in Baborca.MUCCHI: await fai(q[0],q[1]+1.0,"Scopa",PI)
	await fai(-47.5,-1140.5,"Rifai il letto",-PI/2)
	await fai(-44.8,-1141.9,"Pettina la Baborca",PI); await fino(func(): return G.S.npc.get("bab_testa",0)==1,6); await libero(); await sec(.4); await foto("pulita"+f)
func su(i:int,gesto:bool,n:String):
	var x:float=Baborca.BUCHI[i].x; await fai(x,-1149,"Infila le mani nel buco",PI); await foto("mani_"+n); await fai(x,-1151.3,"Esci dalla cisterna",PI); await fuori_(); ok("  torna alla cisterna",G.P.position.distance_to(Vector3(Baborca.SU.x,G.P.position.y,Baborca.SU.y))<2)
	if gesto: await aspetta(4); G.cp=-.4; await aspetta(.3)
func prova():
	nuova(); G.S.boss.dama=true; G.S.items=range(Terreno.gioco().items.size()); var ve0=G.P.vestito
	for z in [[-22.5,-1138,-2.2],[-45,-1139.5,PI]]: vai(z[0],z[1],z[2]); solo(null); await sec(.8); await foto("posto%d"%int(-z[0]))
	await cade(); var prima:=JSON.stringify(G.S)
	# con garbo
	await fai(-17,-1143.4,"Scendi per la scala di legno",0); await casa(); await foto("casa"); await parla("legno"); ok("la conosci",G.S.npc.baborca==1); await lavori(); await fai(-42.4,-1139.9,"Riprendi la cestarella",PI/2); await parla("brava"); var tl:float=G.S.tears; await su(0,true,"anelli")
	var di_=G.S.diario.get("segrete",[0,0,0]); ok("il diario conta il tempo",di_[0]>3 and di_[2]==1,di_); ok("anelli",G.S.tears==tl+450); ok("la stella",await fino(func(): return G.S.robe.has("stella"),8)); ok("  niente coda",G.S.npc.get("coda",0)==0); Robe.metti(G.S,"am","stella"); G.P.vesti(); ok("  si vede addosso",G.P.vestito!=ve0); vai(-45,-1141,0); G.cp=.1; G.cy=PI; await sec(.7); await foto("stella")
	# con superbia
	G.S=Salva.aggiusta(JSON.parse_string(prima)); G.P.vesti(); vai(-22,-1141); G.C.prepara(); await fai(-17,-1138.6,"Scendi per la scala d'oro",PI); await casa(); await parla("oro"); await fai(-42.4,-1139.9,"Riprendi la cestarella",PI/2); await su(1,true,"marmo"); ok("la coda d'asino",G.S.npc.get("coda",0)==1); ok("  costa lacrime",is_equal_approx(G.per("lacrime"),.8),G.per("lacrime")); ok("  niente stella",not G.S.robe.has("stella")); await foto("arrivo"); vai(-45,-1141,0); G.cp=.1; G.cy=PI; await sec(.7); await foto("coda")
	G.S=Salva.aggiusta(JSON.parse_string(JSON.stringify(G.S))); G.C.prepara(); ok("  resta nel salvataggio",G.S.npc.coda==1)
	# e poi si torna a chiedere scusa
	await fai(-17,-1143.4,"Scendi per la scala di legno",0); await casa(); await parla("torna"); await lavori("2"); await parla("scusa"); ok("perdonati",G.S.npc.coda==0 and G.S.npc.baborca==4); ok("  le lacrime tornano intere",is_equal_approx(G.per("lacrime"),1.0)); await fai(-47.2,-1138.6,"Risali alla cisterna",0); await fuori_()
	# chi tiene gli occhi bassi la scampa
	G.S=Salva.aggiusta(JSON.parse_string(prima)); vai(-22,-1141); G.C.prepara(); await fai(-17,-1138.6,"Scendi per la scala d'oro",PI); await casa(); await fai(-42.4,-1139.9,"Riprendi la cestarella",PI/2); await su(1,false,"bassi"); ok("occhi bassi, niente coda",await fino(func(): return G.S.npc.bab_cielo==0,40) and G.S.npc.get("coda",0)==0)
