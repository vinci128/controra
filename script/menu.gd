extends CanvasLayer
# Titolo, scelta della lama, focara, viaggio, pausa, zaino e taccuino, comandi, opzioni, dialoghi, scene, fine
var g; var R:Control; var scr:=""; var pagU=""; var cap=null; var capT:=0; var dal_gioco:=false; var F:Font; var FB:Font; var FT:Font; var sc:ScrollContainer; var primo:Control
var SQ:=[]; var si:=0; var sf=null; var DL={}; var di:=0; var rip:=0.0; var dirP:=""; var tast:=false; var conf:=false
const CH:=Color(.97,.93,.85); const ORO:=Color(.9,.72,.4); const TEN:=Color(.85,.78,.72)
const LV={v=["Vita","Più salute"],r=["Fiato","Più stamina"],f=["Forza","Più danno"],t=["Mestiere","Recuperi più vita in guardia, parata perfetta più ampia"]}
const REGOLE=[["Parata perfetta","Premi Guardia un attimo prima del colpo: nessun danno, e il nemico si sbilancia."],["Guardia","Tenuta, trasforma parte del danno in vita chiara: la riprendi colpendo subito."],["Freccia rossa","Qualcuno che non vedi sta per colpirti da quella parte. Si toglie dalle Opzioni."],["Strummolo","Tieni premuto finché lo spago è tutto avvolto, poi lascia: gira da solo e punge chi ha vicino. Premi di nuovo per richiamarlo. Lo spago arriva a undici metri."],["Bagliore rosso","Attacco furioso. Si ferma solo con la parata perfetta, oppure esci dalla sua portata."],["Barra che lampeggia","Il nemico sta per cedere: colpiscilo con un Forte caricato o un'Arte, poi avvicinati e premi Colpo per il colpo fatale."],["Alle spalle","Colpo da dietro su chi non ti ha visto è fatale."],["Olio","Cura. Finite le ampolle, colpendo i nemici ne riempi una."],["Guardia rotta","Spallate e calci tolgono molto fiato a chi resta in guardia: schiva di lato."],["Cerchi e anelli","I cerchi a terra scoppiano quando si riempiono: spostati. Gli anelli si attraversano schivando."],["Oggetti","Friselle, peperoncino e sale si trovano per terra o si barattano. «Usa oggetto» consuma quello mostrato sotto le barre, «Cambia oggetto» passa al successivo."],["Focara","Da una focara accesa puoi viaggiare verso tutte le altre che hai già acceso."],["Affila","Il filo si consuma: tieni fermo il passo e affila la lama."]]
func _ready():
	layer=2; process_mode=PROCESS_MODE_ALWAYS; F=load("res://font/alegreya-sans-latin-500-normal.woff2"); FB=load("res://font/alegreya-sans-latin-700-normal.woff2"); FT=load("res://font/grenze-gotisch-latin-700-normal.woff2")
	R=Control.new(); R.set_anchors_preset(15); R.mouse_filter=2; add_child(R)
# ---- mattoni ----
func testo(p:Node,t:String,s:=22,c:=CH,f:Font=null,w:=0.0)->Label:
	var l:=Label.new(); l.text=t; l.autowrap_mode=3; l.add_theme_font_override("font",f if f else F); l.add_theme_font_size_override("font_size",s); l.add_theme_color_override("font_color",c); l.add_theme_color_override("font_shadow_color",Color(0,0,0,.6)); l.add_theme_constant_override("shadow_offset_y",1); l.mouse_filter=2; l.size_flags_horizontal=3; if w>0: l.custom_minimum_size.x=w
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
	if g.modo=="pausa" and scr=="": dal_gioco=id=="taccuino"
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
		"fuoco": g.alzati()
		"scena": _fine_scena()
		"dialogo": _via_dialogo()
		"titolo","fine","": pass
		_: torna()
