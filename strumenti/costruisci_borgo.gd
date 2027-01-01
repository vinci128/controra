extends "costruttore.gd"
# Allarga Peschici: porto e molo, Via Marina, Via Porta di Basso, Vico Storto, Via le Ripe. Non tocca peschici.tscn: scrive scene/zone/borgo.tscn (caricata insieme a Peschici), risorse/zone/borgo_*, dati/griglia_peschici.bin
# e apre i varchi nelle risorse peschici_* (case, muretti, terreno, erba), sempre a partire dagli originali in strumenti/origine/peschici. Uso (scheda video): godot --path . -s strumenti/costruisci_borgo.gd [-- griglia]
# Da Google Maps: qui il nord e' +z e l'ovest +x. Il porto sta a ponente sotto il paese, Via le Ripe corre sull'orlo di levante fino al castello, le vie di basso stanno fra la scalinata e la Torre del Ponte.
# Inventati: i tornanti di Via Marina (di la' in realta' c'e' la strada carrabile), il cancello in cima, la larghezza delle vie.
const VG:={x0=-35,z0=-700.0,w=536,h=1601}; const OR:="res://strumenti/origine/peschici/"; const RI:="res://risorse/zone/"; const LAR:=7.0
var So:PackedFloat32Array; var Sn:PackedFloat32Array; var Qn:PackedFloat32Array; var K:=[]; var C:=[]
const AX:=-56.0; const AZ:=-566.0; const AP:=.3; const AW:=270; const AH:=480 # il terreno di prima, a quadretti
var Ah:PackedFloat32Array; var Ac:PackedColorArray
func forme():
	# porto: la banchina e il molo con la Madonnina
	strada([[9.5,-549,1.9],[13.5,-540,1.7],[15.4,-524,1.6],[16,-506,1.6],[16.4,-490,1.6],[16.2,-479,1.8]],4.6); di(15.6,-478,3.6,1.8); di(16,-500,4.2,1.6)
	strada([[14,-541,1.7],[21,-540,1.9],[29,-536,2.0],[40,-528,2.0],[52,-521,2.0],[62,-517,2.0]],3.6); di(63.5,-516.4,4.4,2.1)
	# Via Marina
	strada([[15.4,-476.4,1.8],[14.6,-463.5,6.4],[13.4,-452.4,11.0]],3.2); di(12.6,-451.4,2.3,11.2); strada([[12,-452,11.2],[6.4,-457.4,14.6]],3.0); di(5.6,-456.8,2.2,14.8); via(5.2,-456,3.2,-448.6,3.0,14.8,19.4,{passi=24}); di(2.8,-447.2,2.2,19.6); via(1.6,-447,-5.4,-446.6,3.0,19.8,24.3,{passi=23}); via(-3.4,-446.8,-4.4,-446.7,3.0,23.0,23.6,{porta=17})
	# Via Porta di Basso, Vico Storto, la scala che li unisce
	strada([[-6.8,-541,5.0],[-13,-544,7.6],[-19.5,-547.2,10.0],[-26,-541.6,12.2],[-29,-530,15.0],[-27.4,-518,16.8],[-22,-510.4,16.7],[-19.8,-503.8,16.6]],3.3); di(-26.6,-541,3.4,12.2)
	strada([[-8,-510,11.0],[-14,-511.6,11.7],[-16.4,-521,11.6],[-14,-530,11.0],[-18.6,-537,11.3],[-25,-541.2,12.1]],3.0); via(-16.8,-520.4,-26.6,-518.4,2.8,11.7,16.7,{passi=25})
	# Via le Ripe
	strada([[-26.5,-479.6,18.0],[-35,-477.4,21.4],[-39,-470,25.0],[-37.2,-462.5,27.8],[-29,-451.5,28.3],[-21.5,-442,28.1],[-13,-437.4,27.3],[-4.6,-433.6,26.6]],3.5); di(-36.4,-461.4,3.6,27.9); di(-21,-441.4,3.4,28.1)
	buco_t(65.2,-515.6,.9)
