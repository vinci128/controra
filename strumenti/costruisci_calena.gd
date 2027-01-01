extends "costruttore.gd"
# Costruisce Calena all'aperto: l'abbazia e la piana. Scrive scene/zone/calena.tscn, dati/griglia_calena.bin e risorse/zone/calena_*.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_calena.gd [-- griglia]
# Dalle fonti: mura, due chiese, quel che resta del chiostro, il pozzo del 1561, i dormitori. Inventati: la pianta, l'aia, la cappella sul colle e il sentiero per la foresta.
var K:=[]; var C:=[]; var UL:=[]
func forme():
	var t:={suolo=TERRA}; var o:={suolo=TERRA,onda=.7}
	# chiesa vecchia, col tetto e divisa in due stanze; chiostro; dormitorio; chiesa nuova
	re(-4.6,4.6,3608,3632,1.2); buco(-4.7,-1.4,3620.0,3620.9); buco(1.4,4.7,3620.0,3620.9); via(0,3631.6,0,3636.4,3.0,1.2,0,{passi=6}); re(-12.5,12.5,3636,3660,0); re(-6,6,3642.5,3654,0,null,0,t); buco_t(0,3648,1.15)
	for q in portico(): buco_t(q.x,q.y,.36)
	via(12,3648,17,3648,2.4,0,.4,{passi=2}); re(16.4,26.6,3639,3662,.4); buco(19.4,23.6,3640.6,3642.0); via(21.5,3661.5,22.5,3668,3.0,.4,.2,t)
	re(-28,-17,3638,3658,0); for z in [3641.5,3645.5,3650.5,3654.5]: buco(-22.4,-20.2,z-.5,z+.5)
	# fuori dalle mura: a est verso la piana, a ovest fino al dormitorio
	strada([[22.5,3668,.2],[33,3671,.5],[38,3684,1.0],[33,3698,.7],[22,3705,.2]],5,t); via(0,3659.5,0,3674,3.4,0); via(0,3666.4,0,3668.2,3.4,0,null,{porta=12})
	strada([[-27,3643,0],[-36,3645,.3],[-41,3656,.9],[-39,3672,.8],[-31,3683,.3],[-22,3690,.1]],4.4,t)
	# la piana con gli ulivi e l'aia
	di(0,3688,15,.1,o); di(-15,3697,14,.1,o); di(14,3701,14,.1,o); di(0,3712,13,.1,o); di(-19,3719,10.5,.15)
	strada([[0,3722,.1],[3,3738,.2],[-2,3752,.4],[1,3766,.7],[-3,3780,1.0],[-4,3790,1.1]],4.8,t)
	# il colle di Sant'Elia, su da una parte e giu' dall'altra; il sentiero dei pastori col cancello
	strada([[19,3708,.1],[30,3717,2.2],[39,3731,5.0],[36,3746,7.6]],4,t); di(33,3753,8.4,8); buco(28.6,34.6,3751.4,3757.6)
	strada([[27,3759,8],[17,3764,5],[9,3764,2.4],[1,3766,.7]],3.8,t); strada([[40,3756,8],[46,3765,8.8],[47,3780,9.6]],3.4,t); via(44.2,3762.2,45.6,3764.4,4.2,8.6,null,{suolo=TERRA,porta=13})
	# le uscite: dritte, fino al cancelletto
	via(-3.9,3789,-4,3792,4.8,1.1,null,t); via(47,3779,47,3781.6,3.4,9.6,null,t); di(0,3610.3,3.2,1.2)
	for q in [[-6,3682],[7,3683],[-12,3689],[-21,3692],[-4,3695],[9,3694],[20,3696],[-14,3703],[4,3704],[14,3706],[-3,3714],[-24,3701],[21,3703.6]]: UL.append([q[0],q[1],1.0+.35*fposmod(q[0]*.37+q[1]*.13,1.0)]); buco_t(q[0],q[1],.8)
