extends "costruttore.gd"
# Costruisce il Salento: Otranto, la cava rossa, Leuca. Scrive scene/zone/salento.tscn, dati/griglia_salento.bin e risorse/zone/salento_*.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_salento.gd [-- griglia]
# Pianta da Google Maps, accorciata: Porta Terra, Largo Porta Alfonsina, corso Garibaldi che gira attorno alla cattedrale, via dei Bastioni sul mare,
# castello col fossato, torri a ovest; poi la cava di bauxite; poi il porto di Leuca, la scalinata con la cascata, il santuario, il faro. Il sud e' +z, l'est e' +x.
var K:=[]; var C:=[]; var RO:Material; const DZ:=-70.0 # la cattedrale col mosaico viene dal mondo di prima, spostata
const CAVA:=Vector2(-14,1112)
func forme():
	var t:={suolo=TERRA}; var r:={suolo=ROCCIA}
	# Porta Terra
	di(0,921,7,0); via(0,926,0,940,5,0,.4); di(0,947,9.5,.4)
	# via Basilica e piazza
	via(-3,953,-6.5,966,4.4,.4,1.23,{passi=6}); via(-6.5,965.5,-3,976,4.6,1.23); di(0,979,9.4,1.23); VE.append(["res://strumenti/origine/griglia_salento.bin",{x0=-17,z0=996,w=171,h=1181},-8.0,8.0,1056.2,1106.4,DZ])
	# corso Garibaldi
	strada([[6,951,.4],[14.5,963,.9],[18,985,1.6],[16.5,1006,2.0],[19,1013,2.0]],4.4); via(7,980,17,985,3.4,1.23,1.6); di(20,1016,7,2.0); strada([[20,1021,2.0],[19,1036,1.7]],4.4)
	# via dei Bastioni
	via(8,944,15,942.5,4.4,.4,.8); via(14.8,942.5,24,943,4.2,.8,3.0,{passi=13}); di(29,945,6.4,3.0); strada([[31,949,3.0],[35,968,3.2],[36,988,3.4]],5.2); di(36.5,990,5.6,3.4); strada([[36,993,3.4],[34,1016,3.3],[31,1036,3.0]],5.2)
	via(26,1016,33,1016,3.2,2.0,3.3,{passi=8}); via(20.5,985,34,989,2.6,1.6,3.4,{passi=11})
	# dietro l'abside, piazza Castello, ponte e cortile
	di(0,1042,7.4,1.23); via(5,1042,14,1043,4,1.23,1.7); di(20,1043,8,1.7); via(31,1036,26.4,1039.8,4,3.0,1.7,{passi=8})
	via(21,1050,21,1061,3.6,1.7); re(12,32,1061,1080,1.7)
	# il fossato: scala dal cortile, giro a ovest sotto le torri, cancello su Porta Terra
	via(12,1072,3.1,1070.4,3.6,1.7,-2.0,{passi=22}); di(-1,1069.6,4.2,-2,t); strada([[-1,1069.6,-2],[-13,1060,-2],[-19,1040,-2],[-20.5,1000,-2],[-18,962,-2],[-15,938,-1.4],[-10,927,-.3]],5.2,t); via(-10.5,927.4,-7.5,924.4,4.6,-.3,-.1,{suolo=TERRA,porta=8}); via(-8,925,-4,923,4.4,-.1,0)
	# strada della cava: giu' nella conca, o sul ciglio
	strada([[-2,1072,-2],[-6,1086,-4],[-9,1093.1,-6]],5.4,t); di(CAVA.x,CAVA.y,19.5,-6,t); buco_t(CAVA.x-1.5,CAVA.y+.5,8.6)
	strada([[-4.3,1080,-3.1],[1.5,1081.5,-3.0],[8,1088,-.4],[12.5,1104,.6],[11,1122,.6],[5,1134,-2.0]],4.4,r)
	via(-1.8,1123.6,.3,1132.8,5,-6,-2.0,t); di(1,1138,5.5,-2.0,t); via(1,1141,0,1150,5.4,-2,-3,t)
	# Leuca: porto, due rampe ai lati della cascata, piazza del santuario
	re(-13,14,1149,1160,-3); re(-10.5,10.5,1170,1173.5,.9); re(-15,15,1184,1195,6.4); re(8,15.6,1194,1199.4,6.4)
	for s in [-8.5,8.5]: via(s,1160,s,1170,4.0,-3,.9,{passi=22}); via(s,1173.5,s,1184,4.0,.9,6.4,{passi=30})
	via(0,1194.6,0,1199.6,6.4,6.4,9.6,{passi=17}); re(-3.2,3.2,1197.4,1199.2,8.19,9.34,0,{porta=5,suolo=NIENTE}); di(0,1213,13.6,9.6)
	# punta Meliso: scogli bassi sul mare e una salita nella roccia
	strada([[13,1154,-3],[22,1157,-4.4],[31,1168,-5.0],[33,1184,-4.6],[30,1195,-.7],[22,1198.6,3.4],[15.2,1197.4,6.4]],4.2,r); di(32,1176,5,-5,r)
	buco_t(17.5,1066,1.1); buco_t(30.6,1068.6,1.3) # cio' che ingombra: pozzi, colonna, cascata
	buco_t(20,1043,1.1); buco(-6.3,6.3,1161,1183.6)
