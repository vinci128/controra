class_name Tocco
extends CanvasLayer
# Comandi sullo schermo, per i telefoni: levetta a sinistra dove si appoggia il dito, telecamera a destra, pulsanti. Con un controller spariscono
static var telefono:=OS.has_feature("mobile") or OS.has_environment("CONTRORA_TOCCO")
static var vivo:=DisplayServer.is_touchscreen_available() and OS.has_feature("mobile") or OS.has_environment("CONTRORA_TOCCO")
const NOMI:={light="Colpo",heavy="Forte",dodge="Schiva",guard="Guardia",art="Arte",heal="Olio",lock="Mira",act="Usa",diario="Zaino",pausa="Pausa",lancio="Trottola",cambio="Lama",pepe="Pepe",sale="Sale",pietra="Pietra",cambia="Cambia"}
# azione, posto dall'angolo (in basso a destra; quelli con la y positiva dall'alto), raggio
const PULS:=[["light",Vector2(-150,-150),76],["heavy",Vector2(-318,-104),58],["dodge",Vector2(-300,-250),58],["guard",Vector2(-132,-322),58],["art",Vector2(-262,-388),46],["heal",Vector2(-446,-190),46],["lock",Vector2(-76,-452),46],["act",Vector2(-430,-330),54],["pausa",Vector2(-250,46),36],["diario",Vector2(-338,46),36]]
const RAGGIO:=96.0
var g; var d:Control; var F:Font; var dita:={}; var leva:=Vector2.ZERO; var giu:={}
func _ready():
	layer=2; F=load("res://font/alegreya-sans-latin-700-normal.woff2"); d=Control.new(); d.set_anchors_preset(15); d.mouse_filter=2; add_child(d); d.draw.connect(disegna)
static func nome(a:String)->String: return NOMI.get(a,a)
func attivo()->bool: return vivo and g.modo=="gioco" and not g.pad
func posto(q:Array)->Vector2: var S:=d.size; return Vector2(S.x+q[1].x,S.y+q[1].y if q[1].y<0 else q[1].y)
func si_vede(a:String)->bool: return a!="act" or g.azione_ora!=null or giu.has("act")
func manda(a:String,p:bool):
	if p: giu[a]=1
	else: giu.erase(a)
	var e:=InputEventAction.new(); e.action=a; e.pressed=p; e.strength=1.0 if p else 0.0; Input.parse_input_event(e)
func quale(p:Vector2)->String:
	for q in PULS: if si_vede(q[0]) and p.distance_to(posto(q))<q[2]+12: return q[0]
	for q in g.hud.CROCE: if p.distance_to(g.hud.centro(d.size)+q[1]*60)<34: return q[0]
	if g.ha("strummolo") and p.distance_to(g.hud.centro(d.size)+g.hud.TROTTOLA)<40: return "lancio"
	return ""
func _process(_dt):
	if not vivo: return
	if g.modo!="gioco": lascia()
	# nei menu il dito fa da mouse; in gioco no, o ogni tocco sarebbe un colpo
	if dita.is_empty(): Input.emulate_mouse_from_touch=g.modo!="gioco"
	d.queue_redraw()
func lascia():
	for k in dita.keys(): if dita[k].a: manda(dita[k].a,false)
	for k in dita: dita[k].a=""; dita[k].m="niente"
	leva=Vector2.ZERO
func _input(e):
	if not vivo: return
	if e is InputEventScreenTouch:
		if not e.pressed:
			var t=dita.get(e.index); dita.erase(e.index)
			if t and t.a: manda(t.a,false)
			if t and t.m=="leva": leva=Vector2.ZERO
		else:
			if g.pad and Time.get_ticks_msec()/1000.0-g.padT>.5: g.pad=false
			if g.modo!="gioco": dita[e.index]={m="niente",a="",o=e.position,p=e.position}; return
			var a:=quale(e.position); var m:="tasto" if a else "leva" if e.position.x<d.size.x*.45 else "vista"
			if m=="leva" and dita.values().any(func(t): return t.m=="leva"): m="niente"
			dita[e.index]={m=m,a=a,o=e.position,p=e.position,s=0.0}
			if a: manda(a,true)
	elif e is InputEventScreenDrag and dita.has(e.index):
		var t:Dictionary=dita[e.index]; t.p=e.position
		if t.m=="leva":
			var v:Vector2=e.position-t.o; if v.length()>RAGGIO: t.o+=v-v.limit_length(RAGGIO); v=v.limit_length(RAGGIO) # la levetta segue il dito
			v/=RAGGIO; leva=Vector2(v.x,-v.y)
		elif t.m=="vista" or t.m=="tasto" and t.p.distance_to(t.o)>30:
			if g.mira==null: g.guarda(e.relative.x*.0052,e.relative.y*.0038)
			elif t.m=="vista": # col bersaglio agganciato una strisciata lo cambia
				t.s+=e.relative.x; if absf(t.s)>110: g.cambia(int(signf(t.s))); t.s=0.0
func disegna():
	if not attivo(): return
	var ch:=Color(.97,.93,.85); var oro:=Color(.9,.72,.4)
	for q in PULS:
		if not si_vede(q[0]): continue
		var c:=posto(q); var r:float=q[2]; var on:bool=giu.has(q[0]) or q[0]=="lock" and g.mira!=null
		d.draw_circle(c,r,Color(.55,.36,.14,.6) if on else Color(.07,.035,.06,.4),true,-1,true); d.draw_arc(c,r,0,TAU,40,Color(oro,.9 if on or q[0]=="act" else .45),2.5,true)
		var s:=int(clampf(r*.42,16,26)); d.draw_string_outline(F,c+Vector2(-r,s*.35),Lingua.t(NOMI[q[0]]),1,r*2,s,6,Color(0,0,0,.6)); d.draw_string(F,c+Vector2(-r,s*.35),Lingua.t(NOMI[q[0]]),1,r*2,s,Color(ch,.92))
	var o:=Vector2(210,d.size.y-190); var v:=Vector2.ZERO
	for t in dita.values(): if t.m=="leva": o=t.o; v=Vector2(leva.x,-leva.y)*RAGGIO
	d.draw_arc(o,RAGGIO,0,TAU,48,Color(ch,.3),2.5,true); d.draw_circle(o+v,40,Color(ch,.3),true,-1,true)
