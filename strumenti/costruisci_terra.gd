extends "costruttore.gd"
# Costruisce la terra di mezzo: campi d'ulivi, masseria col frantoio sotto terra, trulli, cattedrale di Trani senza tetto, scogliera. Scrive scene/zone/terra.tscn, dati/griglia_terra.bin e risorse/zone/terra_*.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_terra.gd [-- griglia]
# Dal vero (Google Maps): ad Alberobello i vicoli del Rione Monti salgono quasi paralleli da Largo Martellotta a Sant'Antonio. Masseria e frantoio sono inventati.
# La cattedrale e' quella di Trani: terrazza con la doppia scala, arcatelle, rosone, campanile a destra su un arco a punta, transetto alto, tre absidi sul mare, chiesa di sotto.
# Inventati: il tetto che manca, le case attorno alla piazza, la scala in mezzo alla navata e la porta sotto l'abside.
# Piazza del Cavaliere, arena della Tarantata e scogliera vengono dal mondo di prima.
var K:=[]; var PI_:=[]; var CO:=[]; var CAL:=[]; var RO:=[]; var pl:=[]; var UL:=[]; const SAL:=.15; const HN:=3.6; var TR:=[]
func forme():
	var t:={suolo=TERRA}; var o:={suolo=TERRA,onda=.9}
	via(0,-80,0,-70,4,0,null,t); di(0,-66,9,0,t); via(0,-60,0,-54,6,0,null,t)
	re(-33,16,-56,-8,0,null,0,o)
	# masseria, frantoio, uscita verso il paese
	via(14,-36,23,-36,4.4,0,null,t); re(22,38,-45,-27,0)
	via(31,-28,31,-16,3.6,0,-5,{passi=26}); re(21,37,-16.5,.5,-5); via(25,0,24,13.5,3.6,-5,0,{passi=28}); re(14,27,13,18.5,0)
	# tratturo e via della specchia
	strada([[-5,-10,0],[-7,2,.5],[-3,14,0]],5,t); strada([[-30,-12,0],[-36,0,1.8],[-31,13,1.0],[-14,20,0]],4.2,t)
	# Largo Martellotta, tre vicoli in salita, traverse, Sant'Antonio
	re(-17,17,12,27,0); buco_t(-12.8,14.6,2.2) # qui sta il trullo di Cataldo (script/segni.gd)
	for v in [[[-14,26],[-22,40],[-18,54],[-13,67]],[[1,26],[-3,40],[3,54],[0,67]],[[13,26],[21,40],[17,54],[12,67]]]: strada(v.map(func(q): return [q[0],q[1],(q[1]-26)*SAL]),4.2)
	via(-21,40,-3,40,3.0,2.1); via(-3,42,20,42,3.0,2.4); via(-18,54,3,54,3.0,4.2); via(3,56,17,56,3.0,4.5)
	re(-17,17,66,80,6)
	for s in [-1,1]: via(s*12,79.6,s*12,87.4,4.2,6,3,{passi=17}); di(s*12,90.4,3.2,3); via(s*11.2,92.9,s*9,100.0,4.2,3,0,{passi=17})
	re(-13,13,100,116.6,0); for q in [[116.4,159.8],[196.0,284.0]]: VE.append(["res://strumenti/origine/griglia_terra.bin",VG,-22.0,22.0,q[0],q[1],0.0])
	# Trani: due cancelli ai lati della terrazza, doppia scala, navata a 3,6 m, scala in mezzo, chiesa di sotto, porta sul mare
	for s in [-1,1]: via(s*12.1,153.6,s*12.1,163.7,4.6,0); via(s*12.1,157.0,s*12.1,158.4,4.6,0,null,{porta=2}); via(s*11.0,162.2,s*4.4,162.2,3.0,0,HN,{passi=20})
	re(-4.5,4.5,160.7,163.7,HN); via(0,163.6,0,167.2,3.0,HN); re(-8.4,8.4,167,184.4,HN); via(0,181,0,186.6,3.4,HN,0,{passi=20})
	for s in [-1,1]: buco(minf(s*1.7,s*2.3),maxf(s*1.7,s*2.3),181.6,184.9); buco_t(s*2.4,189.1,.4)
	re(-8,8,186.4,191.8,0); via(0,191.6,0,197.4,3,0); for s in [-1,1]: buco(minf(s*1.5,s*2.2),maxf(s*1.5,s*2.2),195.5,196.8)
	for q in [[25.5,-12],[32.5,-12],[25.5,-4],[32.5,-4]]: buco_t(q[0],q[1],.7)
	buco_t(29,-8,1.7); buco_t(35,-33,1.1); buco_t(9,19.5,1.1); buco_t(5,-66,.6)
	alberi()
const VG:={x0=-21,z0=-14.0,w=211,h=1441}
const FILE_:=[[-33,-21,-43,-42],[-16,-7,-43,-42],[-1,16,-46,-45],[-7.5,-6.5,-56,-49],[-7.5,-6.5,-43,-31],[-33,-27,-27,-26],[-22,-7,-27,-26],[-2,9,-29,-28],[8.5,9.5,-29,-17],[-17.5,-16.5,-26,-18]] # le strade tra gli ulivi: qui niente alberi
func alberi():
	var r:=RandomNumberGenerator.new(); r.seed=11
	for a in 8:
		for b in 8:
			var x:=-29.5+a*6.1+r.randf_range(-1.3,1.3); var z:=-52.5+b*5.9+r.randf_range(-1.2,1.2); var ok:=x<14.6 and not (absf(x)<4.5 and z<-50) and not (x>9 and absf(z+36)<3.4) and not (absf(x+5)<4 and z>-15) and not (x<-25 and z>-16)
			for m in FILE_: if x>m[0]-2.0 and x<m[1]+2.0 and z>m[2]-2.0 and z<m[3]+2.0: ok=false
			if ok and r.randf()>.1: var s:=r.randf_range(.95,1.5); UL.append([x,z,s]); buco_t(x,z,.72*s)
func colore_gradino()->Color: return caso(CO)
func colore_suolo(p:Vector3,n:Vector3)->Color:
	if n.y<.7: return col(0xa8a08c)
	return col(0x7d6038).lerp(col(0x5e5a30),clampf(no.get_noise_2d(p.x*2,p.z*2)*1.5+.4,0,1)).lerp(col(0x8a4a2c),clampf(no.get_noise_2d(p.x*3+90,p.z*3)*2-.1,0,1))
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var d:float=f[0]; var h:float=f[1]
	if absf(x)>25 and z>150: return lerpf(h-.1,-17.0,smoothstep(25,29,absf(x))*smoothstep(160,167,z)) # accanto alla cattedrale c'e' il mare
	if x>19 and x<39 and z>-31 and z<16: h=0.0
	if z<-44: h=lerpf(h,7.0+no.get_noise_2d(x*2,z*2)*4,smoothstep(3,24,d)*smoothstep(-44,-74,z)) # le falde del Gargano, alle spalle
	else: h=lerpf(h,no.get_noise_2d(x*1.4,z*1.4)*1.8,smoothstep(4,20,d))
	if z>104: h=lerpf(h,-.02,smoothstep(104,114,z)*(1.0 if absf(x)<29 else smoothstep(1.5,6,d)))
	return h-.1
