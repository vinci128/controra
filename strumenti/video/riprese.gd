extends "res://strumenti/prove/base.gd"
# Le riprese per il video di presentazione: strumenti/video/gira.sh. Ogni pezzo scrive da quale a quale fotogramma va tenuto
var L:Label; var F0:=0
func go():
	await process_frame; var cl:=CanvasLayer.new(); cl.layer=50; root.add_child(cl); L=Label.new(); L.set_anchors_preset(15); L.horizontal_alignment=1; L.vertical_alignment=1; L.add_theme_font_override("font",load("res://font/grenze-gotisch-latin-700-normal.woff2")); L.add_theme_font_size_override("font_size",74); L.add_theme_color_override("font_color",Color(.97,.93,.85)); L.add_theme_color_override("font_shadow_color",Color(0,0,0,.85)); L.add_theme_constant_override("shadow_outline_size",14); cl.add_child(L)
	G=load("res://scene/gioco.tscn").instantiate(); root.add_child(G); await fr(3); Salva.O.q=3; Salva.O.fps=false; Salva.O.avvisi=false; Salva.O.mus=0.0; G.volume(); nuova(); G.S.items=range(Terreno.gioco().items.size()); G.S.seen=G.S.seen.map(func(_x): return true); G.S.lv.v=30; G.S.rel=["strummolo"]
	while not G.pronte: await fr(5)
	for q in variante.split(","): await call(q)
	print("FINE"); quit()
func da(): F0=Engine.get_process_frames()
func a(n:String): print("PEZZO ",n," ",F0," ",Engine.get_process_frames())
func scritta(t:String,u:float): L.text=t; L.modulate.a=u
# telecamera che scivola da un punto all'altro, con una scritta
func volo(n:String,zx:Vector2,c0:Vector3,c1:Vector3,g0:Vector3,g1:Vector3,s:float,t:=""):
	vai(zx.x,zx.y); G.C.prepara(); G.qualita(); G.P.vis.visible=false; G.hud.visible=false; G.modo="scena"; scritta("",0); G.inq={c=c0,g=g0}; G.inqT=0; await fr(50); da(); var k:=int(s*60)
	for i in k:
		var u:=float(i)/k; G.inqT=0; G.inq={c=c0.lerp(c1,u),g=g0.lerp(g1,u)}; if t: scritta(t,clampf(minf(i/22.0,(k-i-6)/18.0),0,1))
		await fr()
	a(n); scritta("",0); G.inq={}; G.modo="gioco"; G.P.vis.visible=true; G.hud.visible=true
# il brigante combatte da solo: si avvicina, colpisce, ogni tanto schiva
func lotta(n:String,s:float,salta:=1.5,dist:=2.5):
	G.hud.mT=0; G.hud.bT=0; G.hud.pagT=0; G.hud.rqT=0; var k:=int((s+salta)*60); var c:=0; var giro:=["light","light","light","heavy","light","art"]; var ng:=0
	for i in k:
		if i==int(salta*60): da()
		G.hud.pagT=0; G.hud.rqT=0
		if i>20: G.hud.mT=0
		var e=G.mira if G.mira and is_instance_valid(G.mira) and G.mira.st!="dead" else null
		if e==null:
			for o in G.E: if o.st!="dead" and (e==null or o.position.distance_to(G.P.position)<e.position.distance_to(G.P.position)): e=o
			G.mira=e
		if e==null: G.I.y=0; await fr(); continue
		var d:float=e.position.distance_to(G.P.position)-e.get("r") if e.get("r")!=null else e.position.distance_to(G.P.position); G.P.hp=maxf(G.P.hp,G.vita()*.55); G.P.stm=G.fiato(); G.P.fab=maxf(G.P.fab,100); G.I.y=1.0 if d>dist else 0.0; G.I.x=.5 if d<=dist else 0.0; c-=1
		if c<=0 and G.P.st=="move":
			if d<dist+.6: var b:String=giro[ng%giro.size()]; ng+=1; G.premi(b); await fr(); G.lascia(b); c=26; i+=1
			elif e.st in ["atk","wind"] and d<5: G.premi("dodge"); c=40
		await fr()
	a(n); G.I.x=0; G.I.y=0
func capo(n:String,p:Vector2,s:float,salta:float,dist:=2.6):
	G.S.npc.sogno=2; vai(p.x,p.y,0); G.cy=0; G.qualita(); G.P.riempi(); await fr(30); G.I.y=1; await fino(func(): return G.boss!=null,12); G.I.y=0; await lotta(n,s,salta,dist); G.boss=null; G.svuota(); G.C.prepara()
