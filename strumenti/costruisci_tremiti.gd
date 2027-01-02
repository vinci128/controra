extends "costruttore.gd"
# Costruisce San Nicola, alle Tremiti. Scrive scene/zone/tremiti.tscn, dati/griglia_tremiti.bin e risorse/zone/tremiti_*.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_tremiti.gd [-- griglia]
# Pianta da Google Maps, accorciata: marina, Salizada, Torre dei Cavalieri del Crocifisso, Torre del Pennello, borgo coi dormitori dei coatti, castello col torrione angioino,
# cisterna della Meridiana, scalinata, Santa Maria a Mare, chiostro nuovo, torrione del Cavaliere, Tagliata, pianoro con le tombe. Il nord-est e' +z, il nord-ovest e' +x.
# Inventati: il sentiero sotto la falesia, dalla Tagliata alla marina, e la grotta crollata dove si apre.
var K:=[]; var C:=[]; const CX:=1.5; const TE:=[0xa8553a,0x9a4a34,0xb5644a]
func forme():
	var r:={suolo=ROCCIA}; var on:={suolo=ROCCIA,onda=.5}
	# marina e Salizada
	re(-11,11,3000,3013,.8); strada([[8,3011,.8],[8.5,3019,1.8],[13,3032,4.6],[11.5,3049,8.4],[4,3062,11.2],[-4,3070,12]],4.6); di(-4,3070,4,12); re(-11,-6,3066.5,3072.5,12)
	via(-3,3071,1,3081,4.4,12,13); di(2,3088,9,13)
	# borgo: due strade, una traversa, il giro di ronda
	strada([[6,3094,13],[10,3110,13.6],[8,3127,14.2]],4.4); strada([[-3,3094,13],[-5.5,3110,13.6],[-3,3127,14.2]],4.2); via(-5.5,3110.5,10,3110.5,3.0,13.6); strada([[-5,3088,13],[-15,3094,13.3],[-18,3112,13.9],[-13,3130,14.2],[-4,3134,14.4]],3.6)
	di(2,3134,9,14.4); via(9,3137,12.4,3138.6,2.4,14.4); di(16,3140.5,4.1,14.4)
	# cortile della cisterna, scalinata, chiesa
	via(1.5,3141.5,1.5,3148,5,14.4,16.4,{passi=11}); re(-9,10,3148,3163,16.4); buco_t(-4,3155.5,2.1); re(-3,6,3163,3174,16.4,20,2,{passi=20}); re(-7.5,10,3174,3179,20)
	re(CX-1.6,CX+1.6,3178,3183,20,null,0,{suolo=NIENTE}); re(CX-6.6,CX+6.6,3182,3208,20,null,0,{suolo=NIENTE})
	for s in [-1,1]: for i in 5: buco(CX+s*3.1-.45,CX+s*3.1+.45,3185.2+i*4.2-.45,3185.2+i*4.2+.45)
	buco(CX-1.6,CX+1.6,3204.4,3206.4)
	# chiostro medievale col pozzo, chiostro nuovo
	re(CX+6,13,3197,3199.6,20); re(12,26,3190,3206,20); buco(16.2,21.8,3195.2,3200.8); re(15,19,3205,3245,20); via(17,3244,8,3253,4,20,20.4)
	# gli orti dietro la chiesa, lungo le mura
	strada([[-6,3177,20],[-11,3183,20],[-12,3205,20],[-9,3230,20.2],[1,3250,20.4]],4.2,r)
	# torrione del Cavaliere e Tagliata
	di(4,3254,7,20.4); via(4,3259,4,3272,4.2,20.4,19.6)
	via(1.8,3265.5,-13,3265.5,3.0,20.0,10.4,{passi=48}); di(-14.6,3265.2,2.6,10.4,r); via(-15,3263,-21,3247,3.0,10.4,1.4,{passi=45})
	strada([[-21,3247,1.4],[-27,3230,1.2],[-31,3205,.9],[-29,3180,1.0],[-32,3151,.9],[-30,3120,1.1],[-30,3090,.9],[-25,3060,1.0],[-18,3036,1.1],[-13.5,3022,.9]],4.8,r); di(-31,3205,5,.9,r); di(-31,3118,4.6,1.1,r)
	via(-31,3151,-21,3151,4.4,.9,.7,r); di(-17.4,3151,6.2,.6,r); via(-14,3023,-10.6,3012,4.4,.9,.8,{suolo=ROCCIA,porta=10})
	# pianoro
	via(4,3270,1,3280,5.4,19.6,19.8,r); di(0,3289,13,19.8,on); di(-11,3304,11,20.0,on); di(12,3306,11,20.2,on); di(0,3318,12,20.4,on)
	via(0,3327,0,3337,5.4,20.5,20.6,r); re(-2.7,2.7,3331,3333,20.55,null,0,{porta=11,suolo=ROCCIA}); di(0,3349,14.4,20.6,r); di(0,3364.4,2.6,20.6,r)
	for q in [[-6,3289],[7,3292],[-13,3301],[-9,3311],[13,3300],[9,3313],[17,3308]]: buco(q[0]-.55,q[0]+.55,q[1]-1.05,q[1]+1.05) # le tombe a fossa
	buco_t(-1,3304,3.0)
	# accanto al cancello della tomba: la focara, e la scesa che riporta alle barche
	via(1.5,3329.6,7,3329.8,3.0,20.5,20.6,r); di(8.4,3329.8,3.3,20.6,r); via(10.6,3329.8,13.6,3329.8,2.6,20.6,null,r)
	for q in [[-9.6,3009.8,1.0],[5.4,3084.6,.9],[-2.6,3092.4,.9]]: buco_t(q[0],q[1],q[2])
func colore_gradino()->Color: return caso(C)
func colore_roccia(p:Vector3,n:Vector3)->Color:
	var k:=col(0xd8d2c0).lerp(col(0xb4ae9e),clampf(no.get_noise_2d(p.x*5,p.z*5+p.y*4)+.5,0,1)); if fposmod(p.y+no.get_noise_2d(p.x,p.z)*2,2.6)<.5: k=k.darkened(.16)
	if p.y<1.2: k=k.lerp(col(0x6e6a5c),smoothstep(1.2,-1.4,p.y)*.7)
	if n.y>.8 and (p.y>9 or p.y==0 and (p.z>3262 and p.x>-12 or p.z>3176 and p.x>-15 or p.z>3280)): k=col(0xa89a5a).lerp(col(0x7f7f48),clampf(no.get_noise_2d(p.x*2,p.z*2)*1.5+.5,0,1))
	return k
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var d:float=f[0]; var alto:=smoothstep(5.0,13.0,f[1]); var o:=lerpf(3.0,6.5,alto)+no.get_noise_2d(x*2.2,z*2.2)*4.0*alto
	var h:float=f[1]-.12+no.get_noise_2d(x*1.6,z*1.6)*.9*smoothstep(1,7,d)*alto
	return lerpf(h,-12.0+no.get_noise_2d(x*3,z*3)*2.5,smoothstep(o,o+3.2,d))
