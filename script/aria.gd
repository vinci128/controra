class_name Aria extends Node3D
# La luce di ogni luogo e il sogno: cielo, sole, nebbia, pulviscolo, cose sospese di chi dorme, luce che si stringe sui boss, fili dei pupi.
# I valori stanno in dati/gioco.json ("luci") e si applicano entrando: le scene non si toccano.
var g; var L:Dictionary; var occhio:SpotLight3D; var pul:GPUParticles3D; var fili:MultiMeshInstance3D; var buio:=0.0; var tagli:=[]; var sogni:Node3D; var riempi:DirectionalLight3D; var ri0:=1.0
const MAXF=160
static func col(a,al:=1.0)->Color: return Color(a[0],a[1],a[2],al)
static func ve(a)->Vector3: return Vector3(a[0],a[1],a[2])
func _init():
	occhio=SpotLight3D.new(); occhio.spot_range=26; occhio.spot_angle=27; occhio.spot_angle_attenuation=.35; occhio.spot_attenuation=.5; occhio.light_color=Color(1,.88,.66); occhio.light_energy=0; occhio.light_volumetric_fog_energy=5; occhio.rotation.x=-PI/2; occhio.shadow_enabled=true; occhio.visible=false; add_child(occhio)
	var q:=QuadMesh.new(); q.size=Vector2(2,1); q.center_offset=Vector3(0,.5,0); var mm:=MultiMesh.new(); mm.transform_format=1; mm.use_custom_data=true; mm.mesh=q; mm.instance_count=MAXF; mm.visible_instance_count=0
	fili=MultiMeshInstance3D.new(); fili.multimesh=mm; fili.cast_shadow=0; fili.custom_aabb=AABB(Vector3.ONE*-5000,Vector3.ONE*10000); var m:=ShaderMaterial.new(); m.shader=load("res://shader/filo.gdshader"); fili.material_override=m; add_child(fili)
# ---- luce del luogo ----
func applica(n:String,Z:Node3D,sopra:={}): # sopra: valori che coprono quelli del luogo, per le visioni
	L=Terreno.gioco().luci[n]
	if sopra:
		L=L.duplicate(true)
		for k in sopra:
			if sopra[k] is Dictionary and L.get(k) is Dictionary and k!="sogni": L[k].merge(sopra[k],true)
			else: L[k]=sopra[k]
	var a:Environment=(Z.get_node("Aria") as WorldEnvironment).environment; var so:DirectionalLight3D=Z.get_node("SoleNero"); var ri:DirectionalLight3D=Z.get_node("Riempimento")
	if L.has("cielo"):
		var c:Dictionary=L.cielo; var m:ShaderMaterial=a.sky.sky_material
		for k in ["basso","medio","alto","orlo_nubi","sole"]: m.set_shader_parameter(k,ve(c[k]))
		for k in ["nubi","fuoco_sole","verso_sole"]: m.set_shader_parameter(k,c[k])
		so.transform.basis=Basis.looking_at(-ve(c.luce if c.has("luce") else c.sole).normalized())
	var o:Array=L.get("orlo",[.6,.7,.9,.2]); RenderingServer.global_shader_parameter_set("orlo_cielo",Vector4(o[0],o[1],o[2],o[3]))
	if L.has("sole"): so.light_color=col(L.sole); so.light_energy=L.sole[3]
	ri.light_color=col(L.riempi); ri.light_energy=L.riempi[3]
	a.ambient_light_color=col(L.amb); a.ambient_light_energy=L.amb[3]; a.ambient_light_sky_contribution=L.amb[4]
	a.fog_light_color=col(L.nebbia); a.fog_density=L.nebbia[3]; a.volumetric_fog_albedo=col(L.fumo); a.volumetric_fog_density=L.fumo[3]; a.tonemap_exposure=L.esp; a.adjustment_enabled=true; a.adjustment_saturation=L.satura; a.adjustment_contrast=L.contrasto
	var mo:Dictionary=L.mondo; var f:="res://materiali/mondo_%s.tres"%n
	if ResourceLoader.exists(f):
		var m:ShaderMaterial=load(f); m.set_shader_parameter("tinta",ve(mo.tinta)); m.set_shader_parameter("conci",mo.conci); m.set_shader_parameter("misura",Vector2(mo.misura[0],mo.misura[1])); m.set_shader_parameter("secco",mo.secco); m.set_shader_parameter("intonaco",mo.get("intonaco",9.0)); m.set_shader_parameter("pietra",col(mo.pietra))
	for k in ["suolo_chianche","suolo_chianche_tondo","suolo_terra","suolo_terra_tondo","sabbia","roccia","sparto"]:
		var p:String="chianche" if k.begins_with("suolo_ch") else "terra" if k.begins_with("suolo") else k
		(load("res://materiali/%s.tres"%k) as ShaderMaterial).set_shader_parameter("tinta",ve(L.suoli.get(p,[1,1,1])))
	f="res://materiali/mare_%s.tres"%n
	if L.has("mare") and ResourceLoader.exists(f): load(f).set_shader_parameter("fondo_a",ve(L.mare[0])); load(f).set_shader_parameter("fondo_b",ve(L.mare[1]))
	riempi=ri; ri0=ri.light_energy; _sogni(n); _pulviscolo(); _miraggio(n if not sopra else "")
