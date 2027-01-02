extends CanvasLayer
# Titolo, scelta della lama, focara, viaggio, pausa, zaino e taccuino, comandi, opzioni, dialoghi, scene, fine
var g; var R:Control; var scr:=""; var pagU=""; var cap=null; var capT:=0; var dal_gioco:=false; var F:Font; var FB:Font; var FT:Font; var sc:ScrollContainer; var primo:Control
var SQ:=[]; var si:=0; var sf=null; var DL={}; var di:=0; var rip:=0.0; var dirP:=""; var tast:=false; var conf:=false
const CH:=Color(.97,.93,.85); const ORO:=Color(.9,.72,.4); const TEN:=Color(.85,.78,.72)
const LV={v=["Vita","Più salute"],r=["Fiato","Più stamina"],f=["Forza","Più danno"],t=["Mestiere","Recuperi più vita in guardia, parata perfetta più ampia"],i=["Ingegno","Arti e strummolo più forti"]}
const REGOLE=[["Parata perfetta","Premi Guardia un attimo prima del colpo: nessun danno, e il nemico si sbilancia."],["Guardia","Tenuta, trasforma parte del danno in vita chiara: la riprendi colpendo subito."],["Freccia rossa","Qualcuno che non vedi sta per colpirti da quella parte. Si toglie dalle Opzioni."],["Strummolo","Tieni premuto finché lo spago è tutto avvolto, poi lascia: gira da solo e punge chi ha vicino. Premi di nuovo per richiamarlo. Lo spago arriva a undici metri."],["Bagliore rosso","Attacco furioso. Si ferma solo con la parata perfetta, oppure esci dalla sua portata."],["Barra che lampeggia","Il nemico sta per cedere: colpiscilo con un Forte caricato o un'Arte, poi avvicinati e premi Colpo per il colpo fatale."],["Alle spalle","Colpo da dietro su chi non ti ha visto è fatale."],["Olio","Cura. Finite le ampolle, colpendo i nemici ne riempi una."],["Guardia rotta","Spallate e calci tolgono molto fiato a chi resta in guardia: schiva di lato."],["Cerchi e anelli","I cerchi a terra scoppiano quando si riempiono: spostati. Gli anelli si attraversano schivando."],["Oggetti","Friselle, peperoncino e sale si trovano per terra o si barattano. Ognuno ha il suo tasto: su un controller sono tre direzioni della croce. La frisella si mangia col tasto dell'olio, quando le ampolle sono finite."],["Focara","Da una focara accesa puoi viaggiare verso tutte le altre che hai già acceso."],["Due lame","Una in mano e una a tracolla: si scambiano al volo, anche a metà di uno scontro. La lama che scegli prende il posto di quella che hai in mano, che va a tracolla."]]
func _ready():
	layer=2; process_mode=PROCESS_MODE_ALWAYS; F=load("res://font/alegreya-sans-latin-500-normal.woff2"); FB=load("res://font/alegreya-sans-latin-700-normal.woff2"); FT=load("res://font/grenze-gotisch-latin-700-normal.woff2")
	R=Control.new(); R.set_anchors_preset(15); R.mouse_filter=2; add_child(R)
# ---- mattoni ----
func testo(p:Node,t:String,s:=22,c:=CH,f:Font=null,w:=0.0)->Label:
	var l:=Label.new(); l.text=Lingua.t(t); l.autowrap_mode=3; l.add_theme_font_override("font",f if f else F); l.add_theme_font_size_override("font_size",s); l.add_theme_color_override("font_color",c); l.add_theme_color_override("font_shadow_color",Color(0,0,0,.6)); l.add_theme_constant_override("shadow_offset_y",1); l.mouse_filter=2; l.size_flags_horizontal=3; if w>0: l.custom_minimum_size.x=w
	p.add_child(l); return l
func carta(p:Node,tit:String,sub:="",des:="",f=null,o:={})->Carta:
	var k:=Carta.new(o.get("stile","carta")); k.sel=o.get("sel",false); k.spenta=o.get("spenta",false); k.chiave=o.get("k",tit); k.nota=o.get("nota",false); k.size_flags_horizontal=3; p.add_child(k); var h:=HBoxContainer.new(); h.mouse_filter=2; h.add_theme_constant_override("separation",14); k.add_child(h)
	if o.get("ico"): var i:=TextureRect.new(); i.texture=o.ico; i.custom_minimum_size=Vector2.ONE*o.get("lato",48); i.expand_mode=1; i.stretch_mode=5; i.mouse_filter=2; i.size_flags_vertical=4; h.add_child(i)
	var v:=VBoxContainer.new(); v.mouse_filter=2; v.size_flags_horizontal=3; v.size_flags_vertical=4; v.add_theme_constant_override("separation",2); h.add_child(v); testo(v,tit,o.get("s",23),o.get("c",CH),FB)
	if sub: testo(v,sub,20,TEN)
	if o.get("em"): testo(v,o.em,19,ORO)
	if des: var l:=testo(h,des,21,Color(1,.6,.5) if k.spenta and o.get("rosso") else ORO,FB); l.autowrap_mode=0; l.size_flags_horizontal=0; l.size_flags_vertical=4
	if f: k.scelta.connect(f)
	if primo==null and not k.spenta and not k.nota: primo=k
	return k
func tasto(p:Node,t:String,f:Callable,st:="scuro")->Carta:
	var k:=carta(p,t,"","",f,{stile=st,s=22}); k.size_flags_horizontal=0; for l in k.find_children("*","Label",true,false): l.autowrap_mode=0
	return k
func riga(p:Node)->HFlowContainer: var h:=HFlowContainer.new(); h.add_theme_constant_override("h_separation",10); h.add_theme_constant_override("v_separation",10); p.add_child(h); return h
func griglia(p:Node,n:=2)->GridContainer: var h:=GridContainer.new(); h.columns=n; h.add_theme_constant_override("h_separation",8); h.add_theme_constant_override("v_separation",8); h.size_flags_horizontal=3; p.add_child(h); return h
func capo(p:Node,t:String,n:=""): var h:=HBoxContainer.new(); h.add_theme_constant_override("separation",10); p.add_child(h); var a:=testo(h,t,23,CH,FB); a.autowrap_mode=0; a.size_flags_horizontal=0; if n: testo(h,n,20,TEN)
func pannello(tit:String,scorri:=true)->VBoxContainer: # colonna centrale su fondo scuro; i pulsanti finali restano fermi in basso
	var c:=ColorRect.new(); c.color=Color(.075,.045,.07,.94); c.set_anchors_preset(15); R.add_child(c); var m:=MarginContainer.new(); m.set_anchors_preset(15); for q in ["top","bottom"]: m.add_theme_constant_override("margin_"+q,40)
	R.add_child(m); var o:=VBoxContainer.new(); o.name="Col"; o.custom_minimum_size.x=900; o.size_flags_horizontal=4; o.add_theme_constant_override("separation",12); m.add_child(o); testo(o,tit,52,CH,FT)
	if not scorri: return o
	sc=ScrollContainer.new(); sc.size_flags_vertical=3; sc.horizontal_scroll_mode=0; sc.follow_focus=true; o.add_child(sc); var mm:=MarginContainer.new(); mm.size_flags_horizontal=3; mm.add_theme_constant_override("margin_right",14); sc.add_child(mm); var v:=VBoxContainer.new(); v.add_theme_constant_override("separation",9); mm.add_child(v); return v
