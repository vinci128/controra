extends "costruttore.gd"
# Allarga Peschici: porto e molo, Via Marina, Via Porta di Basso, Vico Storto, Via le Ripe. Non tocca peschici.tscn: scrive scene/zone/borgo.tscn (caricata insieme a Peschici), risorse/zone/borgo_*, dati/griglia_peschici.bin
# e apre i varchi nelle risorse peschici_* (case, muretti, terreno, erba), sempre a partire dagli originali in strumenti/origine/peschici. Uso (scheda video): godot --path . -s strumenti/costruisci_borgo.gd [-- griglia]
# Da Google Maps: qui il nord e' +z e l'ovest +x. Il porto sta a ponente sotto il paese, Via le Ripe corre sull'orlo di levante fino al castello, le vie di basso stanno fra la scalinata e la Torre del Ponte.
# Da OpenStreetMap: Piazza del Popolo col Purgatorio, Via Castello, Arco Zaffarano, Vico Bello e Vico Stella, accorciati e ravvicinati perche' il borgo del gioco e' piu' piccolo di quello vero.
# Le altezze: la Chiesa Madre e' il punto piu' alto del centro storico, poi si scende al Purgatorio e al castello (SRTM: 82, 80 e 56 m). Il mondo di prima aveva il contrario: `LIV` dice di quanto si alza o si abbassa in ogni punto,
# e prima di costruire si spostano mesh, griglia, erba, foglie e luci. Le case si muovono intere, il terreno si piega. Dislivelli ridotti come le distanze.
# Inventati: i tornanti di Via Marina (di la' in realta' c'e' la strada carrabile), Vico della Marina, la larghezza delle vie.
const VG:={x0=-35,z0=-700.0,w=536,h=1601}; const OR:="res://strumenti/origine/peschici/"; const RI:="res://risorse/zone/"; const LAR:=7.0
var So0:PackedFloat32Array; var So:PackedFloat32Array; var Qo:PackedFloat32Array; var Sn:PackedFloat32Array; var Qn:PackedFloat32Array; var K:=[]; var C:=[]
const AX:=-56.0; const AZ:=-566.0; const AP:=.3; const AW:=270; const AH:=480 # il terreno di prima, a quadretti
var Ah:PackedFloat32Array; var Ac:PackedColorArray
# [x, z, metri in piu' o in meno], lungo le strade di prima e quelle nuove
const LIV:=[[[1,-541,0],[-1,-536,.2],[1,-528,.8],[-3,-516,1.8],[-5,-510,2.5],[-2,-504,3.2],[1,-497,4.2],[-2,-489,5.4],[-5,-484,6.3],[-8,-480,7.0],[-12,-477,7.6],[-17,-476,7.4],[-20,-474,6.8],[-19.4,-470.1,5.75],[-14,-467,4.0],[-10,-464,2.6],[-6,-458,.9],[-5.5,-451,-1.0],[-6,-447,-2.2],[-4,-441,-3.6],[-3,-436,-4.5],[-1,-433,-5]],
	[[-13,-544,0],[-19.5,-547.2,.3],[-26,-541.6,1.4],[-29,-530,2.6],[-27.4,-518,4.4],[-22,-510.4,6.7],[-19.8,-503.8,8.0],[-20,-499,9]],[[-8,-510,2.8],[-14,-511.6,3.2],[-16.4,-521,3.2],[-14,-530,2.6],[-18.6,-537,1.9],[-25,-541.2,1.4]],
	[[-26.5,-479.6,9],[-35,-477.4,5.5],[-39,-470,1.3],[-37.2,-462.5,-2.2],[-29,-451.5,-3.7],[-21.5,-442,-4.9],[-13,-437.4,-4.9],[-4.6,-433.6,-4.9]],[[-23,-468.4,3.2],[-26,-466,2.8],[-24.4,-462.6,2.5],[-21.6,-456,0],[-20,-450,-2.7],[-20.5,-445.6,-4.8]],[[-18.8,-452.6,-1.5],[-10.3,-452.6,-.6]]]
