class_name Pose
# Clip campionate a 30 fotogrammi al secondo, per mescolarle e deformarne il tempo a piacere
static var clip:={}
static var N:=0
static func carica(sk:Skeleton3D):
	if clip: return
	N=sk.get_bone_count(); var lib:AnimationLibrary=load("res://risorse/animazioni.res")
	for n in lib.get_animation_list():
		var a:=lib.get_animation(n); var F:=int(ceil(a.length*30))+1; var q:=[]; var p:=PackedVector3Array(); p.resize(F)
		var tr:=[]; tr.resize(N); tr.fill(-1); var pt:=-1
		for t in a.get_track_count():
			var b:=sk.find_bone(a.track_get_path(t).get_concatenated_subnames())
			if b<0: continue
			if a.track_get_type(t)==Animation.TYPE_ROTATION_3D: tr[b]=t
			elif a.track_get_type(t)==Animation.TYPE_POSITION_3D and b==1: pt=t
		for f in F:
			var r:=[]; r.resize(N); var s:=minf(f/30.0,a.length)
			for b in N: r[b]=a.rotation_track_interpolate(tr[b],s) if tr[b]>=0 and b>0 else sk.get_bone_rest(b).basis.get_rotation_quaternion()
			q.append(r); p[f]=a.position_track_interpolate(pt,s) if pt>=0 else sk.get_bone_rest(1).origin
		clip[n]={q=q,p=p,l=a.length,f=F}
static func leggi(n:StringName,t:float,out:Array)->Vector3:
	var c=clip[n]; var x:=clampf(t,0,c.l)*30.0; var i:=mini(int(x),c.f-1); var j:=mini(i+1,c.f-1); var f:=x-i; var A:Array=c.q[i]; var B:Array=c.q[j]
	for b in N: out[b]=(A[b] as Quaternion).slerp(B[b],f)
	return c.p[i].lerp(c.p[j],f)