func velo(a:float,b:float): # sfumatura scura sotto i testi appoggiati sul mondo
	var t:=TextureRect.new(); var gr:=GradientTexture2D.new(); gr.fill_from=Vector2(0,0); gr.fill_to=Vector2(0,1); gr.gradient=Gradient.new(); gr.gradient.offsets=PackedFloat32Array([0,.45,.92]); gr.gradient.colors=PackedColorArray([Color(.05,.02,.04,a),Color(.05,.02,.04,0),Color(.05,.02,.04,b)]); t.texture=gr; t.set_anchors_preset(15); t.stretch_mode=0; t.expand_mode=1; t.mouse_filter=2; R.add_child(t)
func piede()->HFlowContainer: return riga(R.find_child("Col",true,false))
func pulisci():
	for n in R.get_children(): R.remove_child(n); n.queue_free()
	sc=null; primo=null; cap=null
func apri(id:String):
	var tieni:=""; var gg=get_viewport().gui_get_focus_owner(); var sv:=0
	if id==scr: tieni=gg.chiave if gg is Carta else ""; sv=sc.scroll_vertical if sc else 0
	else: conf=false
	if g.modo=="pausa" and scr=="": dal_gioco=id=="taccuino"; posto=""
	pulisci(); scr=id; call("_"+id); g.sfx("step",1.3,-10); var f:Control=primo
	if tieni:
		for k in R.find_children("*","Carta",true,false):
			if k.chiave==tieni and not k.spenta: f=k; break
	if sc and sv: sc.follow_focus=false; sc.set_deferred("scroll_vertical",sv)
	if f: f.grab_focus.call_deferred()
	if sc and not sv: _in_cima(sc)
func _in_cima(q:ScrollContainer): # appena aperto si parte dall'alto: il fuoco, preso prima che le righe siano al loro posto, farebbe scorrere
	for i in 2: await get_tree().process_frame
	if is_instance_valid(q) and q==sc and primo and primo.has_focus(): q.scroll_vertical=0
func chiudi(): pulisci(); scr=""
func base()->String: return {titolo="titolo",fuoco="fuoco",pausa="pausa",fine="fine"}.get(g.modo,"")
func torna():
	if scr=="taccuino" and dal_gioco: dal_gioco=false; g.torna(); return
	apri(base())
func indietro():
	match scr:
		"pausa": g.torna()
		"taccuino":
			if posto: posto=""; apri("taccuino")
			else: torna()
		"fuoco": g.alzati()
		"scena": _fine_scena()
		"dialogo": _via_dialogo()
		"titolo","fine","": pass
		_: torna()
# ---- schermate ----
func _titolo():
	velo(.2,.9)
	var v:=VBoxContainer.new(); v.set_anchors_and_offsets_preset(12,0,70); v.anchor_top=1; v.anchor_bottom=1; v.grow_vertical=0; v.offset_left=90; v.offset_right=-90; v.offset_bottom=-60; v.add_theme_constant_override("separation",16); R.add_child(v); var l:=testo(v,"Controra",190,CH,FT); l.add_theme_constant_override("line_spacing",-40)
	testo(v,Lingua.t("In Puglia la campana ha suonato l'una e non ha più suonato le due. Dormono tutti, sotto un sole nero, e quello che sognano è uscito per strada. Tu sei l'unico sveglio, dentro il sonno degli altri."),24,CH,null,760).size_flags_horizontal=0
	var h:=riga(v); var s=Salva.partita(); var c:bool=s!=null and s.time>5
	if c: tasto(h,Lingua.t("Continua"),func(): g.continua(s); chiudi(),"rosso")
	tasto(h,Lingua.t("Nuova partita") if c else Lingua.t("Comincia"),apri.bind("lama"),"scuro" if c else "rosso"); tasto(h,Lingua.t("La storia"),func(): scena(Terreno.gioco().intro,g.titolo)); tasto(h,Lingua.t("Comandi"),apri.bind("comandi")); tasto(h,Lingua.t("Opzioni"),apri.bind("opzioni")); tasto(h,Lingua.t("Riconoscimenti"),apri.bind("crediti")); tasto(h,Lingua.t("Esci"),g.esci); var al:Array=Lingua.LINGUE[1 if Lingua.ora=="it" else 0]; tasto(h,al[1],func(): g.lingua(al[0]); apri("titolo"))
func _crediti():
	var v:=pannello(Lingua.t("Riconoscimenti")); for q in Terreno.gioco().crediti: capo(v,q[0]); testo(v,q[1],22)
	var h:=piede(); tasto(h,Lingua.t("Indietro"),torna,"rosso"); tasto(h,Lingua.t("Segnala un problema"),func(): OS.shell_open("https://github.com/vinci128/controra/issues"))
func lame(p:Node,f:Callable,ok:=true):
	var A=Terreno.gioco().armi; var q:=griglia(p,1)
	var mie:Array=g.S.lame if g.S else Salva.nuova().lame
	for k in A: if mie.has(k): carta(q,A[k].n,A[k].d,"" if g.S==null else Lingua.t("In mano") if g.S.w==k else Lingua.t("A tracolla") if g.S.w2==k else "",f.bind(k),{em=A[k].x+(Lingua.t(" Tempra %d.")%g.S.temp[k] if g.S and g.S.temp.get(k,0) else ""),ico=Icone.di("lama_"+k),lato=64,sel=g.S!=null and g.S.w==k,spenta=not ok and g.S.w!=k,k="lama "+k})
func _lama():
	var v:=pannello(Lingua.t("Scegli la lama"),false); testo(v,Lingua.t("Potrai cambiarla dallo zaino o a ogni focara.")); var s=Salva.partita()
	if s and s.time>5: testo(v,Lingua.t("La nuova partita prende il posto di quella salvata")+(Lingua.t(", che resta da parte: la riprendi da questa schermata.") if s.time>60 else "."),22,Color(1,.65,.5))
	lame(v,func(k): g.comincia(k)); var h:=riga(v); tasto(h,Lingua.t("Indietro"),torna,"rosso"); var b=Salva.partita(Salva.PRIMA)
	if b: tasto(h,Lingua.t("Riprendi la partita da parte (livello %d, %d min)")%[b.lv.v+b.lv.r+b.lv.f+b.lv.t+b.lv.i+1,int(b.time/60)],func(): Salva.scambia(); g.continua(Salva.partita()); chiudi())