const LX:=-100; const LZ:=-600; const LW:=141; const LH:=241; var Liv:PackedFloat32Array
func livelli(): # fra un punto fissato e l'altro il terreno si tende come una tela
	Liv.resize(LW*LH); var F:=PackedByteArray(); F.resize(LW*LH); var me:=func(x:float,z:float,v:float): var k:=clampi(roundi(z)-LZ,0,LH-1)*LW+clampi(roundi(x)-LX,0,LW-1); Liv[k]=v; F[k]=1
	for L in LIV:
		for i in L.size()-1:
			var n:=int(Vector2(L[i+1][0]-L[i][0],L[i+1][1]-L[i][1]).length())+1
			for j in n+1: var u:=float(j)/n; me.call(lerpf(L[i][0],L[i+1][0],u),lerpf(L[i][1],L[i+1][1],u),lerpf(L[i][2],L[i+1][2],u))
	for j in LH: for i in LW:
		var x:=LX+i; var z:=LZ+j
		if x<=-78 or z<=-556 or x>=13 and z<=-449: me.call(x,z,0.0)
		elif z>=-434: me.call(x,z,-5.0)
		elif x>=-48 and x<=-18 and z>=-498 and z<=-481: me.call(x,z,9.0) # la piazza e la chiesa, in piano
	for p in [[24,20],[8,60],[3,60],[1,160]]: # prima a maglie larghe, poi fini
		var s:int=p[0]
		for q in p[1]: for j in range(1,LH-1): for i in range(1,LW-1):
			var k:=j*LW+i; if F[k]: continue
			Liv[k]=(Liv[j*LW+maxi(0,i-s)]+Liv[j*LW+mini(LW-1,i+s)]+Liv[maxi(0,j-s)*LW+i]+Liv[mini(LH-1,j+s)*LW+i])*.25
func dislivello(x:float,z:float)->float:
	var u:=clampf(x-LX,0,LW-1.01); var v:=clampf(z-LZ,0,LH-1.01); var i:=int(u); var j:=int(v); u-=i; v-=j; var k:=j*LW+i
	return lerpf(lerpf(Liv[k],Liv[k+1],u),lerpf(Liv[k+LW],Liv[k+LW+1],u),v)
var STRADA:={} # gradini, pianerottoli e muretti della strada vecchia: non sono case, anche se piegandosi diventano alti
func quanto(a:AABB)->float: # una casa sta alla quota della via su cui si affaccia
	var s:=0.0; var n:=0; var c:=a.get_center()
	for i in 7: for j in 7:
		var x:=a.position.x+a.size.x*i/6; var z:=a.position.z+a.size.z*j/6; var q:=leggi(So0,x,z); if q>-1.6 and q<.3: s+=dislivello(x,z); n+=1
	return s/n if n>1 else dislivello(c.x,c.z)
func alza(V:PackedVector3Array,pez:Dictionary,te:int)->PackedVector3Array: # le case intere, con quello che hanno addosso; il terreno punto per punto
	var sc_:={}; var ca:=[]
	for k in pez:
		if k==te: continue
		var a:=AABB(V[pez[k][0]],Vector3.ZERO); for i in pez[k]: for e in 3: a=a.expand(V[i+e])
		sc_[k]=a; if a.size.y>2.6 and minf(a.size.x,a.size.z)>1.8 and maxf(a.size.x,a.size.z)<22: ca.append([k,a,quanto(a)])
	for k in pez:
		if k!=te:
			var a:AABB=sc_[k]; var c:=a.get_center(); var d:=dislivello(c.x,c.z); var mig:=1e9
			if a.size.y<2.2 and leggi(So0,c.x,c.z)>-2.2 and a.position.y<leggi(Qo,c.x,c.z)-d+.7: # gradini e muretti della strada seguono il pendio
				STRADA[k]=1
				for i in pez[k]: for e in 3: V[i+e].y+=dislivello(V[i+e].x,V[i+e].z)
				continue
			for q in ca: if q[0]==k: d=q[2]
			if a.size.x*a.size.z<60: # addosso a quale casa sta: la piu' vicina al muro
				for q in ca:
					var b:AABB=q[1]; if q[0]!=k and (b.size.x*b.size.z<=a.size.x*a.size.z or a.size.y>2.6 and minf(a.size.x,a.size.z)>1.8 and a.position.y<b.position.y+1.5): continue
					if c.y<b.position.y-.3 or c.y>b.end.y+2.5 or not b.grow(.9).has_point(Vector3(c.x,b.get_center().y,c.z)): continue
					var m:float=Vector2(c.x-b.get_center().x,c.z-b.get_center().z).length()/(b.size.x+b.size.z); if m<mig: mig=m; d=q[2]
			if maxf(a.size.x,a.size.z)<14: for i in pez[k]: for e in 3: V[i+e].y+=d
			if maxf(a.size.x,a.size.z)<14: continue
		for i in pez[k]: for e in 3:
			var v:=V[i+e]; var y:=v.y+dislivello(v.x,v.z); if k==te and leggi(So0,v.x,v.z)>-1.2: y=minf(y,leggi(Qo,v.x,v.z)-.12) # la terra non copre il selciato
			V[i+e].y=y
	return V
