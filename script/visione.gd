class_name Visione extends Node3D
# Il sogno dentro il sogno: chi dorme nella pelle del montone nero ritrova un luogo che conosce, ma allo specchio. I dati stanno in `visioni` di gioco.json
# npc.v_<id>=1: sognata fino in fondo (si segna al risveglio, insieme al premio). Dentro non si muore e non si perdono lacrime: ci si sveglia. Ci si sveglia anche allontanandosi
const DIETRO=.45 # chi si siede sta un passo dietro il suo punto
var g; var q:Dictionary; var L:=[]; var velo:ColorRect; var finita:=false; var vuota=null; var seduto:=false; var vinta:=false; var coda:=[]
static func fatta(S,id:String)->bool: return S.npc.get("v_"+id,0)>0
static func tutte()->Array: return Terreno.gioco().visioni
static func qui(z:String)->Dictionary:
	for v in tutte(): if v.z==z: return v
	return {}
static func pronta(S,v:Dictionary)->bool: return v.get("dopo",[]).all(func(k): return fatta(S,k))
# la luce del luogo, stinta: prima quella comune a tutte le visioni, poi quella di questa
static func luce(v:Dictionary)->Dictionary:
	var o:Dictionary=Terreno.gioco().visione_luce.duplicate(true)
	for k in v.luce: if v.luce[k] is Dictionary: o[k].merge(v.luce[k],true)
	else: o[k]=v.luce[k]
	o.sogni=v.get("sogni"); return o
func crea(gioco,v:Dictionary):
	g=gioco; q=v; var c:=CanvasLayer.new(); c.layer=0; add_child(c); velo=ColorRect.new(); velo.set_anchors_preset(15); velo.mouse_filter=2; velo.material=ShaderMaterial.new(); velo.material.shader=load("res://shader/visione.gdshader"); c.add_child(velo)
func popola():
	for e in L: if is_instance_valid(e.n): e.n.queue_free()
	L=[]
	if q.has("mini"):
		var m:Dictionary=q.mini; var e:=Nemico.new(); g.add_child(e); e.mini=m; e.nasci(g,m.t,Vector3(m.x,0,m.z),m.y,false,2000); g.E.append(e)
	for p in q.get("gente",[]):
		var n:=Node3D.new(); add_child(n); var s:MeshInstance3D=g.aria._a_terra(n,[p.x-sin(p.yaw)*DIETRO*p.s,p.z-cos(p.yaw)*DIETRO*p.s,p.yaw]); s.scale=Vector3.ONE*p.s; var a:=Attore.new(); n.add_child(a); a.crea(g,p.t,p.s,"-"); a.metti(Vector3(p.x,0,p.z),p.yaw); a.an.fermo=&"Sitting_Idle"; a.set_meta("seduto",1); L.append({p=p,n=n,a=a})
# ---- cosa si puo' fare ----
func vicino(x:float,z:float)->float: return Vector2(g.P.position.x-x,g.P.position.z-z).length()
func azione():
	if finita or seduto: return null
	if vuota and vicino(vuota.x,vuota.z)<2.0: return ["Siediti",siediti]
	for e in L: if e.a and vicino(e.p.x,e.p.z)<2.2: return ["Parla con "+(e.p.n if not e.p.n.begins_with("Il ") else "il "+e.p.n.substr(3)),parla.bind(e)]
	return null
func parla(e):
	g.C.chi=e.a; g.mira=null; g.P.vis.visible=false
	g.M.dialogo({n=e.p.n,r=e.p.r,s=func(): return [["Questa sedia non è tua.",accusa.bind(e)]],resta=1})
func accusa(e):
	if not e.p.has("falsa"): g.M.dialogo({n=e.p.n,r=[e.p.no]}); return
	g.M.dialogo({n="Chi sta seduto al posto di Mena",r=["E tu che ne sai?","Mena la controra non l'ha mai dormita. Se non dorme, qui non può esserci. Ho tenuto io il posto, da quando manca. Non volevo che si vedesse la sedia vuota.","Allora siediti tu, che non dormi nemmeno tu. Ma fa' presto: chi si siede qui si sveglia."],f=svanisci.bind(e)})
func svanisci(e):
	g.lampi.getta(e.a.mid(.8),34,Color(1.5,1.6,2.0),2.2,1.0,-1.2,.035); g.sfx("bell",.7,-6); g.C.chi=null; e.a.queue_free(); e.a=null; vuota=e.p
func siediti():
	seduto=true; var P=g.P; P.set_st("rest"); P.metti(Vector3(vuota.x,0,vuota.z),vuota.yaw); P.an.fermo=&"Sitting_Idle"; P.an.azione([[0.0,&"Sitting_Enter",.1],[1.2,&"Sitting_Enter",1.28],[90.0,&"Sitting_Idle",.5]],.15); g.sfx("heal")
	g.msg("Si sta bene, al fresco. Dalla strada vera, qualcuno ti chiama: è Mena, quella giusta.",5); vinta=true; coda.append([4.6,func(): finita=true])
func caduto(e):
	if not e.mini: return
	vinta=true; coda.append([4.0,func(): g.msg(q.fine,7)]); coda.append([11.5,func(): finita=true])
# ---- ogni passo ----
func regole(dt:float):
	for c in coda.duplicate():
		c[0]-=dt
		if c[0]<=0: coda.erase(c); c[1].call()
	var P=g.P; var dx:float=P.position.x-q.x; var dz:float=P.position.z-q.zc; var d:=Vector2(dx,dz).length()
	for e in L: # le sedie fermano il passo
		var o:=vicino(e.p.x,e.p.z)
		if o<.7 and o>.01 and not seduto: P.spingi((P.position.x-e.p.x)/o*(.7-o),(P.position.z-e.p.z)/o*(.7-o))
	if P.st=="dead" or g.passo_f!=null: return
	if d>q.r:
		if g.E.any(func(e): return e.st!="dead" and e.ai=="chase"): P.spingi(-dx/d*(d-q.r),-dz/d*(d-q.r)) # chi ti sogna non ti lascia andare
		else: finita=true
	if finita: g.desta()
func disegna(dt:float):
	var u:=smoothstep(q.r-3.5,q.r,Vector2(g.P.position.x-q.x,g.P.position.z-q.zc).length()); velo.material.set_shader_parameter("bordo",u*.8); velo.material.set_shader_parameter("ora",g.now); velo.visible=g.modo!="titolo"
	for e in L: if e.a: e.a.disegna(dt,dt,1)
