class_name Strummolo extends Node3D
# La trottola di legno: si avvolge lo spago, si lancia, gira da sola e lo spago la riporta in mano.
# Con lo spago avvolto poco e' "tiriteppola": va vicino, traballa e cade subito.
const RAGGIO:=1.15; const SPAGO:=11.0
var g; var st:="mano"; var t:=0.0; var piena:=true; var pos:=Vector3.ZERO; var p0:=Vector3.ZERO; var da:=Vector3.ZERO; var a:=Vector3.ZERO; var dur:=.3; var giri:=0.0; var tic:=0.0; var presi:=[]; var visti:=[]; var colpi:=0; var corpo:Node3D; var avvolto:MeshInstance3D; var fili:MultiMeshInstance3D; var ml:=-1; var ba:=-1
func crea(gioco):
	g=gioco; corpo=Node3D.new(); add_child(corpo); var m:=MeshInstance3D.new(); m.mesh=legno(); corpo.add_child(m); avvolto=MeshInstance3D.new(); avvolto.mesh=spago(); corpo.add_child(avvolto)
	fili=MultiMeshInstance3D.new(); var mm:=MultiMesh.new(); mm.transform_format=1; var c:=CylinderMesh.new(); c.top_radius=.018; c.bottom_radius=.018; c.height=1; c.radial_segments=4; c.rings=0; mm.mesh=c; mm.instance_count=14; fili.multimesh=mm
	var k:=StandardMaterial3D.new(); k.albedo_color=Geo.col(0xd9c08a); k.roughness=.9; k.emission_enabled=true; k.emission=Color(.3,.25,.15); fili.material_override=k; fili.cast_shadow=0; fili.custom_aabb=AABB(Vector3(-900,-60,-1300),Vector3(1800,200,6000)); add_child(fili); visible=false
	ml=g.P.sk.find_bone("hand_l"); ba=g.P.sk.find_bone("pelvis")
# cono di legno tornito, scanalato, con la punta di ferro; la punta sta nell'origine
static func legno()->Mesh:
	var q:=Geo.new(false,5); q.varia=.04; var L:=[Cose.R(0,.006,0x8f9498),Cose.R(.05,.016,0x8f9498),Cose.R(.055,.026,0x9a6a3c)]
	for i in 7: var y:=.07+i*.024; var r:=.034+i*.0165; L.append(Cose.R(y,r,0xc48d52)); L.append(Cose.R(y+.014,r+.010,0xd6a468)); L.append(Cose.R(y+.02,r+.004,0x7a4c28))
	L+=[Cose.R(.245,.152,0xd8a86c),Cose.R(.262,.156,0x9c2f22),Cose.R(.284,.152,0x9c2f22),Cose.R(.288,.150,0xd8a86c),Cose.R(.306,.138,0x2f6b62),Cose.R(.322,.118,0x2f6b62),Cose.R(.326,.112,0xd8a86c),Cose.R(.346,.062,0xc48d52),Cose.R(.352,.03,0xa87440),Cose.R(.385,.034,0xa87440),Cose.R(.395,.012,0xa87440)]
	q.tubo(L,14,true,true); return q.mesh(_mat())
static func spago()->Mesh:
	var q:=Geo.new(false,5); q.varia=.08; var L:=[]
	for i in 73: var u:=i/72.0; var an:=u*TAU*6; var d:=Vector3(cos(an),0,sin(an)); var r:=.04+u*.108; L.append([d*r+Vector3.UP*(.075+u*.155),Vector3.UP*.012,d*.012,Geo.col([0xe2c98f,0xc9a864,0xb8432e][i/3%3])])
	q.tubo(L,5); return q.mesh(_mat())
