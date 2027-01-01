class_name Icone extends Node
# Le figure di oggetti e lame: fotografate una volta sola, all'avvio, dagli stessi modelli che si vedono nel mondo. Finche' non sono pronte vale il disegno di gioco.json
static var T:={}; static var disegni:={}
var v:SubViewport; var cam:Camera3D; var m:MeshInstance3D; var coda:=[]; var ora:=""; var att:=0
static func di(k:String)->Texture2D:
	if T.has(k): return T[k]
	if not disegni.has(k):
		var s:=""; var D:=Terreno.gioco()
		if D.usi.has(k): s=D.usi[k].i
		for r in D.rel: if r.id==k: s=r.svg
		for r in D.segni: if r.k==k: s=r.svg
		disegni[k]=Cose.icona(s) if s else null
	return disegni[k]
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	if DisplayServer.get_name()=="headless": set_process(false); return
	var D:=Terreno.gioco(); coda=["oil"]+D.usi.keys()+D.armi.keys().map(func(k): return "lama_"+k)+D.rel.map(func(r): return r.id)+["campanaccio","serraglia"]; coda=coda.filter(func(k): return not T.has(k))
	v=SubViewport.new(); v.size=Vector2i(144,144); v.own_world_3d=true; v.transparent_bg=true; v.msaa_3d=Viewport.MSAA_4X; v.render_target_update_mode=SubViewport.UPDATE_DISABLED; add_child(v)
	var e:=WorldEnvironment.new(); e.environment=Environment.new(); e.environment.background_mode=Environment.BG_COLOR; e.environment.background_color=Color(0,0,0,0); e.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color=Color(.62,.6,.72); e.environment.ambient_light_energy=.9; e.environment.tonemap_mode=Environment.TONE_MAPPER_ACES; v.add_child(e)
	for q in [[Vector3(-.8,.6,0),Color(1,.88,.7),1.9],[Vector3(-.2,-2.4,0),Color(.55,.65,1),.9]]: var l:=DirectionalLight3D.new(); l.rotation=q[0]; l.light_color=q[1]; l.light_energy=q[2]; v.add_child(l)
	cam=Camera3D.new(); cam.projection=Camera3D.PROJECTION_ORTHOGONAL; v.add_child(cam); m=MeshInstance3D.new(); v.add_child(m)
func _process(_dt):
	if ora!="":
		att+=1
		if att<3: return
		var i:=v.get_texture().get_image(); if i and not i.is_empty(): i.generate_mipmaps(); T[ora]=ImageTexture.create_from_image(i)
		ora=""
	if coda.is_empty(): v.queue_free(); set_process(false); return
	ora=coda.pop_front(); att=0; var la:=ora.begins_with("lama_"); m.mesh=Corpo.lama(ora.substr(5)).mesh if la else Modelli.mesh(ora)
	# la lama sta di traverso, le cose un poco girate; l'inquadratura si stringe su quello che c'e'
	var F:PackedVector3Array=m.mesh.get_faces(); var L:=Basis(Vector3.RIGHT,-PI/2)*Basis(Vector3.BACK,PI/2)
	if la: # le lame sottili si allargano un poco, o nella casella non si vedono
		var q:=AABB(L*F[0],Vector3.ZERO)
		for f in F: q=q.expand(L*f)
		L=Basis(Vector3.BACK,-PI/4)*Basis.from_scale(Vector3(clampf(.34*q.size.y/q.size.x,1,2.3),1,1) if q.size.y>q.size.x else Vector3(1,clampf(.34*q.size.x/q.size.y,1,2.3),1))*L
	var B:=L if la else Basis(Vector3.RIGHT,.34)*Basis(Vector3.UP,.38 if ora!="ala" else .1); m.basis=B; var a:=Vector2(1e9,1e9); var b:=-a
	for f in F: var p:=B*f; a=a.min(Vector2(p.x,p.y)); b=b.max(Vector2(p.x,p.y))
	m.position=-Vector3((a.x+b.x)/2,(a.y+b.y)/2,0); cam.position=Vector3(0,0,4); cam.size=maxf(b.x-a.x,b.y-a.y)*1.08; v.render_target_update_mode=SubViewport.UPDATE_ONCE
