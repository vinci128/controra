class_name Mantello extends MeshInstance3D
# Stoffa a masse e fili: cade, sventola col vento, non entra nel corpo
const X:=8; const Y:=9; const L:=.112
var p:=PackedVector3Array(); var o:=PackedVector3Array(); var sk:Skeleton3D; var osso:int; var cap:=[]; var ini:=false; var im:=ArrayMesh.new(); var mat:StandardMaterial3D
func prepara(s:Skeleton3D):
	sk=s; osso=s.find_bone("spine_03"); p.resize(X*Y); o.resize(X*Y); top_level=true; mesh=im; global_transform=Transform3D.IDENTITY
	for c in [["spine_03","pelvis",.17],["thigh_l","calf_l",.105],["thigh_r","calf_r",.105],["calf_l","foot_l",.09],["calf_r","foot_r",.09]]: cap.append([s.find_bone(c[0]),s.find_bone(c[1]),c[2]])
	mat=StandardMaterial3D.new(); mat.vertex_color_use_as_albedo=true; mat.cull_mode=BaseMaterial3D.CULL_DISABLED; mat.roughness=.9; mat.backlight_enabled=true; mat.backlight=Color(.35,.05,.03)
var A:=Geo.col(0x8e1f1c); var B:=Geo.col(0x6d1517); var righe:=false
func veste(S):
	var m:String=S.eq.manto; visible=m!="nessuno"; righe=m=="penne"; var ti:=Geo.col(Corpo.TINTE[S.asp.tinta])
	var q:Array={rosso=[ti.darkened(.12),ti.darkened(.34)],nero=[Geo.col(0x2c2830),Geo.col(0x1c191f)],pelle=[Geo.col(0x8f6238),Geo.col(0xb49a72)],vela=[Geo.col(0xe4d8bc),Geo.col(0xc9b78f)],penne=[Geo.col(0xe4e1d8),Geo.col(0x4c4a48)]}.get(m,[ti,ti]); A=q[0]; B=q[1]; mat.backlight=A*.7
func attacco(i:int)->Vector3:
	var u:=i/(X-1.0)*2-1; return sk.global_transform*(sk.get_bone_global_pose(osso)*sk.get_bone_global_rest(osso).affine_inverse()*Vector3(u*.2,1.478-.04*absf(u),-.05-.115*sqrt(maxf(0,1-u*u*.93))))
func passo(dt:float,vento:Vector3):
	dt=minf(dt,.033); var base:=sk.global_transform; var dietro:=-base.basis.z.normalized()
	if not ini or (attacco(3)-p[3]).length()>1.5:
		for i in X:
			for j in Y: p[j*X+i]=attacco(i)+Vector3.DOWN*j*L+dietro*j*.02+base.basis.x*(i/(X-1.0)-.5)*j*.06; o[j*X+i]=p[j*X+i]
		ini=true
	var suolo:=base.origin.y+.05
	for k in range(X,X*Y):
		var q:=p[k]; var ve:=(q-o[k])*.965; if ve.length()>.35: ve=ve.normalized()*.35
		o[k]=q; p[k]=q+ve+(Vector3.DOWN*13.0+vento*(1.0+.6*sin(q.x*3+q.y*4+Time.get_ticks_msec()*.004)))*dt*dt
	for i in X: p[i]=attacco(i); o[i]=p[i]
	var C:=[]
	for c in cap: C.append([base*sk.get_bone_global_pose(c[0]).origin,base*sk.get_bone_global_pose(c[1]).origin,c[2]])
	for it in 4:
		for j in Y:
			var lx:=.06+j*.0085
			for i in X:
				var k:=j*X+i
				if i<X-1: _filo(k,k+1,lx,j==0,j==0)
				if j<Y-1: _filo(k,k+X,L,j==0,false)
		for k in range(X,X*Y):
			var q:=p[k]
			for c in C:
				var d:Vector3=c[1]-c[0]; var t:=clampf((q-c[0]).dot(d)/d.length_squared(),0,1); var m:Vector3=c[0]+d*t; var e:=q-m; var l:=e.length()
				if l<c[2]: q=m+(e/l if l>.001 else dietro)*c[2]
			q.y=maxf(q.y,suolo); p[k]=q
	_disegna()
func _filo(a:int,b:int,l:float,fa:bool,fb:bool):
	var d:=p[b]-p[a]; var m:=d.length(); if m<1e-5: return
	var c:=d*(1-l/m)
	if fa and fb: return
	elif fa: p[b]-=c
	else: p[a]+=c*.5; p[b]-=c*.5
func _disegna():
	var v:=PackedVector3Array(); var n:=PackedVector3Array(); var c:=PackedColorArray()
	for j in Y-1:
		for i in X-1:
			var k:=j*X+i
			for t in ([[k,k+1,k+X],[k+1,k+X+1,k+X]] if (i+j)%2 else [[k,k+1,k+X+1],[k,k+X+1,k+X]]):
				var m:=(p[t[2]]-p[t[0]]).cross(p[t[1]]-p[t[0]]).normalized()
				for q in t: v.append(p[q]); n.append(-m); c.append(B if j>=Y-2 or righe and (j>=Y-4 and (i+j)%2 or i in [0,X-2]) else A)
	var a:=[]; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX]=v; a[Mesh.ARRAY_NORMAL]=n; a[Mesh.ARRAY_COLOR]=c
	im.clear_surfaces(); im.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a); im.surface_set_material(0,mat)