func portico()->Array:
	var L:=[]
	for i in 6: for s in [-1,1]: L.append(Vector2(-6.6+i*2.64,3648+s*6.6)); if i>0 and i<5: L.append(Vector2(s*6.6,3641.4+i*2.64))
	return L # cinque archi per lato: quello di mezzo sta davanti alla porta
func colore_gradino()->Color: return caso(C)
func colore_suolo(p:Vector3,n:Vector3)->Color:
	if n.y<.72: return col(0xcfc6b2).lerp(col(0xa49a84),clampf(no.get_noise_2d(p.x*4,p.y*6+p.z*4)+.5,0,1))
	return col(0xa8884c).lerp(col(0x7d7a40),clampf(no.get_noise_2d(p.x*2,p.z*2)*1.6+.4,0,1)).lerp(col(0x9a5a34),clampf(no.get_noise_2d(p.x*3+90,p.z*3)*2-.2,0,1))
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var d:float=f[0]; var h:float=f[1]-.1; var lato:=smoothstep(-20,60,x)
	var n:=lerpf(-1.0,13.0,lato)+no.get_noise_2d(x*1.3,z*1.3)*lerpf(2.0,7.0,lato); if x<-60: n=lerpf(n,-8.0,smoothstep(-60,-100,x)) # a ponente la piana scende al mare
	return lerpf(h,n,smoothstep(2.5,26,d))
func dentro_mura(x:float,z:float)->bool: return x>-30.5 and x<29 and z>3603 and z<3664.4
func scoperto(x:float,z:float)->bool: return x>-28.2 and x<27 and z>3637 and z<3661 and (absf(x)<13 or x>16.5 or x<-17)
func riparo(x:float,z:float,y:float)->Dictionary:
	if dentro_mura(x,z) and not (x<-28.9 and z>3640 and z<3648) or absf(x)<3.4 and z<3669.4 or x>19 and x<26 and z<3664: return {}
	if y>3.5: return {tipo="sassi",h=.75,k=[col(0xcfc6b2),col(0xb4aa94),col(0xbdb39c)],dove="roccia"}
	return {tipo="secco",h=.8,k=K}
# ---- pezzi ----
func mu(x0,x1,z0,z1,h,y:=0.0,rotto:=0.0): # muro: rotto da 0 a 1, quanto manca in cima
	var lx:bool=x1-x0>z1-z0; var l:float=maxf(x1-x0,z1-z0); var n:=maxi(1,int(l/1.5))
	for i in n:
		var u:float=float(i)/n; var v:float=float(i+1)/n; var a:float=h*(1-rotto*(.5+.5*sin(i*1.7+x0+z0))*rng.randf_range(.5,1)); var g:=P("mondo",lerpf(x0,x1,u) if lx else x0,z0 if lx else lerpf(z0,z1,u))
		if lx: sc(g,lerpf(x0,x1,u),lerpf(x0,x1,v),-2.5,y+a,z0,z1,caso(K))
		else: sc(g,x0,x1,-2.5,y+a,lerpf(z0,z1,u),lerpf(z0,z1,v),caso(K))
	if rotto==0.0: # corsi di pietra sporgenti e cornice in cima, solo sui muri interi
		var o:=P("sfondo",(x0+x1)/2,(z0+z1)/2); sc(o,x0-.1,x1+.1,y+h-.16,y+h+.1,z0-.1,z1+.1,C[0]); sc(o,x0-.07,x1+.07,y-.4,y+.32,z0-.07,z1+.07,C[1])
	occupa_r(x0,x1,z0,z1)
