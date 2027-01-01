extends SceneTree
# Base dei costruttori di zona (costruisci_salento.gd, costruisci_terra.gd). Una lista sola di forme (FO) dice dove si cammina e a che altezza:
# da li' vengono griglia, pavimenti, muretti e case. L'ultima forma scritta vince sulla quota. Il sud e' +z, l'est e' +x: si viaggia verso sud.
var nome:=""; var X0:=0.0; var Z0:=0.0; var W:=0; var H:=0; const PA:=.2; const LA:=28.0
var FO:=[]; var BU:=[]; var VE:=[]; var R:Node3D; var pezzi:={}; var luci:=[]; var foglie:=[]; var rng:=RandomNumberGenerator.new(); var no:=FastNoiseLite.new()
var S:PackedFloat32Array; var Q:PackedFloat32Array; var TI:PackedByteArray; var CA:PackedByteArray; var occ:PackedByteArray; var mat_di:={}
var MD:Dictionary; var mbin:PackedByteArray # il mondo esportato dalla prima versione
const CHIANCHE:=0; const TERRA:=1; const ROCCIA:=2; const NIENTE:=3; const GRADINI:=4
var SC:=Geo.col(0x1c1518); var FE:=Geo.col(0x22201f); var LEG:Array[Color]=[Geo.col(0x5a4030),Geo.col(0x4a3426),Geo.col(0x6a4e38)]; var TINTE:Array[Color]=[Geo.col(0x24506e),Geo.col(0x2f5a45),Geo.col(0x7a2a20),Geo.col(0x3b2a20),Geo.col(0x3f6f8a)]
func col(h:int)->Color: return Geo.col(h)
func caso(a:Array)->Color: return a[rng.randi()%a.size()]
func salva(r:Resource,n:String)->Resource: var f:="res://risorse/zone/%s_%s.res"%[nome,n]; ResourceSaver.save(r,f,ResourceSaver.FLAG_COMPRESS); return load(f)
func mat(sh:String,n:String,o:={})->ShaderMaterial:
	var m:=ShaderMaterial.new(); m.shader=load("res://shader/%s.gdshader"%sh)
	for k in o: m.set_shader_parameter(k,o[k])
	ResourceSaver.save(m,"res://materiali/%s.tres"%n); return load("res://materiali/%s.tres"%n)
func nodo(p:Node,n:Node,nm:String)->Node: n.name=nm; p.add_child(n); return n
# ---- forme ----
func forma(d:Dictionary,o:Dictionary): d.merge(o); FO.append(d)
func re(x0:float,x1:float,z0:float,z1:float,ya:float,yb=null,asse:=0,o:={}): forma({k="re",x0=x0,x1=x1,z0=z0,z1=z1,ya=ya,yb=yb if yb!=null else ya,asse=asse},o)
func di(cx:float,cz:float,r:float,y:float,o:={}): forma({k="di",x0=cx-r,x1=cx+r,z0=cz-r,z1=cz+r,cx=cx,cz=cz,r=r,ya=y,yb=y},o)
func via(ax:float,az:float,bx:float,bz:float,w:float,ya:float,yb=null,o:={}):
	var a:=Vector2(ax,az); var b:=Vector2(bx,bz); var h:=w/2; forma({k="via",a=a,b=b,l=(b-a).length(),d=(b-a).normalized(),w=w,ya=ya,yb=yb if yb!=null else ya,x0=minf(ax,bx)-h,x1=maxf(ax,bx)+h,z0=minf(az,bz)-h,z1=maxf(az,bz)+h},o)
# piu' tratti di fila: [x,z,y], con le svolte arrotondate
func strada(P:Array,w:float,o:={}):
	var h:=w/2; var xs:=P.map(func(q): return float(q[0])); var zs:=P.map(func(q): return float(q[1])); forma({k="pol",P=P.map(func(q): return Vector3(q[0],q[2],q[1])),w=w,ya=P[0][2],yb=P[-1][2]+1e-4,x0=xs.min()-h,x1=xs.max()+h,z0=zs.min()-h,z1=zs.max()+h},o)
func _lungo(f:Dictionary,x:float,z:float)->Vector2: # [distanza dalla linea di mezzo, quota]
	var p:=Vector2(x,z); var r:=Vector2(1e9,0)
	for i in f.P.size()-1: var a:Vector3=f.P[i]; var b:Vector3=f.P[i+1]; var u:=Vector2(a.x,a.z); var v:=Vector2(b.x,b.z)-u; var t:=clampf((p-u).dot(v)/v.length_squared(),0,1); var d:=(u+v*t-p).length(); if d<r.x: r=Vector2(d,lerpf(a.y,b.y,t))
	return r
func buco(x0:float,x1:float,z0:float,z1:float): BU.append([x0,x1,z0,z1,0.0])
func buco_t(cx:float,cz:float,r:float): BU.append([cx-r,cx+r,cz-r,cz+r,r])
func alt(f:Dictionary,x:float,z:float)->float:
	if f.k=="di" or f.ya==f.yb: return f.ya
	if f.k=="pol": return _lungo(f,x,z).y
	if f.k=="via": return lerpf(f.ya,f.yb,clampf((Vector2(x,z)-f.a).dot(f.d)/f.l,0,1))
	return lerpf(f.ya,f.yb,clampf((x-f.x0)/(f.x1-f.x0) if f.asse==1 else (z-f.z0)/(f.z1-f.z0),0,1))
func lontano(f:Dictionary,x:float,z:float)->float: # distanza dalla forma, 0 se dentro
	if f.k=="di": return maxf(0,Vector2(x-f.cx,z-f.cz).length()-f.r)
	if f.k=="pol": return maxf(0,_lungo(f,x,z).x-f.w/2)
	if f.k=="via": var p:Vector2=Vector2(x,z)-f.a; var t:=p.dot(f.d); return Vector2(maxf(0,maxf(-t,t-f.l)),maxf(0,absf(p.dot(f.d.orthogonal()))-f.w/2)).length()
	return Vector2(maxf(0,maxf(f.x0-x,x-f.x1)),maxf(0,maxf(f.z0-z,z-f.z1))).length()
# ---- griglia ----
func _i(x:float,z:float)->int: return clampi(int((z-Z0)/PA+.5),0,H-1)*W+clampi(int((x-X0)/PA+.5),0,W-1)
func fuori_mappa(x:float,z:float)->bool: return x<X0 or z<Z0 or x>=X0+W*PA or z>=Z0+H*PA
func ds(x:float,z:float)->float: return -9.0 if fuori_mappa(x,z) else S[_i(x,z)]
func qs(x:float,z:float)->float: return Q[_i(x,z)]
func dislivello(_x:float,_z:float)->float: return 0.0 # quanto si alza la griglia di prima (borgo)
func griglia():
	var N:=W*H; var m:=PackedByteArray(); m.resize(N); Q.resize(N); TI.resize(N); CA.resize(N); occ.resize(N); TI.fill(9)
	for f in FO:
		var ti:int=GRADINI if f.has("passi") else f.get("suolo",CHIANCHE)
		for j in range(maxi(0,int((f.z0-Z0)/PA)),mini(H,int((f.z1-Z0)/PA)+2)):
			for i in range(maxi(0,int((f.x0-X0)/PA)),mini(W,int((f.x1-X0)/PA)+2)):
				var x:=X0+i*PA; var z:=Z0+j*PA
				if lontano(f,x,z)>.001: continue
				var k:=j*W+i; m[k]=1; Q[k]=alt(f,x,z)+(no.get_noise_2d(x*1.6,z*1.6)*f.onda if f.has("onda") else 0.0); TI[k]=ti; CA[k]=f.get("porta",0)
	for v in VE: # pezzi della griglia di prima: [file, zona di json, x0,x1,z0,z1, dz]
		var g:Dictionary=v[1]; var B:=FileAccess.get_file_as_bytes(v[0]).decompress_dynamic(-1,FileAccess.COMPRESSION_GZIP)
		for j in range(int((v[4]-g.z0)/PA),int((v[5]-g.z0)/PA)+1):
			for i in range(int((v[2]-g.x0)/PA),int((v[3]-g.x0)/PA)+1):
				if i<0 or j<0 or i>=g.w or j>=g.h: continue
				var o:int=(j*int(g.w)+i)*4
				if B.decode_s8(o)<=0 or v.size()>7 and not v[7].call(g.x0+i*PA,g.z0+j*PA): continue
				var k:=_i(g.x0+i*PA,g.z0+j*PA+v[6]); m[k]=1; Q[k]=B.decode_s16(o+2)*.01+dislivello(g.x0+i*PA,g.z0+j*PA+v[6]); CA[k]=B[o+1]; TI[k]=NIENTE
	for b in BU:
		for j in range(maxi(0,int((b[2]-Z0)/PA)),mini(H,int((b[3]-Z0)/PA)+2)):
			for i in range(maxi(0,int((b[0]-X0)/PA)),mini(W,int((b[1]-X0)/PA)+2)):
				if b[4]==0 or Vector2(X0+i*PA-(b[0]+b[1])/2,Z0+j*PA-(b[2]+b[3])/2).length()<b[4]: m[j*W+i]=0
	for giro in 40: # terra e roccia non fanno scalini: dove due tratti non combaciano la quota si spiana
		var cam:={}
		for j in range(1,H-1):
			for i in range(1,W-1):
				var k:=j*W+i
				if not m[k] or TI[k] not in [TERRA,ROCCIA]: continue
				for e in [1,W]:
					if m[k+e] and absf(Q[k]-Q[k+e])>.14:
						for u in [k,k+e]: if TI[u] in [TERRA,ROCCIA]: cam[u]=1
		if cam.is_empty(): break
		for k in cam:
			var s:=0.0; var n:=0
			for e in [0,1,-1,W,-W]: if m[k+e]: s+=Q[k+e]; n+=1
			cam[k]=s/n
		for k in cam: Q[k]=cam[k]
	var a:=distanze(m,false); var c:=distanze(m,true); S.resize(N)
	for i in N: S[i]=((a[i]-.5) if m[i] else (.5-c[i]))*PA
	var t:=S.duplicate()
	for j in range(1,H-1):
		for i in range(1,W-1):
			var k:=j*W+i
			if absf(S[k])<1.2: t[k]=(S[k]*4+(S[k-1]+S[k+1]+S[k-W]+S[k+W])*2+S[k-W-1]+S[k-W+1]+S[k+W-1]+S[k+W+1])/16
	S=t; var K:=m.duplicate(); var fr:=[]
	for i in N: if m[i]: fr.append(i)
	for giro in 9: # quota e tipo si allargano oltre il bordo
		var nu:=[]
		for k in fr:
			var i:int=k%W; var j:int=k/W
			for e in [[-1,0],[1,0],[0,-1],[0,1]]:
				var u:int=i+e[0]; var v:int=j+e[1]
				if u<0 or v<0 or u>=W or v>=H or K[v*W+u]: continue
				K[v*W+u]=1; Q[v*W+u]=Q[k]; TI[v*W+u]=TI[k]; nu.append(v*W+u)
		fr=nu
	var o:=PackedByteArray(); o.resize(N*4)
	for i in N: o.encode_s8(i*4,clampi(roundi(t[i]*16),-127,127)); o[i*4+1]=CA[i]; o.encode_s16(i*4+2,clampi(roundi(Q[i]*100),-32000,32000))
	var fi:=FileAccess.open("res://dati/griglia_%s.bin"%nome,FileAccess.WRITE); fi.store_buffer(o.compress(FileAccess.COMPRESSION_GZIP)); fi.close()
	var js:=FileAccess.get_file_as_string("res://dati/gioco.json"); var d:Dictionary=JSON.parse_string(js); var g:Dictionary=d.griglie[nome]
	if int(g.x0*10)!=int(X0*10) or int(g.z0)!=int(Z0) or int(g.w)!=W or int(g.h)!=H: push_error("griglie.%s in dati/gioco.json va messa a x0 %s z0 %s w %d h %d"%[nome,X0,Z0,W,H])
	print("griglia ",W,"x",H)