func _fuoco():
	var S=g.S; var c:int=g.costo(g.livelli()); var v:=pannello("Focara"); testo(v,Lingua.t("%s. Livello %d.")%[g.F(S.fire).n,g.livelli()+1]); capo(v,Lingua.t("Offri lacrime al fuoco")); var n:=0; var sp:=0
	while sp+g.costo(g.livelli()+n)<=S.tears: sp+=g.costo(g.livelli()+n); n+=1
	var h:=HBoxContainer.new(); v.add_child(h); testo(h,Lingua.t("Le tue lacrime: %d")%S.tears,23,ORO,FB); var a:=testo(h,Lingua.t("Prossimo livello: %d")%c,23,ORO,FB); a.horizontal_alignment=2
	var b:=ProgressBar.new(); b.max_value=c; b.value=S.tears; b.show_percentage=false; b.custom_minimum_size.y=12; var s1:=StyleBoxFlat.new(); s1.bg_color=Color(.56,.82,.9); var s2:=StyleBoxFlat.new(); s2.bg_color=Color(.05,.03,.05); b.add_theme_stylebox_override("fill",s1); b.add_theme_stylebox_override("background",s2); v.add_child(b)
	testo(v,(Lingua.t("Bastano per %s: scegli cosa migliorare.")%(Lingua.t("un livello") if n==1 else Lingua.t("%d livelli")%n)) if n else Lingua.t("Te ne mancano %d: si raccolgono sconfiggendo i nemici.")%(c-S.tears),20,TEN); var q:=griglia(v)
	for k in LV: carta(q,"%s %d"%[Lingua.t(LV[k][0]),S.lv[k]+1],LV[k][1],Lingua.t("%d lacrime")%c,_livello.bind(k),{spenta=S.tears<c,rosso=true,k="lv "+k})
	_pelle(v); tempra(v); capo(v,Lingua.t("Lama"),Lingua.t("%d di %d")%[S.lame.size(),Terreno.gioco().armi.size()]); lame(v,func(k): g.impugna(k); g.P.riempi(); g.salva(); apri("fuoco")); var p:=piede(); var t:=tasto(p,Lingua.t("Torna in cammino"),g.alzati,"rosso"); primo=t; tasto(p,Lingua.t("Viaggia tra le focare"),apri.bind("viaggia")); tasto(p,Lingua.t("Zaino e taccuino"),apri.bind("taccuino"))
func _pelle(v:Node): # dormire nella pelle del montone nero
	if not g.ha("pelle"): return
	var A:=Visione.tutte(); var q:=Visione.qui(g.zona); var n:=A.filter(func(x): return Visione.fatta(g.S,x.id)).size(); capo(v,Lingua.t("La pelle del montone nero"),Lingua.t("%d di %d")%[n,A.size()])
	if q and Visione.fatta(g.S,q.id): testo(v,Lingua.t("Qui hai già sognato."),21,TEN); q={}
	elif q and not Visione.pronta(g.S,q): testo(v,Lingua.t("%s Prima dormi %s.")%[q.d,Lingua.t(" e ").join(q.dopo.filter(func(k): return not Visione.fatta(g.S,k)).map(func(k): return {piazza=Lingua.t("a Peschici"),specchio=Lingua.t("a Vieste")}[k]))],21,TEN); q={}
	if q: carta(v,Lingua.t("Dormi nella pelle"),q.d,"",func(): chiudi(); g.sogna(q.id),{rosso=true,k="pelle"})
	elif n<A.size(): testo(v,Lingua.t("Mancano: %s.")%", ".join(A.filter(func(x): return not Visione.fatta(g.S,x.id)).map(func(x): return {peschici="Peschici",vieste="Vieste",monte="Monte Sant'Angelo",salento="Otranto"}[x.z])),21,TEN)
func _livello(k:String):
	var c:int=g.costo(g.livelli())
	if g.S.tears<c: return
	g.S.tears-=c; g.S.lv[k]+=1; g.P.riempi(); g.salva(); g.sfx("pick"); apri("fuoco")
func _viaggia():
	var v:=pannello(Lingua.t("Viaggia")); testo(v,Lingua.t("Il fuoco conosce i fuochi già accesi."))
	for z in Terreno.gioco().cammino:
		var L:Array=z[1].filter(func(i): return g.S.seen[int(i)])
		var V:Array=z[1].filter(func(i): var f:Dictionary=g.F(int(i)); return not i in L and f.has("via") and g.S.boss.get(f.dopo,false)) # spente, ma la strada e' aperta
		if L.is_empty() and V.is_empty(): continue
		capo(v,z[0],Lingua.t("%d di %d")%[L.size(),z[1].size()]); var q:=griglia(v)
		for i in L: carta(q,g.F(int(i)).n,"",Lingua.t("sei qui") if int(i)==g.S.fire else "",func(): chiudi(); g.viaggia_focara(int(i)),{spenta=int(i)==g.S.fire})
		for i in V: carta(q,g.F(int(i)).n,g.F(int(i)).via,Lingua.t("ancora spenta"),null,{spenta=true})
	var t:=tasto(piede(),Lingua.t("Indietro"),torna,"rosso"); if primo==null: primo=t
func _pausa():
	var v:=pannello(Lingua.t("Pausa"),false); v.size_flags_vertical=4; v.custom_minimum_size.x=420; v.size_flags_horizontal=0; (v.get_parent() as MarginContainer).add_theme_constant_override("margin_left",120)
	for q in [[Lingua.t("Riprendi"),g.torna,"rosso"],[Lingua.t("Zaino e taccuino"),apri.bind("taccuino"),"scuro"],[Lingua.t("Comandi e regole"),apri.bind("comandi"),"scuro"],[Lingua.t("Opzioni"),apri.bind("opzioni"),"scuro"],[Lingua.t("Torna al titolo"),func(): g.salva(); g.dissolvi(g.titolo),"scuro"],[Lingua.t("Esci dal gioco"),func(): g.salva(); g.esci(),"scuro"]]: tasto(v,q[0],q[1],q[2]).size_flags_horizontal=3