const SCENA:={Piano1=27.01,Lume1=5.452432,Lume2=7.108462,Lume3=9.300616,Lume4=10.25901,Lume5=13.49661,Lume6=12.43176,Lume7=15.18844,Lume8=17.04315,Lume9=24.98942,Lume10=26.20144,Lume11=25.01213,Lume12=26.20483,F5=18.0,F8=26.6,N2=29.5} # altezze di prima in peschici.tscn
func scena_():
	var f:="res://scene/zone/peschici.tscn"; var L:=FileAccess.get_file_as_string(f).split("\n"); var nome_:=""
	for i in L.size():
		if L[i].begins_with("[node name=\""): nome_=L[i].get_slice("\"",1)
		elif L[i].begins_with("transform = Transform3D(") and SCENA.has(nome_): var q:=L[i].trim_prefix("transform = Transform3D(").trim_suffix(")").split(","); q[10]=" "+str(snappedf(SCENA[nome_]+dislivello(float(q[9]),float(q[11])),.0001)); L[i]="transform = Transform3D(%s)"%",".join(q); nome_=""
	FileAccess.open(f,FileAccess.WRITE).store_string("\n".join(L))
# della strada vecchia restano il Largo, la Torre del Ponte e la baia: la scalinata si rifa' dritta
func resta(x:float,z:float)->bool: return z<-547.0 or z>-434.4 or x<-14.5 and z<-482.4
const NODI:=[[5.5,-548.2,2.3],[-5.5,-540.2,5.9],[4.0,-524.0,9.0],[-7.9,-510.0,14.0],[1.8,-495.0,17.9],[-7.5,-480.5,23.4],[-15.2,-474.4,26.0]]
func scalinata(): # rampe dritte fra un pianerottolo e l'altro, poi la discesa al castello
	for i in NODI.size()-1:
		var a:=Vector2(NODI[i][0],NODI[i][1]); var b:=Vector2(NODI[i+1][0],NODI[i+1][1]); var d:=(b-a).normalized()*2.2; if i==0: a-=d
		var ya:float=NODI[i][2]; var yb:float=NODI[i+1][2]; via(a.x+d.x,a.y+d.y,b.x-d.x,b.y-d.y,4.6,ya,yb,{passi=roundi((yb-ya)/.165)})
	via(-14.0,-472.5,-8.1,-463.4,4.4,26.0,23.7,{passi=14}); strada([[-7,-461.5,23.7],[-6.2,-447,22.4],[-2.6,-433.8,21.65]],4.6)
	for q in NODI.slice(1)+[[-7.0,-461.5,23.7]]: di(q[0],q[1],2.5,q[2])
	via(-15.2,-474.4,-20.6,-474.4,4.4,26.0,26.45)
func forme():
	scalinata()
	for q in [[41.1,-600.5,-.96,-.28],[30.7,-615.5,-.57,.82],[46.4,-622.6,-.87,-.49],[31.4,-578.1,-.43,-.9],[17.7,-585.8,-.82,.57]]: for k in [-1.5,0,1.5]: buco_t(q[0]+q[2]*k,q[1]+q[3]*k,.8) # le barche vecchie della baia
	# porto: la banchina e il molo con la Madonnina
	strada([[9.5,-549,1.9],[13.5,-540,1.7],[15.4,-524,1.6],[16,-506,1.6],[16.4,-490,1.6],[16.2,-479,1.8]],4.6); di(15.6,-478,3.6,1.8); di(16,-500,4.2,1.6)
	strada([[14,-541,1.7],[21,-540,1.9],[29,-536,2.0],[40,-528,2.0],[52,-521,2.0],[62,-517,2.0]],3.6); di(63.5,-516.4,4.4,2.1)
	# Via Marina
	strada([[15.4,-476.4,1.8],[14.6,-463.5,6.4],[13.4,-452.4,11.0]],3.2); di(12.6,-451.4,2.3,11.2); strada([[12,-452,11.2],[6.4,-457.4,14.6]],3.0); di(5.6,-456.8,2.2,14.8); via(5.2,-456,3.2,-448.6,3.0,14.8,19.4,{passi=24}); di(2.8,-447.2,2.2,19.6); via(1.6,-447,-5.4,-446.6,3.0,19.8,22.3,{passi=13}); via(-3.4,-446.8,-4.4,-446.7,3.0,21.59,21.95)
	# Vico della Marina: dalla scalinata al porto, cosi' Via Marina non e' una strada a parte
	strada([[5.0,-524.8,9.0],[8.4,-523.2,8.5],[9.6,-512,4.4],[10.6,-505,1.75],[13.6,-501.5,1.62]],3.0)
	# Via Porta di Basso, Vico Storto, la scala che li unisce
	strada([[-7.2,-541,5.9],[-13,-544,7.8],[-19.5,-547.2,10.3],[-26,-541.6,13.6],[-29,-530,17.6],[-27.4,-518,21.2],[-22,-510.4,23.4],[-19.8,-503.8,24.6]],3.3); di(-26.6,-541,3.4,13.6)
	strada([[-8.6,-510.3,14.0],[-14,-511.6,14.9],[-16.4,-521,14.8],[-14,-530,13.6],[-18.6,-537,13.2],[-25,-541.2,13.5]],3.0); via(-16.8,-520.4,-26.6,-518.4,2.8,14.8,21.1,{passi=32})
	# Via le Ripe
	strada([[-26,-475,26.5],[-35.8,-475,26.6],[-39,-470,26.3],[-37.2,-462.5,25.6],[-30.4,-452,24.6],[-21.5,-442,23.2],[-13,-437.4,22.4],[-4.6,-433.6,21.7]],3.5); di(-36.4,-461.4,3.6,25.5); di(-21,-441.4,3.4,23.1)
	buco_t(65.2,-515.6,.9)
	# dalla pianta di OpenStreetMap: Piazza del Popolo, Via Castello verso il castello, Arco Zaffarano e Vico Stella su Via le Ripe, Vico Bello sulla strada vecchia
	# la piazza e' una via larga e dritta, dal Largo verso il castello. Il Purgatorio sta a ponente, il palazzo la chiude in fondo: Via Castello passa alla sua sinistra, Arco Zaffarano alla destra
	re(-29.2,-18.8,-483,-480.4,27.05); re(-27.6,-20.2,-481.5,-456.2,27.1,25.0); buco_t(-21.4,-459.3,1.1); buco_t(-20.6,-460.7,1.0); via(-19.9,-466.2,-21.8,-460.2,1.8,25.8,25.33)
	strada([[-22.6,-457.4,25.1],[-17.6,-455.0,24.6],[-16.6,-451,24.2],[-16.6,-445,23.5],[-18.6,-440.9,23.1]],2.8); via(-27,-458.7,-34,-457.6,2.6,25.2,25.2)
	via(-16.6,-452.8,-8,-452.8,2.6,24.3,22.95,{passi=8}); strada([[-27,-467.6,26.0],[-37.5,-467.2,26.1]],2.4)
	for q in TAVOLI: buco_t(q[0],q[1],.55)