# sedie e imposte di chi dorme, sospese solo sopra i paesi: `sogni` in `luci` di gioco.json, {n, r=[[x0,x1,z0,z1]..], ferme=[[x,z,giro]..]}. Le ferme sono a terra: chi ci si siede e' sveglio
func _sogni(n:String):
	if sogni: sogni.queue_free(); sogni=null
	if L.get("sogni")==null: return
	var D:Dictionary=L.sogni; sogni=Node3D.new(); add_child(sogni); for q in D.get("ferme",[]): _a_terra(sogni,q)
	var T:=Terreno.di(n); var rn:=RandomNumberGenerator.new(); rn.seed=hash(n); var P:=[]; var giri:=0
	while P.size()<int(D.n) and giri<20000:
		giri+=1; var R_:Array=D.r[P.size()%D.r.size()]; var x:=rn.randf_range(R_[0],R_[1]); var z:=rn.randf_range(R_[2],R_[3])
		if T.dist(x,z)<.5: continue
		var a:=rn.randf()*TAU; var d:=rn.randf_range(4,24); P.append(Vector3(x+cos(a)*d,maxf(0,T.quota(x,z))+rn.randf_range(8,17),z+sin(a)*d))
	var ma:=ShaderMaterial.new(); ma.shader=load("res://shader/sogno.gdshader")
	for k in 2:
		var Q:=P.filter(func(p): return P.find(p)%2==k)
		var mm:=MultiMesh.new(); mm.transform_format=1; mm.use_custom_data=true; mm.mesh=_sedia() if k==0 else _imposta(); mm.instance_count=Q.size()
		for i in Q.size(): mm.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(rn.randf_range(-.5,.5),rn.randf()*TAU,rn.randf_range(-.6,.6))).scaled(Vector3.ONE*rn.randf_range(1.5,2.4)),Q[i])); mm.set_instance_custom_data(i,Color(rn.randf(),rn.randf(),0,0))
		var mi:=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.material_override=ma; mi.cast_shadow=0; sogni.add_child(mi)
func _a_terra(nodo:Node3D,q:Array)->MeshInstance3D:
	var mi:=MeshInstance3D.new(); mi.mesh=_sedia(); var ma:=StandardMaterial3D.new(); ma.vertex_color_use_as_albedo=true; ma.roughness=.95; mi.material_override=ma; nodo.add_child(mi); mi.position=Vector3(q[0],g.T.quota(q[0],q[1]),q[1]); mi.rotation.y=q[2]; return mi
# nel finale scendono, ognuna davanti alla sua porta
func scendono(L_:Array,giu_:=false): # giu_: sono gia' a terra
	if sogni: sogni.queue_free()
	sogni=Node3D.new(); add_child(sogni); var rn:=RandomNumberGenerator.new(); rn.seed=2
	for q in L_:
		var mi:=_a_terra(sogni,q)
		if giu_: continue
		var giu:=mi.position; var t:=rn.randf_range(4.5,7.5); mi.position=giu+Vector3(rn.randf_range(-1.5,1.5),rn.randf_range(5,9),rn.randf_range(-1.5,1.5)); mi.rotation=Vector3(rn.randf_range(-.6,.6),q[2]+rn.randf_range(-2,2),rn.randf_range(-.6,.6))
		var w:=mi.create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); w.tween_property(mi,"position",giu,t); w.tween_property(mi,"rotation",Vector3(0,q[2],0),t*.92)