# ---- zaino e taccuino: cinque schede, con la figura dal vivo a destra ----
const SCHEDE=[["addosso","Addosso"],["zaino","Zaino"],["aspetto","Aspetto"],["creature","Creature"],["luoghi","Luoghi"]]
var scheda:="addosso"; var posto:=""; var nuove:={}; var spec:Specchio; var lato:VBoxContainer; var chi:=""
func _taccuino():
	if pagU.begins_with("best "): # solo finche' l'avviso e' sullo schermo
		if g.hud.pagT>0: scheda="creature"; chi=pagU.substr(5)
	elif pagU: scheda="luoghi"
	var W:float=get_viewport().get_visible_rect().size.x; var largo:=minf(1420,W-90); var c:=ColorRect.new(); c.color=Color(.075,.045,.07,.95); c.set_anchors_preset(15); R.add_child(c); var m:=MarginContainer.new(); m.set_anchors_preset(15); for q in ["top","bottom"]: m.add_theme_constant_override("margin_"+q,34)
	R.add_child(m); var o:=VBoxContainer.new(); o.name="Col"; o.custom_minimum_size.x=largo; o.size_flags_horizontal=4; o.add_theme_constant_override("separation",12); m.add_child(o)
	var h:=HBoxContainer.new(); h.add_theme_constant_override("separation",8); o.add_child(h); testo(h,g.lab_menu(-1),20,TEN).size_flags_horizontal=0; (h.get_child(0) as Label).autowrap_mode=0; (h.get_child(0) as Label).size_flags_vertical=4
	for q in SCHEDE:
		var k:=carta(h,q[1],"","",_scheda.bind(q[0]),{sel=scheda==q[0],s=25,k="scheda "+q[0]}); k.size_flags_horizontal=0; for l in k.find_children("*","Label",true,false): l.autowrap_mode=0
	var d:=testo(h,g.lab_menu(1),20,TEN); d.size_flags_horizontal=0; d.autowrap_mode=0; d.size_flags_vertical=4; var l2:=testo(h,Lingua.t("%d lacrime")%g.S.tears+(Lingua.t("   Ferro battuto %d")%g.S.ferro if g.S.ferro else ""),22,ORO,FB); l2.horizontal_alignment=2; l2.size_flags_vertical=4
	primo=null; var hb:=HBoxContainer.new(); hb.size_flags_vertical=3; hb.add_theme_constant_override("separation",26); o.add_child(hb)
	sc=ScrollContainer.new(); sc.size_flags_vertical=3; sc.size_flags_horizontal=3; sc.horizontal_scroll_mode=0; sc.follow_focus=true; hb.add_child(sc); var mm:=MarginContainer.new(); mm.size_flags_horizontal=3; mm.add_theme_constant_override("margin_right",14); sc.add_child(mm); var v:=VBoxContainer.new(); v.add_theme_constant_override("separation",9); mm.add_child(v)
	lato=null; spec=null
	if scheda!="luoghi": lato=VBoxContainer.new(); lato.custom_minimum_size.x=largo*(.34 if scheda!="creature" else .42); lato.size_flags_vertical=3; hb.add_child(lato); if scheda!="zaino": spec=Specchio.new(g); lato.add_child(spec)
	call("_s_"+scheda,v); g.hud.pagT=0; pagU=""; var t:=tasto(piede(),Lingua.t("Indietro"),func(): if posto: posto=""; apri("taccuino") else: torna(),"rosso"); if primo==null: primo=t
func _scheda(q:String): scheda=q; posto=""; apri("taccuino")
func gira_scheda(d:int):
	if scr!="taccuino": return
	var i:=0; for k in SCHEDE.size(): if SCHEDE[k][0]==scheda: i=k
	_scheda(SCHEDE[posmod(i+d,SCHEDE.size())][0])
func voci(p:Node,id:String): # effetti di una veste: verde quello che da', rosso quello che toglie
	var L:=Robe.voci(id); var h:=HFlowContainer.new(); h.mouse_filter=2; h.add_theme_constant_override("h_separation",16); p.add_child(h)
	for q in L: var l:=testo(h,q[0],19,Color(.66,.86,.55) if q[1] else Color(1,.58,.46),FB); l.autowrap_mode=0; l.size_flags_horizontal=0
	if L.is_empty(): testo(h,Lingua.t("Nessun effetto"),19,TEN).autowrap_mode=0
func veste(p:Node,id:String,f,o:={})->Carta:
	var q:=Robe.di(id); o.merge({ico=Cose.icona(q.svg),lato=60,k="veste "+id}); var k:=carta(p,q.n,q.m if o.get("lunga",true) else "",o.get("des",""),f,o); voci(k.get_child(0).get_child(1),id); return k
func _s_addosso(v:Node):
	var S=g.S; spec.io(); var pace:bool=g.in_pace()
	if posto: # si sceglie cosa mettere
		var am:=posto.begins_with("am"); var i:=int(posto.substr(2)) if am else 0; var ora:String=S.eq.am[i] if am else S.eq[posto]; capo(v,Lingua.t("Amuleto") if am else {testa=Lingua.t("Testa"),busto=Lingua.t("Vesti"),manto=Lingua.t("Mantello")}[posto],Lingua.t("scegli cosa portare"))
		if am and ora: carta(v,Lingua.t("Lascia vuoto"),"","",_metti.bind("",i),{k="veste vuoto"})
		for q in Robe.mie(S,"am" if am else posto): veste(v,q.id,_metti.bind(q.id,i),{sel=q.id==ora,des=Lingua.t("nuovo") if nuove.has(q.id) else Lingua.t("addosso") if am and q.id!=ora and S.eq.am.has(q.id) else ""}); nuove.erase(q.id)
		if am and Robe.mie(S,"am").is_empty(): testo(v,Lingua.t("Non hai amuleti. Si trovano nelle casse, fuori strada, e addosso a chi le fa la guardia."),21,TEN)
		_somma(); return
	if not pace: testo(v,Lingua.t("Con i nemici addosso non ci si cambia."),21,Color(1,.65,.5))
	for q in Robe.POSTI: capo(v,q[1],_nuovi(S,q[0])); veste(v,S.eq[q[0]],_apri_posto.bind(q[0]),{spenta=not pace,k="posto "+q[0]})
	var n:=Robe.posti(S); capo(v,Lingua.t("Amuleti"),_nuovi(S,"am") if _nuovi(S,"am") else Lingua.t("un posto in più dopo il primo boss, un altro dopo il quarto") if n<3 else "")
	for i in n:
		if S.eq.am[i]: veste(v,S.eq.am[i],_apri_posto.bind("am%d"%i),{spenta=not pace,k="posto am%d"%i})
		else: carta(v,Lingua.t("Posto libero"),Lingua.t("Scegli un amuleto"),"",_apri_posto.bind("am%d"%i),{spenta=not pace,k="posto am%d"%i})
	_somma()
func _nuovi(S,s:String)->String: var n:=Robe.mie(S,s).filter(func(q): return nuove.has(q.id)).size(); return "" if n==0 else Lingua.t("1 nuovo") if n==1 else Lingua.t("%d nuovi")%n
func _apri_posto(p:String): if g.in_pace(): posto=p; apri("taccuino")
func _metti(id:String,i:int):
	if not g.in_pace(): return
	Robe.metti(g.S,"am" if posto.begins_with("am") else posto,id,i); g.P.vesti(); g.P.hp=minf(g.P.hp,g.vita()); g.P.stm=minf(g.P.stm,g.fiato()); g.sfx("dodge",1.2,-4); g.salva(); posto=""; apri("taccuino")
