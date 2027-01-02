class_name Gioco extends Node3D
# Regole a 120 passi al secondo, disegno alla frequenza dello schermo. Una zona alla volta nell'albero.
# modo: titolo, gioco, pausa, fuoco, dialogo, scena, fine
var P:Giocatore; var E:=[]; var boss=null; var mira=null; var now:=0.0; var ult:=-9.0; var S=null; var modo:="titolo"
var ST:Strummolo; var I:={x=0.0,y=0.0,run=false,guard=false,heavy=false,lancio=false,buf="",bt=0.0,gT=-9.0,lastG=-9.0}
var cy:=0.0; var cp:=.24; var cf:=Vector3.ZERO; var cd:=5.0; var cam:Camera3D; var spalla:=0.0; var scossa:=0.0; var stop:=0.0; var lento:=0.0; var rosso:=0.0; var nero:=1.0; var neroT:=0.0; var passo_f=null
var zona:=""; var Z:Node3D; var cache:={}; var chieste:={}; var T:Terreno; var X:Tiri; var C:Cose; var M; var hud; var morti:={}; var base_l:={}; var fuochi:=[]; var lume:OmniLight3D
var schegge:Schegge; var lampi:Schegge; var attese:=[]; var pad:=false; var padT:=-9.0; var spT:=-1.0; var ld:=0.0; var cambT:=0.0; var tipI:=0
var luceP:OmniLight3D; var amb:Environment; var soleN:DirectionalLight3D; var giorno:=0.0; var giornoT:=0.0; var mus:={}; var brano:=""; var tema:=""; var forza:=0.0; var suoni:={}; var voci:=[]; var iv:=0; var voci3:=[]; var iv3:=0; var mare:AudioStreamPlayer; var vento:AudioStreamPlayer; var azione_ora=null; var ddt:=0.0; var cicale:AudioStreamPlayer; var campana:AudioStreamPlayer; var inq={}; var inqT:=0.0; var aria:Aria
const VARCO={cavaliere=[1,0],tarantata=[3,1],dama=[4,2],leucasia=[5,3],pizzomunno=[6,4],gargano=[7,5],diomede=[11,6],scazzamurill=[18,7],tauro=[19,8]}
const MUSICHE=["titolo","peschici","segrete","vieste","monte","grotta","calena","umbra","tremiti","diomede","terra","salento","dama","pizzomunno","gargano","cavaliere","tarantata","tarantata2","leucasia","finale","sogno","scazzamurill","uria","tauro"] # rese da strumenti/musica.py; i boss hanno il brano col loro nome
const REL_BOSS={dama="vitello",cavaliere="rosone",tarantata="nastro",leucasia="batacchio",pizzomunno="remo",gargano="freccia",diomede="bronzo",tauro="gomitolo"}
static func prova()->bool: return OS.has_environment("CONTRORA_PROVA")
func F(i:int)->Dictionary: return Terreno.gioco().focare[i]
func _ready():
	process_mode=PROCESS_MODE_ALWAYS; Salva.opzioni(); canali(); grandezza(); Salva.applica_tasti(); Mosse.carica(); randomize()
	cam=Camera3D.new(); cam.fov=62; cam.near=.08; cam.far=1400; add_child(cam); cam.make_current()
	schegge=Schegge.new(false); lampi=Schegge.new(true); add_child(schegge); add_child(lampi); X=Tiri.new(); X.g=self; add_child(X); aria=Aria.new(); aria.g=self; add_child(aria); C=Cose.new(); C.g=self; add_child(C)
	luceP=OmniLight3D.new(); luceP.omni_range=9; luceP.light_energy=0; luceP.light_color=Color(1,.85,.55); add_child(luceP)
	lume=OmniLight3D.new(); lume.omni_range=11; lume.light_energy=0; lume.light_color=Color(1,.72,.45); lume.omni_attenuation=1.4; lume.light_specular=.2; lume.light_volumetric_fog_energy=.15; add_child(lume)
	campana=AudioStreamPlayer.new(); campana.stream=load("res://suoni/campana.ogg"); campana.bus=&"Effetti"; campana.max_polyphony=3; add_child(campana)
	for n in ["swing","hit","block","perfect","fury","hurt","stag","charge","heal","dodge","bell","boom","step","pick","grind"]: suoni[n]=load("res://suoni/%s.wav"%n)
	for n in ["contadino","pescatore","fantoccio","bandista","galeotto","frate","schermidore","musiva","elefante","pietra","sirena","dama","tarantata","folletto","gatta","berta","gallo","asino","tauro","acqua"]: suoni["v_"+n]=load("res://suoni/v_%s.wav"%n)
	for i in 20: var v:=AudioStreamPlayer3D.new(); v.bus=&"Effetti"; v.unit_size=9; v.max_distance=48; v.panning_strength=1.4; v.attenuation_filter_cutoff_hz=20500; add_child(v); voci3.append(v)
	for i in 16: var v:=AudioStreamPlayer.new(); v.bus=&"Effetti"; add_child(v); voci.append(v)
	for n in MUSICHE: mus[n]=_brano("musica_"+n)
	cicale=_brano("cicale"); cicale.bus=&"Effetti"; mare=_brano("mare"); mare.bus=&"Effetti"; vento=_brano("vento"); vento.bus=&"Effetti"; P=Giocatore.new(); add_child(P); so=Sogno.new(); so.g=self; add_child(so); hud=load("res://script/hud.gd").new(); hud.g=self; add_child(hud); add_child(Icone.new()); Specchio.scalda(self); M=load("res://script/menu.gd").new(); M.g=self; add_child(M)
	if OS.has_feature("mobile"): Engine.physics_ticks_per_second=60; Engine.max_physics_steps_per_frame=4; Engine.max_fps=30
	to=Tocco.new(); to.g=self; add_child(to); get_tree().auto_accept_quit=false; get_tree().quit_on_go_back=false
	volume(); entra("terra"); P.nasci(self); ST=Strummolo.new(); add_child(ST); ST.crea(self); titolo(); schermo_pieno(Salva.O.pieno and not prova())
func _brano(n:String)->AudioStreamPlayer:
	var v:=AudioStreamPlayer.new(); v.bus=&"Musica"; v.volume_db=-60; add_child(v); var f:="res://suoni/%s.ogg"%n
	if ResourceLoader.exists(f): v.stream=load(f); v.stream.loop=true
	f="res://suoni/%s_b.ogg"%n
	if v.stream and ResourceLoader.exists(f): # due strati insieme: il secondo sale col combattimento
		var s:=AudioStreamSynchronized.new(); s.stream_count=2; s.set_sync_stream(0,v.stream); var b:AudioStream=load(f); b.loop=true; s.set_sync_stream(1,b); s.set_sync_stream_volume(1,-60); v.stream=s
	return v
func canali():
	for n in ["Musica","Effetti"]:
		if AudioServer.get_bus_index(n)<0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1,n)
func volume():
	for q in [["Master","vol"],["Musica","mus"],["Effetti","eff"]]: var i:=AudioServer.get_bus_index(q[0]); var u:float=Salva.O[q[1]]; AudioServer.set_bus_volume_db(i,linear_to_db(maxf(.0001,u))); AudioServer.set_bus_mute(i,u<=.001)