func colore_gradino()->Color: return caso(C)
func colore_roccia(p:Vector3,n:Vector3)->Color:
	var k:=col(0xb7ab8c).lerp(col(0xc9bfa2),clampf(no.get_noise_2d(p.x*5,p.z*5+p.y*4)+.5,0,1))
	if _cava(p.x,p.z)<27.0 or p.x<16 and p.z>1080 and p.z<1147: k=k.lerp(caso([col(0xa8432a),col(0x8f3520),col(0xba5434)]),.92 if n.y>.5 or fposmod(p.y,1.3)<.7 else .75)
	elif n.y>.86 and p.y>-3.2 and p.z<1147: k=col(0x6d6a3e).lerp(col(0x8a4a30),clampf(no.get_noise_2d(p.x*2,p.z*2)*1.4+.5,0,1))
	return k
func _cava(x:float,z:float)->float: return Vector2(x-CAVA.x,z-CAVA.y).length()
func costa(z:float)->float: # x oltre cui c'e' il mare
	return lerpf(lerpf(42.0,30.0,smoothstep(1048,1085,z)),36.0,smoothstep(1140,1165,z)) if z<1200 else lerpf(36.0,17.0,smoothstep(1200,1222,z))
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var d:float=f[0]; var h:float=f[1]-.12+no.get_noise_2d(x*1.6,z*1.6)*1.1*smoothstep(1,8,d)
	h=lerpf(h,maxf(-.2,h),smoothstep(3,12,d)) if z<1080 else h
	var c:=_cava(x,z)
	if c<40: var g:=smoothstep(19.6,27.5,c); var q:=lerpf(-6.3,1.2+no.get_noise_2d(x*2,z*2),g); q=floorf(q/1.3)*1.3+minf(1.3,fposmod(q,1.3)*3.2); h=lerpf(q,h,smoothstep(27,38,c)) if d>1.6 or c<19.4 else minf(h,maxf(q,f[1]-.12))
	if Vector2(x-CAVA.x+1.5,z-CAVA.y-.5).length()<10.0: h=-6.3-3.4*smoothstep(8.9,5.0,Vector2(x-CAVA.x+1.5,z-CAVA.y-.5).length())
	# il mare: a est, a sud e, da Leuca, anche a ovest
	var m:=smoothstep(costa(z)-1.5,costa(z)+4.5,x); m=maxf(m,smoothstep(1226,1246,z)); m=maxf(m,smoothstep(-17,-24,x)*smoothstep(1150,1164,z)); m=maxf(m,smoothstep(-13.5,-16.5,x)*smoothstep(1146,1149,z)*smoothstep(1184,1176,z))
	return lerpf(h,-11.0+no.get_noise_2d(x*3,z*3)*2.5,m)
func scoperto(x:float,z:float)->bool: return absf(x)<7.5 and z>988 and z<1034.5 or absf(x)<6.2 and z>1160.5 and z<1183.5
func riparo(x:float,z:float,y:float)->Dictionary:
	var c:=_cava(x,z)
	if absf(x)<8.6 and z>985.5 and z<1037.2: return {} # la cattedrale ha i suoi muri
	if Vector2(x-CAVA.x+1.5,z-CAVA.y-.5).length()<9.6: return {}
	if x<17 and z>1078 and z<1147 or c<24: return {tipo="sassi",h=.8,k=[col(0xa8432a),col(0x8f3520),col(0xba5434),col(0x7a3020)],dove="roccia"}
	if z>1152 and x>14.5 or z>1190 and x>15: return {tipo="sassi",h=.75,k=[col(0xc4b899),col(0xb0a488),col(0xd0c6aa)],dove="roccia"}
	if x>22 and z<1050 and x>costa(z)-14 or x>24 and z<956: return {tipo="merli",h=1.05,k=K}
	if z>1200: return {h=.9,k=K,s=.6}
	if x<-6 and z>936 and z<1074: return {tipo="secco",h=.8,k=[col(0xc9b68c),col(0xb8a67e)]}
	return {h=.95,k=K}