func leggi(A:PackedFloat32Array,x:float,z:float)->float: return A[_i(x,z)] if not fuori_mappa(x,z) else -9.0
func ah(x:float,z:float)->float:
	var u:=clampf((x-AX)/AP,0,AW-2.0); var v:=clampf((z-AZ)/AP,0,AH-2.0); var k:=int(v)*AW+int(u); var a:=u-int(u); var b:=v-int(v); return lerpf(lerpf(Ah[k],Ah[k+1],a),lerpf(Ah[k+AW],Ah[k+AW+1],a),b)
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var o:=ah(x,z); return lerpf(f[1]-.14,o,smoothstep(.7,5.6,f[0]))-(.05 if f[0]>LAR-1.2 else 0.0)
func scoperto(x:float,z:float)->bool: return leggi(Sn,x,z)<-LAR
func terra_c(p:Vector3,_n:Vector3)->Color: return Ac[clampi(int((p.z-AZ)/AP),0,AH-1)*AW+clampi(int((p.x-AX)/AP),0,AW-1)]
# ---- il paese di prima ----
func originale(f:String)->Resource:
	if not FileAccess.file_exists(OR+f): DirAccess.make_dir_recursive_absolute(OR); DirAccess.copy_absolute(RI+f,OR+f)
	return ResourceLoader.load(OR+f,"",ResourceLoader.CACHE_MODE_IGNORE)