func grandezza(): get_window().content_scale_factor=Salva.O.testo # scritte, barre e menu
func schermo_pieno(si:bool): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if si else DisplayServer.WINDOW_MODE_WINDOWED)
func topo(si:bool): Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if si and not prova() else Input.MOUSE_MODE_VISIBLE
# ---- zone ----
func entra(n:String):
	if zona==n: return
	svuota(); if Z: remove_child(Z)
	if not cache.has(n): cache[n]=_carica(n).instantiate()
	var piu:String={segrete="cisterna",peschici="borgo"}.get(n,"") # la galleria della cisterna e i vicoli nuovi di Peschici stanno in una scena a parte
	if piu!="" and not cache[n].has_node(piu.capitalize()): var q:Node=load("res://scene/zone/%s.tscn"%piu).instantiate(); q.name=piu.capitalize(); cache[n].add_child(q)
	Z=cache[n]; add_child(Z); move_child(Z,0); zona=n; T=Terreno.di(n); amb=(Z.get_node("Aria") as WorldEnvironment).environment; soleN=Z.get_node("SoleNero"); aria.applica(n,Z)
	if not Z.has_meta("base"): Z.set_meta("base",_base())
	base_l=Z.get_meta("base"); fuochi=[]
	for f in Z.get_node("Focare").get_children(): fuochi.append([f,int(String(f.name).substr(1))]); if not f.has_node("Braci"): _braci(f)
	aggiorna_fuochi(); qualita(); luce_giorno(giorno); festa(false)
func _base()->Dictionary: return {e=amb.tonemap_exposure,s=soleN.light_energy,c=soleN.light_color,f=amb.fog_light_color,v=amb.volumetric_fog_albedo,a=amb.ambient_light_energy,n=amb.fog_density}
func _carica(n:String)->PackedScene:
	var f:="res://scene/zone/%s.tscn"%n; return ResourceLoader.load_threaded_get(f) if chieste.has(n) else load(f)
# le altre zone si leggono in sottofondo, una alla volta. Leggerle fa scattare il gioco: chi parte subito aspetta al buio, al massimo 4 secondi
var pronte:=false; var buio:=0.0
func _anticipa():
	if pronte: return
	for n in ["peschici","segrete","vieste","tremiti","monte","terra","salento","calena","umbra","sogno","uria"]:
		if cache.has(n): continue
		if not chieste.has(n): chieste[n]=1; ResourceLoader.load_threaded_request("res://scene/zone/%s.tscn"%n); return
		if ResourceLoader.load_threaded_get_status("res://scene/zone/%s.tscn"%n)==ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
	pronte=true
func _braci(f:Node3D): # una focara spenta si deve vedere da lontano, anche al buio
	var s:=Sprite3D.new(); s.name="Braci"; var t:=GradientTexture2D.new(); t.fill=1; t.fill_from=Vector2(.5,.5); t.fill_to=Vector2(1,.5); t.width=64; t.height=64; t.gradient=Gradient.new(); t.gradient.offsets=PackedFloat32Array([0,.25,1]); t.gradient.colors=PackedColorArray([Color(1,.5,.2,.9),Color(.9,.25,.06,.4),Color(.5,.05,0,0)]); s.texture=t; s.pixel_size=.022; s.billboard=1; s.position.y=.42; s.shaded=false; s.render_priority=1; s.modulate=Color(1.6,1.2,1); f.add_child(s); var l:=OmniLight3D.new(); l.name="LuceBraci"; l.light_color=Color(1,.38,.12); l.light_energy=.9; l.omni_range=3.5; l.position.y=.5; f.add_child(l)
func aggiorna_fuochi():
	for q in fuochi:
		var on:bool=modo=="titolo" or S!=null and S.seen[q[1]]; q[0].get_node("Fiamma").visible=on; q[0].get_node("Luce").visible=on; q[0].get_node("Braci").visible=not on; q[0].get_node("LuceBraci").visible=not on
func festa(si:bool): # luminarie dell'arena della Tarantata
	if zona=="terra": Z.get_node("LumiFesta1").visible=si; Z.get_node("Luminarie1").material_override.set_shader_parameter("forza",2.4 if si else .25)
func svuota():
	for e in E: e.queue_free()
	E=[]; X.pulisci(); boss=null; mira=null; brano=""; forza=0
func altro(i:int,q)->String: # nella partita piu' dura un nemico su tre viene da un altro posto
	var L:Array=Terreno.gioco().scambi.get(zona,[]); if S.ng<1 or L.is_empty() or i%3 or q.size()>4 or q[0] in ["paladino","pietra","frate"] or Mosse.T[q[0]].has("boss"): return q[0]
	return L[(i/3+S.ng)%L.size()]
var mini=null; var visti_m:={}; var bevT:=0.0
func popola():
	svuota(); festa(false); var L:Array=Terreno.gioco().spawn
	if vi: mini=null; visti_m={}; for b in VARCO: T.cancello(VARCO[b][0],false)
	if vi: vi.popola(); C.prepara(); aggiorna_fuochi(); return
	for i in L.size():
		var q=L[i]
		if Terreno.zona_di(q[2])!=zona or morti.has(i) or S.boss.get(q[0],false) or S.npc.has("pupo_%d"%i) or Gente.via(S,q[0],q[2]): continue
		var e:=Nemico.new(); add_child(e); e.nasci(self,altro(i,q),Vector3(q[1],0,q[2]),q[3],q.size()>4,i); E.append(e)
	mini=null; visti_m={}; var K:Array=Terreno.gioco().mini
	for q in K: if Terreno.zona_di(q.z)==zona and not S.mini.has(q.t) and (not q.has("se") or S.npc.get(q.se,0)==2): nasce_mini(q.t)
	for b in VARCO: nebbia(b,false)
	T.cancello(2,not S.boss.get("cavaliere",false))
	for q in Terreno.gioco().porte: T.cancello(int(q.g),not Cose.aperta(q,S))
	C.prepara(); so.posa(); aggiorna_fuochi()
func nasce_mini(t:String)->Nemico: # quelli con "se" compaiono solo quando la loro storia arriva al passo 2
	var K:Array=Terreno.gioco().mini
	for i in K.size(): if K[i].t==t: var q:Dictionary=K[i]; var e:=Nemico.new(); add_child(e); e.mini=q; e.nasci(self,t,Vector3(q.x,0,q.z),q.y,false,1000+i); E.append(e); return e
	return null
func nebbia(b:String,chiusa:bool):
	T.cancello(VARCO[b][0],chiusa); var n=Z.get_node_or_null("Nebbie/N%d"%VARCO[b][1])
	if n: n.visible=not (S and S.boss.get(b,false)); n.material_override.set_shader_parameter("forza",.75 if chiusa else 1.0)
func sotto()->bool: return zona=="monte" and P.position.z>2712 and not (P.position.z>2752.6 and P.position.z<2767.4) # scale e grotta; l'atrio e' a cielo aperto
func in_chiesa()->bool: return zona=="tremiti" and P.position.z>3182 and P.position.z<3209 and absf(P.position.x-1.5)<8
func suolo(p:Vector3)->Vector3: return Vector3(p.x,T.quota(p.x,p.z),p.z)
func metti(x:float,z:float,y:float): P.metti(Vector3(x,0,z),y); cf=P.position+Vector3.UP*1.5; cy=y; cp=.24; cd=4; P.libero(.01); P.sp=0; P.inv=1; if ST: ST.riponi()
func poi(t:float,f:Callable): attese.append([t,f])
func quando_libero(t:float,f:Callable): poi(t,_se_libero.bind(f))
func _se_libero(f:Callable):
	if modo=="gioco" and not P.st in ["dead","exec"] and passo_f==null: f.call()
	else: quando_libero(.3,f)
func dissolvi(f:Callable): 
	if passo_f==null: passo_f=f; neroT=1
# ---- numeri di chi gioca ----
func impugna(k:String): # la lama di prima va a tracolla
	if k==S.w: return
	S.w2=S.w; S.w=k; P.lama(k); P.combo=0
