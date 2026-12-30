extends SceneTree
# Costruisce la spiaggia del Pizzomunno e la salva in scene/spiaggia.tscn, da aprire e modificare nell'editor.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video, senza --headless): godot --path . -s strumenti/costruisci_spiaggia.gd
var rng:=RandomNumberGenerator.new(); var no:=FastNoiseLite.new(); var no2:=FastNoiseLite.new()
const V:=[[-6,-20,3.4,4.2],[-5,-10,2.3,5.0],[0,6,1.55,6.6],[0,19,1.35,4.0],[0,36,1.25,14.6]]
const T:=[[0,1],[1,2],[2,3],[3,4]]
func c(h:int)->Color: return Geo.col(h)
func via(x:float,z:float)->Array: # [distanza dal bordo (negativa dentro), quota]
	var d:=1e9; var q:=0.0; var tw:=0.0
	for t in T:
		var a=V[t[0]]; var b=V[t[1]]; var A:=Vector2(a[0],a[1]); var B:=Vector2(b[0],b[1]); var P:=Vector2(x,z)
		var u:=clampf((P-A).dot(B-A)/(B-A).length_squared(),0,1); var l:=(P-A.lerp(B,u)).length()
		var larg:=minf(a[3],b[3]) if b[3]>10 else lerpf(a[3],b[3],u); d=minf(d,l-larg); var w:=1.0/pow(maxf(l,.3),3); q+=lerpf(a[2],b[2],u)*w; tw+=w
	var e=V[4]; d=minf(d,Vector2(x-e[0],z-e[1]).length()-e[3]); return [d,q/tw]
func riva(x:float,z:float)->float: return minf(minf(19.5+sin(z*.13)*1.6-x,(58.0+sin(x*.17)*1.8-z)),x+75) # metri dalla linea del mare
func quota(x:float,z:float)->float:
	var v:=via(x,z); var r:=riva(x,z); var f:=smoothstep(.5,8.0,v[0]); var h:float=v[1]+no.get_noise_2d(x*2.2,z*2.2)*(.10+.5*f)+f*.35
	h+=smoothstep(-13.0,-30.0,x)*4.0*smoothstep(1,9,v[0]); h+=smoothstep(-22.0,-40.0,z)*7.0
	h=lerpf(-3.2,h,smoothstep(-13.0,7.0,r)); return h
func salva(m:Mesh,n:String)->Mesh:
	ResourceSaver.save(m,"res://risorse/%s.res"%n,ResourceSaver.FLAG_COMPRESS); return load("res://risorse/%s.res"%n)
func nodo(p:Node,n:Node,nome:String)->Node: n.name=nome; p.add_child(n); return n
func solido(p:Node3D,m:Mesh,nome:String,mat:Material,col:=true)->MeshInstance3D:
	var mi:=MeshInstance3D.new(); mi.mesh=salva(m,nome.to_snake_case()); mi.material_override=mat; nodo(p,mi,nome)
	if col:
		var b:=StaticBody3D.new(); nodo(mi,b,"Corpo"); var s:=CollisionShape3D.new(); s.shape=m.create_trimesh_shape(); nodo(b,s,"Forma")
	return mi