# ---- schermate ----
func _titolo():
	velo(.2,.9)
	var v:=VBoxContainer.new(); v.set_anchors_and_offsets_preset(12,0,70); v.anchor_top=1; v.anchor_bottom=1; v.grow_vertical=0; v.offset_left=90; v.offset_right=-90; v.offset_bottom=-60; v.add_theme_constant_override("separation",16); R.add_child(v); var l:=testo(v,"Controra",190,CH,FT); l.add_theme_constant_override("line_spacing",-40)
	testo(v,"In Puglia la campana ha suonato l'una e non ha più suonato le due. Dormono tutti, sotto un sole nero, e quello che sognano è uscito per strada. Tu sei l'unico sveglio, dentro il sonno degli altri.",24,CH,null,760).size_flags_horizontal=0
	var h:=riga(v); var s=Salva.partita(); var c:bool=s!=null and s.time>5
	if c: tasto(h,"Continua",func(): g.continua(s); chiudi(),"rosso")
	tasto(h,"Nuova partita" if c else "Comincia",apri.bind("lama"),"scuro" if c else "rosso"); tasto(h,"La storia",func(): scena(Terreno.gioco().intro,g.titolo)); tasto(h,"Comandi",apri.bind("comandi")); tasto(h,"Opzioni",apri.bind("opzioni")); tasto(h,"Esci",g.esci)
func lame(p:Node,f:Callable,ok:=true):
	var A=Terreno.gioco().armi; var q:=griglia(p,1)
	var mie:Array=g.S.lame if g.S else Salva.nuova().lame
	for k in A: if mie.has(k): carta(q,A[k].n,A[k].d,"",f.bind(k),{em=A[k].x,sel=g.S!=null and g.S.w==k,spenta=not ok and g.S.w!=k,k="lama "+k})
func _lama():
	var v:=pannello("Scegli la lama",false); testo(v,"Potrai cambiarla dallo zaino o a ogni focara."); var s=Salva.partita()
	if s and s.time>5: testo(v,"La nuova partita prende il posto di quella salvata"+(", che resta da parte: la riprendi da questa schermata." if s.time>60 else "."),22,Color(1,.65,.5))
	lame(v,func(k): g.comincia(k)); var h:=riga(v); tasto(h,"Indietro",torna,"rosso"); var b=Salva.partita(Salva.PRIMA)
	if b: tasto(h,"Riprendi la partita da parte (livello %d, %d min)"%[b.lv.v+b.lv.r+b.lv.f+b.lv.t+1,int(b.time/60)],func(): Salva.scambia(); g.continua(Salva.partita()); chiudi())
func _fuoco():
	var S=g.S; var c:int=g.costo(g.livelli()); var v:=pannello("Focara"); testo(v,"%s. Livello %d."%[g.F(S.fire).n,g.livelli()+1]); capo(v,"Offri lacrime al fuoco"); var n:=0; var sp:=0
	while sp+g.costo(g.livelli()+n)<=S.tears: sp+=g.costo(g.livelli()+n); n+=1
	var h:=HBoxContainer.new(); v.add_child(h); testo(h,"Le tue lacrime: %d"%S.tears,23,ORO,FB); var a:=testo(h,"Prossimo livello: %d"%c,23,ORO,FB); a.horizontal_alignment=2
	var b:=ProgressBar.new(); b.max_value=c; b.value=S.tears; b.show_percentage=false; b.custom_minimum_size.y=12; var s1:=StyleBoxFlat.new(); s1.bg_color=Color(.56,.82,.9); var s2:=StyleBoxFlat.new(); s2.bg_color=Color(.05,.03,.05); b.add_theme_stylebox_override("fill",s1); b.add_theme_stylebox_override("background",s2); v.add_child(b)
	testo(v,("Bastano per %s: scegli cosa migliorare."%("un livello" if n==1 else "%d livelli"%n)) if n else "Te ne mancano %d: si raccolgono sconfiggendo i nemici."%(c-S.tears),20,TEN); var q:=griglia(v)
	for k in LV: carta(q,"%s %d"%[LV[k][0],S.lv[k]+1],LV[k][1],"%d lacrime"%c,_livello.bind(k),{spenta=S.tears<c,rosso=true,k="lv "+k})
	capo(v,"Lama","%d di %d"%[S.lame.size(),Terreno.gioco().armi.size()]); lame(v,func(k): S.w=k; g.P.riempi(); g.salva(); apri("fuoco")); var p:=piede(); var t:=tasto(p,"Torna in cammino",g.alzati,"rosso"); primo=t; tasto(p,"Viaggia tra le focare",apri.bind("viaggia")); tasto(p,"Zaino e taccuino",apri.bind("taccuino"))