static func _mat()->Material: var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.55; m.emission_enabled=true; m.emission=Color(.05,.04,.03); return m
func osso(i:int,o:=Vector3.ZERO)->Vector3: var P=g.P; return P.vis.global_transform*P.sk.transform*P.sk.get_bone_global_pose(i)*o
func pronto()->bool: return st=="mano"
func bersaglio():
	var P=g.P
	if g.mira and g.mira.st!="dead" and P.dist(g.mira)<SPAGO: return g.mira
	return g.vicino(9.0,func(e,_d): return absf(Attore.ang(P.yaw,P.verso(e)))<.7)
func lancia(bene:bool):
	var P=g.P; piena=bene; presi=[]; visti=[]; colpi=0; st="vola"; t=0; tic=0; da=osso(ml); pos=da; p0=pos; var b=bersaglio(); var l:=8.0 if bene else 3.2
	var y:float=P.yaw; if b: y=P.verso(b); l=minf(l+1.0,P.dist(b))
	var q:Vector3=P.position
	for i in int(l/.2): # si ferma al muro
		var n:=q+Vector3(sin(y),0,cos(y))*.2
		if g.T.dist(n.x,n.z)<.2: break
		q=n
	a=g.suolo(q); dur=maxf(.14,P.position.distance_to(a)/17.0); g.sfx("swing",1.7); g.vibra(.08,.3)
	if not bene: g.consiglio("tiriteppola",Lingua.t("Spago corto, trottola che traballa: tieni premuto finché non è tutto avvolto."))
func strappa(): # lo spago la riporta, e chi sta in mezzo la prende
	if st!="gira" and st!="cade": return
	presi=[]; st="torna"; t=0; g.sfx("swing",1.3); g.sfx("dodge",1.4,-8); g.lampi.getta(pos+Vector3.UP*.2,12,Color(3,2.2,1),4,.4,4,.03)
func riponi(): st="mano"; t=0; visible=g.ha("strummolo")
func _tocca(r:float,dm:float,s:float,una:bool,forte:bool)->bool:
	var k:=false
	for e in g.E:
		if e.st=="dead" or e.exec or e.inv>0 or e.sotto or una and e in presi: continue
		if Vector2(e.position.x-pos.x,e.position.z-pos.z).length()>r+e.scala*.3 or absf(e.position.y-pos.y)>2.2: continue
		k=true; if una: presi.append(e)
		var lieve:bool=not forte and e in visti; visti.append(e); colpi+=1; e.ferisci(dm*g.danno()*g.ingegno()*(1.0 if piena else .5),s*(1.0 if piena else .4),false,false,lieve)
	return k
func passo(dt:float):
	if st=="mano": return
	t+=dt; var P=g.P; p0=pos; giri+=dt*(46.0 if st!="cade" else 9.0)
	if st!="torna" and (pos.distance_to(P.position)>SPAGO+3 or P.st=="dead"): riponi(); return
	match st:
		"vola":
			var u:=minf(1,t/dur); pos=da.lerp(a,u)+Vector3.UP*sin(u*PI)*.5
			if _tocca(.75,14.0,17.0,true,true): g.fermo(.05); g.scuoti(.12); g.sfx("hit",1.25); u=1.0; a=g.suolo(pos) if g.T.dentro(pos.x,pos.z) else a
			if u>=1: pos=a; p0=pos if pos.distance_to(p0)>2 else p0; st="gira"; t=0; g.sfx("block",1.5,-6,pos); g.polvere(pos,8,.8)
		"gira":
			var fine:=4.6 if piena else 1.1; tic-=dt; var b=null; var bd:=4.5 if piena else 0.0
			for e in g.E:
				if e.st=="dead" or e.sotto: continue
				var d:=Vector2(e.position.x-pos.x,e.position.z-pos.z).length(); if d<bd: bd=d; b=e
			var m:=Vector3(cos(t*2.3),0,sin(t*2.3))*.35
			if b and bd>.5: m+=Vector3(b.position.x-pos.x,0,b.position.z-pos.z).normalized()*1.9
			var q:Vector3=g.T.muovi(pos,m*dt,.25); pos=Vector3(q.x,g.T.quota(q.x,q.z),q.z)
			if tic<=0: tic=.42; g.sfx("grind",2.1,-19,pos); if _tocca(RAGGIO,3.4,4.5,false,false): g.sfx("hit",1.6,-9,pos)
			if randf()<.35: g.lampi.getta(pos+Vector3.UP*.05,1,Color(2.6,1.7,.7),2.4,.3,3,.02)
			if t>fine: st="cade"; t=0; g.sfx("step",1.6,-4,pos)
		"cade": if t>.7: st="torna"; t=0; presi=g.E.duplicate()
		"torna":
			var h:=osso(ml); var d:=h-pos; var l:=d.length(); var v:=minf(l,dt*(15.0+t*30)); pos+=d/maxf(l,.01)*v
			if _tocca(.95,15.0,16.0,true,true): g.fermo(.04); g.sfx("hit",1.2)
			if l<.45 or t>1.5: riponi(); g.sfx("step",1.9,-6)