func zuffa(n:String,p:Vector2,y:float,s:float,salta:=1.0): vai(p.x,p.y,y); G.popola(); G.cy=y; G.qualita(); G.P.riempi(); await fr(20); await lotta(n,s,salta)
func luoghi():
	await volo("largo",Vector2(-24,-484),Vector3(-26.5,29.2,-484),Vector3(-24.5,28.6,-477),Vector3(-20,35,-440),Vector3(-22,31,-455),4.2,"In Puglia la campana\nha suonato l'una.")
	await volo("piazza",Vector2(-24,-470),Vector3(-24.6,28.4,-476),Vector3(-25.6,27.0,-468.5),Vector3(-20,31,-461),Vector3(-20.5,30,-462),3.8,"E non ha più suonato le due.")
	await volo("baia",Vector2(40,-618),Vector3(50,6,-634),Vector3(40,9,-622),Vector3(8,19,-520),Vector3(0,22,-500),3.6)
	await volo("umbra",Vector2(8.8,4322),Vector3(12,2.4,4312),Vector3(10,2.2,4320),Vector3(8,5,4350),Vector3(6,5,4352),3.6,"Dormono tutti.")
	await volo("trani",Vector2(0,110),Vector3(-5,1.6,118),Vector3(-2.5,2.6,125),Vector3(0,9,162),Vector3(0,10,162),3.2)
	await volo("vieste",Vector2(0,2200),Vector3(-9,4.5,2194),Vector3(-5,5.5,2204),Vector3(3,13,2264),Vector3(3,13,2264),3.2)
	await volo("uria",Vector2(-6,5500),Vector3(-5,-4,5480),Vector3(-4,-5,5492),Vector3(0,-7,5540),Vector3(0,-7,5540),3.2)
func inizio():
	await volo("largo",Vector2(-24,-484),Vector3(-26.5,29.2,-484),Vector3(-24.5,28.6,-477),Vector3(-20,35,-440),Vector3(-22,31,-455),4.2,"In Puglia la campana\nha suonato l'una.")
func luoghi2():
	await inizio()
	await volo("tremiti",Vector2(-3.4,3137),Vector3(-2,18,3120),Vector3(-2,18.5,3128),Vector3(0,19,3180),Vector3(0,19,3180),3.2)
	await volo("sedie",Vector2(-24,-484),Vector3(-27,29,-482),Vector3(-27,29.6,-478),Vector3(-14,40,-455),Vector3(-16,40,-455),3.2,"Quello che sognano\nè uscito per strada.")
func zuffe():
	await zuffa("z_piazza",Vector2(-23.5,-477),0,5); await zuffa("z_scala",Vector2(-2,-505),0,4); await zuffa("z_uliveto",Vector2(0,-38),0,4); await zuffa("z_otranto",Vector2(0,1000),0,4)
func capi1(): await capo("b_dama",Vector2(0,-416),5,3); await capo("b_pizzomunno",Vector2(0,2220),5,4); await capo("b_cavaliere",Vector2(0,125),5,4)
func capi2(): await capo("b_diomede",Vector2(0,3334.4),5,4); await capo("b_tauro",Vector2(0,5546),5,4); await capo("b_tarantata",Vector2(0,233),5,4); await capo("b_gargano",Vector2(6,2764.5),4,4)
func cartello(): # il titolo, che fa anche da copertina
	L.add_theme_font_size_override("font_size",230); L.offset_top=-150; var S:=Label.new(); S.set_anchors_preset(15); S.offset_top=330; S.horizontal_alignment=1; S.vertical_alignment=1; S.text="Gratis per Windows e Linux"; S.add_theme_font_override("font",load("res://font/alegreya-sans-latin-700-normal.woff2")); S.add_theme_font_size_override("font_size",44); S.add_theme_color_override("font_shadow_color",Color(0,0,0,.9)); S.add_theme_constant_override("shadow_outline_size",12); S.visible=false
	L.get_parent().add_child(S); await volo("copertina",Vector2(40,-618),Vector3(46,6,-640),Vector3(46,6.3,-638),Vector3(14,26,-520),Vector3(14,26,-520),1.0,"Controra"); S.visible=true
	await volo("cartello",Vector2(40,-618),Vector3(46,6,-640),Vector3(46,7,-632),Vector3(14,26,-520),Vector3(14,26,-520),5.5,"Controra")
