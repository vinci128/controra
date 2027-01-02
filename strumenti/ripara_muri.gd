extends SceneTree
# Toglie dalla griglia i punti in cui il corpo finirebbe dentro un muro, un masso, una colonna. Le scene non cambiano, cambia solo dove si cammina.
# Va rilanciato per ultimo ogni volta che si rifa' una zona (i costruttori riscrivono la griglia da capo): godot --headless --path . -s strumenti/ripara_muri.gd -- umbra tremiti
# La prova `muri` e' questo stesso script, che controlla e non scrive (CONTRORA_PROVA). Con CELLE=1 stampa ogni punto.
const NO_:=["Mare","Nebbie","Focare","Aria","SoleNero","Lumi","Raggio","erba","fronde","Fronde","Erba","Lago","Cartello","fino","luce"]
const TUTTE:=["terra","peschici","segrete","salento","vieste","monte","tremiti","calena","umbra","sogno","uria"]
const BASSO:=.55; const ALTO:=1.65 # fra il ginocchio e la testa: gradini e sassi bassi non contano
var prova:=OS.has_environment("CONTRORA_PROVA"); var sp:PhysicsDirectSpaceState3D; var T:Terreno
func _init(): vai()
func vai():
	await process_frame
	var v:=OS.get_environment("VARIANTE"); var L:Array=Array(v.split(",")) if v else Array(OS.get_cmdline_user_args())
	if L.has("segna"): # solo i numeri dei cancelli
		for z in TUTTE: if Terreno.gioco().porte.any(func(c): return c.has("segna") and Terreno.zona_di(c.z)==z): T=Terreno.di(z); segna(z); scrivi(z); print(z,": segnati i cancelli")
		quit(); return
	for z in L if L else TUTTE: await zona(z)
	if prova: print("FINE")
	quit()
func getta(a:Vector3,b:Vector3,dietro:bool)->Dictionary: var q:=PhysicsRayQueryParameters3D.create(a,b); q.hit_back_faces=dietro; return sp.intersect_ray(q)
func dentro(x:float,z:float)->float: # 0 libero, altrimenti quanto e' alto quel che c'e' (9: tutto dentro un solido)
	var q:=T.quota(x,z); var r:=getta(Vector3(x,q+ALTO,z),Vector3(x,q+BASSO,z),true)
	if r: return r.position.y-q
	if z<-800: return 0.0 # nelle segrete le pareti vecchie hanno le facce rovesciate: vale solo il raggio dall'alto
	var n:=0; var o:=Vector3(x,q+1.2,z) # dentro un solido attorno si vedono solo i rovesci delle facce
	for a in 6:
		if n+6-a<5: return 0.0
		var d:=Vector3(cos(a*PI/3),0,sin(a*PI/3))*9; var h:=getta(o,o+d,true); if h.is_empty(): continue
		var f:=getta(o,o+d,false); if f.is_empty() or f.position.distance_to(h.position)>.02: n+=1
	return 9.0 if n>=5 else 0.0
func tondo(x:float,z:float)->bool: # gia' chiuso da un ostacolo tondo di `cols`
	for c in T.celle.get(Vector2i(int(floor(x/4)),int(floor(z/4))),[]): if Vector2(x-c.x,z-c.y).length()<c.z+.35: return true
	return false
func zona(n:String):
	T=Terreno.di(n); T.chiusi=0; var R:=[]
	for k in [n,{segrete="cisterna",peschici="borgo"}.get(n,"")]: if k!="": var s:Node=load("res://scene/zone/%s.tscn"%k).instantiate(); root.add_child(s); R.append(s)
	for s in R:
		for m in s.find_children("*","MeshInstance3D",true,false):
			var salta:bool=m.mesh==null or not m.visible or m.find_children("*","StaticBody3D",false,false).size()>0; var q:Node=m
			while q and q!=s:
				for k in NO_: if String(q.name).begins_with(k): salta=true
				q=q.get_parent()
			if not salta: m.create_trimesh_collision()
	await physics_frame; await physics_frame
	sp=root.world_3d.direct_space_state
	if prova: controlla(n)
	else: ripara(n)
	for s in R: s.queue_free()
	await process_frame
