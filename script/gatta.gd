class_name Gatta extends Node3D
# La gatta nera che guarda da lontano. Se ci si avvicina scappa; l'ultima, tra gli ulivi, aspetta: e' la masciara
var g; var C; var id:=""; var st:="seduta"; var t:=0.0; var yaw:=0.0; var dir:=Vector2.ZERO; var ferma:=false; var ultima:=Vector3.ZERO
var sed:MeshInstance3D; var cor:Node3D; var zampe:=[]
static var M:={}
const NERO=0x1b1720
static func an(c:Vector3,d:Vector3,r:float,k:=NERO,sc:=1.0)->Array:
	var u:=d.cross(Vector3.UP if absf(d.normalized().y)<.9 else Vector3.RIGHT).normalized(); return [c,u*r,d.cross(u).normalized()*r*sc,Geo.col(k)]
static func filo(q:Geo,L:Array,n:=7): # L: [punto, raggio]
	var R:=[]
	for i in L.size(): R.append(an(L[i][0],(L[mini(i+1,L.size()-1)][0]-L[maxi(i-1,0)][0]).normalized(),L[i][1]))
	q.tubo(R,n)
static func testa(q:Geo,o:Vector3):
	filo(q,[[o+Vector3(0,0,-.075),.035],[o+Vector3(0,.005,-.04),.07],[o+Vector3(0,.005,.02),.074],[o+Vector3(0,-.012,.07),.045],[o+Vector3(0,-.02,.092),.02]],8)
	for s in [-1,1]:
		q.cono(Transform3D(Basis(Vector3.BACK,-s*.25),o+Vector3(s*.042,.045,-.01)),.03,.002,.075,Geo.col(NERO),4)
		q.sasso(Transform3D(Basis().scaled(Vector3(.015,.012,.008)),o+Vector3(s*.03,.012,.066)),Color(1.5,3.2,.7),0,0) # occhi accesi
static func mesh(k:String)->Mesh:
	if M.has(k): return M[k]
	var q:=Geo.new(false,5); q.varia=.12
	match k:
		"seduta":
			filo(q,[[Vector3(0,.03,-.13),.05],[Vector3(0,.09,-.12),.105],[Vector3(0,.18,-.07),.1],[Vector3(0,.27,-.01),.075],[Vector3(0,.35,.03),.052],[Vector3(0,.4,.04),.045]],9); testa(q,Vector3(0,.43,.06))
			for s in [-1,1]: filo(q,[[Vector3(s*.04,.26,.03),.032],[Vector3(s*.042,.12,.06),.022],[Vector3(s*.042,.02,.065),.021],[Vector3(s*.042,.012,.1),.018]],6); filo(q,[[Vector3(s*.08,.1,-.1),.05],[Vector3(s*.095,.06,-.02),.045],[Vector3(s*.09,.018,.04),.022]],6)
			filo(q,[[Vector3(0,.04,-.2),.024],[Vector3(.1,.025,-.24),.022],[Vector3(.19,.022,-.15),.02],[Vector3(.2,.022,-.03),.018],[Vector3(.15,.022,.07),.008]],6)
		"corsa":
			filo(q,[[Vector3(0,.25,-.24),.04],[Vector3(0,.27,-.18),.078],[Vector3(0,.28,-.02),.07],[Vector3(0,.27,.13),.078],[Vector3(0,.3,.21),.05],[Vector3(0,.33,.25),.045]],9); testa(q,Vector3(0,.35,.3))
			filo(q,[[Vector3(0,.28,-.23),.022],[Vector3(0,.34,-.33),.02],[Vector3(0,.4,-.44),.018],[Vector3(0,.42,-.56),.007]],6)
		"zampa": filo(q,[[Vector3(0,.02,0),.034],[Vector3(0,-.1,.012),.024],[Vector3(0,-.21,0),.018],[Vector3(0,-.235,.03),.016]],6)
	var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.5; m.rim_enabled=true; m.rim=.6; m.rim_tint=.2; M[k]=q.mesh(m); return M[k]
func pezzo(k:String,p:Node3D,o:=Vector3.ZERO)->MeshInstance3D: var m:=MeshInstance3D.new(); m.mesh=mesh(k); p.add_child(m); m.position=o; return m
func crea(c,q:Dictionary):
	C=c; g=c.g; id=q.id; yaw=q.yaw; ferma=id=="masciara"; position=g.suolo(Vector3(q.x,0,q.z)); ultima=position; scale=Vector3.ONE*1.35
	sed=pezzo("seduta",self); cor=Node3D.new(); add_child(cor); cor.visible=false; pezzo("corsa",cor)
	for o in [Vector3(-.045,.24,.14),Vector3(.045,.24,.14),Vector3(-.045,.24,-.18),Vector3(.045,.24,-.18)]: zampe.append(pezzo("zampa",cor,o))
	var l:=OmniLight3D.new(); l.light_color=Color(.55,1,.35); l.light_energy=.35; l.omni_range=1.4; l.position=Vector3(0,.45,.25); add_child(l)
func regole(dt:float):
	var P=g.P; var d:float=C.d2(position.x,position.z); t+=dt; ultima=position
	if st=="seduta" and not ferma and d<5.5 and P.st!="dead":
		st="corsa"; t=0; sed.visible=false; cor.visible=true; dir=Vector2(position.x-P.position.x,position.z-P.position.z).normalized(); g.S.npc["gatta_"+id]=1; g.sfx("v_gatta",1,-4,position); g.msg(Lingua.t("Una gatta nera ti stava guardando."))
	if st=="corsa":
		var q:Vector3=g.T.muovi(position,Vector3(dir.x,0,dir.y)*7*dt,.2); var v:=Vector2(q.x-position.x,q.z-position.z)
		if v.length()>.001: yaw=lerp_angle(yaw,atan2(v.x,v.y),1-exp(-dt*14))
		position=g.suolo(q)
		if t>1.1: sbuffo(); queue_free(); C.gatte.erase(self)
func sbuffo(): g.schegge.getta(position+Vector3.UP*.3,26,Color(.05,.04,.07),1.8,.9,-1,.07,.6,.25); g.lampi.getta(position+Vector3.UP*.3,8,Color(.8,1.8,.5),1.5,.6,0,.02)
func disegna(dt:float):
	if st=="seduta":
		if C.d2(position.x,position.z)<20: yaw=lerp_angle(yaw,atan2(g.P.position.x-position.x,g.P.position.z-position.z),1-exp(-dt*2.5))
	else:
		cor.position.y=absf(sin(t*13))*.07; cor.rotation.x=sin(t*13)*.14
		for i in 4: zampe[i].rotation.x=sin(t*13+(0.0 if i<2 else 2.4)+(i%2)*.5)*1.0
	rotation.y=yaw