func scoperto(x:float,z:float)->bool: return Vector2(x,z-142).length()<18.5 or x>20.4 and x<37.6 and z>-17 and z<1.0
func sotterra(x:float,z:float)->bool: return x>20 and x<38 and z>-17.2 and z<1.2
func riparo(x:float,z:float,y:float)->Dictionary:
	if z>116 and absf(x)<22.5: return {}
	if sotterra(x,z): return {h=4.75,k=[col(0xc9b387),col(0xbda678),col(0xd3bf95)],s=.9}
	if x>20 and z>-30 and z<16 and y<-.05: return {h=.95-y,k=[col(0xc9b387),col(0xbda678)],s=.7}
	if z<26.5 and not (x>13 and z>11) and not (absf(x)<17.5 and z>11.5) or z>99: return {tipo="secco",h=.85,k=K}
	if z<-26 and x>20: return {tipo="secco",h=1.0,k=K}
	return {h=.8,k=CAL,s=.45}
# ---- luoghi ----
func luminaria(T:Transform3D,w:float,h:float): # arco di legno con le lampadine
	var g:=P("legno",T.origin.x,T.origin.z); var C_:=[Color(1,.75,.35),Color(1,.25,.15),Color(.35,1,.5),Color(.35,.6,1)]
	for s in [-1,1]: trave(g,T*Vector3(s*w/2,0,0),T*Vector3(s*w/2,h,0),.07,CAL[0])
	for k in 3:
		for i in 25: var a:=PI*i/24; var r:=w/2-k*.34; pl.append([T*Vector3(cos(a)*r,h-k*.05+sin(a)*r*.62,0),C_[(i/3+k)%4]])
	for i in 13: var u:=i/12.0; for s in [-1,1]: pl.append([T*Vector3(s*w/2,u*h,0),C_[0]])
	for i in 9: var a:=PI*i/8; trave(g,T*Vector3(cos(a)*w*.5,h+sin(a)*w*.31,0),T*Vector3(cos(a)*(w*.5-.7),h-.1+sin(a)*(w*.5-.7)*.62,0),.03,CAL[0],4)
	lume(T*Vector3(0,h+.6,.8),10,2.2,Color(1,.66,.32))
func trullo(x:float,z:float,y:float,r:float,verso:Vector2,porta:=true):
	var g:=P("mondo",x,z); var R0:=func(yy,rr,k): return [Vector3(x,yy,z),Vector3(0,0,rr),Vector3(rr,0,0),k]
	var hb:=1.9+r*.18; var ca:=caso(CAL); g.tubo([R0.call(y-2.5,r*1.06,ca),R0.call(y+hb,r*.97,ca)],16,true,true,.015)
	var n:=int(r*3.2); var hc:float=r*rng.randf_range(1.25,1.5); for i in n: # il cono, un giro di chiancarelle sopra l'altro
		var u:=float(i)/n; var v:=float(i+1)/n; var a:=(r*1.07)*(1-u)*(1.0+.14*u)+.12; var b:=(r*1.07)*(1-v)*(1.0+.14*v)+.18; g.tubo([R0.call(y+hb+u*hc-.04,a,caso(PI_)),R0.call(y+hb+v*hc,maxf(b,.1),caso(PI_))],14,true,true,.03)
	var vic:=porta or ds(x,z)>-(r+3); var o:=P("fino",x,z)
	if vic: # le lastre che sporgono, la gronda, lo zoccolo a calce
		for i in range(1,n): var u:=float(i)/n; var a:=(r*1.07)*(1-u)*(1.0+.14*u)+.17; var m:=maxi(5,int(a*TAU/.62)); for j in m: if rng.randf()<.55: var an:=(j+.5*(i%2)+rng.randf()*.3)*TAU/m; o.scatola(Transform3D(Basis(Vector3.UP,PI/2-an)*Basis(Vector3.RIGHT,.12),Vector3(x+cos(an)*a,y+hb+u*hc,z+sin(an)*a)),Vector3(.3+.26*rng.randf(),.05+.04*rng.randf(),.2),caso(PI_))
		var m2:=int(r*TAU/.5); for j in m2: var an:=j*TAU/m2; o.scatola(Transform3D(Basis(Vector3.UP,PI/2-an),Vector3(x+cos(an)*r*1.07,y+hb-.02,z+sin(an)*r*1.07)),Vector3(.44,.09,.34),caso(PI_))
		o.tubo([R0.call(y-.3,r*1.075,K[0]),R0.call(y+.38,r*1.055,K[0])],16)
	var ap:float=y+hb+hc; g.tubo([R0.call(ap-.1,.24,CAL[0]),R0.call(ap+.2,.17,CAL[0]),R0.call(ap+.25,.3,CAL[0]),R0.call(ap+.33,.12,CAL[0])],8); g.sasso(Transform3D(Basis().scaled(Vector3.ONE*.19),Vector3(x,ap+.5,z)),CAL[0],1,0)
	occupa(x,z,r*1.02)
	if not porta: return
	var T:=muro(x+verso.x*r*1.0,y,z+verso.y*r*1.0,verso); var pr:=.5; st(g,T,0,1.05,-.4,1.7,2.3,1.0,ca); g.tri(T*Vector3(-.95,2.2,.1),T*Vector3(.95,2.2,.1),T*Vector3(0,3.2,.1),ca); quad(g,T*Vector3(-.95,2.2,.1),T*Vector3(0,3.2,.1),T*Vector3(0,3.2,-1.6),T*Vector3(-.95,2.2,-1.6),PI_[0]); quad(g,T*Vector3(0,3.2,.1),T*Vector3(.95,2.2,.1),T*Vector3(.95,2.2,-1.6),T*Vector3(0,3.2,-1.6),PI_[1])
	var acc:=rng.randf()<.22; st(P("luce",x,z) if acc else g,T,0,.95,.1,.95,1.9,.06,col(0xff9a40) if acc else caso(TINTE)); ghiera(g,T,1.15,1.85,.5,.09,K[0],.12); st(g,T,0,.05,.35,1.4,.2,.5,K[0])
	if not acc: for s in [-1,1]: for q in [[.42,.55],[1.08,.6],[1.6,.28]]: st(o,T,s*.22,q[0],.15,.34,q[1],.04,LEG[0]) # specchi della porta
	st(P("legno",x,z),T,.06,.95,.18,.05,.13,.05,FE); for s in [-1,1]: trave(o,T*Vector3(s*1.02,2.14,.13),T*Vector3(0,3.27,.13),.07,PI_[0],4) # i salienti del frontone
	for s in [-1,1]: # finestrella di fianco
		var vv:=verso.rotated(s*.95); var F:=muro(x+vv.x*r*.99,y+1.15,z+vv.y*r*.99,vv); st(o,F,0,.25,.03,.42,.5,.08,SC); for q in [[0,.54,.62,.1],[0,-.04,.62,.09],[-.26,.25,.1,.5],[.26,.25,.1,.5]]: st(o,F,q[0],q[1],.07,q[2],q[3],.1,K[0])
		st(P("legno",x,z),F,0,.25,.09,.03,.5,.03,FE); st(P("legno",x,z),F,0,.25,.09,.42,.03,.03,FE)
	if rng.randf()<.3: lanterna(T*Vector3(.8,2.0,.1),Vector3(verso.x,0,verso.y))
	if rng.randf()<.6: # il segno a calce sul cono
		var q:=.42; var ya:float=y+hb+hc*q; var ra:float=(r*1.07)*(1-q)*(1+.14*q)+.2; var S_:=Transform3D(T.basis*Basis(Vector3.RIGHT,-atan2(r,hc)*.95),Vector3(x+verso.x*ra,ya,z+verso.y*ra)); var bi:=col(0xf6f2e8); st(g,S_,0,0,.03,.12,1.1,.05,bi)
		if rng.randf()<.5: st(g,S_,0,.18,.03,.7,.12,.05,bi)
		else: for a in 8: st(g,S_*Transform3D(Basis(Vector3.BACK,a*PI/4),Vector3.ZERO),0,.42,.03,.32,.08,.05,bi)
	if rng.randf()<.35: var v:=T*Vector3(-.95,0,.35); if ds(v.x,v.z)<.3: tondo(g,v.x,v.z,y,y+.35,.16,.24,col(0xa8623c),8); g.sasso(Transform3D(Basis().scaled(Vector3(.3,.26,.3)),v+Vector3.UP*.5),col([0xb8342a,0x5a7444][rng.randi()%2]),1,.3)
