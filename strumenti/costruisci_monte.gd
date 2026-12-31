extends SceneTree
# Costruisce Monte Sant'Angelo: scene/zone/monte.tscn, dati/griglia_monte.bin e le risorse "monte_*". Le altre zone non le tocca.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_monte.gd
# Il nord e' +z, l'ovest e' +x. La pianta segue quella vera, accorciata: Rione Junno, Tomba di Rotari, castello a ovest, sagrato, 86 gradini, atrio, grotta.
# Una lista sola di forme (FO) dice dove si cammina e a che altezza: da li' vengono griglia, pavimenti e muretti.
const X0:=-28.0; const Z0:=2596.0; const W:=490; const H:=1056; const PA:=.2
var FO:=[]; var occ:=[]; var R:Node3D; var pezzi:={}; var luci:=[]; var rng:=RandomNumberGenerator.new(); var no:=FastNoiseLite.new(); var MO:Material; var LU:Material; var LE:Material
var BI:Array[Color]=[Geo.col(0xf1ebdf),Geo.col(0xe8dfcd),Geo.col(0xf4efe6),Geo.col(0xe2d6c0)]; var PI_:Array[Color]=[Geo.col(0xcdbf9f),Geo.col(0xc2b290),Geo.col(0xd6caac),Geo.col(0xb8a785)]; var CO:Array[Color]=[Geo.col(0xa07a5c),Geo.col(0x8d6a50),Geo.col(0xb08a68)]; var GR:Array[Color]=[Geo.col(0x8d8a86),Geo.col(0x7a7a7c),Geo.col(0x9a9488),Geo.col(0x6e7278)]; var SC:=Geo.col(0x1c1518); var FE:=Geo.col(0x22201f)
func salva(r:Resource,n:String)->Resource: ResourceSaver.save(r,"res://risorse/zone/monte_%s.res"%n,ResourceSaver.FLAG_COMPRESS); return load("res://risorse/zone/monte_%s.res"%n)
func mat(sh:String,n:String,o:={})->ShaderMaterial:
	var m:=ShaderMaterial.new(); m.shader=load("res://shader/%s.gdshader"%sh)
	for k in o: m.set_shader_parameter(k,o[k])
	ResourceSaver.save(m,"res://materiali/%s.tres"%n); return load("res://materiali/%s.tres"%n)
func nodo(p:Node,n:Node,nome:String)->Node: n.name=nome; p.add_child(n); return n
func caso(a:Array)->Color: return a[rng.randi()%a.size()]
# ---- dove si cammina ----
# rettangolo x0,x1,z0,z1; quota ya, oppure da ya a yb lungo x (asse 1) o z (asse 2)
func re(x0:float,x1:float,z0:float,z1:float,ya:float,yb=null,asse:=0,o:={}): var d:={x0=x0,x1=x1,z0=z0,z1=z1,ya=ya,yb=yb if yb!=null else ya,asse=asse}; d.merge(o); FO.append(d)
func alt(f:Dictionary,x:float,z:float)->float:
	if f.has("ventaglio"): return lerpf(f.yb,f.ya,clampf((Vector2(x-f.cx,z-f.cz).length()-1.3)/1.9,0,1))
	return f.ya if f.asse==0 else lerpf(f.ya,f.yb,clampf((x-f.x0)/(f.x1-f.x0) if f.asse==1 else (z-f.z0)/(f.z1-f.z0),0,1))
func sta(f:Dictionary,x:float,z:float,m:=0.0)->bool:
	if x<f.x0-m or x>f.x1+m or z<f.z0-m or z>f.z1+m: return false
	return not f.has("raggio") or Vector2(x-f.cx,z-f.cz).length()<f.raggio+m
func forme():
	re(-3,3,2600,2616,0,null,0,{terra=1}); re(-2.6,2.6,2616,2628,0,3.5,2,{passi=30}); re(-2.6,2.6,2628,2632,3.5); re(-2.6,2.6,2632,2648,3.5,8,2,{passi=38})
	re(-16,-2.6,2628.5,2631.5,3.5); re(-24,-16,2625,2635,3.5); re(-12,10,2648,2670,8); re(10,44,2656,2662,8,14,1); re(44,66,2648,2672,14,null,0,{terra=1})
	re(-3,3,2670,2686,8,10,2); re(-9,9,2686,2705,10)
	var d:={dentro=1}
	re(-5.6,-1.2,2705,2707.4,10,null,0,d); re(1.2,5.6,2705,2707.4,10,null,0,d); re(-5.6,5.6,2707,2711,10,null,0,d); re(-4.6,-2.2,2711,2713,10,null,0,d); re(-5.6,-1.2,2713,2715,10,null,0,d)
	re(-5.6,-1.2,2715,2721.3,10,6.6,2,{dentro=1,passi=17}); re(-5.6,-1.2,2721.3,2724.3,6.6,null,0,d); re(-5.6,-1.2,2724.3,2730.8,6.6,3,2,{dentro=1,passi=18}); re(-5.6,-1.2,2730.8,2735.2,3,null,0,d)
	re(-1.2,5.3,2730.8,2735.2,3,-.4,1,{dentro=1,passi=17}); re(5.3,9.7,2730.8,2735.2,-.4,null,0,d); re(5.3,9.7,2735.2,2741.5,-.4,-3.8,2,{dentro=1,passi=17}); re(5.3,9.7,2741.5,2744.5,-3.8,null,0,d); re(5.3,9.7,2744.5,2751,-3.8,-7.2,2,{dentro=1,passi=17})
	re(6.3,8.7,2751,2753,-7.2,null,0,d); re(-2,14,2753,2767,-7.2,null,0,d); re(2.7,9.3,2763.8,2767,-7.2,-6.6,0,{dentro=1,ventaglio=1,cx=6.0,cz=2767.0,raggio=3.2})
	re(4.7,7.3,2767,2773,-6.6,null,0,{dentro=1,porta=[2767.6,2768.6]}); re(-7.6,19.6,2770.4,2794,-6.6,null,0,{dentro=1,raggio=13.6,cx=6.0,cz=2784.0}); re(4.5,7.5,2793,2796.4,-6.6,-5.7,2,{dentro=1,passi=5}); re(-11,-6.8,2782.4,2785.6,-6.6,null,0,d)
func griglia():
	var N:=W*H; var m:=PackedByteArray(); m.resize(N); var Q:=PackedFloat32Array(); Q.resize(N)
	for f in FO:
		for j in range(maxi(0,int((f.z0-Z0)/PA)),mini(H,int((f.z1-Z0)/PA)+2)):
			for i in range(maxi(0,int((f.x0-X0)/PA)),mini(W,int((f.x1-X0)/PA)+2)):
				var x:=X0+i*PA; var z:=Z0+j*PA
				if not sta(f,x,z,.001): continue
				var k:=j*W+i; m[k]=8 if f.has("porta") and z>f.porta[0] and z<f.porta[1] else maxi(1,m[k]); Q[k]=alt(f,x,z)
	var a:=distanze(m,false); var c:=distanze(m,true); var s:=PackedFloat32Array(); s.resize(N)
	for i in N: s[i]=((a[i]-.5) if m[i] else (.5-c[i]))*PA
	var t:=s.duplicate() # angoli un poco smussati: ci si scivola meglio
	for j in range(1,H-1):
		for i in range(1,W-1):
			var k:=j*W+i
			if absf(s[k])<1.2: t[k]=(s[k]*4+(s[k-1]+s[k+1]+s[k-W]+s[k+W])*2+s[k-W-1]+s[k-W+1]+s[k+W-1]+s[k+W+1])/16
	var K:=PackedByteArray(); K.resize(N); var fr:=[]
	for i in N: if m[i]: K[i]=1; fr.append(i)
	for giro in 5: # la quota si allarga un poco oltre il bordo
		var nu:=[]
		for k in fr:
			var i:int=k%W; var j:int=k/W
			for e in [[-1,0],[1,0],[0,-1],[0,1]]:
				var u:int=i+e[0]; var v:int=j+e[1]
				if u<0 or v<0 or u>=W or v>=H or K[v*W+u]: continue
				K[v*W+u]=1; Q[v*W+u]=Q[k]; nu.append(v*W+u)
		fr=nu
	var o:=PackedByteArray(); o.resize(N*4)
	for i in N: o.encode_s8(i*4,clampi(roundi(t[i]*16),-127,127)); o[i*4+1]=7 if m[i]==8 else 0; o.encode_s16(i*4+2,clampi(roundi(Q[i]*100),-32000,32000))
	var fi:=FileAccess.open("res://dati/griglia_monte.bin",FileAccess.WRITE); fi.store_buffer(o.compress(FileAccess.COMPRESSION_GZIP)); fi.close(); print("griglia ",W,"x",H)
# distanza in celle dalla cella piu' vicina con m!=0 (pieni) o m==0
func distanze(m:PackedByteArray,pieni:bool)->PackedFloat32Array:
	var N:=W*H; var D:=PackedFloat32Array(); D.resize(N); var G:=99.0
	for i in N: D[i]=0.0 if (m[i]!=0)==pieni else G
	for giro in 2: # passate avanti e indietro, con le diagonali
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
# un Geo per nome: "mondo" con collisione, "sfondo" senza, "luce" acceso, "legno" ferro e legno
func P(tipo:String,x:float,z:float)->Geo:
	var k:=("%s_%d_%d"%[tipo,int(floor(x/40)),int(floor((z-2600)/40))]).replace("-","m")
	if not pezzi.has(k): var g:=Geo.new(false,hash(k)); g.varia=.045; pezzi[k]=g
	return pezzi[k]