static func _sc(q:Geo,x,y,z,a,b,c,k): q.scatola(Transform3D(Basis(),Vector3(x,y,z)),Vector3(a,b,c),Geo.col(k))
static func _sedia()->Mesh: # la sedia impagliata che si porta davanti alla porta
	var q:=Geo.new(false,4); q.varia=.08; var l:=0x6b4a2e
	for x in [-.2,.2]: _sc(q,x,.22,.2,.045,.46,.045,l); _sc(q,x,.5,-.2,.045,1.0,.045,l); _sc(q,x,.16,0,.03,.03,.4,l)
	_sc(q,0,.46,0,.46,.05,.46,0xc9a55e)
	for y in [.66,.8,.94]: _sc(q,0,y,-.2,.4,.06,.025,l)
	return q.mesh(null)
static func _imposta()->Mesh:
	var q:=Geo.new(false,4); q.varia=.08; var v:=0x4f6b58
	for x in [-.27,.27]: _sc(q,x,0,0,.07,1.5,.05,v)
	for y in [-.72,0,.72]: _sc(q,0,y,0,.54,.08,.05,v)
	for i in 12: q.scatola(Transform3D(Basis(Vector3.RIGHT,.6),Vector3(0,-.62+i*.112+(.02 if i>5 else 0.0),0)),Vector3(.5,.07,.015),Geo.col(0x5d7a65))
	return q.mesh(null)
# cio' che vola nell'aria: scintille, spruzzi, foschia, pula, lucciole
func _pulviscolo():
	if pul: pul.queue_free(); pul=null
	if not L.has("polvere"): return
	var q:Dictionary=L.polvere; pul=GPUParticles3D.new(); pul.amount=int(q.n); pul.lifetime=q.vita; pul.preprocess=q.vita; pul.local_coords=false; pul.cast_shadow=0; pul.visibility_aabb=AABB(Vector3.ONE*-40,Vector3.ONE*80)
	var p:=ParticleProcessMaterial.new(); p.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.emission_box_extents=ve(q.scatola); var v:=ve(q.vento); p.direction=v.normalized(); p.spread=q.get("sparge",25.0); p.initial_velocity_min=v.length()*.6; p.initial_velocity_max=v.length()*1.4; p.gravity=Vector3.ZERO; p.scale_min=.5; p.scale_max=1.3; p.turbulence_enabled=true; p.turbulence_noise_strength=q.get("turbina",.4); p.turbulence_noise_scale=3.0; p.angle_min=0; p.angle_max=360
	var gr:=Gradient.new(); var c:=col(q.c,q.c[3]); gr.offsets=PackedFloat32Array([0,.2,.5,.8,1] if q.has("pulsa") else [0,.25,.75,1]); gr.colors=PackedColorArray([Color(c,0),c,Color(c,c.a*.08),c,Color(c,0)] if q.has("pulsa") else [Color(c,0),c,c,Color(c,0)]); var gt:=GradientTexture1D.new(); gt.gradient=gr; gt.use_hdr=true; p.color_ramp=gt; pul.process_material=p
	var m:=StandardMaterial3D.new(); m.shading_mode=0; m.transparency=1; m.vertex_color_use_as_albedo=true; m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; m.albedo_texture=_tondo(); m.proximity_fade_enabled=q.r>.5; m.proximity_fade_distance=1.2; m.disable_receive_shadows=true
	if q.has("accese"): m.blend_mode=1
	var qm:=QuadMesh.new(); qm.size=Vector2(q.r*q.get("lunga",1.0),q.r); qm.material=m; pul.draw_pass_1=qm; add_child(pul)
static func _tondo()->GradientTexture2D:
	var t:=GradientTexture2D.new(); t.fill=1; t.fill_from=Vector2(.5,.5); t.fill_to=Vector2(1,.5); t.width=64; t.height=64; t.gradient=Gradient.new(); t.gradient.offsets=PackedFloat32Array([0,.35,1]); t.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.55),Color(1,1,1,0)]); return t
# le montagne d'Albania sul mare: appese all'orizzonte, coi monti sopra e i monti sotto. Chi le fissa le perde
var mir:MeshInstance3D; var fisso:=0.0; var mv:=0.0
func _miraggio(n:String):
	if mir: mir.queue_free(); mir=null
	var D:Dictionary=Terreno.gioco().miraggio; if n!=D.z: return
	mir=MeshInstance3D.new(); var q:=QuadMesh.new(); q.size=Vector2(D.largo,D.alto); mir.mesh=q; mir.rotation.y=-PI/2; mir.cast_shadow=0; var m:=ShaderMaterial.new(); m.shader=load("res://shader/miraggio.gdshader"); mir.material_override=m; add_child(mir); fisso=0; mv=0