func trulli():
	for q in bordo(.5,1.1):
		var x:float=q[0]; var z:float=q[1]; var y:=qs(x,z)
		if z<8 or z>99 or z>79 and absf(x)<9.5 or x>20 and z<20 or z<30 and absf(x)<9.5 and z>26 and false: continue
		if z<24 and x<-16: continue
		for r in [3.1,2.6,2.1,1.7]:
			var c:Vector2=Vector2(x,z)-q[2]*(r+.12); if ds(c.x,c.y)>-(r+.3) or not _libero(c.x,c.y,r): continue
			var b:=y; for a in 8: var p:Vector2=c+Vector2.from_angle(a*PI/4)*(r+.6); if ds(p.x,p.y)>-.6: b=minf(b,qs(p.x,p.y))
			trullo(c.x,c.y,b,r,q[2]); break
	for i in 260: # quelli dietro, a perdita d'occhio
		var x:=rng.randf_range(-43,43); var z:=rng.randf_range(16,98); var r:=rng.randf_range(1.6,2.8)
		if ds(x,z)>-(r+.8) or not _libero(x,z,r) or x>19 and z<20 or absf(x)<8.6 and z>79.5: continue
		trullo(x,z,quota(x,z),r,Vector2(0,-1),i%3==0)
func _libero(x:float,z:float,r:float)->bool:
	for a in 12:
		for k in [.5,1.0]: var p:Vector2=Vector2(x,z)+Vector2.from_angle(a*TAU/12)*r*k; if fuori_mappa(p.x,p.y) or occ[_i(p.x,p.y)]: return false
	return occ[_i(x,z)]==0
func sant_antonio(): # chiesa a trullo: facciata col timpano, grande cono, coni ai lati
	var y:=6.0; var g:=P("mondo",0,84); var T:=muro(0,y,80.4,Vector2(0,-1)); var ca:=CAL[0] as Color; st(g,T,0,1.6,-5.5,14.4,11.2,11,CAL[1]); st(g,T,0,2.6,.0,7.0,9.4,.7,ca); st(g,T,0,7.5,0,7.4,.35,.9,K[0]); g.tri(T*Vector3(-3.6,7.6,.36),T*Vector3(3.6,7.6,.36),T*Vector3(0,10.4,.36),ca); g.tri(T*Vector3(3.6,7.6,-.34),T*Vector3(-3.6,7.6,-.34),T*Vector3(0,10.4,-.34),ca)
	quad(g,T*Vector3(-3.7,7.6,.4),T*Vector3(0,10.5,.4),T*Vector3(0,10.5,-.4),T*Vector3(-3.7,7.6,-.4),K[0]); quad(g,T*Vector3(0,10.5,.4),T*Vector3(3.7,7.6,.4),T*Vector3(3.7,7.6,-.4),T*Vector3(0,10.5,-.4),K[0]); st(g,T,0,1.5,.38,1.9,3.0,.1,TINTE[3]); ghiera(g,T,2.3,2.9,.5,.17,K[0],.4); rosone(g,T*Transform3D(Basis(),Vector3(0,0,.34)),6.2,.95,K[0],8); trave(g,T*Vector3(0,10.4,0),T*Vector3(0,12.0,0),.07,FE); trave(g,T*Vector3(-.45,11.5,0),T*Vector3(.45,11.5,0),.07,FE)
	for q in [[0,87.5,3.7,5.0,9.5],[-5,83.6,1.9,4.6,4.4],[5,83.6,1.9,4.6,4.4],[-5,89,1.9,4.6,4.2],[5,89,1.9,4.6,4.2]]:
		var n:=11 if q[2]>3 else 7; tondo(g,q[0],q[1],y,y+q[3]+1.4,q[2],q[2],CAL[2],14)
		for i in n: var u:=float(i)/n; var v:=float(i+1)/n; g.tubo([[Vector3(q[0],y+q[3]+1.35+u*q[4],q[1]),Vector3(0,0,q[2]*1.07*(1-u)+.12),Vector3(q[2]*1.07*(1-u)+.12,0,0),caso(PI_)],[Vector3(q[0],y+q[3]+1.4+v*q[4],q[1]),Vector3(0,0,q[2]*1.07*(1-v)+.16),Vector3(q[2]*1.07*(1-v)+.16,0,0),caso(PI_)]],14,true,true,.02)
		g.sasso(Transform3D(Basis().scaled(Vector3.ONE*.3),Vector3(q[0],y+q[3]+1.7+q[4],q[1])),CAL[0],1,0)
	occupa_r(-7.4,7.4,80,92); for s in [-1,1]: fiaccola(Vector3(s*2.2,y+2.9,80.0),Vector3(0,0,-1))
