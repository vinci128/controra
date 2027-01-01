extends SceneTree
# quante celle senza terreno sono normali (mare, dirupi, rocce delle segrete): se crescono si e' aperto un buco
const NOTI={peschici=650,segrete=5100,terra=145,calena=54,salento=18,monte=31,sogno=1250} # il sogno sta sospeso: attorno non c'e' niente
# senza schermo
# raggi verso il basso: sotto i piedi c'e' un pavimento all'altezza giusta, e di fianco alle vie il terreno non manca
const NO_:=["Mare","Nebbie","Focare","Aria","SoleNero","Lumi","Raggio","erba","fronde","Fronde","Erba"]
func _init(): vai()
func vai():
	await process_frame
	var v:=OS.get_environment("VARIANTE"); var L:=["terra","peschici","segrete","salento","vieste","monte","tremiti","calena","umbra","sogno","uria"] if v=="" else Array(v.split(","))
	for z in L: await zona(z)
	print("FINE"); quit()
func ok(n:String,v:bool,x=""): print("OK  " if v else "NO  ",n," ",x)
func zona(z:String):
	var T:=Terreno.di(z); T.chiusi=0; var R:=[]
	for n in [z,{segrete="cisterna",peschici="borgo"}.get(z,"")]: if n!="": var s:Node=load("res://scene/zone/%s.tscn"%n).instantiate(); root.add_child(s); R.append(s)
	for s in R:
		for m in s.find_children("*","MeshInstance3D",true,false):
			var salta:=false; var q:Node=m
			while q and q!=s:
				for k in NO_: if String(q.name).begins_with(k): salta=true
				q=q.get_parent()
			if salta or m.mesh==null or m.find_children("*","StaticBody3D",false,false).size() or String(m.name).begins_with("fino") or String(m.name).begins_with("luce"): continue
			m.create_trimesh_collision()
	await physics_frame; await physics_frame
	var sp:PhysicsDirectSpaceState3D=root.world_3d.direct_space_state; var C:={}; var p:=.6; var tot:=0
	var getta:=func(a:Vector3,b:Vector3): var q:=PhysicsRayQueryParameters3D.create(a,b); q.hit_back_faces=true; return sp.intersect_ray(q)
	var segna:=func(t:String,x:float,y:float,h): var k:=[t,int(floor(x/6)),int(floor(y/6))]; if not C.has(k): C[k]=[0,x,y,h]
	for j in int(T.h*T.p/p):
		for i in int(T.w*T.p/p):
			var x:=T.x0+(i+.5)*p; var y:=T.z0+(j+.5)*p; var d:=T.dist(x,y)
			if d<-4.0: continue
			var k:=""; var h=0.0
			if d>.35:
				var su:=false
				for c in T.celle.get(Vector2i(int(floor(x/4)),int(floor(y/4))),[]): if Vector2(x-c.x,y-c.y).length()<c.z+.35: su=true
				if su: continue
				tot+=1; var q:=T.quota(x,y); var r:Dictionary=getta.call(Vector3(x,q+1.3,y),Vector3(x,q-6,y))
				if r.is_empty(): k="VUOTO"
				else: h=r.position.y-q; k="BASSO" if h<-.35 else "ALTO" if h>.32 else ""
			elif d<-.6:
				var r:Dictionary=getta.call(Vector3(x,90,y),Vector3(x,-60,y))
				if r.is_empty(): k="FUORI"
			if k=="ALTO" and OS.has_environment("CELLE"): print("C %s %.1f %.1f %.2f"%[z,x,y,h])
			if k!="": segna.call(k,x,y,h); var c:Array=C[[k,int(floor(x/6)),int(floor(y/6))]]; c[0]+=1
			if k!="" and absf(h)>absf(C[[k,int(floor(x/6)),int(floor(y/6))]][3]): var c:Array=C[[k,int(floor(x/6)),int(floor(y/6))]]; c[1]=x; c[2]=y; c[3]=h
	var N:={}
	for k in C: N[k[0]]=N.get(k[0],0)+C[k][0]
	print("zona ",z," celle ",tot," ",N)
	ok(z+": sotto i piedi c'e' il pavimento",N.get("VUOTO",0)==0 and N.get("BASSO",0)<20,N)
	ok(z+": di fianco alle vie non mancano pezzi",N.get("FUORI",0)<=NOTI.get(z,0),N.get("FUORI",0)); ok(z+": non si attraversano ostacoli",N.get("ALTO",0)<30,N.get("ALTO",0))
	for k in C: if C[k][0]>=4: print("  %s %s n=%d x=%.1f z=%.1f h=%.2f"%[z,k[0],C[k][0],C[k][1],C[k][2],C[k][3]])
	for s in R: s.queue_free()
	await process_frame