func disegna(f:float):
	var P=g.P; visible=P.vis.visible and g.S!=null and g.ha("strummolo") and g.modo!="titolo"
	if not visible: return
	var q:=p0.lerp(pos,f); var B:=Basis(); var s:=1.0; avvolto.visible=st=="mano" or st=="vola" and t<dur*.35
	if st=="mano":
		if P.st=="fila" or P.st=="lancia": q=osso(ml,Vector3(0,.09,.02)); B=Basis(Vector3.UP,P.yv)*Basis(Vector3.RIGHT,.5); s=.8; avvolto.scale=Vector3.ONE*clampf(P.t/.6,.05,1) if P.st=="fila" else Vector3.ONE
		else: var w:Vector3=Basis(Vector3.UP,P.yv)*Vector3(.2,-.12,.1); q=osso(ba)+w; B=Basis(Vector3.UP,P.yv)*Basis(Vector3.BACK,2.75); s=.62; avvolto.scale=Vector3.ONE; q-=B*Vector3(0,.3,0)*s
	else:
		s=1.6; var o:=.05 if piena else .28
		if st=="gira": o+=.3*smoothstep(3.4,4.6,t) if piena else .25*t
		if st=="cade": o=lerpf(.35,1.35,smoothstep(0,.35,t))
		if st=="vola" or st=="torna": o=.4
		B=Basis(Vector3.UP,g.now*(3.0 if st=="gira" else 1.0))*Basis(Vector3.BACK,o)*Basis(Vector3.UP,giri)
	corpo.global_transform=Transform3D(B.scaled(Vector3.ONE*s),q); _filo(q+B*Vector3(0,.16,0)*s)
func _filo(q:Vector3): # dalla mano alla trottola: teso in volo, in terra quando gira
	var on:bool=st!="mano" or g.P.st=="fila"; fili.visible=on
	if not on: return
	var n:=fili.multimesh.instance_count; var h:=osso(ml) if st!="mano" else osso(im()); var ca:=(.05 if st in ["vola","torna","mano"] else 1.0); var pr:=h
	for i in n:
		var u:=(i+1.0)/n; var x:=h.lerp(q,u); x.y-=sin(u*PI)*ca*.9; x+=Vector3(sin(u*9+g.now*3),0,cos(u*7+g.now*2))*.12*sin(u*PI)*ca
		if ca>.5: x.y=maxf(x.y,g.T.quota(x.x,x.z)+.03) if g.T.dentro(x.x,x.z) else x.y
		var d:=x-pr; var l:=maxf(d.length(),.001); var y:=d/l; var r:=y.cross(Vector3.RIGHT if absf(y.x)<.9 else Vector3.UP).normalized(); fili.multimesh.set_instance_transform(i,Transform3D(Basis(r,y*l,r.cross(y)),(x+pr)/2)); pr=x
func im()->int: return g.P.im