func monofora(x:float,y:float,z:float,n:Vector2,h:=2.2): # stretta, con la luce spenta dietro
	var T:=muro(x,y,z,n); var g:=P("mondo",x,z); st(g,T,0,h/2,.0,.5,h,.12,SC); g.sasso(T*Transform3D(Basis().scaled(Vector3(.25,.25,.06)),Vector3(0,h,0)),SC,1,0); ghiera(g,T,.62,h,.5,.09,C[0],.06)
	var o:=P("sfondo",x,z); for s in [-1,1]: for i in int(h/.42): st(o,T,s*.36,.21+i*.42,.05,.2 if i%2 else .3,.4,.16,caso(C)) # stipiti a conci
	st(o,T,0,-.08,.1,1.0,.16,.3,C[1]); st(P("legno",x,z),T,0,h*.5,.08,.03,h,.03,FE); for i in 3: st(P("legno",x,z),T,0,h*(.25+i*.25),.08,.5,.03,.03,FE)
func chiesa_vecchia():
	var y:=1.2
	for s in [-1,1]: mu(s*5.1-.5,s*5.1+.5,3610,3632.6,6.4,y); for i in 5: var z:=3613.0+i*4.2; monofora(s*4.58,y+3.4,z,Vector2(-s,0)); st(P("mondo",s*5,z),muro(s*4.5,y,z+2.1,Vector2(-s,0)),0,3.0,.1,.6,6.0,.35,caso(C))
	for i in 9: # l'abside tonda
		var a:=PI+PI*(i+.5)/9; var p:=Vector2(cos(a)*5.2,3610.4+sin(a)*4.0); var T:=muro(p.x,y,p.y,-Vector2(cos(a),sin(a))); st(P("mondo",p.x,p.y),T,0,7.4/2-1.5,-.4,2.1,7.4+3,.9,caso(K)); occupa(p.x,p.y,.9)
	var F:=muro(0,y,3632.4,Vector2(0,1)); var g:=P("mondo",0,3632); arco(g,F,11.2,7.6,2.4,2.9,.5,1.0,K[0]); st(g,F,0,8.0,0,8.6,1.0,1.0,K[1]); st(g,F,0,9.0,0,5.4,1.2,1.0,K[2]); st(g,F,0,10.2,0,2.6,1.4,1.0,K[0])
	for r in [0,1,2]: ghiera(g,F,2.4+r*.44,2.9,.5,.16,C[r%2],.55+r*.02) # il portale a tre giri
	rosone(g,F*Transform3D(Basis(),Vector3(0,0,.52)),7.2,.95,C[0],8); occupa_r(-5.8,5.8,3631.6,3633.2)
	# il tetto di coppi sulle capriate; dentro, due stanze per gli attrezzi dei campi
	for s in [-1,1]:
		for i in 12: var z0:=3606.4+i*2.16; var k:=P("mondo",s*3,z0); var c:=col([0xa9714c,0x9c6644,0xb57c55][i%3]); quad(k,Vector3(s*6.0,y+6.1,z0),Vector3(s*6.0,y+6.1,z0+2.17),Vector3(0,y+8.9,z0+2.17),Vector3(0,y+8.9,z0),c); quad(k,Vector3(s*6.0,y+6.1,z0+2.17),Vector3(s*6.0,y+6.1,z0),Vector3(0,y+8.9,z0),Vector3(0,y+8.9,z0+2.17),c); quad(k,Vector3(s*5.8,y+5.95,z0),Vector3(s*5.8,y+5.95,z0+2.17),Vector3(0,y+8.7,z0+2.17),Vector3(0,y+8.7,z0),LEG[1]); quad(k,Vector3(s*5.8,y+5.95,z0+2.17),Vector3(s*5.8,y+5.95,z0),Vector3(0,y+8.7,z0),Vector3(0,y+8.7,z0+2.17),LEG[1])
		for i in 5: var z:=3611.5+i*4.2; trave(P("legno",s*2,z),Vector3(s*4.7,y+6.2,z),Vector3(0,y+8.5,z),.13,LEG[0]); trave(P("legno",s*2,z),Vector3(s*2.3,y+6.2,z),Vector3(s*2.3,y+7.4,z),.08,LEG[1])
	for s in [-1,1]: for i in 58: var z:=3606.6+i*.45; trave(P("fino",s*3,z),Vector3(s*6.1,y+6.1,z),Vector3(0,y+8.97,z),.085,col([0xa9714c,0x9c6644,0xb57c55][i%3]).lightened(.04),5) # i coppi
	for s in [-1,1]: for i in 26: trave(P("legno",s*3,3606.6+i),Vector3(s*5.7,y+5.93,3606.6+i),Vector3(0,y+8.62,3606.6+i),.05,LEG[2],4)
	for i in 5: var z:=3611.5+i*4.2; trave(P("legno",0,z),Vector3(-4.7,y+6.2,z),Vector3(4.7,y+6.2,z),.14,LEG[0]); trave(P("legno",0,z),Vector3(0,y+6.2,z),Vector3(0,y+8.6,z),.1,LEG[1])
	arco(P("mondo",0,3620),muro(0,y,3620.45,Vector2(0,1)),9.4,6.4,2.6,2.1,.5,.6,K[2]); sc(P("mondo",0,3620),-1.6,1.6,y+6.3,y+8.0,3620.2,3620.7,K[2])
	attrezzi(y)
	for q in [[-2.6,3616,.4],[3.2,3614,.35]]: for i in 3: g.sasso(Transform3D(Basis.from_euler(Vector3(i,q[0],i*2)).scaled_local(Vector3.ONE*q[2]*(.5-.1*i)),Vector3(q[0]+(3.9-absf(q[0]))*signf(q[0])*.6+i*.3,y+.1,q[1]+i*.4)),caso(K),1,.25,i)
	# la botola da cui si esce: la scala della cripta
	sc(g,-1.5,1.5,y-.05,y+.14,3608.7,3611.0,C[0]); sc(g,-1.1,1.1,y,y+.16,3609.0,3610.7,SC); for i in 3: sc(g,-1.05,1.05,y+.1,y+.17,3609.2+i*.55,3609.4+i*.55,C[1])
	fiaccola(Vector3(-4.5,y+2.6,3627.5),Vector3(1,0,0)); fiaccola(Vector3(4.5,y+2.6,3611.6),Vector3(-1,0,0))