func ha(id:String)->bool: return S!=null and S.rel.has(id)
func vita()->float: return 100.0+S.lv.v*14+Robe.eff(S,"vita") if S else 100.0
func fiato()->float: return (100.0+S.lv.r*9+Robe.eff(S,"fiato"))*(.75 if S.npc.get("peso",0)==1 or boss and boss.tipo=="scazzamurill" and boss.lit and not boss.f3 else 1.0) if S else 100.0
func per(k:String)->float: return 1+Robe.eff(S,k)*.01 # effetto percentuale di quello che hai addosso
func ingegno()->float: return 1+S.lv.i*.08 # Arti e strummolo
func danno()->float: return (1+S.lv.f*.11)*per("danno")*Robe.tempra(S)*(1.25 if P.pepe>now else 1.0)*(1.2 if ha("anello") and P.hp<vita()*.25 else 1.0)*(1.2 if P.unto>now else 1.0)
func recupero()->float: return .38+S.lv.t*.05
func finestra()->float: return (.2+minf(.06,S.lv.t*.01)+(.02 if ha("rosone") else 0.0))*per("parata")
func livelli()->int: return S.lv.v+S.lv.r+S.lv.f+S.lv.t+S.lv.i
static func costo(n:int)->int: return roundi(70+14*n+1.3*n*n)
# ---- la pelle del montone: un sogno dentro il sogno ----
var vi:Visione=null; var so:Sogno
func sogna(id:String):
	for v in Visione.tutte(): if v.id==id: dissolvi(_sogna.bind(v))
func _sogna(v:Dictionary):
	_chiudi_visione(); vi=Visione.new(); add_child(vi); vi.crea(self,v); _luce_visione(); popola(); metti(v.da[0],v.da[1],v.da[2]); P.riempi(); torna(); P.set_st("move"); hud.banner(v.n,3.4); sfx("bell",.62,-4); poi(2.2,msg.bind(v.detto,7.0))
func _luce_visione():
	aria.applica(zona,Z,Visione.luce(vi.q) if vi else {}); base_l=_base() if vi else Z.get_meta("base"); luce_giorno(giorno); var n=Z.get_node_or_null("Nebbie")
	if n: n.visible=vi==null
func _chiudi_visione():
	if vi==null: return
	vi.queue_free(); vi=null; mira=null; P.an.fermo=&"Sword_Idle"; _luce_visione()
func desta(): # ci si risveglia alla focara dove ci si era addormentati
	var f:bool=vi.vinta; if f: poi(3.0,_premio_visione.bind(vi.q))
	dissolvi(func(): _rinasci(); torna(); sfx("bell",1,-6); msg(Lingua.t("Ti svegli accanto al fuoco. La pelle è ancora calda.") if f else Lingua.t("Ti sei svegliato prima della fine. La pelle ti aspetta."),5); salva())
func _premio_visione(v:Dictionary): S.npc["v_"+v.id]=1; C.ricevi(v.mini.d if v.has("mini") else v.premio)
func su_schermo(p:Vector3)->Vector2: var o:=cam.unproject_position(p); return Vector2(get_viewport().get_visible_rect().size.x-o.x,o.y) if vi else o
# ---- partita ----
func titolo(): _chiudi_visione(); modo="titolo"; S=null; giornoT=0; giorno=0; luce_giorno(0); entra("terra"); svuota(); C.prepara(); metti(-3.6,131,.15); P.vis.visible=true; nero=1; neroT=0; aggiorna_fuochi(); M.apri("titolo"); topo(false); brano=""
func comincia(w:String): Salva.metti_da_parte(); S=Salva.nuova(); S.w=w; Salva.seconda(S); tipI=0; morti={}; attese=[]; M.scena(Terreno.gioco().intro,func(): _rinasci(); torna(); salva(); hud.banner(F(4).n))
func continua(s:Dictionary):
	S=s; morti={}; attese=[]; tipI=0 if S.fire==4 else 9; giorno=0; giornoT=0
	if S.npc.get("finale",0)>0: dissolvi(func(): _rinasci(); fine())
	elif S.boss.get("scazzamurill",false): so.scelta()
	else:
		dissolvi(func(): _rinasci(); torna(); hud.banner(F(S.fire).n))
		if S.boss.get("pizzomunno",false): quando_libero(1.5,dopo_pizzomunno)
		if S.boss.get("gargano",false): quando_libero(1.5,dopo_gargano)
		if S.boss.get("diomede",false): quando_libero(1.5,dopo_diomede)
		if S.boss.get("tauro",false): quando_libero(1.5,dopo_tauro)
		if S.boss.get("leucasia",false): quando_libero(1.5,dopo_leucasia)
func dopo_pizzomunno():
	if not S.scene.has("pizzomunno"): scena("pizzomunno",func(): C.prepara(); hud.banner(Lingua.t("Aspetterà ancora"),4); msg(Lingua.t("Col remo si può andare per mare: sulla spiaggia c'è una barca, e porta alle Tremiti. Oltre l'arco la strada entra nella Foresta Umbra, e poi sale al monte."),9))
func dopo_gargano():
	if not S.scene.has("gargano"): scena("gargano",func(): hud.banner(Lingua.t("La freccia è tornata"),4); msg(Lingua.t("La spada dell'Arcangelo è ai piedi dell'altare. A destra di chi entra, le cripte portano agli ulivi."),8))
func dopo_diomede():
	if not S.scene.has("diomede"): scena("diomede",func(): C.prepara(); hud.banner(Lingua.t("Troia è finita"),4); msg(Lingua.t("Le berte sono scese attorno alla tomba. Accanto al cancello c'è una focara, e di fianco la scesa che riporta alle barche."),7))
func dopo_tauro():
	if not S.scene.has("tauro"): scena("tauro",func(): C.prepara(); hud.banner(Lingua.t("Le acque si sono fermate"),4); msg(Lingua.t("Dietro il trono c'è il capo del filo. A riavvolgerlo si torna da Nunzia, sulla riva."),8))
func dopo_leucasia(): # la campana suona, e non si sveglia nessuno
	if not S.scene.has("campana"): scena("campana",func(): C.prepara(); hud.banner(Lingua.t("Le due, e nessuno si sveglia"),4); msg(Lingua.t("Quella risata la conosci. A Peschici, in Largo Chiesa Madre, c'è una sedia rimasta a terra: quella di Mena."),9); salva())
func piu_dura(): var o:Dictionary=S; S=Salva.nuova(); S.merge({w=o.w,lv=o.lv,oil=maxi(3,o.oil-1),ng=o.ng+1,tears=o.tears,letti=o.letti,rel=o.rel.filter(func(r): return r!="recinto"),bag=o.bag,w2=o.w2,tip=o.tip,lame=o.lame,robe=o.robe,eq=o.eq,asp=o.asp,temp=o.temp,bagni=o.bagni,ferro=o.ferro,best=o.best},true); tipI=9; morti={}; attese=[]; giornoT=0; giorno=0; dissolvi(func(): _rinasci(); torna(); salva(); hud.banner(F(4).n))
func torna(): modo="gioco"; M.chiudi(); topo(true); vuota(); P.vis.visible=true
func salva(): if S: Salva.scrivi("partita.json",S)
func vuota(): I.guard=false; I.heavy=false; I.lancio=false; I.run=false; I.buf=""; spT=-1
func rinasci(): dissolvi(_rinasci)
func _rinasci():
	_chiudi_visione(); var f:=F(S.fire); morti={}; P.pepe=0; P.sale=0; P.unto=0; entra(Terreno.zona_di(f.z)); var c:=Vector2(f.x,f.z-1.8)
	for q in [[0,-1.8],[1.4,-1.2],[-1.4,-1.2],[1.8,0],[-1.8,0],[1.3,1.3],[-1.3,1.3],[0,1.8]]:
		if T.dist(f.x+q[0],f.z+q[1])>.3: c=Vector2(f.x+q[0],f.z+q[1]); break
	popola(); metti(c.x,c.y,f.yaw); P.riempi(); P.vis.visible=true; P.set_st("move")