func scoperto(x:float,z:float)->bool: return absf(x-CX)<7.4 and z>3180 and z<3208.5
func riparo(x:float,z:float,y:float)->Dictionary:
	if absf(x-CX)<8.2 and z>3177.5 and z<3210: return {}
	if x>12 and z>3188 and z<3247 or Vector2(x-16,z-3140.5).length()<5.6: return {}
	if absf(x+1)<3.4 and absf(z-3304)<3.4 or z>3282 and z<3326 and ds(x,z)>-.8 and absf(x)<18 and fuori(x,z)[0]<.05: return {}
	if z>3336: return {tipo="sassi",h=.9,k=[col(0xd8d2c0),col(0xc6c0ae)],dove="roccia"}
	if y<11.4 and x<-12: return {tipo="sassi",h=.75,k=[col(0xcfc8b6),col(0xaaa494),col(0xbdb7a6)],dove="roccia"}
	if z>3262: return {tipo="secco",h=.6,k=[col(0xcfc8b6),col(0xb9b3a2)]}
	if z<3013.5: return {h=.5,k=K,s=.7}
	if z<3066 or x<-12 or z>3176 or z>3246: return {tipo="merli",h=1.3,k=K}
	return {h=.95,k=K}
# ---- pezzi ----
func tetto(g:Geo,T:Transform3D,w:float,d:float,y:float,h:float): # due spioventi di coppi, il colmo lungo x
	var p:=func(x,yy,z): return T*Vector3(x,yy,z)
	var a:=w/2+.25
	for s in [0,1]:
		for i in int(w/.9)+1: # file di coppi, ognuna di un rosso suo
			var x0:=-a+i*(2*a)/(int(w/.9)+1); var x1:=x0+(2*a)/(int(w/.9)+1); var k:=col(TE[rng.randi()%3])
			if s==0: quad(g,p.call(x0,y+h,-d/2),p.call(x1,y+h,-d/2),p.call(x1,y-.1,.3),p.call(x0,y-.1,.3),k)
			else: quad(g,p.call(x1,y+h,-d/2),p.call(x0,y+h,-d/2),p.call(x0,y-.1,-d-.3),p.call(x1,y-.1,-d-.3),k)
	var o:=P("fino",T.origin.x,T.origin.z); var nn:=int(2*a/.42) # i coppi, canale per canale, e il colmo
	for i in nn+1: for s in [0,1]: var x:=-a+i*2*a/nn; trave(o,p.call(x,y+h+.05,-d/2),p.call(x,y-.04,.32 if s==0 else -d-.32),.075,col(TE[i%3]).lightened(.05),5)
	trave(o,p.call(-a,y+h+.07,-d/2),p.call(a,y+h+.07,-d/2),.11,col(TE[1]),6)
	for x in [-w/2,w/2]: g.tri(p.call(x,y-.05,0),p.call(x,y+h-.1,-d/2),p.call(x,y-.05,-d),K[1]); g.tri(p.call(x,y-.05,0),p.call(x,y-.05,-d),p.call(x,y+h-.1,-d/2),K[1])
func casa(T:Transform3D,w:float,h:float,d:float): # bassa, intonaco scrostato, tetto di coppi
	var g:=P("mondo",T.origin.x,T.origin.z); g.scatola(T*Transform3D(Basis(),Vector3(0,h/2-2,-d/2)),Vector3(w-.02,h+4,d),caso(K)); tetto(g,T,w,d,h,1.25); var pt:=w*rng.randf_range(-.24,.24); var le:=caso([col(0x4a6a7c),col(0x5d6f52),col(0x7a5238),col(0x3f5868)])
	st(g,T,pt,1.05,.02,1.0,2.1,.12,le); st(g,T,pt,2.25,.05,1.35,.2,.22,C[0]); for s in [-1,1]: st(g,T,pt+s*.6,1.1,.04,.18,2.2,.18,C[0])
	var x:=pt+(1.7 if pt<0 else -1.7); if absf(x)<w/2-.5: var acc:=rng.randf()<.2; infisso(T*Transform3D(Basis(),Vector3(x,1.2,0)),.7,.85,C); for i in 3: st(P("legno",T.origin.x,T.origin.z),T,x-.2+i*.2,1.6,.09,.03,.8,.03,FE) # le grate dei coatti
	var o:=P("sfondo",T.origin.x,T.origin.z); for s in [-1,1]: for q in [[.45,.6],[1.2,.7],[1.8,.3]]: st(o,T,pt+s*.25,q[0],.09,.38,q[1],.04,le.lightened(.07))
	st(o,T,0,.3,.03,w,.65,.1,C[1]); st(o,T,0,h-.12,.04,w+.04,.14,.14,C[0]); st(P("legno",T.origin.x,T.origin.z),T,pt+.07,1.05,.12,.05,.13,.05,FE); st(o,T,pt,.04,.3,1.4,.12,.6,C[0])
	for s in [-1,1]: infisso(T*Transform3D(Basis(Vector3.UP,s*PI/2),Vector3(s*(w/2-.01),1.3,-d/2)),.65,.85,C,false)
	infisso(T*Transform3D(Basis(Vector3.UP,PI),Vector3(-w*.2,1.3,-d)),.65,.85,C,false); if h>4.2: for q in [-.26,.26]: infisso(T*Transform3D(Basis(),Vector3(q*w,3.0,0)),.7,1.0,C)
	if rng.randf()<.4: st(g,T,w*.3,h+1.3,-d*.4,.5,1.3,.5,K[0]); st(o,T,w*.3,h+1.98,-d*.4,.68,.1,.68,C[0]); st(o,T,w*.3,h+2.15,-d*.4,.34,.22,.34,K[0])
	if rng.randf()<.3: lanterna(T*Vector3(pt+(.95 if pt<0 else -.95),2.4,.02),T.basis.z)
func torre_q(x:float,z:float,y:float,l:float,h:float,giu:=4.0): # quadrata, coi merli
	var g:=P("mondo",x,z); g.scatola(Transform3D(Basis(),Vector3(x,y+(h-giu)/2,z)),Vector3(l,h+giu,l),caso(K),{},.97); sc(g,x-l/2-.2,x+l/2+.2,y+h-.5,y+h,z-l/2-.2,z+l/2+.2,C[0]); var n:=int(l/1.3)
	for i in n+1: for s in [-1,1]: var u:=-l/2+i*l/n; g.scatola(Transform3D(Basis(),Vector3(x+u,y+h+.45,z+s*l/2)),Vector3(.7,.9,.5),K[0]); g.scatola(Transform3D(Basis(),Vector3(x+s*l/2,y+h+.45,z+u)),Vector3(.5,.9,.7),K[1])
	occupa_r(x-l/2,x+l/2,z-l/2,z+l/2)
func passo_torre(x:float,y:float,z:float,n:Vector2,L:float,h:float,w:=3.6,sp:=5.0,hs:=2.6): # torre a cavallo della strada
	var g:=P("mondo",x,z); var T:=muro(x,y,z,n); arco(g,T,L,h,w,hs,.55,sp,K[0]); st(g,T,0,h+.2,0,L+.4,.4,sp+.4,C[0]); for s in [-1,1]: ghiera(g,T,w+.2,hs,.55,.18,C[0],s*(sp/2+.04))
	var m:=int(L/1.4); for i in m+1: for s in [-1,1]: st(g,T,-L/2+.3+i*(L-.6)/m,h+.9,s*(sp/2-.2),.75,1.0,.5,caso(K))
	for s in [-1,1]: var q:=T*Vector3(s*(w/2+(L-w)/4),0,0); occupa(q.x,q.z,(L-w)/4+.6)