func distanze(m:PackedByteArray,pieni:bool)->PackedFloat32Array:
	var N:=W*H; var D:=PackedFloat32Array(); D.resize(N)
	for i in N: D[i]=0.0 if (m[i]!=0)==pieni else 99.0
	for j in H:
		for i in W:
			var k:=j*W+i; var d:=D[k]
			if d==0: continue
			if i>0: d=minf(d,D[k-1]+1)
			if j>0:
				d=minf(d,D[k-W]+1)
				if i>0: d=minf(d,D[k-W-1]+1.4142)
				if i<W-1: d=minf(d,D[k-W+1]+1.4142)
			D[k]=d
	for j in range(H-1,-1,-1):
		for i in range(W-1,-1,-1):
			var k:=j*W+i; var d:=D[k]
			if d==0: continue
			if i<W-1: d=minf(d,D[k+1]+1)
			if j<H-1:
				d=minf(d,D[k+W]+1)
				if i>0: d=minf(d,D[k+W-1]+1.4142)
				if i<W-1: d=minf(d,D[k+W+1]+1.4142)
			D[k]=d
	return D
# ---- pezzi ----
func P(tipo:String,x:float,z:float)->Geo:
	var k:=("%s_%d_%d"%[tipo,int(floor(x/LA)),int(floor(z/LA))]).replace("-","m")
	if not pezzi.has(k): var g:=Geo.new(false,hash(k)); g.varia=.045; pezzi[k]=g
	return pezzi[k]
func quad(g:Geo,a:Vector3,b:Vector3,c:Vector3,d:Vector3,k:Color): g.tri(a,b,d,k); g.tri(b,c,d,k)
func sc(g:Geo,x0:float,x1:float,y0:float,y1:float,z0:float,z1:float,k:Color): g.scatola(Transform3D(Basis(),Vector3((x0+x1)/2,(y0+y1)/2,(z0+z1)/2)),Vector3(x1-x0,y1-y0,z1-z0),k)
func st(g:Geo,T:Transform3D,x:float,y:float,z:float,sx:float,sy:float,sz:float,k:Color): g.scatola(T*Transform3D(Basis(),Vector3(x,y,z)),Vector3(sx,sy,sz),k)
# base al centro del muro, z verso chi guarda (n)
func muro(x:float,y:float,z:float,n:Vector2)->Transform3D: return Transform3D(Basis(Vector3(n.y,0,-n.x),Vector3.UP,Vector3(n.x,0,n.y)),Vector3(x,y,z))
func occupa(x:float,z:float,r:float):
	for j in range(maxi(0,int((z-r-Z0)/PA)),mini(H,int((z+r-Z0)/PA)+1)):
		for i in range(maxi(0,int((x-r-X0)/PA)),mini(W,int((x+r-X0)/PA)+1)): if Vector2(X0+i*PA-x,Z0+j*PA-z).length()<r: occ[j*W+i]=1
func occupa_r(x0:float,x1:float,z0:float,z1:float):
	for j in range(maxi(0,int((z0-Z0)/PA)),mini(H,int((z1-Z0)/PA)+1)):
		for i in range(maxi(0,int((x0-X0)/PA)),mini(W,int((x1-X0)/PA)+1)): occ[j*W+i]=1
func arc(x:float,w:float,k:float)->float: var r:=k*w; return sqrt(maxf(0,r*r-pow(absf(x)+r-w/2,2)))
# parete con apertura ad arco. T: base al centro, x lungo il muro
func arco(g:Geo,T:Transform3D,L:float,A:float,w:float,hs:float,k:float,sp:float,c:Color,dx:=0.0,piede:=2.0): # piede: di quanto scende sotto la base; 0 se poggia su colonne
	for s in [-1,1]:
		var a:=dx-w/2 if s<0 else L/2; var b:=-L/2 if s<0 else dx+w/2
		if absf(a-b)>.02: st(g,T,(a+b)/2,(A-piede)/2,0,absf(a-b),A+piede,sp,c)
	var n:=10; var h:=sp/2
	for i in n:
		var u:=-w/2+w*i/n; var v:=-w/2+w*(i+1)/n; var y0:=hs+arc(u,w,k); var y1:=hs+arc(v,w,k); var p:=func(x,y,z): return T*Vector3(dx+x,y,z)
		quad(g,p.call(u,A,h),p.call(v,A,h),p.call(v,y1,h),p.call(u,y0,h),c); quad(g,p.call(v,A,-h),p.call(u,A,-h),p.call(u,y0,-h),p.call(v,y1,-h),c); quad(g,p.call(u,y0,h),p.call(v,y1,h),p.call(v,y1,-h),p.call(u,y0,-h),c); quad(g,p.call(u,A,-h),p.call(v,A,-h),p.call(v,A,h),p.call(u,A,h),c)
func ghiera(g:Geo,T:Transform3D,w:float,hs:float,k:float,r:float,c:Color,dz:=0.0):
	var E:=[[Vector3(-w/2,0,dz),Vector3(1,0,0)]]
	for i in 13: var x:=-w/2+w*i/12.0; var y:=arc(x,w,k); E.append([Vector3(x,hs+y,dz),Vector3(x,y+.001,0).normalized()])
	E.append([Vector3(w/2,0,dz),Vector3(-1,0,0)]); g.tubo(E.map(func(e): return [T*(e[0] as Vector3),T.basis*(e[1] as Vector3)*r,T.basis.z*r,c]),6)
func tondo(g:Geo,x:float,z:float,y0:float,y1:float,r0:float,r1:float,k:Color,n:=14,irr:=0.0): g.tubo([[Vector3(x,y0,z),Vector3(0,0,r0),Vector3(r0,0,0),k],[Vector3(x,y1,z),Vector3(0,0,r1),Vector3(r1,0,0),k]],n,true,true,irr,0,.5)
func trave(g:Geo,a:Vector3,b:Vector3,r:float,k:Color,n:=5): var d:=(b-a).normalized(); var u:=d.cross(Vector3.UP if absf(d.y)<.9 else Vector3.RIGHT).normalized(); var v:=d.cross(u); g.tubo([[a,u*r,v*r,k],[b,u*r,v*r,k]],n)
func rosone(g:Geo,T:Transform3D,y:float,r:float,c:Color,raggi:=12): # tondo scuro con raggi di pietra
	var o:=T*Transform3D(Basis(),Vector3(0,y,0)); g.tubo([[o*Vector3(0,0,-.02),o.basis.x*r,o.basis.y*r,SC],[o*Vector3(0,0,.05),o.basis.x*r,o.basis.y*r,SC]],18)
	for i in raggi: var a:=TAU*i/raggi; g.scatola(o*Transform3D(Basis(Vector3.BACK,a),Vector3(-sin(a)*r*.55,cos(a)*r*.55,.08)),Vector3(.07*r,r*.95,.1),c)
	for q in [r,r*.2]:
		for i in 18: var a:=TAU*i/18; g.scatola(o*Transform3D(Basis(Vector3.BACK,a),Vector3(-sin(a)*q,cos(a)*q,.1)),Vector3(q*.38,.12*r,.16),c)
func lume(p:Vector3,r:=8.0,en:=2.4,c:=Color(1,.5,.18)): luci.append([p,r,en,c])
func lanterna(p:Vector3,n:Vector3): # al muro, di ferro e vetro
	var g:=P("legno",p.x,p.z); trave(g,p,p+n*.45+Vector3.UP*.12,.025,FE); var q:=p+n*.45; g.cono(Transform3D(Basis(),q+Vector3.UP*.02),.13,.03,.14,FE,6); sc(g,q.x-.1,q.x+.1,q.y-.38,q.y-.34,q.z-.1,q.z+.1,FE); P("luce",p.x,p.z).cono(Transform3D(Basis(),q-Vector3.UP*.34),.07,.1,.34,col(0xffb050),6); lume(q-Vector3.UP*.2,8.5,2.2)
	for a in 4: var d:=Vector3(1 if a%2 else -1,0,1 if a<2 else -1); trave(g,q+d*.09-Vector3.UP*.36,q+d*.105+Vector3.UP*.02,.011,FE,4)
	trave(g,p-Vector3.UP*.22,p+n*.3+Vector3.UP*.07,.016,FE,4); trave(g,p-Vector3.UP*.3,p+Vector3.UP*.2,.03,FE,4); g.cono(Transform3D(Basis(),q+Vector3.UP*.15),.03,.03,.05,FE,6)