func quad(g:Geo,a:Vector3,b:Vector3,c:Vector3,d:Vector3,k:Color): g.tri(a,b,d,k); g.tri(b,c,d,k)
func sc(g:Geo,x0:float,x1:float,y0:float,y1:float,z0:float,z1:float,k:Color): g.scatola(Transform3D(Basis(),Vector3((x0+x1)/2,(y0+y1)/2,(z0+z1)/2)),Vector3(x1-x0,y1-y0,z1-z0),k)
# altezza dell'arco sopra l'imposta: k=.5 tutto sesto, di piu' = acuto
func arc(x:float,w:float,k:float)->float: var r:=k*w; return sqrt(maxf(0,r*r-pow(absf(x)+r-w/2,2)))
# parete con un'apertura ad arco. T: base al centro, x lungo il muro, z spessore
func arco(g:Geo,T:Transform3D,L:float,A:float,w:float,hs:float,k:float,sp:float,c:Color,dx:=0.0):
	var h:=sp/2; var q:=func(x0,x1,ya0,ya1,yb): # colonna con la base inclinata
		var v:=func(x,y,z): return T*Vector3(x,y,z)
		quad(g,v.call(x0,yb,h),v.call(x1,yb,h),v.call(x1,ya1,h),v.call(x0,ya0,h),c); quad(g,v.call(x1,yb,-h),v.call(x0,yb,-h),v.call(x0,ya0,-h),v.call(x1,ya1,-h),c); quad(g,v.call(x0,ya0,h),v.call(x1,ya1,h),v.call(x1,ya1,-h),v.call(x0,ya0,-h),c); quad(g,v.call(x0,yb,-h),v.call(x1,yb,-h),v.call(x1,yb,h),v.call(x0,yb,h),c)
	for s in [-1,1]:
		var a:=dx-w/2 if s<0 else L/2; var b:=-L/2 if s<0 else dx+w/2
		if absf(a-b)>.02: g.scatola(T*Transform3D(Basis(),Vector3((a+b)/2,A/2,0)),Vector3(absf(a-b),A,sp),c)
	var n:=10
	for i in n: var u:=-w/2+w*i/n; var v:=-w/2+w*(i+1)/n; q.call(dx+u,dx+v,hs+arc(u,w,k),hs+arc(v,w,k),A)
	for s in [-1,1]: g.scatola(T*Transform3D(Basis(),Vector3(dx+s*(w/2),hs/2,0)),Vector3(.02,hs,sp),c)
# cornice di pietra lungo l'arco
func ghiera(g:Geo,T:Transform3D,w:float,hs:float,k:float,r:float,c:Color,dz:=0.0,giu:=true):
	var L:=[]; if giu: L.append([Vector3(-w/2,0,dz),Vector3(1,0,0)])
	for i in 13: var x:=-w/2+w*i/12.0; var y:=arc(x,w,k); L.append([Vector3(x,hs+y,dz),Vector3(x*(1.0 if k<.55 else 1.4),y+.001,0).normalized()])
	if giu: L.append([Vector3(w/2,0,dz),Vector3(-1,0,0)])
	var Q:=[]
	for e in L: Q.append([T*e[0],T.basis*(e[1] as Vector3)*r,T.basis.z*r,c])
	g.tubo(Q,6)
func tetto(g:Geo,T:Transform3D,w:float,d:float,h:float,c:Color,m:Color): # due falde, colmo lungo z
	var v:=func(x,y,z): return T*Vector3(x,y,z)
	var e:=w/2+.2; var p:=d/2+.15
	quad(g,v.call(-e,-.1,p),v.call(0,h,p),v.call(0,h,-p),v.call(-e,-.1,-p),c); quad(g,v.call(0,h,p),v.call(e,-.1,p),v.call(e,-.1,-p),v.call(0,h,-p),c)
	var o:=P("fino",T.origin.x,T.origin.z); var nn:=int(2*p/.45) # canali di coppi e colmo
	for i in nn+1: for s in [-1,1]:
		var z:=-p+i*2*p/nn; var a:Vector3=v.call(0,h+.05,z); var b:Vector3=v.call(s*(e+.04),-.06,z); var q:=(b-a).normalized(); var t:=T.basis.z*.085; o.tubo([[a,t,t.cross(q)*(1.0 if s>0 else 1.0),c],[b,t,t.cross(q),c.lightened(.06)]],5)
	o.tubo([[v.call(0,h+.06,p+.05),T.basis.x*.12,T.basis.y*.12,c],[v.call(0,h+.06,-p-.05),T.basis.x*.12,T.basis.y*.12,c]],6)
	g.tri(v.call(-w/2,0,d/2),v.call(w/2,0,d/2),v.call(0,h,d/2),m); g.tri(v.call(w/2,0,-d/2),v.call(-w/2,0,-d/2),v.call(0,h,-d/2),m)
# corridoio voltato da a a b (centro del pavimento), largo w
func galleria(a:Vector3,b:Vector3,w:float,hs:float,k:float,c:Array):
	var dir:=Vector3(b.x-a.x,0,b.z-a.z).normalized(); var la:=Vector3(dir.z,0,-dir.x); var Pn:=[Vector2(-w/2,-.6),Vector2(-w/2,hs*.5),Vector2(-w/2,hs)]
	for i in range(1,12): var x:=-w/2+w*i/12.0; Pn.append(Vector2(x,hs+arc(x,w,k)))
	Pn.append_array([Vector2(w/2,hs),Vector2(w/2,hs*.5),Vector2(w/2,-.6)]); var n:=maxi(1,int((b-a).length()/1.6)); var g:=P("mondo",a.x,a.z)
	for j in n:
		var A:=a.lerp(b,float(j)/n); var B:=a.lerp(b,float(j+1)/n)
		for i in Pn.size()-1: quad(g,A+la*Pn[i].x+Vector3.UP*Pn[i].y,B+la*Pn[i].x+Vector3.UP*Pn[i].y,B+la*Pn[i+1].x+Vector3.UP*Pn[i+1].y,A+la*Pn[i+1].x+Vector3.UP*Pn[i+1].y,caso(c))
	var nr:=maxi(1,int((b-a).length()/3.2))
	for j in nr+1: ghiera(g,Transform3D(Basis(la,Vector3.UP,dir),a.lerp(b,float(j)/nr)),w-.1,hs,k,.13,PI_[2])
func lume(p:Vector3,r:=8.0,en:=2.4,c:=Color(1,.5,.18)): luci.append([p,r,en,c])
func fiaccola(p:Vector3,n:Vector3): # al muro, con la sua luce
	var g:=P("legno",p.x,p.z); g.tubo([[p,Vector3.UP*.03,n.cross(Vector3.UP)*.03,FE],[p+n*.28+Vector3.UP*.1,Vector3.UP*.03,n.cross(Vector3.UP)*.03,FE]],5); g.cono(Transform3D(Basis(),p+n*.3+Vector3.UP*.02),.05,.08,.24,FE,6); P("luce",p.x,p.z).cono(Transform3D(Basis(),p+n*.3+Vector3.UP*.26),.07,.0,.3,Geo.col(0xffa040),5); lume(p+n*.55+Vector3.UP*.35)
func candele(x:float,y:float,z:float,n:int,larg:float,asse:=0):
	for i in n:
		var u:=(i/(n-1.0)-.5)*larg; var q:=Vector3(x+(u if asse==0 else 0.0),y+.12*(i%3),z+(u if asse==1 else 0.0)); P("legno",x,z).cono(Transform3D(Basis(),q),.05,.045,.2,Geo.col(0xb3201c),6); P("luce",x,z).cono(Transform3D(Basis(),q+Vector3.UP*.2),.03,.0,.12,Geo.col(0xffb45e),4)
# ---- terreno ----
func fuori(x:float,z:float)->Array: # [distanza dalle vie, quota]
	var d:=1e9; var q:=0.0; var t:=0.0
	for f in FO:
		if f.has("dentro"): continue
		var cx:=clampf(x,f.x0,f.x1); var cz:=clampf(z,f.z0,f.z1); var l:=Vector2(x-cx,z-cz).length(); d=minf(d,l); var w:=1.0/pow(maxf(l,.25),3); q+=alt(f,cx,cz)*w; t+=w
	return [d,q/t]
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var d:float=f[0]; var h:float=f[1]-.12+no.get_noise_2d(x,z)*1.4*smoothstep(1,9,d)
	h-=maxf(0,d-22)*.42; h-=maxf(0,z-2709)*.62*smoothstep(0,14,z-2709); var r:=Vector2(x-15,z-2680).length()
	return lerpf(maxf(h,-120),-95+no.get_noise_2d(x*.12,z*.12)*95+smoothstep(260,620,r)*80*smoothstep(2300,2700,z)-smoothstep(2520,2300,z)*70,smoothstep(70,240,r))
