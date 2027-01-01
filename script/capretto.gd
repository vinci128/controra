class_name Capretto extends Node3D
# Il capretto coi fiocchi azzurri: cammina dietro a chi gioca, e parla (la telecamera dei dialoghi lo tratta come una persona)
var g; var C; var corpo:Node3D; var zampe:=[]; var testa:Node3D; var coda:Node3D; var scala:=.5; var yaw:=0.0; var passo:=0.0; var vel:=0.0; var fermo_:=false
func crea(c,x:float,z:float,y:float):
	C=c; g=c.g; set_meta("seduto",true); corpo=Node3D.new(); add_child(corpo); position=Vector3(x,g.T.quota(x,z),z); yaw=y; rotation.y=y
	var o:=Geo.new(false,4); o.varia=.05; var B:=Geo.col(0xe8dcc4); var M:=Geo.col(0xb08a62); var N:=Geo.col(0x3a2c26); var F:=Geo.col(0x5aa6d8)
	o.tubo([[Vector3(0,.5,-.3),Vector3(.09,0,0),Vector3(0,.1,0),B],[Vector3(0,.51,-.2),Vector3(.135,0,0),Vector3(0,.145,0),B],[Vector3(0,.5,.05),Vector3(.13,0,0),Vector3(0,.14,0),M],[Vector3(0,.53,.22),Vector3(.115,0,0),Vector3(0,.135,0),B],[Vector3(0,.6,.3),Vector3(.07,0,0),Vector3(0,.09,0),B]],9)
	o.tubo([[Vector3(0,.58,.25),Vector3(.072,0,0),Vector3(0,.04,.07),B],[Vector3(0,.72,.34),Vector3(.056,0,0),Vector3(0,.03,.055),B]],8); _fiocco(o,Vector3(0,.66,.385),F,1.0); _pezzo(corpo,o)
	for q in [[-.075,.2],[.075,.2],[-.075,-.2],[.075,-.2]]:
		var n:=Node3D.new(); n.position=Vector3(q[0],.44,q[1]); corpo.add_child(n); var ga:=Geo.new(false,2); ga.tubo([[Vector3(0,.03,0),Vector3(.042,0,0),Vector3(0,0,.05),B],[Vector3(0,-.2,.01),Vector3(.024,0,0),Vector3(0,0,.026),M],[Vector3(0,-.38,0),Vector3(.02,0,0),Vector3(0,0,.022),B],[Vector3(0,-.44,.008),Vector3(.026,0,0),Vector3(0,0,.032),N]],6); _pezzo(n,ga); zampe.append(n)
	testa=Node3D.new(); testa.position=Vector3(0,.76,.36); corpo.add_child(testa); var t:=Geo.new(false,3); t.tubo([[Vector3(0,.03,-.05),Vector3(.06,0,0),Vector3(0,.065,0),B],[Vector3(0,.02,.05),Vector3(.062,0,0),Vector3(0,.062,0),B],[Vector3(0,-.02,.15),Vector3(.038,0,0),Vector3(0,.038,0),B],[Vector3(0,-.032,.19),Vector3(.026,0,0),Vector3(0,.024,0),M]],8)
	for s in [-1,1]:
		t.tubo([[Vector3(s*.055,.05,-.02),Vector3(0,.022,0),Vector3(.0,0,.02),M],[Vector3(s*.13,.02,-.03),Vector3(0,.03,0),Vector3(0,0,.01),M],[Vector3(s*.18,-.025,-.03),Vector3(0,.008,0),Vector3(0,0,.004),M]],5)
		t.tubo([[Vector3(s*.026,.08,-.02),Vector3(.014,0,0),Vector3(0,0,.014),N],[Vector3(s*.034,.13,-.05),Vector3(.009,0,0),Vector3(0,0,.009),N],[Vector3(s*.036,.16,-.09),Vector3(.002,0,0),Vector3(0,0,.002),N]],5)
		t.sasso(Transform3D(Basis().scaled(Vector3(.011,.015,.017)),Vector3(s*.056,.035,.06)),N,1,0); _fiocco(t,Vector3(s*.06,.085,-.0),F,.55)
	t.cono(Transform3D(Basis(Vector3.RIGHT,PI),Vector3(0,-.055,.15)),.016,.0,.07,B,5); _pezzo(testa,t)
	coda=Node3D.new(); coda.position=Vector3(0,.58,-.33); corpo.add_child(coda); var u:=Geo.new(false,2); u.sasso(Transform3D(Basis(Vector3.RIGHT,.6).scaled_local(Vector3(.03,.07,.03)),Vector3(0,.05,-.01)),B,1,.1); _pezzo(coda,u)
func _pezzo(n:Node3D,o:Geo): var m:=MeshInstance3D.new(); m.mesh=o.mesh(C._mat(.08)); n.add_child(m)
func _fiocco(o:Geo,p:Vector3,k:Color,s:float):
	for e in [-1,1]: o.sasso(Transform3D(Basis(Vector3.BACK,e*.35).scaled_local(Vector3(.055,.032,.016)*s),p+Vector3(e*.05*s,.008*s,0)),k,1,.05,1); o.tubo([[p,Vector3(.012*s,0,0),Vector3(0,0,.005*s),k],[p+Vector3(e*.045*s,-.12*s,.01),Vector3(.018*s,0,0),Vector3(0,0,.003*s),k.darkened(.15)]],4)
	o.sasso(Transform3D(Basis().scaled(Vector3.ONE*.017*s),p),k.darkened(.2),0,0)
func verso(o)->float: return atan2(o.position.x-position.x,o.position.z-position.z)
func lontano(o)->float: return Vector2(o.position.x-position.x,o.position.z-position.z).length()
func bela(p:=1.5): g.sfx("v_gatta",p,-6,position)
func segui(dt:float,meta:Vector3,vicino:float): # un passo dietro; se resta indietro ricompare vicino
	var v:=Vector2(meta.x-position.x,meta.z-position.z); var d:=v.length()
	if d>16: position=Vector3(meta.x,g.T.quota(meta.x,meta.z),meta.z); vel=0; return
	var w:=clampf((d-vicino)*2.6,0,7.5) if d>vicino else 0.0; vel=move_toward(vel,w,dt*18)
	if vel>.05: yaw=lerp_angle(yaw,atan2(v.x,v.y),1-exp(-dt*9)); position=g.T.muovi(position,Vector3(sin(yaw),0,cos(yaw))*vel*dt,.25); position.y=g.T.quota(position.x,position.z)
func disegna(dt:float,guarda=null):
	if guarda and vel<.1: yaw=lerp_angle(yaw,verso(guarda),1-exp(-dt*3))
	rotation.y=yaw; passo+=dt*(3+vel*3.2); var a:=minf(vel*.16,.75)
	for i in 4: zampe[i].rotation.x=sin(passo+(PI if i in [1,2] else 0.0))*a
	corpo.position.y=absf(sin(passo))*.05*a; testa.rotation.x=sin(passo*.5)*.07+(.16 if vel>.1 else 0.0); coda.rotation.z=sin(g.now*9)*.35
