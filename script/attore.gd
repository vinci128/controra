class_name Attore extends Node3D
# Un corpo che si muove sulla griglia del terreno e disegna le pose fra due passi di regole
var tipo:=""; var scala:=1.0; var g; var vis:Node3D; var sk:Skeleton3D; var an:Animatore; var mat:ShaderMaterial; var arma:Dictionary; var scia:Scia
var st:="move"; var t:=0.0; var a=null; var hi:=0; var asp:=1.0; var chg:=0.0; var rel:=true; var yaw:=0.0; var yv:=0.0; var mov:=Vector3.ZERO; var lib:=false
var sp:=0.0; var dirz:=0.0; var p0:=Vector3.ZERO; var lampo:=Vector3.ZERO; var lk:=0.0; var tv:=0.0; var im:=0; var bloccato:=false; var salta:=0; var scatti:=0.0; var acc:=0.0; var via:=false; var figura:="" # il corpo, quando non e' quello della specie
static var modello:PackedScene # lo scheletro senza le sue animazioni (quelle stanno in Pose): si carica una volta sola
static func scheletro()->Node3D:
	if modello==null:
		var v=load("res://scene/scheletro.tscn").instantiate(); var ap=v.get_node("AnimationPlayer"); v.remove_child(ap); ap.free(); modello=PackedScene.new(); modello.pack(v); v.free()
	return modello.instantiate()
func crea(gioco,tp:String,s:float,lama:=""):
	g=gioco; tipo=tp; scala=s; lib=tp=="brigante"
	vis=scheletro(); vis.top_level=true; vis.scale=Vector3.ONE*s; add_child(vis); sk=vis.get_node("Skeleton3D")
	var r:=Corpo.fai(sk,figura if figura!="" else tp); mat=r.mat; r.mesh.custom_aabb=AABB(Vector3(-2,-1,-2),Vector3(4,4,4)); an=Animatore.new(sk); im=sk.find_bone("hand_r")
	if lama!="-": arma=Corpo.arma(sk,lama if lama else tp); scia=Scia.new(); vis.add_child(scia)
func metti(p:Vector3,y:float): position=Vector3(p.x,g.T.quota(p.x,p.z),p.z); p0=position; yaw=y; yv=y; mov=Vector3.ZERO; vis.global_position=position; vis.rotation.y=y
func set_st(s:String): st=s; t=0; a=null
func atk(d:Dictionary,s:=1.0): st="atk"; a=d; t=0; hi=0; asp=s; chg=0; tv=0; rel=not d.has("charge"); an.azione(d.chiavi,.1)
func mid(h:=1.1)->Vector3: return vis.global_position+Vector3(0,h*scala,0)
func dist(o)->float: return Vector2(o.position.x-position.x,o.position.z-position.z).length()
func verso(o)->float: return atan2(o.position.x-position.x,o.position.z-position.z)
static func ang(x:float,y:float)->float: return wrapf(y-x,-PI,PI)
func suona(n:String,p:=1.0,v:=0.0): g.sfx(n,p,v,mid())
func bagliore(c:Color,k:=1.0): lampo=Vector3(c.r,c.g,c.b); lk=k
func spingi(ax:float,az:float): mov+=Vector3(ax,0,az)
func avanza(dt:float,mx:=99.0):
	var v:=0.0
	for h in a.hits:
		if h.adv:
			var w:float=Mosse.LUNGO.get(h.k,.25)
			if t>h.t+.05-w and t<h.t+.05: v=h.adv/w
	v=minf(v*dt*asp,maxf(0,mx)); spingi(sin(yaw)*v,cos(yaw)*v)
func in_colpo()->bool:
	if a==null: return false
	for h in a.hits:
		if not h.k in Mosse.VUOTI and t>h.t-.13 and t<h.t+.1: return true
	return false