func varchi():
	var F:=[]; var V:=PackedVector3Array(); var KC:=PackedColorArray(); var da:=PackedInt32Array()
	for i in ["m2","m1","0","1"]: for j in ["m12","m11","m10","m9"]:
		var f:="peschici_mondo_%s_%s"%[i,j]; if not FileAccess.file_exists(RI+f+".res"): continue
		var a:Array=(originale(f+".res") as ArrayMesh).surface_get_arrays(0); var v:PackedVector3Array=a[0]; if a[Mesh.ARRAY_INDEX]!=null and a[Mesh.ARRAY_INDEX].size(): push_error("indici in "+f)
		F.append(f); V.append_array(v); KC.append_array(a[Mesh.ARRAY_COLOR]); for q in v.size()/3: da.append(F.size()-1)
	# pezzi: triangoli che si toccano
	var id:={}; var pa:=PackedInt32Array(); var vi:=PackedInt32Array(); vi.resize(V.size())
	for i in V.size():
		var k:=Vector3i((V[i]*50).round()); if not id.has(k): id[k]=pa.size(); pa.append(pa.size())
		vi[i]=id[k]
	var cima:=func(a:int)->int:
		while pa[a]!=a: pa[a]=pa[pa[a]]; a=pa[a]
		return a
	for i in range(0,V.size(),3):
		for e in [1,2]:
			var a:int=cima.call(vi[i]); var b:int=cima.call(vi[i+e]); if a!=b: pa[b]=a
	var pez:={}
	for i in range(0,V.size(),3): var a:int=cima.call(vi[i]); if not pez.has(a): pez[a]=[]
	for i in range(0,V.size(),3): pez[cima.call(vi[i])].append(i)
	var te:=-1; for k in pez: if te<0 or pez[k].size()>pez[te].size(): te=k
	# il terreno a quadretti
	Ah.resize(AW*AH); Ah.fill(-6); Ac.resize(AW*AH); Ac.fill(col(0x9d8b64))
	for i in pez[te]:
		var a:=V[i]; var b:=V[i+1]; var c:=V[i+2]; var D:=(b.z-c.z)*(a.x-c.x)+(c.x-b.x)*(a.z-c.z); if absf(D)<1e-6: continue
		for v in range(maxi(0,int((minf(a.z,minf(b.z,c.z))-AZ)/AP)),mini(AH-1,int((maxf(a.z,maxf(b.z,c.z))-AZ)/AP)+1)+1):
			for u in range(maxi(0,int((minf(a.x,minf(b.x,c.x))-AX)/AP)),mini(AW-1,int((maxf(a.x,maxf(b.x,c.x))-AX)/AP)+1)+1):
				var x:=AX+u*AP; var z:=AZ+v*AP; var l:=((b.z-c.z)*(x-c.x)+(c.x-b.x)*(z-c.z))/D; var m:=((c.z-a.z)*(x-c.x)+(a.x-c.x)*(z-c.z))/D; if l<-.001 or m<-.001 or l+m>1.001: continue
				var y:=l*a.y+m*b.y+(1-l-m)*c.y; if y>Ah[v*AW+u]: Ah[v*AW+u]=y; Ac[v*AW+u]=KC[i]
	# le case sulla strada nuova se ne vanno intere, con porte, tetti e imposte
	var sca:={}; var via_:={}; var case:=[]
	for k in pez:
		if k==te: continue
		var a:=AABB(V[pez[k][0]],Vector3.ZERO); for i in pez[k]: for e in 3: a=a.expand(V[i+e])
		sca[k]=a
	var tolti:=0; var mura:={} # la Torre del Ponte e il suo muro restano interi: Via Porta di Basso passa sotto l'arco che c'era
	for k in sca:
		var a:AABB=sca[k]; var c0:=a.get_center(); if Vector2(c0.x+28,c0.z+503).length()<3 or Vector2(c0.x+21,c0.z+506).length()<2: mura[k]=1; continue
		if a.size.y<2.2 or maxf(a.size.x,a.size.z)<2.6 or minf(a.size.x,a.size.z)<1.6 or a.position.x>24: continue
		var n:=Vector2.ZERO
		for i in pez[k]: var m:=(V[i+1]-V[i]).cross(V[i+2]-V[i]).normalized(); if absf(m.y)<.1: n=Vector2(m.x,m.z).normalized(); break
		if n==Vector2.ZERO: continue
		var t:=n.orthogonal(); var r:=Rect2(Vector2(1e9,1e9),Vector2.ZERO); var ini:=true
		for i in pez[k]: for e in 3: var p:=Vector2(V[i+e].x,V[i+e].z); var q:=Vector2(p.dot(n),p.dot(t)); r=Rect2(q,Vector2.ZERO) if ini else r.expand(q); ini=false
		var toc:=false
		for u in int(r.size.x/.4)+2: for v in int(r.size.y/.4)+2:
			var q:=r.position+Vector2(minf(u*.4,r.size.x),minf(v*.4,r.size.y)); var p:=n*q.x+t*q.y; if leggi(Sn,p.x,p.y)>-.25 and leggi(So,p.x,p.y)<-.3 and a.end.y>leggi(Qn,p.x,p.y)+.3: toc=true
		if toc: case.append([n,t,r.grow(.45),a]); via_[k]=1; print("via la casa ",a.get_center().round()," ",a.size.round())
	for k in sca: var c:Vector3=sca[k].get_center(); if Vector2(c.x+20.6,c.z+506.4).length()<3.8 and KC[pez[k][0]].r<.2: via_[k]=1; tolti+=1 # il portone chiuso sotto l'arco
	for k in sca:
		var c:Vector3=sca[k].get_center(); for h in case: if (h[2] as Rect2).has_point(Vector2(Vector2(c.x,c.z).dot(h[0]),Vector2(c.x,c.z).dot(h[1]))) and c.y>h[3].position.y-.5: via_[k]=1
	for k in sca: # le case che restano, per sapere cosa e' dentro e cosa fuori
		var a:AABB=sca[k]; if via_.has(k) or mura.has(k) or a.size.y<2.6 or minf(a.size.x,a.size.z)<1.8 or maxf(a.size.x,a.size.z)>22: continue
		var n:=Vector2.ZERO; for i in pez[k]: var m:=(V[i+1]-V[i]).cross(V[i+2]-V[i]).normalized(); if absf(m.y)<.1: n=Vector2(m.x,m.z).normalized(); break
		if n==Vector2.ZERO: continue
		var t:=n.orthogonal(); var lo:=Vector2(1e9,1e9); var hi:=-lo
		for i in pez[k]: for e in 3: var p:=Vector2(V[i+e].x,V[i+e].z); var q:=Vector2(p.dot(n),p.dot(t)); lo=lo.min(q); hi=hi.max(q)
		MURI.append([n,t,Rect2(lo,hi-lo).grow(-.05),a.position.y,a.end.y])
	rifinisci(sca,pez,V,KC,via_,mura)
	# si riscrivono le mesh
	var NV:=[]; var NC:=[]; for f in F: NV.append(PackedVector3Array()); NC.append(PackedColorArray())
	for k in pez:
		if via_.has(k): continue
		var ca:bool=k!=te and not mura.has(k) and sca[k].size.y>2.2 and minf(sca[k].size.x,sca[k].size.z)>1.4
		for i in pez[k]:
			var o:int=da[i/3]; var ce:=(V[i]+V[i+1]+V[i+2])/3
			if k==te:
				if leggi(Sn,ce.x,ce.z)>-LAR+.9 and ce.x<21.0: continue
			elif not ca and not mura.has(k):
				var pila:=[[V[i],V[i+1],V[i+2]]]
				while pila.size():
					var p:Array=pila.pop_back(); var l:=[p[0].distance_to(p[1]),p[1].distance_to(p[2]),p[2].distance_to(p[0])]; var j:=l.find(l.max()); var m:Vector3=(p[0]+p[1]+p[2])/3; var s:=leggi(Sn,m.x,m.z)
					var dentro:bool=s>-.45-l[j] and m.y>leggi(Qn,m.x,m.z)-.1-l[j] and m.y<leggi(Qn,m.x,m.z)+3+l[j] and leggi(So,m.x,m.z)<.1
					if dentro and l[j]>.35: var h:Vector3=(p[j]+p[(j+1)%3])/2; pila.append([p[j],h,p[(j+2)%3]]); pila.append([h,p[(j+1)%3],p[(j+2)%3]]); continue
					if dentro and s>-.4 and m.y>leggi(Qn,m.x,m.z)-.06: continue
					for q in 3: NV[o].append(p[q]); NC[o].append(KC[i])
				segna_tri(V[i],V[i+1],V[i+2]); continue
			else: segna_tri(V[i],V[i+1],V[i+2])
			for q in 3: NV[o].append(V[i+q]); NC[o].append(KC[i+q])
	for o in F.size():
		var nn:=PackedVector3Array(); var v:PackedVector3Array=NV[o]
		for i in range(0,v.size(),3): var m:=(v[i+2]-v[i]).cross(v[i+1]-v[i]).normalized(); for q in 3: nn.append(m)
		var A:=[]; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX]=v; A[Mesh.ARRAY_NORMAL]=nn; A[Mesh.ARRAY_COLOR]=NC[o]; var m2:=ArrayMesh.new(); m2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A); ResourceSaver.save(m2,RI+F[o]+".res",ResourceSaver.FLAG_COMPRESS)
		originale(F[o]+"_forma.res"); var cp:=ConcavePolygonShape3D.new(); cp.backface_collision=true; cp.set_faces(v); ResourceSaver.save(cp,RI+F[o]+"_forma.res",ResourceSaver.FLAG_COMPRESS)
	print("case tolte ",case.size(),", pezzi del portone ",tolti)