func marina():
	var g:=P("mondo",0,3000); sc(g,-11.5,11.5,-6,.75,2998.4,3000.2,C[1]); for i in 6: tondo(g,-9+i*3.6,2999.3,.7,1.3,.2,.16,K[1],8)
	barca(-6.4,-1.0,2996.4,1.3,TINTE[0],1.15,.0); barca(.2,-1.0,2996.2,1.75,TINTE[2],1.15,.0); barca(-9.6,.85,3009.8,.5,TINTE[3],1.0,.2); trave(P("legno",-6,2997),Vector3(-5.4,1.2,2999.3),Vector3(-6.0,-.1,2997.2),.02,col(0xc9b48a),3)
	for q in [[-6.4,2996.4,0x24506e],[.2,2996.2,0x7a2a20]]: # l'albero con la vela raccolta: le due barche si vedono dal molo
		var L:=P("legno",q[0],q[1]); trave(L,Vector3(q[0],-.8,q[1]),Vector3(q[0]+.1,4.6,q[1]),.07,LEG[0]); trave(L,Vector3(q[0]-1.7,3.3,q[1]),Vector3(q[0]+1.9,4.3,q[1]),.05,LEG[2]); trave(P("mondo",q[0],q[1]),Vector3(q[0]-1.5,3.2,q[1]),Vector3(q[0]+1.7,4.1,q[1]),.16,col(0xe4d8bc)); trave(L,Vector3(q[0]+.1,4.5,q[1]),Vector3(q[0]+.75,4.4,q[1]),.09,col(q[2]))
	for q in [[9.6,3002],[9.0,3002.9],[-3.8,3012.2],[-4.6,3012.0]]: anfora(q[0],.8,q[1],1.0)
	for i in 7: var x:=-9.0+i*2.1; g.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3(1.5,1.1,1.4)),Vector3(x*1.6+(3 if i%2 else 0),-1.2,2993.4+(i%3)*.9)),col(0xb4ae9e),1,.25,i)
	for x in [-1.5,-6.8]: var T:=muro(x,.8,3014.0,Vector2(0,-1)); if libera(T,4.6,4): segna(T,4.6,4); casa(T,4.6,3.2,4)
	# primo portale, tra due speroni
	passo_torre(8.4,1.6,3018.0,Vector2(0,-1),8.4,5.4,3.4,2.2,2.3); fiaccola(Vector3(6.4,3.6,3016.8),Vector3(0,0,-1)); fiaccola(Vector3(10.4,3.6,3016.8),Vector3(0,0,-1))
	# il cancello del sentiero
	var Q:=P("mondo",-12,3017); var T2:=muro(-12.2,.85,3017.3,Vector2(.3,-.95).normalized()); for s in [-1,1]: st(Q,T2,s*2.8,1.4,0,1.0,5.0,1.0,K[0]); st(Q,T2,s*2.8,4.0,0,1.25,.25,1.25,C[0]); var p:=T2*Vector3(s*2.8,0,0); occupa(p.x,p.z,.8)
func salizada():
	passo_torre(12.3,6.9,3041.0,Vector2(-.1,-1).normalized(),9.0,9.5,3.7,6.5,2.8); var T:=muro(12.6,6.2,3037.7,Vector2(-.05,-1).normalized()); var g:=P("mondo",12,3040); st(g,T,0,5.4,.06,3.0,.95,.12,C[0]); for i in 11: st(g,T,-1.3+i*.26,5.4+.12*(i%2),.14,.05,.34,.02,SC)
	var cr:=T*Transform3D(Basis(),Vector3(0,7.4,.1)); st(g,cr,0,0,0,.18,1.5,.14,col(0x7a2018)); st(g,cr,0,.25,0,1.0,.18,.14,col(0x7a2018))
	fiaccola(T*Vector3(-2.4,2.6,0),T.basis.z); fiaccola(T*Vector3(2.4,2.6,0),T.basis.z); lume(Vector3(12,9.6,3041),7,1.6)
	# portico buio e cappella della Madonna delle Grazie
	for i in 4: var u:=i/3.0; passo_torre(lerpf(6.4,-.4,u),lerpf(10.6,11.8,u),lerpf(3057.8,3066.4,u),Vector2(.62,-.78).normalized(),6.4,4.4,3.9,1.0,2.3)
	var cp:=P("mondo",-9,3069); sc(cp,-11.8,-11.2,11,17,3065.5,3073.5,K[2]); sc(cp,-11.8,-6,11,17,3072.7,3073.4,K[2]); sc(cp,-11.8,-6,11,17,3065.6,3066.3,K[2]); sc(cp,-12,-6,16.2,16.6,3065.4,3073.6,C[0]); occupa_r(-12,-6,3072.6,3074); occupa_r(-12,-6,3065,3066.4); occupa_r(-12.4,-11.1,3065,3074)
	var A:=muro(-11.1,12,3069.5,Vector2(1,0)); st(cp,A,0,.55,.5,1.8,1.1,.7,C[0]); st(cp,A,0,2.1,.06,1.1,1.5,.1,col(0xb8902e)); st(cp,A,0,2.05,.12,.8,1.2,.05,col(0x2a4a7a)); cp.sasso(A*Transform3D(Basis().scaled(Vector3(.17,.22,.05)),Vector3(0,2.4,.16)),col(0x4a3022),1,0); lume(Vector3(-9,13.8,3069.5),7,2.4); for s in [-.6,.6]: P("luce",-11,3069).cono(A*Transform3D(Basis(),Vector3(s,1.12,.55)),.04,.03,.3,col(0xffd080),5)
	# Torre del Pennello: qui si lasciavano le armi
	passo_torre(-.9,12.5,3076.4,Vector2(-.37,-.93).normalized(),9.2,8.6,3.5,3.6,2.7); lanterna(Vector3(-3.4,15.6,3074.6),Vector3(-.2,0,-1)); torre_q(-7.6,3080.0,12.6,5.2,10.5)
	for i in 6: var gg:=P("legno",-4,3074); trave(gg,Vector3(1.5+i*.14,12.1,3071.6+i*.3),Vector3(1.9+i*.12,13.6,3071.9+i*.3),.02,FE if i%2 else LEG[0])
func borgo():
	var g:=P("mondo",2,3088); tondo(g,5.4,3084.6,12.6,13.3,1.0,.95,C[0],8); cannone(5.4,13.25,3084.6,2.6); cannone(-2.6,13.0,3092.4,-2.2)
	for q in [[-19.6,3104,PI*.5],[-19.4,3118,PI*.5]]: cannone(q[0]+.4,qs(q[0]+1.6,q[1]),q[1],-q[2])
	var vu:=func(x,z,y): return [] if z<3079 or z>3143 or x<-19.6 or y<12.4 or Vector2(x-16,z-3140.5).length()<8 or z>3138 and x<12 else [2.9,3.5] if z<3130 else [4.4,6.0]
	schiera(vu,func(T,w,h,d): casa(T,w,h,d))
	for z in [3099.0,3119.0]: panni(Vector3(4.6,17.2,z),Vector3(11.6,17.6,z+.6))
	fico_d_india(-15.5,qs(-15,3100),3101,1.1)