func _livello(k:String):
	var c:int=g.costo(g.livelli())
	if g.S.tears<c: return
	g.S.tears-=c; g.S.lv[k]+=1; g.P.riempi(); g.salva(); g.sfx("pick"); apri("fuoco")
func _viaggia():
	var v:=pannello("Viaggia"); testo(v,"Il fuoco conosce i fuochi già accesi.")
	for z in Terreno.gioco().cammino:
		var L:Array=z[1].filter(func(i): return g.S.seen[int(i)])
		var V:Array=z[1].filter(func(i): var f:Dictionary=g.F(int(i)); return not i in L and f.has("via") and g.S.boss.get(f.dopo,false)) # spente, ma la strada e' aperta
		if L.is_empty() and V.is_empty(): continue
		capo(v,z[0],"%d di %d"%[L.size(),z[1].size()]); var q:=griglia(v)
		for i in L: carta(q,g.F(int(i)).n,"","sei qui" if int(i)==g.S.fire else "",func(): chiudi(); g.viaggia_focara(int(i)),{spenta=int(i)==g.S.fire})
		for i in V: carta(q,g.F(int(i)).n,g.F(int(i)).via,"ancora spenta",null,{spenta=true})
	var t:=tasto(piede(),"Indietro",torna,"rosso"); if primo==null: primo=t
func _pausa():
	var v:=pannello("Pausa",false); v.size_flags_vertical=4; v.custom_minimum_size.x=420; v.size_flags_horizontal=0; (v.get_parent() as MarginContainer).add_theme_constant_override("margin_left",120)
	for q in [["Riprendi",g.torna,"rosso"],["Zaino e taccuino",apri.bind("taccuino"),"scuro"],["Comandi e regole",apri.bind("comandi"),"scuro"],["Opzioni",apri.bind("opzioni"),"scuro"],["Torna al titolo",func(): g.salva(); g.dissolvi(g.titolo),"scuro"],["Esci dal gioco",func(): g.salva(); g.esci(),"scuro"]]: tasto(v,q[0],q[1],q[2]).size_flags_horizontal=3
func _taccuino():
	var S=g.S; var D=Terreno.gioco(); var b:Array=g.C.borsa(); var ok:bool=g.in_pace(); var v:=pannello("Zaino e taccuino")
	if not S.uso in b: S.uso=b[0] if b else null
	capo(v,"Oggetti","scegli quello da tenere in mano")
	for k in b: carta(v,"%s ×%d"%[D.usi[k].n,S.bag[k]],D.usi[k].d,"",func(): S.uso=k; g.salva(); apri("taccuino"),{sel=S.uso==k,ico=g.hud.icona(k),k="uso "+k,em="In mano. Si usa con %s."%g.lab("uso") if S.uso==k else ""})
	if b.is_empty(): testo(v,"Vuoto. Friselle, peperoncino e sale si trovano per terra, e a Vieste si barattano.",21,TEN)
	capo(v,"Lama","%d di %d"%[S.lame.size(),D.armi.size()] if ok else "non si cambia con i nemici addosso"); lame(v,func(k):
		if k!=S.w and g.in_pace(): S.w=k; g.P.lama(k); g.sfx("pick"); g.salva(); apri("taccuino")
	,ok)
	capo(v,"Oggetti chiave","%d di %d"%[S.rel.size(),D.rel.size()])
	for r in D.rel:
		if S.rel.has(r.id): carta(v,r.n,r.m,"",null,{stile="blu",ico=Cose.icona(r.svg),lato=68,c=Color(.75,.92,1),em=r.get("e",""),nota=true})
	if S.rel.is_empty(): testo(v,"Si trovano nelle colonne di luce azzurra e battendo i boss.",21,TEN)
	var P:Array=D.pag.filter(func(p): return p.has("id")); var aree:=[]; var nuo:Carta=null; capo(v,"Taccuino","%d pagine su %d"%[S.letti.size(),P.size()]); testo(v,"Le altre si aggiungono passando vicino ai libri aperti.",21,TEN)
	for p in P: if not p.a in aree: aree.append(p.a)
	for a in aree:
		var L:=P.filter(func(p): return p.a==a); var T:=L.filter(func(p): return S.letti.has(p.id)); capo(v,a,"%d di %d"%[T.size(),L.size()])
		for p in T:
			var k:=carta(v,p.n,p.m,"",null,{c=ORO,nota=true})
			if p.id==pagU: nuo=k
	if primo==null or nuo: primo=nuo
	g.hud.pagT=0; pagU=""; var t:=tasto(piede(),"Indietro",torna,"rosso"); if primo==null: primo=t
