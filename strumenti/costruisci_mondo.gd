extends SceneTree
# Dal mondo esportato (strumenti/origine) costruisce una scena per zona in scene/zone/. ATTENZIONE: le riscrive.
# Uso (serve la scheda video): godot --path . -s strumenti/costruisci_mondo.gd [-- zona ...]
var M:Dictionary; var bin:PackedByteArray; var rng:=RandomNumberGenerator.new()
const MARE={terra=-14.0,peschici=0.0,salento=-6.4,vieste=0.0}
func salva(r:Resource,n:String)->Resource: ResourceSaver.save(r,"res://risorse/%s"%n,ResourceSaver.FLAG_COMPRESS); return load("res://risorse/%s"%n)
func mat(sh:String,n:String,o:={})->ShaderMaterial:
	var m:=ShaderMaterial.new(); m.shader=load("res://shader/%s.gdshader"%sh)
	for k in o: m.set_shader_parameter(k,o[k])
	ResourceSaver.save(m,"res://materiali/%s.tres"%n); return load("res://materiali/%s.tres"%n)
func nodo(p:Node,n:Node,nome:String)->Node: n.name=nome; p.add_child(n); return n
func _init():
	DirAccess.make_dir_recursive_absolute("res://scene/zone"); DirAccess.make_dir_recursive_absolute("res://risorse/zone")
	var d:="res://strumenti/origine/"; M=JSON.parse_string(FileAccess.get_file_as_string(d+"mondo.json")); bin=FileAccess.get_file_as_bytes(d+"mondo.bin.gz").decompress_dynamic(-1,FileAccess.COMPRESSION_GZIP)
	var G=load("res://risorse/grana.tres"); var Ri=load("res://risorse/rilievo.tres"); var On=load("res://risorse/onde.tres")
	var base:={grana=G,rilievo=Ri}
	for q in [["terra",{muschio=.55,mare=-14.0,quota_polvere=0.0}],["peschici",{muschio=.6,mare=0.0}],["segrete",{muschio=.25,umido=.85,tono=1.0}],["salento",{muschio=.5,mare=-6.4}],["vieste",{muschio=.5,mare=0.0}]]:
		var o:Dictionary=base.duplicate(); o.merge(q[1]); mat("mondo","mondo_"+q[0],o)
	mat("luce","luce"); mat("tela","tela"); mat("fuoco","fuoco"); mat("nebbia","nebbia")
	var ch:=load("res://immagini/chianche.png"); var te:=load("res://immagini/terra.png")
	mat("suolo","suolo_terra",{disegno=te,grana=G,passo=Vector2(.106,.106),rilievo=1.1,tono=.62,satura=.62}); mat("suolo","suolo_chianche",{disegno=ch,grana=G,passo=Vector2(.18,.18),rilievo=1.6,lucido=.5}); mat("suolo","suolo_chianche_tondo",{disegno=ch,grana=G,passo=Vector2(.18,.18),rilievo=1.6,lucido=.5,tondo=1.0}); mat("suolo","suolo_terra_tondo",{disegno=te,grana=G,passo=Vector2(.106,.106),rilievo=1.1,tono=.62,satura=.62,tondo=1.0})
	mat("suolo","suolo_mosaico",{disegno=load("res://immagini/mosaico.png"),grana=G,uv_mesh=true,rilievo=.5,acceso=.12,lucido=.6})
	var mn:=ShaderMaterial.new(); mn.shader=load("res://shader/raggio.gdshader")
	for n in MARE: mat("mare","mare_"+n,{onde=On,grana=G,riva=Vector2(14,2254) if n=="vieste" else Vector2(-1e4,-1e4)})
	# papavero: stelo e quattro petali
	var pa:=Geo.new(false,3); pa.varia=.08; var ro:=Geo.col(0xc4231a); var ve:=Geo.col(0x5f7350)
	for j in 3:
		var o:=Vector3(cos(j*2.1)*.09,0,sin(j*2.1)*.09); var y:=.34+j*.08; pa.tri(o-Vector3(.008,0,0),o+Vector3(.008,0,0),o+Vector3(0,y,0),Color(ve,.0)); pa.c[-1].a=.8
		for i in 5: var a:=i*1.257+j; var q:=o+Vector3(0,y-.01,0); pa.tri(q,q+Vector3(cos(a)*.07,.05,sin(a)*.07),q+Vector3(cos(a+1.1)*.07,.045,sin(a+1.1)*.07),Color(ro,.8))
		pa.tri(Vector3(-.03,0,0),Vector3(.03,0,0),Vector3(.02,.16,.05),Color(ve,.3))
	salva(pa.mesh(load("res://materiali/sparto.tres")),"papavero.res")
	mat("foglia","foglia"); var fr:=Geo.new(false,8); fr.varia=.16
	for i in 7: # fronda d'ulivo: foglie strette attorno a un rametto
		var u:=i/6.0; var a:=i*2.4; var l:=Vector3(cos(a),.75,sin(a)).normalized(); var o:=Vector3(0,u*.3,0); var la:=l.cross(Vector3(.2,1,.3)).normalized()*.035; var L:=.27-u*.06; var k:=Color(1,1,1)
		fr.tri(o,o+l*L*.5+la,o+l*L,k); fr.tri(o,o+l*L,o+l*L*.5-la,k)
	salva(fr.mesh(load("res://materiali/foglia.tres")),"fronda.res")
	var z:=OS.get_cmdline_user_args(); if z.is_empty(): z=["peschici","segrete","vieste"] # terra e salento hanno il loro costruttore
	for n in z: zona(n)
	quit()