func fiaccola(p:Vector3,n:Vector3): var g:=P("legno",p.x,p.z); trave(g,p,p+n*.28+Vector3.UP*.1,.03,FE); g.cono(Transform3D(Basis(),p+n*.3+Vector3.UP*.02),.05,.08,.24,FE,6); for i in 2: g.cono(Transform3D(Basis(),p+n*.3+Vector3.UP*(.08+i*.14)),.07+i*.02,.072+i*.02,.025,FE,8); trave(g,p-Vector3.UP*.2,p+Vector3.UP*.16,.035,FE,4); P("luce",p.x,p.z).cono(Transform3D(Basis(),p+n*.3+Vector3.UP*.26),.07,.0,.3,col(0xffa040),5); lume(p+n*.55+Vector3.UP*.35)
# ---- pavimenti, scale, muretti ----
func pavimenti():
	var c:=.5; var G:={}
	for j in int(H*PA/c):
		for i in int(W*PA/c):
			var x:=X0+i*c; var z:=Z0+j*c; var ti:int=TI[_i(x+c/2,z+c/2)]
			if ti>=NIENTE or ds(x+c/2,z+c/2)<-.62: continue
			var k:="suolo%d_%d_%d"%[ti,int(floor((x-X0)/56)),int(floor((z-Z0)/56))]
			if not G.has(k): G[k]=Geo.new(false,1)
			var v:=func(a,b): return Vector3(a,qs(a,b),b)
			var kc:=Color.WHITE if ti<ROCCIA else colore_roccia(Vector3(x,0,z),Vector3.UP)
			quad(G[k],v.call(x,z),v.call(x+c,z),v.call(x+c,z+c),v.call(x,z+c),kc)
	for k in G: posa(G[k],k,[load("res://materiali/suolo_chianche.tres"),load("res://materiali/suolo_terra.tres"),mat_di.roccia][int(k.substr(5,1))])
	for f in FO: # gradini veri, alzata per alzata
		if not f.has("passi"): continue
		var n:int=f.passi; var b:=.42
		for i in n:
			var u:=(i+.5)/n; var y:=lerpf(f.ya,f.yb,u); var T:Transform3D; var s:Vector3
			if f.k=="via": var p:Vector2=f.a.lerp(f.b,u); T=muro(p.x,y-1.0,p.y,f.d); s=Vector3(f.w+b*2,2.0,f.l/n+.02)
			elif f.asse==2: T=Transform3D(Basis(),Vector3((f.x0+f.x1)/2,y-1.0,lerpf(f.z0,f.z1,u))); s=Vector3(f.x1-f.x0+b*2,2.0,(f.z1-f.z0)/n+.02)
			else: T=Transform3D(Basis(),Vector3(lerpf(f.x0,f.x1,u),y-1.0,(f.z0+f.z1)/2)); s=Vector3((f.x1-f.x0)/n+.02,2.0,f.z1-f.z0+b*2)
			P("mondo",T.origin.x,T.origin.z).scatola(T,s,colore_gradino())
func colore_gradino()->Color: return col(0xcdbf9f)
func colore_roccia(_p:Vector3,_n:Vector3)->Color: return col(0x8c7c52)
func gradiente(x:float,z:float)->Vector2: return Vector2(ds(x+.4,z)-ds(x-.4,z),ds(x,z+.4)-ds(x,z-.4)).normalized()
# punti lungo il bordo, a distanza d da dove si cammina, uno ogni passo metri: [x, z, verso la via]
func bordo(d:float,passo:float)->Array:
	var L:=[]; var vis:={}
	for j in range(2,H-2):
		for i in range(2,W-2):
			var s:=S[j*W+i]
			if s>-d+.11 or s<-d-.11: continue
			var x:=X0+i*PA; var z:=Z0+j*PA; var c:=Vector2i(int(floor(x/passo)),int(floor(z/passo))); var ok:=true
			for a in [-1,0,1]:
				for b in [-1,0,1]:
					for q in vis.get(c+Vector2i(a,b),[]): if q.distance_to(Vector2(x,z))<passo: ok=false
			if not ok: continue
			if not vis.has(c): vis[c]=[]
			vis[c].append(Vector2(x,z)); L.append([x,z,gradiente(x,z)])
	return L
# che cosa chiude la via in quel punto: {} niente, h altezza, k colori, tipo muro/sassi/merli
func riparo(_x:float,_z:float,_y:float)->Dictionary: return {h=.95,k=[col(0xcdbf9f)]}
# dove si cambia zona: cancelletto di legno fra due pilastri, cartello col nome, e il sentiero che si vede andare avanti. d = verso fuori, l = larghezza della via. Va chiamata prima di ripari()
var USCITE:=[]
func uscita(x:float,z:float,d:Vector2,l:float,testo:String,y:float,k:Color,terra_:Color,passo:float):
	d=d.normalized(); USCITE.append([Vector2(x,z),d,l]); var T:=muro(x,y,z,-d); var g:=P("mondo",x,z); var L:=P("legno",x,z); var b:=l/2+.45
	for s in [-1,1]:
		for i in 5: g.scatola(T*Transform3D(Basis(Vector3.UP,(i%2-.5)*.12),Vector3(s*b,.05+i*.48,0)),Vector3(.78-i*.03,.5,.78-i*.03),k.darkened(.07*(i%3)),{},.9)
		st(g,T,s*b,2.36,0,.95,.16,.95,k.lightened(.12)); g.sasso(T*Transform3D(Basis().scaled(Vector3.ONE*.27),Vector3(s*b,2.62,0)),k,1,.1)
		occupa(T.origin.x+T.basis.x.x*s*b,T.origin.z+T.basis.x.z*s*b,.5)
		st(L,T,s*(b-.48),.66,0,.1,1.3,.1,LEG[0]); st(L,T,s*.06,.66,0,.1,1.25,.09,LEG[0])
		for h in [.3,.66,1.02]: st(L,T,s*(b-.45)/2,h,0,b-.5,.11,.05,LEG[1])
		trave(L,T*Vector3(s*.1,.3,.04),T*Vector3(s*(b-.5),1.02,.04),.035,LEG[2])
	st(P("legno",x,z),T,.0,1.0,.07,.2,.06,.05,FE)
	# il cartello, a destra di chi arriva
	var C0:=T*Transform3D(Basis(Vector3.UP,.16),Vector3(b-.1,1.92,.62)); var w:=.3+testo.length()*.125; st(L,C0,-w/2+.3,0,0,w,.4,.07,LEG[1]); trave(L,C0*Vector3(.1,-1.95,-.08),C0*Vector3(.1,.45,-.08),.055,LEG[0])
	var t:=Label3D.new(); t.text=testo; t.font=load("res://font/grenze-gotisch-latin-700-normal.woff2"); t.font_size=64; t.pixel_size=.0042; t.outline_size=0; t.modulate=Color(.95,.88,.72); t.shaded=false; t.double_sided=false; t.transform=C0*Transform3D(Basis(),Vector3(-w/2+.3,0,.045)); nodo(R,t,"Cartello%d"%USCITE.size())
	lanterna(T*Vector3(-b,2.0,.42),T.basis.z); lume(T*Vector3(0,2.4,-3.0),8,1.1)
	sentieri.append([Vector2(x,z),d,l,y,terra_,passo])
var sentieri:=[]
func su_uscita(x:float,z:float,m:=1.2)->bool: # davanti a un'uscita non si piantano alberi
	for u in USCITE: var v:Vector2=Vector2(x,z)-u[0]; var a:float=v.dot(u[1]); if a>-3 and a<24 and absf(v.cross(u[1]))<u[2]/2+m: return true
	return false
func prosegui(): # il sentiero oltre il cancelletto, posato sul terreno: si guarda soltanto
	for q in sentieri:
		var n:Vector2=q[1].orthogonal(); var g:=P("sfondo",q[0].x,q[0].y); var r:=[]
		for i in 45:
			var a:=i*.5; var s:=sin(a*.16)*1.3*smoothstep(4,14,a); var m:float=q[2]*.5*(1-a/60.0); var f:=[]
			for u in [-1.0,-.5,0.0,.5,1.0]: var p:Vector2=q[0]+q[1]*a+n*(s+u*m*(1+.08*sin(a*3.1+u*5))); f.append(Vector3(p.x,maxf(_qt(p.x,p.y,q[5]),quota(p.x,p.y))+.07 if a>1.0 else q[3]+.02,p.y))
			r.append(f)
		for i in 44: for u in 4: quad(g,r[i][u],r[i][u+1],r[i+1][u+1],r[i+1][u],q[4].darkened(.06*((i+u)%3))); quad(g,r[i][u+1],r[i][u],r[i+1][u],r[i+1][u+1],q[4].darkened(.06*((i+u)%3)))
func ripari():
	for q in bordo(.62,.92):
		if occ[_i(q[0],q[1])] or USCITE.any(func(u): var v:Vector2=Vector2(q[0],q[1])-u[0]; return v.dot(u[1])>-.5 and v.dot(u[1])<2 and absf(v.cross(u[1]))<u[2]/2+.3): continue
		var y:=qs(q[0],q[1]); var o:=riparo(q[0],q[1],y)
		if o.is_empty(): continue
		var h:float=o.h*rng.randf_range(.9,1.08); var g:=P(o.get("dove","mondo"),q[0],q[1]); var T:=muro(q[0],y,q[1],q[2])
		match o.get("tipo","muro"):
			"muro": g.scatola(T*Transform3D(Basis(Vector3.UP,rng.randf_range(-.05,.05)),Vector3(0,h/2-.8,0)),Vector3(1.14,h+1.6,o.get("s",.5)),caso(o.k))
			"merli": g.scatola(T*Transform3D(Basis(),Vector3(0,h/2-1.5,0)),Vector3(1.0,h+3.0,.8),caso(o.k)); if int(absf(q[0])*1.1+absf(q[1])*1.1)%2: g.scatola(T*Transform3D(Basis(),Vector3(0,h+.35,0)),Vector3(.95,.7,.8),caso(o.k))
			"sassi":
				for i in 2: var r:float=rng.randf_range(.45,1.0)*o.h; g.sasso(T*Transform3D(Basis.from_euler(Vector3(i*2+q[0],q[1],i)).scaled_local(Vector3(r,r*.75,r)),Vector3(rng.randf_range(-.4,.4),rng.randf_range(-.1,.25)*o.h,-.35-.5*i)),caso(o.k),1,.25,int(q[0]*9+q[1]*7+i))
			"secco": # pietre senza malta, con le coperte in taglio
				g.scatola(T*Transform3D(Basis(Vector3.UP,rng.randf_range(-.06,.06)),Vector3(0,h/2-.6,0)),Vector3(1.12,h+1.2,.62),caso(o.k),{},.86)
				for i in 3: g.sasso(T*Transform3D(Basis.from_euler(Vector3(0,i,rng.randf_range(-.4,.4))).scaled_local(Vector3(.24,.17,.3)),Vector3(-.36+i*.36,h+.03,0)),caso(o.k),0,.2,int(q[0]*5+i))