# ---- luoghi ----
func torre(x:float,z:float,y:float,r:float,h:float): # torri tonde delle mura, a scarpa, col toro e i merli
	var g:=P("mondo",x,z); tondo(g,x,z,y-3,y+h*.45,r*1.22,r,K[0],16); tondo(g,x,z,y+h*.45,y+h*.45+.35,r+.22,r+.22,C[0],16); tondo(g,x,z,y+h*.45+.35,y+h,r,r*.98,K[1],16); tondo(g,x,z,y+h,y+h+.4,r+.35,r+.35,C[1],16); occupa(x,z,r*1.2)
	for i in 14: var a:=TAU*i/14; if i%5!=3: g.scatola(Transform3D(Basis(Vector3.UP,a),Vector3(x+sin(a)*(r+.05),y+h+.9,z+cos(a)*(r+.05))),Vector3(r*.26,1.0,.5),caso(K))
	for i in 5: var a:=i*1.31+x; g.scatola(Transform3D(Basis(Vector3.UP,a),Vector3(x+sin(a)*r,y+h*.72,z+cos(a)*r)),Vector3(.3,1.1,.2),SC)
func porta_terra():
	var g:=P("mondo",0,932); var T:=muro(0,0,931.5,Vector2(0,-1)); arco(g,T,9,8.2,4.2,3.0,.5,3.4,K[0]); ghiera(g,T,4.4,3.0,.5,.2,C[0],1.72); st(g,T,0,8.4,0,9.4,.4,3.8,C[1]); st(g,T,0,6.6,1.75,1.5,1.7,.16,C[0]); st(g,T,0,6.6,1.84,1.1,1.3,.08,caso(TINTE))
	for i in 6: st(g,T,-3.75+i*1.5,9.1,1.2,.9,1.1,.7,caso(K))
	torre(-6.6,932.5,0,2.9,9.0); torre(6.6,932.5,0,2.9,9.0); occupa_r(-5,-2.7,929,934.5); occupa_r(2.7,5,929,934.5); fiaccola(Vector3(-2.75,3,929.7),Vector3(0,0,-1)); fiaccola(Vector3(2.75,3,929.7),Vector3(0,0,-1))
	# Torre Alfonsina, in fondo al largo
	var g2:=P("mondo",0,958); var A:=muro(3.4,.4,957.6,Vector2(0,-1)); arco(g2,A,3.6,6.0,2.2,2.4,.5,1.2,K[1]); occupa_r(1.8,5.2,957,962)
func mura(): # la cortina a ovest, sopra il fossato
	var Pn:=[[-14.6,944],[-15.2,962],[-17.0,1000],[-15.6,1036],[-10,1054],[-1,1062.5]]
	for i in Pn.size()-1:
		var a:=Vector2(Pn[i][0],Pn[i][1]); var b:=Vector2(Pn[i+1][0],Pn[i+1][1]); var n:=int((b-a).length()/2.0)
		for j in n:
			var p:=a.lerp(b,(j+.5)/n); var d:=(b-a).normalized(); if ds(p.x,p.y)>-.7: p-=gradiente(p.x,p.y)*(.9+ds(p.x,p.y)+.2)
			var T:=muro(p.x,-2,p.y,-d.orthogonal() if d.orthogonal().x>0 else d.orthogonal()); var g:=P("mondo",p.x,p.y); st(g,T,0,2.0,0,2.12,9.0,1.5,caso(K)); st(g,T,0,3.4,.8,2.12,.3,.25,C[0]); if j%2: st(g,T,0,7.0,.3,1.2,1.1,.6,caso(K))
			occupa(p.x,p.y,.9)
	torre(-14.2,957,-2,3.0,9.5); torre(-14.6,1003,-2,3.6,10.5); torre(-12.0,1045.5,-2,3.8,10.5)