func zona(n:String):
	var t0:=Time.get_ticks_msec(); rng.seed=hash(n); var R:=Node3D.new(); R.name=n.capitalize(); var Te:=Terreno.di(n); var mw=load("res://materiali/mondo_%s.tres"%n)
	var mondo:=Node3D.new(); nodo(R,mondo,"Mondo"); var prati:=[]; var tot:=0; var foglie:=[]
	for g in M.gruppi:
		var k:PackedStringArray=(g.k as String).split("|")
		if k[0]!=n: continue
		var N:int=int(g.n)*3; var P:=bin.slice(int(g.o),int(g.o)+N*12).to_float32_array(); var co:int=int(g.o)+N*12
		var v:=PackedVector3Array(); var nn:=PackedVector3Array(); var c:=PackedColorArray(); var F:=PackedVector3Array(); var tipo:String=k[1]
		for i in range(0,N,3):
			var a:=Vector3(P[i*3],P[i*3+1],P[i*3+2]); var b:=Vector3(P[i*3+3],P[i*3+4],P[i*3+5]); var d:=Vector3(P[i*3+6],P[i*3+7],P[i*3+8])
			if n=="vieste" and (a.z+b.z+d.z)>2184*3: continue
			var m:=(b-a).cross(d-a); var ar:=m.length()*.5
			if ar<1e-6: continue
			m/=ar*2; var j:=co+i*3
			if tipo=="mondo" and n!="segrete":
				var kr:=float(bin[j]); var kg:=float(bin[j+1]); var kb:=float(bin[j+2])
				if kg>kb*1.05 and kg>kr*1.03 and kg<kr*1.21 and kg>60 and kg<176:
					var ce:=(a+b+d)/3; foglie.append([a,b,d,m,ar,Color8(int(kr),int(kg),int(kb)).srgb_to_linear()]); a-=m*.22; b-=m*.22; d-=m*.22
					for q in 3: v.append([a,d,b][q]); nn.append(m); c.append(Color8(int(kr*.42),int(kg*.42),int(kb*.42)).srgb_to_linear())
					continue
			for q in 3:
				v.append([a,d,b][q]); nn.append(m); var e:int=j+[0,2,1][q]*3; c.append(Color8(bin[e],bin[e+1],bin[e+2]).srgb_to_linear())
			if tipo=="mondo":
				if ar>.1: F.append_array([a,d,b])
				if ar>.9 and m.y>.85 and n!="terra" and n!="segrete":
					var s:=c[-1].linear_to_srgb()
					if s.r-s.b>.1 and s.r<.66: prati.append([a,b,d,ar])
		if v.is_empty(): continue
		var A:=[]; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX]=v; A[Mesh.ARRAY_NORMAL]=nn; A[Mesh.ARRAY_COLOR]=c; var me:=ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A); tot+=v.size()/3
		var id:="%s_%s_%s"%[n,tipo,k[2].replace("-","m")]; var mi:=MeshInstance3D.new(); mi.mesh=salva(me,"zone/%s.res"%id); mi.material_override=mw if tipo=="mondo" else load("res://materiali/%s.tres"%tipo)
		if tipo=="luce": mi.cast_shadow=0
		nodo(mondo,mi,id)
		if F.size():
			var sb:=StaticBody3D.new(); nodo(mi,sb,"Corpo"); var cs:=CollisionShape3D.new(); var cp:=ConcavePolygonShape3D.new(); cp.backface_collision=true; cp.set_faces(F); cs.shape=salva(cp,"zone/%s_forma.res"%id); nodo(sb,cs,"Forma")
	# pavimenti piani
	var pv:=Node3D.new(); nodo(R,pv,"Pavimenti"); var ip:=0
	for q in M.piani:
		var B=q.b
		if Terreno.zona_di((B[2]+B[5])/2)!=n: continue
		var pm:=PlaneMesh.new(); pm.size=Vector2(B[3]-B[0],B[5]-B[2]); var mi:=MeshInstance3D.new(); mi.mesh=pm; mi.position=Vector3((B[0]+B[3])/2,B[1],(B[2]+B[5])/2); var tr:bool=q.tex in ["t2","t7","t8","t9"]
		mi.material_override=load("res://materiali/suolo_%s%s.tres"%["mosaico" if q.tex=="t1" else "terra" if tr else "chianche","_tondo" if q.tondo else ""]); ip+=1; nodo(pv,mi,"Piano%d"%ip)
		if q.tex=="t1": mi.rotation.y=PI
		if n=="terra" and ip==1: mi.position.y-=.004
		if pm.size.x>100: var sb:=StaticBody3D.new(); nodo(pv,sb,"Fondo"); sb.position=mi.position+Vector3(0,-.5,0); var cs:=CollisionShape3D.new(); var bs:=BoxShape3D.new(); bs.size=Vector3(pm.size.x,1,pm.size.y); cs.shape=bs; nodo(sb,cs,"Forma")
	# corde e reti
	var g:=Geo.new(false,2); var L=M.righe; var ck:=Geo.col(0x3d3230)
	for i in range(0,L.size(),6):
		if Terreno.zona_di(L[i+2])!=n: continue
		var a:=Vector3(L[i],L[i+1],L[i+2]); var b:=Vector3(L[i+3],L[i+4],L[i+5]); var d:=b-a
		if d.length()<.01 or n=="vieste" and a.z>2184: continue
		var u:=d.cross(Vector3.UP if absf(d.normalized().y)<.9 else Vector3.RIGHT).normalized()*.022; g.tubo([[a,u,d.normalized().cross(u),ck],[b,u,d.normalized().cross(u),ck]],3)
	if g.v.size(): var mi:=MeshInstance3D.new(); mi.mesh=salva(g.mesh(),"zone/%s_corde.res"%n); mi.material_override=load("res://materiali/legno.tres"); nodo(R,mi,"Corde")
	# lumi
	var lu:=Node3D.new(); nodo(R,lu,"Lumi"); var il:=0; var messi:=[]
	var lume:=func(p:Vector3,c:Color,r:float,en:float):
		for q in messi: if q.distance_to(p)<1.6: return
		messi.append(p); var o:=OmniLight3D.new(); o.position=p; o.light_color=c; o.omni_range=r; o.light_energy=en; o.omni_attenuation=1.3; o.distance_fade_enabled=true; o.distance_fade_begin=38; o.distance_fade_length=14; o.light_volumetric_fog_energy=.5; o.light_specular=.3; nodo(lu,o,"Lume%d"%messi.size())
	if n=="segrete":
		for l in M.segLuci: lume.call(Vector3(l[0],l[1],l[2]),Color(l[3],l[4]*.86,l[5]*.8),l[6]*1.5,2.6)
	else:
		for l in M.luci:
			if Terreno.zona_di(l[2])==n and not (n=="vieste" and l[2]>2184): lume.call(Vector3(l[0],l[1],l[2]),Color(1,.5,.18),6.5 if l[3]<2.5 else 9.0,2.4)
	# luminarie
	if n=="terra":
		for s in 2:
			var P=M.lum[s].p; var C=M.lum[s].c; var mm:=MultiMesh.new(); mm.transform_format=1; mm.use_colors=true; var sm:=SphereMesh.new(); sm.radius=.075; sm.height=.15; sm.radial_segments=6; sm.rings=3; mm.mesh=sm; mm.instance_count=P.size()/3
			for i in mm.instance_count: mm.set_instance_transform(i,Transform3D(Basis(),Vector3(P[i*3],P[i*3+1],P[i*3+2]))); mm.set_instance_color(i,Color(C[i*3],C[i*3+1],C[i*3+2]).srgb_to_linear())
			var mi:=MultiMeshInstance3D.new(); mi.multimesh=salva(mm,"zone/luminarie%d.res"%s); mi.material_override=mat("luce","luminarie%d"%s,{forza=2.4 if s==0 else .25}); mi.cast_shadow=0; nodo(R,mi,"Luminarie%d"%s)
			var Lm:=Node3D.new(); nodo(R,Lm,"LumiFesta%d"%s); var cen:=[[0,124.6],[-14.5,142],[14.5,142]] if s==0 else [[1.05,0],[-1.05,0],[2.2,0],[-2.2,0],[0.0,0]]
			for i in cen.size():
				var o:=OmniLight3D.new(); o.position=Vector3(cen[i][0],5.4,cen[i][1]) if s==0 else Vector3(sin(cen[i][0])*17.6,5.2,250+cos(cen[i][0])*17.6); o.light_color=Color(1,.62,.3); o.omni_range=13; o.light_energy=3.2; o.visible=s==0; o.light_volumetric_fog_energy=1.2; nodo(Lm,o,"Festa%d"%i)
	# raggi
	for r in M.raggi:
		var m=r.m; var T:=Transform3D(Basis(Vector3(m[0],m[1],m[2]),Vector3(m[4],m[5],m[6]),Vector3(m[8],m[9],m[10])),Vector3(m[12],m[13],m[14]))
		if Terreno.zona_di(m[14])!=n: continue
		var cy:=CylinderMesh.new(); cy.cap_top=false; cy.cap_bottom=false; cy.radial_segments=20; cy.rings=0; var p=r.p; var mm:=mat("raggio","raggio_"+r.t.to_lower(),{colore=Color(r.c),forza=.22 if r.t=="CylinderGeometry" else .13}); var mi:=MeshInstance3D.new()
		if r.t=="ConeGeometry": cy.top_radius=.4; cy.bottom_radius=5; cy.height=70; T=T*Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3(0,0,35))
		else: cy.top_radius=p.radiusTop; cy.bottom_radius=p.radiusBottom; cy.height=p.height
		mi.mesh=cy; mi.material_override=mm; mi.transform=T; mi.cast_shadow=0; nodo(R,mi,"Raggio%d"%R.get_child_count())
	# erba
	var pos:=[]; var pap:=[]; var no:=FastNoiseLite.new(); no.seed=5; no.frequency=.09
	var libero:=func(x,z): 
		var c=Te.celle.get(Vector2i(int(floor(x/4)),int(floor(z/4))))
		if c: for o in c: if Vector2(x-o.x,z-o.y).length()<o.z+.1: return false
		return true
	if n=="terra":
		for i in 34000:
			var u:=rng.randf(); var x:float; var z:float
			var ok:=true
			if u<.6:
				x=rng.randf_range(-16,16); z=rng.randf_range(-10,54.4); ok=absf(x)>3.2
			elif u<.86:
				x=(-1 if rng.randf()<.5 else 1)*rng.randf_range(17.4,44); z=rng.randf_range(-26,120)
			elif u<.95:
				x=rng.randf_range(-10,10); z=rng.randf_range(198,227)
			else:
				var a:=rng.randf()*TAU; var r:=rng.randf_range(12,20); x=sin(a)*r; z=250+cos(a)*r; ok=cos(a)>-.93
			if not ok: continue
			if no.get_noise_2d(x,z)<rng.randf_range(-.4,.25) or not libero.call(x,z): continue
			(pap if rng.randf()<.11 else pos).append(Vector3(x,0,z))
	else:
		for q in prati:
			for i in int(q[3]*2.6+rng.randf()):
				var a:=rng.randf(); var b:=rng.randf(); if a+b>1: a=1-a; b=1-b
				var p:Vector3=q[0]+(q[1]-q[0])*a+(q[2]-q[0])*b
				if absf(Te.quota(p.x,p.z)-p.y)>.7 and p.x>Te.x0 and p.x<Te.x0+Te.w*.2 or Te.dist(p.x,p.z)>-.25 or p.y<MARE[n]+1.2 or no.get_noise_2d(p.x,p.z)<rng.randf_range(-.3,.2): continue
				(pap if rng.randf()<.03 else pos).append(p)
	var ps:=[["Erba","res://risorse/sparto.res",pos,.55,1.15],["Papaveri","res://risorse/papavero.res",pap,.75,1.2]]
	for q in ps:
		var celle:={}
		for p in q[2]: var k:=Vector2i(int(floor(p.x/28)),int(floor(p.z/28))); if not celle.has(k): celle[k]=[]
		for p in q[2]: celle[Vector2i(int(floor(p.x/28)),int(floor(p.z/28)))].append(p)
		if celle.is_empty(): continue
		var E:=Node3D.new(); nodo(R,E,q[0])
		for k in celle:
			var mm:=MultiMesh.new(); mm.transform_format=1; mm.mesh=load(q[1]); mm.instance_count=celle[k].size(); var o:=Vector3(k.x*28+14,0,k.y*28+14)
			for i in mm.instance_count: mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(q[3],q[4])),celle[k][i]-o-Vector3(0,.02,0)))
			var mi:=MultiMeshInstance3D.new(); mi.multimesh=salva(mm,"zone/%s_%s_%d_%d.res"%[n,q[0].to_lower(),k.x,k.y]); mi.position=o; mi.cast_shadow=0; mi.visibility_range_end=70; nodo(E,mi,"%s%d"%[q[0],E.get_child_count()])
	# foglie
	if foglie.size():
		var celle:={}
		for f in foglie:
			for i in int(f[4]*(5.0 if n=="terra" else 2.4)+.6+rng.randf()):
				var a:=rng.randf(); var b:=rng.randf(); if a+b>1: a=1-a; b=1-b
				var p:Vector3=f[0]+(f[1]-f[0])*a+(f[2]-f[0])*b; var k:=Vector2i(int(floor(p.x/24)),int(floor(p.z/24)))
				if not celle.has(k): celle[k]=[]
				var y:Vector3=(f[3]+Vector3(rng.randf_range(-.7,.7),rng.randf_range(-.5,.5),rng.randf_range(-.7,.7))).normalized(); var x:=y.cross(Vector3(rng.randf(),rng.randf(),.3)).normalized(); var s:=rng.randf_range(.7,1.25)
				celle[k].append([Transform3D(Basis(x,y,x.cross(y)).scaled(Vector3.ONE*s),p-y*.12),(f[5] as Color)*rng.randf_range(.75,1.35)])
		var E:=Node3D.new(); nodo(R,E,"Foglie"); var nf:=0
		for k in celle:
			var mm:=MultiMesh.new(); mm.transform_format=1; mm.use_colors=true; mm.mesh=load("res://risorse/fronda.res"); mm.instance_count=celle[k].size(); nf+=mm.instance_count; var o:=Vector3(k.x*24+12,0,k.y*24+12)
			for i in mm.instance_count: var q=celle[k][i]; mm.set_instance_transform(i,Transform3D(q[0].basis,q[0].origin-o)); mm.set_instance_color(i,q[1])
			var mi:=MultiMeshInstance3D.new(); mi.multimesh=salva(mm,"zone/%s_foglie_%d_%d.res"%[n,k.x,k.y]); mi.position=o; nodo(E,mi,"Foglie%d"%E.get_child_count())
		print("foglie ",nf)
	# mare
	if MARE.has(n):
		var y:float=MARE[n]; var mm=load("res://materiali/mare_%s.tres"%n); var S:=Node3D.new(); nodo(R,S,"Mare"); var C:Array={vieste=[Vector3(22,0,2262),150.0],peschici=[Vector3(66,0,-630),190.0],terra=[Vector3(30,0,262),170.0],salento=[Vector3(-20,0,1200),190.0]}[n]
		var a:=PlaneMesh.new(); a.size=Vector2.ONE*C[1]; a.subdivide_width=150; a.subdivide_depth=150; var mi:=MeshInstance3D.new(); mi.mesh=a; mi.material_override=mm; mi.position=C[0]+Vector3(0,y,0); mi.cast_shadow=0; nodo(S,mi,"Vicino")
		var h:float=C[1]/2; var e:=900.0
		for q in [[Vector3(0,0,h+e/2),Vector2(e*2+h*2,e)],[Vector3(0,0,-h-e/2),Vector2(e*2+h*2,e)],[Vector3(h+e/2,0,0),Vector2(e,h*2)],[Vector3(-h-e/2,0,0),Vector2(e,h*2)]]:
			var l:=MeshInstance3D.new(); var pm:=PlaneMesh.new(); pm.size=q[1]; l.mesh=pm; l.position=C[0]+q[0]+Vector3(0,y-.1,0); l.material_override=mm; l.cast_shadow=0; nodo(S,l,"Lontano%d"%S.get_child_count())
	if n=="vieste": var sp=load("res://scene/spiaggia.tscn").instantiate(); sp.position=Vector3(0,0,2200); nodo(R,sp,"Spiaggia")
	# focare: la fascina e' gia' nel mondo, qui fiamma e luce
	var Fo:=Node3D.new(); nodo(R,Fo,"Focare")
	for i in M.focare.size():
		var f=M.focare[i]
		if Terreno.zona_di(f.z)!=n: continue
		var N:=Node3D.new(); N.position=Vector3(f.x,Te.quota(f.x,f.z) if n=="vieste" else f.y,f.z); nodo(Fo,N,"F%d"%i)
		var qm:=QuadMesh.new(); qm.size=Vector2(1.7,2.3); qm.center_offset=Vector3(0,1.05,0); var fq:=MeshInstance3D.new(); fq.mesh=qm; fq.material_override=load("res://materiali/fuoco.tres"); fq.position=Vector3(0,.12,0); fq.cast_shadow=0; nodo(N,fq,"Fiamma")
		var o:=OmniLight3D.new(); o.position=Vector3(0,1.3,0); o.light_color=Color(1,.48,.17); o.light_energy=5; o.omni_range=11; o.shadow_enabled=true; o.light_volumetric_fog_energy=.7; o.distance_fade_enabled=true; o.distance_fade_begin=60; nodo(N,o,"Luce")
	# nebbie dei boss
	var Ne:=Node3D.new(); nodo(R,Ne,"Nebbie")
	for i in M.fogs.size():
		var f=M.fogs[i]; if Terreno.zona_di(f[2])!=n: continue
		var q:=QuadMesh.new(); q.size=Vector2(f[3]+1.6,5); var mi:=MeshInstance3D.new(); mi.mesh=q; mi.material_override=load("res://materiali/nebbia.tres").duplicate(); mi.position=Vector3(f[0],f[1],f[2]); mi.cast_shadow=0; nodo(Ne,mi,"N%d"%i)
	aria(R,n)
	var pr:=func(f,x): 
		for q in x.get_children():
			q.owner=R; if q.scene_file_path=="": f.call(f,q)
	pr.call(pr,R); var sc:=PackedScene.new(); sc.pack(R); ResourceSaver.save(sc,"res://scene/zone/%s.tscn"%n); print("ZONA ",n," tri ",tot," erba ",pos.size()," papaveri ",pap.size()," lumi ",messi.size()," ms ",Time.get_ticks_msec()-t0); R.free()