func cannone(x:float,y:float,z:float,giro:float):
	var g:=P("mondo",x,z); var T:=Transform3D(Basis(Vector3.UP,giro),Vector3(x,y,z)); var B:=T*Transform3D(Basis(Vector3.RIGHT,PI/2-.08),Vector3(0,.75,-.7)); g.cono(B,.24,.15,2.0,FE,10); g.cono(B*Transform3D(Basis(),Vector3(0,1.9,0)),.2,.2,.14,FE,10); st(g,T,0,.45,-.1,.5,.4,1.5,LEG[0])
	for s in [-1,1]: g.cono(T*Transform3D(Basis(Vector3.BACK,PI/2),Vector3(s*.38+.06,.32,.3)),.32,.32,.12,LEG[1],10)
func castello():
	var g:=P("mondo",16,3140); var y:=14.4; var n:=22 # torrione angioino: tondo, aperto verso il ponte levatoio
	for i in n:
		var a:=TAU*(i+.5)/n; var d:=Vector2(sin(a),cos(a)); if d.dot(Vector2(-.88,-.47))>.93: continue
		var T:=muro(16+d.x*5.3,y,3140.5+d.y*5.3,d); st(g,T,0,3.0,0,1.66,14.0,1.5,caso(K)); st(g,T,0,10.2,.2,1.72,.4,1.9,C[0]); if i%2: st(g,T,0,10.9,.4,1.0,1.1,.6,K[0])
		if i%5==0: st(g,T,0,6.5,.72,.3,1.2,.2,SC)
	var T0:=muro(16-.88*5.3,y,3140.5-.47*5.3,Vector2(-.88,-.47)); arco(g,T0,3.6,10.0,2.2,2.3,.5,1.5,K[0]); ghiera(g,T0,2.4,2.3,.5,.14,C[0],.8); st(P("legno",11,3138),T0,0,-.12,1.9,2.5,.16,3.2,LEG[1]); for s in [-1,1]: trave(P("legno",11,3138),T0*Vector3(s*1.05,3.6,.8),T0*Vector3(s*1.05,0,3.3),.03,FE,4)
	lume(Vector3(16,17.2,3141),8,2.0); fiaccola(T0*Vector3(1.6,2.4,.8),T0.basis.z); occupa(16,3140.5,6.4)
	torre_q(-12.4,3141.0,14.2,6.4,13.0); torre_q(-6.6,3144.6,14.2,4.6,9.5); sc(g,6.6,10.0,10,23.5,3143.4,3147.6,K[2]); sc(g,6.3,10.3,23.5,23.9,3143.1,3147.9,C[0]); occupa_r(6,10.4,3143,3147.8) # castello dei Badiali, con la Madonna nella nicchia
	var N:=muro(5.2,14.4,3143.3,Vector2(0,-1)); st(g,N,-3,5.6,.05,1.3,2.2,.1,SC); g.sasso(N*Transform3D(Basis().scaled(Vector3(.3,.75,.18)),Vector3(-3,5.5,.12)),col(0x8fb0d0),1,.05); g.sasso(N*Transform3D(Basis().scaled(Vector3(.17,.2,.16)),Vector3(-3,6.35,.14)),col(0x5a3a28),1,.02); P("luce",8,3143).cono(N*Transform3D(Basis(),Vector3(-3,4.5,.3)),.07,.03,.2,col(0xffc060),5)
func cortile():
	var y:=16.4; var x:=-4.0; var z:=3155.5; var g:=P("mondo",x,z); tondo(g,x,z,y-.5,y+1.0,1.75,1.65,C[0],8); tondo(g,x,z,y+1.0,y+1.2,1.85,1.85,K[2],8); tondo(g,x,z,y+1.14,y+1.22,1.35,1.35,SC,8) # vera ottagonale
	for i in 8: var a:=TAU*(i+.5)/8; st(g,muro(x+sin(a)*1.62,y,z+cos(a)*1.62,Vector2(sin(a),cos(a))),0,.5,0,.8,.6,.1,K[1])
	trave(P("legno",x,z),Vector3(x-1.6,y+1.1,z),Vector3(x-1.6,y+3.0,z),.05,FE); trave(P("legno",x,z),Vector3(x+1.6,y+1.1,z),Vector3(x+1.6,y+3.0,z),.05,FE); trave(P("legno",x,z),Vector3(x-1.6,y+3,z),Vector3(x+1.6,y+3,z),.05,FE); trave(P("legno",x,z),Vector3(x,y+3,z),Vector3(x,y+1.8,z),.015,FE,3)
	for i in 4: var T:=muro(-9.6,y,3149.8+i*3.8,Vector2(1,0)); arco(g,T,3.8,5.4,2.9,2.4,.5,.8,K[i%2]); st(g,T,0,2.4,-3.4,3.9,7,.4,K[2]); st(g,T,0,5.6,-1.6,3.9,.3,4.4,C[0]) # loggia
	occupa_r(-13.4,-9.1,3147,3165); var M:=muro(10.4,y,3155.5,Vector2(-1,0)); st(g,M,0,3.6,-1.5,15.4,8.4,3,K[2]); st(g,M,0,7.9,-1.5,15.8,.3,3.4,C[0]); occupa_r(10.1,14,3147.6,3163.4)
	for i in 4: st(g,M,-5.4+i*3.6,4.8,.02,.8,1.3,.1,SC)
	tondo(g,10.35,3155.5,y+5.8,y+5.8,0,0,C[0],3); var me:=M*Transform3D(Basis(),Vector3(0,3.2,.06)); st(g,me,0,0,0,1.9,1.5,.08,C[0]); for i in 7: var a:=PI*(i+.5)/7; st(g,me*Transform3D(Basis(Vector3.BACK,a-PI/2),Vector3.ZERO),0,-.35,.05,.03,.6,.02,SC)
	trave(P("legno",10,3155),me*Vector3(0,.35,.05),me*Vector3(0,.1,.5),.02,FE,4) # la meridiana, che segna sempre l'una
	for s in [-1,1]: # le case ai lati della scalinata
		var H:=muro(CX+s*5.2,16.4,3163.6,Vector2(0,-1)); st(g,H,-s*.9,5.2,-5.2,2.6,13.0,10.4,K[0 if s<0 else 2]); st(g,H,-s*.9,11.8,-5.2,2.9,.3,10.7,C[0]); occupa_r(CX+s*6.1-1.4,CX+s*6.1+1.4,3163.4,3174)
		for i in 3: var W:=muro(CX+s*4.8,17.6+i*1.1,3166+i*3.0,Vector2(-s,0)); st(g,W,0,1.4,.02,.9,1.5,.1,SC); st(g,W,0,.6,.06,1.1,.12,.2,C[0])