func attrezzi(y:float): # botti, aratro, scala, zappe, balle
	for q in [[3.7,3617.4],[3.8,3618.7],[-3.8,3622.4]]: var k:=P("legno",q[0],q[1]); tondo(k,q[0],q[1],y,y+.55,.4,.52,LEG[0],11); tondo(k,q[0],q[1],y+.55,y+1.1,.52,.4,LEG[0],11); tondo(k,q[0],q[1],y+.2,y+.28,.47,.48,FE,11); tondo(k,q[0],q[1],y+.82,y+.9,.49,.47,FE,11); occupa(q[0],q[1],.6)
	var g:=P("legno",-4,3616); for s in [-1,1]: trave(g,Vector3(-4.3,y,3616.8+s*.25),Vector3(-4.45,y+3.6,3616.8+s*.25),.05,LEG[1])
	for i in 8: trave(g,Vector3(-4.3-i*.018,y+.4+i*.4,3616.55),Vector3(-4.3-i*.018,y+.4+i*.4,3617.05),.03,LEG[2])
	for i in 4: var z:=3625.6+i*.55; var k:=P("legno",4.4,z); trave(k,Vector3(4.42,y+.5,z),Vector3(4.42,y+2.3,z),.035,LEG[i%3]); k.scatola(Transform3D(Basis(Vector3.BACK,.5),Vector3(4.3,y+2.3,z)),Vector3(.3,.05,.2),FE)
	var a:=Vector3(3.6,y,3623.2); trave(g,a+Vector3(0,.35,-1.1),a+Vector3(0,.35,1.2),.08,LEG[0]); trave(g,a+Vector3(0,.35,1.1),a+Vector3(-.1,1.1,1.7),.05,LEG[1]); g.cono(Transform3D(Basis(Vector3.RIGHT,2.2),a+Vector3(0,.3,.3)),.2,.02,.6,FE,5); occupa(3.6,3623.2,.8)
	for q in [[-3.9,3628.6,.0],[-3.7,3629.9,.0],[-3.85,3629.2,.62]]: P("tela",q[0],q[1]).scatola(Transform3D(Basis(Vector3.UP,q[1]),Vector3(q[0],y+.32+q[2],q[1])),Vector3(1.1,.62,.8),col(0xb89a52)); occupa(q[0],q[1],.6)
	lume(Vector3(0,y+3.2,3626),8.5,1.7); lume(Vector3(1.5,y+3.2,3614),8.5,1.5)