# ---- case ----
# parallelepipedo orientato libero? altrimenti niente casa
func libera(T:Transform3D,w:float,d:float)->bool:
	var nx:=maxi(2,int(w/.5)); var nz:=maxi(2,int(d/.5))
	for i in nx+1:
		for j in nz+1:
			var p:=T*Vector3(lerpf(-w/2,w/2,float(i)/nx),0,-d*j/nz); if ds(p.x,p.z)>-.3 or not fuori_mappa(p.x,p.z) and occ[_i(p.x,p.z)]: return false
	return true
func segna(T:Transform3D,w:float,d:float):
	var nx:=int(w/.18)+1; var nz:=int(d/.18)+1
	for i in nx+1:
		for j in nz+1: var p:=T*Vector3(lerpf(-w/2,w/2,float(i)/nx),0,-d*j/nz); if not fuori_mappa(p.x,p.z): occ[_i(p.x,p.z)]=1
# case lungo le vie: vuole(x,z,y) dice [altezza minima, massima] o [] se li' non ce ne vanno
func schiera(vuole:Callable,fai:Callable):
	for q in bordo(.55,1.3):
		var y:=1e9; var t:Vector2=q[2].orthogonal()
		for u in [-2.0,0.0,2.0]: y=minf(y,qs(q[0]+t.x*u,q[1]+t.y*u))
		var h:Array=vuole.call(q[0],q[1],qs(q[0],q[1]))
		if h.is_empty(): continue
		var T:=muro(q[0],y,q[1],q[2])
		for e in [[rng.randf_range(5.2,6.6),6.0],[4.6,5.0],[3.6,4.0],[2.8,3.0]]:
			if libera(T,e[0],e[1]): segna(T,e[0],e[1]); fai.call(T,e[0],rng.randf_range(h[0],h[1]),e[1]); break
# finestra vera: buia, col telaio, la cornice di pietra e le persiane. T sta sul muro, in basso al centro
func infisso(T:Transform3D,w:float,h:float,C:Array,ricca:=true,porta:=false):
	var g:=P("sfondo",T.origin.x,T.origin.z); var ac:=rng.randf()<.1; var c:Color=caso(C); st(P("luce",T.origin.x,T.origin.z) if ac else g,T,0,h/2,.015,w,h,.05,col(0xffa850) if ac else SC)
	st(g,T,0,h+.1,.06,w+.42,.2,.2,c); if not porta: st(g,T,0,-.07,.1,w+.4,.14,.3,c)
	for s in [-1,1]: st(g,T,s*(w/2+.08),h/2,.04,.16,h,.14,c)
	if not ricca: return
	var f:=P("legno",T.origin.x,T.origin.z); st(f,T,0,h/2,.055,.06,h,.05,LEG[0]); st(f,T,0,h*.62,.055,w,.05,.05,LEG[0]); st(g,T,0,h+.24,.1,w+.6,.09,.32,c)
	var r:=rng.randf(); if r>.8: return
	var le:=caso(TINTE).lerp(col(0x7f8a86),.3) # persiane aperte sul muro, socchiuse o chiuse
	for s in [-1,1]:
		var a:=0.0 if r<.18 else rng.randf_range(2.5,2.95); var V:=T*Transform3D(Basis(Vector3.UP,s*a),Vector3(s*(w/2+.02),0,.1)); var l:=w/2; g.scatola(V*Transform3D(Basis(),Vector3(-s*l/2,h/2,0)),Vector3(l-.02,h,.05),le)
		for k in int(h/.24): g.scatola(V*Transform3D(Basis(Vector3.RIGHT,.5),Vector3(-s*l/2,.16+k*.24,0)),Vector3(l-.14,.05,.13),le.darkened(.22))
func balcone(T:Transform3D,w:float,C:Array): # lastra sulle mensole, ringhiera panciuta di ferro
	var g:=P("sfondo",T.origin.x,T.origin.z); var c:Color=caso(C); st(g,T,0,-.08,.5,w,.14,1.0,c); st(g,T,0,-.18,.47,w-.14,.08,.92,c)
	for s in [-.36,0.0,.36]: st(g,T,s*w,-.36,.3,.16,.3,.6,c); st(g,T,s*w,-.56,.16,.16,.2,.3,c)
	var f:=P("legno",T.origin.x,T.origin.z); var n:=int(w/.17)
	for i in n+1: var x:=-w/2+.04+(w-.08)*i/n; trave(f,T*Vector3(x,0,.93),T*Vector3(x,.35,1.03),.014,FE,3); trave(f,T*Vector3(x,.35,1.03),T*Vector3(x,.95,.93),.014,FE,3)
	for s in [-1,1]: for i in 5: var z:=.1+i*.2; trave(f,T*Vector3(s*(w/2-.04),0,z),T*Vector3(s*(w/2-.04),.95,z),.014,FE,3)
	st(f,T,0,.96,.93,w,.045,.05,FE); st(f,T,0,.05,.95,w,.035,.035,FE); for s in [-1,1]: st(f,T,s*(w/2-.04),.96,.48,.045,.045,.95,FE)
	if rng.randf()<.5: for i in 2: vaso(T*Transform3D(Basis(),Vector3(w*(-.32+i*.6),0,.68)),.8)
func vaso(T:Transform3D,s:float): # di coccio, col geranio
	var g:=P("sfondo",T.origin.x,T.origin.z); g.cono(T*Transform3D(Basis(),Vector3(0,.17*s,0)),.12*s,.19*s,.34*s,col(0xa8623c),8); st(g,T,0,.35*s,0,.42*s,.06*s,.42*s,col(0xb8744a)); var c:=col([0xb8462e,0xc45a48,0xa83a4a,0x5f7a44][rng.randi()%4])
	for i in 4: g.sasso(T*Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3.ONE*.15*s),Vector3(cos(i*1.7)*.12*s,(.48+.06*(i%2))*s,sin(i*1.7)*.12*s)),c if i%2 else col(0x5f7a44),1,.3,i)
# il corpo di una casa: muri, cantonali, marcapiani, cornicione coi dentelli, tetto (piano con parapetto, a coppi o a botte), comignolo
func corpo_casa(T:Transform3D,w:float,h:float,d:float,K:Array,C:Array,ricca:=true)->Color:
	var X:=T.origin.x; var Z:=T.origin.z; var g:=P("mondo" if ricca else "sfondo",X,Z); var o:=P("sfondo",X,Z); var k:Color=caso(K); var c:Color=caso(C)
	g.scatola(T*Transform3D(Basis(),Vector3(0,h/2-2.5,-d/2)),Vector3(w-.03,h+5,d),k); st(o,T,0,.3,.03,w,.75,.12,c); st(o,T,0,h,-d/2,w+.24,.16,d+.24,c); st(o,T,0,h-.14,-d/2,w+.1,.12,d+.1,c)
	if ricca:
		for s in [-1,1]: for i in int((h-.9)/.46): var l:=.5 if i%2 else .32; st(o,T,s*(w/2-l/2+.015),.9+i*.46,.02,l,.4,.07,c.lerp(k,.35)) # cantonali
		for i in int(w/.42): st(o,T,-w/2+.2+i*.42,h-.28,.07,.18,.18,.16,c)
		var y:=3.05; while y<h-1.6: st(o,T,0,y,.03,w,.13,.1,c); y+=2.9
		if rng.randf()<.5: var s:=1.0 if rng.randf()<.5 else -1.0; trave(P("legno",X,Z),T*Vector3(s*(w/2-.22),.2,.12),T*Vector3(s*(w/2-.22),h-.2,.12),.045,col(0x6b5a4a),6)
	var r:=rng.randf()
	if r<.22: # due falde di coppi
		var ri:=minf(w,d)*.2; var cp:Array=[col(0xa9714c),col(0x9c6644),col(0xb57c55),col(0x8f5f44)]; var n:=int(w/.5) if ricca else 3
		for i in n:
			var x0:=-w/2-.15+(w+.3)*i/n; var x1:=-w/2-.15+(w+.3)*(i+1)/n; var q:Color=cp[rng.randi()%4]; var p:=func(x,y,z): return T*Vector3(x,h+y,z)
			quad(o,p.call(x0,.05,.25),p.call(x1,.05,.25),p.call(x1,ri,-d/2),p.call(x0,ri,-d/2),q); quad(o,p.call(x1,.05,-d-.25),p.call(x0,.05,-d-.25),p.call(x0,ri,-d/2),p.call(x1,ri,-d/2),q)
			if ricca: trave(o,p.call(x0,.1,.27),p.call(x0,ri+.05,-d/2),.075,q.lightened(.06),5)
		for s in [-1,1]: var m0:=T*Vector3(s*(w/2-.02),h,0); var m1:=T*Vector3(s*(w/2-.02),h+ri-.05,-d/2); var m2:=T*Vector3(s*(w/2-.02),h,-d); o.tri(m0,m1,m2,k); o.tri(m2,m1,m0,k)
		trave(o,T*Vector3(-w/2-.15,h+ri+.04,-d/2),T*Vector3(w/2+.15,h+ri+.04,-d/2),.11,cp[1],6)
	else: # terrazza col parapetto
		for s in [-1,1]: st(o,T,s*(w/2-.11),h+.42,-d/2,.2,.75,d-.02,k)
		for z in [-.11,-d+.11]: st(o,T,0,h+.42,z,w-.02,.75,.2,k); st(o,T,0,h+.82,z,w+.08,.08,.3,c)
		for s in [-1,1]: st(o,T,s*(w/2-.11),h+.82,-d/2,.3,.08,d+.06,c)
		if r<.42: var b:=minf(d*.36,1.9); o.tubo([[T*Vector3(-w/2+.35,h+.12,-d/2),T.basis.y*b*.75,T.basis.z*b,k],[T*Vector3(w/2-.35,h+.12,-d/2),T.basis.y*b*.75,T.basis.z*b,k]],12)
		elif r<.62: st(o,T,w*.2,h+1.15,-d*.68,w*.42,2.1,d*.42,k); st(o,T,w*.2,h+2.25,-d*.68,w*.42+.16,.13,d*.42+.16,c); st(o,T,w*.2,h+1.0,-d*.68+d*.21,.75,1.7,.06,caso(TINTE).darkened(.2)) # il lavatoio in cima
	if rng.randf()<.55: var x:=-w*.3; var z:=-d*.75; st(o,T,x,h+.95,z,.5,1.7,.5,k); st(o,T,x,h+1.85,z,.68,.1,.68,c); st(o,T,x,h+2.08,z,.4,.08,.4,c); for s in [-.17,.17]: st(o,T,x+s,h+1.96,z,.1,.18,.34,c)
	return k