func chiesa(): # Santa Maria a Mare
	var y:=20.0; var g:=P("mondo",CX,3190); var F:=muro(CX,y,3180.6,Vector2(0,-1)); var B:=col(0xeee8da); arco(g,F,16.4,11.0,2.5,3.2,.5,1.6,B); st(g,F,0,11.2,0,16.9,.4,2.0,C[0])
	for s in [-1,1]: # il frontone spezzato: due ali basse, il mezzo piu' alto
		st(g,F,s*7.9,5.6,.1,.7,11.2,1.9,C[0]); st(g,F,s*4.3,5.6,.12,.55,11.2,1.9,C[1]); quad(g,F*Vector3(s*8.2,11.3,.8),F*Vector3(s*4.3,11.3,.8),F*Vector3(s*4.3,13.0,.8),F*Vector3(s*8.2,11.4,.8),B); quad(g,F*Vector3(s*4.3,11.3,.8),F*Vector3(s*8.2,11.3,.8),F*Vector3(s*8.2,11.4,.8),F*Vector3(s*4.3,13.0,.8),B)
	st(g,F,0,12.4,0,8.6,2.4,1.5,B); g.tri(F*Vector3(-4.7,13.6,.8),F*Vector3(0,15.6,.8),F*Vector3(4.7,13.6,.8),B); g.tri(F*Vector3(-4.7,13.6,.8),F*Vector3(4.7,13.6,.8),F*Vector3(0,15.6,.8),B); for s in [-1,1]: trave(g,F*Vector3(s*4.9,13.6,.8),F*Vector3(0,15.7,.8),.16,C[0])
	trave(g,F*Vector3(0,15.6,.8),F*Vector3(0,17.4,.8),.07,FE); trave(g,F*Vector3(-.5,16.8,.8),F*Vector3(.5,16.8,.8),.06,FE)
	rosone(g,F*Transform3D(Basis(),Vector3(0,0,.82)),9.4,1.35,C[0],8) # l'occhio tondo
	# il portale del 1473: due coppie di colonne, nicchie, timpano
	for s in [-1,1]:
		for u in [1.75,2.75]: var p:=F*Vector3(s*u,0,1.15); tondo(g,p.x,p.z,y,y+.6,.28,.26,C[0],8); tondo(g,p.x,p.z,y+.6,y+3.9,.19,.16,C[1],10); tondo(g,p.x,p.z,y+3.9,y+4.3,.18,.3,C[0],8); occupa(p.x,p.z,.4)
		st(g,F,s*2.25,2.2,.84,.6,1.4,.1,SC); g.sasso(F*Transform3D(Basis().scaled(Vector3(.17,.5,.12)),Vector3(s*2.25,2.1,.92)),B,1,.06)
	st(g,F,0,4.5,1.05,6.4,.45,.8,C[0]); g.tri(F*Vector3(-3.3,4.75,1.4),F*Vector3(0,6.3,1.4),F*Vector3(3.3,4.75,1.4),C[1]); for s in [-1,1]: trave(g,F*Vector3(s*3.4,4.75,1.4),F*Vector3(0,6.4,1.4),.13,C[0]); ghiera(g,F,2.6,3.2,.5,.16,C[0],.84)
	for q in [[-5.8,8.2,.34],[3.0,7.6,.28],[6.2,5.0,.38],[-3.2,10.4,.26],[5.2,10.0,.3]]: g.sasso(F*Transform3D(Basis().scaled(Vector3(q[2],q[2],.12)),Vector3(q[0],q[1],.8)),col(0x3a332e),1,.2,int(q[1])) # le cannonate del 1809
	occupa_r(CX-8.4,CX+8.4,3179.4,3210)
	# dentro: tre navate, colonne, tetto di legno
	for s in [-1,1]:
		var x:float=CX+s*7.2; sc(g,x-.45,x+.45,14,y+7.6,3181,3196.9 if s>0 else 3209,K[2]); if s>0: sc(g,x-.45,x+.45,14,y+7.6,3199.7,3209,K[2]); sc(g,x-.45,x+.45,y+3.0,y+7.6,3196.8,3199.8,K[2]); sc(g,x-.6,x+.6,y+7.6,y+7.9,3181,3209,C[0])
		for i in 5:
			var z:=3185.2+i*4.2; var cx:float=CX+s*3.1; tondo(g,cx,z,y,y+.4,.5,.42,C[0],8); tondo(g,cx,z,y+.4,y+3.6,.32,.28,C[1],10); tondo(g,cx,z,y+3.6,y+4.1,.3,.52,C[0],8)
			arco(g,muro(cx,y+4.1,z+2.1,Vector2(s,0)),4.2,4.6,3.4,.2,.5,.55,K[2])
			if i in [0,2,4]: lume(Vector3(CX+s*5,y+3.4,z),7,1.5)
			if i%2: var fi:=muro(x-s*.5,y+4.6,z+1.4,Vector2(-s,0)); st(P("luce",x,z),fi,0,.4,.02,.4,1.5,.06,col(0x9fc4d8))
		quad(P("legno",CX,3195),Vector3(CX+s*7.4,y+7.6,3181),Vector3(CX+s*7.4,y+7.6,3209),Vector3(CX+s*2.9,y+8.7,3209),Vector3(CX+s*2.9,y+8.7,3181),LEG[1]); quad(P("legno",CX,3195),Vector3(CX+s*7.4,y+7.6,3209),Vector3(CX+s*7.4,y+7.6,3181),Vector3(CX+s*2.9,y+8.7,3181),Vector3(CX+s*2.9,y+8.7,3209),LEG[0])
		sc(g,CX+s*3.1-.27,CX+s*3.1+.27,y+8.6,y+11.2,3181,3209,K[2]); quad(P("legno",CX,3195),Vector3(CX+s*3.3,y+11.1,3209),Vector3(CX+s*3.3,y+11.1,3181),Vector3(CX,y+12.6,3181),Vector3(CX,y+12.6,3209),LEG[0]); quad(P("legno",CX,3195),Vector3(CX+s*3.3,y+11.1,3181),Vector3(CX+s*3.3,y+11.1,3209),Vector3(CX,y+12.6,3209),Vector3(CX,y+12.6,3181),LEG[1])
	for i in 9: var z:=3182.5+i*3.1; trave(P("legno",CX,z),Vector3(CX-3.2,y+11.0,z),Vector3(CX+3.2,y+11.0,z),.13,LEG[2])
	sc(g,CX-7.6,CX+7.6,14,y+12.4,3208.2,3209.2,K[2])
	mosaico(y+.02); var A:=muro(CX,y,3207.9,Vector2(0,-1)) # polittico dorato, croce dipinta, la Madonna dal viso scuro
	sc(g,CX-1.5,CX+1.5,y,y+1.15,3204.6,3206.0,C[0]); sc(g,CX-1.65,CX+1.65,y+1.15,y+1.3,3204.4,3206.2,C[1]); var O:=col(0xc9982e); var L:=P("legno",CX,3207)
	for i in 5: var h:=3.6 if i==2 else 2.6; st(L,A,(i-2)*1.05,1.6+h/2,.12,.98,h,.2,O); st(L,A,(i-2)*1.05,1.55+h/2,.24,.72,h-.5,.05,[col(0x24406e),col(0x7a2420),col(0x1c3560)][i%3]); L.cono(A*Transform3D(Basis(),Vector3((i-2)*1.05,1.6+h,.12)),.34,.0,.9,O,4); g.sasso(A*Transform3D(Basis().scaled(Vector3(.14,.18,.05)),Vector3((i-2)*1.05,1.9+h*.62,.3)),col(0x4a3022) if i==2 else col(0xc99a78),1,0)
	lume(Vector3(CX,y+3.2,3203.4),9,2.6); var cz:=3199.0; trave(L,Vector3(CX,y+11,cz),Vector3(CX,y+8.2,cz),.03,FE,4); st(L,Transform3D(Basis(),Vector3(CX,y+7.0,cz)),0,0,0,.6,2.6,.1,col(0xb8902e)); st(L,Transform3D(Basis(),Vector3(CX,y+7.4,cz)),0,0,0,2.0,.6,.1,col(0xb8902e)); st(L,Transform3D(Basis(),Vector3(CX,y+7.0,cz)),0,0,0,.4,2.4,.13,col(0x7a2420)); st(L,Transform3D(Basis(),Vector3(CX,y+7.4,cz)),0,0,0,1.8,.4,.13,col(0x24406e))