func masseria():
	var y:=0.0; var g:=P("mondo",30,-36); var mu:=func(x0,x1,z0,z1,h): sc(g,x0,x1,-3,h,z0,z1,caso(K)); sc(g,x0-.1,x1+.1,h,h+.2,z0-.1,z1+.1,CO[0]); occupa_r(x0,x1,z0,z1)
	mu.call(20.6,21.9,-46.4,-39.0,3.4); mu.call(20.6,21.9,-33.0,-26.0,3.4); arco(g,muro(21.25,0,-36,Vector2(-1,0)),6.2,5.2,3.6,2.8,.5,1.4,CAL[1]); ghiera(g,muro(21.25,0,-36,Vector2(-1,0)),3.8,2.8,.5,.16,K[0],.75); mu.call(38.1,39.4,-46.4,-26,3.4); mu.call(20.6,28.6,-26.9,-25.6,3.4); mu.call(33.4,39.4,-26.9,-25.6,3.4)
	# la torre, con la scala, la caditoia e la garitta
	var T:=muro(30,0,-45.4,Vector2(0,1)); st(g,T,0,4,-4.2,17.6,10,8,CAL[1]); st(g,T,0,9.1,-4.2,18,.3,8.4,CO[0]); st(g,T,-3.5,10.5,-4.2,8,7,7,CAL[0]); st(g,T,-3.5,14.1,-4.2,8.4,.3,7.4,CO[0]); for i in 6: st(g,T,-7+i*1.4,14.7,-.8,.8,.9,.6,CAL[0])
	occupa_r(20.6,39.4,-54,-45.2); st(g,T,-3.5,12.0,-.5,1.8,1.6,.9,K[1]); for s in [-.7,0.0,.7]: st(g,T,-3.5+s,11.0,-.45,.25,.5,.7,K[0])
	st(g,T,-3.5,1.6,.02,2.2,3.2,.12,TINTE[1]); ghiera(g,T,2.5,3.1,.5,.16,K[0],.06) if false else ghiera(g,T*Transform3D(Basis(),Vector3(-3.5,0,0)),2.5,3.1,.5,.16,K[0],.06)
	for x in [-7.2,.4,3.2,6.4]: st(g,T,x,5.6,.02,.9,1.4,.12,SC); st(g,T,x,4.8,.08,1.2,.14,.25,K[0]); if x>0: st(g,T,x+.3,1.0,.02,1.1,2.0,.12,TINTE[4])
	# cornici, cantonali, beccatelli, specchi delle porte, grate
	var o:=P("sfondo",30,-46); var L:=P("legno",30,-46); st(o,T,0,.4,.05,17.7,.9,.14,K[1]); st(o,T,0,4.15,.05,17.7,.2,.16,CO[0])
	for x in [-8.75,8.75]: for i in 13: st(o,T,x+(.12 if i%2 else 0.0)*-signf(x),.35+i*.7,-.1,.55 if i%2 else .8,.62,.4,caso([K[0],K[1],CO[0]]))
	for i in 22: st(o,T,-8.7+i*.83,8.75,.12,.28,.5,.34,K[0])
	for i in 10: st(o,T,-7.3+i*.84,13.75,-.55,.26,.5,.4,K[0])
	for x in [-7.2,.4,3.2,6.4]:
		for q in [[0,.8,1.25,.18],[-.55,0,.18,1.5],[.55,0,.18,1.5]]: st(o,T,x+q[0],5.6+q[1],.08,q[2],q[3],.18,K[0])
		for i in 3: st(L,T,x-.25+i*.25,5.6,.12,.035,1.4,.035,FE)
		for i in 3: st(L,T,x,5.15+i*.45,.12,.9,.035,.035,FE)
		if x>0: for q in [[0,1.12,1.45,.2],[-.65,0,.2,2.1],[.65,0,.2,2.1]]: st(o,T,x+.3+q[0],1.0+q[1],.07,q[2],q[3],.18,K[0])
		if x>0: for s in [-1,1]: for q in [[.45,.6],[1.3,.8]]: st(o,T,x+.3+s*.26,q[0],.1,.4,q[1],.04,TINTE[4].lightened(.06))
	for s in [-1,1]: for q in [[.55,.8],[1.6,.9],[2.6,.7]]: st(o,T,-3.5+s*.52,q[0],.1,.8,q[1],.05,TINTE[1].lightened(.06)); st(L,T,-3.5+s*.12,1.5,.14,.05,.3,.06,FE)
	for q in [[-6.3,10.9],[-.7,10.9]]: st(g,T,q[0],q[1],-.68,.7,1.1,.1,SC); st(o,T,q[0],q[1]-.62,-.6,1.0,.12,.25,K[0]); st(o,T,q[0],q[1]+.64,-.62,1.0,.16,.2,K[0])
	lanterna(Vector3(28.2,3.0,-45.3),Vector3(0,0,1)); pozzo(35,0,-33); carretto(25.4,0,-41.6,.7); occupa(25.4,-41.6,1.2)
	for q in [[24.2,-29.0],[25.1,-28.7],[24.5,-30.0],[36.6,-42.6],[36.8,-41.6]]: anfora(q[0],0,q[1],1.0)
	for i in 9: var a:=i*2.4; g.cono(Transform3D(Basis(Vector3.BACK,PI/2)*Basis(Vector3.RIGHT,a),Vector3(33.6+(i%3)*.95,.42+(i/3)*.72,-43.6)),.4,.4,.9,col(0xc9a85a),10) # balle
	occupa(34.6,-43.6,1.4)
func frantoio(): # sala scavata: macina, torchi, pile per l'olio
	var y:=-5.0; var g:=P("mondo",29,-8); sc(g,19.6,38.4,-.75,-.04,-17.8,1.7,col(0x7d6038)); sc(g,20.6,37.4,-1.0,-.7,-16.9,.9,col(0xbda678))
	for q in [[25.5,-12],[32.5,-12],[25.5,-4],[32.5,-4]]: tondo(g,q[0],q[1],y-.3,y+3.2,.62,.56,K[1],10,.03); tondo(g,q[0],q[1],y+3.1,y+4.4,.6,1.5,K[0],10); occupa(q[0],q[1],1.0)
	for x in [25.5,32.5]: # l'arco va da pilastro a pilastro; verso i muri solo una trave, che sotto ci sono le porte
		arco(g,Transform3D(Basis(Vector3.UP,PI/2),Vector3(x,y,-8)),8.6,4.25,6.9,.75,.5,.7,K[2],0,-3.0); for s in [-1,1]: st(g,Transform3D(Basis(Vector3.UP,PI/2),Vector3(x,y,-8)),s*6.3,3.95,0,4.4,.6,.7,K[2])
	tondo(g,29,-8,y-.3,y+.7,1.55,1.5,CO[0],18); tondo(g,29,-8,y+.7,y+.78,1.3,1.3,col(0x3a3a20),18); g.cono(Transform3D(Basis(Vector3.BACK,PI/2),Vector3(29.95,y+1.5,-8)),.85,.85,.5,CO[1],18); trave(P("legno",29,-8),Vector3(29,y+.7,-8),Vector3(29,y+4.2,-8),.13,LEG[0],8); trave(P("legno",29,-8),Vector3(29,y+1.5,-8),Vector3(32.2,y+1.5,-8),.08,LEG[1],6); occupa(29,-8,1.6) # la macina
	var l:=P("legno",36,-10)
	for z in [-13.5,-9.5,-2.6]: # torchi al muro, coi fiscoli
		for s in [-1,1]: trave(l,Vector3(36.7,y,z+s*.75),Vector3(36.7,y+3.0,z+s*.75),.13,LEG[1],6)
		trave(l,Vector3(36.7,y+2.9,z-1),Vector3(36.7,y+2.9,z+1),.2,LEG[0],6); trave(l,Vector3(36.7,y+1.4,z),Vector3(36.7,y+2.8,z),.11,LEG[2],8)
		for i in 6: tondo(g,36.7,z,y+.3+i*.16,y+.44+i*.16,.52,.52,col([0x8a7440,0x7a6638][i%2]),12)
	for q in [[21.6,-14],[21.7,-12.9],[22.7,-15.6],[21.6,-2],[35.2,-15.8],[34.2,-15.7]]: anfora(q[0],y,q[1],1.15)
	for q in [[21.05,-10,1],[21.05,-5,1],[36.95,-6.2,-1],[29,-16.0,0],[33.5,.0,2]]: var n:Vector3=[Vector3(0,0,1),Vector3(1,0,0),Vector3(0,0,-1),Vector3(-1,0,0)][[0,1,2,3][int(q[2])] if q[2]>=0 else 3]; fiaccola(Vector3(q[0],y+2.7,q[1]),n)
func specchia(): # il mucchio di pietre dei Messapi, e la croce
	var g:=P("mondo",-41,2)
	for i in 150: var a:=rng.randf()*TAU; var u:=rng.randf(); var r:=(1-u)*5.4; var s:=rng.randf_range(.5,1.0); g.sasso(Transform3D(Basis.from_euler(Vector3(a,i,0)).scaled_local(Vector3(s,s*.6,s)),Vector3(-42.6+cos(a)*r,1.0+u*4.8,1+sin(a)*r)),caso(K),0,.25,i)
	g.cono(Transform3D(Basis(),Vector3(-42.6,.2,1)),5.0,.6,5.6,K[1],12); trave(P("legno",-42.6,1),Vector3(-42.6,5.5,1),Vector3(-42.6,8.2,1),.1,LEG[1]); trave(P("legno",-42.6,1),Vector3(-42.6,7.4,.3),Vector3(-42.6,7.4,1.7),.09,LEG[1])
func pajara(x:float,z:float,r:float,v:Vector2): # riparo di campagna in pietra a secco, a gradoni
	var g:=P("mondo",x,z); var y:=quota(x,z); for i in 3: tondo(g,x,z,y-1.5 if i==0 else y+i*1.25-.1,y+(i+1)*1.25,r*(1-i*.24),r*(.93-i*.24),K[i%K.size()],14,.03)
	var T:=muro(x+v.x*r*.96,y,z+v.y*r*.96,v); st(g,T,0,.8,.02,.8,1.6,.16,SC); st(g,T,0,1.7,.1,1.3,.22,.4,K[0]); occupa(x,z,r)
