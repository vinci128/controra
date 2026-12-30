class_name Attore extends CharacterBody3D
var tipo:=""; var scala:=1.0; var g; var vis:Node3D; var sk:Skeleton3D; var an:Animatore; var mat:ShaderMaterial; var arma:Dictionary; var scia:Scia
var st:="move"; var t:=0.0; var a=null; var hi:=0; var asp:=1.0; var chg:=0.0; var rel:=true; var yaw:=0.0; var yv:=0.0; var mov:=Vector3.ZERO
var sp:=0.0; var dirz:=0.0; var p0:=Vector3.ZERO; var lampo:=Vector3.ZERO; var lk:=0.0; var passi:=0.0; var fg:=0.0; var tv:=0.0; var im:=0
func crea(gioco,tp:String,s:float):
	g=gioco; tipo=tp; scala=s; collision_layer=4; collision_mask=3; floor_snap_length=.5; floor_max_angle=1.1; safe_margin=.02
	var c:=CollisionShape3D.new(); var ca:=CapsuleShape3D.new(); ca.radius=.35*(1.0 if s<1.3 else s*.8); ca.height=1.7*s; c.shape=ca; c.position.y=ca.height/2; add_child(c)
	vis=load("res://scene/scheletro.tscn").instantiate(); vis.top_level=true; vis.scale=Vector3.ONE*s; add_child(vis); sk=vis.get_node("Skeleton3D"); vis.get_node("AnimationPlayer").queue_free()
	var r:=Corpo.fai(sk,tp); mat=r.mat; r.mesh.custom_aabb=AABB(Vector3(-2,-1,-2),Vector3(4,4,4)); arma=Corpo.arma(sk,tp); an=Animatore.new(sk); im=sk.find_bone("hand_r"); scia=Scia.new(); vis.add_child(scia)
func metti(p:Vector3,y:float): position=p; p0=p; yaw=y; yv=y; velocity=Vector3.ZERO; mov=Vector3.ZERO; vis.global_position=p; vis.rotation.y=y
func set_st(s:String): st=s; t=0; a=null
func atk(d:Dictionary,s:=1.0): st="atk"; a=d; t=0; hi=0; asp=s; chg=0; tv=0; rel=not d.has("charge"); an.azione(d.chiavi,.1)
func mid(h:=1.1)->Vector3: return vis.global_position+Vector3(0,h*scala,0)
func dist(o)->float: return Vector2(o.position.x-position.x,o.position.z-position.z).length()
func verso(o)->float: return atan2(o.position.x-position.x,o.position.z-position.z)
static func ang(x:float,y:float)->float: return wrapf(y-x,-PI,PI)
func bagliore(c:Color,k:=1.0): lampo=Vector3(c.r,c.g,c.b); lk=k
func spingi(ax:float,az:float): mov+=Vector3(ax,0,az)
func avanza(dt:float,mx:=99.0):
	var v:=0.0
	for h in a.hits:
		if h.adv and t>h.t-.2 and t<h.t+.05: v=h.adv/.25
	v=minf(v*dt*asp,maxf(0,mx)); spingi(sin(yaw)*v,cos(yaw)*v)
func in_colpo()->bool:
	if a==null: return false
	for h in a.hits:
		if h.k!="cast" and h.k!="canto" and h.k!="indietro" and t>h.t-.13 and t<h.t+.1: return true
	return false
func fisica(dt:float):
	p0=position; var r:=get_physics_process_delta_time(); var vy:=velocity.y; velocity=Vector3(mov.x/r,(vy-22*dt) if not is_on_floor() else -1.0,mov.z/r); mov=Vector3.ZERO
	if st!="dead" or t<1.5: move_and_slide()
# solo disegno: posizione interpolata fra due passi di regole, pose, scia, bagliori
func disegna(dt:float,gdt:float,f:float):
	vis.global_position=p0.lerp(position,f); yv=lerp_angle(yv,yaw,1-exp(-dt*30)); vis.rotation.y=yv
	an.giro=0.0
	if a:
		for h in a.hits:
			if h.k=="spin": an.giro+=-TAU*smoothstep(h.t-.34,h.t+.16,t)
	var on:=gdt>0 and (in_colpo() or (st=="exec" and t>.36 and t<.6)); var n:=4 if on else 1; var fp:=an.fase; an.alt=-fg
	scia.col=Color(1.6,.35,.15) if a and a.has("fury") else Color(.45,1.2,1.7) if a and a.has("art") else Color(.75,.85,1.0) if tipo=="brigante" else Color(.5,.36,.24)
	for i in n: # nei colpi la posa si calcola piu' volte per fotogramma: la scia della lama resta tonda
		var u:=(i+1.0)/n
		if st=="atk": an.ta=lerpf(tv,t,u)-gdt/n
		an.passo(gdt/n,sp/scala*1.05,dirz,st=="guard")
		if on or i==0: var T:Transform3D=vis.global_transform*sk.transform*sk.get_bone_global_pose(im); scia.passo(g.now-gdt*(1-u),on,T*(arma.base.lerp(arma.punta,.3 if tipo=="brigante" else .62) as Vector3),T*(arma.punta as Vector3))
	tv=t if st=="atk" else 0.0
	if sp>.5 and an.az==null and (int(fp*2)!=int(an.fase*2)): g.orma(self)
	lk=maxf(0,lk-dt*5); var e:=lampo*minf(1,lk)
	if st=="atk" and a.has("fury") and t<a.hits[-1].t+.1: e+=Vector3(1.0,.12,.05)*(.35+.25*sin(g.now*26))
	mat.set_shader_parameter("lampo",e)