const TAVOLI:=[[-26.6,-470.6],[-26.6,-464.6],[-26.5,-461.8]]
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
	for i in ["m2","m1","0","1"]: for j in ["m12","m11","m10","m9","m8"]:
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
	# sotto la strada vecchia la terra si spezza piu' fina, cosi' piegandosi la segue
	var nu:=[]; var pila_:=[]; for i in pez[te]: pila_.append([V[i],V[i+1],V[i+2],i])
	while pila_.size():
		var p:Array=pila_.pop_back(); var j:=-1; var ml:=1.1
		for e in 3: var m:Vector3=(p[e]+p[(e+1)%3])/2; var l:float=p[e].distance_to(p[(e+1)%3]); if l>ml and leggi(So0,m.x,m.z)>-3.0-l*.5: ml=l; j=e
		if j>=0: var h:Vector3=(p[j]+p[(j+1)%3])/2; pila_.append([p[j],h,p[(j+2)%3],p[3]]); pila_.append([h,p[(j+1)%3],p[(j+2)%3],p[3]]); continue
		nu.append(V.size()); var o:int=p[3]; for e in 3: V.append(p[e]); KC.append(KC[o])
		da.append(da[o/3])
	pez[te]=nu; V=alza(V,pez,te); rupe(V,pez[te])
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
		if STRADA.has(k) or a.size.y<2.2 or maxf(a.size.x,a.size.z)<2.6 or minf(a.size.x,a.size.z)<1.6 or a.position.x>24: continue
		var n:=Vector2.ZERO
		for i in pez[k]: var m:=(V[i+1]-V[i]).cross(V[i+2]-V[i]).normalized(); if absf(m.y)<.1: n=Vector2(m.x,m.z).normalized(); break
		if n==Vector2.ZERO: continue
		var t:=n.orthogonal(); var r:=Rect2(Vector2(1e9,1e9),Vector2.ZERO); var ini:=true
		for i in pez[k]: for e in 3: var p:=Vector2(V[i+e].x,V[i+e].z); var q:=Vector2(p.dot(n),p.dot(t)); r=Rect2(q,Vector2.ZERO) if ini else r.expand(q); ini=false
		var toc:=false
		for u in int(r.size.x/.4)+2: for v in int(r.size.y/.4)+2:
			var q:=r.position+Vector2(minf(u*.4,r.size.x),minf(v*.4,r.size.y)); var p:=n*q.x+t*q.y; var so:=leggi(So0,p.x,p.y); if leggi(Sn,p.x,p.y)>(.45 if so>-1.6 else -.25) and so<-.3 and a.end.y>leggi(Qn,p.x,p.y)+.3: toc=true
		if Rect2(-34,-476,22,24.5).has_point(Vector2(a.get_center().x,a.get_center().z)): toc=true
		if toc: case.append([n,t,r.grow(.45),a]); via_[k]=1; print("via la casa ",a.get_center().round()," ",a.size.round())
	for k in sca: var c:Vector3=sca[k].get_center(); if Vector2(c.x+20.6,c.z+506.4).length()<3.8 and KC[pez[k][0]].r<.2: via_[k]=1; tolti+=1 # il portone chiuso sotto l'arco
	for k in sca:
		var c:Vector3=sca[k].get_center(); for h in case: if (h[2] as Rect2).has_point(Vector2(Vector2(c.x,c.z).dot(h[0]),Vector2(c.x,c.z).dot(h[1]))) and c.y>h[3].position.y-.5: via_[k]=1
	for k in sca: # le case che restano, per sapere cosa e' dentro e cosa fuori
		var a:AABB=sca[k]; if via_.has(k) or mura.has(k) or STRADA.has(k) or a.size.y<2.6 or minf(a.size.x,a.size.z)<1.8 or maxf(a.size.x,a.size.z)>22: continue
		var n:=Vector2.ZERO; for i in pez[k]: var m:=(V[i+1]-V[i]).cross(V[i+2]-V[i]).normalized(); if absf(m.y)<.1: n=Vector2(m.x,m.z).normalized(); break
		if n==Vector2.ZERO: continue
		var t:=n.orthogonal(); var lo:=Vector2(1e9,1e9); var hi:=-lo
		for i in pez[k]: for e in 3: var p:=Vector2(V[i+e].x,V[i+e].z); var q:=Vector2(p.dot(n),p.dot(t)); lo=lo.min(q); hi=hi.max(q)
		MURI.append([n,t,Rect2(lo,hi-lo).grow(-.05),a.position.y,a.end.y])
	for k in sca: # il quartiere della piazza si rifa', e dalla scalinata vecchia se ne vanno i gradini (restano i vasi) e il cartello che stava in mezzo
		var a:AABB=sca[k]; var c:=a.get_center()
		if STRADA.has(k) and not resta(c.x,c.z) and maxf(a.size.x,a.size.z)>.9 or Vector2(c.x+15.8,c.z+474.6).length()<1.5 and a.size.y<3: via_[k]=1
	for k in sca: if sca[k].get_center().distance_to(Vector3(-16.2,16.4,-383.6))<1.0: via_[k]=1 # il masso d'angolo, senza parete dietro
	var sosp:=0
	for k in sca: var c:Vector3=sca[k].get_center(); if Vector2(c.x+9.2,c.z+455.1).length()<.5 and sca[k].size.length()<1.2: via_[k]=1 # il vaso di una finestra che non c'e' piu'
	for k in sca: # balconi, ringhiere e imposte delle case tolte, se nessuna casa rimasta li tiene
		var a:AABB=sca[k]; if via_.has(k) or mura.has(k) or STRADA.has(k) or maxf(a.size.x,maxf(a.size.y,a.size.z))>3.2: continue
		var c:=a.get_center(); var suo:=false; if leggi(So,c.x,c.z)>-2.2 and a.position.y<leggi(Qo,c.x,c.z)+1.9: continue # i gradini e i muretti della strada vecchia restano
		for h in case: if c.y>h[3].position.y+1.5 and c.y<h[3].end.y+2 and (h[2] as Rect2).grow(1.1).has_point(Vector2(Vector2(c.x,c.z).dot(h[0]),Vector2(c.x,c.z).dot(h[1]))): suo=true
		if not suo: continue
		for q in MURI: if c.y<q[4]+2 and c.y>q[3] and (q[2] as Rect2).grow(.85).has_point(Vector2(Vector2(c.x,c.z).dot(q[0]),Vector2(c.x,c.z).dot(q[1]))): suo=false; break
		if suo: via_[k]=1; sosp+=1
	print("pezzi rimasti in aria, tolti ",sosp)
	rifinisci(sca,pez,V,KC,via_,mura)
	# si riscrivono le mesh
	var NV:=[]; var NC:=[]; for f in F: NV.append(PackedVector3Array()); NC.append(PackedColorArray())
	for k in pez:
		if via_.has(k): continue
		var ca:bool=k!=te and not mura.has(k) and not STRADA.has(k) and sca[k].size.y>2.2 and minf(sca[k].size.x,sca[k].size.z)>1.4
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
# sotto il castello i massi stavano su un piano dritto e la parete rientrava: in alto restavano 4 metri di vuoto. La parete arriva fino a loro
func rupe(V:PackedVector3Array,L:Array):
	var tira:=func(t:float)->float: return t if t<0 or t>10 else t*.06 if t<6.5 else lerpf(.39,10,(t-6.5)/3.5)
	for i in L: for e in 3:
		var v:=V[i+e]; var p:=v; if v.y>24: continue
		if v.z>-446: p.x=lerpf(v.x,29.4-tira.call(29.4-v.x),smoothstep(-446,-435,v.z))
		if v.x>-24 and v.x<34: p.z=lerpf(v.z,-384.0-tira.call(-384.0-v.z),smoothstep(-24,-19,v.x))
		V[i+e]=p