func mosaico(y:float): # il pavimento a cerchi, col grifone in mezzo. Il disegno e' nostro, le tessere vengono da qui
	var s:='<rect width="256" height="256" fill="#d9cfb4"/>'; var R0:=[[124,"#2c2a30"],[119,"#d9cfb4"],[113,"#8f2f1f"],[104,"#d9cfb4"],[98,"#2c2a30"],[94,"#c98a34"],[84,"#2c2a30"],[80,"#e6dcc2"],[52,"#2c2a30"],[48,"#8f2f1f"],[43,"#e6dcc2"]]
	for q in R0: s+='<circle cx="128" cy="128" r="%d" fill="%s"/>'%[q[0],q[1]]
	for i in 32: var a:=TAU*i/32; s+='<path d="M%f %fL%f %fL%f %fz" fill="#8f2f1f"/>'%[128+cos(a)*105,128+sin(a)*105,128+cos(a+.1)*117,128+sin(a+.1)*117,128+cos(a+.2)*105,128+sin(a+.2)*105]
	for i in 24: var a:=TAU*i/24; s+='<circle cx="%f" cy="%f" r="3.4" fill="#e6dcc2"/>'%[128+cos(a)*89,128+sin(a)*89]
	for i in 8: s+='<g transform="rotate(%d 128 128) translate(128 62)"><path d="M-13 3Q-6-8 6-5L13-3L6 1Q2 9-6 7L-9 13L-10 6z" fill="%s"/><path d="M-4-1Q2-12 8-12Q6-4 2 2z" fill="#c98a34"/></g>'%[i*45,"#2c2a30" if i%2 else "#7a4a2a"]
	s+='<g transform="translate(128 130)"><path d="M-26 14Q-24-6-6-6Q4-8 8-20Q12-31 23-27L30-21L22-18Q20-6 16 2Q20 12 26 22H18L10 10L-8 11L-10 24H-18L-17 12L-24 24H-30z" fill="#2c2a30"/><path d="M-6-5Q-16-26-30-30Q-26-20-24-14Q-18-8-10-2z" fill="#8f2f1f"/><path d="M-2-7Q-8-28-18-37Q-18-24-12-12z" fill="#c98a34"/><path d="M-26 12Q-38 8-36-6Q-33 2-25 5z" fill="#2c2a30"/><circle cx="19" cy="-23" r="1.6" fill="#e6dcc2"/></g>'
	for c in [[0,0],[256,0],[0,256],[256,256]]: s+='<circle cx="%d" cy="%d" r="44" fill="#2c2a30"/><circle cx="%d" cy="%d" r="38" fill="#c98a34"/><circle cx="%d" cy="%d" r="28" fill="#d9cfb4"/>'%[c[0],c[1],c[0],c[1],c[0],c[1]]
	var im:=Image.new(); im.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'+s+'</svg>',1.0); var b:=Image.create(1024,1024,false,Image.FORMAT_RGB8)
	for j in 1024:
		for i in 1024:
			var k:=im.get_pixel(i/4,j/4)
			if i%4==0 or j%4==0: k=k.darkened(.35) # la malta fra le tessere
			else: k=k*(.82+.3*fposmod(sin((i/4)*12.9+(j/4)*78.2)*437.5,1.0))
			b.set_pixel(i,j,Color(k.r,k.g,k.b))
	var ma:ShaderMaterial=(load("res://materiali/suolo_mosaico.tres") as ShaderMaterial).duplicate(); b.generate_mipmaps(); var tx:=ImageTexture.create_from_image(b); ResourceSaver.save(tx,"res://risorse/mosaico_tremiti.res",ResourceSaver.FLAG_COMPRESS); ma.set_shader_parameter("disegno",load("res://risorse/mosaico_tremiti.res")); ResourceSaver.save(ma,"res://materiali/mosaico_tremiti.tres")
	for q in [[3188.6,13.6,"mosaico_tremiti"],[3201.9,13.0,"suolo_chianche"]]:
		var pm:=PlaneMesh.new(); pm.size=Vector2(13.6,q[1]); var mi:=MeshInstance3D.new(); mi.mesh=pm; mi.position=Vector3(CX,y,q[0]); mi.rotation.y=PI; mi.material_override=load("res://materiali/%s.tres"%q[2]); mi.cast_shadow=0; nodo(R,mi,"Pavimento%d"%int(q[0]))
	sc(P("mondo",CX,3180),CX-1.8,CX+1.8,19.4,20.02,3178.6,3182.4,C[0])
