class_name Schegge extends MultiMeshInstance3D
# Schegge e scintille low poly
const N:=360
var L:=[]; var i0:=0
func _init(luce:bool):
	var g:=Geo.new(); g.sasso(Transform3D(Basis(),Vector3.ZERO),Color.WHITE,0,.3,2); var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true
	if luce: m.shading_mode=0; m.disable_fog=true
	else: m.roughness=1
	multimesh=MultiMesh.new(); multimesh.transform_format=1; multimesh.use_colors=true; multimesh.mesh=g.mesh(m); multimesh.instance_count=N; cast_shadow=0; custom_aabb=AABB(Vector3(-500,-50,-500),Vector3(1000,200,1000))
	for i in N: L.append(null); multimesh.set_instance_transform(i,Transform3D(Basis().scaled(Vector3.ZERO),Vector3.ZERO))
func getta(p:Vector3,n:int,c:Color,v:=4.5,vita:=.5,g:=9.0,s:=.05,su:=.35,largo:=.12):
	for i in n:
		var d:=Vector3(randf_range(-1,1),randf_range(-1+su*2,1+su),randf_range(-1,1)).normalized(); var k:=randf_range(.75,1.2)
		L[i0]=[p+d*largo*randf()*2,d*v*randf_range(.3,1),0.0,vita*randf_range(.6,1.3),g,s*randf_range(.5,1.5),Basis.from_euler(Vector3(randf()*6,randf()*6,0)),randf_range(3,14)]; multimesh.set_instance_color(i0,Color(c.r*k,c.g*k,c.b*k)); i0=(i0+1)%N
func passo(dt:float):
	for i in N:
		var a=L[i]
		if a==null: continue
		a[2]+=dt; var u:float=a[2]/a[3]
		if u>=1: L[i]=null; multimesh.set_instance_transform(i,Transform3D(Basis().scaled(Vector3.ZERO),Vector3.ZERO)); continue
		a[1].y-=a[4]*dt; a[1]*=exp(-dt*1.8); a[0]+=a[1]*dt; a[6]=a[6].rotated(Vector3(.6,.8,0),a[7]*dt)
		multimesh.set_instance_transform(i,Transform3D(a[6].scaled(Vector3.ONE*a[5]*(1-u*u)),a[0]))