func segna_tri(a:Vector3,b:Vector3,c:Vector3): # dove c'e' gia' qualcosa non si costruisce
	var n:=maxi(1,int(maxf(a.distance_to(b),maxf(b.distance_to(c),c.distance_to(a)))/.3))
	for i in n+1: for j in n+1-i: var p:=a+(b-a)*(float(i)/n)+(c-a)*(float(j)/n); if not fuori_mappa(p.x,p.z): occ[_i(p.x,p.z)]=1
func erba(): # via i ciuffi dalle strade e da sotto le case nuove
	var tot:=0
	for f in DirAccess.get_files_at(RI):
		if not (f.begins_with("peschici_erba") or f.begins_with("peschici_papaveri") or f.begins_with("peschici_foglie")): continue
		var p:=f.trim_suffix(".res").split("_"); var fo:=p[1]=="foglie"; var la:=24.0 if fo else 28.0; var cx:=int(p[2])*la+la/2; var cz:=int(p[3])*la+la/2; if cx<-92 or cx>40 or cz<-580 or cz>-370: continue
		var m:=originale(f) as MultiMesh; var L:=[]
		for i in m.instance_count:
			var t:=m.get_instance_transform(i); var x:=t.origin.x+cx; var z:=t.origin.z+cz; var s:=leggi(Sn,x,z)
			if not fo and (s>-.5 or s>-LAR and nuove.has(_i(x,z))): tot+=1; continue
			if s>-LAR and not fo: t.origin.y=_qt(x,z,.9)-.02
			else: t.origin.y+=dislivello(x,z)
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
	if rng.randf()<.5: st(g,T,w*.28,h+.85,-d*.35,.5,2.0,.5,k); g.cono(T*Transform3D(Basis(),Vector3(w*.28,h+1.85,-d*.35)),.42,.02,.5,col(0xb0603e),4)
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
		if via_.has(k) or mura.has(k) or STRADA.has(k): continue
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
func purgatorio(): # dalle foto: facciata liscia di calce, portale di pietra del 1721 col crocifisso, due finestrelle; a destra la vela con due campane e l'orologio, fermo prima delle due. Girata di poco verso chi arriva dal Largo
	var y:=25.56; var T:=muro(-20.5,y,-462.7,Vector2(-.906,-.423)); var g:=P("mondo",-18,-462); var o:=P("sfondo",-18,-462); var k:=col(0xf3eee2); var p:Color=C[0]; var w:=7.6; var d:=6.0; var h:=6.3
	for i in 39: for j in 31: var q:=T*Vector3(-w/2+i*.2,0,-j*.2); if not fuori_mappa(q.x,q.z): nuove[_i(q.x,q.z)]=1
	for i in 5: for j in 4: var q:=T*Vector3(-3.0+i*1.5,0,-.9-j*1.4); occupa(q.x,q.z,1.0)
	g.scatola(T*Transform3D(Basis(),Vector3(0,h/2-2.5,-d/2)),Vector3(w,h+5,d),k); st(g,T,-w/2+1.1,h+.3,-.3,2.2,.6,.6,k); st(g,T,-w/2+2.6,h+.14,-.3,1.4,.28,.6,k)
	# la vela: un muro che sale a gradoni, con l'orologio sotto e due archi per le campane
	var X:=w/2-1.35; st(g,T,X,h+.75,-.35,2.7,1.5,.7,k); st(o,T,X,h+1.56,-.33,2.95,.13,.86,p); var U:=T*Transform3D(Basis(),Vector3(X,h+1.6,-.35))
	for s in [-1,1]: arco(g,U*Transform3D(Basis(),Vector3(s*.56,0,0)),1.12,2.0,.56,1.0,.5,.55,k,0,0); g.cono(U*Transform3D(Basis(),Vector3(s*.56,.72,0)),.21,.09,.38,col(0x8a6a34),8); st(P("legno",-18,-462),U,s*.56,1.14,0,.05,.12,.05,FE)
	st(g,U,0,2.14,0,1.7,.3,.55,k); st(g,U,0,2.36,0,1.0,.2,.55,k); st(P("legno",-18,-462),U,0,2.85,0,.05,.85,.05,FE); st(P("legno",-18,-462),U,0,2.95,0,.36,.05,.05,FE)
	var O:=T*Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(X+.1,h+.3,0)); g.cono(O,.72,.72,.07,col(0x2c2622),20); g.cono(O,.6,.6,.1,col(0xe6dfcf),20)
	for i in 12: o.scatola(T*Transform3D(Basis(Vector3.BACK,TAU*i/12),Vector3(X+.1,h+.3,.11))*Transform3D(Basis(),Vector3(0,.49,0)),Vector3(.05,.13,.03),FE)
	for q in [[.24,.3,-.95],[.17,.46,.35]]: o.scatola(T*Transform3D(Basis(Vector3.BACK,q[2]),Vector3(X+.1,h+.3,.125))*Transform3D(Basis(),Vector3(0,q[1]/2,0)),Vector3(.06,q[1],.03),FE)
	# il portale
	var D:=T*Transform3D(Basis(),Vector3(-.55,0,0)); st(g,D,0,1.3,.02,1.45,2.6,.1,col(0x4a2a1e)); st(o,D,0,1.3,.08,.03,2.6,.03,SC); for s in [-1,1]: for v in [.6,1.4,2.15]: st(o,D,s*.35,v,.08,.48,.55,.05,col(0x5e3626))
	for s in [-1,1]: st(o,D,s*.9,1.35,.08,.32,2.7,.26,p); st(o,D,s*.9,.16,.11,.42,.32,.32,p); st(o,D,s*.9,2.62,.11,.4,.14,.32,p)
	st(o,D,0,2.88,.08,2.3,.36,.26,p); st(o,D,0,3.14,.16,2.6,.16,.44,p); st(o,D,0,3.27,.2,2.8,.1,.54,p); st(g,D,0,.07,.4,2.3,.16,.8,p)
	for s in [-.35,.35]: g.sasso(D*Transform3D(Basis().scaled(Vector3(.1,.12,.07)),Vector3(s,2.9,.22)),K[2],1,.1) # i teschi sull'architrave
	st(o,D,0,3.5,.14,.34,.36,.2,K[2]); st(o,D,0,4.0,.12,.1,.75,.1,p); st(o,D,0,4.12,.12,.48,.1,.1,p)
	for s in [-1,1]: st(g,D,s*1.15,4.35,.015,.5,.8,.05,SC); g.sasso(D*Transform3D(Basis().scaled(Vector3(.25,.22,.03)),Vector3(s*1.15,4.75,.015)),SC,1,0)
	st(g,T,X+.1,1.05,.02,.8,2.1,.1,col(0x3a3a34)); st(o,T,X+.1,2.18,.06,1.1,.16,.18,p); st(g,T,X+.1,3.0,.02,.5,.7,.06,SC); st(o,T,1.3,1.9,.04,.5,.36,.05,p)
	for s in [-1.45,1.5]: vaso(D*Transform3D(Basis(),Vector3(s,0,.55)),1.7)
	lanterna(T*Vector3(-2.9,3.0,.05),T.basis.z); lume(T*Vector3(-.5,3.4,2.4),8,1.5)
	piazza()