func segna_tri(a:Vector3,b:Vector3,c:Vector3): # dove c'e' gia' qualcosa non si costruisce
	var n:=maxi(1,int(maxf(a.distance_to(b),maxf(b.distance_to(c),c.distance_to(a)))/.3))
	for i in n+1: for j in n+1-i: var p:=a+(b-a)*(float(i)/n)+(c-a)*(float(j)/n); if not fuori_mappa(p.x,p.z): occ[_i(p.x,p.z)]=1
func erba(): # via i ciuffi dalle strade e da sotto le case nuove
	var tot:=0
	for f in DirAccess.get_files_at(RI):
		if not (f.begins_with("peschici_erba") or f.begins_with("peschici_papaveri")): continue
		var p:=f.trim_suffix(".res").split("_"); var cx:=int(p[2])*28.0+14; var cz:=int(p[3])*28.0+14; if cx<-70 or cx>40 or cz<-580 or cz>-415: continue
		var m:=originale(f) as MultiMesh; var L:=[]
		for i in m.instance_count:
			var t:=m.get_instance_transform(i); var x:=t.origin.x+cx; var z:=t.origin.z+cz; var s:=leggi(Sn,x,z)
			if s>-.5 or s>-LAR and nuove.has(_i(x,z)): tot+=1; continue
			if s>-LAR: t.origin.y=_qt(x,z,.9)-.02
			L.append(t)
		m.instance_count=0; m.instance_count=L.size(); for i in L.size(): m.set_instance_transform(i,L[i])
		ResourceSaver.save(m,RI+f,ResourceSaver.FLAG_COMPRESS)
	print("ciuffi tolti ",tot)
