extends "base.gd"
# tempo 90
# isole Tremiti: barca, partita vecchia, chiesa buia, eremita, lancia, stormo, compagni di Diomede, bronzo
func parla()->bool:
	G.premi("act"); await sec(.4); var d:bool=G.modo=="dialogo"
	for i in 12: if G.modo=="dialogo": G.M._prossima(); await fr(2)
	return d
func prova():
	nuova(); G.S.items=range(Terreno.gioco().items.size()); vai(34.6,-617.6,-2.4); solo(null); await aspetta(.2); ok("senza remo la barca si guarda e basta",G.azione_ora!=null and G.azione_ora[0]=="Guarda la barca",G.azione_ora); G.premi("act"); await aspetta(.3); await foto("promessa"); ok("  e non parte",G.zona=="peschici" and G.modo=="gioco")
	G.S.rel.append("remo"); await aspetta(.2); ok("  col remo si'",G.azione_ora!=null and "Tremiti" in G.azione_ora[0],G.azione_ora); await foto("barca"); G.S.rel=[]
	vai(11.4,2238.6,PI/2); solo(null); G.boss=null; G.C.prepara(); await aspetta(.2); ok("a Vieste niente barca prima del Pizzomunno",G.azione_ora==null or not "Tremiti" in G.azione_ora[0])
	G.S.boss.pizzomunno=true; G.S.rel.append("remo"); vai(11.4,2238.6,PI/2); solo(null); G.boss=null; G.C.prepara(); await sec(1); ok("  dopo si'",G.azione_ora!=null and "Tremiti" in G.azione_ora[0],G.azione_ora); await foto("vieste")
	var v:=Salva.nuova(); v.seen=range(17).map(func(_i): return true); ok("partita vecchia: focare in piu'",Salva.aggiusta(v).seen.size()==Terreno.gioco().focare.size() and not Salva.aggiusta(v).seen[17])
	vai(1.5,3190); solo(null); await sec(1.2); ok("in chiesa fa buio",G.in_chiesa() and G.lume.light_energy>.5,G.lume.light_energy); vai(0,3283); solo(null); await sec(1.2); ok("  sul pianoro no",G.lume.light_energy<.1,G.lume.light_energy)
	vai(7.6,3129.0); solo(null); G.C.prepara(); await aspetta(.2); var b0:int=G.S.bag.get("sale",0); ok("l'eremita parla",await parla()); ok("  e da' il sale",G.S.bag.get("sale",0)==b0+2,G.S.bag)
	# il boss
	vai(0,3342); solo(null); var P=G.P; var e:=Nemico.new(); G.add_child(e); e.nasci(G,"diomede",Vector3(0,0,3354),PI,false,99); G.E.append(e); G.boss=e; e.ai="chase"; e.cd=99; await aspetta(1.2)
	P.inv=0; P.hp=100; G.X.spara(e,{proj=1,lancia=1},20.0); ok("tira la lancia",G.X.L.size()==1); await aspetta(.25); await foto("lancia"); await aspetta(1.2); ok("  ferisce",P.hp<100,P.hp); var senza:float=100-P.hp
	G.X.pulisci(); P.libero(.01); P.metti(Vector3(0,0,3342),0); P.hp=100; P.inv=0; G.S.rel.append("bronzo"); e.metti(Vector3(0,0,3354),PI); e.cd=99; G.X.spara(e,{proj=1,lancia=1},20.0); await aspetta(1.5); ok("  col bronzo fa meno male",absf((100-P.hp)/senza-.88)<.03,[senza,100-P.hp])
	G.X.pulisci(); P.libero(.01); P.metti(Vector3(0,0,3342),0); P.inv=0; P.hp=100; e.cd=99; G.X.cavalcata(e,20.0); ok("lo stormo passa tre volte",G.X.L.size()==3,G.X.L.size()); await aspetta(1.25); await foto("stormo"); await aspetta(3.2); ok("  chi sta fermo le prende",P.hp<100,P.hp); ok("  e poi se ne va",G.X.L.is_empty(),G.X.L.size())
	P.inv=99; P.libero(.01); var n0:int=G.E.size(); e.inv=0; e.ferisci(e.mx*.55,10,false,false); ok("a meta' chiama i compagni",await fino(func(): return G.E.size()==n0+2,6),[n0,G.E.size()]); await aspetta(.6); await foto("compagni")
	await fino(func(): return e.st!="phase",5); e.inv=0; P.inv=99; e.ferisci(9999,10,false,false); await sec(1.5); ok("  morto lui, cadono anche loro",G.E.filter(func(q): return q.tipo=="berta" and q.st!="dead").is_empty()); ok("il bronzo e' suo",G.ha("bronzo"))
	# il premio, la focara accanto al cancello e la via del ritorno
	ok("la lancia e' sua",G.S.lame.has("lancia")); ok("  e tre ferri",G.S.ferro>=3,G.S.ferro); var x:=Salva.nuova(); x.boss={diomede=true}; x=Salva.aggiusta(x); ok("  anche a chi l'aveva gia' battuto, una volta sola",x.lame.has("lancia") and Salva.aggiusta(x).ferro==x.ferro,x.ferro)
	G.torna(); G.boss=null; G.attese=[]; G.lento=0; solo(null); vai(8.2,3328.6); G.C.prepara(); await aspetta(.3); ok("focara accanto alla tomba",G.azione_ora!=null and "focara" in G.azione_ora[0],G.azione_ora); await foto("focara")
	G.S.boss={}; vai(12.6,3329.8); await aspetta(.2); ok("prima di Diomede non si scende",G.azione_ora==null or not "barche" in G.azione_ora[0]); G.S.boss={diomede=true,pizzomunno=true}; await aspetta(.2); ok("  dopo si'",G.azione_ora!=null and "barche" in G.azione_ora[0],G.azione_ora); G.premi("act"); await fr(3); await libero(); ok("  e si arriva alla Marina",G.P.position.z<3012,G.P.position)