func _somma(): # le cifre che contano, sotto la figura
	var S=g.S; var q:=griglia(lato,2); q.add_theme_constant_override("h_separation",20); q.add_theme_constant_override("v_separation",2)
	for x in [[Lingua.t("Vita"),g.vita(),""],[Lingua.t("Fiato"),g.fiato(),""],[Lingua.t("Danno"),W_danno(),""],[Lingua.t("Danno subito"),g.per("subiti")*(.88 if g.ha("bronzo") else 1.0)*100,"%"]]:
		var h:=HBoxContainer.new(); h.size_flags_horizontal=3; q.add_child(h); testo(h,x[0],21,TEN); var l:=testo(h,"%d%s"%[roundi(x[1]),x[2]],22,CH,FB); l.horizontal_alignment=2; l.size_flags_horizontal=0; l.autowrap_mode=0
	testo(lato,"%s%s"%[Terreno.gioco().armi[S.w].n,Lingua.t(", tempra %d")%S.temp[S.w] if S.temp.get(S.w,0) else ""],20,ORO).horizontal_alignment=1
func W_danno()->float: return Terreno.gioco().armi[g.S.w].dmg*(1+g.S.lv.f*.11)*g.per("danno")*Robe.tempra(g.S)
func _s_zaino(v:Node):
	var S=g.S; var D=Terreno.gioco(); var b:Array=g.C.borsa(); var ok:bool=g.in_pace(); capo(v,Lingua.t("Oggetti"),Lingua.t("ognuno ha il suo tasto"))
	for k in b: carta(v,"%s ×%d"%[D.usi[k].n,S.bag[k]],D.usi[k].d,g.lab("heal" if k=="frisella" else k),null,{nota=true,ico=Icone.di(k),k="uso "+k,em=Lingua.t("Quando le ampolle sono finite.") if k=="frisella" else ""})
	if b.is_empty(): testo(v,Lingua.t("Vuoto. Friselle, peperoncino e sale si trovano per terra, e a Vieste si barattano."),21,TEN)
	capo(v,Lingua.t("Lama"),Lingua.t("%d di %d")%[S.lame.size(),D.armi.size()] if ok else Lingua.t("non si cambia con i nemici addosso")); lame(v,func(k):
		if k!=S.w and g.in_pace(): g.impugna(k); g.sfx("pick"); g.salva(); apri("taccuino")
	,ok)
	capo(lato,Lingua.t("Oggetti chiave"),Lingua.t("%d di %d")%[S.rel.size(),D.rel.size()]); testo(lato,Lingua.t("Fanno effetto da soli, sempre."),20,TEN); var s2:=ScrollContainer.new(); s2.size_flags_vertical=3; s2.horizontal_scroll_mode=0; s2.follow_focus=true; lato.add_child(s2); var q:=VBoxContainer.new(); q.size_flags_horizontal=3; q.add_theme_constant_override("separation",8); s2.add_child(q)
	for r in D.rel: if S.rel.has(r.id): carta(q,r.n,r.m,"",null,{stile="blu",ico=Icone.di(r.id),lato=64,c=Color(.75,.92,1),em=r.get("e",""),nota=true})
	if S.rel.is_empty(): testo(q,Lingua.t("Si trovano nelle colonne di luce azzurra e battendo i boss."),21,TEN)
func _s_aspetto(v:Node):
	var A:Dictionary=g.S.asp; spec.io(); testo(v,Lingua.t("Chi sei, quando ti svegli in un paese che dorme."),22,TEN)
	_scegli_asp(v,"Corpo","corpo",[Lingua.t("Largo"),Lingua.t("Stretto")]); _tinte(v,Lingua.t("Pelle"),"pelle",Corpo.PELLI); _scegli_asp(v,Lingua.t("Capelli"),"chioma",Corpo.TAGLI); _tinte(v,Lingua.t("Colore dei capelli"),"cap",Corpo.CHIOME); _scegli_asp(v,Lingua.t("Barba"),"barba",Corpo.BARBE); _tinte(v,Lingua.t("Fascia e fazzoletto"),"tinta",Corpo.TINTE)
	testo(v,Lingua.t("Cappelli, vesti e mantelli si cambiano dalla scheda Addosso."),20,TEN)
	var S=g.S; capo(v,Lingua.t("Doti"),Lingua.t("livello %d")%(g.livelli()+1)); var q:=griglia(v,2)
	for k in LV: carta(q,"%s %d"%[Lingua.t(LV[k][0]),S.lv[k]+1],LV[k][1],"",null,{nota=true,k="dote "+k})
func _asp(k:String,i:int): g.S.asp[k]=i; g.P.vesti(); g.salva(); apri("taccuino")
func _scegli_asp(p:Node,nome:String,k:String,L:Array):
	capo(p,nome); var h:=riga(p)
	for i in L.size(): var c:=carta(h,L[i],"","",_asp.bind(k,i),{sel=g.S.asp[k]==i,s=21,k="asp %s %d"%[k,i]}); c.size_flags_horizontal=0; for l in c.find_children("*","Label",true,false): l.autowrap_mode=0
func _tinte(p:Node,nome:String,k:String,L:Array):
	capo(p,nome); var h:=riga(p)
	for i in L.size():
		var c:=Carta.new("carta"); c.sel=g.S.asp[k]==i; c.chiave="asp %s %d"%[k,i]; h.add_child(c); var r:=ColorRect.new(); r.color=Color.hex((L[i]<<8)|255); r.custom_minimum_size=Vector2(46,34); r.mouse_filter=2; c.add_child(r); c.scelta.connect(_asp.bind(k,i))
func _s_creature(v:Node):
	var S=g.S; var D=Terreno.gioco(); var n:=0; for q in D.best: if g.grado_di(q.id)>1: n+=1
	capo(v,Lingua.t("Creature"),Lingua.t("%d di %d")%[n,D.best.size()]); testo(v,Lingua.t("Chi le sogna non sa di sognarle. Più ne batti, più ne sai: chi conosci bene prende il 5% di danno in più."),21,TEN)
	if chi=="" or not D.et.has(chi): chi=D.best[0].id; for q in D.best: if g.grado_di(q.id)>0: chi=q.id; break
	for l in D.luoghi:
		var L:Array=D.best.filter(func(q): return q.l==l.a)
		if L.is_empty(): continue
		capo(v,l.a); var gr:=griglia(v,2)
		for q in L:
			var u:int=g.grado_di(q.id); var k:=carta(gr,D.et[q.id].n if u else Lingua.t("Mai incontrata"),[Lingua.t("Dorme ancora"),Lingua.t("Vista"),Lingua.t("%d battute")%S.best.get(q.id,0),Lingua.t("%d battute, studiata")%S.best.get(q.id,0),Lingua.t("Conosciuta")][u] if not D.et[q.id].has("boss") or u<2 else Lingua.t("Boss, battuto"),""
				,_mostra_chi.bind(q.id,true),{k="best "+q.id,s=21,c=CH if u else TEN}); k.focus_entered.connect(_mostra_chi.bind(q.id))
			if q.id==chi: primo=k
	_mostra_chi(chi,true)