func santuario(x:float,z:float)->bool: return x>-12 and x<13 and z>2706 and z<2744 or x>-14 and x<24 and z>=2742 and z<2805
func terreno():
	for q in [[2.5,-85.0,115.0,2586.0,2846.0,"mondo_suolo"],[20.0,-585.0,615.0,2086.0,3286.0,"suolo_lontano"]]:
		var g:=Geo.new(false,3); g.varia=.07; var s:float=q[0]; var nx:=int((q[2]-q[1])/s); var nz:=int((q[4]-q[3])/s); var V:=[]
		for j in nz+1:
			for i in nx+1: var x:float=q[1]+i*s; var z:float=q[3]+j*s; V.append(Vector3(x,quota(x,z)-(2.5 if s>10 and x>-100 and x<130 and z>2570 and z<2860 else 0.0),z))
		for j in nz:
			for i in nx:
				var a:Vector3=V[j*(nx+1)+i]; var b:Vector3=V[j*(nx+1)+i+1]; var c:Vector3=V[(j+1)*(nx+1)+i+1]; var d:Vector3=V[(j+1)*(nx+1)+i]; var m:=(a+c)/2
				if s<10 and santuario(m.x,m.z) or s>10 and m.x>-75 and m.x<105 and m.z>2596 and m.z<2836: continue
				for t in ([[a,b,d],[b,c,d]] if (i+j)%2 else [[a,b,c],[a,c,d]]):
					var nn:Vector3=(t[2]-t[0]).cross(t[1]-t[0]).normalized(); var k:=caso([Geo.col(0x7d7348),Geo.col(0x6c6a40),Geo.col(0x8c7c52),Geo.col(0x5c6238)]); if nn.y<.8: k=k.lerp(caso(PI_),.7)
					g.tri(t[0],t[1],t[2],k)
		posa(g,q[5],MO,s<10)
	var on:=mat("mare","mare_monte",{onde=load("res://risorse/onde.tres"),grana=load("res://risorse/grana.tres"),riva=Vector2(-1e4,-1e4)}); var pm:=PlaneMesh.new(); pm.size=Vector2(2600,1500); var mi:=MeshInstance3D.new(); mi.mesh=pm; mi.material_override=on; mi.position=Vector3(0,-118,1620); mi.cast_shadow=0; nodo(R,mi,"Golfo")
func posa(g:Geo,n:String,m:Material,col:=true):
	if g.v.is_empty(): return
	var me:=g.mesh(); var mi:=MeshInstance3D.new(); mi.mesh=salva(me,n); mi.material_override=m; nodo(R.get_node("Mondo"),mi,n)
	if n.begins_with("fino"): mi.cast_shadow=0; mi.visibility_range_end=80
	if m==LU: mi.cast_shadow=0
	if col: var b:=StaticBody3D.new(); nodo(mi,b,"Corpo"); var s:=CollisionShape3D.new(); var cp:=ConcavePolygonShape3D.new(); cp.backface_collision=true; cp.set_faces(g.v); s.shape=salva(cp,n+"_forma"); nodo(b,s,"Forma")
func altrove(f:Dictionary,x:float,z:float)->bool:
	for e in FO: if not is_same(e,f) and sta(e,x,z): return true
	return false
func pavimenti():
	var G:={chianche=Geo.new(false,1),terra=Geo.new(false,2)}
	for f in FO:
		if f.has("ventaglio"): continue
		var g:Geo=G.terra if f.has("terra") else G.chianche; var b:=.45
		if f.has("passi"): # gradini veri, alzata per alzata
			var n:int=f.passi; var gg:=P("mondo",(f.x0+f.x1)/2,f.z0)
			for i in n:
				var u0:=float(i)/n; var u1:=float(i+1)/n; var y:=lerpf(f.ya,f.yb,(i+.5)/n); var k:=caso(PI_)
				if f.asse==2: sc(gg,f.x0-b,f.x1+b,y-1.2,y,lerpf(f.z0,f.z1,u0),lerpf(f.z0,f.z1,u1),k)
				else: sc(gg,lerpf(f.x0,f.x1,u0),lerpf(f.x0,f.x1,u1),y-1.2,y,f.z0-b,f.z1+b,k)
			continue
		var xs:=[f.x0-b]; var zs:=[f.z0-b]; var nx:=maxi(1,int((f.x1-f.x0)/1.5)); var nz:=maxi(1,int((f.z1-f.z0)/1.5))
		for i in nx+1: xs.append(lerpf(f.x0,f.x1,float(i)/nx))
		for i in nz+1: zs.append(lerpf(f.z0,f.z1,float(i)/nz))
		xs.append(f.x1+b); zs.append(f.z1+b)
		for i in xs.size()-1:
			for j in zs.size()-1:
				var cx:float=(xs[i]+xs[i+1])/2; var cz:float=(zs[j]+zs[j+1])/2
				if not sta(f,cx,cz) and altrove(f,cx,cz) or f.has("raggio") and Vector2(cx-f.cx,cz-f.cz).length()>f.raggio+1.6: continue
				var v:=func(x,z): return Vector3(x,alt(f,x,z),z)
				quad(g,v.call(xs[i],zs[j]),v.call(xs[i+1],zs[j]),v.call(xs[i+1],zs[j+1]),v.call(xs[i],zs[j+1]),Color.WHITE)
	posa(G.chianche,"chianche",load("res://materiali/suolo_chianche.tres")); posa(G.terra,"terra",load("res://materiali/suolo_terra.tres"))
	var ve:=P("mondo",6,2766) # gradini a ventaglio davanti alle porte di bronzo
	for i in 4: var r:=3.2-i*.5; var y:=-7.2+.15*(i+1); ve.tubo([[Vector3(6,y-.15,2767.2),Vector3(0,0,r),Vector3(r,0,0),PI_[i]],[Vector3(6,y,2767.2),Vector3(0,0,r),Vector3(r,0,0),PI_[i]]],28)
# ---- case ----
func ingombro(x0:float,x1:float,z0:float,z1:float,m:=.3)->bool:
	for o in occ: if x0<o[1]-.05 and x1>o[0]+.05 and z0<o[3]-.05 and z1>o[2]+.05: return true
	for f in FO: if x0<f.x1+m and x1>f.x0-m and z0<f.z1+m and z1>f.z0-m: return true
	return santuario((x0+x1)/2,(z0+z1)/2)
# faccia verso n (asse), centro della facciata in p
func casa(p:Vector3,n:Vector2,w:float,h:float,d:float,vicina:=true)->bool:
	var c:=Vector2(p.x,p.z)-n*d/2; var hx:=(w if n.x==0 else d)/2; var hz:=(d if n.x==0 else w)/2
	if ingombro(c.x-hx,c.x+hx,c.y-hz,c.y+hz): return false
	occ.append([c.x-hx,c.x+hx,c.y-hz,c.y+hz]); var g:=P("mondo" if vicina else "sfondo",p.x,p.z); var T:=Transform3D(Basis(Vector3(n.y,0,-n.x),Vector3.UP,Vector3(n.x,0,n.y)),Vector3(c.x,p.y,c.y)); var k:=caso(BI)
	g.scatola(T*Transform3D(Basis(),Vector3(0,h/2-3,0)),Vector3(w,h+6,d),k); tetto(g,T*Transform3D(Basis(),Vector3(0,h,0)),w,d,w*rng.randf_range(.28,.42),caso(CO),k)
	if rng.randf()<.75: var cx:=w*rng.randf_range(-.3,.3); sc_t(g,T,cx,h+1.3,-d*.2,.55,2.4,.55,k); sc_t(g,T,cx,h+2.55,-d*.2,.75,.14,.75,caso(CO))
	var f:=d/2; var pt:=w*rng.randf_range(-.22,.22); var col:=caso([Geo.col(0x3b2a20),Geo.col(0x2f5a45),Geo.col(0x24506e),Geo.col(0x5a2a20)]); sc_t(g,T,pt,1.05,f,1.25,2.35,.12,caso(PI_)); sc_t(g,T,pt,1.0,f+.05,.95,2.05,.1,col)
	var y:=3.4
	while y<h-.3:
		for a in ([-.25,.25] if w>3.6 else [0.0]):
			if rng.randf()<.75: var acc:=rng.randf()<.16; sc_t(P("luce",p.x,p.z) if acc else g,T,a*w,y,f+.02,.66,.95,.1,Geo.col(0xffa850) if acc else SC); infissi(T*Transform3D(Basis(),Vector3(a*w,y,f+.05)),.66,.95,col)
		y+=2.5
	if not vicina: return true
	# da vicino: zoccolo, cornicione, pannelli e maniglia, gradino, pluviale, coppi in rilievo, finestre sui fianchi
	var o:=P("sfondo",p.x,p.z); var L:=P("legno",p.x,p.z); sc_t(o,T,0,.3,f+.02,w,.7,.1,caso(PI_)); sc_t(o,T,0,h-.14,f+.05,w+.08,.16,.16,caso(PI_)); sc_t(o,T,pt,.04,f+.3,1.5,.14,.6,caso(PI_))
	for s in [-1,1]: for q in [[.45,.6],[1.15,.62],[1.72,.32]]: sc_t(o,T,pt+s*.23,q[0],f+.11,.36,q[1],.04,col.lightened(.06))
	sc_t(L,T,pt+.07,1.05,f+.15,.05,.13,.05,FE); sc_t(L,T,w/2-.2,h/2,f+.07,.09,h-.3,.09,Geo.col(0x6b5a4a))
	for s in [-1,1]: if rng.randf()<.7 and h>3.6: var F:=T*Transform3D(Basis(Vector3.UP,s*PI/2),Vector3(s*(w/2+.03),h*.62,rng.randf_range(-.2,.2)*d)); sc_t(o,F,0,0,-.02,.62,.9,.06,SC); infissi(F,.62,.9,col)
	if h>5.2 and w>3.6 and rng.randf()<.4: # balconcino di ferro
		sc_t(o,T,-.25*w,2.86,f+.3,1.2,.1,.6,caso(PI_)); for i in 9: sc_t(L,T,-.25*w-.56+i*.14,3.3,f+.57,.025,.8,.025,FE)
		for s in [-1,1]: sc_t(L,T,-.25*w+s*.57,3.3,f+.32,.025,.8,.5,FE); sc_t(o,T,-.25*w+s*.4,2.7,f+.18,.12,.24,.34,caso(PI_))
		sc_t(L,T,-.25*w,3.72,f+.57,1.2,.04,.04,FE)
	return true