func _guarda_miraggio(dt:float):
	var D:Dictionary=Terreno.gioco().miraggio; var c:Vector3=g.cam.global_position; mir.visible=g.modo in ["gioco","fuoco","dialogo","pausa"]; mir.global_position=Vector3(c.x+D.x,D.su+D.alto/2,c.z)
	if g.modo!="gioco": return
	var v:Vector3=-g.cam.global_basis.z; var su:=v.x>.86 and v.y>-.3
	if su and mv>.05: # i muri lo nascondono: non vale come guardarlo
		var r:=PhysicsRayQueryParameters3D.create(c,c+Vector3(v.x,.06,v.z).normalized()*70,1); su=g.get_world_3d().direct_space_state.intersect_ray(r).is_empty()
	fisso=clampf(fisso+(dt if su else -dt*.35),0,9); mv=1-smoothstep(3.0,6.5,fisso); mir.material_override.set_shader_parameter("vista",mv)
	if mv<.02 and su: g.consiglio("miraggio",Lingua.t("Le montagne non ci sono più. Le hai guardate troppo."))
# ---- ogni fotogramma ----
func disegna(dt:float):
	if mir: _guarda_miraggio(dt)
	if pul: pul.global_position=g.P.position+Vector3(0,3,0); pul.visible=not g.sotto() and Salva.O.q>0 and g.modo!="scena"
	# il respiro di chi dorme: la luce di riempimento sale e scende piano
	if riempi and is_instance_valid(riempi): riempi.light_energy=ri0*(1+.16*respiro())
	# sul boss il sogno si stringe: tutto si fa scuro, resta un cerchio di luce
	var su:bool=g.boss!=null and g.boss.st!="dead" and g.modo in ["gioco","pausa"]; buio=move_toward(buio,1.0 if su else 0.0,dt*.8); occhio.visible=buio>.01
	if occhio.visible:
		if su: occhio.global_position=occhio.global_position.lerp(g.P.position.lerp(g.boss.position,.5)+Vector3.UP*17,1-exp(-dt*(3.0 if buio>.05 else 99.0)))
		occhio.light_energy=buio*L.get("occhio",5.0)*.6
	_fili(dt)
func respiro()->float: return sin(g.now*.85)
func sole(b:float)->float: return b*(1-.42*buio)
# ---- fili ----
# solo i pupi del teatro di Canosa: un ferro in testa e due fili alle braccia, come li muovevano dal ponte. Quando cadono, risalgono
const PUPI=["paladino"]
func taglia(e):
	for q in _attacchi(e): tagli.append([q,g.now,_colore(e)])
static func _colore(_e)->Color: return Color(.86,.84,.8,.5)
func _attacchi(e)->Array:
	if not e.tipo in PUPI: return []
	var T:Transform3D=e.vis.global_transform*e.sk.transform; var o:=[]
	for n in ["hand_l","hand_r","Head"]:
		var i:int=e.sk.find_bone(n); if i>=0: o.append(T*e.sk.get_bone_global_pose(i)*Vector3(0,.3 if n=="Head" else .0,0))
	return o
func _fili(dt:float):
	var m:=fili.multimesh; var k:=0; var alto:=5.5
	if g.modo in ["gioco","scena","pausa"]:
		for e in g.E:
			if e.st=="dead" or e.sotto or not e.vis.visible or k>MAXF-10: continue
			var d:float=e.position.distance_to(g.cam.global_position); if d>42: continue
			var c:=_colore(e); c.a*=1-smoothstep(28.0,42.0,d); var ce:Vector3=e.vis.global_position
			for p in _attacchi(e): var su:=Vector3(lerpf(p.x,ce.x,.35),p.y+alto,lerpf(p.z,ce.z,.35)); _nastro(m,k,p,su,c); k+=1
	var vivi:=[]
	for q in tagli:
		var u:float=(g.now-q[1])/.7
		if u>1 or u<0 or k>=MAXF: continue
		vivi.append(q); var p:Vector3=q[0]+Vector3(sin(u*19+q[0].x*7)*.16*(1-u),u*u*7,cos(u*17+q[0].z*7)*.16*(1-u)); _nastro(m,k,p,Vector3(q[0].x,q[0].y+alto+u*u*7,q[0].z),Color(q[2],q[2].a*(1-u)*1.6)); k+=1
	tagli=vivi; m.visible_instance_count=k
static func _nastro(m:MultiMesh,k:int,a:Vector3,b:Vector3,c:Color): m.set_instance_transform(k,Transform3D(Basis(Vector3.RIGHT,b-a,Vector3.BACK),a)); m.set_instance_custom_data(k,c)
