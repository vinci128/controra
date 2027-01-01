class_name Specchio extends SubViewportContainer
# La figura dal vivo di zaino e taccuino: chi gioca, con quello che ha addosso, o una creatura. Si gira con mouse o levetta destra
var v:SubViewport; var perno:Node3D; var cam:Camera3D; var att; var g; var giro:=.45; var fermo:=0.0; var an:Animatore; var mant:Mantello; var ds:=1.0; var alto:=1.0
func _init(gioco):
	g=gioco; stretch=true; size_flags_vertical=3; mouse_filter=0; v=SubViewport.new(); v.own_world_3d=true; v.transparent_bg=true; v.msaa_3d=Viewport.MSAA_4X; v.render_target_update_mode=SubViewport.UPDATE_ALWAYS; add_child(v)
	var e:=WorldEnvironment.new(); e.environment=Environment.new(); e.environment.background_mode=Environment.BG_COLOR; e.environment.background_color=Color(0,0,0,0); e.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color=Color(.52,.5,.66); e.environment.ambient_light_energy=.75; e.environment.tonemap_mode=Environment.TONE_MAPPER_ACES; v.add_child(e)
	for q in [[Vector3(-.75,-2.5,0),Color(1,.86,.66),1.5],[Vector3(-.3,.55,0),Color(.55,.62,1),.85]]: var l:=DirectionalLight3D.new(); l.rotation=q[0]; l.light_color=q[1]; l.light_energy=q[2]; v.add_child(l)
	var k:=OmniLight3D.new(); k.position=Vector3(1.4,2.0,2.4); k.light_color=Color(1,.88,.72); k.light_energy=1.2; k.omni_range=7; v.add_child(k)
	perno=Node3D.new(); v.add_child(perno); cam=Camera3D.new(); cam.fov=30; v.add_child(cam); var p:=MeshInstance3D.new(); var c:=CylinderMesh.new(); c.top_radius=.72; c.bottom_radius=.8; c.height=.1; c.radial_segments=14; p.mesh=c; p.position.y=-.05; var m:=StandardMaterial3D.new(); m.albedo_color=Color(.2,.14,.17); p.material_override=m; p.name="Base"; v.add_child(p)
static func scalda(gioco): # la prima volta la scheda video prepara i materiali: meglio all'avvio che aprendo il taccuino
	if DisplayServer.get_name()=="headless": return
	var s:=Specchio.new(gioco); s.size=Vector2(8,8); s.position=Vector2(-20,-20); gioco.add_child(s); s.creatura("contadino",true); await gioco.get_tree().process_frame; await gioco.get_tree().process_frame
	s.creatura("contadino"); await gioco.get_tree().process_frame; await gioco.get_tree().process_frame; s.queue_free()
func _togli():
	for n in perno.get_children(): perno.remove_child(n); n.queue_free()
	mant=null; an=null
func io(): # il brigante com'e' adesso
	_togli(); var vis:=Attore.scheletro(); perno.add_child(vis); var sk:Skeleton3D=vis.get_node("Skeleton3D"); var r:=Corpo.fai(sk,"brigante"); Corpo.vesti(sk,r.mesh,g.S); Corpo.arma(sk,g.S.w); an=Animatore.new(sk); mant=Mantello.new(); sk.add_child(mant); mant.prepara(sk); mant.veste(g.S); _inquadra(1.0)
func creatura(t:String,ombra:=false):
	_togli(); var D:Dictionary=Terreno.gioco().et[t]; var vis:=Attore.scheletro(); perno.add_child(vis); var sk:Skeleton3D=vis.get_node("Skeleton3D"); var r:=Corpo.fai(sk,t); if D.has("inerme"): pass
	else: Corpo.arma(sk,t)
	an=Animatore.new(sk); _inquadra(1.0)
	if ombra: # mai incontrata: solo la sagoma
		var m:=StandardMaterial3D.new(); m.albedo_color=Color(.03,.02,.035); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		for q in vis.find_children("*","MeshInstance3D",true,false): q.material_override=m
func _inquadra(s:float): alto=s; cam.position=Vector3(0,1.25*s,5.1*s); cam.look_at_from_position(cam.position,Vector3(0,1.0*s,0))
func _process(dt:float):
	dt=minf(dt,.04); var j:=Input.get_joy_axis(0,JOY_AXIS_RIGHT_X)
	if absf(j)>.25: giro+=j*dt*2.6; fermo=2.5
	elif fermo>0: fermo-=dt
	else: giro+=dt*.22
	perno.rotation.y=giro
	if an: an.passo(dt,0,0,false)
	if mant and mant.visible: mant.passo(dt,Vector3(-.5,.1,-.8))
func _gui_input(e): if e is InputEventMouseMotion and e.button_mask&1: giro+=e.relative.x*.011; fermo=3.0