func cattedrale(): # l'interno e' quello di prima; fuori si completa: fianchi, tetto rosso, campanile
	vecchio("salento",func(p): return absf(p.x)<8.9 and p.z>1055.9 and p.z<1106.0 and p.y>.95 or absf(p.x)<11 and p.z>1057 and p.z<1062 and p.y>1.3,DZ)
	for b in MD.piani:
		if b.tex!="t1": continue
		var pm:=PlaneMesh.new(); pm.size=Vector2(b.b[3]-b.b[0],b.b[5]-b.b[2]); var mi:=MeshInstance3D.new(); mi.mesh=pm; mi.position=Vector3(0,b.b[1],(b.b[2]+b.b[5])/2+DZ); mi.rotation.y=PI; mi.material_override=load("res://materiali/suolo_mosaico.tres"); nodo(R,mi,"Mosaico")
	for l in MD.luci: if absf(l[0])<9 and l[2]>1058 and l[2]<1104: lume(Vector3(l[0],l[1],l[2]+DZ),9.0,2.4)
	var g:=P("mondo",10,1010)
	for s in [-1,1]: # contrafforti e finestrelle fuori
		for i in 7: var z:=993.0+i*6.2; sc(g,s*8.6-.45,s*8.6+.45,-1,8.6,z-.5,z+.5,C[i%2])
	occupa_r(-9.4,9.4,987,1036); var c:=P("mondo",-13,984); sc(c,-14.6,-10.2,0,15,982,986.4,K[0]); sc(c,-14.9,-9.9,15,15.4,981.7,986.7,C[0]) # campanile, basso e largo
	for q in [[-12.4,981.95,Vector2(0,-1)],[-10.15,984.2,Vector2(1,0)]]:
		for h in [7.0,11.6]: var T:=muro(q[0],h,q[1],q[2]); st(c,T,0,1.1,0,1.3,2.2,.1,SC); ghiera(c,T,1.5,1.5,.5,.12,C[0],.05); st(c,T,0,1.0,.08,.12,2.0,.12,C[1])
	occupa_r(-14.8,-10,981.8,986.6); tondo(c,-12.4,984.2,15.4,17.2,1.7,1.5,K[1],8); tondo(c,-12.4,984.2,17.2,18.6,1.7,.1,col(0xa8523a),8)
	pozzo(-6.2,1.23,1044.5)
func san_pietro(): # chiesetta bizantina: cubo, tamburo, cupola
	var g:=P("mondo",24,1028); var x:=26.2; var z:=1026.4; sc(g,x-3.4,x+3.4,0,8.0,z-3.4,z+3.4,K[2]); tondo(g,x,z,8,10.4,1.9,1.9,K[0],12); tondo(g,x,z,10.4,10.6,2.15,2.15,C[0],12); g.tubo([[Vector3(x,10.6,z),Vector3(0,0,2.0),Vector3(2.0,0,0),col(0xb06a4a)],[Vector3(x,11.6,z),Vector3(0,0,1.5),Vector3(1.5,0,0),col(0xa86244)],[Vector3(x,12.2,z),Vector3(0,0,.2),Vector3(.2,0,0),col(0xa86244)]],12)
	for s in [Vector2(-1,0),Vector2(0,-1)]: var T:=muro(x+s.x*3.42,2,z+s.y*3.42,s); st(g,T,0,1.2,0,1.2,2.4,.1,TINTE[2]); ghiera(g,T,1.5,2.2,.5,.13,C[0],.05); tondo(g,0,0,0,0,0,0,C[0]) if false else null; st(g,T,0,5.3,.0,.45,1.3,.12,SC)
	occupa_r(x-3.6,x+3.6,z-3.6,z+3.6); lanterna(Vector3(x-3.42,4.6,z-1.4),Vector3(-1,0,0))
func castello(): # cortile, torri tonde agli angoli, lancia a punta verso il mare
	var y:=1.7; var g:=P("mondo",22,1070); var h:=7.5
	var mu:=func(x0,x1,z0,z1): sc(g,x0,x1,-5,y+h,z0,z1,caso(K)); sc(g,x0-.12,x1+.12,y+h,y+h+.3,z0-.12,z1+.12,C[0]); occupa_r(x0,x1,z0,z1)
	mu.call(10.2,18.6,1058.9,1060.5); mu.call(23.4,33.8,1058.9,1060.5); mu.call(32.5,34.1,1058.9,1082); mu.call(10.2,34,1080.6,1082.2); mu.call(9.9,11.5,1058.9,1069.6); mu.call(9.9,11.5,1074.4,1082)
	arco(g,muro(21,y,1059.7,Vector2(0,-1)),4.9,h,3.2,2.8,.5,1.6,K[1]); ghiera(g,muro(21,y,1059.7,Vector2(0,-1)),3.4,2.8,.5,.18,C[0],.85); arco(g,muro(10.7,y,1072,Vector2(-1,0)),4.9,h,3.2,2.8,.5,1.6,K[1])
	st(g,muro(21,y,1058.8,Vector2(0,-1)),0,6.0,0,1.8,1.6,.2,C[0]); st(g,muro(21,y,1058.7,Vector2(0,-1)),0,6.0,.05,.9,1.1,.12,col(0x8a2f22)) # lo stemma sopra il ponte
	torre(9.0,1058.4,-2,3.4,13.5); torre(35.0,1058.4,-2,3.6,13.5); torre(35.2,1083,-2,3.8,13.5); torre(8.6,1083.4,-2,3.4,12.5)
	for i in 5: var T:=muro(32.45,y,1064.0+i*3.4,Vector2(-1,0)); ghiera(g,T,2.4,2.4,.5,.14,C[1],.05); st(g,T,0,1.5,-.02,2.0,3.0,.1,SC)
	for s in [-1,1]: sc(g,21+s*2.1-.22,21+s*2.1+.22,-2,y+.95,1050.5,1058.8,C[s%2]) # spallette del ponte
	fiaccola(Vector3(18.4,y+3,1058.85),Vector3(0,0,-1)); fiaccola(Vector3(23.7,y+3,1058.85),Vector3(0,0,-1)); fiaccola(Vector3(32.4,y+3.2,1072.5),Vector3(-1,0,0)); fiaccola(Vector3(11.55,y+3,1069),Vector3(1,0,0))
	for i in 5: var T:=muro(14.5+i*3.7,y,1080.55,Vector2(0,-1)); ghiera(g,T,2.4,2.4,.5,.14,C[1],.05); st(g,T,0,1.5,-.02,2.0,3.0,.1,SC)
	for x in [16.4,27.5]: var t:=P("tela",x,1080); quad(t,Vector3(x+.8,y+6.6,1080.4),Vector3(x-.8,y+6.6,1080.4),Vector3(x-.8,y+3.4,1080.4),Vector3(x+.8,y+3.4,1080.4),col(0x9a2a22)); quad(t,Vector3(x+.2,y+6.2,1080.36),Vector3(x-.2,y+6.2,1080.36),Vector3(x-.2,y+3.8,1080.36),Vector3(x+.2,y+3.8,1080.36),col(0xe0b040))
	carretto(30.6,y,1068.6,4.4); occupa(30.6,1068.6,1.2); pozzo(17.5,y,1066)
	for q in [[27,1066,4],[15.5,1077,3]]: # le palle di granito del 1480
		for i in 10: var a:=i*2.4; var li:=0 if i<6 else 1 if i<9 else 2; g.sasso(Transform3D(Basis().scaled(Vector3.ONE*.27),Vector3(q[0]+cos(a)*(.5-.22*li),y+.25+li*.42,q[1]+sin(a)*(.5-.22*li))),col(0x8d8a86),1,.02,i)
		occupa(q[0],q[1],.8)