func palazzo(x:float,y:float,z:float,n:Vector2,w:float,h:float,d:float,b:=0.0): # casa bianca coi balconi; b: larghezza del balcone lungo
	var T:=muro(x,y,z,n); segna(T,w,d); for i in int(w/.2)+1: for j in int(d/.2)+1: var p:=T*Vector3(-w/2+i*.2,0,-j*.2); if not fuori_mappa(p.x,p.z): nuove[_i(p.x,p.z)]=1
	casa_piana(T,w,h,d,[col(0xf3eee2),col(0xece5d6)],C); if b>0: balcone(T*Transform3D(Basis(),Vector3(0,3.5,0)),b,C)
func piazza(): # le case attorno, i tavolini vuoti, il cartello di lato
	palazzo(-25.0,25.0,-455.7,Vector2(0,-1),5.4,7.2,4.0,4.4); palazzo(-28.2,26.1,-471.0,Vector2(1,0),4.0,6.6,5.0); palazzo(-28.2,25.5,-463.1,Vector2(1,0),5.6,7.4,4.6); palazzo(-18.7,26.0,-469.6,Vector2(-1,0),4.6,3.9,4.0)
	var te:=col(0x8e2f2a); var A:=muro(-25.0,25.0,-455.7,Vector2(0,-1)); for i in 8: P("tela",-25,-456).scatola(A*Transform3D(Basis(Vector3.RIGHT,.32),Vector3(-1.9+i*.54,2.72,.62)),Vector3(.54,.04,1.3),te if i%2 else col(0xe6dcc8)) # la tenda del bar
	for q in TAVOLI:
		var y:=25.0+(-456.2-float(q[1]))*.083; var l:=P("legno",q[0],q[1]); g_tavolo(l,Vector3(q[0],y,q[1])); var b:=P("tela",q[0],q[1]); trave(l,Vector3(q[0],y+.7,q[1]),Vector3(q[0],y+2.7,q[1]),.03,LEG[1]); b.cono(Transform3D(Basis(),Vector3(q[0],y+1.25,q[1])),.16,.05,1.4,te,8) # l'ombrellone chiuso
	var c:=Vector3(-19.3,26.55,-477.5); var l:=P("legno",c.x,c.z); trave(l,c-Vector3.UP,c+Vector3.UP*2.5,.07,LEG[0]); for q in [[2.25,1],[1.85,-1]]: l.scatola(Transform3D(Basis(),c+Vector3(0,q[0],q[1]*.45)),Vector3(.07,.28,1.1),LEG[1]); l.scatola(Transform3D(Basis(Vector3.RIGHT,PI/4),c+Vector3(0,q[0],q[1]*1.0)),Vector3(.07,.2,.2),LEG[1])