func chiostro():
	var Z:=3648.0; pozzo(0,0,Z)
	for p in portico(): var g:=P("mondo",p.x,p.y); tondo(g,p.x,p.y,-.1,.55,.36,.32,C[1],8); tondo(g,p.x,p.y,.55,2.5,.17,.15,C[0],8); tondo(g,p.x,p.y,2.5,2.85,.16,.33,C[1],8)
	for s in [-1,1]: # due lati in piedi, due crollati a meta'
		for i in 5:
			var x:=-5.28+i*2.64
			if s<0 or i<2: arco(P("mondo",x,Z),muro(x,2.85,Z+s*6.6,Vector2(0,s)),2.64,1.7,2.24,.05,.55,.5,caso(K),0,0); sc(P("mondo",x,Z),x-1.32,x+1.32,4.5,4.75,Z+s*6.6-(.4 if s<0 else 5.6),Z+s*6.6+(5.6 if s>0 else .4),caso(C)) if s>0 and i<2 else null
			if s>0 or i>2: arco(P("mondo",s*6.6,Z),muro(s*6.6,2.85,Z-5.28+i*2.64,Vector2(s,0)),2.64,1.7,2.24,.05,.55,.5,caso(K),0,0)
	for i in 6: var x:=-5.5+i*2.2; sc(P("mondo",x,Z),x-1.1,x+1.1,4.5,4.72,3636.6,3641.8,caso(C)) # la volta del lato a mezzogiorno
	# muri attorno, coi varchi
	mu(-13.6,-12.7,3635.2,3660.9,5.6,0,.25); mu(12.7,13.6,3635.2,3646.6,5.6,0,.2); mu(12.7,13.6,3649.4,3660.9,5.6,0,.35); arco(P("mondo",13,3648),muro(13.15,0,3648,Vector2(-1,0)),3.0,5.0,2.2,2.2,.5,.9,K[1])
	mu(-13.6,-1.7,3634.8,3635.7,6.4); mu(1.7,13.6,3634.8,3635.7,6.4); mu(-13.6,-2.0,3660.2,3661.1,5.6,0,.2); mu(2.0,13.6,3660.2,3661.1,5.6,0,.2)
	for q in [[-10.4,3657.6],[11.3,3658.9],[-10.6,3639]]: anfora(q[0],0,q[1],1.0); occupa(q[0],q[1],.4)
	fico_d_india(4.4,0,3652,.8); lanterna(Vector3(-12.6,2.8,3641),Vector3(1,0,0)); lanterna(Vector3(-2.4,2.8,3660.1),Vector3(0,0,-1))