# un muro che finisce in alto col profilo dato: punti [x,y], base y0
func sagoma(g:Geo,T:Transform3D,L:Array,y0:float,sp:float,c:Color):
	var h:=sp/2
	for i in L.size()-1:
		var a=L[i]; var b=L[i+1]; var p:=func(q,y,z): return T*Vector3(q[0],y,z)
		if absf(a[0]-b[0])<.01: var lo:=minf(a[1],b[1]); var hi:=maxf(a[1],b[1]); st(g,T,a[0]-signf(a[0])*.06,(lo+hi)/2,0,.12,hi-lo,sp,c); continue
		quad(g,p.call(a,y0,h),p.call(b,y0,h),p.call(b,b[1],h),p.call(a,a[1],h),c); quad(g,p.call(b,y0,-h),p.call(a,y0,-h),p.call(a,a[1],-h),p.call(b,b[1],-h),c); quad(g,p.call(a,a[1],h),p.call(b,b[1],h),p.call(b,b[1],-h),p.call(a,a[1],-h),c)
	for i in L.size()-1: if absf(L[i][0]-L[i+1][0])>.01: trave(g,T*Vector3(L[i][0],L[i][1],h+.05),T*Vector3(L[i+1][0],L[i+1][1],h+.05),.2,TR[1],5)
func finestra(g:Geo,T:Transform3D,x:float,y:float,w:float,h:float,luci_:=1): # tonda in alto, buia dentro; bifora e trifora con le colonnine
	var U:=T*Transform3D(Basis(),Vector3(x,y,0)); var a:=w/luci_
	for i in luci_:
		var V:=U*Transform3D(Basis(),Vector3(-w/2+a*(i+.5),0,0)); var b:=a*.8; st(g,V,0,h/2,.02,b,h,.08,SC); g.sasso(V*Transform3D(Basis().scaled(Vector3(b/2,b/2,.05)),Vector3(0,h,.02)),SC,1,0); ghiera(g,V,b+.08,h,.5,.08,TR[2],.06)
	if luci_>1: ghiera(g,U,w+.25,h+a*.35,.5,.12,TR[1],.08)
func trani():
	var g:=P("mondo",0,162); var y:=HN; var F:=muro(0,y,164.2,Vector2(0,-1)); var Q:=muro(0,0,160.05,Vector2(0,-1))
	# la terrazza: arco grande in mezzo, due piccoli, le scale ai lati
	sc(g,-4.9,4.9,-1,y-.03,160.75,164.4,TR[1]); arco(g,muro(0,0,160.4,Vector2(0,-1)),4.6,y+.9,3.6,1.0,.5,.7,TR[0]); ghiera(g,Q,3.6,1.0,.5,.17,TR[2],.02); sc(g,-1.8,1.8,-1,2.9,160.7,160.78,SC); for i in 11: trave(g,Vector3(-1.65+i*.33,0,160.5),Vector3(-1.65+i*.33,2.75,160.5),.03,FE,4)
	for q in [.4,1.5]: trave(g,Vector3(-1.8,q,160.5),Vector3(1.8,q,160.5),.04,FE,4)
	for s in [-1,1]:
		arco(g,muro(s*3.6,0,160.4,Vector2(0,-1)),2.6,y+.9,1.5,1.2,.5,.7,TR[0]); ghiera(g,muro(s*3.6,0,160.05,Vector2(0,-1)),1.5,1.2,.5,.12,TR[2],.02)
		for i in 10: var a:=4.9+i*.49; var h:=y*(1-(i+.5)/13.2); sc(g,minf(s*a,s*(a+.49)),maxf(s*a,s*(a+.49)),-1,h+.9,160.05,160.7,TR[i%2]); sc(g,minf(s*a,s*(a+.49)),maxf(s*a,s*(a+.49)),-1,h-.75,160.7,164.2,TR[1])
		# dai muretti della scala ai cancelli, e il cortile dietro
		var L:=func(x0,x1,h,z0,z1,c): sc(g,minf(s*x0,s*x1),maxf(s*x0,s*x1),-1,h,z0,z1,c); occupa_r(minf(s*x0,s*x1),maxf(s*x0,s*x1),z0,z1)
		L.call(9.0,9.7,3.0,157.4,160.7,TR[0]); L.call(8.9,9.8,3.7,157.0,158.2,TR[1]); L.call(14.5,15.4,3.7,157.0,158.2,TR[1]); L.call(14.6,15.3,3.0,153.4,164.2,TR[0]); L.call(12.2,15.4,1.2 if s<0 else 3.4,164.0,164.7,TR[1]); L.call(8.8,9.9,3.95,156.9,158.3,TR[2]); L.call(14.4,15.5,3.95,156.9,158.3,TR[2])
	sc(g,-5,5,y+.88,y+1.0,159.98,160.8,TR[2])
	# facciata
	var M:=muro(0,y,164.9,Vector2(0,-1)); sc(g,-12.2,12.2,-1,y-.02,164.2,165.6,TR[0]); arco(g,M,24.4,8.6,3.0,3.2,.5,1.4,TR[0]); sagoma(g,M,[[-12.2,9.4],[-6.7,12.4],[-6.7,14.4],[0,19.6],[6.7,14.4],[6.7,12.4],[12.2,9.4]],8.6,1.4,TR[0])
	for i in 3: ghiera(g,F,3.0+i*.5,3.2,.5,.17,TR[2] if i%2 else TR[1],.06+i*.03)
	for s in [-1,1]:
		for i in 4: # le arcatelle cieche sulle colonnine
			var x:float=s*(3.35+i*2.2); ghiera(g,F*Transform3D(Basis(),Vector3(x,0,0)),1.9,2.7,.5,.13,TR[2],.06); st(g,F,x+s*1.1,1.4,.12,.2,2.8,.2,TR[1]); st(g,F,x+s*1.1,2.8,.12,.4,.25,.36,TR[2])
		finestra(g,F,s*7.2,6.0,1.4,2.2); st(g,F,s*6.7,11.0,.1,.55,7.6,.3,TR[1])
		# gli elefanti che reggono le colonne del finestrone
		var e:=F*Transform3D(Basis(),Vector3(s*1.55,7.1,.35)); g.sasso(e*Transform3D(Basis().scaled(Vector3(.3,.3,.45)),Vector3.ZERO),TR[1],1,.05); g.sasso(e*Transform3D(Basis().scaled(Vector3(.2,.22,.22)),Vector3(0,.08,.45)),TR[1],1,.05); trave(g,e*Vector3(0,.05,.62),e*Vector3(0,-.4,.72),.06,TR[1]); trave(g,e*Vector3(0,.2,.1),e*Vector3(0,2.6,.0),.1,TR[2],7); st(g,F,s*1.55,6.7,.25,.5,.25,.7,TR[1])
	finestra(g,F,0,6.9,2.0,2.4); ghiera(g,F,2.9,9.5,.5,.16,TR[1],.2); st(g,F,0,5.6,.08,24.2,.28,.25,TR[1]); rosone(g,F*Transform3D(Basis(),Vector3(0,0,.04)),12.9,1.75,TR[2],12); finestra(g,F,0,15.9,.8,1.3)
	# il portale di bronzo, aperto: due ante a formelle
	for s in [-1,1]:
		var B:=Color(.13,.23,.19); sc(g,minf(s*1.5,s*1.62),maxf(s*1.5,s*1.62),y,y+4.2,165.5,167.0,B)
		for i in 2: for j in 6: sc(g,minf(s*1.44,s*1.5),maxf(s*1.44,s*1.5),y+.2+j*.66,y+.72+j*.66,165.6+i*.68,166.16+i*.68,Color(.2,.34,.28))
	# navata: muri, arcate cieche fuori, colonne a due a due, matronei
	for s in [-1,1]:
		sc(g,minf(s*9.0,s*10.2),maxf(s*9.0,s*10.2),-1,y+9.2,165.6,185.4,TR[0]); sc(g,minf(s*8.9,s*10.4),maxf(s*8.9,s*10.4),y+9.2,y+9.5,165.6,185.4,TR[1])
		for i in 6: var gz:=P("mondo",s*11,167.5+i*3.2); arco(gz,muro(s*10.9,0,167.3+i*3.2,Vector2(s,0)),3.2,y+7.4,2.3,y+4.2,.5,1.4,TR[i%2]); finestra(gz,muro(s*8.98,y,167.8+i*3.2,Vector2(-s,0)),0,4.6,.8,1.5)
		for z in [170.0,175.5,181.0]:
			var k:=P("mondo",s*4.3,z); sc(k,s*4.3-.62,s*4.3+.62,y-.05,y+.3,z-.36,z+.36,TR[1])
			for d in [-.3,.3]: tondo(k,s*4.3+d,z,y+.3,y+3.2,.2,.175,TR[2],9); tondo(k,s*4.3+d,z,y+3.1,y+3.55,.18,.33,TR[1],8)
			sc(k,s*4.3-.6,s*4.3+.6,y+3.5,y+3.8,z-.45,z+.45,TR[1]); sc(k,s*4.3-.35,s*4.3+.35,y+3.75,y+7.0,z-.45,z+.45,TR[0])
		for q in [[167.65,3.8],[172.75,4.6],[178.25,4.6],[183.35,3.8]]:
			var k:=P("mondo",s*4.3,q[0]); var T:=muro(s*4.3,y+3.75,q[0],Vector2(-s,0)); arco(k,T,q[1],3.25,q[1]-.02,.05,.5,.7,TR[0]); ghiera(k,T,q[1]-.02,.05,.5,.1,TR[1],.36)
			var n:=3 if q[1]>4 else 2; var a:float=(q[1]+.9)/n
			for i in n: arco(k,muro(s*4.3,y+7.9,q[0]-(q[1]+.9)/2+a*(i+.5),Vector2(-s,0)),a,2.6,a-.5,1.3,.5,.6,TR[2] if i%2 else TR[0])
		sc(g,s*4.3-.42,s*4.3+.42,y+6.9,y+7.1,165.6,185.3,TR[1]); sc(g,s*4.3-.36,s*4.3+.36,y+10.4,y+12.2,165.6,185.3,TR[0]); sc(g,s*4.3-.45,s*4.3+.45,y+12.2,y+12.45,165.6,185.3,TR[1])
		# la scala che scende: spallette
		sc(g,minf(s*1.78,s*2.25),maxf(s*1.78,s*2.25),-1,y+.95,181.5,185.4,TR[1]); sc(g,minf(s*1.7,s*2.35),maxf(s*1.7,s*2.35),y+.95,y+1.08,181.4,185.4,TR[2])
		for i in 7: tondo(g,s*(2.8+i*.92),184.95,y,y+.85,.12,.1,TR[2],6)
		sc(g,minf(s*2.3,s*9.0),maxf(s*2.3,s*9.0),y+.85,y+1.02,184.75,185.15,TR[1])
	transetto(); campanile()