func g_tavolo(l:Geo,o:Vector3):
	l.cono(Transform3D(Basis(),o+Vector3.UP*.72),.42,.42,.05,LEG[2],12); l.cono(Transform3D(Basis(),o),.2,.05,.1,FE,8); trave(l,o,o+Vector3.UP*.72,.035,FE)
	for s in [-1,1]: # due sedie impagliate
		var c:=o+Vector3(0,0,s*.72); l.scatola(Transform3D(Basis(),c+Vector3.UP*.44),Vector3(.4,.05,.4),col(0xc9a552)); for e in [-1,1]: trave(l,c+Vector3(e*.17,0,s*.17),c+Vector3(e*.17,.95,s*.2),.02,LEG[0]); trave(l,c+Vector3(e*.17,0,-s*.17),c+Vector3(e*.17,.44,-s*.17),.02,LEG[0])
		for v in [.66,.86]: l.scatola(Transform3D(Basis(),c+Vector3(0,v,s*.19)),Vector3(.36,.07,.025),LEG[0])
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
	livelli(); var ve:=[["res://strumenti/origine/griglia_peschici.bin",VG,-35.0,72.0,-700.0,-380.2,0.0]]; VE=ve; griglia(); So0=S.duplicate(); Qo=Q.duplicate(); ve[0].append(resta); griglia(); So=S.duplicate(); VE=[]; forme(); griglia(); Sn=S.duplicate(); Qn=Q.duplicate(); VE=ve; griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	nome="borgo"; mat_di.roccia=mat_di.mondo; scena_(); varchi(); molo(); porto(); purgatorio()
	for q in [[-28.4,-525.6,-.1,1,3.3],[-15.6,-516,-.2,1,3.0],[-22.4,-539.4,1,.6,3.0],[-.6,-446.9,1,0,3.0],[-27.2,-448.5,.66,.75,3.5],[-30.6,-458.1,1,-.16,2.6]]: arcata(q[0],q[1],Vector2(q[2],q[3]),q[4]+.35)
	fiaccola(Vector3(15.2,3.4,-474.2),Vector3(0,0,-1)); lume(Vector3(16,3.6,-500),7,1.2)
	var vu:=func(x,z,y):
		if leggi(So,x,z)>-2.0 or leggi(Sn,x,z)<-1.2 or x>17.5 or Rect2(-22.5,-482.5,8.5,6.5).has_point(Vector2(x,z)): return [] # l'angolo del cartello resta aperto
		var n:=gradiente(x,z); if ah(x-n.x*5,z-n.y*5)<y-6.5 or ah(x-n.x*2.5,z-n.y*2.5)<.6 or ah(x-n.x*5,z-n.y*5)>y+6: return []
		return [3.4,4.2] if rng.randf()<.35 else [5.4,6.8]
	schiera(vu,casa); ripari(); pavimenti(); erba(); terreno(-56,22,-566,-424,1.0,mat_di.mondo,terra_c)
	for q in [[-31.5,-533.8,-26.4,-532.8,21.8],[-18,-524,-13.4,-525,19.4],[-35.2,-467.8,-31.4,-465.8,28.6]]:
		panni(Vector3(q[0],q[4],q[1]),Vector3(q[2],q[4]+.2,q[3])); for u in [0,2]: var y:=maxf(quota(q[u],q[u+1]),qs(q[u],q[u+1]) if ds(q[u],q[u+1])>-.5 else -9.0); trave(P("legno",q[u],q[u+1]),Vector3(q[u],y-.4,q[u+1]),Vector3(q[u],q[4]+.45,q[u+1]),.05,LEG[1]) # il filo sta fra due pali
	fico_d_india(-40.6,ah(-40.6,-463.5),-463.5,1.1); fico_d_india(-24.2,quota(-24.2,-438.6),-438.6,1.0); fico_d_india(18.0,quota(18,-465),-465,.9)
	fronde(16.0); solo_pezzi=true; finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