func _init():
	rng.seed=7; no.seed=3; no.frequency=.05; no.fractal_octaves=4; no2.seed=11; no2.frequency=.11; no2.fractal_octaves=3
	DirAccess.make_dir_recursive_absolute("res://materiali")
	var R:=Node3D.new(); R.name="Spiaggia"
	# materiali
	var tex:=func(fr,norm,forza): 
		var t:=NoiseTexture2D.new(); t.width=512; t.height=512; t.seamless=true; t.generate_mipmaps=true; t.as_normal_map=norm; t.bump_strength=forza; var q:=FastNoiseLite.new(); q.frequency=fr; q.fractal_octaves=5; q.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH; t.noise=q; return t
	for n in [["grana",.012,false,1.0],["rilievo",.018,true,7.0],["onde",.016,true,6.0]]: ResourceSaver.save(tex.call(n[1],n[2],n[3]),"res://risorse/%s.tres"%n[0])
	var mt:=func(nome,sab,sc,fo):
		var m:=ShaderMaterial.new(); m.shader=load("res://shader/terra.gdshader"); m.set_shader_parameter("grana",load("res://risorse/grana.tres")); m.set_shader_parameter("rilievo",load("res://risorse/rilievo.tres")); m.set_shader_parameter("sabbia",sab); m.set_shader_parameter("scala",sc); m.set_shader_parameter("forza",fo); ResourceSaver.save(m,"res://materiali/%s.tres"%nome); return load("res://materiali/%s.tres"%nome)
	var SAB:Material=mt.call("sabbia",1.0,.22,.45); var ROC:Material=mt.call("roccia",0.0,.13,.95); var CAL:Material=mt.call("calce",0.0,.3,.35)
	# --- sabbia
	var g:=Geo.new(); g.varia=.035; var S:=1.15; var nx:=105; var nz:=92; var P:=[]
	var fr:=RandomNumberGenerator.new(); fr.seed=5
	for j in nz+1:
		var r:=[]
		for i in nx+1:
			var x:=-78.0+i*S+(fr.randf_range(-.3,.3) if i%nx else 0.0); var z:=-36.0+j*S+fr.randf_range(-.3,.3); r.append(Vector3(x,quota(x,z),z))
		P.append(r)
	for j in nz:
		for i in nx:
			var a:Vector3=P[j][i]; var b:Vector3=P[j][i+1]; var d:Vector3=P[j+1][i]; var e:Vector3=P[j+1][i+1]
			for t in ([[a,b,d],[b,e,d]] if (i+j)%2 else [[a,b,e],[a,e,d]]):
				var m:Vector3=(t[0]+t[1]+t[2])/3; var k:=c([0xc4ad88,0xbba27c,0xcab592,0xb39a74][rng.randi()%4]); var v:=via(m.x,m.z)
				if v[0]>2: k=k.lerp(c(0x8f8455),smoothstep(2,9,v[0])*clampf(.35+no2.get_noise_2d(m.x*2,m.z*2)*1.6,0,.8))
				g.tri(t[0],t[1],t[2],k)
	solido(R,g.mesh(),"Sabbia",SAB)
	# --- falesia bianca a strati, attorno alla spiaggia
	var L:=[Vector2(27,-39),Vector2(17,-32),Vector2(6,-29),Vector2(-3,-32),Vector2(-14,-29),Vector2(-22,-18),Vector2(-27,-4),Vector2(-26,10),Vector2(-31,24),Vector2(-30,38),Vector2(-37,52),Vector2(-49,62),Vector2(-64,69),Vector2(-82,70),Vector2(-104,60),Vector2(-128,44)]
	var cur:=Curve2D.new()
	for i in L.size():
		var ta:Vector2=(L[mini(i+1,L.size()-1)]-L[maxi(i-1,0)])*.17; cur.add_point(L[i],-ta,ta)
	g=Geo.new(); g.varia=.05; var lun:=cur.get_baked_length(); var col:=[]; var NY:=17; var s:=0.0; var orli:=[]
	while s<lun:
		var p:=cur.sample_baked(s); var q:=cur.sample_baked(minf(s+.5,lun)); var dir:=(q-p).normalized(); var fu:=Vector2(dir.y,-dir.x) # verso la spiaggia
		var al:=20.0+no.get_noise_2d(p.x*1.4,p.y*1.4)*7+(3 if s<45 else 0); var r:=[]
		for y in NY+1:
			var u:=float(y)/NY; var h:=lerpf(-2.5,al,u); var st:=fposmod(h*.42+no2.get_noise_2d(p.x*.5,p.y*.5)*1.2,1.0)
			var o:=no2.get_noise_3d(p.x*1.1,h*1.5,p.y*1.1)*3.4+no.get_noise_3d(p.x*5,h*4,p.y*5)*1.5+(.85 if st<.45 else 0.0)-u*u*4.2+2.6*pow(1-u,3)-1.8*smoothstep(.0,.13,u)*smoothstep(.3,.16,u)
			r.append(Vector3(p.x+fu.x*o,h+no2.get_noise_2d(p.x*3+h,p.y*3)*.45,p.y+fu.y*o))
		for e in [2.5,8.0,20.0,46.0]: r.append(Vector3(p.x-fu.x*(4.2+e),al+.5+no.get_noise_2d((p.x-fu.x*e)*2,(p.y-fu.y*e)*2)*2.2+e*.05,p.y-fu.y*(4.2+e)))
		col.append(r); orli.append([Vector3(p.x-fu.x*5.5,al,p.y-fu.y*5.5),fu,s]); s+=1.7 if s<150 else 3.4
	for i in col.size()-1:
		for y in col[0].size()-1:
			var a:Vector3=col[i][y]; var b:Vector3=col[i+1][y]; var d:Vector3=col[i][y+1]; var e:Vector3=col[i+1][y+1]
			for t in ([[a,b,d],[b,e,d]] if (i+y)%2 else [[a,e,d],[a,b,e]]):
				var nn:Vector3=(t[2]-t[0]).cross(t[1]-t[0]).normalized(); var h:float=(t[0].y+t[1].y+t[2].y)/3; var k:=c([0xe8dfca,0xdccfb2,0xe2d6bd,0xd2c3a2][int(fposmod(h*.42,1.0)*4)%4])
				if y>=NY: k=c([0x77754a,0x6b6c44,0x8a8355][rng.randi()%3])
				elif nn.y>.55 and h>5: k=k.lerp(c(0x7d7b4c),.55)
				g.tri(t[0],t[1],t[2],k)
	solido(R,g.mesh(),"Falesia",ROC)
	# --- il Pizzomunno
	g=Geo.new(false,4); g.varia=.045; var A:=[]; var lati:=15; var nr:=25; var sg:=[]
	for i in lati: sg.append(rng.randf_range(-.12,.12))
	for j in nr:
		var u:=float(j)/(nr-1); var y:=-2.6+u*29.0; var rr:=lerpf(6.2,4.4,smoothstep(0,.12,u))*(1-.18*smoothstep(.15,.65,u))*sqrt(maxf(.0,1-pow(maxf(0,u-.5)/.5,3.2)*.96)); var r:=[]
		var gr:=.32 if fposmod(y*.36,1.0)<.4 else 0.0
		for i in lati:
			var t:=TAU*i/lati; var x:=cos(t); var z:=sin(t); var f:float=rr*(1+sg[i]*1.1+no2.get_noise_3d(x*9,y*1.3,z*9)*.3)+gr*signf(1-u*1.05)
			r.append(Vector3(2.0+sin(y*.16)*.7+x*f,y+no2.get_noise_3d(x*20,y,z*20)*.5,64+z*f*.84+u*1.0))
		A.append(r)
	for j in nr-1:
		for i in lati:
			var k:=(i+1)%lati; var y:float=A[j][i].y; var C:=c([0xf2ead8,0xe6dbc2,0xece2cc,0xdccfb0][int(fposmod(y*.36,1.0)*4)%4])
			g.tri(A[j][i],A[j][k],A[j+1][i],C); g.tri(A[j][k],A[j+1][k],A[j+1][i],C)
	for i in lati: g.tri(A[-1][i],A[-1][(i+1)%lati],Vector3(2.4,26.9,65),c(0xf2ead8))
	for i in 34:
		var t:=rng.randf()*TAU; var d:=rng.randf_range(4.8,10.5); var r:=rng.randf_range(.35,1.7)*(1.25-d*.05); var x:=2+cos(t)*d; var z:=64+sin(t)*d*.85
		g.sasso(Transform3D(Basis.from_euler(Vector3(rng.randf()*3,rng.randf()*3,0)).scaled_local(Vector3(r*1.2,r*.85,r)),Vector3(x,maxf(quota(x,z),-.6)+r*.15,z)),c([0xe9dfc8,0xd8cbab,0xc9bb9a][i%3]),1,.25,i)
	solido(R,g.mesh(),"Pizzomunno",ROC)
	# --- massi: segnano il bordo della spiaggia
	g=Geo.new(false,9); var gb:=Geo.new(false,2); var i0:=0; var bordo:=[]
	for i in 420:
		var x:=rng.randf_range(-30,24); var z:=rng.randf_range(-24,56); var v:=via(x,z)
		if v[0]<.35 or v[0]>9 or riva(x,z)<-7: continue
		if x>-1 and x<5 and z>48.5: continue
		var pic:bool=v[0]<2.2; var r:=rng.randf_range(.25,.75) if pic else rng.randf_range(.3,1.0)*(1.9 if rng.randf()<.14 else .8)
		if v[0]-r*1.1<.15: continue
		if not pic and rng.randf()<.45: continue
		g.sasso(Transform3D(Basis.from_euler(Vector3(rng.randf()*.7,rng.randf()*6,rng.randf()*.5)).scaled_local(Vector3(r*1.25,r*.8,r)),Vector3(x,quota(x,z)+r*.12,z)),c([0xe6dcc6,0xd6c9aa,0xcbbd9b,0xddd2ba][i%4]),1 if r<.9 else 2,.25,i)
	solido(R,g.mesh(),"Massi",ROC)
	# --- confini invisibili (contorno del percorso)
	var F:=PackedVector3Array(); var st:=.8; var x:=-22.0
	while x<20:
		var z:=-26.0
		while z<54:
			var q:=[[x,z],[x+st,z],[x+st,z+st],[x,z+st]]; var d:=q.map(func(a): return via(a[0],a[1])[0]-.1); var e:=[]
			for k in 4:
				var h:=(k+1)%4
				if (d[k]<0)!=(d[h]<0): var u:float=d[k]/(d[k]-d[h]); e.append(Vector3(lerpf(q[k][0],q[h][0],u),0,lerpf(q[k][1],q[h][1],u)))
			for k in range(0,e.size()-1,2):
				var a:Vector3=e[k]; var b:Vector3=e[k+1]; var g0:=Vector3.UP*-2; var g1:=Vector3.UP*9; F.append_array([a+g0,b+g0,a+g1,b+g0,b+g1,a+g1])
			z+=st
		x+=st
	var cb:=StaticBody3D.new(); cb.collision_layer=2; nodo(R,cb,"Confini"); var cs:=CollisionShape3D.new(); var cp:=ConcavePolygonShape3D.new(); cp.backface_collision=true; cp.set_faces(F); cs.shape=cp; nodo(cb,cs,"Forma")
	# --- Vieste sulla falesia: case bianche, campanile, castello
	g=Geo.new(false,6); g.varia=.03; var luce:=Geo.new(false,1)
	var casa:=func(o:Vector3,dir:Vector2,w:float,h:float,pr:float):
		var b:=Basis(Vector3(-dir.y,0,dir.x),Vector3.UP,Vector3(dir.x,0,dir.y)); var t:=Transform3D(b,o); var k:=c([0xf4eee2,0xece3d0,0xf6f1e8,0xe9dcc4][rng.randi()%4])
		g.scatola(t.translated_local(Vector3(0,h/2-3,0)),Vector3(w,h+6,pr),k)
		if rng.randf()<.4: g.scatola(t.translated_local(Vector3(0,h+.18,0)),Vector3(w+.3,.3,pr+.3),c(0xd8ccb2))
		else: g.tubo([[t*Vector3(-w/2,h,0),b.y*.9,b.z*pr/2,k],[t*Vector3(w/2,h,0),b.y*.9,b.z*pr/2,k]],10)
		if rng.randf()<.5: g.scatola(t.translated_local(Vector3(w*.25,h+.9,-pr*.2)),Vector3(.7,1.8,.7),k)
		var y:=1.5
		while y<h-.6:
			for a in [-.28,.05,.33]:
				if rng.randf()<.75:
					var acc:=rng.randf()<.22; (luce if acc else g).scatola(t.translated_local(Vector3(a*w,y,pr/2)),Vector3(.7,1.15,.1),c(0xffb45e) if acc else c([0x2a2530,0x24506e,0x2f5a45][rng.randi()%3]))
			y+=2.7
	for i in range(0,orli.size()):
		var o=orli[i]
		if o[2]>150 or (o[2]>14 and o[2]<40): continue
		for f in 3:
			if rng.randf()<(.12 if f else .2): continue
			var d:Vector2=o[1]; var p:Vector3=o[0]-Vector3(d.x,0,d.y)*(f*5.2+rng.randf_range(0,1.5)); casa.call(p+Vector3(0,f*1.6-.4,0),d.rotated(rng.randf_range(-.15,.15)),rng.randf_range(3.6,5.4),rng.randf_range(4,7.5)+f*1.3,rng.randf_range(4,5.5))
	var ca:=orli[int(orli.size()*.42)][0] as Vector3-Vector3(14,0,-2) # campanile
	g.scatola(Transform3D(Basis(),ca+Vector3(0,9,0)),Vector3(4.4,26,4.4),c(0xefe5cc)); g.scatola(Transform3D(Basis(),ca+Vector3(0,22.3,0)),Vector3(5,.5,5),c(0xd6c39a)); g.tubo([[ca+Vector3(0,22,0),Vector3(0,0,2),Vector3(2,0,0),c(0x6f8a7a)],[ca+Vector3(0,24,0),Vector3(0,0,2.1),Vector3(2.1,0,0),c(0x6f8a7a)],[ca+Vector3(0,26,0),Vector3(0,0,1),Vector3(1,0,0),c(0x6f8a7a)],[ca+Vector3(0,28.6,0),Vector3(0,0,.05),Vector3(.05,0,0),c(0x6f8a7a)]],8)
	var K:=Vector3(7,20.5,-42); var m1:=c(0xdccba6) # castello svevo, a picco sulla spiaggia
	g.scatola(Transform3D(Basis(),K+Vector3(0,2,0)),Vector3(22,19,14),m1); g.scatola(Transform3D(Basis(),K+Vector3(0,11.8,0)),Vector3(23,.7,15),c(0xc4b188)); g.scatola(Transform3D(Basis(),K+Vector3(2,14,-1)),Vector3(11,6,8),m1)
	for q in [[-11,7],[11,7],[-11,-7],[11,-7]]:
		var o:=K+Vector3(q[0],-10,q[1]); g.tubo([[o,Vector3(0,0,5.4),Vector3(5.4,0,0),m1],[o+Vector3(0,21,0),Vector3(0,0,4.1),Vector3(4.1,0,0),m1],[o+Vector3(0,21.1,0),Vector3(0,0,4.5),Vector3(4.5,0,0),c(0xc4b188)],[o+Vector3(0,22.2,0),Vector3(0,0,4.5),Vector3(4.5,0,0),c(0xc4b188)]],5)
	for i in 12: g.scatola(Transform3D(Basis(),K+Vector3(-10+i*1.8,12.7,7)),Vector3(.95,1.2,.7),m1)
	for i in 4: luce.scatola(Transform3D(Basis(),K+Vector3(-6+i*4,6,7.05)),Vector3(.6,1.5,.1),c(0xffb45e))
	solido(R,g.mesh(),"Vieste",CAL,false)
	var ml:=StandardMaterial3D.new(); ml.vertex_color_use_as_albedo=true; ml.emission_enabled=true; ml.emission=Color(1,.5,.18); ml.emission_energy_multiplier=2.4; ResourceSaver.save(ml,"res://materiali/finestre.tres"); solido(R,luce.mesh(),"Finestre",load("res://materiali/finestre.tres"),false)
	# --- scoglio col faro, al largo
	g=Geo.new(false,8); var fa:=Vector3(66,0,30)
	for i in 14: g.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3.ONE*rng.randf_range(2.5,5.5)),fa+Vector3(rng.randf_range(-10,10),rng.randf_range(-2.5,-.2),rng.randf_range(-9,9))),c(0xd8cbab),1,.3,i)
	g.scatola(Transform3D(Basis(),fa+Vector3(0,4,0)),Vector3(8,4,7),c(0xf3ede0)); g.tubo([[fa+Vector3(0,4,0),Vector3(0,0,1.9),Vector3(1.9,0,0),c(0xf3ede0)],[fa+Vector3(0,20,0),Vector3(0,0,1.25),Vector3(1.25,0,0),c(0xf3ede0)],[fa+Vector3(0,20.1,0),Vector3(0,0,1.9),Vector3(1.9,0,0),c(0xcbbd9b)],[fa+Vector3(0,20.7,0),Vector3(0,0,1.9),Vector3(1.9,0,0),c(0xcbbd9b)],[fa+Vector3(0,20.8,0),Vector3(0,0,.9),Vector3(.9,0,0),c(0x3a4a52)],[fa+Vector3(0,22.6,0),Vector3(0,0,.9),Vector3(.9,0,0),c(0x3a4a52)],[fa+Vector3(0,24,0),Vector3(0,0,.05),Vector3(.05,0,0),c(0x8a3b22)]],9)
	solido(R,g.mesh(),"Faro",CAL,false)
	var om:=OmniLight3D.new(); om.position=fa+Vector3(0,21.7,0); om.light_color=Color(1,.8,.5); om.light_energy=8; om.omni_range=16; nodo(R,om,"LuceFaro")
	# --- barche, reti stese, agavi
	var ML:=StandardMaterial3D.new(); ML.vertex_color_use_as_albedo=true; ML.roughness=.85; ResourceSaver.save(ML,"res://materiali/legno.tres"); ML=load("res://materiali/legno.tres")
	g=Geo.new(false,3); g.varia=.09
	for b in [[-9.6,2.5,.7,0x2463a8,.32],[8.6,12.5,-.5,0xa3281f,-.3],[-12.5,-6,2.2,0x2f6b4c,.2]]:
		var t:=Transform3D(Basis.from_euler(Vector3(.05,b[2],b[4])),Vector3(b[0],quota(b[0],b[1])+.42,b[1])); var W:=[.05,.62,.86,.92,.84,.55]; var sc:=[]
		for j in 6:
			var q:=[]
			for e in 7: var a:=PI+PI*e/6.0; q.append(t*Vector3(cos(a)*W[j],sin(a)*.62+.25+.22*pow(absf(j-2.6)/2.6,2),(j-2.5)*.95))
			sc.append(q)
		for j in 5:
			for e in 6:
				var k:=c(b[3]) if e in [1,4] else c(0xe9e1d0) if e in [0,5] else c(0x6b4a30)
				for z in [[sc[j][e],sc[j][e+1],sc[j+1][e]],[sc[j][e+1],sc[j+1][e+1],sc[j+1][e]]]: g.tri(z[0],z[1],z[2],k); g.tri(z[0],z[2],z[1],c(0x7a5a3c))
		for j in [1.3,2.6,3.8]: g.scatola(t.translated_local(Vector3(0,.12,(j-2.5)*.95)),Vector3(1.5,.05,.24),c(0x8a6844))
	for i in 4: # pali con la rete ad asciugare
		var px:=-12.0+i*1.9; var pz:=10.5+i*.8; g.cono(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-.08,.08),0,rng.randf_range(-.1,.1))),Vector3(px,quota(px,pz)-.3,pz)),.055,.04,2.7,c(0x6d5235),6)
		if i<3:
			for j in 7:
				for e in [-1,1]:
					var R2:=[]
					for k in 5: var u:=k/4.0; var uu:=clampf(j/6.0+e*u*.4,0,1); var X:=px+1.9*uu; var Z:=pz+.8*uu; R2.append([Vector3(X,quota(X,Z)+2.25-.35*sin(uu*PI)-u*1.7,Z),Vector3(0,0,.01),Vector3(.01,0,0),c(0x506064)])
					g.tubo(R2,3)
	for i in 120:
		var X:=rng.randf_range(-27,20); var Z:=rng.randf_range(-22,54); var v:=via(X,Z)
		if v[0]<1.3 or riva(X,Z)<4 or rng.randf()<.5: continue
		var r:=rng.randf_range(.5,1.2); var y:=quota(X,Z)
		for k in 11:
			var a:=k*2.4; var ap:=.35+.09*k*.6; var d:=Vector3(cos(a),0,sin(a)); var la:=Vector3(-sin(a),0,cos(a)); var k1:=c([0x6f8a78,0x5f7d6c,0x7f9a86][k%3]); var p0:=Vector3(X,y,Z)
			g.tubo([[p0+d*.06,la*.07*r,(Vector3.UP-d*.3).normalized()*.02,k1],[p0+(d*sin(ap)*.5+Vector3.UP*cos(ap)*.45)*r,la*.085*r,(Vector3.UP*sin(ap)-d*cos(ap))*.022,k1],[p0+(d*sin(ap)*1.0+Vector3.UP*cos(ap)*.85)*r,la*.004,Vector3.UP*.004,c(0x8f6a48)]],4)
	solido(R,g.mesh(),"BarcheEAgavi",ML)
	# --- sparto sulle dune
	var bl:=Geo.new(false,12); bl.varia=.1
	for k in 11:
		var a:=k*2.4; var d:=Vector3(cos(a),0,sin(a)); var la:=Vector3(-sin(a),0,cos(a)); var h:=rng.randf_range(.45,.95); var K1:=c([0x9a9a5e,0xb3a86c,0x7e8450][k%3]); var kb:=Color(K1.r*.6,K1.g*.6,K1.b*.6,0); var o:=d*.07
		bl.tri(o-la*.014,o+la*.014,o+d*.12+Vector3.UP*h*.6,kb); bl.c[-1].a=.6; bl.tri(o+la*.014,o+d*.12+Vector3.UP*h*.6+la*.01,o+d*.34+Vector3.UP*h,kb); bl.c[-1]=Color(K1,1.0); bl.c[-2]=Color(K1,.6)
	var me:=ShaderMaterial.new(); me.shader=load("res://shader/erba.gdshader"); ResourceSaver.save(me,"res://materiali/sparto.tres"); var pos:=[]
	for i in 9000:
		var X:=rng.randf_range(-29,21); var Z:=rng.randf_range(-24,57); var v:=via(X,Z)
		if v[0]<.7 or riva(X,Z)<3.5 or no2.get_noise_2d(X*1.7,Z*1.7)<-.02: continue
		pos.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.6,1.25)),Vector3(X,quota(X,Z)-.03,Z)))
	var mm:=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.mesh=salva(bl.mesh(load("res://materiali/sparto.tres")),"sparto"); mm.instance_count=pos.size()
	for i in pos.size(): mm.set_instance_transform(i,pos[i])
	ResourceSaver.save(mm,"res://risorse/sparto_istanze.res"); var mi:=MultiMeshInstance3D.new(); mi.multimesh=load("res://risorse/sparto_istanze.res"); mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; nodo(R,mi,"Sparto"); print("sparto ",pos.size())
	# --- mare: fitto vicino, rado lontano
	g=Geo.new(); var MX:=PlaneMesh.new(); MX.size=Vector2(150,150); MX.subdivide_width=150; MX.subdivide_depth=150; var mm2:=ShaderMaterial.new(); mm2.shader=load("res://shader/mare.gdshader"); mm2.set_shader_parameter("onde",load("res://risorse/onde.tres")); mm2.set_shader_parameter("grana",load("res://risorse/grana.tres")); ResourceSaver.save(mm2,"res://materiali/mare.tres")
	var ma:=MeshInstance3D.new(); ma.mesh=MX; ma.material_override=load("res://materiali/mare.tres"); ma.position=Vector3(22,0,62); ma.cast_shadow=0; nodo(R,ma,"Mare")
	for q in [[Vector3(22,-.1,437),Vector2(1500,600)],[Vector3(422,-.1,37),Vector2(650,200)],[Vector3(-403,-.1,62),Vector2(700,150)],[Vector3(422,-.1,-163),Vector2(650,200)]]:
		var l:=MeshInstance3D.new(); var pm:=PlaneMesh.new(); pm.size=q[1]; l.mesh=pm; l.position=q[0]; l.material_override=load("res://materiali/mare.tres"); l.cast_shadow=0; nodo(R,l,"MareLontano%d"%R.get_child_count())
	# --- focara
	g=Geo.new(false,4); var fo:=Vector3(2.8,quota(2.8,5.5),5.5); g.varia=.1
	for i in 18: var a:=i*.72; var r:=.52-(i/9)*.17; g.cono(Transform3D(Basis.from_euler(Vector3(-sin(a)*.5,0,cos(a)*.5)),fo+Vector3(cos(a)*r,-.05+(i/9)*.2,sin(a)*r)),.075,.05,1.05,c([0x4a332a,0x5c4030,0x3a2822][i%3]),6)
	for i in 11: var a:=i*TAU/11; g.sasso(Transform3D(Basis.from_euler(Vector3(i,i,0)).scaled_local(Vector3.ONE*.24),fo+Vector3(cos(a)*.95,.05,sin(a)*.95)),c(0xb8a98a),1,.2,i)
	var fn:=Node3D.new(); fn.position=Vector3.ZERO; nodo(R,fn,"Focara"); solido(fn,g.mesh(),"Fascina",ML)
	var mf:=ShaderMaterial.new(); mf.shader=load("res://shader/fuoco.gdshader"); var fq:=MeshInstance3D.new(); var qm:=QuadMesh.new(); qm.size=Vector2(1.7,2.3); qm.center_offset=Vector3(0,1.05,0); fq.mesh=qm; fq.material_override=mf; fq.position=fo+Vector3(0,.12,0); fq.cast_shadow=0; nodo(fn,fq,"Fiamma")
	var ol:=OmniLight3D.new(); ol.position=fo+Vector3(0,1.3,0); ol.light_color=Color(1,.48,.17); ol.light_energy=5; ol.omni_range=11; ol.shadow_enabled=true; ol.light_volumetric_fog_energy=.7; nodo(fn,ol,"Luce")
	# --- nebbia del boss
	var ne:=MeshInstance3D.new(); var qn:=QuadMesh.new(); qn.size=Vector2(9.5,5); ne.mesh=qn; var mn:=ShaderMaterial.new(); mn.shader=load("res://shader/nebbia.gdshader"); ne.material_override=mn; ne.position=Vector3(0,quota(0,18.5)+2.3,18.5); ne.cast_shadow=0; nodo(R,ne,"Nebbia")
	# --- luce e aria
	var so:=DirectionalLight3D.new(); so.light_color=Color(1,.74,.5); so.light_energy=2.0; so.shadow_enabled=true; so.light_angular_distance=.8; so.directional_shadow_max_distance=95; so.directional_shadow_split_1=.08; so.directional_shadow_split_2=.22; so.directional_shadow_split_3=.5; so.shadow_blur=1.2; so.light_volumetric_fog_energy=1.6; so.transform=Transform3D(Basis.looking_at(-Vector3(-.42,.5,1).normalized()),Vector3.ZERO); nodo(R,so,"SoleNero")
	var ri:=DirectionalLight3D.new(); ri.light_color=Color(.52,.55,.95); ri.light_energy=.38; ri.light_specular=.2; ri.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY; ri.transform=Transform3D(Basis.looking_at(-Vector3(.5,.8,-1).normalized()),Vector3.ZERO); ri.light_volumetric_fog_energy=0; nodo(R,ri,"Riempimento")
	var we:=WorldEnvironment.new(); var e:=Environment.new(); e.background_mode=Environment.BG_SKY; var sk:=Sky.new(); var ms:=ShaderMaterial.new(); ms.shader=load("res://shader/cielo.gdshader"); sk.sky_material=ms; sk.process_mode=Sky.PROCESS_MODE_INCREMENTAL; sk.radiance_size=Sky.RADIANCE_SIZE_128; e.sky=sk
	e.ambient_light_source=Environment.AMBIENT_SOURCE_SKY; e.ambient_light_sky_contribution=.75; e.ambient_light_color=Color(.30,.27,.46); e.ambient_light_energy=1.35; e.tonemap_mode=Environment.TONE_MAPPER_ACES; e.tonemap_exposure=.95; e.tonemap_white=5.0; e.ssao_enabled=true; e.ssao_radius=1.4; e.ssao_intensity=2.4
	e.glow_enabled=true; e.glow_intensity=.55; e.glow_bloom=.04; e.glow_hdr_threshold=1.15; e.volumetric_fog_enabled=true; e.volumetric_fog_density=.0012; e.volumetric_fog_albedo=Color(.95,.72,.62); e.volumetric_fog_anisotropy=.62; e.volumetric_fog_length=110; e.volumetric_fog_ambient_inject=.1; e.volumetric_fog_sky_affect=0.0
	e.fog_enabled=true; e.fog_light_color=Color(.24,.08,.07); e.fog_density=.0012; e.fog_sky_affect=0; e.adjustment_enabled=true; e.adjustment_saturation=1.0; e.adjustment_contrast=1.04; we.environment=e; nodo(R,we,"Aria")
	for n in [["Partenza",Vector3(1.2,0,3.0)],["ArenaCentro",Vector3(0,0,36)],["Boss",Vector3(0,0,43)],["Marinaio1",Vector3(-3,0,13.5)],["Marinaio2",Vector3(2.4,0,16.2)],["Marinaio3",Vector3(-6.5,0,-14)]]:
		var m:=Marker3D.new(); m.position=n[1]; m.position.y=quota(n[1].x,n[1].z)+.1; nodo(R,m,n[0])
	var pr:=func(f,n): 
		for h in n.get_children(): h.owner=R; f.call(f,h)
	pr.call(pr,R)
	var ps:=PackedScene.new(); print("pack ",ps.pack(R)," salva ",ResourceSaver.save(ps,"res://scene/spiaggia.tscn")); quit()