func aria(R:Node3D,n:String):
	var so:=DirectionalLight3D.new(); so.light_color=Color(1,.74,.5); so.light_energy=2.0; so.shadow_enabled=true; so.light_angular_distance=.8; so.directional_shadow_max_distance=95; so.directional_shadow_split_1=.08; so.directional_shadow_split_2=.22; so.directional_shadow_split_3=.5; so.shadow_blur=1.2; so.light_volumetric_fog_energy=1.6; so.transform=Transform3D(Basis.looking_at(-Vector3(-.42,.5,1).normalized()),Vector3.ZERO); nodo(R,so,"SoleNero")
	var ri:=DirectionalLight3D.new(); ri.light_color=Color(.52,.55,.95); ri.light_energy=.38; ri.light_specular=.2; ri.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY; ri.transform=Transform3D(Basis.looking_at(-Vector3(.5,.8,-1).normalized()),Vector3.ZERO); ri.light_volumetric_fog_energy=0; nodo(R,ri,"Riempimento")
	var we:=WorldEnvironment.new(); var e:=Environment.new(); e.background_mode=Environment.BG_SKY; var sk:=Sky.new(); var ms:=ShaderMaterial.new(); ms.shader=load("res://shader/cielo.gdshader"); sk.sky_material=ms; sk.process_mode=Sky.PROCESS_MODE_INCREMENTAL; sk.radiance_size=Sky.RADIANCE_SIZE_128; e.sky=sk
	e.ambient_light_source=Environment.AMBIENT_SOURCE_SKY; e.ambient_light_sky_contribution=.75; e.ambient_light_color=Color(.30,.27,.46); e.ambient_light_energy=1.35; e.tonemap_mode=Environment.TONE_MAPPER_ACES; e.tonemap_exposure=.95; e.tonemap_white=5.0; e.ssao_enabled=true; e.ssao_radius=1.4; e.ssao_intensity=2.4
	e.glow_enabled=true; e.glow_intensity=.55; e.glow_bloom=.04; e.glow_hdr_threshold=1.15; e.volumetric_fog_enabled=true; e.volumetric_fog_density=.0012; e.volumetric_fog_albedo=Color(.95,.72,.62); e.volumetric_fog_anisotropy=.62; e.volumetric_fog_length=110; e.volumetric_fog_ambient_inject=.1; e.volumetric_fog_sky_affect=0.0
	e.fog_enabled=true; e.fog_light_color=Color(.24,.08,.07); e.fog_density=.0016; e.fog_sky_affect=0; e.adjustment_enabled=true; e.adjustment_contrast=1.04
	if n=="segrete": # sottoterra: solo torce
		so.visible=false; ri.light_energy=.12; e.background_mode=Environment.BG_COLOR; e.background_color=Color(.006,.004,.01); e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color=Color(.34,.3,.5); e.ambient_light_energy=.42; e.fog_light_color=Color(.03,.02,.04); e.fog_density=.012; e.volumetric_fog_density=.012; e.volumetric_fog_ambient_inject=.0; e.volumetric_fog_length=48; e.tonemap_exposure=1.15
	we.environment=e; nodo(R,we,"Aria")