func infissi(T:Transform3D,w:float,h:float,im:Color): # cornice, davanzale, telaio e spesso le imposte aperte; T al centro del vano
	var g:=P("sfondo",T.origin.x,T.origin.z); var k:=caso(PI_); sc_t(g,T,0,h/2+.08,.03,w+.3,.16,.14,k); sc_t(g,T,0,-h/2-.06,.08,w+.36,.12,.26,k)
	for s in [-1,1]: sc_t(g,T,s*(w/2+.06),0,.02,.12,h,.12,k)
	var L:=P("legno",T.origin.x,T.origin.z); sc_t(L,T,0,0,.01,.05,h,.05,Geo.col(0x5a4030)); sc_t(L,T,0,h*.14,.01,w,.05,.05,Geo.col(0x5a4030))
	if rng.randf()<.45: for s in [-1,1]: sc_t(g,T,s*(w*.75+.12),0,.05,w*.5,h,.05,im); for i in 5: sc_t(g,T,s*(w*.75+.12),-h/2+h*(i+.5)/5,.085,w*.4,h*.07,.03,im.darkened(.25))
func sc_t(g:Geo,T:Transform3D,x:float,y:float,z:float,sx:float,sy:float,sz:float,k:Color):
	if sx>0: g.scatola(T*Transform3D(Basis(),Vector3(x,y,z)),Vector3(sx,sy,sz),k)
# fila di case a schiera, facciate lungo a-b
func fila(a:Vector2,b:Vector2,n:Vector2):
	var L:=(b-a).length(); var u:=(b-a).normalized(); var s:=0.0
	while s<L-1.2:
		var w:=minf(rng.randf_range(3.6,5.0),L-s); if L-s-w<1.6: w=L-s
		var c:=a+u*(s+w/2); var y:=1e9
		for t in [0.0,.5,1.0]: var q:Vector2=a+u*(s+w*t)+n*.6; y=minf(y,fuori(q.x,q.y)[1])
		for d in [rng.randf_range(5,6.4),4.0,2.6]: if casa(Vector3(c.x,y,c.y),n,w-.02,rng.randf_range(3.9,6.6),d): break
		s+=w
func rione():
	var S:=Vector2(0,1); var N:=Vector2(0,-1); var E:=Vector2(-1,0); var O:=Vector2(1,0) # verso cui guarda la facciata: sud e' -z
	for q in [[3.4,2609,3.4,2616,E],[3.0,2616,3.0,2647.6,E],[-3.4,2611,-3.4,2616,O],[-3.0,2616,-3.0,2628.1,O],[-3.0,2631.9,-3.0,2647.6,O],[-9.5,2628.1,-16,2628.1,S],[-9.5,2631.9,-15.6,2631.9,N],[-24.4,2625,-24.4,2635,O],[-24.4,2635.4,-15.6,2635.4,N],[-24.4,2624.6,-15.6,2624.6,S],
		[-12,2647.6,-9,2647.6,S],[9,2647.6,14,2647.6,S],[10.4,2648,10.4,2655.6,E],[10.4,2662.4,10.4,2670,E],[3.4,2670.4,12,2670.4,N],[-12,2670.4,-3.4,2670.4,N],[16.5,2655.6,43.4,2655.6,S],[16.5,2662.4,43.4,2662.4,N],[3.4,2675.5,3.4,2685.6,E],[-3.4,2675.5,-3.4,2685.6,O],[-9.4,2686,-9.4,2691.8,O]]: fila(Vector2(q[0],q[1]),Vector2(q[2],q[3]),q[4])
	for r in 17: # il resto del paese, a file verso valle
		for i in 26:
			var x:=-72.0+i*5.2+rng.randf_range(-.4,.4); var z:=2604.0+r*6.4; var d:=fuori(x,z)[0] as float
			if d>46 or rng.randf()<d*.012 or Vector2(x-57,z-2664).length()<22: continue
			casa(Vector3(x,quota(x,z),z),N,rng.randf_range(4,5),rng.randf_range(3.4,6.2),5.6,d<4)
func muretti(): # dove non c'e' una casa a chiudere la via
	for f in FO:
		if f.has("dentro"): continue
		for l in [[f.x0,f.z0,f.x1,f.z0,0,-1],[f.x0,f.z1,f.x1,f.z1,0,1],[f.x0,f.z0,f.x0,f.z1,-1,0],[f.x1,f.z0,f.x1,f.z1,1,0]]:
			var a:=Vector2(l[0],l[1]); var b:=Vector2(l[2],l[3]); var n:=Vector2(l[4],l[5]); var k:=int((b-a).length()/1.0)
			for i in k:
				var p:=a.lerp(b,(i+.5)/k)+n*.62; var li:=true
				if santuario(p.x,p.y+1.2) or f.z1==2705.0 and l[4]==1: continue
				for e in FO: if sta(e,p.x,p.y,.25): li=false
				for o in occ: if p.x>o[0]-.3 and p.x<o[1]+.3 and p.y>o[2]-.3 and p.y<o[3]+.3: li=false
				if li: var y:=fuori(p.x,p.y)[1] as float; var h:=rng.randf_range(.85,1.1); P("mondo",p.x,p.y).scatola(Transform3D(Basis(Vector3.UP,rng.randf_range(-.04,.04)),Vector3(p.x,y+h/2-.6,p.y)),Vector3(1.06 if l[4]==0 else .5,h+1.2,.5 if l[4]==0 else 1.06),caso(PI_))
# ---- monumenti ----
func ottagono(g:Geo,x:float,z:float,y0:float,y1:float,r0:float,r1:float,k:Color,n:=8): g.tubo([[Vector3(x,y0,z),Vector3(0,0,r0),Vector3(r0,0,0),k],[Vector3(x,y1,z),Vector3(0,0,r1),Vector3(r1,0,0),k]],n,true,true,0,0,.5)
func rotari(): # battistero di San Giovanni in Tumba: base quadrata, tamburo ottagono, tamburo ellittico, cupola
	var g:=P("mondo",-17,2655); var x:=-17.6; var z:=2654.5; sc(g,x-5,x+5,2,18,z-5.2,z+5.2,PI_[0]); sc(g,x-5.2,x+5.2,17.7,18.1,z-5.4,z+5.4,PI_[2]); ottagono(g,x,z,18,22,4.7,4.6,PI_[1]); ottagono(g,x,z,22,22.3,4.9,4.9,PI_[2]); ottagono(g,x,z,22.3,25.5,3.9,3.7,PI_[0],14); g.tubo([[Vector3(x,25.5,z),Vector3(0,0,3.9),Vector3(3.9,0,0),PI_[2]],[Vector3(x,27.6,z),Vector3(0,0,2.7),Vector3(2.7,0,0),PI_[1]],[Vector3(x,28.6,z),Vector3(0,0,.4),Vector3(.4,0,0),PI_[1]]],14)
	occ.append([x-5.2,x+5.2,z-5.4,z+5.4]); var T:=Transform3D(Basis(Vector3(0,0,-1),Vector3.UP,Vector3(1,0,0)),Vector3(x+5.02,8,z))
	for s in [-3.3,0.0,3.3]: ghiera(g,T*Transform3D(Basis(),Vector3(s,0,0)),2.7,5.6,.5,.14,PI_[2])
	portale(g,T,1.7,2.4,.5); 
	for i in 8: var a:=(i+.5)*TAU/8; var q:=Vector3(x+sin(a)*4.35,18.6,z+cos(a)*4.35); ghiera(g,Transform3D(Basis(Vector3.UP,a),q),1.8,1.6,.5,.1,PI_[2]); g.scatola(Transform3D(Basis(Vector3.UP,a),q+Vector3.UP*1.1),Vector3(.45,1.5,.12),SC)
	# Santa Maria Maggiore, accanto
	z=2665.4; sc(g,-24,-12.7,2,17,z-5,z+5,PI_[2]); var TT:=Transform3D(Basis(Vector3(0,0,-1),Vector3.UP,Vector3(1,0,0)),Vector3(-18.35,17,z)); tetto(g,TT,10,11.3,2.6,CO[1],PI_[2]); occ.append([-24,-12.7,z-5,z+5]); T=Transform3D(Basis(Vector3(0,0,-1),Vector3.UP,Vector3(1,0,0)),Vector3(-12.68,8,z))
	for s in [-3.6,-1.8,1.8,3.6]: ghiera(g,T*Transform3D(Basis(),Vector3(s,0,0)),1.6,4.6,.5,.1,PI_[0])
	portale(g,T,1.9,2.7,.5); for s in [-1,1]: g.cono(T*Transform3D(Basis(),Vector3(s*1.5,0,.6)),.14,.12,3.0,PI_[2],8)
	g.scatola(T*Transform3D(Basis(),Vector3(0,3.1,.45)),Vector3(3.5,.2,.9),PI_[0]); tetto(g,T*Transform3D(Basis(),Vector3(0,3.2,.45)),3.3,.9,1.0,PI_[1],PI_[2]); g.sasso(T*Transform3D(Basis().scaled(Vector3(.55,.55,.1)),Vector3(0,6.7,0)),SC,1,0)
