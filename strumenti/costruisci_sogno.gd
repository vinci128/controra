extends "costruttore.gd"
# La piazza sospesa dove si gioca con lo scazzamurill, nel finale. Scrive scene/zone/sogno.tscn, dati/griglia_sogno.bin e risorse/zone/sogno_*.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_sogno.gd [-- griglia], poi --import
# Tutta inventata: e' il sogno di tutti insieme, con dentro un pezzo di ogni luogo. Attorno non c'e' terra.
const C0:=Vector3(0,0,5200); const RG:=14.5; var K:=[]; var C:=[]
func forme():
	di(0,5166,4.2,0,{suolo=CHIANCHE}); strada([[0,5168,0],[1.6,5174,.15],[-1.2,5180,.1],[0,5186.4,0]],3.0,{suolo=CHIANCHE}); via(0,5185.6,0,5187.2,3.4,0,null,{suolo=CHIANCHE,porta=18}); di(0,5200,RG,0,{suolo=CHIANCHE})
func zolla(c:Vector3,r:float,h:float,k:Color,n:=18): # la pietra che resta attaccata sotto a una cosa strappata da terra
	var L:=[]; var gi:=[[0.0,1.0],[-.14,1.02],[-.34,.8],[-.6,.5],[-.84,.22],[-1.0,.03]]
	for q in gi: L.append([c+Vector3(0,q[0]*h,0),Vector3(0,0,q[1]*r),Vector3(q[1]*r,0,0),k.darkened(.1-q[0]*.25)])
	L.reverse(); P("mondo",c.x,c.z).tubo(L,n,true,false,.07)
	for i in 7: var a:=i*2.4; var u:=rng.randf_range(.2,.75); P("mondo",c.x,c.z).sasso(Transform3D(Basis.from_euler(Vector3(i,i*2,0)).scaled_local(Vector3.ONE*r*rng.randf_range(.08,.2)),c+Vector3(cos(a)*r*(1-u*.8),-u*h,sin(a)*r*(1-u*.8))),k.darkened(.2),1,.2,i)
func orlo(): # sassi bassi sul bordo: si vede dove finisce
	for i in 54:
		var a:=i*TAU/54; var p:=C0+Vector3(sin(a),0,cos(a))*(RG+.25); if absf(p.x)<2.2 and p.z<5200: continue
		P("mondo",p.x,p.z).sasso(Transform3D(Basis.from_euler(Vector3(i,i*.7,0)).scaled_local(Vector3(.62,rng.randf_range(.22,.5),.5)),p),caso(C),1,.16,i)
	for z in range(5168,5187,2): for s in [-1,1]: var x:float=s*1.9+(.9*sin((z-5168)*.5)); if ds(x,z)<.3: P("mondo",x,z).sasso(Transform3D(Basis.from_euler(Vector3(z,s,0)).scaled_local(Vector3(.4,.25,.4)),Vector3(x,0,z)),caso(C),1,.2,z)
func inclinata(a:float,r:float,y:float,piega:float,giro:float)->Transform3D: # un posto in aria attorno alla piazza, di faccia al centro
	var p:=C0+Vector3(sin(a)*r,y,cos(a)*r); return Transform3D(Basis(Vector3.UP,a+PI+giro)*Basis(Vector3.BACK,piega)*Basis(Vector3.RIGHT,piega*.6),p)
func trullo(T:Transform3D):
	var g:=P("mondo",T.origin.x,T.origin.z); var b:=func(y,r,k): return [T*Vector3(0,y,0),T.basis.z*r,T.basis.x*r,k]
	g.tubo([b.call(-1.2,2.5,col(0xb8ab92)),b.call(0.0,2.5,col(0xeee8da)),b.call(2.2,2.35,col(0xf2ece0))],16,true,true,.02); var k0:=col(0x8d8676)
	for i in 9: g.tubo([b.call(2.15+i*.33,2.75-i*.29,k0.lightened(.05*(i%2))),b.call(2.52+i*.33,2.5-i*.29,k0.darkened(.1))],16)
	g.tubo([b.call(5.1,.2,col(0xf2ece0)),b.call(5.5,.14,col(0xf2ece0))],8); g.sasso(T*Transform3D(Basis().scaled(Vector3.ONE*.24),Vector3(0,5.7,0)),col(0xf2ece0),2,0)
	st(P("sfondo",T.origin.x,T.origin.z),T,0,.95,2.4,1.0,1.9,.16,SC); st(g,T,-.66,1,2.42,.22,2.1,.3,col(0xd8ccb2)); st(g,T,.66,1,2.42,.22,2.1,.3,col(0xd8ccb2)); st(g,T,0,2.08,2.42,1.6,.22,.3,col(0xd8ccb2))
