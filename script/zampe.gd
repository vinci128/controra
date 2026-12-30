class_name Zampe extends Node3D
# Le sei zampe di ragno della Tarantata: ogni piede cerca il suo posto a terra e ci cammina
var e; var L:=[]; var osso:=0; var cr:=0.0
const A:=1.35; const B:=1.95
func prepara(n):
	e=n; top_level=true; global_transform=Transform3D.IDENTITY; osso=e.sk.find_bone("spine_03"); var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.45
	for i in 6:
		var F:=Geo.new(false,i); F.varia=.08; F.tubo([[Vector3(0,0,0),Vector3(.09,0,0),Vector3(0,0,.09),Geo.col(0x7d1a17)],[Vector3(0,.12,0),Vector3(.07,0,0),Vector3(0,0,.07),Geo.col(0x2a1015)],[Vector3(0,.8,0),Vector3(.055,0,0),Vector3(0,0,.055),Geo.col(0x2a1015)],[Vector3(0,1,0),Vector3(.08,0,0),Vector3(0,0,.08),Geo.col(0x7d1a17)]].map(func(q): return [q[0],q[2],q[1],q[3]]),6)
		var C:=Geo.new(false,i+9); C.varia=.08; C.tubo([[Vector3(0,0,0),Vector3(.075,0,0),Vector3(0,0,.075),Geo.col(0x7d1a17)],[Vector3(0,.3,0),Vector3(.05,0,0),Vector3(0,0,.05),Geo.col(0x33141a)],[Vector3(0,1,0),Vector3(.004,0,0),Vector3(0,0,.004),Geo.col(0x120a0c)]].map(func(q): return [q[0],q[2],q[1],q[3]]),6)
		var a:=MeshInstance3D.new(); a.mesh=F.mesh(m); add_child(a); var b:=MeshInstance3D.new(); b.mesh=C.mesh(m); add_child(b); L.append({a=a,b=b,s=1.0 if i%2 else -1.0,i=i/2,p=casa(1.0 if i%2 else -1.0,i/2),da=Vector3.ZERO,t=1.0,al=0.0})
func casa(s:float,i:int,k:=1.0)->Vector3: var q:Vector3=e.position+Vector3(s*(1.55-.15*absi(i-1))*k,0,(1.35-i*1.3)*k+.1).rotated(Vector3.UP,e.yaw); q.y=e.g.T.quota(q.x,q.z); return q
static func osso_fra(m:MeshInstance3D,p:Vector3,q:Vector3):
	var y:=q-p; var l:=y.length(); y/=maxf(l,.001); var x:=y.cross(Vector3.FORWARD if absf(y.z)<.9 else Vector3.RIGHT).normalized(); m.global_transform=Transform3D(Basis(x,y*l,x.cross(y)),p)
func passo(dt:float):
	visible=e.vis.visible; cr=minf(1,cr+dt*1.6); var T:Transform3D=e.sk.global_transform*e.sk.get_bone_global_pose(osso); var att:=0.0; var giu:=false
	if e.st=="atk" and e.a.has("legs"):
		for h in e.a.hits:
			if e.t>h.t-.5 and e.t<h.t-.06: att=smoothstep(h.t-.5,h.t-.2,e.t)
			if e.t>=h.t-.06 and e.t<h.t+.18: giu=true
	for z in L:
		var c:=casa(z.s,z.i,1.45 if giu else 1.0)
		if att>0 or giu: z.t=1.0; var su:Vector3=c+(Vector3.UP*2.6-Vector3(sin(e.yaw),0,cos(e.yaw))*.3)*att; z.p=z.p.lerp(su,1-exp(-dt*(34.0 if giu else 16.0)))
		elif z.t<1:
			z.t=minf(1,z.t+dt*7); z.p=z.da.lerp(c,z.t)+Vector3.UP*sin(z.t*PI)*.45
		elif z.p.distance_to(c)>.5+.12*((int(z.i)+(1 if z.s>0 else 0))%2)*3: z.da=z.p; z.t=0.0
		var o:Vector3=T.origin+Vector3(z.s*.12,-.05,-.12+.06*z.i).rotated(Vector3.UP,e.yaw)*e.scala; var f:Vector3=o.lerp(z.p,cr); var v:=f-o; var l:=clampf(v.length(),.05,(A+B)*.98); var n:=v.normalized(); var x:=clampf((A*A-B*B+l*l)/(2*l),-A,A); var h:=sqrt(maxf(0,A*A-x*x)); var su2:=(Vector3.UP-n*n.y); su2=su2.normalized() if su2.length()>.05 else Vector3(sin(e.yaw),0,cos(e.yaw))
		var gi:=o+n*x*cr+su2*h*cr; osso_fra(z.a,o,gi); osso_fra(z.b,gi,o+n*l)