func portale(g:Geo,T:Transform3D,w:float,hs:float,k:float,aperto:=false):
	for i in 3: ghiera(g,T*Transform3D(Basis(),Vector3(0,0,.02+.06*i)),w+.35+.3*i,hs+.1,k,.1,PI_[(i+1)%3])
	if aperto: return
	g.scatola(T*Transform3D(Basis(),Vector3(0,hs/2,.02)),Vector3(w,hs,.1),Geo.col(0x2c1e18)); g.scatola(T*Transform3D(Basis(),Vector3(0,hs/2,.06)),Vector3(.05,hs,.08),SC)
	for i in 8: var x:=-w/2+w*(i+.5)/8; var h:=arc(x,w,k); g.scatola(T*Transform3D(Basis(),Vector3(x,hs+h/2,.0)),Vector3(w/8+.01,h,.1),PI_[2]) # lunetta
	g.scatola(T*Transform3D(Basis(),Vector3(0,hs+.05,.08)),Vector3(w+.3,.18,.16),PI_[0])
	for s in [-1,0,1]: g.sasso(T*Transform3D(Basis().scaled(Vector3(.14,.3,.1)),Vector3(s*w*.2,hs+.42+(0.0 if s else .12),.08)),PI_[1],1,.1) # figure
func castello(): # Torre dei Giganti: pentagono, 18 metri
	var g:=P("mondo",58,2676); var x:=59.0; var z:=2681.0; var t:=[]
	for i in 7: var y:=6.0+i*(26.0/6); t.append([Vector3(x,y,z),Vector3(0,0,8.6-.12*i),Vector3(8.6-.12*i,0,0),caso(PI_)])
	g.tubo(t,5,true,true,.012,0,.5); occ.append([50,68,2672.6,2690])
	for i in 15: var a:=TAU*i/15; var rr:=7.0 if i%3 else 7.6; if i%4!=1: g.scatola(Transform3D(Basis(Vector3.UP,a),Vector3(x+sin(a)*rr,32.5,z+cos(a)*rr)),Vector3(1.7,1.7,1.1),caso(PI_))
	var T:=Transform3D(Basis(Vector3(-1,0,0),Vector3.UP,Vector3(0,0,-1)),Vector3(x,14,2673.95)); portale(g,T,1.6,2.3,.5); g.scatola(T*Transform3D(Basis(),Vector3(0,9.5,-.05)),Vector3(.5,1.5,.5),SC); g.scatola(T*Transform3D(Basis(),Vector3(0,9.5,-.1)),Vector3(.9,2.0,.4),PI_[2])
	var mu:=func(x0,x1,z0,z1,h): # mura con i merli
		sc(g,x0,x1,4,14+h,z0,z1,caso(PI_)); occ.append([x0,x1,z0,z1]); var lx:float=x1-x0; var lz:float=z1-z0; var n:=int(maxf(lx,lz)/1.7)
		for i in n: if rng.randf()<.8: var u:=(i+.5)/n; var px:float=lerpf(x0,x1,u) if lx>lz else (x0+x1)/2; var pz:float=(z0+z1)/2 if lx>lz else lerpf(z0,z1,u); g.scatola(Transform3D(Basis(),Vector3(px,14.5+h,pz)),Vector3(.95 if lx>lz else lx,1.0,lz if lx>lz else .95),caso(PI_))
	mu.call(43.6,66.4,2646,2647.5,4.6); mu.call(66.5,68.2,2646,2673,5.4); mu.call(42.1,43.6,2662.5,2673.6,5.0); mu.call(42.1,43.6,2646,2655.5,5.0); mu.call(43.6,51.6,2672.5,2674.0,5.0); mu.call(65.8,68.2,2672.5,2674.0,6.0)
	for q in [[42.8,2645.8,3.2,24.0],[68.0,2646.0,3.6,26.0]]: ottagono(g,q[0],q[1],2,q[3],q[2]+.7,q[2],PI_[1],14); ottagono(g,q[0],q[1],q[3],q[3]+.9,q[2]+.35,q[2]+.35,PI_[2],14)
	arco(g,Transform3D(Basis(Vector3(0,0,-1),Vector3.UP,Vector3(1,0,0)),Vector3(42.9,13.8,2659)),8.0,8.4,6.4,3.2,.7,1.4,PI_[2])
	for q in [[47,2650.4],[63.4,2651.2],[48.4,2669.6]]: # crolli lungo i muri
		for i in 7: g.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3.ONE*rng.randf_range(.25,.7)),Vector3(q[0]+rng.randf_range(-1,1)*1.1,14.1,q[1]-2.0*signf(2660-q[1])+rng.randf_range(-.5,.5))),caso(PI_),1,.25,i)
	fiaccola(Vector3(56.4,17,2673.9),Vector3(0,0,-1)); fiaccola(Vector3(61.6,17,2673.9),Vector3(0,0,-1)); fiaccola(Vector3(43.7,17,2664.5),Vector3(1,0,0))
func campanile(): # ottagono, quattro ordini, cima tronca
	var g:=P("mondo",13.6,2690); var x:=14.2; var z:=2690.2; var y:=6.0; var r:=4.2; occ.append([x-4.4,x+4.4,z-4.4,z+4.4])
	for o in 4:
		var h:float=[9.5,6.5,6.2,5.8][o]; ottagono(g,x,z,y,y+h,r,r-.12,PI_[o%2]); ottagono(g,x,z,y+h,y+h+.35,r+.3,r+.3,PI_[2])
		for i in 8:
			var a:=(i+0.0)*TAU/8; var ap:=(r-.06)*cos(PI/8); var T:=Transform3D(Basis(Vector3.UP,a),Vector3(x+sin(a)*ap,y+(4.4 if o==0 else .4),z+cos(a)*ap)); var w:=1.9 if o else 2.2; var hs:=h-2.6 if o else h-6.4
			ghiera(g,T,w,hs,.5 if o==0 else .7,.13,PI_[2])
			if o: 
				g.scatola(T*Transform3D(Basis(),Vector3(-.4,hs*.55,.0)),Vector3(.55,hs*.8,.12),SC); g.scatola(T*Transform3D(Basis(),Vector3(.4,hs*.55,.0)),Vector3(.55,hs*.8,.12),SC); g.cono(T*Transform3D(Basis(),Vector3(0,.2,.1)),.07,.07,hs*.8,PI_[2],6)
		for i in 8: var a:=(i+.5)*TAU/8; g.cono(Transform3D(Basis(),Vector3(x+sin(a)*(r-.02),y,z+cos(a)*(r-.02))),.2,.2,h,PI_[2],6)
		y+=h+.35; r-=.22
	ottagono(g,x,z,y,y+.7,r-.3,r-.5,PI_[1])
func michele(g:Geo,T:Transform3D,k:Color,oro:Color): # San Michele: giovane, ali aperte, spada alzata, il demonio sotto i piedi
	var v:=func(y,rx,rz,z=0.0,x=0.0): return [T*Vector3(x,y,z),T.basis.z*rz,T.basis.x*rx,k]
	g.tubo([v.call(.25,.2,.17),v.call(.5,.21,.17),v.call(.72,.25,.2),v.call(.9,.19,.15),v.call(1.05,.17,.13),v.call(1.3,.21,.15),v.call(1.42,.17,.12),v.call(1.47,.06,.06),v.call(1.53,.055,.055)],10)
	g.sasso(T*Transform3D(Basis().scaled(Vector3(.105,.135,.115)),Vector3(0,1.64,.01)),k,1,0); g.sasso(T*Transform3D(Basis().scaled(Vector3(.13,.1,.13)),Vector3(0,1.7,-.02)),k,1,.2)
	var br:=func(a:Vector3,b:Vector3,r:float,c:Color): var d:=T.basis*(b-a).normalized(); var u:=d.cross(T.basis.z if absf(d.dot(T.basis.z.normalized()))<.9*d.length() else T.basis.x).normalized()*r*T.basis.x.length(); g.tubo([[T*a,u,d.normalized().cross(u),c],[T*b,u*.8,d.normalized().cross(u)*.8,c]],6)
	br.call(Vector3(-.2,1.36,0),Vector3(-.4,1.55,.08),.06,k); br.call(Vector3(-.4,1.55,.08),Vector3(-.3,1.85,.12),.05,k); br.call(Vector3(-.36,1.84,.12),Vector3(.22,2.2,.02),.022,oro); br.call(Vector3(.2,1.36,0),Vector3(.4,1.12,.1),.06,k); br.call(Vector3(.4,1.12,.1),Vector3(.3,.92,.22),.05,k)
	for s in [-1,1]:
		br.call(Vector3(s*.09,.3,.05),Vector3(s*.1,.05,.08),.065,k)
		for i in 5: var a:=T*Vector3(s*.08,1.32-i*.05,-.13); var b:=T*Vector3(s*(.62-i*.07),1.95-i*.33,-.28); var m:=T*Vector3(s*(.42-i*.02),1.75-i*.24,-.24); g.tri(a,m,b,oro); g.tri(a,b,T*Vector3(s*(.3-i*.02),1.3-i*.2,-.2),oro)
	g.sasso(T*Transform3D(Basis.from_euler(Vector3(0,0,.2)).scaled_local(Vector3(.42,.13,.2)),Vector3(0,.05,.05)),Geo.col(0x6e6258),1,.3,4)