# casa di pietra col fronte sulla via: portone, finestre con le persiane, balconi; dietro e di lato finestre semplici
func casa_piana(T:Transform3D,w:float,h:float,d:float,K:Array,C:Array):
	var X:=T.origin.x; var Z:=T.origin.z; corpo_casa(T,w,h,d,K,C); var g:=P("sfondo",X,Z); var f:=P("legno",X,Z); var c:Color=caso(C); var pt:=w*rng.randf_range(-.2,.2); var ar:=rng.randf()<.6; var le:=caso(TINTE).darkened(.1); var D:=T*Transform3D(Basis(),Vector3(pt,0,0))
	st(g,D,0,1.08,.02,1.16,2.16,.1,le); st(g,D,0,1.08,.075,.03,2.16,.03,SC); st(g,D,0,.06,.3,1.7,.14,.7,c) # portone a riquadri, soglia
	for s in [-1,1]:
		for q in [[.45,.6],[1.25,.75],[1.9,.35]]: st(g,D,s*.28,q[0],.075,.4,q[1],.04,le.lightened(.08))
		st(g,D,s*.7,1.08,.07,.22,2.2,.18,c); st(g,D,s*.7,.14,.1,.3,.28,.26,c)
	st(f,D,.09,1.05,.11,.05,.14,.05,FE)
	if ar: g.sasso(D*Transform3D(Basis().scaled(Vector3(.58,.5,.05)),Vector3(0,2.2,.02)),SC,2,0); ghiera(g,D,1.4,2.2,.5,.12,c,.08); st(g,D,0,2.92,.1,.24,.32,.2,c); for i in 3: var a:=PI*(i+1)/4; trave(f,D*Vector3(0,2.2,.09),D*Vector3(cos(a)*.56,2.2+sin(a)*.5,.09),.018,FE,3)
	else: st(g,D,0,2.3,.1,1.8,.22,.26,c); st(g,D,0,2.47,.14,2.0,.09,.36,c)
	if w>4.4: var x:=pt+(1.9 if pt<0 else -1.9); if absf(x)<w/2-.6: infisso(T*Transform3D(Basis(),Vector3(x,1.15,0)),.7,.95,C); for i in 4: trave(f,T*Vector3(x-.26+i*.17,1.15,.12),T*Vector3(x-.26+i*.17,2.1,.12),.014,FE,3)
	var y:=3.45
	while y<h-1.5:
		for a in ([-.27,.27] if w>4.2 else [0.0]):
			var r:=rng.randf(); if r>.93: continue
			var V:=T*Transform3D(Basis(),Vector3(a*w,y,0))
			if r<.26 and h-y>2.3: infisso(V*Transform3D(Basis(),Vector3(0,-.3,0)),.85,1.95,C,true,true); balcone(V*Transform3D(Basis(),Vector3(0,-.3,0)),1.75,C)
			else: infisso(V,.8,1.2,C); if r>.8: for i in 2: vaso(V*Transform3D(Basis(),Vector3(-.2+i*.4,0,.17)),.55)
		for s in [-1,1]: if rng.randf()<.7: infisso(T*Transform3D(Basis(Vector3.UP,s*PI/2),Vector3(s*w/2,y,-d/2)),.7,1.05,C,false)
		for a in ([-.25,.25] if w>4.2 else [0.0]): if rng.randf()<.85: infisso(T*Transform3D(Basis(Vector3.UP,PI),Vector3(w*a,y,-d)),.75,1.1,C,false)
		y+=2.9
	if rng.randf()<.35: vaso(T*Transform3D(Basis(),Vector3(pt+1.05,0,.4)),1.2)
	if rng.randf()<.28: lanterna(T*Vector3(pt+(1.15 if pt<0 else -1.15),2.7,.02),T.basis.z)
# casa vista da lontano o da dietro: finestre su tutti i lati
func casa_giro(T:Transform3D,w:float,h:float,d:float,K:Array,C:Array):
	corpo_casa(T,w,h,d,K,C,false); var y:=1.3
	while y<h-1.4:
		for q in [[0.0,0.0,w],[PI,-d,w],[PI/2,-d/2,d],[-PI/2,-d/2,d]]:
			var B:=Basis(Vector3.UP,q[0]); var o:=Vector3(0,0,q[1])+(B.z*w/2 if absf(absf(q[0])-PI/2)<.1 else Vector3.ZERO)
			for a in [-.26,.26]: if rng.randf()<.72: infisso(T*Transform3D(B,o+B.x*a*q[2]+Vector3.UP*y),.72,1.1,C,false)
		y+=2.8
# ---- terreno ----
func fuori(x:float,z:float)->Array: # [distanza dalle vie, quota sfumata fra le vicine]
	var d:=1e9; var q:=0.0; var t:=0.0
	for f in FO:
		if f.has("dentro"): continue
		var l:=lontano(f,x,z); d=minf(d,l); var w:=1.0/pow(maxf(l,.25),3); q+=alt(f,x,z)*w; t+=w
	return [d,q/t]
func quota(x:float,z:float)->float: # quella naturale: ogni zona la rifa'
	return fuori(x,z)[1]
func _qt(x:float,z:float,r:float)->float: # mai sopra dove si cammina
	var h:=quota(x,z)
	if ds(x,z)<-2.6: return h
	var m:=1e9
	for a in [[0,0],[r,0],[-r,0],[0,r],[0,-r],[r*.7,r*.7],[-r*.7,r*.7],[r*.7,-r*.7],[-r*.7,-r*.7]]:
		if ds(x+a[0],z+a[1])>-1.7: m=minf(m,qs(x+a[0],z+a[1]))
	return minf(h,m-.22) if m<1e8 else h
func scoperto(_x:float,_z:float)->bool: return false # vero dove il terreno non va disegnato
func terreno(x0:float,x1:float,z0:float,z1:float,s:float,m:Material,colore:Callable,forma_:=true,n:="fondo"):
	var nx:=int((x1-x0)/s); var nz:=int((z1-z0)/s); var V:=[]; var G:={}
	for j in nz+1: for i in nx+1: var x:=x0+i*s; var z:=z0+j*s; V.append(Vector3(x,_qt(x,z,s*1.05),z))
	for j in nz:
		for i in nx:
			var a:Vector3=V[j*(nx+1)+i]; var b:Vector3=V[j*(nx+1)+i+1]; var c:Vector3=V[(j+1)*(nx+1)+i+1]; var d:Vector3=V[(j+1)*(nx+1)+i]; var q:=(a+c)/2
			if scoperto(q.x,q.z): continue
			var k:="%s_%d_%d"%[n,int((q.x-x0)/64),int((q.z-z0)/64)]
			if not G.has(k): G[k]=Geo.new(false,3); G[k].varia=.07
			for t in ([[a,b,d],[b,c,d]] if (i+j)%2 else [[a,b,c],[a,c,d]]): var nn:Vector3=(t[2]-t[0]).cross(t[1]-t[0]).normalized(); G[k].tri(t[0],t[1],t[2],colore.call((t[0]+t[1]+t[2])/3,nn))
	for k in G: posa(G[k],k,m,forma_)
func posa(g:Geo,n:String,m:Material,co:=true):
	if g.v.is_empty(): return
	var mi:=MeshInstance3D.new(); mi.mesh=salva(g.mesh(),n); mi.material_override=m; nodo(R.get_node("Mondo"),mi,n)
	if n.begins_with("luce"): mi.cast_shadow=0
	if n.begins_with("fino"): mi.cast_shadow=0; mi.visibility_range_end=80 # dettagli minuti: senza ombra, da lontano spariscono
	if co: var b:=StaticBody3D.new(); nodo(mi,b,"Corpo"); var s:=CollisionShape3D.new(); var cp:=ConcavePolygonShape3D.new(); cp.backface_collision=true; cp.set_faces(g.v); s.shape=salva(cp,n+"_forma"); nodo(b,s,"Forma")
# ---- dal mondo di prima ----
func origine():
	var d:="res://strumenti/origine/"; MD=JSON.parse_string(FileAccess.get_file_as_string(d+"mondo.json")); mbin=FileAccess.get_file_as_bytes(d+"mondo.bin.gz").decompress_dynamic(-1,FileAccess.COMPRESSION_GZIP)