var in_mostra:=""
func _mostra_chi(id:String,forza:=false):
	if id==in_mostra and not forza or spec==null or not is_instance_valid(spec): return
	in_mostra=id; chi=id; var u:int=g.grado_di(id); spec.creatura(id,u==0); while lato.get_child_count()>1: var x:=lato.get_child(1); lato.remove_child(x); x.queue_free()
	var q:Dictionary; for z in Terreno.gioco().best: if z.id==id: q=z
	testo(lato,Terreno.gioco().et[id].n if u else Lingua.t("Mai incontrata"),30,CH,FT)
	testo(lato,q.t if u>1 else Lingua.t("Battila per sapere chi era.") if u else Lingua.t("Qualcosa si muove nel sonno di qualcuno, a %s.")%q.l,21,CH if u>1 else TEN)
	if u>2: testo(lato,q.c,21,ORO)
	elif u==2: testo(lato,Lingua.t("Ancora %d per sapere come si batte.")%(g.STUDIO-g.S.best[id]),20,TEN)
	if u>1:
		var V:Dictionary=Terreno.gioco().varianti; var L:=[]
		for k in V: if k.get_slice("@",0)==id: L.append("%s, %s: %s."%[V[k].n,{segrete=Lingua.t("nelle segrete"),peschici=Lingua.t("a Peschici"),vieste=Lingua.t("a Vieste"),tremiti=Lingua.t("alle Tremiti"),salento=Lingua.t("nel Salento"),calena=Lingua.t("a Calena"),umbra=Lingua.t("nella foresta"),uria=Lingua.t("a Uria"),terra=Lingua.t("tra gli ulivi"),monte=Lingua.t("sul monte")}[k.get_slice("@",1)],V[k].t])
		if L: testo(lato,Lingua.t("Altrove\n")+"\n".join(L),19,TEN)
	if u==3: testo(lato,Lingua.t("Ancora %d per conoscerla bene.")%(g.NOTO-g.S.best[id]),20,TEN)
func _s_luoghi(v:Node):
	var S=g.S; var D=Terreno.gioco(); var nuo:Carta=null; capo(v,Lingua.t("Taccuino"),Lingua.t("%d pagine su %d")%[S.letti.size(),D.pag.filter(func(p): return p.has("id")).size()]); testo(v,Lingua.t("Le pagine si aggiungono passando vicino ai libri aperti."),21,TEN)
	for l in D.luoghi:
		var L:Array=D.pag.filter(func(p): return p.get("a","")==l.a); var T:=L.filter(func(p): return S.letti.has(p.id))
		if T.is_empty() and not l.f.any(func(i): return S.seen[int(i)]) and not (l.f.is_empty() and S.npc.get("sogno",0)>0): continue
		var ca:Array=D.casse.filter(func(q): return q.a==l.a); var testa:=testo(v,l.a,38,CH,FT); testa.add_theme_constant_override("line_spacing",-8)
		testo(v,l.t,22); testo(v,Lingua.t("Pagine %d di %d")%[T.size(),L.size()]+(Lingua.t("     Casse %d di %d")%[ca.filter(func(q): return S.casse.has(q.id)).size(),ca.size()] if ca else ""),20,ORO,FB); var gr:=griglia(v,2)
		for p in T:
			var k:=carta(gr,p.n,p.m,"",null,{c=ORO,nota=true,k="pag "+p.id}); k.size_flags_vertical=1
			if p.id==pagU: nuo=k
			if primo==null: primo=k
	if nuo: primo=nuo
func tempra(v:Node): # la lama che hai in mano, al fuoco
	var S=g.S; var n:int=S.temp.get(S.w,0); var A=Terreno.gioco().armi[S.w]
	if S.ferro==0 and n==0: return
	capo(v,Lingua.t("Tempra"),Lingua.t("ferro battuto: %d")%S.ferro)
	if n>=Robe.BAGNO: bagni(v,A)
	if n>=Robe.TEMPRA.size(): testo(v,Lingua.t("%s non può diventare migliore di così.")%A.n,21,TEN); return
	var c:Array=Robe.TEMPRA[n]; carta(v,Lingua.t("%s, tempra %d")%[A.n,n+1],Lingua.t("8% di danno in più, solo per questa lama."),Lingua.t("%d ferro, %d lacrime")%c,_tempra,{spenta=S.ferro<c[0] or S.tears<c[1],rosso=true,k="tempra"})
func bagni(v:Node,A): # il ferro che avanza: la lama rovente si spegne in qualcosa, e prende il suo carattere
	var S=g.S; testo(v,Lingua.t("Il bagno di %s: uno per lama, si può cambiare.")%A.n,21,TEN); var q:=griglia(v,2)
	for b in Terreno.gioco().bagni: var su:bool=S.bagni.get(S.w,"")==b.id; carta(q,b.n,b.d,Lingua.t("già fatto") if su else Lingua.t("%d ferro, %d lacrime")%Robe.COSTO_B,_bagno.bind(b.id),{em=", ".join(Robe.voci_di(b.eff).map(func(x): return x[0]))+".",sel=su,spenta=su or S.ferro<Robe.COSTO_B[0] or S.tears<Robe.COSTO_B[1],k="bagno "+b.id})
func _bagno(id:String):
	var S=g.S; if S.bagni.get(S.w,"")==id or S.temp.get(S.w,0)<Robe.BAGNO or S.ferro<Robe.COSTO_B[0] or S.tears<Robe.COSTO_B[1]: return
	S.ferro-=Robe.COSTO_B[0]; S.tears-=Robe.COSTO_B[1]; S.bagni[S.w]=id; g.salva(); g.sfx("grind",.8); g.sfx("heal",.7); apri("fuoco")
func _tempra():
	var S=g.S; var n:int=S.temp.get(S.w,0); if n>=Robe.TEMPRA.size() or S.ferro<Robe.TEMPRA[n][0] or S.tears<Robe.TEMPRA[n][1]: return
	S.ferro-=Robe.TEMPRA[n][0]; S.tears-=Robe.TEMPRA[n][1]; S.temp[S.w]=n+1; g.salva(); g.sfx("grind"); g.sfx("perfect"); apri("fuoco")
func _comandi():
	var v:=pannello(Lingua.t("Comandi")); var q:=griglia(v); q.add_theme_constant_override("h_separation",18)
	for r in REGOLE: var l:=testo(q,r[0],21,ORO,FB); l.size_flags_horizontal=0; l.custom_minimum_size.x=200; testo(q,r[1],21)
	capo(v,Lingua.t("Tasti")); testo(v,Lingua.t("Scegli un tasto da cambiare, poi premi quello nuovo. Esc annulla."),21,TEN); var t:=griglia(v,3); var K:=Salva.tasti("kb"); var P:=Salva.tasti("pad")
	for x in [Lingua.t("Azione"),Lingua.t("Tastiera e mouse"),"Controller"]: testo(t,x,21,ORO,FB)
	for a in Salva.AZ:
		testo(t,a[1],21).size_flags_vertical=4; carta(t,Salva.nome(K[a[0]]),"","",_cambia.bind(a[0],"kb"),{s=21,k=a[0]+" kb"})
		if P.has(a[0]): carta(t,Salva.nome(P[a[0]]),"","",_cambia.bind(a[0],"pad"),{s=21,k=a[0]+" pad"})
		else: testo(t,Lingua.t("Levetta destra") if a[0]=="cambia" else Lingua.t("Levetta sinistra"),21,TEN).size_flags_vertical=4
	var p:=piede(); primo=tasto(p,Lingua.t("Indietro"),torna,"rosso"); tasto(p,Lingua.t("Ripristina tasti"),func(): Salva.O.kb={}; Salva.O.pad={}; Salva.tieni_opzioni(); Salva.applica_tasti(); apri("comandi"))