func chiostri():
	var y:=20.0; var g:=P("mondo",19,3198)
	var mu:=func(x0,x1,z0,z1,h): sc(g,x0,x1,12,y+h,z0,z1,caso(K)); sc(g,x0-.1,x1+.1,y+h,y+h+.3,z0-.1,z1+.1,C[0]); occupa_r(x0,x1,z0,z1)
	mu.call(11.2,12.0,3189.2,3196.9,5.2); mu.call(11.2,12.0,3199.7,3206.8,5.2); mu.call(11.2,26.8,3188.6,3189.6,5.2); mu.call(26.0,26.8,3189,3206.8,5.2); mu.call(11.2,14.9,3206.2,3207,5.2); mu.call(19.1,26.8,3206.2,3207,5.2)
	for s in [0,1,2,3]: # il quadrato dei colonnini attorno al pozzo
		for i in 4: var u:=-2.7+i*1.8; var p:Vector2=Vector2(19,3198)+[Vector2(u,-2.9),Vector2(u,2.9),Vector2(-2.9,u),Vector2(2.9,u)][s]; tondo(g,p.x,p.y,y,y+.9,.2,.2,K[1],6); tondo(g,p.x,p.y,y+.9,y+2.6,.12,.11,C[1],8); tondo(g,p.x,p.y,y+2.6,y+2.9,.11,.22,C[0],6)
	for s in [-1,1]: sc(g,19-3.2,19+3.2,y+2.9,y+3.4,3198+s*2.9-.25,3198+s*2.9+.25,C[0]); sc(g,19+s*2.9-.25,19+s*2.9+.25,y+2.9,y+3.4,3195,3201,C[0])
	pozzo(19,y,3198); occupa_r(15.6,22.4,3194.6,3201.4); sc(g,16.2,21.8,y-.3,y+.05,3195.2,3200.8,col(0x7f7f48)); ulivo(17.2,y,3196.2,.55,.9,3); fiaccola(Vector3(12.1,y+2.6,3193),Vector3(1,0,0)); fiaccola(Vector3(25.9,y+2.6,3203),Vector3(-1,0,0))
	# chiostro nuovo: il corridoio lungo sul mare, le celle da una parte e gli archi dall'altra
	for i in 10:
		var z:=3208.6+i*3.7; var T:=muro(14.6,y,z,Vector2(1,0)); arco(g,T,3.7,4.6,2.7,1.9,.5,.6,K[i%2]); var pa:=T*Transform3D(Basis(),Vector3(0,.45,0)); st(g,pa,0,0,0,2.7,.9,.3,C[1])
		var D:=muro(19.4,y,z,Vector2(-1,0)); st(g,D,0,2.0,-.35,3.72,5.4,.7,K[2]); st(g,D,0,1.0,.03,1.0,2.0,.1,LEG[i%3]); ghiera(g,D,1.2,1.9,.6,.1,C[0],.05); st(g,D,1.35,2.5,.03,.4,.4,.06,SC); if i%3==1: lanterna(D*Vector3(-1.2,2.7,.02),D.basis.z)
		st(g,T,0,4.75,2.4,3.72,.3,5.9,C[0]); st(g,T,0,5.6,4.4,3.72,1.6,2.6,K[1])
	mu.call(14.2,15.0,3204,3207,5.0); occupa_r(14,20.4,3204,3246); sc(g,19.8,24.5,8,y+4.0,3207,3245,K[0]); tetto(g,muro(19.8,y,3226,Vector2(-1,0)),37.6,4.7,4.0,1.3)
func cavaliere(): # torrione del Cavaliere di San Nicolo', sullo sperone
	torre_q(12.6,3259.6,19.6,5.4,8.0,9.0); torre_q(-5.4,3259.4,19.6,5.0,7.0,9.0); passo_torre(4,20.4,3261.4,Vector2(0,-1),8.0,6.0,3.5,1.8,2.7); cannone(8.8,20.4,3254.6,1.9+PI); lanterna(Vector3(1.6,23.4,3260.4),Vector3(0,0,-1)); occupa(8.8,3254.6,1.2)
func grotta(): # crollata: resta un anello di roccia attorno, con la luce che entra dall'alto
	var g:=P("roccia",-17,3151); var k:=[col(0xc6c0ae),col(0xaaa494),col(0xd8d2c0)]
	for l in 3:
		for i in 15: # ogni giro sporge piu' del precedente
			var a:=TAU*i/15+l*.2; if l==0 and absf(wrapf(a-PI*1.5,-PI,PI))<.62: continue
			var r:=7.6-l*1.5; var s:=2.5-.2*l; g.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2+l,l)).scaled_local(Vector3(s,s*.9,s)),Vector3(-17.4+sin(a)*r,1.6+l*2.9,3151+cos(a)*r)),k[(i+l)%3],1,.25,i+l*20)
	for s in [-1,1]: g.sasso(Transform3D(Basis().scaled(Vector3(2.6,3.2,2.0)),Vector3(-24.6,1.6,3151+s*4.0)),k[0],1,.25,s+4)
	g.sasso(Transform3D(Basis().scaled(Vector3(3.0,1.8,4.6)),Vector3(-24.4,6.4,3151)),k[2],1,.25,8); lume(Vector3(-17.4,3.6,3151),9,2.0,Color(.35,.9,1.0)); for q in [[-14,3147.6],[-13.2,3148.6],[-13.4,3154.0]]: anfora(q[0],.6,q[1],1.1)
	# lo scafo di una galera turca, sugli scogli
	var h:=P("legno",-38,3112); for i in 9: var z:=3104.0+i*1.5; var w:=2.1*sin((i+1.2)/10.4*PI); for s in [-1,1]: trave(h,Vector3(-37.4,-1.4,z),Vector3(-37.4+s*w,.6,z),.13,LEG[0]); trave(h,Vector3(-37.4+s*w,.6,z),Vector3(-37.4+s*w*1.1,2.4-.12*absi(i-4),z),.11,LEG[1])
	trave(h,Vector3(-37.4,-1.4,3102),Vector3(-37.4,-1.2,3118),.2,LEG[2]); trave(h,Vector3(-37.4,-1,3110),Vector3(-35.4,8.6,3111),.17,LEG[1])
func pianoro():
	var g:=P("mondo",0,3304); var k:=[col(0xd8d2c0),col(0xbdb7a6)]
	for q in [[-6,3289],[7,3292],[-13,3301],[-9,3311],[13,3300],[9,3313],[17,3308]]: # tombe a fossa, scavate nella roccia bianca
		var y:=qs(q[0],q[1]-1.8); var T:=Transform3D(Basis(Vector3.UP,rng.randf_range(-.2,.2)),Vector3(q[0],y,q[1])); st(g,T,0,.02,0,.9,.06,1.9,SC); for s in [-1,1]: st(g,T,s*.58,.08,0,.26,.24,2.3,k[0]); st(g,T,0,.08,s*1.08,1.4,.24,.26,k[1])
		if rng.randf()<.5: st(g,T*Transform3D(Basis(Vector3.BACK,.35),Vector3.ZERO),1.0,.1,.1,.9,.14,2.0,k[1])
	# la tholos: un anello di lastre, crollato in mezzo
	for l in 3:
		for i in 18:
			var a:=TAU*i/18+l*.17; if l==2 and i%3==0: continue
			g.scatola(Transform3D(Basis(Vector3.UP,a),Vector3(-1+sin(a)*(2.7-l*.18),20.2+l*.5,3304+cos(a)*(2.7-l*.18))),Vector3(.98,.5,.7),caso(k))
	for i in 5: g.sasso(Transform3D(Basis.from_euler(Vector3(i,i,0)).scaled_local(Vector3.ONE*.7),Vector3(-1+sin(i*1.3)*1.2,20.3,3304+cos(i*1.3)*1.2)),caso(k),1,.25,i)
	occupa(-1,3304,3.2)
	for q in [[-15,3292],[3,3297],[-3,3283.6]]: for i in 9: var a:=TAU*i/9; tondo(g,q[0]+cos(a)*2.1,q[1]+sin(a)*2.1,qs(q[0],q[1])-.05,qs(q[0],q[1])+.03,.16,.16,SC,7) # i buchi dei pali delle capanne
	# la tomba di Diomede: una bocca bassa nella roccia, in fondo all'arena
	var T:=muro(0,20.6,3363.4,Vector2(0,-1)); var ro:=P("roccia",0,3366)
	for q in [[-5.4,1.6,-2,3.4],[5.2,1.5,-2.2,3.6],[0,4.9,-3.6,4.6],[-3.2,4.4,-1.4,2.2],[3.4,4.3,-1.6,2.3],[-8.6,.8,-2.6,2.6],[8.8,.9,-2.4,2.7],[0,3.2,-7.5,5.4]]: ro.sasso(T*Transform3D(Basis.from_euler(Vector3(q[0],q[1],0)).scaled_local(Vector3(q[3],q[3]*.72,q[3])),Vector3(q[0],q[1]-.4,q[2])),caso([col(0xd8d2c0),col(0xc6c0ae)]),1,.24,int(q[3]*7))
	arco(ro,T,6.4,3.9,3.0,.9,.5,1.4,col(0xc6c0ae)); st(g,T,0,1.4,-3.2,5,4,.3,SC); lume(Vector3(0,21.6,3364.6),7,2.2,Color(1,.72,.3)); for i in 20: P("luce",0,3365).cono(T*Transform3D(Basis.from_euler(Vector3(i,i,0)),Vector3(rng.randf_range(-1.2,1.2),.08,rng.randf_range(-2.8,-1.6))),.07,.07,.02,col(0xffc84a),7)
	for i in 10:
		var a:=TAU*(i+.5)/10; if absf(sin(a))<.45: continue
		var x:=sin(a)*15.4; var z:=3349+cos(a)*15.4; var h:=2.0+1.4*fposmod(i*.37,1.0); g.scatola(Transform3D(Basis.from_euler(Vector3(.08*sin(i*3.0),a,.1*cos(i*5.0))),Vector3(x,20.4+h/2,z)),Vector3(1.3,h+1,.6),caso(k),{},.8); occupa(x,z,1.0)
	# in fondo il cimitero di San Nicola: muro, cipressi, il mausoleo
	for s in [-1,1]:
		for i in 4: var x:float=s*(10.0+i*2.6); var z:=3368+i*1.4; if ds(x,z)<-1: tondo(P("sfondo",x,z),x,z,19,26.0-i*.6,.9,.1,col(0x2c3d2a),7,.1); trave(g,Vector3(x,18.5,z),Vector3(x,20.4,z),.13,LEG[0])