# i triangoli col centro in tiene(p), spostati di dz
func vecchio(zona:String,tiene:Callable,dz:float,piega:=Callable()): # piega: sposta un vertice
	var tot:=0
	for g in MD.gruppi:
		var k:PackedStringArray=(g.k as String).split("|")
		if k[0]!=zona: continue
		var N:int=int(g.n)*3; var F:=mbin.slice(int(g.o),int(g.o)+N*12).to_float32_array(); var co:int=int(g.o)+N*12
		for i in range(0,N,3):
			var a:=Vector3(F[i*3],F[i*3+1],F[i*3+2]); var b:=Vector3(F[i*3+3],F[i*3+4],F[i*3+5]); var d:=Vector3(F[i*3+6],F[i*3+7],F[i*3+8]); var ce:=(a+b+d)/3
			if not tiene.call(ce): continue
			if piega.is_valid(): a=piega.call(a); b=piega.call(b); d=piega.call(d)
			var m:=(b-a).cross(d-a); var ar:=m.length()*.5
			if ar<1e-6: continue
			m/=ar*2; var j:=co+i*3; var kr:=float(mbin[j]); var kg:=float(mbin[j+1]); var kb:=float(mbin[j+2]); var o:=Vector3(0,0,dz); a+=o; b+=o; d+=o; ce+=o
			var verde:bool=k[1]=="mondo" and kg>kb*1.05 and kg>kr*1.03 and kg<kr*1.21 and kg>60 and kg<176
			if verde: foglie.append([a,b,d,m,ar,Color8(int(kr),int(kg),int(kb)).srgb_to_linear()]); a-=m*.22; b-=m*.22; d-=m*.22
			var G:=P(("mondo" if ar>.1 and not verde else "sfondo") if k[1]=="mondo" else k[1],ce.x,ce.z); tot+=1
			for q in 3:
				G.v.append([a,d,b][q]); G.n.append(m); var e:int=j+[0,2,1][q]*3; var c:=Color8(mbin[e],mbin[e+1],mbin[e+2]).srgb_to_linear(); G.c.append(Color(c.r*.42,c.g*.42,c.b*.42) if verde else c)
	print("dal mondo di prima ",zona,": ",tot)
func corde(tiene:Callable,dz:float):
	var L=MD.righe
	for i in range(0,L.size(),6):
		var a:=Vector3(L[i],L[i+1],L[i+2]); var b:=Vector3(L[i+3],L[i+4],L[i+5])
		if (b-a).length()>.01 and tiene.call((a+b)/2): trave(P("legno",a.x,a.z+dz),a+Vector3(0,0,dz),b+Vector3(0,0,dz),.022,col(0x3d3230),3)
# ---- verde ----
# un ulivo vecchio: tronco che si torce e si apre, rami, chioma a macchie. vivo da 0 a 1: quante foglie restano
func ulivo(x:float,y:float,z:float,s:float,vivo:=.5,seme:=0):
	var r:=RandomNumberGenerator.new(); r.seed=int(x*31+z*17)+seme; var g:=P("mondo",x,z); var K:=[col(0x4a3c34),col(0x574840),col(0x3f332d)]; var g0:=r.randf()*TAU
	for t in 2+r.randi()%2: # il tronco e' fatto di piu' fusti ritorti
		var L:=[]; var a0:=g0+t*2.3; var pend:=Vector3(cos(a0),0,sin(a0))*(.32+.2*r.randf())*s; var hh:=(1.5+.5*r.randf())*s
		for i in 11: var u:=i/10.0; var ra:=(.52-.30*u+.24*pow(1-u,7)+.035*sin(u*17+a0*3))*s; var gi:=a0+u*2.6; L.append([Vector3(x,y-.3,z)+pend*(.5+u*1.6)+Vector3(cos(gi*2)*.09,u*(hh+.3),sin(gi*2)*.09)*s,Vector3(cos(gi),0,sin(gi))*ra*.8,Vector3(-sin(gi),0,cos(gi))*ra*-1.05,K[(i+t)%3]])
		g.tubo(L,13,true,true,.12); var ci:Vector3=L[-1][0]
		var fi:=P("fino",x,z)
		for b in 5: # corde di legno che girano attorno al fusto, nodi e cavita'
			var N:=[]; var b0:=a0+b*1.26; for i in 8: var u:=i/7.0; var ce:Vector3=(L[int(u*10)][0] as Vector3); var ra:float=(L[int(u*10)][1] as Vector3).length()*1.12; var q:=b0+u*2.6; var f:=Vector3(cos(q),0,sin(q)); N.append([ce+f*ra,f*.1*s*(1.15-u*.8),Vector3(-f.z,.5,f.x).normalized()*.12*s*(1.15-u*.8),K[(b+i)%3]])
			fi.tubo(N,5,true,true,.1)
		for b in 2: var u:=.25+.4*r.randf(); var q:=r.randf()*TAU; var ce:Vector3=L[int(u*10)][0]; var ra:float=(L[int(u*10)][1] as Vector3).length(); var f:=Vector3(cos(q),0,sin(q)); fi.sasso(Transform3D(Basis().scaled(Vector3.ONE*ra*.42),ce+f*ra*.95),K[b],1,.2,b); fi.sasso(Transform3D(Basis(Vector3.UP,PI/2-q).scaled_local(Vector3(ra*.2,ra*.3,ra*.12)),ce+f*ra*1.3),SC,1,.1,b)
		for b in 3: var q:=a0+b*2.1; var f:=Vector3(cos(q),0,sin(q)); g.tubo([[Vector3(x,y+.35*s,z)+pend*.5+f*.4*s,Vector3.UP*.2*s,f.cross(Vector3.UP)*.17*s,K[b]],[Vector3(x,y+.08*s,z)+pend*.5+f*.85*s,Vector3.UP*.12*s,f.cross(Vector3.UP)*.12*s,K[b]],[Vector3(x,y-.15*s,z)+pend*.5+f*1.3*s,Vector3.UP*.04*s,f.cross(Vector3.UP)*.05*s,K[b]]],7,true,true,.12) # le radici
		for b in 3:
			var ab:=a0+(b-1)*1.05+r.randf_range(-.3,.3); var m:Vector3=ci+Vector3(cos(ab)*.75,.55+r.randf()*.35,sin(ab)*.75)*s; var e:Vector3=m+Vector3(cos(ab+.4)*.8,.5+r.randf()*.6,sin(ab+.4)*.8)*s; var ram:=func(p:Vector3,q:Vector3,r0:float,r1:float): var d:=(q-p).normalized(); var u:=d.cross(Vector3.RIGHT if absf(d.x)<.8 else Vector3.BACK).normalized(); var mz:=p.lerp(q,.5)+Vector3(sin(p.x*9),.6,cos(p.z*9))*(q-p).length()*.07; g.tubo([[p,u*r0,d.cross(u)*r0,K[1]],[mz,u*(r0*.6+r1*.45),d.cross(u)*(r0*.6+r1*.45),K[1]],[q,u*r1,d.cross(u)*r1,K[0]]],7 if r0>.06*s else 4,true,true,.07)
			ram.call(ci-Vector3.UP*.1*s,m,.17*s,.1*s); ram.call(m,e,.1*s,.03*s)
			for w in 2: var f:Vector3=m.lerp(e,.5)+Vector3(r.randf_range(-.7,.7),r.randf_range(.1,.6),r.randf_range(-.7,.7))*s; ram.call(m,f,.05*s,.012*s)
			if r.randf()<vivo: chioma(e,(.75+.45*r.randf())*s,r)
	occupa(x,z,.8*s)
func chioma(p:Vector3,ra:float,r:RandomNumberGenerator,k:=Color8(116,126,88),sudd:=2):
	var t:=Geo.new(false,r.randi()%9999); t.sasso(Transform3D(Basis.from_euler(Vector3(r.randf(),r.randf()*6,0)).scaled_local(Vector3(ra,ra*.62,ra)),p),k.srgb_to_linear(),sudd,.34,r.randi()%99); var g:=P("sfondo",p.x,p.z)
	for i in range(0,t.v.size(),3):
		var a:=t.v[i]; var d:=t.v[i+1]; var b:=t.v[i+2]; var m:=t.n[i]; foglie.append([a,b,d,m,(b-a).cross(d-a).length()*.5,k.srgb_to_linear()])
		for q in 3: g.v.append(t.v[i+q]-m*.2); g.n.append(m); g.c.append(t.c[i+q]*Color(.42,.42,.42))
func fico_d_india(x:float,y:float,z:float,s:float):
	var g:=P("sfondo",x,z); var r:=RandomNumberGenerator.new(); r.seed=int(x*13+z*7); var K:=[col(0x5a7444),col(0x4c6a3e),col(0x6a8450)]
	var pala:=func(f:Callable,p:Vector3,d:Vector3,l:float,liv:int):
		var n:=d.cross(Vector3(cos(r.randf()*TAU),.2,sin(r.randf()*TAU))).normalized(); var q:=p+d*l*.5; var B:=Basis(d.cross(n).normalized()*l*.36,d*l*.55,n*.07*s); g.sasso(Transform3D(B,q),K[liv%3],1,.03,liv)
		if liv<3:
			for i in 2: f.call(f,p+d*l*.92,(d+Vector3(r.randf_range(-.9,.9),r.randf_range(-.1,.5),r.randf_range(-.9,.9))).normalized(),l*.82,liv+1)
		elif r.randf()<.6: g.sasso(Transform3D(Basis().scaled(Vector3(.06,.09,.06)*s),p+d*l*1.05),col([0xb8402a,0xd08a30][r.randi()%2]),0,0)
	for i in 3: pala.call(pala,Vector3(x+r.randf_range(-.4,.4)*s,y-.1,z+r.randf_range(-.4,.4)*s),Vector3(r.randf_range(-.4,.4),1,r.randf_range(-.4,.4)).normalized(),.62*s,0)
func fronde(densita:float,fine:=0.0,ombra:=true):
	var celle:={}
	for f in foglie:
		for i in int(f[4]*densita+.6+rng.randf()):
			var a:=rng.randf(); var b:=rng.randf(); if a+b>1: a=1-a; b=1-b
			var p:Vector3=f[0]+(f[1]-f[0])*a+(f[2]-f[0])*b; var k:=Vector2i(int(floor(p.x/24)),int(floor(p.z/24)))
			if not celle.has(k): celle[k]=[]
			var y:Vector3=(f[3]+Vector3(rng.randf_range(-.7,.7),rng.randf_range(-.5,.5),rng.randf_range(-.7,.7))).normalized(); var x:=y.cross(Vector3(rng.randf(),rng.randf(),.3)).normalized(); celle[k].append([Transform3D(Basis(x,y,x.cross(y)).scaled(Vector3.ONE*rng.randf_range(.7,1.25)),p-y*.12),(f[5] as Color)*rng.randf_range(.75,1.35)])
	_molti("Foglie","res://risorse/fronda.res",celle,24.0,true,fine,ombra)