func chiesa_nuova(): # archi a punta, il tetto caduto dentro
	var y:=.4; mu(15.4,16.3,3637.8,3646.6,8.4,y,.1); mu(15.4,16.3,3649.4,3663.2,8.4,y,.35); mu(26.7,27.6,3637.8,3663.2,8.4,y,.3); mu(15.4,27.6,3637.2,3638.8,9.0,y,.15); arco(P("mondo",16,3648),muro(15.85,y,3648,Vector2(-1,0)),3.0,8.0,2.2,2.2,1.0,.9,K[0])
	var F:=muro(21.7,y,3662.7,Vector2(0,1)); arco(P("mondo",21.7,3662),F,12.0,6.0,3.2,2.4,.9,1.0,K[2]); ghiera(P("mondo",21.7,3662),F,3.2,2.4,.9,.18,C[0],.55); occupa_r(15.6,27.8,3662,3663.6)
	for i in 4: # quattro arconi a punta, gli ultimi due spezzati
		var z:=3642.6+i*5.2; var g:=P("mondo",21.5,z)
		for s in [-1,1]:
			sc(g,21.5+s*5.0-.35,21.5+s*5.0+.35,y,y+3.8,z-.4,z+.4,C[0]); var pr:=Vector3(21.5+s*4.9,y+3.8,z)
			for k in (8 if i<2 else 4 if s>0 else 2): var u:=(k+1)/8.0; var q:=Vector3(21.5+s*4.9*cos(u*PI/2.35)-s*.98*u*0.0,y+3.8+4.2*sin(u*PI/2.35)/sin(PI/2.35),z); trave(g,pr,q,.24,C[1],5); pr=q
	sc(P("mondo",21,3641),19.4,23.6,-.5,y+1.05,3640.6,3642.0,C[0]); sc(P("mondo",21,3641),19.2,23.8,y+1.05,y+1.2,3640.4,3642.2,C[1]); for x in [20.0,20.5,22.8]: P("luce",x,3641).cono(Transform3D(Basis(),Vector3(x,y+1.42,3641.3)),.03,.0,.12,col(0xffb050),5); tondo(P("mondo",x,3641),x,3641.3,y+1.2,y+1.42,.04,.035,col(0xf0e6cc),6)
	lume(Vector3(21.5,y+2.2,3641.3),8.5,2.2); monofora(21.5,y+4.0,3638.9,Vector2(0,1),2.6)
	for i in 7: var a:=Vector3(24.4+.25*(i%3),y+.2+i*.05,3645.6+i*.35); trave(P("legno",24,3648),a,a+Vector3(1.9,.5+.35*(i%2),2.6-i*.7),.11,LEG[i%3]) # le travi del tetto
	occupa_r(24,27,3645,3651)
func dormitorio():
	mu(-29.1,-28.2,3637,3641.4,4.6,0,.3); mu(-29.1,-28.2,3644.8,3659,4.6,0,.3); mu(-16.8,-15.9,3637,3659,5.0,0,.1); mu(-29.1,-15.9,3636.6,3637.6,5.0,0,.15); mu(-29.1,-15.9,3658.2,3659.2,5.0,0,.4)
	for z in [3641.5,3645.5,3650.5,3654.5]: sc(P("mondo",-21,z),-22.4,-20.2,-.3,.42,z-.5,z+.5,C[1]); sc(P("tela",-21,z),-22.3,-20.6,.42,.5,z-.42,z+.42,col(0x8d8468)); st(P("mondo",-16,z),muro(-16.82,0,z,Vector2(-1,0)),0,1.6,.02,.8,.8,.1,SC) # i letti di pietra, la nicchia
	lanterna(Vector3(-16.9,2.6,3648),Vector3(-1,0,0))