func passa(x:float,z:float,y:float,n:String): dissolvi(func(): entra(Terreno.zona_di(z)); popola(); metti(x,z,y); hud.banner(n); sfx("bell"); salva())
func _segna(dt:float,m:=0): # diario della partita, per l'equilibrio: quanto si sta e quante volte si muore in ogni luogo e con ogni boss, e a che livello. Resta nel salvataggio
	var k:String=boss.tipo if boss else zona; var q:Array=S.diario.get_or_add(k,[0.0,0,0]); q[0]+=dt; q[1]+=m; q[2]=livelli()+1
func morte():
	sfx("bell"); brano="-"
	if vi or zona=="sogno": hud.banner(Lingua.t("Ti svegli di colpo"),2.6); return # in sogno non si muore
	hud.banner(Lingua.t("La controra ti ha preso"),3.2); brano="-"; S.deaths+=1; _segna(0,1); var tieni:int=S.tears/2 if ha("tessera") else 0; var persi:int=S.tears-tieni; if S.lost and ha("gomitolo"): persi+=int(S.lost.n)
	S.lost={x=P.position.x,z=P.position.z,n=persi} if persi else null; S.tears=tieni; C.aggiorna(); salva()
func riposa(i:int):
	if morti.size()>0: S.npc.riposi=S.npc.get("riposi",0)+1 # contano solo i riposi dopo aver combattuto
	S.seen[i]=true; S.fire=i; P.set_st("rest"); P.an.azione([[0.0,&"Fixing_Kneeling",0.0],[1.0,&"Fixing_Kneeling",.7],[90.0,&"Fixing_Kneeling",.75]],.3); mira=null; sfx("heal"); modo="fuoco"; aggiorna_fuochi()
	dissolvi(func(): morti={}; P.riempi(); popola(); salva(); topo(false); M.apri("fuoco"))
func alzati():
	if S.npc.get("peso",0)==1: S.npc.peso=0; msg(Lingua.t("Il peso sul petto se n'è andato dormendo."),4)
	if Peso.viene(self): M.chiudi(); dissolvi(func(): torna(); C.sveglia_peso())
	else: torna(); P.libero(.5); Peso.regalo(self)
func viaggia_focara(i:int): S.fire=i; dissolvi(func(): _rinasci(); torna(); hud.banner(F(i).n); sfx("bell"); salva())
func scena(id:String,f:Callable):
	if S.scene.has(id): f.call(); return
	S.scene.append(id); var z:=P.position; var y:=P.yaw; mira=null; hud.mT=0; M.scena(Terreno.gioco().scene[id],func(): entra(Terreno.zona_di(z.z)); popola(); metti(z.x,z.z,y); torna(); f.call())
func fine(): modo="fine"; entra("salento"); popola(); P.vis.visible=false; metti(0,1204,0); cam.position=Vector3(0,17,1190); giornoT=1 if S.npc.get("finale",1)==1 else 0; topo(false); M.apri("fine"); salva()
# ---- effetti di scena ----
# dove: il punto da cui arriva; senza, e' del brigante o dell'interfaccia e suona al centro
func sfx(n:String,p:=1.0,v:=0.0,dove=null):
	var a
	if dove==null: a=voci[iv]; iv=(iv+1)%voci.size()
	else: a=voci3[iv3]; iv3=(iv3+1)%voci3.size(); a.position=dove
	a.stream=suoni[n]; a.pitch_scale=p*randf_range(.96,1.04); a.volume_db=v; a.play()
func rintocco(): campana.play() # la campana vera, sempre la stessa nota
func msg(t:String,d:=3.5): hud.messaggio(t,d)
func lingua(l:String): # anche a partita aperta: chi e' gia' in scena ha una copia del nome
	Salva.O.lingua=l; Salva.tieni_opzioni(); Lingua.scegli(l); hud.nome_boss=Lingua.rifai(hud.nome_boss)
	for e in E: e.d.n=Lingua.rifai(e.d.n)
func consiglio(k:String,t:String):
	if S and not S.tip.has(k): S.tip[k]=1; msg(t,5.5)
func fermo(t:float): stop=maxf(stop,t)
func scuoti(v:float): scossa=maxf(scossa,v)
func vibra(t:float,v:float):
	if pad and Salva.O.vib:
		for j in Input.get_connected_joypads(): Input.start_joy_vibration(j,v*.6,v,t)
func terra_col()->Color: return Color(.4,.37,.36) if zona=="segrete" else Color(.42,.3,.18) if zona=="umbra" else Color(.62,.47,.3) if zona=="vieste" else Color(.52,.36,.25)
func polvere(p:Vector3,n:int,s:=1.0): schegge.getta(suolo(p)+Vector3.UP*.06,n,terra_col(),2.4*s,.7,5,.05*s,.6,.35*s)
func orma(a:Attore):
	var c:=(a.position-P.position).length()
	if a==P: sfx("step",1,-6)
	elif a.scala>1.35: sfx("step",.55,2,a.position); scuoti(.05)
	elif c<16: sfx("step",.85,-10,a.position)
	if c<20: schegge.getta(a.position+Vector3.UP*.04,4 if a==P else 5,terra_col(),1.3 if a.sp<5 else 2.2,.5,5,.03*a.scala,.6,.12)
func lampo_luce(p:Vector3): luceP.position=p; luceP.light_energy=6
func vicino(r:float,f=null):
	var b=null; var bd:=r
	for e in E:
		if e.st=="dead" or e.sotto: continue
		var d:float=P.dist(e)-e.scala*.3
		if d<bd and (f==null or f.call(e,d)): b=e; bd=d
	return b
func in_pace()->bool: return boss==null and not E.any(func(e): return e.ai=="chase" and e.st!="dead" and P.dist(e)<16)
# ---- boss ----
func fase2(e):
	if e.tipo=="scazzamurill": X.onda(e.position,7,Tiri.tinta(e)[1]); sfx("bell"); so.fase2(e); return
	var c:Color=Tiri.tinta(e)[1] if e.tipo!="pizzomunno" else Color(.3,1.2,1.6); e.mat.set_shader_parameter("crepe",1.0); X.onda(e.position,6,c); e.bagliore(c,1.5); sfx("bell")
	msg({pizzomunno=Lingua.t("Le catene tornano a tendersi: qualcuno, dal fondo, tira."),leucasia=Lingua.t("Leucasia canta, e il mare sale sul promontorio."),dama=Lingua.t("Dalle segrete sale un galoppo."),cavaliere=Lingua.t("La pietra si crepa, e dentro brucia."),gargano=Lingua.t("Il toro si è alzato. Non è venuto per aiutarlo."),diomede=Lingua.t("«Acmone! Lico! A me!» Dalla falesia rispondono le berte."),tauro=Lingua.t("Il re muggisce, e il lago intero si ricorda di cadere.")}[e.tipo],4.5)
	if e.tipo=="diomede": poi(.9,compagni.bind(e))
func compagni(b): # due dei suoi scendono ad aiutarlo
	if b.st=="dead" or boss!=b: return
	for s in [-1,1]:
		var x:float=b.position.x+s*4.5; var z:float=b.position.z+1.5; if not T.dentro(x,z): x=s*4.0; z=3349
		var e:=Nemico.new(); add_child(e); e.nasci(self,"berta",Vector3(x,0,z),PI,false,-2); e.mx*=.6; e.hp=e.mx; E.append(e); e.sveglia(); lampi.getta(e.mid(),24,Color(2.4,2.4,2.2),4,.7,2,.04)
func sciame(b): # la madre delle cavallette chiama due figlie
	if b.st=="dead" or not is_instance_valid(b): return
	for s in [-1,1]:
		var x:float=b.position.x+s*5; var z:float=b.position.z+1; if not T.dentro(x,z): x=b.position.x+s*3
		if not T.dentro(x,z): continue
		var e:=Nemico.new(); add_child(e); e.nasci(self,"cavalletta",Vector3(x,0,z),b.yaw,false,-2); e.mx*=.6; e.hp=e.mx; E.append(e); e.sveglia(); lampi.getta(e.mid(),24,Color(1.2,2.2,.5),4,.7,2,.04)