# ---- pezzi ----
var nuove:={}
func casa(T:Transform3D,w:float,h:float,d:float): # calce, volta a botte o coppi, imposte azzurre
	for i in int(w/.2)+1: for j in int(d/.2)+1: var p:=T*Vector3(-w/2+i*.2,0,-j*.2); if not fuori_mappa(p.x,p.z): nuove[_i(p.x,p.z)]=1
	var g:=P("mondo",T.origin.x,T.origin.z); var k:=caso(K); var im:=caso([col(0x2c5a9c),col(0x2c5a9c),col(0x2f6b4c),col(0x6b3a26)]); g.scatola(T*Transform3D(Basis(),Vector3(0,h/2-3.5,-d/2)),Vector3(w,h+7,d),k); var r:=rng.randf()
	if r<.45: g.tubo([[T*Vector3(-w/2,h,-d/2),T.basis.y*1.05,T.basis.z*d/2,k],[T*Vector3(w/2,h,-d/2),T.basis.y*1.05,T.basis.z*d/2,k]],12)
	elif r<.7:
		var te:=caso([col(0xa85a3c),col(0xb0603e),col(0x9c5034)]); for s in [-1,1]: var z:=-d/2; quad(g,T*Vector3(-w/2-.2,h+1.3,z),T*Vector3(w/2+.2,h+1.3,z),T*Vector3(w/2+.2,h-.08,z+s*(d/2+.25)),T*Vector3(-w/2-.2,h-.08,z+s*(d/2+.25)),te); quad(g,T*Vector3(w/2+.2,h+1.3,z),T*Vector3(-w/2-.2,h+1.3,z),T*Vector3(-w/2-.2,h-.08,z+s*(d/2+.25)),T*Vector3(w/2+.2,h-.08,z+s*(d/2+.25)),te)
		for s in [-1,1]: g.tri(T*Vector3(s*w/2,h,0),T*Vector3(s*w/2,h+1.3,-d/2),T*Vector3(s*w/2,h,-d),k); g.tri(T*Vector3(s*w/2,h,0),T*Vector3(s*w/2,h,-d),T*Vector3(s*w/2,h+1.3,-d/2),k)
	else: for s in [-1,1]: st(g,T,s*(w/2-.12),h+.2,-d/2,.24,.45,d,k); st(g,T,0,h+.2,-d/2+s*(d/2-.12),w,.45,.24,k)
	if rng.randf()<.5: st(g,T,w*.28,h+1.2,-d*.35,.5,1.3,.5,k); g.cono(T*Transform3D(Basis(),Vector3(w*.28,h+1.85,-d*.35)),.42,.02,.5,col(0xb0603e),4)
	var o:=P("sfondo",T.origin.x,T.origin.z); st(o,T,0,h-.2,.03,w+.06,.14,.14,C[2]); if rng.randf()<.5: var sx:=w/2-.2; trave(P("legno",T.origin.x,T.origin.z),T*Vector3(sx,.3,.07),T*Vector3(sx,h-.1,.07),.045,col(0x6b5a4a),6)
	if r>=.45 and r<.7: for s in [-1,1]: for i in int(w/.42)+2: var x0:=-w/2-.15+i*(w+.3)/(int(w/.42)+1); trave(P("fino",T.origin.x,T.origin.z),T*Vector3(x0,h+1.36,-d/2),T*Vector3(x0,h-.03,-d/2+s*(d/2+.27)),.07,col([0xa85a3c,0xb0603e,0x9c5034][i%3]),5) # i canali di coppi
	if h>5 and rng.randf()<.3: balcone(T*Transform3D(Basis(),Vector3(w*.26,3.62,0)),1.6,C)
	var pt:=w*rng.randf_range(-.2,.2); st(g,T,pt,1.05,.03,1.0,2.1,.12,im); for s in [-1,1]: for q in [[.45,.6],[1.2,.7],[1.8,.3]]: st(o,T,pt+s*.25,q[0],.1,.38,q[1],.04,im.lightened(.07))
	st(P("legno",T.origin.x,T.origin.z),T,pt+.07,1.05,.13,.05,.13,.05,FE); g.sasso(T*Transform3D(Basis().scaled(Vector3(.5,.36,.07)),Vector3(pt,2.08,.03)),im.darkened(.4),1,0); ghiera(g,T*Transform3D(Basis(),Vector3(pt,0,0)),1.15,2.0,.6,.09,col(0xcdbf9f),.05); st(g,T,pt,.02,.32,1.4,.2,.6,col(0xcdbf9f))
	var x:=pt+(1.5 if pt<0 else -1.5); if absf(x)<w/2-.4: finestra(g,T,x,1.7,.02,im)
	var y:=4.2
	while y<h-.5:
		for a in [-.26,.26]: if rng.randf()<.75: finestra(g,T,a*w,y,.02,im)
		y+=2.8
	for s in [-1,1]: var L:=T*Transform3D(Basis(Vector3.UP,s*PI/2),Vector3(s*w/2,0,-d/2)); for yy in [1.8,4.4]: if yy<h-.5 and rng.randf()<.6: finestra(g,L,rng.randf_range(-.25,.25)*d,yy,.02,im)
	if rng.randf()<.4: for i in 2: var q:=Vector3(pt+(.95 if i else -.95),.2,.32); g.cono(T*Transform3D(Basis(),q-Vector3(0,.2,0)),.12,.17,.36,col(0xa8623c),7); g.sasso(T*Transform3D(Basis().scaled(Vector3.ONE*.24),q+Vector3(0,.35,0)),caso([col(0x5f7a44),col(0xb83a3a),col(0xc8507a)]),1,.3,i)
	if rng.randf()<.3: lanterna(T*Vector3(pt+(.95 if pt<0 else -.95),2.5,.02),T.basis.z)
func finestra(_g:Geo,T:Transform3D,x:float,y:float,_z:float,_im:Color):
	infisso(T*Transform3D(Basis(),Vector3(x,y-.55,0)),.76,1.1,[col(0xcdbf9f),col(0xc4b594)]); if rng.randf()<.22: for i in 2: vaso(T*Transform3D(Basis(),Vector3(x-.2+i*.4,y-.55,.16)),.55)