func pilastri(x:float,z:float,l:float,v:Vector2): # ai lati di un cancello
	var T:=muro(x,qs(x,z),z,v); var g:=P("mondo",x,z)
	for s in [-1,1]: st(g,T,s*(l/2+.45),1.0,0,.9,4.6,.9,K[0]); st(g,T,s*(l/2+.45),3.4,0,1.1,.25,1.1,C[0]); var p:=T*Vector3(s*(l/2+.45),0,0); occupa(p.x,p.z,.7)
func cannone(x:float,y:float,z:float,giro:float):
	var g:=P("mondo",x,z); var T:=Transform3D(Basis(Vector3.UP,giro),Vector3(x,y,z)); var B:=T*Transform3D(Basis(Vector3.RIGHT,PI/2-.08),Vector3(0,.75,-.7)); g.cono(B,.24,.15,2.0,FE,10); g.cono(B*Transform3D(Basis(),Vector3(0,1.9,0)),.2,.2,.14,FE,10); st(g,T,0,.45,-.1,.5,.4,1.5,LEG[0])
	for s in [-1,1]: g.cono(T*Transform3D(Basis(Vector3.BACK,PI/2),Vector3(s*.38+.06,.32,.3)),.32,.32,.12,LEG[1],10)
func otranto():
	porta_terra(); pilastri(-9,925.9,4.6,Vector2(1,-1).normalized()); mura(); cattedrale(); san_pietro(); castello()
	for q in [[33.6,946,-1.5],[39.4,986.5,-1.6],[39.9,992.5,-1.5],[36.0,1012,-1.5]]: cannone(q[0],qs(q[0]-1.5,q[1]),q[1],q[2]+PI)
	barca(-4.6,.1,918.8,-.445,TINTE[0],1.0,.1); for q in [[4.6,918],[5.2,918.8],[3.9,925.3],[-5.5,944],[7.6,953.5]]: anfora(q[0],qs(q[0],q[1]),q[1],.95)
	pozzo(20,1.7,1043); carretto(-5.6,.4,950.4,.5)
	var vu:=func(x,z,y):
		if z<936 or z>1056 or x>28 or x>30 and z<1050: return []
		if x<-13 or x<-9 and y<0: return []
		if absf(x)<9.6 and z>984 and z<1037.5: return []
		return [5.2,9.6]
	schiera(vu,func(T,w,h,d): casa_piana(T,w,h,d,K,C))
	for z in [963,974,996,1009]: # panni tra le case del corso
		var x:=lerpf(14.5,18.0,smoothstep(963,985,z)); var y:=qs(x,z)+5.2; panni(Vector3(x-3.4,y,z-.6),Vector3(x+3.4,y+.5,z+.9))
	panni(Vector3(-8.6,6.0,961),Vector3(-2.0,6.4,962.5))
	for i in 46: # il resto della citta' fra le vie
		var x:=rng.randf_range(-9,30); var z:=rng.randf_range(950,1040); var T:=muro(x,fuori(x,z)[1],z,[Vector2(0,1),Vector2(0,-1),Vector2(1,0),Vector2(-1,0)][rng.randi()%4]); if absf(x)<10 and z>984 and z<1037: continue
		if libera(T,5.4,5.4): segna(T,5.4,5.4); casa_piana(T,5.4,rng.randf_range(4.5,8.5),5.4,K,C)