func controlla(n:String):
	var C:={}; var p:=.4; var tot:=0; var male:=0
	for j in int(T.h*T.p/p): for i in int(T.w*T.p/p):
		var x:=T.x0+(i+.5)*p; var z:=T.z0+(j+.5)*p
		if T.dist(x,z)<.1 or tondo(x,z): continue
		tot+=1; var h:=dentro(x,z); if h==0: continue
		male+=1; if OS.has_environment("CELLE"): print("C %.1f %.1f %.2f"%[x,z,h])
		var c:=[int(floor(x/5)),int(floor(z/5))]; if not C.has(c): C[c]=[0,0.0,0.0,0.0]
		C[c][0]+=1; C[c][1]+=x; C[c][2]+=z; C[c][3]=maxf(C[c][3],h)
	print("OK  " if male<12 and not C.values().any(func(c): return c[0]>3) else "NO  ",n,": il corpo non entra nei muri ",male," di ",tot)
	for c in C.values(): print("  %s n=%d x=%.1f z=%.1f h=%.2f"%[n,c[0],c[1]/c[0],c[2]/c[0],c[3]])
func ripara(n:String):
	var W:=T.w; var H:=T.h; var m:=PackedByteArray(); m.resize(W*H); var fr:=[]; var nu:=0
	for j in H: for i in W:
		var x:=T.x0+i*T.p; var z:=T.z0+j*T.p
		if T.b.decode_s8((j*W+i)*4)>0 and not tondo(x,z) and dentro(x,z)>0: m[j*W+i]=1; fr.append(j*W+i)
	var fo:=CapsuleShape3D.new(); fo.radius=.24; fo.height=1.1; var q:=PhysicsShapeQueryParameters3D.new(); q.shape=fo # attorno a quei punti, anche dove sporge solo la spalla
	for giro in 3:
		var pr:=[]
		for k in fr: for e in [1,-1,W,-W]:
			var u:int=k+e; if u<0 or u>=W*H or m[u] or T.b.decode_s8(u*4)<=0: continue
			var x:=T.x0+(u%W)*T.p; var z:=T.z0+(u/W)*T.p; q.transform=Transform3D(Basis(),Vector3(x,T.quota(x,z)+1.1,z)); if sp.intersect_shape(q,1): m[u]=1; pr.append(u)
		fr=pr
	for k in W*H: nu+=m[k]
	var di_:=distanze(m,W,H,true); var de:=distanze(m,W,H,false)
	for k in W*H:
		var s:=((di_[k]-.5) if not m[k] else (.5-de[k]))*T.p; var o:=clampi(roundi(s*16),-127,127)
		if o<T.b.decode_s8(k*4): T.b.encode_s8(k*4,o)
	segna(n); scrivi(n); print(n,": chiusi ",nu," punti, %.1f metri quadri"%(nu*T.p*T.p))
# i cancelli con `segna` non nascono dai costruttori: il loro numero va scritto nella griglia qui
func segna(n:String):
	for c in Terreno.gioco().porte:
		if not c.has("segna") or Terreno.zona_di(c.z)!=n: continue
		var v:=Vector2(c.verso[0],c.verso[1]).normalized()
		for j in T.h: for i in T.w:
			var q:=Vector2(T.x0+i*T.p-c.x,T.z0+j*T.p-c.z)
			if absf(q.dot(v))<.5 and absf(q.dot(v.orthogonal()))<c.l/2+1: T.b[(j*T.w+i)*4+1]=int(c.g)
func scrivi(n:String):
	var f:=FileAccess.open("res://dati/griglia_%s.bin"%n,FileAccess.WRITE); f.store_buffer(T.b.compress(FileAccess.COMPRESSION_GZIP)); f.close()
static func distanze(m:PackedByteArray,W:int,H:int,pieni:bool)->PackedFloat32Array: # distanza in passi dal punto pieno (o vuoto) piu' vicino
	var D:=PackedFloat32Array(); D.resize(W*H)
	for i in W*H: D[i]=0.0 if (m[i]!=0)==pieni else 99.0
	for v in 2:
		for a in W*H:
			var k:=a if v==0 else W*H-1-a; var s:=1 if v==0 else -1; var i:=k%W; var j:=k/W; var d:=D[k]
			if d==0: continue
			var su:=j>0 if v==0 else j<H-1; var sx:=i>0 if v==0 else i<W-1; var dx:=i<W-1 if v==0 else i>0
			if sx: d=minf(d,D[k-s]+1)
			if su:
				d=minf(d,D[k-s*W]+1)
				if sx: d=minf(d,D[k-s*W-s]+1.4142)
				if dx: d=minf(d,D[k-s*W+s]+1.4142)
			D[k]=d
	return D