func _cambia(a:String,d:String):
	cap=[a,d]; capT=Time.get_ticks_msec(); var k=get_viewport().gui_get_focus_owner()
	if k is Carta: (k.find_children("*","Label",true,false)[0] as Label).text=Lingua.t("Premi…")
func scegli(p:Node,nome:String,voci:Array,ora,f:Callable):
	var h:=HBoxContainer.new(); h.add_theme_constant_override("separation",8); h.custom_minimum_size.y=54; p.add_child(h); var l:=testo(h,nome,22); l.size_flags_vertical=4; l.custom_minimum_size.x=340; l.size_flags_horizontal=0
	for v in voci: var k:=carta(h,v[1],"","",func(): f.call(v[0]); Salva.tieni_opzioni(); apri("opzioni"),{sel=v[0]==ora,s=21,k=nome+v[1]}); k.size_flags_vertical=4
func cursore(p:Node,nome:String,k:String,a:float,b:float,s:float,f:Callable,gradi:=false):
	var h:=HBoxContainer.new(); h.add_theme_constant_override("separation",8); h.custom_minimum_size.y=54; p.add_child(h); var l:=testo(h,nome,22); l.size_flags_vertical=4; l.custom_minimum_size.x=340; l.size_flags_horizontal=0; var c:=HSlider.new(); c.min_value=a; c.max_value=b; c.step=s; c.value=Salva.O[k]; c.size_flags_horizontal=3; c.size_flags_vertical=4; c.custom_minimum_size.y=36; h.add_child(c)
	var fu:=StyleBoxFlat.new(); fu.bg_color=Color(0,0,0,0); fu.border_color=ORO; fu.set_border_width_all(2); fu.set_corner_radius_all(4); c.add_theme_stylebox_override("focus",fu)
	var tx:=func(x): return "%d°"%roundi(x) if gradi else "%d%%"%roundi(x*100)
	var n:=testo(h,tx.call(c.value),21,ORO,FB); n.custom_minimum_size.x=64; n.autowrap_mode=0; n.size_flags_horizontal=0; n.size_flags_vertical=4; n.horizontal_alignment=2
	c.value_changed.connect(func(x): Salva.O[k]=x; n.text=tx.call(x); f.call()); c.focus_exited.connect(Salva.tieni_opzioni); c.drag_ended.connect(func(_x): Salva.tieni_opzioni()); c.tree_exiting.connect(Salva.tieni_opzioni)
func _opzioni():
	var v:=pannello(Lingua.t("Opzioni")); var O=Salva.O; var sn:=[[true,Lingua.t("Sì")],[false,"No"]]
	scegli(v,Lingua.t("Lingua"),Lingua.LINGUE,Lingua.ora,g.lingua)
	scegli(v,Lingua.t("Qualità grafica"),[[0,Lingua.t("Bassa")],[1,Lingua.t("Media")],[2,Lingua.t("Alta")],[3,"Ultra"]],O.q,func(x): O.q=x; g.qualita()); cursore(v,Lingua.t("Risoluzione interna"),"scala",.5,1.5,.1,g.qualita); cursore(v,Lingua.t("Volume generale"),"vol",0,1,.05,g.volume); cursore(v,Lingua.t("Volume della musica"),"mus",0,1,.05,g.volume); cursore(v,Lingua.t("Volume degli effetti"),"eff",0,1,.05,g.volume); scegli(v,Lingua.t("Scritte e menu"),[[1.0,Lingua.t("Normali")],[1.2,Lingua.t("Grandi")],[1.4,Lingua.t("Molto grandi")]],O.testo,func(x): O.testo=x; g.grandezza()); cursore(v,Lingua.t("Campo visivo"),"campo",50,80,1,func(): pass,true); cursore(v,Lingua.t("Tremolio della visuale"),"trem",0,1,.1,func(): pass); cursore(v,Lingua.t("Velocità visuale"),"sens",.4,2,.1,func(): pass)
	scegli(v,Lingua.t("Visuale verticale invertita"),sn,O.invY,func(x): O.invY=x); scegli(v,Lingua.t("Vibrazione del controller"),sn,O.vib,func(x): O.vib=x; g.vibra(.2,.6)); scegli(v,Lingua.t("Avviso dei colpi fuori vista"),sn,O.avvisi,func(x): O.avvisi=x); scegli(v,Lingua.t("Mostra i fotogrammi al secondo"),sn,O.fps,func(x): O.fps=x); scegli(v,Lingua.t("Schermo intero"),sn,O.pieno,func(x): O.pieno=x; g.schermo_pieno(x)); tasto(piede(),Lingua.t("Indietro"),torna,"rosso")
func _fine():
	velo(0,.8)
	var v:=VBoxContainer.new(); v.anchor_top=1; v.anchor_bottom=1; v.anchor_right=1; v.grow_vertical=0; v.offset_left=90; v.offset_right=-90; v.offset_bottom=-60; v.add_theme_constant_override("separation",16); R.add_child(v); var re:bool=g.S.npc.get("finale",1)==2; testo(v,Lingua.t("È ancora l'una") if re else Lingua.t("Sono le due"),130,CH,FT)
	testo(v,(Lingua.t("Il sole è nero e fermo, le sedie sono in cielo, e nella piazza di sopra si gioca in due. Nessuno vi chiama. ") if re else Lingua.t("%s è sceso in piazza con gli altri. Dietro le imposte qualcuno si stiracchia, e dal Gargano a Leuca comincia la sera. ")%Sogno.nome(g.S))+Lingua.t("Ci hai messo %d minuti e sei caduto %d %s.")%[int(g.S.time/60),g.S.deaths,Lingua.t("volta") if g.S.deaths==1 else Lingua.t("volte")],25,CH,null,900).size_flags_horizontal=0
	var h:=riga(v); tasto(h,Lingua.t("Ricomincia, più dura"),func(): chiudi(); g.piu_dura(),"rosso"); tasto(h,Lingua.t("Torna al titolo"),func(): g.dissolvi(g.titolo)); tasto(h,Lingua.t("Esci dal gioco"),g.esci)
# ---- scene raccontate ----
static func bb(t:String)->String: return t.replace("<b>","[color=#f0c878]").replace("</b>","[/color]")
func scena(L:Array,f:Callable): g.tema=L[0].get("mus",Terreno.zona_di(L[-1].p[1])); SQ=L; si=-1; sf=f; scr="scena"; pulisci(); g.modo="scena"; g.topo(false); _avanti()
func _avanti():
	if g.passo_f!=null: return
	si+=1
	if si>=SQ.size(): _fine_scena(); return
	pulisci(); g.dissolvi(_quadro)