func facciata():
	var g:=P("mondo",0,2706); var c:=PI_[2]
	for s in [-3.4,3.4]:
		var T:=Transform3D(Basis(),Vector3(s,10,2705.9)); arco(g,T,6.8,7.0,5.2,3.0,.5,1.2,c); ghiera(g,T,5.2,3.0,.5,.16,PI_[0],-.6); ghiera(g,T,5.7,3.0,.5,.1,PI_[1],-.62,false)
	for x in [-6.4,0.0,6.4]: sc(g,x-.95 if x==0 else x-.5,x+.95 if x==0 else x+.5,12.7,13.0,2705.15,2706.6,PI_[0])
	sc(g,-6.8,6.8,17,19.6,2705.3,2706.5,c); var f:=Transform3D(Basis(),Vector3(0,19.6,2705.9)); tetto(g,f,13.6,1.2,3.6,PI_[0],c)
	sc(g,-6.8,6.8,16.9,17.1,2705.1,2705.4,PI_[0])
	for s in [-1,1]: # archetti e dentelli lungo il timpano
		for i in 11: var u:=(i+.5)/11; g.scatola(Transform3D(Basis(Vector3.BACK,-s*atan2(3.6,6.8)),Vector3(s*6.8*(1-u),19.35+3.6*u-.25,2705.2)),Vector3(.34,.4,.2),PI_[0])
		ghiera(g,Transform3D(Basis(),Vector3(s*3.5,18.2,2705.28)),.01,0,.5,.01,c); rosetta(g,Vector3(s*3.6,18.3,2705.25),.62)
	var T:=Transform3D(Basis(Vector3.UP,PI),Vector3(0,17.45,2705.28)); g.scatola(T*Transform3D(Basis(),Vector3(0,1.25,.01)),Vector3(1.3,2.3,.06),SC); ghiera(g,T,1.5,1.9,.5,.12,PI_[0],.08); michele(g,T*Transform3D(Basis().scaled(Vector3.ONE*1.05),Vector3(0,.1,.2)),Geo.col(0xf2ede2),Geo.col(0xe6dcc6)); g.scatola(T*Transform3D(Basis(),Vector3(0,.0,.2)),Vector3(1.4,.2,.5),PI_[0]); g.sasso(Transform3D(Basis().scaled(Vector3(.4,.5,.12)),Vector3(0,21.3,2705.2)),PI_[0],1,.1)
	# portico interno: volta, due portali gotici con le scritte
	sc(g,-6.4,-6.0,9,18,2706.4,2711.4,c); sc(g,6.0,6.4,9,18,2706.4,2711.4,c); sc(g,-6.4,6.4,17.2,17.6,2706.4,2711.6,PI_[1])
	arco(g,Transform3D(Basis(),Vector3(-3.4,10,2711.6)),5.2,7.4,3.2,2.7,.75,.6,PI_[0]); sc(g,-.8,6.4,10,17.4,2711.3,2711.9,PI_[0])
	for s in [-3.4,3.4]: portale(g,Transform3D(Basis(Vector3.UP,PI),Vector3(s,10,2711.28)),3.0 if s<0 else 2.6,2.7 if s<0 else 2.6,.75,s<0)
	for q in [[-3.4,"TERRIBILIS EST\nLOCUS ISTE"],[3.4,"HIC DOMUS DEI EST\nET PORTA COELI"]]:
		sc(g,q[0]-1.3,q[0]+1.3,15.65,16.65,2711.16,2711.3,Geo.col(0xece4d4)); var l:=Label3D.new(); l.text=q[1]; l.font=load("res://font/"+carattere()); l.font_size=64; l.pixel_size=.0052; l.outline_size=0; l.modulate=Color(.13,.09,.08); l.shaded=true; l.double_sided=false; l.position=Vector3(q[0],16.15,2711.13); l.rotation.y=PI; nodo(R,l,"Scritta%d"%int(q[0]))
	lume(Vector3(0,15.6,2709),9,2.0); fiaccola(Vector3(-.0,13.1,2711.25),Vector3(0,0,-1))
	# recinto del sagrato: pilastri con la pigna e cancellata a ovest, casa intonacata a est
	var fe:=P("legno",9.5,2700)
	for i in 5: var z:=2694.9+i*2.4; sc(g,9.35,9.95,9.6,12.1,z-.3,z+.3,PI_[2]); sc(g,9.25,10.05,12.1,12.3,z-.4,z+.4,PI_[0]); g.cono(Transform3D(Basis(),Vector3(9.65,12.3,z)),.2,.26,.25,PI_[1],7); g.cono(Transform3D(Basis(),Vector3(9.65,12.55,z)),.26,.02,.45,PI_[1],7)
	for i in 34: var z:=2695.2+i*.28; if fposmod(z-2694.9,2.4)>.35: fe.cono(Transform3D(Basis(),Vector3(9.65,10,z)),.018,.018,1.9,FE,4); fe.cono(Transform3D(Basis(),Vector3(9.65,11.9,z)),.035,.0,.18,FE,4)
	for y in [10.25,11.75]: sc(fe,9.63,9.67,y,y+.05,2695,2704.6,FE)
	var k:=Geo.col(0xe9dcc0); sc(g,-17,-9.4,4,17.5,2692,2706.4,k); occ.append([-17,-9.4,2692,2706.4]); sc(g,-17.2,-9.2,17.4,17.8,2691.8,2706.6,PI_[0]); var E:=Transform3D(Basis(Vector3(0,0,-1),Vector3.UP,Vector3(1,0,0)),Vector3(-9.38,10,2700.4)); portale(g,E,2.6,2.5,.5); rosetta(g,Vector3(-9.35,15.2,2700.4),.7,true); sc(g,-10.6,-9.6,17.8,20.2,2699.6,2699.9,k); sc(g,-10.6,-9.6,17.8,20.2,2700.9,2701.2,k); sc(g,-10.7,-9.5,20.2,20.5,2699.4,2701.4,PI_[0]); g.cono(Transform3D(Basis(),Vector3(-10.1,19.2,2700.4)),.34,.12,.6,Geo.col(0x6a5a34),9)
	for z in [2695.0,2703.8]: g.scatola(E*Transform3D(Basis(),Vector3(2700.4-z,3.2,.0)),Vector3(1.0,1.5,.12),SC); g.scatola(E*Transform3D(Basis(),Vector3(2700.4-z,2.35,.08)),Vector3(1.3,.14,.24),PI_[0])
	fiaccola(Vector3(-9.35,12.8,2697.6),Vector3(1,0,0)); fiaccola(Vector3(6.6,13.6,2705.25),Vector3(0,0,-1)); fiaccola(Vector3(-6.6,13.6,2705.25),Vector3(0,0,-1))
func carattere()->String:
	for f in DirAccess.get_files_at("res://font"): if f.begins_with("grenze") and f.ends_with("700-normal.woff2"): return f
	return ""
func rosetta(g:Geo,p:Vector3,r:float,est:=false):
	var B:=Basis(Vector3.UP,PI/2) if est else Basis(Vector3.UP,PI); g.tubo([[p-B.z*.02,B.x*r,B.y*r,SC],[p+B.z*.03,B.x*r,B.y*r,SC]],14)
	for i in 8: var a:=TAU*i/8; g.scatola(Transform3D(B*Basis(Vector3.BACK,a),p+B*(Vector3(-sin(a),cos(a),0)*r*.5)+B.z*.05),Vector3(.07,r,.08),PI_[2])
	for i in 14: var a:=TAU*i/14; var b:=TAU*(i+1)/14; var A:=p+B*(Vector3(cos(a),sin(a),0)*r)+B.z*.06; var C:=p+B*(Vector3(cos(b),sin(b),0)*r)+B.z*.06; var u:=(C-A).normalized(); g.tubo([[A,B.z*.08,u.cross(B.z)*.08,PI_[0]],[C,B.z*.08,u.cross(B.z)*.08,PI_[0]]],5)
func involucro(): # muri e tetti attorno a scale e grotta: fuori sono la chiesa, dentro tengono fuori la luce
	var g:=P("sfondo",0,2725); var c:=PI_[2]; sc(g,-12,-6.9,8,17,2706.6,2707.2,c); sc(g,6.9,13,8,17,2706.6,2707.2,c)
	sc(g,-12.4,-12,-60,17,2706.6,2743,c); sc(g,13,13.4,-60,17,2706.6,2743,c); sc(g,-12.4,13.4,8,17,2743,2743.4,c); sc(g,-12.4,13.4,17,17.4,2706.6,2743.4,CO[1])
	sc(g,-14.4,-14,-70,8,2743,2805,c); sc(g,24,24.4,-70,8,2743,2805,c); sc(g,-14.4,24.4,-70,8,2804.6,2805,c); sc(g,13.4,24.4,-40,8,2743,2743.4,c); sc(g,-14.4,-12.4,-40,8,2743,2743.4,c)
	sc(g,-14.4,24.4,8,8.4,2743,2752.4,CO[0]); sc(g,-14.4,24.4,8,8.4,2767.6,2805,CO[0]); sc(g,-14.4,-2.6,8,8.4,2752.4,2767.6,CO[0]); sc(g,14.6,24.4,8,8.4,2752.4,2767.6,CO[0])