func fase3(e):
	if e.tipo=="scazzamurill": X.onda(e.position,9,Color(1.5,.9,1.9)); sfx("bell",.8); so.fase3(e); so.aiuto(); return
	X.onda(e.position,8,Color(1.6,1.4,.7)); e.bagliore(Color(1,.8,.4),1.5); sfx("bell"); poi(1.6,func(): sfx("bell")); msg(Lingua.t("«Non farlo ripartire.» Il batacchio batte da solo."),4.5)
func tarantata2(e): festa(true); brano="tarantata2"; hud.nome_boss=Lingua.t("La Tarantata, madre dei ragni"); X.onda(e.position,7,Color(1.7,.24,.12)); e.bagliore(Color(1,.2,.1),1.5)
func caduto(e):
	aria.taglia(e)
	if e.tipo!="scazzamurill": consiglio("sogno",Lingua.t("Non è morto: qualcuno, dietro un'imposta, ha smesso di sognarlo."))
	if e.tipo=="paladino": C.pupo(e.id)
	conosci(e); if vi: vi.caduto(e)
	morti[e.id]=1; S.tears+=roundi(e.d.tears*e.tk*(1+S.ng*.8)*(1.1 if ha("vitello") else 1.0)*per("lacrime")); P.hp=minf(vita(),P.hp+Robe.eff(S,"sangue")) if P.hp>0 else P.hp
	if mira==e: mira=vicino(12,func(x,_d): return x.ai!="idle")
	if e.mini:
		S.mini.append(e.tipo); salva(); if e.tipo=="pescecane" and C.fio: C.fio.liberati()
		lento=.8; scuoti(.5); if mini==e: mini=null
		poi(1.2,func(): hud.banner(Lingua.t("Qualcuno ha smesso di sognarlo"),3.2); sfx("bell",1,-4)); poi(5.2,C.apri_mini.bind(e.tipo)); if vi==null: poi(3.4,C.ricevi.bind(e.mini.d))
	if e.capo and e.tipo=="galeotto": C.prendi_lama("ceppo")
	if not e.boss: return
	# il premio e' suo da subito: si salva adesso, si mostra piu' tardi
	var pr:String=REL_BOSS.get(e.tipo,""); var nuovo:=pr!="" and not ha(pr)
	if nuovo: S.rel.append(pr)
	var falce:bool=e.tipo=="tarantata" and not S.lame.has("falce")
	if falce: S.lame.append("falce"); poi(12.5,C.mostra_lama.bind("falce"))
	var lancia:bool=e.tipo=="diomede" and not S.lame.has("lancia")
	if lancia: S.lame.append("lancia"); S.ferro+=3; poi(12.5,C.mostra_lama.bind("lancia")); poi(19,msg.bind(Lingua.t("Nella tomba c'erano anche tre ferri per la tempra."),5))
	S.boss[e.tipo]=true; boss=null; lento=1.4; brano=""; nebbia(e.tipo,false); scuoti(.8); salva(); if e.zampe: e.zampe.queue_free(); e.zampe=null
	match e.tipo:
		"cavaliere": T.cancello(2,false); poi(1.6,func(): hud.banner(Lingua.t("Statua infranta"),4); sfx("bell"); C.apri_boss("cavaliere"); sfx("grind",.6,-2); msg(Lingua.t("I cancelli ai lati della scalinata si aprono."),6))
		"dama": poi(1.6,func(): hud.banner(Lingua.t("La prediletta riposa"),4); sfx("bell"); msg(Lingua.t("Nel cortile si è aperta la discesa alle segrete, e al cunicolo di Calena."),6))
		"tarantata": poi(20,C.veste.bind("taranta")); festa(false); poi(1.6,func(): hud.banner(Lingua.t("Il ballo è finito"),4); sfx("bell"); msg(Lingua.t("Oltre l'arco in fondo comincia la strada per il Salento."),7))
		"pizzomunno": quando_libero(5.6,dopo_pizzomunno)
		"gargano": quando_libero(5.6,dopo_gargano)
		"diomede":
			quando_libero(5.6,dopo_diomede)
			for q in E: if q.tipo=="berta" and q.st!="dead": poi(.4,q.muori)
		"tauro": S.ferro+=3; quando_libero(5.6,dopo_tauro)
		"leucasia": quando_libero(5.2,dopo_leucasia)
		"scazzamurill": P.inv=99; poi(.9,func(): hud.banner(Lingua.t("Si è stancato"),3)); quando_libero(2.6,so.scelta)
	if nuovo: poi(.8 if e.tipo=="leucasia" else 3.2,C.mostra.bind(pr))
# il bestiario: visto, battuto, studiato, conosciuto
const STUDIO=5; const NOTO=12
func grado_di(t:String)->int: # 0 mai visto, 1 visto, 2 battuto, 3 studiato, 4 conosciuto
	if not S.best.has(t): return 0
	var n:int=S.best[t]; var raro:bool=Terreno.gioco().et[t].has("boss") or Terreno.gioco().et[t].has("raro")
	return 1 if n<1 else 4 if n>=NOTO or raro else 3 if n>=STUDIO else 2
func conosci(e):
	var a:=grado_di(e.tipo); S.best[e.tipo]=int(S.best.get(e.tipo,0))+1; var b:=grado_di(e.tipo)
	if b>a and b>1 and not e.boss: hud.pagina((Lingua.t("%s: ora sai come si batte") if b==3 else Lingua.t("%s: lo conosci, gli fai più male") if b==4 else Lingua.t("Nuova creatura: %s"))%Terreno.gioco().et[e.tipo].n); M.pagU="best "+e.tipo
func inizia_boss(t:String):
	for e in E: if e.tipo==t and e.st!="dead": boss=e
	if boss==null: return
	hud.nome_boss=boss.d.n; boss.sveglia(); boss.cd=1.3; mira=boss; nebbia(t,true); brano=t; forza=0; sfx("bell"); hud.banner(boss.d.n,2.6); hud.mT=0
	if t in ["dama","pizzomunno","leucasia","gargano","diomede","scazzamurill","tauro"]: msg({tauro=Lingua.t("«Chi suona le mie campane? Le avevo fatte tacere io.»"),diomede=Lingua.t("«Un altro troiano. Quante volte devo finirla, questa guerra?»"),scazzamurill=Lingua.t("«Uno, due, tre... Chi si stanca, perde!»"),gargano=Lingua.t("«È mio. Il toro, la grotta, il monte. Porta il mio nome.»"),dama=Lingua.t("«Padre, si vede la tua vela?»"),pizzomunno=Lingua.t("«Cristalda? No. Sono passi, e il mare non cammina.»"),leucasia=Lingua.t("«Resta ad ascoltare. Il sole è rimasto.»")}[t],5)
func mondo():
	azione_ora=null
	if P.st in ["dead","rest"] or passo_f!=null: return
	azione_ora=C.azione(); var x:=P.position.x; var z:=P.position.z
	if zona=="peschici" and tipI<4 and z>[-662,-647,-622,-604][tipI]: msg(consiglio_i(tipI),5.5); tipI+=1
	mini=null
	for e in E: if e.mini and e.st!="dead" and e.ai=="chase":
		mini=e
		if not visti_m.has(e.tipo): visti_m[e.tipo]=1; sfx("bell",.9,-3); hud.banner(e.d.n,2.4); if mira==null: mira=e
	if boss!=null or vi: return
	if zona=="terra":
		if not S.boss.get("cavaliere") and z>127.4 and z<160 and absf(x)<19.0: inizia_boss("cavaliere")
		elif not S.boss.get("tarantata") and z>235.6: inizia_boss("tarantata")
	elif zona=="vieste" and not S.boss.get("pizzomunno") and Vector2(x,z-2236).length()<13.2: inizia_boss("pizzomunno")
	elif zona=="monte" and not S.boss.get("gargano") and Vector2(x-6,z-2784).length()<12.2: inizia_boss("gargano")
	elif zona=="tremiti" and not S.boss.get("diomede") and Vector2(x,z-3349).length()<13.2: inizia_boss("diomede")
	elif zona=="uria" and not S.boss.get("tauro") and Vector2(x,z-5564).length()<12.6: inizia_boss("tauro")
	elif zona=="salento" and not S.boss.get("leucasia") and Vector2(x,z-1213).length()<13: inizia_boss("leucasia")
	elif zona=="sogno" and not S.boss.get("scazzamurill") and Vector2(x,z).distance_to(Sogno.C0)<11.5: so.incontro()
	elif zona=="peschici" and not S.boss.get("dama") and Vector2(x,z+402).length()<12.6: inizia_boss("dama")