func cava():
	var a:=CAVA+Vector2(-1.5,.5); var mm:=mat("mare","mare_cava",{onde=load("res://risorse/onde.tres"),grana=load("res://risorse/grana.tres"),riva=Vector2(-1e4,-1e4),fondo_a=Vector3(.01,.16,.10),fondo_b=Vector3(.10,.42,.24)}); var pm:=PlaneMesh.new(); pm.size=Vector2(21,21); var mi:=MeshInstance3D.new(); mi.mesh=pm; mi.position=Vector3(a.x,-6.75,a.y); mi.material_override=mm; mi.cast_shadow=0; nodo(R,mi,"Lago")
	# rimasti dalla cava: binario, vagonetti, argano
	var g:=P("legno",-20,1100); var pr:=[]
	for i in 13: var u:=PI*.55+i*.13; pr.append(Vector3(CAVA.x+cos(u)*17.2,-5.93,CAVA.y-sin(u)*17.2))
	for i in 12:
		var d:Vector3=(pr[i+1]-pr[i]).normalized(); var l:=d.cross(Vector3.UP)*.5; trave(g,pr[i]+l,pr[i+1]+l,.05,col(0x5a3326),4); trave(g,pr[i]-l,pr[i+1]-l,.05,col(0x5a3326),4); trave(g,pr[i]-l*1.5-Vector3.UP*.06,pr[i]+l*1.5-Vector3.UP*.06,.07,LEG[0],4)
	for i in [3,8]:
		var T:=muro(pr[i].x,-5.9,pr[i].z,Vector2((pr[i+1]-pr[i]).x,(pr[i+1]-pr[i]).z).normalized()); st(g,T,0,.75,0,1.2,.8,1.7,col(0x6a3a2a)); st(P("roccia",pr[i].x,pr[i].z),T,0,1.2,0,1.0,.3,1.5,col(0xb04a2c)); for s in [-.5,.5]: for t in [-.5,.5]: g.cono(T*Transform3D(Basis(Vector3.BACK,PI/2),Vector3(s+.06,.2,t)),.2,.2,.1,FE,8)
	var ax:=9.2; var az:=1113.0; for s in [-1,1]: trave(g,Vector3(ax-1.2,.4,az+s*1.4),Vector3(ax-1.6,6.4,az),.12,LEG[1]); trave(g,Vector3(ax+1.6,.4,az+s*1.2),Vector3(ax-1.6,6.4,az),.12,LEG[1])
	trave(g,Vector3(ax-1.6,6.3,az),Vector3(ax-6.0,5.4,az),.1,LEG[1]); trave(g,Vector3(ax-5.9,5.4,az),Vector3(ax-5.9,-2.0,az),.02,FE,3); lume(Vector3(a.x,-5.6,a.y),15,1.6,Color(.3,1,.6)); fico_d_india(4.5,-1.3,1092,1.1)
	for q in [[-27,1098],[-31,1118],[-5,1129.5],[14.6,1112],[2.6,1128]]: fico_d_india(q[0],_qt(q[0],q[1],1.0),q[1],1.15)