# erba: dove(x,z) dice quanta ce n'e' da 0 a 1 e su che quota sta
func prato(x0:float,x1:float,z0:float,z1:float,n:int,dove:Callable,papaveri:=.05):
	var ce:={}; var pa:={}
	for i in n:
		var x:=rng.randf_range(x0,x1); var z:=rng.randf_range(z0,z1); var q:Array=dove.call(x,z)
		if q.is_empty() or no.get_noise_2d(x*2.5,z*2.5)*.8+rng.randf_range(-.5,.5)>q[0]-.5: continue
		var k:=Vector2i(int(floor(x/28)),int(floor(z/28))); var D:=pa if rng.randf()<papaveri else ce
		if not D.has(k): D[k]=[]
		D[k].append([Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.5,1.05)),Vector3(x,q[1]-.02,z))])
	_molti("Erba","res://risorse/sparto.res",ce,28.0,false,70.0); _molti("Papaveri","res://risorse/papavero.res",pa,28.0,false,70.0)
func _molti(n:String,me:String,celle:Dictionary,l:float,colori:bool,fine:=0.0,ombra:=true):
	if celle.is_empty(): return
	var E:=Node3D.new(); nodo(R,E,n); var tot:=0
	for k in celle:
		var mm:=MultiMesh.new(); mm.transform_format=1; mm.use_colors=colori; mm.mesh=load(me); mm.instance_count=celle[k].size(); tot+=mm.instance_count; var o:=Vector3(k.x*l+l/2,0,k.y*l+l/2); celle[k].shuffle()
		for i in mm.instance_count:
			var q=celle[k][i]; mm.set_instance_transform(i,Transform3D(q[0].basis,q[0].origin-o)); if colori: mm.set_instance_color(i,q[1])
		var mi:=MultiMeshInstance3D.new(); mi.multimesh=salva(mm,("%s_%d_%d"%[n.to_lower(),k.x,k.y]).replace("-","m")); mi.position=o; if n!="Foglie" or not ombra: mi.cast_shadow=0; mi.visibility_range_end=fine
		nodo(E,mi,"%s%d"%[n,E.get_child_count()])
	print(n," ",tot)
# ---- cose di paese ----
var ING:=[]
func ingombro(n:String,x:float,y:float,z:float,giro:float,hx:float,hz:float): # avvisa se una cosa taglia un muretto o un'altra cosa
	var t:=Transform2D(-giro,Vector2(x,z)); var pu:=[]; var tocca:=0
	for i in 5: for j in 9: pu.append(t*Vector2((i/2.0-1)*hx,(j/4.0-1)*hz))
	for p in pu: var d:=ds(p.x,p.y); if d>-.55 and d<-.02 and absf(y-qs(p.x,p.y))<1.2: tocca+=1
	if tocca>0 and ds(x,z)>-.4: print("TOCCA il bordo: %s (%.1f, %.1f) %d"%[n,x,z,tocca])
	for q in ING:
		if absf(q[1]-y)>1.5 or Vector2(x,z).distance_to(q[2])>6: continue
		for p in pu: var l:Vector2=(q[3] as Transform2D).affine_inverse()*p; if absf(l.x)<q[4] and absf(l.y)<q[5]: print("TOCCA %s: %s (%.1f, %.1f)"%[q[0],n,x,z]); break
	ING.append([n,y,Vector2(x,z),t,hx,hz])
func barca(x:float,y:float,z:float,giro:float,k:Color,s:=1.0,piega:=.0): # gozzo tirato in secco
	ingombro("barca",x,y,z,giro,.85*s,2.35*s); var g:=P("mondo",x,z); var T:=Transform3D(Basis(Vector3.UP,giro)*Basis(Vector3.BACK,piega),Vector3(x,y,z)).scaled_local(Vector3.ONE*s); var V:=[]
	for i in 9: var u:=i/8.0*2-1; var w:=.85*sqrt(maxf(.02,1-pow(absf(u),2.6))); var su:=.72+.35*u*u; V.append([T*Vector3(0,.0+.12*u*u,u*2.1),T*Vector3(w*.62,.3+.1*u*u,u*2.2),T*Vector3(w,su,u*2.35),T*Vector3(-w*.62,.3+.1*u*u,u*2.2),T*Vector3(-w,su,u*2.35)])
	for i in 8:
		for l in [[0,1],[1,2],[0,3],[3,4]]: var kk:=k if l[1] in [2,4] else col(0xe8e0cc); var fu:bool=l[1]<3; quad(g,V[i][l[0]],V[i+1][l[0]],V[i+1][l[1]],V[i][l[1]],kk if fu else LEG[0]); quad(g,V[i][l[1]],V[i+1][l[1]],V[i+1][l[0]],V[i][l[0]],LEG[0] if fu else kk) # fuori la vernice, dentro il legno
		for l in [2,4]: trave(g,V[i][l],V[i+1][l],.05*s,col(0xd8c8a0),4)
	for u in [-.8,.5]: st(g,T,0,.55,u,1.35,.06,.32,LEG[2])
	var o:=P("sfondo",x,z); var L:=P("legno",x,z); var pv:=func(i:int,s1:float,t:float,f:float)->Vector3: var u:=i/8.0*2-1; var w:=.85*sqrt(maxf(.02,1-pow(absf(u),2.6))); return T*Vector3(s1*w*lerpf(.62,1,t)*f,lerpf(.3+.1*u*u,.72+.35*u*u,t),u*lerpf(2.2,2.35,t))
	for i in 8: # corsi del fasciame, la striscia bianca, il dritto di chiglia
		for s1 in [-1,1]: for t in [.3,.62]: trave(o,pv.call(i,s1,t,1.015),pv.call(i+1,s1,t,1.015),.014*s,k.darkened(.35),3)
		for s1 in [-1,1]: trave(o,pv.call(i,s1,.86,1.02),pv.call(i+1,s1,.86,1.02),.035*s,col(0xe8e0cc),4)
		trave(L,V[i][0]-T.basis.y*.03,V[i+1][0]-T.basis.y*.03,.045*s,LEG[1],4)
	for i in range(1,8): for s1 in [-1,1]: trave(L,V[i][0]+T.basis.y*.04,pv.call(i,s1,0.0,.94),.028*s,LEG[1],4); trave(L,pv.call(i,s1,0.0,.94),pv.call(i,s1,.95,.95),.028*s,LEG[1],4) # ordinate
	for s1 in [-1,1]: # scalmi e remi posati sui banchi
		trave(L,T*Vector3(s1*.8,.74,-.1),T*Vector3(s1*.8,.92,-.1),.022*s,FE,5); trave(L,T*Vector3(s1*.3,.64,-1.5),T*Vector3(s1*.36,.66,1.2),.026*s,LEG[2],5); st(L,T,s1*.37,.665,1.45,.13,.025,.5,LEG[2])
	for i in 10: var a:=i*TAU/10; var b:=a+TAU/10; trave(L,T*Vector3(cos(a)*.17,.6+.004*i,-.8+sin(a)*.13),T*Vector3(cos(b)*.17,.604+.004*i,-.8+sin(b)*.13),.024*s,col(0xb8a070),4) # la cima arrotolata
func anfora(x:float,y:float,z:float,s:float):
	ingombro("anfora",x,y,z,0,.36*s,.36*s); var a:=func(yy,r,k): return [Vector3(x,y+yy*s,z),Vector3(0,0,r*s),Vector3(r*s,0,0),k]
	P("mondo",x,z).tubo([a.call(0,.16,col(0x9a5a38)),a.call(.25,.34,col(0xa8623c)),a.call(.6,.36,col(0xb06a42)),a.call(.85,.18,col(0xa8623c)),a.call(1.0,.14,col(0xa8623c)),a.call(1.06,.19,col(0xb8744a))],14)
	var g:=P("sfondo",x,z); for q in [[.3,.352],[.56,.372]]: g.tubo([a.call(q[0],q[1],col(0x7a4028)),a.call(q[0]+.035,q[1],col(0x7a4028))],14)
	for f in [0.0,PI]: # anse
		var h:float=f+x; var pz:=[Vector3(.15,.97,0),Vector3(.3,.98,0),Vector3(.36,.86,0),Vector3(.31,.72,0)]; for i in 3: trave(g,Vector3(x,y,z)+(pz[i] as Vector3).rotated(Vector3.UP,h)*s,Vector3(x,y,z)+(pz[i+1] as Vector3).rotated(Vector3.UP,h)*s,.032*s,col(0xa05c3a),5)
func pozzo(x:float,y:float,z:float): # vera di pietra con l'arco di ferro
	ingombro("pozzo",x,y,z,0,.9,.9); var g:=P("mondo",x,z); tondo(g,x,z,y-.5,y+.95,.95,.9,col(0xcdbf9f),10); tondo(g,x,z,y+.95,y+1.1,1.05,1.05,col(0xd8ccb0),10); tondo(g,x,z,y+1.08,y+1.12,.72,.72,SC,10); var f:=P("legno",x,z)
	for i in 8: var a:=PI*i/8; var b:=PI*(i+1)/8; trave(f,Vector3(x+cos(a)*.95,y+1.05+sin(a)*1.35,z),Vector3(x+cos(b)*.95,y+1.05+sin(b)*1.35,z),.035,FE)
	trave(f,Vector3(x,y+2.35,z),Vector3(x,y+1.7,z),.012,FE); occupa(x,z,1.0)
	var o:=P("sfondo",x,z); for j in 3: for i in 9: var a:=(i+.5*(j%2))*TAU/9; o.scatola(Transform3D(Basis(Vector3.UP,PI/2-a),Vector3(x+cos(a)*.9,y+.16+j*.3,z+sin(a)*.9)),Vector3(.58,.26,.12+.03*rng.randf()),caso([col(0xcdbf9f),col(0xbfae8c),col(0xd8ccb0)])) # i conci della vera
	o.tubo([[Vector3(x,y+1.42,z),Vector3(0,0,.13),Vector3(.13,0,0),LEG[1]],[Vector3(x,y+1.7,z),Vector3(0,0,.17),Vector3(.17,0,0),LEG[1]]],10); for q in [1.47,1.63]: tondo(f,x,z,y+q,y+q+.03,.165,.17,FE,10) # secchio
	for i in 8: var a:=i*TAU/8; var b:=a+TAU/8; trave(f,Vector3(x+cos(a)*.1,y+2.3+sin(a)*.1,z),Vector3(x+cos(b)*.1,y+2.3+sin(b)*.1,z),.025,LEG[0],4) # carrucola