func consiglio_i(i:int)->String:
	if Tocco.vivo and not pad: return [Lingua.t("Il dito a sinistra cammina, a destra gira lo sguardo. Tieni Forte per caricarlo, tieni Schiva per correre."),Lingua.t("Premi Guardia un attimo prima del colpo nemico: è la parata perfetta."),Lingua.t("Mira blocca lo sguardo sul nemico; una strisciata a destra passa a un altro."),Lingua.t("Pepe, Sale, Pietra e Lama si usano toccandoli sulla croce.")][i]
	return [Lingua.t("%s: Colpo. %s: Forte, tieni premuto per caricarlo. %s: Schiva, tieni premuto per correre. Colpo di corsa è un attacco a parte.")%[lab("light"),lab("heavy"),lab("dodge")],Lingua.t("Premi %s un attimo prima del colpo nemico: è la parata perfetta.")%lab("guard"),Lingua.t("Se pari in ritardo perdi vita chiara: colpisci subito per riprenderla."),Lingua.t("%s blocca lo sguardo sul nemico, %s passa a un altro. Da dietro, Colpo è fatale su chi non ti ha visto.")%[lab("lock"),Lingua.t("la levetta destra") if pad else Lingua.t("la rotella")]][i]
# ---- comandi ----
func lab(a:String)->String: return Tocco.nome(a) if Tocco.vivo and not pad else Salva.nome(Salva.tasti("pad" if pad else "kb")[a])
func lab_menu(v:int)->String: return Salva.nome("B9" if v<0 else "B10") if pad else "Q" if v<0 else "E"
func premi(b:String):
	match b:
		"guard": if not I.guard: I.gT=now; I.guard=true
		"lancio":
			if not ha("strummolo"): return
			if not ST.pronto(): ST.strappa()
			else: I.lancio=true; I.buf=b; I.bt=now
		"heavy": I.heavy=true; I.buf=b; I.bt=now
		"lock": aggancia()
		"cambia": cambia(0)
		"act":
			if azione_ora and P.st in ["move","guard"]: var f:Callable=azione_ora[1]; azione_ora=null; f.call()
		"diario": pausa("taccuino")
		_: I.buf=b; I.bt=now
func lascia(b:String):
	if b=="guard": I.guard=false; I.lastG=now
	if b=="heavy": I.heavy=false
	if b=="lancio": I.lancio=false
func aggancia():
	if mira: mira=null; return
	mira=vicino(17,func(e,_d): return absf(Attore.ang(cy,P.verso(e)))<1.3)
	if mira==null: mira=vicino(9)
func cambia(s:int):
	if mira==null: aggancia(); return
	var t:=Time.get_ticks_msec()/1000.0
	if t-cambT<.16: return
	var a0:=P.verso(mira); var b=null; var bk:=99.0; if vi: s=-s # allo specchio
	for e in E:
		if e==mira or e.st=="dead" or P.dist(e)>18: continue
		var r:=Attore.ang(a0,P.verso(e)); if s and r*s>0: continue
		var k:=absf(r) if s else (-r if r<=0 else TAU-r)
		if k<bk: bk=k; b=e
	if b: mira=b; cambT=t; sfx("step")
# Steam e simili possono mandare lo stesso tasto del controller anche come tastiera o mouse: il gemello si scarta.
# Se arriva prima del controller aspetta 60 ms, poi passa solo se era davvero la tastiera (torna con rip acceso)
var to:Tocco; var coda:=[]; var kbOk:=false; var rip:=false
func doppio(e,T0:float)->bool:
	if e is InputEventJoypadButton or e is InputEventJoypadMotion and absf(e.axis_value)>.35:
		pad=true; padT=T0; return false
	if e is InputEventAction or e is InputEventJoypadMotion or e is InputEventScreenTouch or e is InputEventScreenDrag or rip: return false
	var fr:=T0-padT<.35
	if e is InputEventMouseMotion:
		if not fr and pad and T0-padT>1 and e.relative.length()>2: pad=false
		return fr
	if not e.is_pressed(): return false
	if Input.get_connected_joypads().is_empty(): pad=false; kbOk=true; return false
	if fr: return true
	if not pad and kbOk and T0-padT>10: return false
	coda.append([T0+.06,e]); return true
func svuota_coda():
	var T0:=Time.get_ticks_msec()/1000.0
	while coda and coda[0][0]<=T0:
		var e=coda.pop_front()[1]
		if T0-padT<.35: continue
		pad=false; kbOk=true; rip=true; Input.parse_input_event(e); Input.flush_buffered_events(); rip=false
func _input(e):
	var T0:=Time.get_ticks_msec()/1000.0
	if doppio(e,T0): get_viewport().set_input_as_handled(); return
	if M.cattura(e): get_viewport().set_input_as_handled(); return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_F11: Salva.O.pieno=not Salva.O.pieno; schermo_pieno(Salva.O.pieno); Salva.tieni_opzioni(); return
	if modo!="gioco": M.comando(e); return
	if e.is_echo(): return
	if e.is_action_pressed("pausa"): pausa("pausa"); get_viewport().set_input_as_handled(); return
	if e is InputEventMouseMotion and not pad and (Input.mouse_mode==Input.MOUSE_MODE_CAPTURED): guarda(e.relative.x*.0026,e.relative.y*.002)
	if e is InputEventMouseButton and e.pressed and mira and e.button_index in [4,5]: cambia(1 if e.button_index==5 else -1)
	for k in ["light","heavy","guard","lancio","art","heal","lock","cambia","act","diario","cambio","pepe","sale","pietra"]:
		if e.is_action_pressed(k): premi(k)
		elif e.is_action_released(k): lascia(k)
	if modo!="gioco": get_viewport().set_input_as_handled(); return
	if e.is_action_pressed("dodge"): premi("dodge"); spT=T0
	if e.is_action_released("dodge"): spT=-1; I.run=false
func guarda(dx:float,dy:float): cy-=dx*Salva.O.sens*(-1 if vi else 1); if mira==null: cp=clampf(cp+dy*Salva.O.sens*(-1 if Salva.O.invY else 1),-.45,1.15)
func pausa(s:String):
	if modo!="gioco" or passo_f!=null or P.st=="dead": return
	modo="pausa"; vuota(); topo(false); salva(); M.apri(s)
func _notification(w):
	if w==NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree() and M and not prova(): pausa("pausa")
	if w==NOTIFICATION_WM_GO_BACK_REQUEST and M: # il tasto indietro dei telefoni
		if modo=="gioco": pausa("pausa")
		else: M.indietro()
	if w==NOTIFICATION_WM_CLOSE_REQUEST:
		if S and modo!="fine": salva()
		esci()
	if w==NOTIFICATION_PREDELETE: # le zone gia' viste stanno fuori dalla scena: alla chiusura nessun altro le libera
		for n in cache:
			if is_instance_valid(cache[n]) and not cache[n].is_inside_tree() and cache[n]!=Z: cache[n].free()