func porta_grande(): # torre d'ingresso, col campanile a vela
	var g:=P("mondo",0,3666); for s in [-1,1]: sc(g,s*3.4-1.6,s*3.4+1.6,-2,7.4,3661,3669.6,K[1] if s<0 else K[3]); occupa_r(s*3.4-1.7,s*3.4+1.7,3660.8,3669.8)
	for z in [3661.6,3669.0]: arco(g,muro(0,0,z,Vector2(0,1)),3.8,7.4,2.9,2.3,.6,1.2,K[0]); ghiera(g,muro(0,0,z,Vector2(0,1)),2.9,2.3,.6,.15,C[0],.62)
	sc(g,-5.1,5.1,7.3,7.7,3660.7,3669.9,C[1]); for i in 7: for z in [3661,3669.6]: sc(g,-4.9+i*1.55,-4.1+i*1.55,7.7,8.5,z-.3,z+.3,caso(K))
	var F:=muro(0,7.7,3669.2,Vector2(0,1)); arco(g,F*Transform3D(Basis(),Vector3(-1.1,0,0)),2.2,3.2,1.1,1.2,.5,.6,K[2]); arco(g,F*Transform3D(Basis(),Vector3(1.1,0,0)),2.2,3.2,1.1,1.2,.5,.6,K[0]); st(g,F,0,3.5,0,3.0,.8,.6,K[1]); st(g,F,0,4.3,0,1.4,.8,.6,K[1]); P("legno",0,3669).cono(F*Transform3D(Basis(),Vector3(-1.1,1.0,0)),.38,.12,.6,FE,8)
	lanterna(Vector3(-2.0,3.0,3669.7),Vector3(0,0,1)); lanterna(Vector3(2.0,3.0,3661.0),Vector3(0,0,-1))
	mu(-33,-5.2,3661.4,3662.6,4.6,0,.45); mu(5.2,15.4,3661.4,3662.6,4.6,0,.45); mu(-33.4,-32.2,3646.6,3662.4,4.4,0,.5); mu(-33.4,-32.2,3604,3641,4.4,0,.5); mu(-33,-5.6,3603.4,3604.6,4.6,0,.4); mu(5.6,31,3603.4,3604.6,4.6,0,.5); mu(30,31.2,3604,3664,4.4,0,.5) # la cinta
func aia():
	var g:=P("mondo",-19,3719); for i in 26: var a:=TAU*i/26; var p:=Vector2(-19+cos(a)*9.2,3719+sin(a)*9.2); if ds(p.x,p.y)>.6: g.scatola(Transform3D(Basis(Vector3.UP,-a),Vector3(p.x,.16,p.y)),Vector3(.7,.18,1.9),caso(C))
	for q in [[-29.5,3724.6,1.7],[-21,3731.6,2.0],[-29.8,3713,1.4]]: # i pagliai, rosicchiati
		var h:=Geo.new(false,int(q[2]*10)); h.varia=.12; tondo(P("sfondo",q[0],q[1]),q[0],q[1],-.3,q[2]*1.3,q[2],q[2]*1.05,col(0xc9a552),11,.1); P("sfondo",q[0],q[1]).cono(Transform3D(Basis(),Vector3(q[0],q[2]*1.3,q[1])),q[2]*1.15,.1,q[2]*1.2,col(0xb8924a),11); trave(P("legno",q[0],q[1]),Vector3(q[0],q[2]*2,q[1]),Vector3(q[0],q[2]*2.9,q[1]),.06,LEG[1]); occupa(q[0],q[1],q[2]+.3)
	carretto(-12.6,.1,3722.4,2.2); occupa(-12.6,3722.4,1.6)
func cappella(): # Sant'Elia sul colle: una stanza, una campana, la porta aperta sul mare
	var y:=8.0; var g:=P("mondo",31.6,3754.5); var CAL:=col(0xf0ebdf); sc(g,28.7,34.5,y-2,y+4.0,3751.5,3757.5,CAL); sc(g,28.4,34.8,y+4.0,y+4.25,3751.2,3757.8,C[0]); g.sasso(Transform3D(Basis().scaled(Vector3(2.7,1.7,2.7)),Vector3(31.6,y+4.2,3754.5)),CAL,2,.0)
	var F:=muro(34.5,y,3754.5,Vector2(1,0)); st(g,F,0,1.15,.02,1.3,2.3,.1,LEG[0]); ghiera(g,F,1.5,2.0,.5,.14,C[0],.06); st(g,F,0,5.2,-.4,2.4,2.4,.6,CAL); st(g,F,0,5.4,-.1,.9,1.3,.1,SC); P("legno",34,3754).cono(F*Transform3D(Basis(),Vector3(0,5.2,.1)),.3,.1,.5,FE,8); trave(g,F*Vector3(0,6.4,-.4),F*Vector3(0,7.5,-.4),.06,FE); trave(g,F*Vector3(-.35,7.1,-.4),F*Vector3(.35,7.1,-.4),.05,FE)
	lanterna(F*Vector3(1.2,2.6,.02),F.basis.z); occupa_r(28.3,34.9,3751,3758)