func panni(a:Vector3,b:Vector3): # filo teso tra due muri
	trave(P("legno",a.x,a.z),a,b,.014,FE,3); var n:=int((b-a).length()/.95); var d:=(b-a).normalized(); var K:=[col(0xf2ece0),col(0xe8e2d4),col(0xb8342a),col(0xf2ece0),col(0x6f94b0),col(0xe0c070)]
	for i in n:
		if rng.randf()<.2: continue
		var c:=a.lerp(b,(i+.5)/n); var w:=rng.randf_range(.5,.85); var h:=rng.randf_range(.6,1.2); var g:=P("tela",a.x,a.z); var k:=caso(K); quad(g,c-d*w/2,c+d*w/2,c+d*w/2-Vector3.UP*h,c-d*w/2-Vector3.UP*h,k)
func carretto(x:float,y:float,z:float,giro:float): # dipinto, a due ruote
	ingombro("carretto",x,y,z,giro,.9,1.4); var g:=P("mondo",x,z); var T:=Transform3D(Basis(Vector3.UP,giro)*Basis(Vector3.RIGHT,.16),Vector3(x,y,z)); st(g,T,0,.95,0,1.3,.1,2.2,LEG[0])
	for s in [-1,1]:
		st(g,T,s*.65,1.2,0,.06,.45,2.2,col(0xb8902e)); st(g,T,s*.69,1.2,0,.03,.22,1.9,col(0x9a2a22)); trave(g,T*Vector3(s*.45,.9,1.0),T*Vector3(s*.42,.75,2.9),.05,LEG[1])
		for i in 14: var a:=TAU*i/14; var b:=TAU*(i+1)/14; trave(g,T*Vector3(s*.85,.62+sin(a)*.62,cos(a)*.62-.1),T*Vector3(s*.85,.62+sin(b)*.62,cos(b)*.62-.1),.05,LEG[1],4); if i%2: trave(g,T*Vector3(s*.85,.62,-.1),T*Vector3(s*.85,.62+sin(a)*.62,cos(a)*.62-.1),.035,col(0xb8902e),4)
		var o:=P("sfondo",x,z); trave(o,T*Vector3(s*.76,.62,-.1),T*Vector3(s*.97,.62,-.1),.11,col(0x9a2a22),8); trave(o,T*Vector3(s*.96,.62,-.1),T*Vector3(s*1.0,.62,-.1),.05,FE,6)
		for i in 5: var zz:=-.78+i*.39; o.scatola(T*Transform3D(Basis(Vector3.RIGHT,PI/4),Vector3(s*.71,1.2,zz)),Vector3(.02,.15,.15),[col(0xe0c070),col(0x2f6b4c),col(0x2c5a9c)][i%3]) # le losanghe dipinte
		for i in 5: st(o,T,s*.65,1.2,-1.05+i*.52,.09,.5,.05,LEG[1])
	for i in 6: st(P("sfondo",x,z),T,0,1.005,-.92+i*.37,1.24,.02,.33,LEG[i%2])
	trave(P("legno",x,z),T*Vector3(-.85,.62,-.1),T*Vector3(.85,.62,-.1),.05,LEG[1])
# ---- focare, nebbie, mare, luce ----
func focare(L:Array,nebbie:Array): # [indice, x, y, z]; [nome, x, y, z, larga]
	var Fo:=Node3D.new(); nodo(R,Fo,"Focare"); var g:=Geo.new(false,4); g.varia=.1
	for i in 18: var a:=i*.72; var r:=.52-(i/9)*.17; g.cono(Transform3D(Basis.from_euler(Vector3(-sin(a)*.5,0,cos(a)*.5)),Vector3(cos(a)*r,-.05+(i/9)*.2,sin(a)*r)),.075,.05,1.05,col([0x4a332a,0x5c4030,0x3a2822][i%3]),6)
	for i in 11: var a:=i*TAU/11; g.sasso(Transform3D(Basis.from_euler(Vector3(i,i,0)).scaled_local(Vector3.ONE*.24),Vector3(cos(a)*.95,.05,sin(a)*.95)),col(0xb8a98a),1,.2,i)
	var fa=salva(g.mesh(),"fascina")
	for q in L:
		ingombro("focara",q[1],q[2],q[3],0,1.2,1.2); var N:=Node3D.new(); N.position=Vector3(q[1],q[2],q[3]); nodo(Fo,N,"F%d"%q[0]); if q.size()<5: var fm:=MeshInstance3D.new(); fm.mesh=fa; fm.material_override=mat_di.legno; nodo(N,fm,"Fascina")
		var qm:=QuadMesh.new(); qm.size=Vector2(1.7,2.3); qm.center_offset=Vector3(0,1.05,0); var fq:=MeshInstance3D.new(); fq.mesh=qm; fq.material_override=load("res://materiali/fuoco.tres"); fq.position=Vector3(0,.12,0); fq.cast_shadow=0; nodo(N,fq,"Fiamma")
		var o:=OmniLight3D.new(); o.position=Vector3(0,1.3,0); o.light_color=Color(1,.48,.17); o.light_energy=5; o.omni_range=11; o.shadow_enabled=true; o.light_volumetric_fog_energy=.7; o.distance_fade_enabled=true; o.distance_fade_begin=60; nodo(N,o,"Luce")
	var Ne:=Node3D.new(); nodo(R,Ne,"Nebbie")
	for q in nebbie: var qm:=QuadMesh.new(); qm.size=Vector2(q[4],5); var mi:=MeshInstance3D.new(); mi.mesh=qm; mi.material_override=load("res://materiali/nebbia.tres").duplicate(); mi.position=Vector3(q[1],q[2],q[3]); mi.cast_shadow=0; nodo(Ne,mi,q[0])
func mare(cx:float,cz:float,lato:float,y:float):
	var mm=load("res://materiali/mare_%s.tres"%nome); var M_:=Node3D.new(); nodo(R,M_,"Mare"); var a:=PlaneMesh.new(); a.size=Vector2.ONE*lato; a.subdivide_width=130; a.subdivide_depth=130; var C:=Vector3(cx,y,cz); var h:=lato/2; var e:=900.0
	var mi:=MeshInstance3D.new(); mi.mesh=a; mi.material_override=mm; mi.position=C; mi.cast_shadow=0; nodo(M_,mi,"Vicino")
	for q in [[Vector3(0,0,h+e/2),Vector2(e*2+h*2,e)],[Vector3(0,0,-h-e/2),Vector2(e*2+h*2,e)],[Vector3(h+e/2,0,0),Vector2(e,h*2)],[Vector3(-h-e/2,0,0),Vector2(e,h*2)]]: var l:=MeshInstance3D.new(); var pm:=PlaneMesh.new(); pm.size=q[1]; l.mesh=pm; l.position=C+q[0]+Vector3(0,-.1,0); l.material_override=mm; l.cast_shadow=0; nodo(M_,l,"Lontano%d"%M_.get_child_count())
func comincia(n:String,x0:float,z0:float,w:int,h:int):
	nome=n; X0=x0; Z0=z0; W=w; H=h; rng.seed=hash(n); no.seed=7; no.frequency=.035; no.fractal_octaves=3; R=Node3D.new(); R.name=n.capitalize(); nodo(R,Node3D.new(),"Mondo"); mat_di={mondo=load("res://materiali/mondo_%s.tres"%n),sfondo=load("res://materiali/mondo_%s.tres"%n),luce=load("res://materiali/luce.tres"),legno=load("res://materiali/legno.tres"),tela=load("res://materiali/tela.tres")}
var solo_pezzi:=false # un'aggiunta a una zona che c'e' gia': niente sole ne' cielo
func finisci():
	var tot:=0; var usati:={}
	for k in pezzi: tot+=pezzi[k].v.size()/3; var t:String=k.split("_")[0]; posa(pezzi[k],k,mat_di["mondo" if t=="fino" else t],t in ["mondo","roccia"])
	var Lu:=Node3D.new(); nodo(R,Lu,"Lumi")
	for l in luci: var o:=OmniLight3D.new(); o.position=l[0]; o.light_color=l[3]; o.omni_range=l[1]; o.light_energy=l[2]; o.omni_attenuation=1.3; o.distance_fade_enabled=true; o.distance_fade_begin=38; o.distance_fade_length=14; o.light_volumetric_fog_energy=.5; o.light_specular=.3; nodo(Lu,o,"Lume%d"%Lu.get_child_count())
	var v:Node=load("res://scene/zone/vieste.tscn").instantiate() # sole e cielo: i valori li mette script/aria.gd
	for n in ([] if solo_pezzi else ["SoleNero","Riempimento","Aria"]):
		var q:Node=v.get_node(n).duplicate(); if n=="Aria": q.environment=(q.environment as Environment).duplicate(true)
		nodo(R,q,n)
	v.free(); var pr:=func(f,x):
		for q in x.get_children(): q.owner=R; if q.scene_file_path=="": f.call(f,q)
	pr.call(pr,R); var ps:=PackedScene.new(); ps.pack(R); ResourceSaver.save(ps,"res://scene/zone/%s.tscn"%nome); print(nome.to_upper()," tri ",tot," lumi ",luci.size()); R.free()
	# le risorse di prima che nessuno usa piu'
	for f in FileAccess.get_file_as_string("res://scene/zone/%s.tscn"%nome).split("\n"): if f.begins_with("[ext_resource"): usati[f.get_slice("path=\"",1).get_slice("\"",0).get_file()]=1
	for f in DirAccess.get_files_at("res://risorse/zone"): if f.begins_with(nome+"_") and not usati.has(f): DirAccess.remove_absolute("res://risorse/zone/"+f)
