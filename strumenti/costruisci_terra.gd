extends "costruttore.gd"
# Costruisce la terra di mezzo: campi d'ulivi, masseria col frantoio sotto terra, trulli, cattedrale senza tetto, scogliera. Scrive scene/zone/terra.tscn, dati/griglia_terra.bin e risorse/zone/terra_*.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_terra.gd [-- griglia]
# Dal vero (Google Maps): ad Alberobello i vicoli del Rione Monti salgono quasi paralleli da Largo Martellotta a Sant'Antonio. Masseria, frantoio e sentiero dietro la cattedrale sono inventati.
# Cattedrale, arena della Tarantata e scogliera (z oltre 112) vengono dal mondo di prima.
var K:=[]; var PI_:=[]; var CO:=[]; var CAL:=[]; var RO:=[]; var pl:=[]; var UL:=[]; const SAL:=.15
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
	re(-17,17,12,27,0)
	for v in [[[-14,26],[-22,40],[-18,54],[-13,67]],[[1,26],[-3,40],[3,54],[0,67]],[[13,26],[21,40],[17,54],[12,67]]]: strada(v.map(func(q): return [q[0],q[1],(q[1]-26)*SAL]),4.2)
	via(-21,40,-3,40,3.0,2.1); via(-3,42,20,42,3.0,2.4); via(-18,54,3,54,3.0,4.2); via(3,56,17,56,3.0,4.5)
	re(-17,17,66,80,6)
	for s in [-1,1]: via(s*12,79.6,s*12,87.4,4.2,6,3,{passi=17}); di(s*12,90.4,3.2,3); via(s*11.2,92.9,s*9,100.0,4.2,3,0,{passi=17})
	re(-13,13,100,116.6,0); VE.append(["res://strumenti/origine/griglia_terra.bin",VG,-22.0,22.0,116.4,284.0,0.0])
	# il sentiero dietro la cattedrale: dalla scogliera si torna al sagrato
	strada([[11,106,0],[24,107,0],[32,118,0],[33,150,.8],[31,180,0],[18,190.6,0],[8,200.6,0]],3.6,t); via(20.5,188.6,16.5,191.8,4.2,0,null,{suolo=TERRA,porta=9})
	# muretti a secco nei campi, coi varchi
	for m in [[-33,-21,-43,-42],[-16,-7,-43,-42],[-1,16,-46,-45],[-7.5,-6.5,-56,-49],[-7.5,-6.5,-43,-31],[-33,-27,-27,-26],[-22,-7,-27,-26],[-2,9,-29,-28],[8.5,9.5,-29,-17],[-17.5,-16.5,-26,-18]]: buco(m[0],m[1],m[2],m[3])
	for q in [[25.5,-12],[32.5,-12],[25.5,-4],[32.5,-4]]: buco_t(q[0],q[1],.7)
	buco_t(29,-8,1.7); buco_t(35,-33,1.1); buco_t(9,19.5,1.1); buco_t(5,-66,.6)
	alberi()
const VG:={x0=-21,z0=-14.0,w=211,h=1441}
func alberi():
	var r:=RandomNumberGenerator.new(); r.seed=11
	for a in 8:
		for b in 8:
			var x:=-29.5+a*6.1+r.randf_range(-1.3,1.3); var z:=-52.5+b*5.9+r.randf_range(-1.2,1.2); var ok:=x<14.6 and not (absf(x)<4.5 and z<-50) and not (x>9 and absf(z+36)<3.4) and not (absf(x+5)<4 and z>-15) and not (x<-25 and z>-16)
			for m in BU: if m[4]==0 and x>m[0]-2.0 and x<m[1]+2.0 and z>m[2]-2.0 and z<m[3]+2.0: ok=false
			if ok and r.randf()>.1: var s:=r.randf_range(.95,1.5); UL.append([x,z,s]); buco_t(x,z,.72*s)
func colore_gradino()->Color: return caso(CO)
func colore_suolo(p:Vector3,n:Vector3)->Color:
	if n.y<.7: return col(0xa8a08c)
	return col(0x7d6038).lerp(col(0x5e5a30),clampf(no.get_noise_2d(p.x*2,p.z*2)*1.5+.4,0,1)).lerp(col(0x8a4a2c),clampf(no.get_noise_2d(p.x*3+90,p.z*3)*2-.1,0,1))
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var d:float=f[0]; var h:float=f[1]
	if x>19 and x<39 and z>-31 and z<16: h=0.0
	if z<-44: h=lerpf(h,7.0+no.get_noise_2d(x*2,z*2)*4,smoothstep(3,24,d)*smoothstep(-44,-74,z)) # le falde del Gargano, alle spalle
	else: h=lerpf(h,no.get_noise_2d(x*1.4,z*1.4)*1.8,smoothstep(4,20,d))
	if z>104: h=lerpf(h,-.02,smoothstep(104,114,z)*(1.0 if absf(x)<29 else smoothstep(1.5,6,d)))
	return h-.1