# il paese di prima: a ogni finestra e porta la sua cornice, ai muri lo zoccolo e la gronda. sca = pezzi con la scatola, pez = triangoli
const FOCARE:=[Vector2(64,-658),Vector2(-24,-486.5),Vector2(2.2,-432.2)]
func rifinisci(sca:Dictionary,pez:Dictionary,V:PackedVector3Array,KC:PackedColorArray,via_:Dictionary,mura:Dictionary):
	var nch:=0; var h_:=func(q:AABB): return q.size.y
	var CC:=[col(0xcdbf9f),col(0xc4b594),col(0xd8ccb2)]; var nf:=0; var np:=0; var nc:=0
	for k in sca:
		if via_.has(k) or mura.has(k): continue
		var a:AABB=sca[k]; var ce:=a.get_center(); var P_:Array=pez[k]; if P_.size()<8 or P_.size()>90: continue
		if FOCARE.any(func(q): return Vector2(ce.x,ce.z).distance_to(q)<1.3): continue # i legni delle focare non sono finestre
		var n:=Vector2.ZERO; var mx:=0.0
		for i in P_: # la faccia piu' grande, dritta, dice da che parte guarda
			var m:=(V[i+2]-V[i]).cross(V[i+1]-V[i]); if absf(m.normalized().y)<.1 and m.length()>mx+.001: mx=m.length(); n=Vector2(m.x,m.z).normalized()
		if n==Vector2.ZERO: continue
		var t:=n.orthogonal(); var lo:=Vector2(1e9,1e9); var hi:=-lo
		for i in P_: for e in 3: var p:=Vector2(V[i+e].x,V[i+e].z); var q:=Vector2(p.dot(n),p.dot(t)); lo=lo.min(q); hi=hi.max(q)
		if KC[P_[0]].g>KC[P_[0]].r*1.15 and KC[P_[0]].g>KC[P_[0]].b*1.3 and maxf(a.size.x,a.size.z)>1.8 and h_.call(a)>1.0: # chioma nuda: le si danno gli aghi
			for i in P_: foglie.append([V[i],V[i+1],V[i+2],(V[i+2]-V[i]).cross(V[i+1]-V[i]).normalized(),(V[i+2]-V[i]).cross(V[i+1]-V[i]).length()*.5,Color8(74,92,52).srgb_to_linear()])
			nch+=1; continue
		var d:=hi-lo; var h:=a.size.y; var c2:=(n*(lo.x+hi.x)+t*(lo.y+hi.y))/2; var lum:=KC[P_[0]].get_luminance()
		if d.x<.3 and d.y>.45 and d.y<1.35 and h>.6 and h<1.5 and lum<.35: # finestra o imposta: si veste dal lato che sta fuori dal muro
			for s in [-1,1]:
				var T:=muro(c2.x+n.x*s*d.x/2,a.position.y,c2.y+n.y*s*d.x/2,n*s); var f:=T*Vector3(0,h/2,.25); if dentro_casa(f): continue
				var g:=P("sfondo",f.x,f.z); var c:Color=caso(CC); st(g,T,0,h+.08,.05,d.y+.36,.16,.18,c); st(g,T,0,-.07,.09,d.y+.4,.13,.28,c); for u in [-1,1]: st(g,T,u*(d.y/2+.07),h/2,.03,.14,h,.12,c)
				if lum<.03: var L:=P("legno",f.x,f.z); st(L,T,0,h/2,.03,.05,h,.05,LEG[0]); st(L,T,0,h*.62,.03,d.y,.05,.05,LEG[0])
				else: for u in int(h/.17): st(g,T*Transform3D(Basis(Vector3.RIGHT,.45),Vector3(0,.1+u*.17,.025)),0,0,0,d.y*.86,.03,.09,KC[P_[0]].darkened(.25))
				nf+=1
		elif d.x<.45 and d.y>.7 and d.y<1.7 and h>=1.5 and h<2.9 and lum<.35: # porta
			for s in [-1,1]:
				var T:=muro(c2.x+n.x*s*d.x/2,a.position.y,c2.y+n.y*s*d.x/2,n*s); var f:=T*Vector3(0,h/2,.3); if dentro_casa(f): continue
				var g:=P("sfondo",f.x,f.z); var c:Color=caso(CC); st(g,T,0,h+.1,.07,d.y+.5,.2,.24,c); st(g,T,0,.05,.22,d.y+.4,.14,.5,c); for u in [-1,1]: st(g,T,u*(d.y/2+.1),h/2,.04,.2,h,.16,c); for q in [[.2,.24],[.5,.26],[.8,.22]]: st(g,T,u*d.y*.24,h*q[0],.03,d.y*.36,h*q[1],.05,KC[P_[0]].lightened(.06))
				st(P("legno",f.x,f.z),T,d.y*.06,h*.48,.07,.05,.13,.05,FE); np+=1
		elif h>2.6 and minf(d.x,d.y)>2.0 and maxf(d.x,d.y)<16 and lum>.3: # casa: zoccolo, cordolo sotto il tetto, pluviale
			var top:=-1e9; for i in P_: # dove finiscono i muri dritti
				var m:=(V[i+2]-V[i]).cross(V[i+1]-V[i]).normalized(); if absf(m.y)<.05: top=maxf(top,minf(maxf(V[i].y,maxf(V[i+1].y,V[i+2].y)),a.end.y))
			var T:=muro(c2.x,a.position.y,c2.y,n); var g:=P("sfondo",ce.x,ce.z); var c:=KC[P_[0]].darkened(.12); if top<a.position.y+2.4: continue
			if a.end.y-top<.05: for s in [-1,1]: st(g,T,s*(d.y/2),top-a.position.y-.24,0,.12,.14,d.x+.12,c); st(g,T,0,top-a.position.y-.24,s*d.x/2,d.y+.12,.14,.12,c)
			var L:=P("legno",ce.x,ce.z); for s in [-1,1]: if rng.randf()<.45: var x:float=s*(d.y/2-.2); trave(L,T*Vector3(x,.4,d.x/2+.06),T*Vector3(x,top-a.position.y-.1,d.x/2+.06),.045,col(0x6b5a4a),6)
			nc+=1
	print("rifiniti: finestre ",nf,", porte ",np,", case ",nc,", chiome ",nch)