func _comandi():
	var v:=pannello("Comandi"); var q:=griglia(v); q.add_theme_constant_override("h_separation",18)
	for r in REGOLE: var l:=testo(q,r[0],21,ORO,FB); l.size_flags_horizontal=0; l.custom_minimum_size.x=200; testo(q,r[1],21)
	capo(v,"Tasti"); testo(v,"Scegli un tasto da cambiare, poi premi quello nuovo. Esc annulla.",21,TEN); var t:=griglia(v,3); var K:=Salva.tasti("kb"); var P:=Salva.tasti("pad")
	for x in ["Azione","Tastiera e mouse","Controller"]: testo(t,x,21,ORO,FB)
	for a in Salva.AZ:
		testo(t,a[1],21).size_flags_vertical=4; carta(t,Salva.nome(K[a[0]]),"","",_cambia.bind(a[0],"kb"),{s=21,k=a[0]+" kb"})
		if P.has(a[0]): carta(t,Salva.nome(P[a[0]]),"","",_cambia.bind(a[0],"pad"),{s=21,k=a[0]+" pad"})
		else: testo(t,"Levetta sinistra",21,TEN).size_flags_vertical=4
	var p:=piede(); primo=tasto(p,"Indietro",torna,"rosso"); tasto(p,"Ripristina tasti",func(): Salva.O.kb={}; Salva.O.pad={}; Salva.tieni_opzioni(); Salva.applica_tasti(); apri("comandi"))
func _cambia(a:String,d:String):
	cap=[a,d]; capT=Time.get_ticks_msec(); var k=get_viewport().gui_get_focus_owner()
	if k is Carta: (k.find_children("*","Label",true,false)[0] as Label).text="Premi…"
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
	var v:=pannello("Opzioni"); var O=Salva.O; var sn:=[[true,"Sì"],[false,"No"]]
	scegli(v,"Qualità grafica",[[0,"Bassa"],[1,"Media"],[2,"Alta"],[3,"Ultra"]],O.q,func(x): O.q=x; g.qualita()); cursore(v,"Risoluzione interna","scala",.5,1.5,.1,g.qualita); cursore(v,"Volume generale","vol",0,1,.05,g.volume); cursore(v,"Volume della musica","mus",0,1,.05,g.volume); cursore(v,"Volume degli effetti","eff",0,1,.05,g.volume); scegli(v,"Scritte e menu",[[1.0,"Normali"],[1.2,"Grandi"],[1.4,"Molto grandi"]],O.testo,func(x): O.testo=x; g.grandezza()); cursore(v,"Campo visivo","campo",50,80,1,func(): pass,true); cursore(v,"Tremolio della visuale","trem",0,1,.1,func(): pass); cursore(v,"Velocità visuale","sens",.4,2,.1,func(): pass)
	scegli(v,"Visuale verticale invertita",sn,O.invY,func(x): O.invY=x); scegli(v,"Vibrazione del controller",sn,O.vib,func(x): O.vib=x; g.vibra(.2,.6)); scegli(v,"Avviso dei colpi fuori vista",sn,O.avvisi,func(x): O.avvisi=x); scegli(v,"Mostra i fotogrammi al secondo",sn,O.fps,func(x): O.fps=x); scegli(v,"Schermo intero",sn,O.pieno,func(x): O.pieno=x; g.schermo_pieno(x)); tasto(piede(),"Indietro",torna,"rosso")