func scoperto(x:float,z:float)->bool: return absf(x)<20.6 and z>118 or z>196.8 or x>20.4 and x<37.6 and z>-17 and z<1.0
func sotterra(x:float,z:float)->bool: return x>20 and x<38 and z>-17.2 and z<1.2
func riparo(x:float,z:float,y:float)->Dictionary:
	if z>116 and absf(x)<22.5 and not (z>186 and x>9): return {}
	if sotterra(x,z): return {h=4.75,k=[col(0xc9b387),col(0xbda678),col(0xd3bf95)],s=.9}
	if x>20 and z>-30 and z<16 and y<-.05: return {h=.95-y,k=[col(0xc9b387),col(0xbda678)],s=.7}
	if z<26.5 and not (x>13 and z>11) and not (absf(x)<17.5 and z>11.5) or z>112 or x>24 and z>104: return {tipo="secco",h=.85,k=K}
	if z<-26 and x>20: return {tipo="secco",h=1.0,k=K}
	return {h=.8,k=[CAL[0],CAL[1],K[0]],s=.45}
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
	var ap:float=y+hb+hc; g.tubo([R0.call(ap-.1,.24,CAL[0]),R0.call(ap+.2,.17,CAL[0]),R0.call(ap+.25,.3,CAL[0]),R0.call(ap+.33,.12,CAL[0])],8); g.sasso(Transform3D(Basis().scaled(Vector3.ONE*.19),Vector3(x,ap+.5,z)),CAL[0],1,0)
	occupa(x,z,r*1.02)
	if not porta: return
	var T:=muro(x+verso.x*r*1.0,y,z+verso.y*r*1.0,verso); var pr:=.5; st(g,T,0,1.05,-.4,1.7,2.3,1.0,ca); g.tri(T*Vector3(-.95,2.2,.1),T*Vector3(.95,2.2,.1),T*Vector3(0,3.2,.1),ca); quad(g,T*Vector3(-.95,2.2,.1),T*Vector3(0,3.2,.1),T*Vector3(0,3.2,-1.6),T*Vector3(-.95,2.2,-1.6),PI_[0]); quad(g,T*Vector3(0,3.2,.1),T*Vector3(.95,2.2,.1),T*Vector3(.95,2.2,-1.6),T*Vector3(0,3.2,-1.6),PI_[1])
	var acc:=rng.randf()<.22; st(P("luce",x,z) if acc else g,T,0,.95,.1,.95,1.9,.06,col(0xff9a40) if acc else caso(TINTE)); ghiera(g,T,1.15,1.85,.5,.09,K[0],.12); st(g,T,0,.05,.35,1.4,.2,.5,K[0])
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
	lanterna(Vector3(28.2,3.0,-45.3),Vector3(0,0,1)); pozzo(35,0,-33); carretto(25.4,0,-41.6,.7); occupa(25.4,-41.6,1.2)
	for q in [[24.2,-29.0],[25.1,-28.7],[24.5,-30.0],[36.6,-42.6],[36.8,-41.6]]: anfora(q[0],0,q[1],1.0)
	for i in 9: var a:=i*2.4; g.cono(Transform3D(Basis(Vector3.BACK,PI/2)*Basis(Vector3.RIGHT,a),Vector3(33.6+(i%3)*.95,.42+(i/3)*.72,-43.6)),.4,.4,.9,col(0xc9a85a),10) # balle
	occupa(34.6,-43.6,1.4)