# ---- le altre isole ----
func isola(n:String,cx:float,cz:float,rx:float,rz:float,h:float,s:float,ro:Color,ve:Color,pini:int,cima:=.55):
	var g:=Geo.new(false,3); g.varia=.08; var al:=func(x,z)->float: var d:=Vector2((x-cx)/rx,(z-cz)/rz).length()+no.get_noise_2d(x*.9,z*.9)*.45; return lerpf(h*(cima+(1-cima)*smoothstep(.7,.0,d))+no.get_noise_2d(x*1.4,z*1.4)*h*.22,-7,smoothstep(.72,.95,d))
	var nx:=int(rx*2.4/s); var nz:=int(rz*2.4/s)
	for j in nz:
		for i in nx:
			var x:=cx-rx*1.2+i*s; var z:=cz-rz*1.2+j*s; var a:=Vector3(x,al.call(x,z),z); var b:=Vector3(x+s,al.call(x+s,z),z); var c:=Vector3(x+s,al.call(x+s,z+s),z+s); var d:=Vector3(x,al.call(x,z+s),z+s); if maxf(maxf(a.y,b.y),maxf(c.y,d.y))<-4: continue
			var nn:=(d-a).cross(b-a).normalized(); quad(g,a,b,c,d,ve if nn.y>.72 and a.y>2 else ro.darkened(.12*(j%2)))
	posa(g,n,mat_di.roccia,false); var rn:=RandomNumberGenerator.new(); rn.seed=hash(n)
	for i in pini: # pini d'Aleppo
		var x:=cx+rn.randf_range(-.75,.75)*rx; var z:=cz+rn.randf_range(-.75,.75)*rz; var y:float=al.call(x,z); if y<h*.35: continue
		var q:=P("sfondo",x,z); var t:=rn.randf_range(4,7); trave(q,Vector3(x,y-1,z),Vector3(x+1,y+t,z),.3,LEG[0],4); for l in 2: q.sasso(Transform3D(Basis().scaled(Vector3(4.2-l,1.5,4.2-l)),Vector3(x+1,y+t+l*1.4,z)),col([0x2f4a30,0x3a5a38][l]),0,.2,i)
func _init():
	var t0:=Time.get_ticks_msec(); comincia("tremiti",-44.0,2990.0,390,1920); forme(); griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	K=[col(0xd6cdb6),col(0xc8bea6),col(0xe4dcc8),col(0xbdb39c)]; C=[col(0xefe8d6),col(0xe2d9c2)]
	mat_di.roccia=mat("terra","roccia_tremiti",{grana=load("res://risorse/grana.tres"),rilievo=load("res://risorse/rilievo.tres"),mare=-1.4,scala=.3,forza=.9})
	marina(); salizada(); castello(); cortile(); chiesa(); chiostri(); cavaliere(); borgo(); grotta(); pianoro(); uscita(13.8,3329.8,Vector2(1,0),2.6,"Alle barche",20.6,K[1],col(0xa89c80),1.6); ripari(); pavimenti(); terreno(-62,46,2982,3394,1.6,mat_di.roccia,colore_roccia); prosegui()
	isola("cretaccio",86,3066,30,52,15,4,col(0xc9a552),col(0xb8984e),0,.35); isola("domino",210,3010,95,170,44,9,col(0xb4ae9e),col(0x3c5636),130,.7); isola("capraia",150,3420,60,130,24,8,col(0xc6c0ae),col(0x7f7f48),0,.6)
	for i in 5: P("roccia",52,3122).sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3(3.4-i*.4,5.5-i*.3,3.0-i*.4)),Vector3(52+i*.6,-1+i*2.6,3122+i*.4)),col(0xaaa494),1,.3,i) # lo scoglio della Vecchia
	for i in 90: # macchia bassa sul bordo della falesia
		var x:=rng.randf_range(-34,30); var z:=rng.randf_range(3070,3380); var d:=fuori(x,z)[0] as float; var y:=quota(x,z)
		if d<1.8 or y<9 or ds(x,z)>-1.4 or not fuori_mappa(x,z) and occ[_i(x,z)]: continue
		if rng.randf()<.2 and z<3250: fico_d_india(x,y,z,rng.randf_range(.7,1.1))
		else: chioma(Vector3(x,y+.3,z),rng.randf_range(.6,1.2),rng,Color8(104,116,72))
	prato(-36,34,3060,3384,17000,func(x,z): var y:=quota(x,z); var d:=ds(x,z); return [] if y<9 or not fuori_mappa(x,z) and occ[_i(x,z)] or z<3262 and d>-.75 or z>3337 and d>-.4 else [.62 if d>-.4 else .8,_qt(x,z,1.6) if d<-.4 else qs(x,z)],.03)
	fronde(2.6); focare([[17,3.6,.8,3006.6],[18,-3.4,14.4,3137.4],[19,7.6,19.85,3283.4],[23,8.2,20.6,3330.4]],[["N6",0,23.0,3332.0,6.4]]); mare(0,3190,460,-1.4); finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