func leuca():
	var g:=P("mondo",0,1172); var F:=StandardMaterial3D.new(); F.vertex_color_use_as_albedo=true; F.roughness=.12; F.metallic_specular=.8; F.cull_mode=2; F.emission_enabled=true; F.emission=Color(.03,.09,.11); ResourceSaver.save(F,"res://materiali/acqua.tres"); mat_di.acqua=load("res://materiali/acqua.tres")
	# la cascata dell'acquedotto: vasche a gradoni fra le due rampe. L'acqua e' ferma anche lei
	for i in 8:
		var z:=1162.0+i*2.7; var y:=-2.4+i*1.12; sc(g,-6.0,6.0,-5,y,z,z+2.9,K[i%3]); sc(g,-6.0,6.0,y,y+.22,z,z+.35,C[0]); var ac:=P("acqua",0,z); sc(ac,-5.6,5.6,y-.02,y+.1,z+.36,z+2.9,col(0x4f9aa8))
		for j in 15: # veli d'acqua fermi a mezz'aria
				var x:=-5.0+j*.71+rng.randf_range(-.15,.15); var w:=rng.randf_range(.5,.9); quad(ac,Vector3(x-w/2,y+.13,z+.1),Vector3(x+w/2,y+.13,z+.1),Vector3(x+w*.2,y-1.05,z-.16),Vector3(x-w*.24,y-1.05,z-.16),col([0xbfe6ea,0x9fd4dc,0xe2f6f6][j%3])); if j%2: ac.sasso(Transform3D(Basis().scaled(Vector3.ONE*rng.randf_range(.03,.07)),Vector3(x+.3,y-rng.randf_range(.1,.9),z-.3)),col(0xe8fbff),0,0)
	for s in [-1,1]:
		for i in 9: var z:=1160.0+i*2.75; var y:=qs(s*7.0,z+1.4); sc(g,s*6.35-.3,s*6.35+.3,-5,y+1.0,z,z+2.75,K[1]); sc(g,s*6.35-.4,s*6.35+.4,y+1.0,y+1.16,z,z+2.75,C[0])
	# la colonna romana al porto, le barche, il muraglione
	tondo(g,0,1156,-3,-2.2,1.5,1.4,C[0],8); tondo(g,0,1156,-2.2,-1.6,1.0,1.0,C[1],8); tondo(g,0,1156,-1.6,8.0,.52,.44,col(0xd9d0bc),14); tondo(g,0,1156,8.0,8.7,.5,.85,C[0],8); g.sasso(Transform3D(Basis().scaled(Vector3(.5,.65,.5)),Vector3(0,9.3,1156)),FE,1,.25,3)
	barca(-10,-2.9,1156.5,.4,TINTE[2],1.05,.1); barca(10.6,-2.9,1151.4,1.9,TINTE[0],1.0,-.12); for q in [[-11.8,1151],[-11,1150.4],[11.8,1158.6]]: anfora(q[0],-3,q[1],1.0)
	# santuario de finibus terrae: facciata bassa e larga, il portico
	var T:=muro(15.4,6.4,1189.5,Vector2(-1,0)); st(g,T,0,3.2,-4,12.6,12.4,8,K[2]); st(g,T,0,9.5,-4,13.0,.4,8.4,C[0]); st(g,T,0,10.3,-.3,7.0,1.4,.6,K[2]); st(g,T,0,11.4,-.3,3.6,.9,.6,K[2]); for s in [-1,1]: st(g,T,s*5.4,4.7,.1,.6,9.4,.4,C[1]); st(g,T,s*2.4,4.7,.1,.5,9.4,.35,C[1])
	st(g,T,0,1.6,.05,1.9,3.2,.14,TINTE[3]); ghiera(g,T,2.3,3.0,.5,.18,C[0],.1); rosone(g,T,6.9,.95,C[0],10); occupa_r(15.2,24,1183,1196); trave(g,T*Vector3(0,11.8,-.3),T*Vector3(0,13.4,-.3),.07,FE); trave(g,T*Vector3(-.5,12.9,-.3),T*Vector3(.5,12.9,-.3),.07,FE)
	var T2:=muro(-15.4,6.4,1189.5,Vector2(1,0)); casa_piana(T2,10,5.6,6,K,C); occupa_r(-22,-15.2,1184,1195); lanterna(Vector3(-15.3,9.2,1186.2),Vector3(1,0,0)); lanterna(Vector3(15.3,9.4,1185.4),Vector3(-1,0,0))
	# il faro: ottagono bianco, 47 metri
	var bi:=col(0xf0ebe0); var fa:=P("sfondo",0,1240); tondo(fa,0,1239,2,11.6,3.8,3.6,bi,8); for i in 6: tondo(fa,0,1239,11.6+i*3.7,15.3+i*3.7,2.5-i*.13,2.37-i*.13,bi if i%2 else col(0xe4dccb),8); if i%2==0: st(fa,muro(0,13+i*3.7,1239-2.32+i*.12,Vector2(0,-1)),0,0,0,.5,1.1,.1,SC)
	tondo(fa,0,1239,33.8,34.3,2.5,2.5,C[0],8); tondo(P("luce",0,1239),0,1239,34.4,36.2,1.0,1.0,col(0xffd27a),8); tondo(fa,0,1239,36.2,37.6,1.4,.1,col(0x4a5a5a),8); lume(Vector3(0,35.2,1236),30,3.0,Color(1,.85,.5))
	for s in [0,1]: var cy:=CylinderMesh.new(); cy.cap_top=false; cy.cap_bottom=false; cy.radial_segments=20; cy.rings=0; cy.top_radius=.4; cy.bottom_radius=5; cy.height=70; var mi:=MeshInstance3D.new(); mi.mesh=cy; mi.material_override=load("res://materiali/raggio_conegeometry.tres"); mi.transform=Transform3D(Basis(Vector3.UP,PI*s+.5),Vector3(0,35.2,1239))*Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3(0,0,35)); mi.cast_shadow=0; nodo(R,mi,"Raggio%d"%s)
	var T3:=muro(17.0,9.6,1214,Vector2(-1,0)); T3.origin.y=9.4; st(P("mondo",17,1214),T3,0,2.0,-3.0,8,12,6,K[0]); st(P("mondo",17,1214),T3,0,8.1,-3,8.3,.3,6.3,C[0]); for a in [-2.4,2.4]: st(P("mondo",17,1214),T3,a,4.6,.02,.9,1.3,.1,SC)
	st(P("mondo",17,1214),T3,0,1.3,.02,1.3,2.6,.12,TINTE[1])
	# scogli di Meliso e Ristola
	for q in [[39,1204,7.0],[44,1190,4.0],[-30,1218,6.0],[-34,1206,3.6],[41,1170,2.6],[-24,1168,3.2]]:
		for i in 4: g.sasso(Transform3D(Basis.from_euler(Vector3(i,i*2+q[0],0)).scaled_local(Vector3(q[2]*.55,q[2]*(1.0-.15*i),q[2]*.55)),Vector3(q[0]+i*1.6-2,-7.0,q[1]+(i%2)*2.4)),col(0xc4b899),1,.3,i)