func frantoio(): # sala scavata: macina, torchi, pile per l'olio
	var y:=-5.0; var g:=P("mondo",29,-8); sc(g,19.6,38.4,-.75,-.04,-17.8,1.7,col(0x7d6038)); sc(g,20.6,37.4,-1.0,-.7,-16.9,.9,col(0xbda678))
	for q in [[25.5,-12],[32.5,-12],[25.5,-4],[32.5,-4]]: tondo(g,q[0],q[1],y-.3,y+3.2,.62,.56,K[1],10,.03); tondo(g,q[0],q[1],y+3.1,y+4.4,.6,1.5,K[0],10); occupa(q[0],q[1],1.0)
	for x in [25.5,32.5]: arco(g,Transform3D(Basis(Vector3.UP,PI/2),Vector3(x,y,-8)),16.8,4.25,6.6,1.9,.5,.7,K[2])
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
func dietro(): # il sentiero dietro la cattedrale
	var g:=P("roccia",12,197); for q in [[11.5,197.6,4.0],[14.5,196.8,3.2],[9.5,200.4,2.6]]: g.cono(Transform3D(Basis(),Vector3(q[0],-9,q[1])),q[2]*1.1,q[2],8.95,col(0xa8a08c),9)
	for s in [-1,1]: var d:=Vector2(.78,-.62); var p:Vector2=Vector2(18.5,190.2)+d.orthogonal()*s*2.7; var m:=P("mondo",p.x,p.y); st(m,muro(p.x,0,p.y,d),0,1.3,0,.9,4.2,.9,K[0]); st(m,muro(p.x,0,p.y,d),0,3.5,0,1.1,.25,1.1,CO[0]); occupa(p.x,p.y,.7)
	pajara(39,140,3.0,Vector2(-1,0)); pajara(37.5,172,2.6,Vector2(-1,0))
func cattedrale():
	vecchio("terra",func(p): return p.z>116.3 and absf(p.x)<30.5 or p.z>197.0,0.0); corde(func(p): return p.z>116 and p.z<400,0.0)
	for i in MD.piani.size():
		var q=MD.piani[i]; var B=q.b
		if B[5]<150 or B[2]>400 or B[2]<100: continue
		var pm:=PlaneMesh.new(); pm.size=Vector2(B[3]-B[0],B[5]-B[2]); var mi:=MeshInstance3D.new(); mi.mesh=pm; mi.position=Vector3((B[0]+B[3])/2,B[1],(B[2]+B[5])/2); mi.material_override=load("res://materiali/suolo_%s%s.tres"%["terra" if q.tex in ["t7","t8","t9"] else "chianche","_tondo" if q.tondo else ""]); nodo(R,mi,"Piano%d"%i)
	var so:=PlaneMesh.new(); so.size=Vector2(8,6); var sm:=MeshInstance3D.new(); sm.mesh=so; sm.position=Vector3(0,.015,119); sm.material_override=load("res://materiali/suolo_chianche.tres"); nodo(R,sm,"Soglia")
	for l in MD.luci: if l[2]>118 and l[2]<400: lume(Vector3(l[0],l[1],l[2]),6.5 if l[3]<2.5 else 9.0,2.4)
	for r in MD.raggi: # il raggio nella navata
		var m=r.m; if m[14]<100 or m[14]>400 or r.t=="ConeGeometry": continue
		var cy:=CylinderMesh.new(); cy.cap_top=false; cy.cap_bottom=false; cy.radial_segments=20; cy.rings=0; cy.top_radius=r.p.radiusTop; cy.bottom_radius=r.p.radiusBottom; cy.height=r.p.height; var mi:=MeshInstance3D.new(); mi.mesh=cy; mi.material_override=load("res://materiali/raggio_%s.tres"%(r.t as String).to_lower()); mi.transform=Transform3D(Basis(Vector3(m[0],m[1],m[2]),Vector3(m[4],m[5],m[6]),Vector3(m[8],m[9],m[10])),Vector3(m[12],m[13],m[14])); mi.cast_shadow=0; nodo(R,mi,"Raggio%d"%R.get_child_count())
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
	K=[col(0xb0a894),col(0xa39b87),col(0xbcb4a0),col(0x958d7a)]; PI_=[col(0x8d8678),col(0x7f786b),col(0x9a9384),col(0x736c60)]; CO=[col(0xcfc6b0),col(0xc4bba4)]; CAL=[col(0xf2ede2),col(0xebe5d8),col(0xf6f2ea)]; origine()
	mat_di.roccia=mat("terra","roccia_terra",{grana=load("res://risorse/grana.tres"),rilievo=load("res://risorse/rilievo.tres"),mare=-14.0,scala=.3,forza=.9})
	occupa_r(-22,22,117,197); occupa_r(-29,29,122,176); cattedrale(); masseria(); frantoio(); specchia(); dietro(); sant_antonio(); pozzo(9,0,19.5)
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
	focare([[0,2.8,0.0,-66.5],[1,-6.5,0.0,17.5],[7,4.8,0.0,108.6],[2,0,0.0,177.0],[3,6,0.0,220.0]],[["N0",0,2.5,122.5,6.6],["N1",0,2.5,230.5,7.0]]); mare(30,262,170,-14.0); finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
func specchia_basta(): fico_d_india(-20,.2,8,1.2); fico_d_india(-38,.6,14,1.4)