func transetto():
	var g:=P("mondo",0,189); var y:=HN; var A:=y+16.4
	# la chiesa di sotto: colonne, volte basse, luce di candele
	for s in [-1,1]:
		sc(g,minf(s*2.2,s*12.4),maxf(s*2.2,s*12.4),-1,3.25,185.2,185.9,TR[1]); sc(g,minf(s*8.5,s*9.2),maxf(s*8.5,s*9.2),-1,3.25,185.8,192.4,TR[1]); sc(g,minf(s*2.2,s*12.4),maxf(s*2.2,s*12.4),3.2,y+.02,184.9,192.6,TR[1])
		for x in [2.4,5.2]:
			var k:=P("mondo",s*x,189); tondo(k,s*x,189.1,-.1,.25,.36,.33,TR[1],8); tondo(k,s*x,189.1,.25,1.75,.19,.17,TR[2],10); tondo(k,s*x,189.1,1.7,2.15,.18,.36,TR[1],8)
			for e in [-1,1]: arco(k,muro(s*x,2.12,189.1+e*1.45,Vector2(1,0)),2.9,1.12,2.88,.02,.34,.34,TR[0])
			arco(k,muro(s*(x+1.4),2.12,189.1,Vector2(0,1)),2.8,1.12,2.78,.02,.36,.34,TR[0])
		for z in [187.6,190.6]: finestra(g,muro(s*8.48,.6,z,Vector2(-s,0)),0,.4,.8,.9)
		lanterna(Vector3(s*8.4,1.9,189.1),Vector3(-s,0,0)); lume(Vector3(s*4.6,1.9,187.6),7,.8,Color(1,.72,.42))
	arco(g,muro(0,2.12,189.1,Vector2(0,1)),4.8,1.12,4.78,.02,.2,.34,TR[0]); sc(g,-2.3,2.3,3.2,y+.02,185.5,192.6,TR[1]); arco(g,muro(0,0,192.9,Vector2(0,1)),24.8,y+.02,3.0,1.7,.5,.9,TR[0]); arco(g,muro(0,0,185.5,Vector2(0,1)),4.5,y+.02,3.3,1.9,.32,.5,TR[0])
	# sopra: arco trionfale, muri alti, le bifore e i rosoni dei fianchi, l'altare
	arco(g,muro(0,y,185.4,Vector2(0,-1)),24.8,16.4,7.4,8.0,.5,.8,TR[0]); ghiera(g,muro(0,y,185.0,Vector2(0,-1)),7.4,8.0,.5,.2,TR[1],.02)
	for s in [-1,1]:
		var T:=muro(s*11.9,0,189,Vector2(s,0)); sagoma(g,T,[[-4.0,A],[0,A+3.4],[4.0,A]],-1,1.0,TR[0]); var F:=muro(s*12.4,0,189,Vector2(s,0))
		finestra(g,F,-1.9,9.0,1.7,2.6,2); finestra(g,F,1.9,9.0,1.7,2.6,2); rosone(g,F*Transform3D(Basis(),Vector3(0,0,.04)),15.4,1.5,TR[2],10); ghiera(g,F,5.0,5.2,.5,.16,TR[1],.05)
		arco(g,muro(s*8.4,y,192.9,Vector2(0,1)),8.0,16.4,3.0,8.0,.5,.9,TR[0])
	arco(g,muro(0,y,192.9,Vector2(0,1)),8.8,16.4,5.4,9.0,.5,.9,TR[0])
	for i in 26: sc(g,-12.1+i*.96,-11.7+i*.96,A-.55,A-.05,193.3,193.75,TR[2]) # le mensole sotto il cornicione
	sc(g,-12.8,12.8,A,A+.35,192.3,193.9,TR[1]); sc(g,-12.6,12.6,A,A+.3,184.8,185.9,TR[1])
	for q in [[0.0,3.5,14.6,13],[-7.9,2.1,13.0,9],[7.9,2.1,13.0,9]]: # le tre absidi, alte e strette
		var n:int=q[3]; var H:float=y+q[2]; var k:=P("mondo",q[0],195)
		for i in n:
			var a:=PI*(i+.5)/n; var v:=Vector2(cos(a),sin(a)); var T:=muro(q[0]+v.x*q[1],0,193.1+v.y*q[1],v); var lar:float=q[1]*PI/n+.32; var ap:bool=q[0]==0.0 and absf(v.x)<.5; var b:=3.0 if ap else -1.0
			st(k,T,0,(b+H)/2,-.3,lar,H-b,.7,TR[i%2]); st(k,T,0,H+.12,-.2,lar+.06,.3,1.0,TR[1]); st(k,T,0,H-.35,.1,.3,.4,.3,TR[2])
		if q[0]!=0.0: finestra(k,muro(q[0],y,193.1+q[1]+.03,Vector2(0,1)),0,5.6,.6,2.0)
	var U:=muro(0,y,196.68,Vector2(0,1)); finestra(g,U,0,5.4,1.5,2.8); sc(g,-3.0,3.0,3.0,3.3,193.2,196.2,TR[1]); ghiera(g,muro(0,0,196.62,Vector2(0,1)),3.2,1.7,.5,.2,TR[2],.0)
	for s in [-1,1]: trave(g,U*Vector3(s*1.15,5.2,.2),U*Vector3(s*1.15,8.4,.2),.1,TR[2],7); st(g,U,s*1.15,5.0,.2,.4,.4,.6,TR[1]); sc(g,minf(s*1.6,s*2.1),maxf(s*1.6,s*2.1),-1,3.1,195.6,196.7,TR[1])
	sc(g,-1.5,1.5,y,y+1.05,189.4,190.5,TR[2]); sc(g,-1.7,1.7,y+1.05,y+1.2,189.3,190.6,TR[1]); for x in [-1.3,-.9,1.0]: tondo(g,x,189.9,y+1.2,y+1.45,.045,.04,col(0xf0e6cc),6); P("luce",x,190).cono(Transform3D(Basis(),Vector3(x,y+1.45,189.9)),.03,.0,.12,col(0xffb050),5)
	lume(Vector3(0,y+2.4,189.0),9,2.0)