func _quadro():
	if scr!="scena": return
	var q=SQ[si]; g.entra(Terreno.zona_di(q.p[1])); g.P.position=Vector3(q.p[0],g.T.quota(q.p[0],q.p[1]),q.p[1]); g.P.vis.visible=false; g.inq={c=Vector3(q.c[0],q.c[1],q.c[2]),g=Vector3(q.g[0],q.g[1],q.g[2])}; g.inqT=0
	if q.has("b"): g.sfx("bell")
	for t in q.get("rintocchi",[]): get_tree().create_timer(t).timeout.connect(func(): if scr=="scena" and si<SQ.size() and is_same(SQ[si],q): g.rintocco())
	if q.has("sedie"): g.aria.scendono(q.sedie,q.has("giu")); g.giornoT=1; if q.has("giu"): g.giorno=.99
	g.so.raduna(q)
	pulisci(); velo(.35,.92)
	var v:=VBoxContainer.new(); v.anchor_top=1; v.anchor_bottom=1; v.anchor_right=1; v.grow_vertical=0; v.offset_left=90; v.offset_right=-90; v.offset_bottom=-54; v.add_theme_constant_override("separation",12); R.add_child(v); testo(v,Lingua.t("%d di %d")%[si+1,SQ.size()],20,TEN); var r:=RichTextLabel.new(); r.bbcode_enabled=true; r.fit_content=true; r.scroll_active=false; r.custom_minimum_size.x=900; r.size_flags_horizontal=0; r.mouse_filter=2; r.add_theme_font_override("normal_font",F); r.add_theme_font_size_override("normal_font_size",30); r.add_theme_color_override("default_color",CH); r.text=bb(q.t); v.add_child(r)
	var h:=riga(v); tasto(h,Lingua.t("In cammino") if si==SQ.size()-1 else Lingua.t("Avanti"),_avanti,"rosso"); if SQ.size()>1: tasto(h,Lingua.t("Salta"),_fine_scena)
	primo.grab_focus.call_deferred(); r.modulate.a=0; r.create_tween().tween_property(r,"modulate:a",1.0,.8)
func _fine_scena():
	if sf==null: return
	var f:Callable=sf; sf=null; g.passo_f=null; g.dissolvi(func(): g.inq={}; chiudi(); f.call())
# ---- dialoghi ----
func dialogo(d:Dictionary): DL=d; di=0; g.modo="dialogo"; g.topo(false); _riga()
func _riga():
	pulisci(); scr="dialogo"; var ult:bool=di>=DL.r.size()-1; var S:Array=DL.s.call() if ult and DL.has("s") else []; var c:=Carta.new("scuro"); c.focus_mode=0; c.mouse_default_cursor_shape=0; c.nota=true; c.anchor_left=.5; c.anchor_right=.5; c.anchor_top=1; c.anchor_bottom=1; c.offset_left=-430; c.offset_right=430; c.offset_bottom=-48; c.grow_vertical=0; R.add_child(c); var v:=VBoxContainer.new(); v.add_theme_constant_override("separation",10); c.add_child(v); testo(v,DL.n,24,ORO,FB); testo(v,DL.r[di],26).custom_minimum_size.y=72
	for q in S: carta(v,q[0],"","",_scelta.bind(q[1]),{s=22,spenta=q.size()>2 and q[2]})
	if S.is_empty() or DL.has("resta"): tasto(v,Lingua.t("Basta così") if S else Lingua.t("Avanti") if not ult else Lingua.t("Addio"),_via_dialogo if S else _prossima,"rosso")
	primo.grab_focus.call_deferred()
func _premio():
	if DL.has("f"): var f:Callable=DL.f; DL.erase("f"); if f.is_valid(): f.call()
func _scelta(f:Callable): _premio(); f.call()
func _prossima():
	if di<DL.r.size()-1: di+=1; _riga(); return
	_via_dialogo()
func _via_dialogo(): # anche uscendo prima della fine il regalo non si perde
	_premio(); g.C.saluta()
# ---- comandi nei menu ----
func cattura(e:InputEvent)->bool:
	if cap==null: return false
	if Time.get_ticks_msec()-capT<200: return true
	if e is InputEventKey and e.pressed and e.physical_keycode==KEY_ESCAPE: cap=null; apri("comandi"); return true
	var c:=Salva.codice(e)
	if c=="": return not e is InputEventMouseMotion
	var pad:=c[0] in ["B","A"]
	if pad!=(cap[1]=="pad"): return true
	if c=="B6" or c.begins_with("KF") and c.length()>2: return true
	Salva.assegna(cap[0],cap[1],c); cap=null; apri("comandi"); return true
func comando(e:InputEvent):
	if scr=="": return
	if e is InputEventMouseMotion and sc: sc.follow_focus=false
	if e is InputEventJoypadMotion or e is InputEventJoypadButton and e.button_index in [11,12,13,14]: get_viewport().set_input_as_handled(); return # le direzioni del controller le legge _process
	if e is InputEventKey and sc: sc.follow_focus=true
	if e.is_echo() and not (e.is_action("ui_up") or e.is_action("ui_down") or e.is_action("ui_left") or e.is_action("ui_right")): return
	if scr=="taccuino" and e.is_pressed() and not e.is_echo(): # schede: Q ed E, o i tasti dorsali
		var dv:=0
		if e is InputEventKey: dv=-1 if e.physical_keycode==KEY_Q else 1 if e.physical_keycode==KEY_E else 0
		elif e is InputEventJoypadButton: dv=-1 if e.button_index==9 else 1 if e.button_index==10 else 0
		if dv: get_viewport().set_input_as_handled(); gira_scheda(dv); return
		if e.is_action_pressed("diario"): posto=""
	if e.is_action_pressed("ui_cancel") or e.is_action_pressed("pausa") or scr=="taccuino" and e.is_action_pressed("diario"): get_viewport().set_input_as_handled(); indietro()
func _process(dt:float):
	if scr=="" or cap!=null or g.prova() and not tast: dirP=""; return
	var v:=Vector2(Input.get_joy_axis(0,0),Input.get_joy_axis(0,1)); var q:=""
	if Input.is_joy_button_pressed(0,11): q="ui_up"
	elif Input.is_joy_button_pressed(0,12): q="ui_down"
	elif Input.is_joy_button_pressed(0,13): q="ui_left"
	elif Input.is_joy_button_pressed(0,14): q="ui_right"
	elif v.length()>(.3 if dirP else .55): q=("ui_right" if v.x>0 else "ui_left") if absf(v.x)>absf(v.y) else ("ui_down" if v.y>0 else "ui_up")
	rip-=dt
	if q=="" : dirP=""; return
	if q==dirP and rip>0: return
	rip=.38 if q!=dirP else .13; dirP=q; muovi(q)
func muovi(q:String):
	if sc: sc.follow_focus=true
	for p in [true,false]: var a:=InputEventAction.new(); a.action=q; a.pressed=p; get_viewport().push_input(a)