func fisica(dt:float):
	p0=position; var m:=mov; mov=Vector3.ZERO; bloccato=false
	if m.x or m.z:
		var q:Vector3=g.T.muovi(position,m,.35*scala if not lib else .35); bloccato=Vector2(q.x-position.x,q.z-position.z).length()<Vector2(m.x,m.z).length()*.35; position.x=q.x; position.z=q.z
	var y:float=g.T.quota(position.x,position.z); position.y+=(y-position.y)*(1.0 if absf(y-position.y)>1.5 else 1-exp(-dt*22))
# solo disegno: posizione interpolata fra due passi di regole, pose, scia, bagliori
func disegna(dt:float,gdt:float,f:float):
	vis.global_position=p0.lerp(position,f); yv=lerp_angle(yv,yaw,1-exp(-dt*30)); vis.rotation.y=yv; acc+=gdt
	if salta>0 and st=="move": salta-=1; return
	if scatti>0 and acc<1.0/scatti and st!="dead": return # il pupo si muove a scatti, come tirato dai fili
	gdt=acc; acc=0; an.giro=0.0; an.punta=0.0; an.piega=Vector3.ZERO; an.volo=0.0; an.alza=-.12
	if a:
		for h in a.hits:
			if h.k in ["punta","fuoco"] and arma: an.asse=((arma.punta as Vector3)-(arma.base as Vector3)).normalized(); an.punta=maxf(an.punta,(smoothstep(h.t-.8,h.t-.45,t) if h.k=="fuoco" else smoothstep(h.t-.2,h.t-.05,t) if lib else smoothstep(h.t-.72,h.t-.48,t))*(1-smoothstep(h.t+.16,h.t+.34,t)))
			if h.k=="punta" and not lib and t>h.t-.75 and t<h.t+.2: an.alza=lerpf(.5,-.12,smoothstep(h.t-.14,h.t-.02,t)) # i rebbi stanno alti, sopra la spalla di chi guarda, e poi calano
			if Mosse.BUSTO.has(h.k) or h.k=="punta" and not lib: var q:Array=Mosse.BUSTO.get(h.k,Mosse.LANCIA); var k:=smoothstep(h.t-.12,h.t+.03,t); an.piega+=Vector3(lerpf(q[0],q[1],k),lerpf(q[2],q[3],k),0)*smoothstep(h.t-.5,h.t-.16,t)*(1-smoothstep(h.t+.18,h.t+.5,t))
			if h.k=="salto" and t>h.t-.6 and t<h.t: an.volo=1.1*sin(PI*(t-h.t+.6)/.6)
			if h.k in Mosse.GIRA: an.giro+=-TAU*smoothstep(h.t-.34,h.t+.16,t)
	var on:=gdt>0 and (in_colpo() or (st=="exec" and t>.36 and t<.6)); var n:=4 if on else 1; var fp:=an.fase
	if scia: scia.col=Color(1.6,.35,.15) if a and a.has("fury") else Color(.45,1.2,1.7) if a and a.has("art") else Color(.75,.85,1.0) if lib else Color(.5,.36,.24)
	for i in n: # nei colpi la posa si calcola piu' volte per fotogramma: la scia della lama resta tonda
		var u:=(i+1.0)/n
		if st=="atk": an.ta=lerpf(tv,t,u)-gdt/n
		an.passo(gdt/n,sp/scala*1.05,dirz,st=="guard")
		if scia and (on or i==0): var T:Transform3D=vis.global_transform*sk.transform*sk.get_bone_global_pose(im); scia.passo(g.now-gdt*(1-u),on,T*(arma.base.lerp(arma.punta,.3 if lib else .62) as Vector3),T*(arma.punta as Vector3))
	tv=t if st=="atk" else 0.0
	if sp>.5 and an.az==null and (int(fp*2)!=int(an.fase*2)): g.orma(self)
	lk=maxf(0,lk-dt*5); var e:=lampo*minf(1,lk)
	if st=="atk" and a.has("fury") and t<a.hits[-1].t+.1: e+=Vector3(1.0,.12,.05)*(.35+.25*sin(g.now*26))
	mat.set_shader_parameter("lampo",e)