func esci(): # i suoni si fermano un attimo prima, altrimenti restano appesi alla chiusura
	set_process(false); set_physics_process(false)
	for v in find_children("*","AudioStreamPlayer",true,false)+find_children("*","AudioStreamPlayer3D",true,false): v.stop()
	await get_tree().create_timer(.12,true,false,true).timeout
	while legge(): await get_tree().process_frame # chiudere mentre si legge una zona in sottofondo a volte blocca il programma
	get_tree().quit()
func legge()->bool: return chieste.keys().any(func(n): return ResourceLoader.load_threaded_get_status("res://scene/zone/%s.tscn"%n)==ResourceLoader.THREAD_LOAD_IN_PROGRESS)
func leggi(dt:float):
	if prova(): return
	var v:=Vector2(Input.get_axis("sx","dx"),Input.get_axis("giu","su")); var j:=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),-Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
	if to.leva!=Vector2.ZERO: j=to.leva
	if j.length()>.16: v=j.normalized()*minf(1,(j.length()-.16)/.8)
	I.x=-v.x if vi else v.x; I.y=v.y; I.run=spT>0 and Time.get_ticks_msec()/1000.0-spT>.22
	var r:=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y)); if absf(r.x)<.16: r.x=0
	if absf(r.y)<.16: r.y=0
	if mira:
		if absf(r.x)<.35: ld=0
		elif ld==0 and absf(r.x)>.7: ld=1; cambia(int(signf(r.x)))
	else: ld=1; guarda(r.x*pow(absf(r.x),.4)*2.9*dt,r.y*pow(absf(r.y),.4)*1.9*dt)
# ---- cicli ----
func _physics_process(dt:float):
	if modo!="gioco": return
	var k:=dt; S.time+=dt; _segna(dt)
	if lento>0: lento-=dt; k*=.28
	if stop>0: stop-=dt; k*=.04
	if passo_f!=null: P.inv=maxf(P.inv,.2)
	now+=k; ddt+=k; P.regole(k)
	for e in E: e.regole(k)
	X.passo(k); ST.passo(k); C.regole(k); mondo()
	if vi: vi.regole(k)
	var pr:=[]; var re:=[]
	for q in attese: q[0]-=dt; (pr if q[0]<=0 else re).append(q)
	attese=re
	for q in pr: q[1].call()
func _process(dt:float):
	dt=minf(dt,.05); nero=move_toward(nero,neroT,dt*2.4)
	if passo_f!=null and nero>=1 and not pronte and buio<4: buio+=dt
	elif passo_f!=null and nero>=1: var f0:Callable=passo_f; passo_f=null; neroT=0; f0.call()
	svuota_coda(); _anticipa(); hud.queue_redraw(); musica(dt)
	if modo=="pausa": return
	var gi:=modo=="gioco"; if gi: leggi(dt)
	var f:=Engine.get_physics_interpolation_fraction() if gi else 1.0; var gd:=ddt if gi else dt; ddt=0
	if not gi:
		now+=dt; P.p0=P.position; P.sp=0
		for e in E:
			e.p0=e.position; e.sp=0
			if e.st=="dead": e.t+=dt
	P.disegna(dt,gd,f); P.mantello.passo(gd,Vector3(-1.6,.4,-2.2)*(1+.5*sin(now*.7))*(.15 if zona=="segrete" else 1.0))
	for e in E: e.disegna(dt,gd,f)
	ST.disegna(f)
	if vi: vi.disegna(dt)
	C.disegna(dt); so.disegna(dt); schegge.passo(gd); lampi.passo(gd); luceP.light_energy*=exp(-dt*14)
	for q in fuochi:
		if q[0].get_node("Fiamma").visible:
			q[0].get_node("Luce").light_energy=2.6+sin(now*11+q[1])*.25+sin(now*17.3)*.25; var pf:Vector3=q[0].global_position
			if randf()<dt*7 and pf.distance_squared_to(cam.global_position)<1600: lampi.getta(pf+Vector3(randf_range(-.3,.3),1.1,randf_range(-.3,.3)),1,Color(3,1.1,.25),.6,1.8,-1.6,.016,1.0)
		else: q[0].get_node("Braci").modulate.a=.65+.3*sin(now*2.2+q[1])
	scossa=maxf(0,scossa-dt*1.6); rosso=maxf(.35 if S and P.hp<vita()*.25 and P.st!="dead" else 0.0,rosso-dt*2)
	var bui:=zona=="segrete" or sotto() or in_chiesa() or zona=="calena" and P.position.z<3633.0 and absf(P.position.x)<5.6 or zona=="terra" and (P.position.y<-3.5 or P.position.y<2.2 and P.position.z>183.0 and P.position.z<193.0 and absf(P.position.x)<9) or zona=="salento" and P.position.z>991 and P.position.z<1036 and absf(P.position.x)<9; lume.light_energy=move_toward(lume.light_energy,(1.5 if zona=="segrete" else 1.1 if zona=="monte" else .8) if bui and gi else 0.0,dt*2); lume.position=P.vis.global_position+Vector3(sin(cy)*.9,2.3,cos(cy)*.9)
	if zona=="monte": amb.ambient_light_energy=move_toward(amb.ambient_light_energy,.42 if sotto() else base_l.a,dt*.9); amb.fog_density=move_toward(amb.fog_density,.004 if sotto() else base_l.n,dt*.012)
	if giorno!=giornoT: giorno=move_toward(giorno,giornoT,dt*.45); luce_giorno(giorno)
	aria.disegna(dt); soleN.light_energy=aria.sole(lerpf(base_l.s,1.75,giorno)); telecamera(dt)
func musica(dt:float):
	var q:=""
	if modo=="titolo": q="titolo"
	elif modo=="fine": q="finale"
	elif modo=="scena": q=tema # i quadri cambiano luogo, la musica no
	elif brano=="-" or P.st=="dead": q=""
	elif brano!="": q=brano
	elif vi: q=vi.q.mus
	else: q="grotta" if sotto() else zona
	var pa:=modo=="pausa"; var lotta:=false # con chi ti insegue entra il tamburo, coi boss quando si accendono
	for e in E:
		if e.st!="dead" and (e.lit if e.boss else e.ai not in ["idle","home"] and e.position.distance_squared_to(P.position)<400): lotta=true
	forza=move_toward(forza,1.0 if lotta and q!="" else 0.0,dt*(.9 if lotta else .16))
	for n in mus:
		var v:AudioStreamPlayer=mus[n]; if v.stream==null: continue
		if n==q: v.pitch_scale=.8 if vi else 1.0 # in sogno la stessa melodia, piu' lenta e piu' bassa
		if n==q and not v.playing: v.play(); v.volume_db=-40.0 if brano=="" else -17.0
		if v.playing and v.stream is AudioStreamSynchronized: v.stream.set_sync_stream_volume(1,linear_to_db(maxf(.001,forza)))
		v.volume_db=move_toward(v.volume_db,((-23.0 if pa else -12.0) if brano!="" or modo in ["titolo","fine","scena"] else -26.0 if pa else -15.5) if n==q else -60.0,dt*(40 if n==q else 24))
		if v.volume_db<=-59 and v.playing and n!=q: v.stop()
	if cicale.stream:
		if not cicale.playing: cicale.play()
		cicale.volume_db=move_toward(cicale.volume_db,-60.0 if (zona in ["segrete","sogno","uria"] or sotto()) and modo!="titolo" else -44.0 if brano!="" else -28.0 if modo=="fine" else -34.0,dt*20)
	# mare e vento: quanto si sentono dipende da dove si e'
	var y:=P.position.y; var z:=P.position.z; var m:=-60.0; var w:=-60.0
	match zona:
		"peschici": m=lerpf(-20,-36,clampf(y/26,0,1)); w=lerpf(-34,-24,clampf(y/26,0,1))
		"vieste": m=-21.0; w=-31.0
		"terra": m=lerpf(-60,-21,clampf((z-150)/60,0,1)) if modo!="titolo" else -60.0; w=-29.0
		"salento": var vm:=clampf((P.position.x-14)/16,0,1); m=lerpf(-42,-21,maxf(vm,clampf((z-1130)/20,0,1))); w=lerpf(-34,-23,maxf(vm,clampf((z-1130)/50,0,1)))
		"segrete": w=-33.0
		"calena": m=lerpf(-46,-34,clampf((z-3664)/40,0,1)); w=-31.0
		"umbra": w=-27.0
		"uria": m=-30.0 if y>-.5 else -41.0; w=-30.0 if y>-.5 else -35.0
		"sogno": w=-25.0
		"tremiti": m=-40.0 if in_chiesa() else lerpf(-19,-30,clampf(y/20,0,1)); w=-40.0 if in_chiesa() else lerpf(-32,-22,clampf(y/20,0,1))
		"monte": w=-38.0 if sotto() else lerpf(-30,-22,clampf(y/14,0,1))
	for am in [[mare,m],[vento,w]]:
		if am[0].stream==null: continue
		if not am[0].playing: am[0].play()
		am[0].volume_db=move_toward(am[0].volume_db,am[1]-(8.0 if pa else 0.0),dt*18)
	vento.pitch_scale=move_toward(vento.pitch_scale,.6 if zona=="segrete" else .42 if zona=="uria" and y<-.5 else 1.0,dt)