func campanile(): # a destra della facciata, sull'arco a punta da cui si vede il mare
	var X:=-16.3; var Zc:=168.4; var g:=P("mondo",X,Zc); var w:=3.4
	for z in [Zc-w+.6,Zc+w-.6]: arco(g,muro(X,0,z,Vector2(0,-1)),w*2,13.0,4.2,6.4,.85,1.2,TR[0])
	for s in [-1,1]: sc(g,X+s*(w-.55)-.55,X+s*(w-.55)+.55,-3,13.0,Zc-w+1,Zc+w-1,TR[1])
	ghiera(g,muro(X,0,Zc-w,Vector2(0,-1)),4.2,6.4,.85,.2,TR[2],.02); sc(g,X-w,X+w,12.6,13.0,Zc-w,Zc+w,TR[0]); sc(g,X-w-.25,X+w+.25,13.0,13.4,Zc-w-.25,Zc+w+.25,TR[1]); var y:=13.4
	for i in 5: # i piani si aprono salendo: monofora, bifora, trifora
		var h:=5.2-i*.15; var b:=w-.1-i*.06; sc(g,X-b,X+b,y,y+h,Zc-b,Zc+b,TR[i%2]); sc(g,X-b-.22,X+b+.22,y+h,y+h+.3,Zc-b-.22,Zc+b+.22,TR[2])
		for n in [Vector2(0,-1),Vector2(0,1),Vector2(1,0),Vector2(-1,0)]: finestra(g,muro(X+n.x*b,y,Zc+n.y*b,n),0,1.1,[1.0,1.9,2.4,3.4,3.9][i],h-3.1,[1,2,2,3,3][i])
		y+=h+.3
	tondo(g,X,Zc,y,y+2.6,2.7,2.6,TR[0],8); tondo(g,X,Zc,y+2.6,y+2.9,2.9,2.9,TR[1],8); g.cono(Transform3D(Basis(),Vector3(X,y+2.9,Zc)),2.7,.12,6.6,TR[1],8); trave(g,Vector3(X,y+9.3,Zc),Vector3(X,y+10.6,Zc),.05,FE); trave(g,Vector3(X-.35,y+10.1,Zc),Vector3(X+.35,y+10.1,Zc),.05,FE)
	occupa_r(X-w,X+w,Zc-w,Zc+w)
# cosa resta del mondo di prima: la piazza con le case, tranne quelle davanti alla terrazza, e tutto dagli scogli in la'
func resta(p:Vector3)->bool:
	if p.z>197.0 or p.x>9.0 and p.z>186.0: return true
	if p.z<116.3 or absf(p.x)>30.5 or p.z<120.2 and absf(p.x)<14.5 and p.y>-.02: return false
	if p.y<-.02: return true
	var q:=Vector2(absf(p.x),p.z-142.0); return p.z<158.6 and q.length()<25.5 and atan2(q.x,q.y)>.86
func piega(p:Vector3)->Vector3: # il ripiano di prima scende sotto il terreno nuovo e risale verso il mare: niente punte
	if absf(p.x)>9.7 and p.z>160 and p.z<204 and p.y>-.5 and p.y<.06: p.y=lerpf(-.4,p.y,smoothstep(199,204,p.z))
	return p
func ingresso(): # i due muri a secco che chiudono il sagrato, con i pilastri del varco
	for s in [-1,1]:
		var g:=P("mondo",s*8,117.7)
		for i in 9: var x:float=s*(4.7+i*1.05); var h:=2.2*rng.randf_range(.95,1.05); g.scatola(Transform3D(Basis(Vector3.UP,rng.randf_range(-.03,.03)),Vector3(x,h/2-.3,117.75)),Vector3(1.12,h+.6,.8),caso(K),{},.9); for k in 3: g.sasso(Transform3D(Basis.from_euler(Vector3(0,k+i,rng.randf_range(-.3,.3))).scaled_local(Vector3(.24,.16,.42)),Vector3(x-.35+k*.35,h+.03,117.75)),caso(K),0,.2,i*3+k)
		sc(g,s*4.0-.45,s*4.0+.45,-.4,2.8,117.3,118.2,TR[1]); sc(g,s*4.0-.58,s*4.0+.58,2.8,3.0,117.17,118.33,TR[2])
func cattedrale():
	vecchio("terra",resta,0.0,piega); ingresso(); corde(func(p): return (p.z>116 and p.z<159 or p.z>197) and p.z<400,0.0); trani()
	for i in MD.piani.size():
		var q=MD.piani[i]; var B=q.b
		if B[5]<150 or B[2]>400 or B[2]<100 or B[2]>157 and B[5]<199: continue
		var pm:=PlaneMesh.new(); pm.size=Vector2(B[3]-B[0],B[5]-B[2]); var mi:=MeshInstance3D.new(); mi.mesh=pm; mi.position=Vector3((B[0]+B[3])/2,B[1],(B[2]+B[5])/2); mi.material_override=load("res://materiali/suolo_%s%s.tres"%["terra" if q.tex in ["t7","t8","t9"] else "chianche","_tondo" if q.tondo else ""]); nodo(R,mi,"Piano%d"%i)
	var so:=PlaneMesh.new(); so.size=Vector2(8,6); var sm:=MeshInstance3D.new(); sm.mesh=so; sm.position=Vector3(0,.015,119); sm.material_override=load("res://materiali/suolo_chianche.tres"); nodo(R,sm,"Soglia")
	for l in MD.luci: if (l[2]>118 and l[2]<159 or l[2]>197) and l[2]<400: lume(Vector3(l[0],l[1],l[2]),6.5 if l[3]<2.5 else 9.0,2.4)
	for r in MD.raggi: # il raggio nella navata
		var m=r.m; if m[14]<100 or m[14]>400 or r.t=="ConeGeometry": continue
		var cy:=CylinderMesh.new(); cy.cap_top=false; cy.cap_bottom=false; cy.radial_segments=20; cy.rings=0; cy.top_radius=r.p.radiusTop; cy.bottom_radius=r.p.radiusBottom; cy.height=r.p.height; var mi:=MeshInstance3D.new(); mi.mesh=cy; mi.material_override=load("res://materiali/raggio_%s.tres"%(r.t as String).to_lower()); mi.transform=Transform3D(Basis(Vector3(m[0],m[1],m[2]),Vector3(m[4],m[5],m[6]),Vector3(m[8],m[9],m[10])),Vector3(m[12],m[13]+(HN if m[14]>160 and m[14]<197 else 0.0),m[14])); mi.cast_shadow=0; nodo(R,mi,"Raggio%d"%R.get_child_count())
