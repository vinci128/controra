extends SceneTree
# senza schermo
# le cose importanti stanno in nodi che non si aggirano: coi cancelli chiusi, dall'ingresso al boss ogni strada passa da li'
# [zona, da, a, cosa, x, z, raggio]
func _init():
	var D=Terreno.gioco(); var su:=func(L:Array,k:String,v:String)->Vector2: var q:Dictionary=L.filter(func(e): return e[k]==v)[0]; return Vector2(q.x,q.z)
	var g:=func(id:String)->Vector2: return su.call(D.gente,"id",id)
	var m:=func(t:String)->Vector2: return su.call(D.mini,"t",t)
	var f:=func(i:int)->Vector2: return Vector2(D.focare[i].x,D.focare[i].z)
	var c=D.porte.filter(func(q): return q.id=="recinto")[0]
	for q in [["peschici",f.call(4),Vector2(0,-415),"il cancello di Mena",Vector2(c.x,c.z),c.l/2+.5],["vieste",f.call(11),Vector2(0,2226),"Cristalda",g.call("cristalda"),5.0],
		["segrete",f.call(6),Vector2(0,-1040),"il Carceriere",m.call("carceriere"),9.0],["salento",f.call(9),Vector2(0,1190),"la focara di Piazza Castello",f.call(16),9.0],["tremiti",f.call(17),f.call(23),"il castello dei Badiali",Vector2(0,3134),11.0]]:
		var T:=Terreno.di(q[0]); T.chiusi=0
		for p in D.porte: if not (p.has("mini") or p.has("npc") or p.has("boss")): T.cancello(int(p.g),true)
		print("OK  " if arriva(T,q[1],q[2],Vector2.ZERO,0) else "NO   ",q[0],": la strada c'e'"); print("NO  " if arriva(T,q[1],q[2],q[4],q[5]) else "OK  ",q[0],": non si salta ",q[3])
	# e coi cancelli a chiave chiusi non si passa proprio
	var V:=Terreno.di("vieste"); V.chiusi=0; V.cancello(14,true); print("NO  " if arriva(V,f.call(11),Vector2(0,2226),Vector2.ZERO,0) else "OK  ","senza battere Dragut non si scende alla spiaggia")
	var P:=Terreno.di("peschici"); P.chiusi=0; P.cancello(int(c.g),true); print("NO  " if arriva(P,f.call(4),Vector2(0,-415),Vector2.ZERO,0) else "OK  ","senza la chiave di Mena non si arriva dalla Figlia del Barbarossa"); print("FINE"); quit()
func arriva(T:Terreno,a:Vector2,b:Vector2,o:Vector2,r:float)->bool:
	var s:=.3; var W:=int(T.w*T.p/s); var H:=int(T.h*T.p/s); var v:=PackedByteArray(); v.resize(W*H); var st:=PackedInt32Array()
	for i in range(-8,9): for j in range(-8,9): var x:=a+Vector2(i,j)*.3; if T.dist(x.x,x.y)>.3: var k:=int((x.y-T.z0)/s)*W+int((x.x-T.x0)/s); v[k]=1; st.append(k)
	while st.size():
		var k:=st[-1]; st.remove_at(st.size()-1)
		if Vector2(T.x0+(k%W+.5)*s,T.z0+(k/W+.5)*s).distance_to(b)<2.5: return true
		for e in [1,-1,W,-W]:
			var u:int=k+e; if u<0 or u>=W*H or v[u]: continue
			v[u]=1; var x:=Vector2(T.x0+(u%W+.5)*s,T.z0+(u/W+.5)*s)
			if T.dist(x.x,x.y)>.05 and (r<=0 or x.distance_to(o)>r): st.append(u)
	return false