func paese(): # Peschici sullo sperone, all'orizzonte verso il mare
	var g:=Geo.new(false,9); g.varia=.06; for i in 12: g.sasso(Transform3D(Basis.from_euler(Vector3(0,i,0)).scaled_local(Vector3(26+i%3*7,30+i%4*4,22)),Vector3(-232+i*3.0-(i%3)*12,-6,3668+i*9)),col(0xcabfa6),1,.25,i)
	for i in 70: var x:=-240.0+rng.randf()*62; var z:=3676.0+rng.randf()*88; var h:=5+rng.randf()*6; g.scatola(Transform3D(Basis(),Vector3(x,24+h/2-absf(z-3720)*.12,z)),Vector3(5+rng.randf()*4,h+10,5+rng.randf()*4),caso([col(0xf2ede2),col(0xe6dfd0),col(0xf6f2ea)]))
	g.scatola(Transform3D(Basis(),Vector3(-214,32,3772)),Vector3(20,16,12),col(0xcdbf9f)); posa(g,"paese",mat_di.mondo,false)
func _init():
	var t0:=Time.get_ticks_msec(); comincia("calena",-52.0,3596.0,540,1010); forme(); griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	K=[col(0xc4b99e),col(0xb6ab90),col(0xd0c6ae),col(0xa89d82)]; C=[col(0xe2d9c2),col(0xd3c9b0)]
	mat_di.roccia=mat("terra","roccia_calena",{grana=load("res://risorse/grana.tres"),rilievo=load("res://risorse/rilievo.tres"),mare=-3.4,scala=.3,forza=.9})
	chiesa_vecchia(); chiostro(); chiesa_nuova(); dormitorio(); porta_grande(); aia(); cappella()
	for q in UL: ulivo(q[0],qs(q[0],q[1]),q[1],q[2],.55)
	for s in [-1,1]: mu(s*2.05-.35,s*2.05+.35,3633.0,3635.0,2.6,0,.2) # le spallette della scala fra le due chiese
	mu(13.4,15.6,3645.7,3646.6,4.6,0,.2); mu(13.4,15.6,3649.4,3650.3,4.6,0,.2) # il passaggio fra chiostro e chiesa nuova
	var ka:=col(0xc4b99e); uscita(-4,3792.2,Vector2(0,1),4.8,"Vieste",1.1,ka,col(0x6e3a26),1.8); uscita(47,3781.8,Vector2(0,1),3.4,"Foresta Umbra",9.6,ka,col(0x6e3a26),1.8)
	ripari(); pavimenti(); terreno(-124,112,3560,3856,1.8,mat_di.roccia,colore_suolo); prosegui(); paese()
	for i in 210: # gli uliveti attorno
		var x:=rng.randf_range(-92,106); var z:=rng.randf_range(3566,3850); var d:float=fuori(x,z)[0]
		if d<3.4 or su_uscita(x,z,2.4) or dentro_mura(x,z) or absf(x)<34 and z<3664 and z>3600: continue
		var y:=_qt(x,z,1.6); if y<-2.6: continue
		if i%6==0: fico_d_india(x,y,z,rng.randf_range(.8,1.3))
		else: ulivo(x,y,z,rng.randf_range(1.0,1.6),.5,i)
	prato(-90,100,3570,3846,30000,func(x,z): var d:=ds(x,z); return [] if su_uscita(x,z,.1) or not fuori_mappa(x,z) and (occ[_i(x,z)] or d>-.5 and TI[_i(x,z)]!=TERRA) or scoperto(x,z) or absf(x)<5.6 and z>3603 and z<3636 or d>.0 and rng.randf()<.5 else [.85,qs(x,z)+.02 if d>-.3 else _qt(x,z,1.6)],.14)
	fronde(2.6); focare([[20,8.6,0,3656.2]],[]); mare(-60,3710,420,-3.4); finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