func _init():
	var t0:=Time.get_ticks_msec(); comincia("salento",-36.0,910.0,420,1610); forme(); griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	K=[col(0xe2cf9f),col(0xd8c290),col(0xe9d8ac),col(0xccb582)]; C=[col(0xf0e2bd),col(0xe6d5ab)]; origine()
	mat_di.roccia=mat("terra","roccia_salento",{grana=load("res://risorse/grana.tres"),rilievo=load("res://risorse/rilievo.tres"),mare=-6.4,scala=.3,forza=.9})
	otranto(); cava(); leuca(); ripari(); pavimenti(); terreno(-70,70,890,1262,1.55,mat_di.roccia,colore_roccia)
	var lo:=func(p,n): return colore_roccia(p,n)
	var q0:=func(): pass
	terreno_lontano(lo)
	for i in 60: # la macchia attorno
		var x:=rng.randf_range(-68,40); var z:=rng.randf_range(895,1225); var d:=fuori(x,z)[0] as float; var y:=quota(x,z)
		if d<2.5 or y<-4 or ds(x,z)>-1.5 or not fuori_mappa(x,z) and occ[_i(x,z)] or absf(x)<10 and z>984 and z<1040: continue
		if x<-22 and rng.randf()<.55: ulivo(x,y,z,rng.randf_range(.9,1.4),.8,i)
		elif rng.randf()<.5: fico_d_india(x,y,z,rng.randf_range(.8,1.3))
		else: chioma(Vector3(x,y+.5,z),rng.randf_range(.8,1.5),rng,Color8(96,112,70))
	prato(-66,42,892,1232,15000,func(x,z): var y:=quota(x,z); var d:=ds(x,z); return [] if y<-5.4 or d>-.75 or not fuori_mappa(x,z) and occ[_i(x,z)] or _cava(x,z)<30 or absf(x)<10 and z>984 and z<1040 or x>-14 and x<28 and z>936 and z<1050 or absf(x)<6.6 and z>1160 and z<1184 else [.75,_qt(x,z,1.6)])
	fronde(2.6); focare([[9,2.8,0.0,920.5],[16,24.5,1.7,1046.6],[10,-9.5,6.4,1189.5]],[["N3",0,11.3,1200.6,8.0]]); mare(10,1130,240,-6.4); finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
func terreno_lontano(k:Callable): # la piana a ovest e a nord
	var g:=Geo.new(false,3); g.varia=.08; var s:=24.0
	var h:=func(x,z): var m:=smoothstep(60,110,x); m=maxf(m,smoothstep(1190,1260,z)); m=maxf(m,smoothstep(-20,-60,x)*smoothstep(1150,1190,z)); return lerpf(-1.2+no.get_noise_2d(x*.3,z*.3)*7.0*smoothstep(80,260,-x),-16,m)
	for j in 40:
		for i in 34:
			var x:=-700.0+i*s; var z:=560.0+j*s; if x>=-94 and x<70 and z>=868 and z<1262: continue
			var a:=Vector3(x,h.call(x,z),z); var b:=Vector3(x+s,h.call(x+s,z),z); var c:=Vector3(x+s,h.call(x+s,z+s),z+s); var d:=Vector3(x,h.call(x,z+s),z+s); quad(g,a,b,c,d,k.call(Vector3(x,0,z),Vector3.UP))
	posa(g,"lontano",mat_di.roccia,false)