var MURI:=[] # scatole orientate delle case di prima: [n, t, rettangolo, y0, y1]
func dentro_casa(p:Vector3)->bool:
	for q in MURI: if p.y>q[3] and p.y<q[4] and (q[2] as Rect2).has_point(Vector2(p.x*q[0].x+p.z*q[0].y,p.x*q[1].x+p.z*q[1].y)): return true
	return false
func arcata(ax:float,az:float,n:Vector2,w:float): # arco fra due case, con la stanza sopra
	var h:=4.2+.59*w; var y:=qs(ax,az); var g:=P("mondo",ax,az); var T:=muro(ax,y,az,n.normalized()); arco(g,T,w+1.4,h,w,2.4,.6,2.4,K[0]); g.tubo([[T*Vector3(-w/2-.7,h,0),T.basis.y*.8,T.basis.z*1.2,K[1]],[T*Vector3(w/2+.7,h,0),T.basis.y*.8,T.basis.z*1.2,K[1]]],10); for s in [-1,1]: finestra(g,T*Transform3D(Basis(Vector3.UP,0 if s>0 else PI),Vector3(0,h-.8,s*1.2)),0,0,.02,col(0x2c5a9c))
func riparo(x:float,z:float,y:float)->Dictionary:
	if leggi(So,x,z)>-2.2 or leggi(Sn,x,z)<-1.0: return {}
	if y<2.6 and x>17.8: return {} # la banchina e' aperta sul mare
	if x>12 and y<2.6: return {h=.35,k=C,s=.6}
	return {h=.9,k=K,s=.42}
func molo():
	var A:=[[16.5,-541,1.8],[21,-540,1.9],[29,-536,2.0],[40,-528,2.0],[52,-521,2.0],[62,-517,2.0]]; var R:=[col(0xc8b896),col(0xb8a684),col(0xd2c4a4)]
	for i in A.size()-1:
		var a:=Vector2(A[i][0],A[i][1]); var b:=Vector2(A[i+1][0],A[i+1][1]); var n:=int((b-a).length()/2.0)
		for j in n: var p:=a.lerp(b,(j+.5)/n); var T:=muro(p.x,lerpf(A[i][2],A[i+1][2],(j+.5)/n),p.y,(b-a).normalized()); st(P("mondo",p.x,p.y),T,0,-2.6,0,4.7,5.0,(b-a).length()/n+.25,caso(C)); st(P("mondo",p.x,p.y),T,1.0+1.55,.3,0,.55,.9,(b-a).length()/n+.1,caso(C)) # il muro para le onde da ponente
	var g:=P("mondo",63,-516); tondo(g,63.5,-516.4,-5,2.0,5.4,5.0,C[0],12)
	for i in 34: var a:=i*TAU/34; g.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3(1.4,1.0,1.3)*rng.randf_range(.7,1.2)),Vector3(63.5+cos(a)*6.4,.1,-516.4+sin(a)*6.4)),caso(R),1,.25,i)
	# la Madonnina del porto
	tondo(g,65.2,-515.6,1.9,2.6,.95,.9,C[1],8); tondo(g,65.2,-515.6,2.6,4.2,.5,.42,K[0],8); tondo(g,65.2,-515.6,4.2,4.4,.62,.62,C[0],8); var M:=Transform3D(Basis(Vector3.UP,-2.4),Vector3(65.2,4.4,-515.6)); g.cono(M,.36,.2,1.15,col(0x8fb0d0),9); g.sasso(M*Transform3D(Basis().scaled(Vector3(.26,.3,.22)),Vector3(0,1.15,0)),col(0x8fb0d0),1,.04); g.sasso(M*Transform3D(Basis().scaled(Vector3(.15,.19,.15)),Vector3(0,1.55,.02)),col(0xe0c8a8),1,.02); g.sasso(M*Transform3D(Basis().scaled(Vector3(.2,.24,.19)),Vector3(0,1.56,-.06)),col(0xe4e0d4),1,.02)
	for i in 5: P("luce",65,-515).cono(Transform3D(Basis(),Vector3(65.2+cos(i*.8+2.6)*.75,2.6,-515.6+sin(i*.8+2.6)*.75)),.045,.03,.24,col(0xffd080),5)
	lume(Vector3(64.2,3.6,-516.2),6.5,2.0)