func scale_():
	var c:=[PI_[0],PI_[1],PI_[3],GR[2]]; var w:=5.2; var hs:=2.6; var k:=.7; var x:=-3.4; var x2:=7.5; var zc:=2733.0; var g:=P("mondo",x,2725); var A:=6.6
	galleria(Vector3(x,10,2711.8),Vector3(x,10,2715),w,hs,k,c); galleria(Vector3(x,10,2715),Vector3(x,6.6,2721.3),w,hs,k,c); galleria(Vector3(x,6.6,2721.3),Vector3(x,6.6,2724.3),w,hs,k,c); galleria(Vector3(x,6.6,2724.3),Vector3(x,3,2730.4),w,hs,k,c)
	# pianerottolo che volta a ovest
	sc(g,-6.4,-6,2,3+A,2730.4,2735.6,c[0]); sc(g,-6,-.8,2,3+A,2735.6,2736,c[0]); sc(g,-6.4,-.8,3+A,3+A+.3,2730.4,2736,c[1]); arco(g,Transform3D(Basis(),Vector3(x,3,2730.5)),w,A,w-.02,hs,k,.3,c[2]); arco(g,Transform3D(Basis(Vector3(0,0,-1),Vector3.UP,Vector3(1,0,0)),Vector3(-.9,3,zc)),w,A,w-.02,hs,k,.3,c[2])
	galleria(Vector3(-.8,3,zc),Vector3(4.9,-.4,zc),w,hs,k,c)
	sc(g,10.1,10.5,-1.4,A-.4,2730.4,2735.6,c[0]); sc(g,4.9,10.5,-1.4,A-.4,2730,2730.4,c[0]); sc(g,4.9,10.5,A-.4,A-.1,2730,2736,c[1]); arco(g,Transform3D(Basis(),Vector3(x2,-.4,2735.5)),w,A,w-.02,hs,k,.3,c[2]); arco(g,Transform3D(Basis(Vector3(0,0,-1),Vector3.UP,Vector3(1,0,0)),Vector3(5.0,-.4,zc)),w,A,w-.02,hs,k,.3,c[2])
	galleria(Vector3(x2,-.4,2735.6),Vector3(x2,-3.8,2741.5),w,hs,k,c); galleria(Vector3(x2,-3.8,2741.5),Vector3(x2,-3.8,2744.5),w,hs,k,c); galleria(Vector3(x2,-3.8,2744.5),Vector3(x2,-7.2,2751.2),w,hs,k,c)
	for q in [[Vector3(-5.95,12.4,2714),Vector3(1,0,0)],[Vector3(-.85,9.2,2722.8),Vector3(-1,0,0)],[Vector3(-3.4,5.6,2735.55),Vector3(0,0,-1)],[Vector3(10.05,2.2,2733),Vector3(-1,0,0)],[Vector3(4.95,-1.2,2743),Vector3(1,0,0)],[Vector3(10.05,-3.0,2748.4),Vector3(-1,0,0)]]: fiaccola(q[0],q[1])
	for q in [[-5.7,6.6,2722.8,1],[10.0-.3,-3.8,2743,1]]: sc(g,q[0]-.25,q[0]+.25,q[1]-.1,q[1]+.8,q[2]-1.0,q[2]+1.0,PI_[2]); candele(q[0],q[1]+.8,q[2],7,1.6,1) # altarini
func atrio(): # corte interna a cielo aperto: Porta del Toro a sud, porte di bronzo a nord, ballatoi ai lati
	var g:=P("mondo",6,2760); var c:=PI_[2]; var y:=-7.2; var A:=15.4
	arco(g,Transform3D(Basis(),Vector3(6,y,2752.2)),17.2,A,3.2,2.6,.75,.8,c,1.5); arco(g,Transform3D(Basis(),Vector3(6,y,2768.0)),17.2,A,3.4,3.6,.5,1.6,c)
	sc(g,-2.8,-2.4,y-1,y+A,2752,2768,PI_[0]); sc(g,14.4,14.8,y-1,y+A,2752,2768,PI_[0])
	portale(g,Transform3D(Basis(),Vector3(7.5,y,2752.6)),3.0,2.6,.75,true); portale(g,Transform3D(Basis(Vector3.UP,PI),Vector3(6,y+.6,2767.2)),3.2,3.0,.5,true)
	var br:=Geo.col(0x4a5a3c); var le:=P("legno",6,2767) # le porte di bronzo, aperte contro il muro, 24 formelle
	for s in [-1,1]:
		var T:=Transform3D(Basis(Vector3.UP,PI+s*1.2),Vector3(6+s*1.75,y+.6,2767.1)); le.scatola(T*Transform3D(Basis(),Vector3(-s*.72,1.7,.0)),Vector3(1.4,3.4,.09),br)
		for i in 6: for j in 2: le.scatola(T*Transform3D(Basis(),Vector3(-s*(.4+j*.64),.35+i*.54,.06)),Vector3(.54,.44,.05),Geo.col([0x5f7048,0x6e6a3c][(i+j)%2]))
	for s in [-1,1]: # arcate cieche e ballatoio di ferro sulle mensole
		var x:float=6+s*8.4; var B:=Basis(Vector3(0,0,s),Vector3.UP,Vector3(-s,0,0))
		for i in 3: ghiera(g,Transform3D(B,Vector3(x,y,2755.4+i*4.6)),3.6,3.0,.5,.16,PI_[0])
		var xb:float=x-s*.55; sc(g,xb-.55,xb+.55,y+6.2,y+6.4,2752.6,2767.2,PI_[1])
		for i in 8: g.scatola(Transform3D(Basis(),Vector3(x-s*.35,y+5.9,2753.4+i*1.9)),Vector3(.7,.6,.25),PI_[0])
		for i in 48: le.cono(Transform3D(Basis(),Vector3(x-s*1.05,y+6.4,2752.8+i*.3)),.014,.014,.95,FE,4)
		sc(le,x-s*1.05-.02,x-s*1.05+.02,y+7.33,y+7.38,2752.6,2767.2,FE)
		sc(g,6+s*7.6-.35,6+s*7.6+.35,y,y+.95,2761.4,2764.2,PI_[1]); sc(g,6+s*7.6-.45,6+s*7.6+.45,y+.95,y+1.1,2761.3,2764.3,PI_[2]) # sarcofagi
	ghiera(g,Transform3D(Basis(),Vector3(6,y,2767.15)),9.0,6.0,.7,.3,PI_[0]); ghiera(g,Transform3D(Basis(),Vector3(6,y,2753.0)),9.0,6.0,.7,.3,PI_[0])
	fiaccola(Vector3(3.2,y+3.2,2767.1),Vector3(0,0,-1)); fiaccola(Vector3(8.8,y+3.2,2767.1),Vector3(0,0,-1)); fiaccola(Vector3(-2.35,y+3,2757.7),Vector3(1,0,0)); fiaccola(Vector3(14.35,y+3,2762.3),Vector3(-1,0,0))
func grotta():
	var g:=P("mondo",6,2790); var F:=-6.6; var cx:=6.0; var cz:=2784.0; var na:=72; var nv:=17; var V:=[]
	var vo:=func(x,z,rr)->float: return lerpf(4.9,8.4,smoothstep(-6,15,x))+no.get_noise_2d(x*7,z*7)*2.4*smoothstep(1.0,6.0,rr) # la roccia scende verso est, a ovest c'e' la navata
	for i in na:
		var a:=TAU*i/na; var s:=sin(a); var c:=cos(a); var r0:=14.3+no.get_noise_2d(s*90,c*90)*1.2; var r:=[]
		var nord:=smoothstep(.78,.94,c); r0+=nord*5.2 # a nord il fondo si apre sull'altare
		for v in nv:
			var u:=float(v)/(nv-1); var p:Vector3
			if u<.4: var h:=u/.4*(3.0+2.6*nord); var o:=no.get_noise_3d(s*60,h*22,c*60)*1.5; p=Vector3(cx+s*(r0+.5+o*smoothstep(0,.12,u)+.5*sin(u*8)),F-.8+h*1.27,cz+c*(r0+.5+o+.5*sin(u*8)))
			else: var q:=(u-.4)/.6; var rr:=r0*(1-pow(q,1.15)); var x:=cx+s*rr; var z:=cz+c*rr; p=Vector3(x,F+lerpf(3.0*1.27-.8+3.3*nord,vo.call(x,z,rr),smoothstep(0,.5,q)),z)
			r.append(p)
		V.append(r)
	for i in na:
		var e:=(i+1)%na
		for v in nv-1:
			var P0:Vector3=V[i][v]; var P1:Vector3=V[e][v]; var P2:Vector3=V[e][v+1]; var P3:Vector3=V[i][v+1]; var m:=(P0+P2)/2
			if m.z<2772.5 and absf(m.x-6)<2.4 and m.y<F+4.6: continue # porta
			if m.x<-6 and absf(m.z-2784)<2.1 and m.y<F+3.6: continue # cripte
			var k:=caso(GR); if no.get_noise_3dv(m*7)>.12: k=k.lerp(Geo.col(0xb08a52),.55)
			if m.y>F+4: k=k.lerp(Geo.col(0x6f7f8c),.35)
			if v>nv-7: k=k.lerp(GR[1],smoothstep(nv-7,nv-3,v)) # al centro gli spicchi si perdono
			g.varia=.045*(1-smoothstep(nv-7,nv-3,v))
			if v%2: g.tri(P0,P1,P3,k); g.tri(P1,P2,P3,k)
			else: g.tri(P0,P1,P2,k); g.tri(P0,P2,P3,k)
	arco(g,Transform3D(Basis(),Vector3(6,F-.6,2769.7)),12,9.4,3.8,4.0,.5,1.8,PI_[1])
	# navata angioina a ovest: pilastri e costoloni gotici contro la roccia
	for i in 4:
		var a:=.75+i*.55; var p:=Vector3(cx+sin(a)*14.1,F,cz+cos(a)*14.1); g.cono(Transform3D(Basis(),p),.5,.42,4.2,PI_[2],8); g.cono(Transform3D(Basis(),p+Vector3.UP*4.2),.42,.7,.5,PI_[0],8); var L:=[]; var n:=Vector3(-sin(a),0,-cos(a))
		for j in 9: var u:=j/8.0; var q:=p+n*u*11.5+Vector3.UP*(4.6+4.0*sqrt(1-pow(1-minf(u*1.25,1),2))); L.append([q,Vector3.UP*.2,n.cross(Vector3.UP)*.2,PI_[2]])
		g.tubo(L,6)
	# presbiterio: gradini, balaustra di marmo, altare col panno rosso, l'arcangelo sotto il suo baldacchino
	var ma:=Geo.col(0xe9e4da); sc(g,-5,17,-7.6,-5.72,2796.4,2802,PI_[2]); sc(g,-5,4.1,-7.6,-5.72,2794.7,2796.4,PI_[2]); sc(g,7.9,17,-7.6,-5.72,2794.7,2796.4,PI_[2])
	for s in [-1,1]:
		for i in 9: var x:float=6+s*(2.3+i*.62); g.cono(Transform3D(Basis(),Vector3(x,-5.72,2794.95)),.09,.07,.35,ma,7); g.cono(Transform3D(Basis(),Vector3(x,-5.37,2794.95)),.07,.1,.35,ma,7)
		sc(g,6+s*4.8-2.85,6+s*4.8+2.85,-5.02,-4.86,2794.75,2795.15,ma)
		for z in [2797.0,2798.9]: g.cono(Transform3D(Basis(),Vector3(6+s*1.6,-5.7,z)),.13,.11,3.2,ma,8)
		candele(6+s*4.8,-4.86,2794.95,9,4.6); candele(6+s*1.0,-4.62,2797.2,3,.6)
	sc(g,4.6,7.4,-5.72,-4.7,2797.0,2798.4,ma); sc(g,4.5,7.5,-4.72,-4.62,2796.9,2798.5,Geo.col(0xa3201c)); sc(g,5.2,6.8,-5.5,-4.66,2796.86,2796.92,Geo.col(0xa3201c)); sc(g,4.1,7.9,-2.55,-2.3,2796.7,2799.2,ma); tetto(g,Transform3D(Basis(),Vector3(6,-2.3,2797.95)),3.8,2.5,1.1,ma,ma)
	michele(g,Transform3D(Basis(Vector3.UP,PI).scaled(Vector3.ONE*.95),Vector3(6,-4.62,2797.9)),Geo.col(0xf6f2ea),Geo.col(0xd9b45a))
	for q in [[-2.6,2794.6],[15.2,2793.4]]: sc(g,q[0]-1.0,q[0]+1.0,F,F+1.0,q[1]-.4,q[1]+.6,ma); candele(q[0],F+1.0,q[1],7,1.7)
	for i in 26: # massi lungo la parete
		var a:=rng.randf()*TAU; var p:=Vector3(cx+sin(a)*14.6,F+.1,cz+cos(a)*14.6); var r:=rng.randf_range(.3,.95)
		if p.z<2772.5 and absf(p.x-6)<4 or p.x<-5 and absf(p.z-2784)<3.2 or p.z>2793: continue
		g.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3(r,r*.8,r)),p),caso(GR),1,.25,i)
	# le cripte longobarde: l'uscita verso gli ulivi
	galleria(Vector3(-6.4,F,2784),Vector3(-13.6,F,2784),4.0,2.0,.5,[GR[0],GR[3],PI_[3]]); arco(g,Transform3D(Basis(Vector3(0,0,-1),Vector3.UP,Vector3(1,0,0)),Vector3(-7.4,F,2784)),7,6.5,3.9,2.0,.5,.8,PI_[3]); sc(g,-13.9,-13.5,F-1,F+5,2781,2787,SC)
	lume(Vector3(6,-2.9,2796),9,3.0,Color(1,.72,.4)); lume(Vector3(15.5,-2.5,2786),9,2.2); lume(Vector3(-3.5,-3.5,2789),8,2.0); lume(Vector3(12.5,-2.6,2774.5),9,2.0); lume(Vector3(-1.5,-3.4,2776),8,1.8,Color(.5,.62,1)); lume(Vector3(-9.8,-4.6,2784),6,1.6); g.varia=.045; lume(Vector3(6,-3.4,2784),14,1.5,Color(.75,.72,.95))