func _fine():
	velo(0,.8)
	var v:=VBoxContainer.new(); v.anchor_top=1; v.anchor_bottom=1; v.anchor_right=1; v.grow_vertical=0; v.offset_left=90; v.offset_right=-90; v.offset_bottom=-60; v.add_theme_constant_override("separation",16); R.add_child(v); testo(v,"Sono le due",130,CH,FT)
	testo(v,"Il batacchio torna alla campana. Due rintocchi risalgono la Puglia, da Leuca al Gargano, e dietro le imposte qualcuno si stiracchia. Ci hai messo %d minuti e sei caduto %d %s."%[int(g.S.time/60),g.S.deaths,"volta" if g.S.deaths==1 else "volte"],25,CH,null,900).size_flags_horizontal=0
	var h:=riga(v); tasto(h,"Ricomincia, più dura",func(): chiudi(); g.piu_dura(),"rosso"); tasto(h,"Torna al titolo",func(): g.dissolvi(g.titolo)); tasto(h,"Esci dal gioco",g.esci)
# ---- scene raccontate ----
static func bb(t:String)->String: return t.replace("<b>","[color=#f0c878]").replace("</b>","[/color]")
func scena(L:Array,f:Callable): SQ=L; si=-1; sf=f; scr="scena"; pulisci(); g.modo="scena"; g.topo(false); _avanti()
func _avanti():
	if g.passo_f!=null: return
	si+=1
	if si>=SQ.size(): _fine_scena(); return
	pulisci(); g.dissolvi(_quadro)
func _quadro():
	if scr!="scena": return
	var q=SQ[si]; g.entra(Terreno.zona_di(q.p[1])); g.P.position=Vector3(q.p[0],g.T.quota(q.p[0],q.p[1]),q.p[1]); g.P.vis.visible=false; g.inq={c=Vector3(q.c[0],q.c[1],q.c[2]),g=Vector3(q.g[0],q.g[1],q.g[2])}; g.inqT=0
	if q.has("b"): g.sfx("bell")
	pulisci(); velo(.35,.92)
	var v:=VBoxContainer.new(); v.anchor_top=1; v.anchor_bottom=1; v.anchor_right=1; v.grow_vertical=0; v.offset_left=90; v.offset_right=-90; v.offset_bottom=-54; v.add_theme_constant_override("separation",12); R.add_child(v); testo(v,"%d di %d"%[si+1,SQ.size()],20,TEN); var r:=RichTextLabel.new(); r.bbcode_enabled=true; r.fit_content=true; r.scroll_active=false; r.custom_minimum_size.x=900; r.size_flags_horizontal=0; r.mouse_filter=2; r.add_theme_font_override("normal_font",F); r.add_theme_font_size_override("normal_font_size",30); r.add_theme_color_override("default_color",CH); r.text=bb(q.t); v.add_child(r)
	var h:=riga(v); tasto(h,"In cammino" if si==SQ.size()-1 else "Avanti",_avanti,"rosso"); if SQ.size()>1: tasto(h,"Salta",_fine_scena)
	primo.grab_focus.call_deferred(); r.modulate.a=0; r.create_tween().tween_property(r,"modulate:a",1.0,.8)
func _fine_scena():
	if sf==null: return
	var f:Callable=sf; sf=null; g.passo_f=null; g.dissolvi(func(): g.inq={}; chiudi(); f.call())
# ---- dialoghi ----
func dialogo(d:Dictionary): DL=d; di=0; g.modo="dialogo"; g.topo(false); _riga()
func _riga():
	pulisci(); scr="dialogo"; var ult:bool=di>=DL.r.size()-1; var S:Array=DL.s.call() if ult and DL.has("s") else []; var c:=Carta.new("scuro"); c.focus_mode=0; c.mouse_default_cursor_shape=0; c.nota=true; c.anchor_left=.5; c.anchor_right=.5; c.anchor_top=1; c.anchor_bottom=1; c.offset_left=-430; c.offset_right=430; c.offset_bottom=-48; c.grow_vertical=0; R.add_child(c); var v:=VBoxContainer.new(); v.add_theme_constant_override("separation",10); c.add_child(v); testo(v,DL.n,24,ORO,FB); testo(v,DL.r[di],26).custom_minimum_size.y=72
	for q in S: carta(v,q[0],"","",_scelta.bind(q[1]),{s=22,spenta=q.size()>2 and q[2]})
	if S.is_empty() or DL.has("resta"): tasto(v,"Basta così" if S else "Avanti" if not ult else "Addio",_via_dialogo if S else _prossima,"rosso")
	primo.grab_focus.call_deferred()
func _premio():
	if DL.has("f"): var f:Callable=DL.f; DL.erase("f"); f.call()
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