func porto():
	for i in 16: var u:=i/15.0; var z:=lerpf(-546,-475,u); var x:=17.9+.7*sin(u*2.4); if i>1: sc(P("mondo",x,z),x-1.3,x+.5,-5,1.5,z-2.4,z+2.4,caso(C))
	for q in [[21.4,-521,.1,0],[21.6,-508,-.1,3],[21.4,-494,.05,1],[24.6,-501,.3,2],[24,-530,2.2,1]]: barca(q[0],-.45,q[1],q[2],TINTE[q[3]],1.15)
	for q in [[14.75,-513,.1,2],[15.3,-487,-.08,0]]: barca(q[0],1.62,q[1],q[2],TINTE[q[3]],1.0,.16); occupa(q[0],q[1],1.4)
	for z in [-530,-516,-503,-489]: tondo(P("mondo",18,z),17.6,z,1.5,2.05,.2,.17,FE,8)
	for i in 5: var a:=Vector3(13.0,1.6,-534+i*2.0); var L:=P("legno",a.x,a.z); trave(L,a,a+Vector3.UP*2.3,.05,LEG[1]); if i<4: for e in 4: trave(L,a+Vector3.UP*(2.1-e*.5),a+Vector3(0,1.95-e*.5,2),.012,col(0x506064),3)
func _init():
	var t0:=Time.get_ticks_msec(); comincia("peschici",-52.0,-700.0,622,1601); K=[col(0xe9e1d2),col(0xded4c2),col(0xefe9dd),col(0xd8ccb8)]; C=[col(0xc4b594),col(0xb4a586),col(0xcfc2a4)]
	var ve:=[["res://strumenti/origine/griglia_peschici.bin",VG,-35.0,72.0,-700.0,-380.2,0.0]]; VE=ve; griglia(); So=S.duplicate(); VE=[]; forme(); griglia(); Sn=S.duplicate(); Qn=Q.duplicate(); VE=ve; griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	nome="borgo"; mat_di.roccia=mat_di.mondo; varchi(); molo(); porto()
	for q in [[-28.4,-525.6,-.1,1,3.3],[-15.6,-516,-.2,1,3.0],[-22.4,-539.4,1,.6,3.0],[-.6,-446.9,1,0,3.0],[-32.2,-455.8,.6,1,3.5]]: arcata(q[0],q[1],Vector2(q[2],q[3]),q[4]+.35)
	fiaccola(Vector3(15.2,3.4,-474.2),Vector3(0,0,-1)); lume(Vector3(16,3.6,-500),7,1.2)
	var vu:=func(x,z,y):
		if leggi(So,x,z)>-2.0 or leggi(Sn,x,z)<-1.2 or x>17.5: return []
		var n:=gradiente(x,z); if ah(x-n.x*5,z-n.y*5)<y-6.5 or ah(x-n.x*2.5,z-n.y*2.5)<.6 or ah(x-n.x*5,z-n.y*5)>y+6: return []
		return [3.4,4.2] if rng.randf()<.35 else [5.4,6.8]
	schiera(vu,casa); ripari(); pavimenti(); erba(); terreno(-56,22,-566,-424,1.0,mat_di.mondo,terra_c)
	for q in [[-30,-533.6,-27,-533,19.4],[-18,-524,-13.4,-525,16.4],[-37.6,-467,-34,-465.4,31.0]]: panni(Vector3(q[0],q[4],q[1]),Vector3(q[2],q[4]+.2,q[3]))
	fico_d_india(-40.6,ah(-40.6,-463.5),-463.5,1.1); fico_d_india(-24.6,ah(-24.6,-438),-438,1.0); fico_d_india(18.0,ah(17,-466),-465,.9)
	fronde(16.0); solo_pezzi=true; finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
