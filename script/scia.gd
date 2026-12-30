class_name Scia extends MeshInstance3D
# Nastro luminoso dietro la lama
var h:=[]; var im:=ArrayMesh.new(); var col:=Color(.8,.92,1.2); var vita:=.17
func _init():
	top_level=true; mesh=im; cast_shadow=0; custom_aabb=AABB(Vector3(-500,-50,-500),Vector3(1000,200,1000)); var m:=StandardMaterial3D.new(); m.shading_mode=0; m.vertex_color_use_as_albedo=true; m.transparency=1; m.blend_mode=1; m.cull_mode=2; m.no_depth_test=false; m.disable_fog=true; material_override=m
func passo(t:float,on:bool,a:Vector3,b:Vector3):
	if on: h.push_front([t,a,b])
	while h and t-h[-1][0]>vita: h.pop_back()
	im.clear_surfaces()
	if h.size()<2: return
	var v:=PackedVector3Array(); var c:=PackedColorArray(); var n:=h.size()
	for i in n-1:
		var p=h[maxi(i-1,0)]; var q=h[i]; var r=h[i+1]; var s=h[mini(i+2,n-1)]
		for k in 3:
			if k==2 and i<n-2: break
			var u:=k/2.0; var e:=pow(clampf(1-(t-lerpf(q[0],r[0],u))/vita,0,1),1.6)
			v.append((q[1] as Vector3).cubic_interpolate(r[1],p[1],s[1],u)); v.append((q[2] as Vector3).cubic_interpolate(r[2],p[2],s[2],u)); c.append(Color(0,0,0,1)); c.append(Color(col.r*e,col.g*e,col.b*e,1))
	var A:=[]; A.resize(Mesh.ARRAY_MAX); A[0]=v; A[Mesh.ARRAY_COLOR]=c; im.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP,A)