func verde():
	var g:=P("sfondo",0,2600); var fo:=[]
	for i in 420:
		var x:=rng.randf_range(-78,108); var z:=rng.randf_range(2592,2840); var f:=fuori(x,z); var y:=quota(x,z)
		if f[0]<2.2 or santuario(x,z) or ingombro(x-1.4,x+1.4,z-1.4,z+1.4,.6): continue
		var r:=rng.randf_range(.9,2.0); var gg:=P("sfondo",x,z)
		if rng.randf()<.3: gg.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3(r,r*.6,r)*.8),Vector3(x,y,z)),caso(PI_),1,.25,i); continue
		gg.cono(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-.12,.12),0,rng.randf_range(-.12,.12))),Vector3(x,y-.3,z)),.2*r,.12*r,1.7*r,Geo.col(0x4a3a2c),6)
		for j in 3: var a:=j*2.1+i; gg.sasso(Transform3D(Basis.from_euler(Vector3(i,j,0)).scaled_local(Vector3(1.1,.8,1.1)*r*.8),Vector3(x+cos(a)*.55*r,y+(1.7+.3*j)*r,z+sin(a)*.55*r)),[Geo.col(0x3f4a2c),Geo.col(0x4c5432),Geo.col(0x35422a)][j],1,.3,i+j)
func focare():
	var Fo:=Node3D.new(); nodo(R,Fo,"Focare"); var g:=Geo.new(false,4); g.varia=.1
	for i in 18: var a:=i*.72; var r:=.52-(i/9)*.17; g.cono(Transform3D(Basis.from_euler(Vector3(-sin(a)*.5,0,cos(a)*.5)),Vector3(cos(a)*r,-.05+(i/9)*.2,sin(a)*r)),.075,.05,1.05,Geo.col([0x4a332a,0x5c4030,0x3a2822][i%3]),6)
	for i in 11: var a:=i*TAU/11; g.sasso(Transform3D(Basis.from_euler(Vector3(i,i,0)).scaled_local(Vector3.ONE*.24),Vector3(cos(a)*.95,.05,sin(a)*.95)),Geo.col(0xb8a98a),1,.2,i)
	var fa=salva(g.mesh(),"fascina")
	for q in [[13,2.0,0.0,2609.0],[14,-5.8,10.0,2697.0],[15,11.2,-7.2,2757.0]]:
		var N:=Node3D.new(); N.position=Vector3(q[1],q[2],q[3]); nodo(Fo,N,"F%d"%q[0]); var fm:=MeshInstance3D.new(); fm.mesh=fa; fm.material_override=LE; nodo(N,fm,"Fascina")
		var qm:=QuadMesh.new(); qm.size=Vector2(1.7,2.3); qm.center_offset=Vector3(0,1.05,0); var fq:=MeshInstance3D.new(); fq.mesh=qm; fq.material_override=load("res://materiali/fuoco.tres"); fq.position=Vector3(0,.12,0); fq.cast_shadow=0; nodo(N,fq,"Fiamma")
		var o:=OmniLight3D.new(); o.position=Vector3(0,1.3,0); o.light_color=Color(1,.48,.17); o.light_energy=5; o.omni_range=11; o.shadow_enabled=true; o.light_volumetric_fog_energy=.7; o.distance_fade_enabled=true; o.distance_fade_begin=60; nodo(N,o,"Luce")
	var Ne:=Node3D.new(); nodo(R,Ne,"Nebbie"); var q:=QuadMesh.new(); q.size=Vector2(4.4,5); var mi:=MeshInstance3D.new(); mi.mesh=q; mi.material_override=load("res://materiali/nebbia.tres").duplicate(); mi.position=Vector3(6,-4.1,2768.1); mi.cast_shadow=0; nodo(Ne,mi,"N5")
func _init():
	var t0:=Time.get_ticks_msec(); rng.seed=29; no.seed=9; no.frequency=.035; no.fractal_octaves=3; forme(); griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	R=Node3D.new(); R.name="Monte"; nodo(R,Node3D.new(),"Mondo"); MO=mat("mondo","mondo_monte",{grana=load("res://risorse/grana.tres"),rilievo=load("res://risorse/rilievo.tres"),muschio=.4,mare=-200.0,umido=.1}); LU=load("res://materiali/luce.tres"); LE=load("res://materiali/legno.tres")
	rotari(); castello(); campanile(); facciata(); rione(); muretti(); involucro(); scale_(); atrio(); grotta(); verde(); terreno(); pavimenti(); focare()
	var tot:=0
	for k in pezzi: tot+=pezzi[k].v.size()/3; posa(pezzi[k],k,LU if k.begins_with("luce") else LE if k.begins_with("legno") else MO,k.begins_with("mondo"))
	var Lu:=Node3D.new(); nodo(R,Lu,"Lumi")
	for l in luci: var o:=OmniLight3D.new(); o.position=l[0]; o.light_color=l[3]; o.omni_range=l[1]; o.light_energy=l[2]; o.omni_attenuation=1.3; o.distance_fade_enabled=true; o.distance_fade_begin=38; o.distance_fade_length=14; o.light_volumetric_fog_energy=.5; o.light_specular=.3; nodo(Lu,o,"Lume%d"%Lu.get_child_count())
	aria()
	var pr:=func(f,x):
		for q in x.get_children(): q.owner=R; f.call(f,q)
	pr.call(pr,R); var ps:=PackedScene.new(); ps.pack(R); ResourceSaver.save(ps,"res://scene/zone/monte.tscn"); print("MONTE tri ",tot," case ",occ.size()," lumi ",luci.size()," ms ",Time.get_ticks_msec()-t0); R.free(); quit()
# luce e cielo come nelle altre zone all'aperto
func aria():
	var v:Node=load("res://scene/zone/vieste.tscn").instantiate()
	for n in ["SoleNero","Riempimento","Aria"]:
		var q:Node=v.get_node(n).duplicate(); if n=="Aria": q.environment=(q.environment as Environment).duplicate(true)
		nodo(R,q,n)
	v.free()