func luminarie():
	for s in 2:
		var P_=MD.lum[s].p; var C_=MD.lum[s].c; var L:=[]
		for i in P_.size()/3: if P_[i*3+2]>112: L.append([Vector3(P_[i*3],P_[i*3+1],P_[i*3+2]),Color(C_[i*3],C_[i*3+1],C_[i*3+2])])
		if s==0: L.append_array(pl)
		var mm:=MultiMesh.new(); mm.transform_format=1; mm.use_colors=true; var sm:=SphereMesh.new(); sm.radius=.075; sm.height=.15; sm.radial_segments=6; sm.rings=3; mm.mesh=sm; mm.instance_count=L.size()
		for i in L.size(): mm.set_instance_transform(i,Transform3D(Basis(),L[i][0])); mm.set_instance_color(i,(L[i][1] as Color).srgb_to_linear())
		var mi:=MultiMeshInstance3D.new(); mi.multimesh=salva(mm,"luminarie%d"%s); mi.material_override=load("res://materiali/luminarie%d.tres"%s); mi.cast_shadow=0; nodo(R,mi,"Luminarie%d"%s)
		var Lm:=Node3D.new(); nodo(R,Lm,"LumiFesta%d"%s); Lm.visible=true
		for c in ([[0,124.6],[-14.5,142],[14.5,142]] if s==0 else [[1.05,0],[-1.05,0],[2.2,0],[-2.2,0],[0.0,0]]): var o:=OmniLight3D.new(); o.position=Vector3(c[0],5.4,c[1]) if s==0 else Vector3(sin(c[0])*17.6,5.2,250+cos(c[0])*17.6); o.light_color=Color(1,.62,.3); o.omni_range=13; o.light_energy=3.2; o.light_volumetric_fog_energy=1.2; nodo(Lm,o,"Festa%d"%Lm.get_child_count())
		if s==1: Lm.visible=false
func _init():
	var t0:=Time.get_ticks_msec(); comincia("terra",-46.0,-90.0,460,1860); no.seed=11; forme(); griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	K=[col(0xb0a894),col(0xa39b87),col(0xbcb4a0),col(0x958d7a)]; PI_=[col(0x8d8678),col(0x7f786b),col(0x9a9384),col(0x736c60)]; CO=[col(0xcfc6b0),col(0xc4bba4)]; CAL=[col(0xf2ede2),col(0xebe5d8),col(0xf6f2ea)]; origine(); TR=[col(0xdccdb9),col(0xcdbda8),col(0xe6d9c7)]
	mat_di.roccia=mat("terra","roccia_terra",{grana=load("res://risorse/grana.tres"),rilievo=load("res://risorse/rilievo.tres"),mare=-14.0,scala=.3,forza=.9})
	occupa_r(-22,22,117,186); occupa_r(-22,8.8,186,197); occupa_r(-29,29,122,176); cattedrale(); masseria(); frantoio(); specchia(); sant_antonio(); pozzo(9,0,19.5)
	for q in UL: ulivo(q[0],qs(q[0],q[1]),q[1],q[2],.16)
	var g:=P("mondo",0,-80); arco(g,muro(0,0,-80.4,Vector2(0,1)),9,6.5,3.4,2.4,.5,1.6,K[1]); st(g,muro(0,0,-81.8,Vector2(0,1)),0,2.4,0,3.6,5,.4,SC); occupa_r(-5,5,-84,-79.6); g.sasso(Transform3D(Basis().scaled(Vector3(.55,.4,.55)),Vector3(5,.75,-66)),CO[0],1,.08); tondo(g,5,-66,-.3,.6,.3,.24,CO[1],8)
	pajara(-37.5,-34,3.2,Vector2(1,0)); pajara(-24,1.5,2.5,Vector2(-1,.1).normalized()); specchia_basta()
	luminaria(muro(0,0,13.2,Vector2(0,-1)),6.5,4.2); luminaria(muro(0,6,66.6,Vector2(0,-1)),6,4.0); luminaria(muro(-14.2,.0,27.4,Vector2(0,-1)),5,3.8); luminaria(muro(13.2,.0,27.4,Vector2(0,-1)),5,3.8)
	trulli(); ripari(); pavimenti(); terreno(-88,88,-130,199,1.55,mat_di.roccia,colore_suolo)
	for i in 230: # la piana intorno
		var x:=rng.randf_range(-86,86); var z:=rng.randf_range(-125,194); var d:float=fuori(x,z)[0]
		if d<3.2 or not fuori_mappa(x,z) and (ds(x,z)>-2.2 or occ[_i(x,z)]) or absf(x)<31 and z>112: continue
		var y:=_qt(x,z,1.6); if i%5==0: fico_d_india(x,y,z,rng.randf_range(.9,1.4))
		elif absf(x)<44 and z>8 and z<100: continue
		else: ulivo(x,y,z,rng.randf_range(1.0,1.6),.14,i)
	prato(-80,80,-120,194,30000,func(x,z): var d:=ds(x,z); return [] if not fuori_mappa(x,z) and (occ[_i(x,z)] or d>-.5 and TI[_i(x,z)]!=TERRA) or absf(x)<22 and z>116 or d>.0 and rng.randf()<.55 or z>98 and absf(x)<14 or sotterra(x,z) or x>20 and x<39 and z>-30 and z<16 else [.8,qs(x,z)+.02 if d>-.3 else _qt(x,z,1.6)],.12)
	var g2:=Geo.new(false,3); g2.varia=.08; var s:=30.0 # la terra fino all'orizzonte
	var h:=func(a,b): return -.6+7*smoothstep(-40,-400,b)*4.0+no.get_noise_2d(a*.3,b*.3)*8*smoothstep(90,260,maxf(absf(a),-b))
	for j in 22:
		for i in 40:
			var x:=-600.0+i*s; var z:=-460.0+j*s
			if x>=-90 and x<90 and z>=-130 and z<199 or z>170: continue
			quad(g2,Vector3(x,h.call(x,z),z),Vector3(x+s,h.call(x+s,z),z),Vector3(x+s,h.call(x+s,z+s),z+s),Vector3(x,h.call(x,z+s),z+s),colore_suolo(Vector3(x,0,z),Vector3.UP))
	posa(g2,"lontano",mat_di.roccia,false); luminarie(); fronde(4.0)
	focare([[0,2.8,0.0,-66.5],[1,-6.5,0.0,17.5],[7,4.8,0.0,108.6],[2,0,HN,177.0],[3,6,0.0,220.0]],[["N0",0,2.5,122.5,6.6],["N1",0,2.5,230.5,7.0]]); mare(30,262,170,-14.0); finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
func specchia_basta(): fico_d_india(-20,.2,8,1.2); fico_d_india(-38,.6,14,1.4)