func campanile(T:Transform3D): # quello di Largo Chiesa Madre, a testa in giu'
	var g:=P("mondo",T.origin.x,T.origin.z); var k:=col(0xe4dac4); st(g,T,0,3.5,0,3.0,7.0,3.0,k); st(g,T,0,7.1,0,3.4,.3,3.4,C[0]); for x in [-1,1]: for z in [-1,1]: st(g,T,x*1.15,8.5,z*1.15,.6,2.6,.6,k)
	st(g,T,0,9.95,0,3.4,.35,3.4,C[0]); g.cono(T*Transform3D(Basis(),Vector3(0,10.1,0)),1.7,.05,1.9,col(0xc9bda2),8)
	g.tubo([[T*Vector3(0,7.8,0),T.basis.z*.62,T.basis.x*.62,col(0x8a6a38)],[T*Vector3(0,8.5,0),T.basis.z*.4,T.basis.x*.4,col(0x9a7a44)],[T*Vector3(0,8.9,0),T.basis.z*.1,T.basis.x*.1,col(0x8a6a38)]],12) # la campana, senza batacchio
func scala(T:Transform3D,n:int): # gradini che non portano da nessuna parte
	for i in n: st(P("mondo",T.origin.x,T.origin.z),T,0,i*.34,i*.42,2.4,.34+.3*(i%2),.46,caso(C))
func intorno():
	# le case di Peschici, ognuna con la sua pendenza
	for q in [[.62,24.0,-3.5,.2,.2,5.0,6.4],[1.5,27.0,2.5,-.3,-.3,4.4,5.2],[2.55,25.0,-1.0,.16,.35,5.4,8.2],[3.75,25.5,1.5,-.2,-.2,5.0,6.2],[4.75,28.0,-4.0,.28,.15,4.6,8.0],[5.55,24.5,3.5,-.16,-.25,5.2,5.6],[.15,36.0,8.0,.42,.5,5.0,6.4],[2.0,40.0,12.0,-.5,.2,4.4,6.0],[4.3,39.0,10.0,.35,-.4,5.2,7.6]]:
		var T:=inclinata(q[0],q[1],q[2],q[3],q[4]); casa_piana(T,q[5],q[6],4.6,K,C); zolla(T*Vector3(0,-3.0,-2.3),4.7,6.5,col(0x8a7c66),14) # copre le fondamenta
	var t:=inclinata(1.05,23.0,.5,.12,.1); trullo(t); zolla(t.origin+Vector3(0,-1,0),2.9,3.2,col(0x8a4a30),14); t=inclinata(5.15,33.0,6.0,-.35,0); trullo(t); zolla(t.origin+Vector3(0,-1,0),2.9,2.6,col(0x8a4a30),14)
	campanile(Transform3D(Basis(Vector3.BACK,PI-.25),C0+Vector3(7,27,24))); scala(inclinata(3.2,21.0,1.5,.1,1.2),14); scala(inclinata(5.95,20.0,4.0,-.2,-1.0),10)
	for q in [[.35,20.5,3.5,.25,0],[4.15,21.5,6.5,-.5,3],[2.95,29.0,7.0,.6,2],[5.3,20.0,-3.0,.3,1]]: var p:=C0+Vector3(sin(q[0])*q[1],q[2],cos(q[0])*q[1]); barca(p.x,p.y,p.z,q[0]*1.7,TINTE[q[4]],1.15,q[3])
	for q in [[1.95,21.5,-1.0,1.3],[4.45,20.5,1.0,1.1],[.95,34.0,9.0,1.4],[3.45,31.0,-2.0,1.5]]: var p:=C0+Vector3(sin(q[0])*q[1],q[2],cos(q[0])*q[1]); zolla(p+Vector3(0,.1,0),2.3*q[3],2.4*q[3],col(0x8a4a30),12); ulivo(p.x,p.y,p.z,q[3],.9,int(q[1]))
	rosone(P("mondo",0,5240),muro(-14,9,5233,Vector2(.35,-1).normalized()),0,3.6,col(0xe6dcc6)) # il rosone di Trani, senza la chiesa
	var g:=P("roccia",20,5236); g.sasso(Transform3D(Basis().scaled(Vector3(2.4,11,2.2)),C0+Vector3(21,4,31)),col(0xe9e2d0),2,.2,3) # lo scoglio di Pizzomunno
func _init():
	var t0:=Time.get_ticks_msec(); comincia("sogno",-20.0,5156.0,200,320); forme(); griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	K=[col(0xe9e1d2),col(0xded4c2),col(0xefe9dd),col(0xd8ccb8)]; C=[col(0xc4b594),col(0xb4a586),col(0xcfc2a4)]; mat_di.roccia=mat_di.mondo
	zolla(C0+Vector3(0,-.12,0),RG+.5,13,col(0x9a8c74),30); zolla(Vector3(0,-.12,5166),4.7,5,col(0x9a8c74),16); for q in [[1.3,5173.5],[-.6,5179],[-.5,5184]]: zolla(Vector3(q[0],-.12,q[1]),2.9,3.4,col(0x9a8c74),12)
	orlo(); intorno(); pavimenti(); fronde(2.6); focare([],[["N7",0,2.4,5186.6,7.0]]); finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