func luce_giorno(u:float):
	if zona=="segrete" or not Z: return
	var b:=base_l; amb.sky.sky_material.set_shader_parameter("giorno",u); var m:="res://materiali/mare_%s.tres"%zona; if ResourceLoader.exists(m): load(m).set_shader_parameter("giorno",u)
	amb.tonemap_exposure=lerpf(b.e,.72,u); soleN.light_color=(b.c as Color).lerp(Color(1,.95,.86),u); amb.fog_light_color=(b.f as Color).lerp(Color(.62,.74,.84),u); amb.volumetric_fog_albedo=(b.v as Color).lerp(Color(.8,.9,1),u)
func telecamera(dt:float):
	match modo:
		"titolo": var t:=now*.05; cam.position=Vector3(sin(t)*.8-1.5,1.1,126); cam.look_at(Vector3(-3,5.2,150)); cam.fov=60; return
		"fine": var t:=now*.06; cam.position=cam.position.lerp(Vector3(sin(t)*9,17,1190),1-exp(-dt)); cam.look_at(Vector3(0,16,1238)); return
		"scena":
			if inq: inqT+=dt; var c:Vector3=inq.c; var q:Vector3=inq.g; var u:=inqT*.012; cam.position=Vector3(lerpf(c.x,q.x,u)+sin(inqT*.12)*.5,c.y+inqT*.03,lerpf(c.z,q.z,u)); cam.look_at(q); cam.fov=60
			return
		"dialogo":
			if C.chi: var q=C.chi; var a:float=q.verso(P)+.62; var k:float=minf(1,q.scala+.1); cam.position=cam.position.lerp(q.position+Vector3(sin(a)*2.5,1.65,cos(a)*2.5)*k,1-exp(-dt*6)); cam.look_at(q.position+Vector3.UP*(1.2 if k==1 else .42)); return
	var p:=P.vis.global_position
	if mira and modo=="gioco":
		if mira.st=="dead" or P.dist(mira)>22: mira=null
		else: cy+=Attore.ang(cy,P.verso(mira)+.3)*(1-exp(-dt*7)); cp+=((.13 if mira.scala>1.3 else .27)-cp)*(1-exp(-dt*4))
	var gr:bool=mira!=null and mira.scala>1.3; cf=cf.lerp(p+Vector3.UP*(1.9 if gr else 1.5),1-exp(-dt*11)); var want:=4.7+(1.5 if gr else 0.0)
	if P.st=="exec": want*=.7
	if modo=="fuoco": want=3.8
	spalla=lerpf(spalla,.8 if mira and modo=="gioco" else 0.0,1-exp(-dt*5)) # col bersaglio agganciato il brigante sta a sinistra e non lo copre
	var d:=Vector3(-sin(cy)*cos(cp),sin(cp),-cos(cy)*cos(cp)); var lato:=Vector3(-cos(cy),0,sin(cy))*spalla; var q:=PhysicsShapeQueryParameters3D.new(); var sf:=SphereShape3D.new(); sf.radius=.22; q.shape=sf; q.collision_mask=1; q.transform.origin=cf; q.motion=d*want+lato
	var r:=get_world_3d().direct_space_state.cast_motion(q); var ok:float=maxf(.9,want*r[0]) if r else want; cd+=(ok-cd)*(1-exp(-dt*(20.0 if ok<cd else 5.0))); var s:float=scossa*.12*Salva.O.trem
	var ve:=lato*minf(1,cd/want); var c:=cf+ve+d*cd; if T.dentro(c.x,c.z): c.y=maxf(c.y,T.quota(c.x,c.z)+.25)
	cam.position=c+Vector3(randf_range(-s,s),randf_range(-s,s),0); cam.look_at(cf+ve+Vector3.UP*.1); cam.fov=lerpf(cam.fov,Salva.O.campo+(6.0 if P.sp>5.6 else 0.0),1-exp(-dt*4))
func qualita():
	var q:int=Salva.O.q; var v:=get_viewport(); v.msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X,Viewport.MSAA_4X][q]; v.screen_space_aa=1 if q==0 else 0; v.scaling_3d_scale=Salva.O.scala*(.8 if q==0 else 1.0)
	amb.volumetric_fog_enabled=q>1; amb.ssao_enabled=q>0; amb.ssil_enabled=q>2; amb.glow_enabled=true
	if cam.attributes==null: var ca:=CameraAttributesPractical.new(); ca.dof_blur_far_distance=46; ca.dof_blur_far_transition=60; ca.dof_blur_amount=.035; cam.attributes=ca; RenderingServer.camera_attributes_set_dof_blur_quality(RenderingServer.DOF_BLUR_QUALITY_MEDIUM,false)
	cam.attributes.dof_blur_far_enabled=q>1 # lo sfondo un poco sfocato: il mondo sembra piccolo, da teatrino
	RenderingServer.directional_shadow_atlas_set_size([1024,2048,4096,8192][q],true); RenderingServer.directional_soft_shadow_filter_set_quality([0,2,3,4][q]); soleN.directional_shadow_max_distance=[45,70,95,130][q]
	if Tocco.telefono: _telefono(v)
	for n in ["Erba","Papaveri","Foglie"]:
		var N=Z.get_node_or_null(n)
		if N:
			for m in N.get_children():
				if m is MultiMeshInstance3D: m.multimesh.visible_instance_count=int(m.multimesh.instance_count*[.25 if Tocco.telefono else .35,.7,1.0,1.0][q]) if n!="Foglie" else -1
func _telefono(v:Viewport): # misurato su un telefono di fascia media: pesano ombre, filtri a schermo intero e dettagli lontani
	v.screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED; if Salva.O.q>0: return
	v.msaa_3d=Viewport.MSAA_2X; soleN.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; soleN.directional_shadow_split_1=.3; soleN.directional_shadow_max_distance=32
	for n in Z.find_children("*","GeometryInstance3D",true,false):
		var k:=String(n.name)
		if k.begins_with("fino"): n.visibility_range_end=32
		elif k.begins_with("sfondo"):
			if zona!="umbra": n.cast_shadow=0; n.visibility_range_end=90 # nella foresta sono le chiome: senza ombra entra il sole
		elif k.begins_with("legno"): n.cast_shadow=0
		elif n is MultiMeshInstance3D and n.visibility_range_end>0: n.visibility_range_end=42
	for n in Z.find_children("*","OmniLight3D",true,false): n.shadow_enabled=false; n.distance_fade_enabled=true; n.distance_fade_begin=26; n.distance_fade_length=8
