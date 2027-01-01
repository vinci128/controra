extends "costruttore.gd"
# Costruisce la Foresta Umbra, tra Vieste e Monte Sant'Angelo. Scrive scene/zone/umbra.tscn, dati/griglia_umbra.bin e risorse/zone/umbra_*.
# ATTENZIONE: rilanciarlo riscrive la scena. Uso (serve la scheda video): godot --path . -s strumenti/costruisci_umbra.gd [-- griglia]
# Dal vero: i faggi altissimi, il laghetto, le carbonaie, gli jazzi dei pastori, i briganti alla macchia. Inventati: la pianta, la grotta, il faggio grande.
var K:=[]; var FA:=[]; const FO_:=[[20.4,4250.4,-1.57,18.8,4250.8,1.35],[-37.6,4291.4,.86,-39.2,4291.7,-1.4],[-28.3,4309.9,.41,-29.6,4311.0,-2.3]]; const LAGO:=Vector3(0,-1.75,4284)
func forme():
	var t:={suolo=TERRA}; var o:={suolo=TERRA,onda=.8}
	via(0,4200.6,0,4212,4.4,0,null,t); di(0,4217,8,0,o)
	# a ponente la carbonaia, a levante il vallone con la grotta
	strada([[-4,4220,0],[-16,4229,.8],[-24,4242,1.5],[-28,4252,1.6]],4.4,t); di(-29,4262,10.4,1.6,o); strada([[-31,4270,1.6],[-36,4284,1.1],[-33,4299,.6],[-22,4313,.3],[-10,4320,.3]],4.4,t)
	strada([[4,4221,0],[15,4231,-.9],[23,4245,-1.6],[25,4260,-1.5],[27,4278,-1.1],[25,4296,-.5],[18,4310,.1],[9,4319,.3]],4.6,t)
	via(26,4259,34,4260,3.2,-1.5,-1.9,t); di(39,4261,6.4,-1.9,{suolo=ROCCIA}); buco_t(41.6,4263.6,1.1)
	via(25.5,4284,15,4284,2.6,-.95,-1.0,t); via(15.4,4284,5.4,4284,2.0,-1.0,null,{suolo=NIENTE}) # il pontile
	# il faggio grande
	di(0,4329,14.5,.3,o); buco_t(0,4331,2.6)
	# lo jazzo, e il tratturo per Calena
	strada([[-12,4333,.3],[-25,4340,1.2],[-37,4337,2.0]],4,t); di(-44,4334,8,2.2,o); buco(-50.4,-46.4,4335.4,4339.6); strada([[-47,4328,2.2],[-53,4315,1.6],[-54,4301,1.0]],3.6,t)
	# su per il monte, col belvedere
	strada([[0,4342,.3],[5,4354,1.9],[-3,4368,4.6],[4,4384,7.2],[0,4400,9.4],[0,4410,9.8]],4.6,t); strada([[6,4356,2.1],[19,4362,3.8],[29,4354,5.2]],3.4,t); di(34,4349,6,5.4,{suolo=ROCCIA})
	# dal belvedere si riscende al faggio grande: un giro, non un vicolo cieco
	strada([[34,4345,5.3],[34,4334,3.7],[26,4325,1.9],[13,4326,.4]],3.2,t)
	for q in FO_: di(q[0],q[1],2.4,q[2],t); buco(q[3]-.75,q[3]+.75,q[4]-.75,q[4]+.75) # le tre fonti stregate
	via(-54,4301.6,-54,4299,3.6,1.0,null,t); via(0,4409.6,0,4412,4.6,9.8,null,t)
	for q in [[-23,4257],[-35,4266],[-8,4323],[10,4333],[-9,4338],[5,4213],[-40,4329]]: FA.append([q[0],q[1],1]); buco_t(q[0],q[1],.75)
	for q in [[-31.5,4257.6,1.5],[-25.6,4267.4,1.3]]: buco_t(q[0],q[1],q[2])
func colore_suolo(p:Vector3,n:Vector3)->Color: # foglie secche, muschio, roccia dove e' ripido
	if n.y<.66: return col(0x8f9484).lerp(col(0x5d6a4c),clampf(no.get_noise_2d(p.x*3,p.z*3+p.y*4)+.6,0,1))
	return col(0x7a4a28).lerp(col(0x4a5a30),clampf(no.get_noise_2d(p.x*2,p.z*2)*1.7+.35,0,1)).lerp(col(0x9a6230),clampf(no.get_noise_2d(p.x*4+90,p.z*4)*2-.3,0,1))
func colore_roccia(p:Vector3,_n:Vector3)->Color: return col(0x8a8f82).lerp(col(0x66705a),clampf(no.get_noise_2d(p.x*4,p.z*4)+.5,0,1))
func quota(x:float,z:float)->float:
	var f:=fuori(x,z); var d:float=f[0]; var l:=Vector2(x-LAGO.x,z-LAGO.z).length()
	var n:float=f[1]+no.get_noise_2d(x*1.5,z*1.5)*7*smoothstep(2,14,d)+smoothstep(6,46,d)*9.0
	if absf(x)<34 and z>4240 and z<4318: n=lerpf(LAGO.y-4.5,n,smoothstep(13.5,22.0,l))
	if Vector2(x-39,z-4261).length()<17 and d<11 and x>31: n=maxf(n,4.2*smoothstep(.4,2.4,d)+f[1]) # il masso della grotta
	if x<17 and absf(z-LAGO.z)<11 and l<17: return minf(n,LAGO.y-4.0) # sotto il pontile c'e' l'acqua
	return lerpf(f[1]-.1,n,smoothstep(.6,5,d))
func riparo(x:float,z:float,_y:float)->Dictionary:
	if Vector2(x,z-4284).length()<17 and x<17: return {}
	if x>33 and x<47 and z>4252 and z<4270: return {tipo="sassi",h=1.5,k=[col(0x8a8f82),col(0x70776a)],dove="roccia"}
	if x<-36 and z>4322 and z<4345: return {tipo="secco",h=1.1,k=K}
	return {tipo="sassi",h=.62,k=[col(0x7d8672),col(0x66705a),col(0x8f9484),col(0x55623f)],dove="roccia"}
# un faggio: tronco liscio e grigio, piede largo, rami solo in alto
func faggio(x:float,y:float,z:float,h:float,r0:float,chiome:=3):
	var vic:=chiome>2; var fi:=P("fino",x,z) # quelli lontani dai sentieri restano semplici
	var r:=RandomNumberGenerator.new(); r.seed=int(x*31+z*17); var g:=P("mondo",x,z); var k:Color=caso([col(0x9a9c90),col(0x8a8d82),col(0xa8a89a)]); var pe:=Vector3(r.randf_range(-.06,.06),1,r.randf_range(-.06,.06)); var L:=[]
	for i in 7: var u:float=[0,.04,.12,.35,.6,.82,1][i]; L.append([Vector3(x+sin(u*7+x)*r0*.35*u,y-.4,z+cos(u*6+z)*r0*.35*u)+pe*u*h,Vector3(0,0,1)*r0*[1.75,1.2,1,.88,.72,.5,.2][i],Vector3(1,0,0)*r0*[1.75,1.2,1,.88,.72,.5,.2][i],k.lerp(col(0x55683c),[.7,.5,.2,0,0,0,0][i])])
	g.fine=vic; g.tubo(L,8,true,true,.05); g.fine=false
	for i in 6 if vic else 0: # occhi e grinze della corteccia, muschio al piede
		var a:=r.randf()*TAU; var u:=.03+.42*r.randf(); var ra:=r0*lerpf(1.12,.8,u*1.6); var d:=Vector3(cos(a),0,sin(a)); var ce:=Vector3(x+sin(u*7+x)*r0*.35*u,y-.4,z+cos(u*6+z)*r0*.35*u)+pe*u*h; fi.sasso(Transform3D(Basis(Vector3.UP,PI/2-a).scaled_local(Vector3(r0*.34,r0*.16,r0*.1)),ce+d*ra),k.darkened(.32) if i<4 else col(0x55683c),1,.25,i)
	for i in 6 if vic else 4: var a:=i*(1.05 if vic else 1.57)+r.randf()*.6; var d:=Vector3(cos(a),0,sin(a)); g.tubo([[Vector3(x,y+.35,z)+d*r0*.7,Vector3.UP*r0*.4,d.cross(Vector3.UP)*r0*.32,k.lerp(col(0x55683c),.6)],[Vector3(x,y-.15,z)+d*r0*2.4,Vector3.UP*.05,d.cross(Vector3.UP)*.07,k.lerp(col(0x55683c),.8)]],5)
	for i in chiome:
		var a:=r.randf()*TAU; var u:=.62+.36*(i+.5)/chiome; var o:=Vector3(x,y,z)+pe*u*h; var e:=o+Vector3(cos(a)*h*.17,h*.08,sin(a)*h*.17); trave(g,o-Vector3.UP*h*.05,e,r0*.2,k,7 if vic else 4); for j in 3 if vic else 0: var o2:=o.lerp(e,.45+j*.2); trave(g,o2,o2+Vector3(cos(a+(j-1)*1.1)*h*.08,h*.05,sin(a+(j-1)*1.1)*h*.08),r0*.07,k,4); chioma(e,h*r.randf_range(.12,.17),r,[Color8(92,118,58),Color8(116,128,54),Color8(76,104,56),Color8(150,120,50)][r.randi()%4],2 if vic else 1)
	occupa(x,z,r0+.3)
func carbonaia():
	for q in [[-31.5,4257.6,1.5,1],[-25.6,4267.4,1.3,0]]: # cumuli di terra e legna, uno ancora acceso
		var y:=qs(q[0]+q[2]+.6,q[1]); var g:=P("mondo",q[0],q[1]); g.tubo([[Vector3(q[0],y-.2,q[1]),Vector3(0,0,q[2]*1.3),Vector3(q[2]*1.3,0,0),col(0x2e2620)],[Vector3(q[0],y+.8,q[1]),Vector3(0,0,q[2]*1.05),Vector3(q[2]*1.05,0,0),col(0x3a2f26)],[Vector3(q[0],y+1.7,q[1]),Vector3(0,0,q[2]*.55),Vector3(q[2]*.55,0,0),col(0x2a221d)],[Vector3(q[0],y+2.0,q[1]),Vector3(0,0,.25),Vector3(.25,0,0),col(0x1a1512)]],12,true,true,.1)
		for i in 12: var a:=i*TAU/12; var p:=Vector3(q[0]+cos(a)*q[2]*1.25,y,q[1]+sin(a)*q[2]*1.25); trave(P("legno",q[0],q[1]),p,Vector3(q[0]+cos(a)*.4,y+1.9,q[1]+sin(a)*.4),.05,LEG[2],4)
		if q[3]:
			for i in 7: var a:=i*.9; P("luce",q[0],q[1]).sasso(Transform3D(Basis().scaled(Vector3.ONE*.1),Vector3(q[0]+cos(a)*q[2]*(1.12-.1*(i%3)),y+.35+.35*(i%3),q[1]+sin(a)*q[2]*(1.12-.1*(i%3)))),col(0xff7a28),0,.2,i)
			lume(Vector3(q[0]+1.6,y+1.2,q[1]+1.2),10,2.8)
	for q in [[-37.4,4259.4,.4],[-21.6,4262.4,1.9]]: # cataste
		var y:=qs(q[0],q[1]); var T:=Transform3D(Basis(Vector3.UP,q[2]),Vector3(q[0],y,q[1])); for i in 10: trave(P("legno",q[0],q[1]),T*Vector3(-.9,.14+.24*(i/4),-.4+.27*(i%4)),T*Vector3(.9,.14+.24*(i/4),-.4+.27*(i%4)),.12,LEG[i%3],6)
		occupa(q[0],q[1],1.0)
func grotta(): # il riparo dei briganti: un masso che fa da tetto
	var g:=P("roccia",40,4262); var kk:=[col(0x8a8f82),col(0x70776a),col(0x7d8672)]
	for q in [[40,3.4,4263,8.4,1.7,7.6],[45.5,.6,4258,3.4,3.8,4.0],[44,.4,4268,4.2,4.0,3.4],[36,.6,4269,3.6,3.6,3.0],[36.6,.8,4253,3.6,3.8,2.8]]: g.sasso(Transform3D(Basis(Vector3.UP,q[0]).scaled_local(Vector3(q[3],q[4],q[5])),Vector3(q[0],q[1],q[2])),caso(kk),2,.16,int(q[2]))
	var y:=-1.9; tondo(P("legno",41.6,4263.6),41.6,4263.6,y,y+.9,.5,.5,LEG[0],9); for q in [[43,4261],[40.4,4265.4]]: P("legno",q[0],q[1]).scatola(Transform3D(Basis(Vector3.UP,q[0]),Vector3(q[0],y+.3,q[1])),Vector3(1.0,.6,.6),LEG[1]); occupa(q[0],q[1],.7)
	lume(Vector3(39.4,y+1.7,4262.4),8,2.4); for i in 5: P("luce",38,4262).sasso(Transform3D(Basis().scaled(Vector3.ONE*.09),Vector3(37.6+cos(i*1.3)*.25,y+.08,4264.2+sin(i*1.3)*.25)),col(0xff7a28),0,.2,i)
func fonti(): # una vasca di pietra, la cannella e il cartello. Dal racconto di Rosetta e Fiordaliso
	var i:=0
	for q in FO_:
		var n:=Vector2(q[0]-q[3],q[1]-q[4]).normalized(); var T:=muro(q[3],q[2],q[4],n); var g:=P("mondo",q[3],q[4]); var k:=col(0x9aa08e)
		st(g,T,0,.75,-.55,1.7,1.7,.42,k); st(g,T,0,1.68,-.55,1.95,.2,.6,k.darkened(.12)); for s in [-1,1]: st(g,T,s*.66,.28,.0,.18,.56,.95,k.darkened(.06))
		st(g,T,0,.28,.48,1.5,.56,.18,k); st(g,T,0,.06,0,1.3,.14,.9,k.darkened(.25)); for j in 9: P("sfondo",q[3],q[4]).sasso(T*Transform3D(Basis().scaled(Vector3(.13,.06,.1)*rng.randf_range(.6,1.3)),Vector3(rng.randf_range(-.8,.8),[.04,.58,1.78][j%3],[.66,.5,-.45][j%3])),col(0x55683c),1,.25,j)
		st(P("luce",q[3],q[4]),T,0,.44,0,1.2,.02,.86,[col(0xb8503c),col(0xb89a4a),col(0x6fc0d8)][i]); trave(g,T*Vector3(0,1.05,-.4),T*Vector3(0,.98,-.1),.05,FE); trave(P("luce",q[3],q[4]),T*Vector3(0,.96,-.1),T*Vector3(0,.44,.02),.02,col(0x9fd4e0),5)
		g.sasso(T*Transform3D(Basis().scaled(Vector3(.19,.19,.1)),Vector3(0,1.16,-.34)),k.darkened(.1),1,.12,i) # il mascherone
		var w:=P("legno",q[3],q[4]); var c:=T*Transform3D(Basis(Vector3.UP,-.3),Vector3(1.25,0,.35)); trave(w,c*Vector3(0,-.2,0),c*Vector3(0,1.5,0),.05,LEG[1],6); st(w,c,0,1.35,.06,1.15,.5,.05,LEG[2])
		var l:=Label3D.new(); l.text=["Chi beve\nsi fa belva","Chi beve\nsi fa cane","Chi beve\nsi fa capretto"][i]; l.font=load("res://font/grenze-gotisch-latin-700-normal.woff2"); l.shaded=false; l.double_sided=false; l.font_size=64; l.pixel_size=.0031; l.modulate=Color(.12,.07,.05); l.outline_size=0; l.transform=c*Transform3D(Basis(),Vector3(0,1.35,.095)); nodo(R,l,"Cartello%d"%(i+10)); lume(T*Vector3(0,1.3,.9),5,1.5,[Color(1,.5,.35),Color(1,.8,.4),Color(.5,.85,1)][i]); i+=1
func lago():
	var pm:=PlaneMesh.new(); pm.size=Vector2(56,56); pm.subdivide_width=40; pm.subdivide_depth=40; var mi:=MeshInstance3D.new(); mi.mesh=pm; mi.position=LAGO; mi.material_override=load("res://materiali/mare_umbra.tres"); mi.cast_shadow=0; nodo(R,mi,"Lago")
	for i in 11: var x:=5.6+i*.94; sc(P("legno",x,4284),x-.43,x+.43,-1.12,-1.0,4282.9,4285.1,LEG[i%3])
	for x in [6.0,10.5,15.0]: for s in [-1,1]: trave(P("legno",x,4284),Vector3(x,-4,4284+s*1.05),Vector3(x,-.35,4284+s*1.05),.09,LEG[2],6)
	for i in 26: # ninfee
		var a:=rng.randf()*TAU; var r:=rng.randf_range(5,13); var p:=Vector2(cos(a)*r-2,4284+sin(a)*r); if p.x>3.6 and absf(p.y-4284)<2: continue
		tondo(P("mondo",p.x,p.y),p.x,p.y,LAGO.y+.02,LAGO.y+.05,.34,.36,col(0x4a7038),8); if i%4==0: P("mondo",p.x,p.y).cono(Transform3D(Basis(),Vector3(p.x,LAGO.y+.05,p.y)),.06,.16,.16,col(0xf2e4ea),6)
func grande(): # il faggio grande: cavo, con le offerte dei pastori
	var x:=0.0; var z:=4331.0; var y:=.3; var g:=P("mondo",x,z); var k:=col(0x9a9c90); var L:=[]
	for i in 8: var u:float=[0,.03,.08,.2,.4,.6,.8,1][i]; var r:float=[3.0,2.4,2.0,1.75,1.5,1.2,.8,.3][i]; L.append([Vector3(x+sin(u*4)*.5,y-.5+u*30,z),Vector3(0,0,r),Vector3(r,0,0),k.lerp(col(0x55683c),maxf(0,.7-u*4))])
	g.tubo(L,12,true,true,.09); var r2:=RandomNumberGenerator.new(); r2.seed=3
	for i in 9: var a:=i*TAU/9; var d:=Vector3(cos(a),0,sin(a)); g.tubo([[Vector3(x,y+1.1,z)+d*1.6,Vector3.UP*.8,d.cross(Vector3.UP)*.5,k.lerp(col(0x55683c),.4)],[Vector3(x,y+.2,z)+d*2.9,Vector3.UP*.35,d.cross(Vector3.UP)*.3,k.lerp(col(0x55683c),.7)],[Vector3(x,y-.3,z)+d*4.4,Vector3.UP*.08,d.cross(Vector3.UP)*.1,k.lerp(col(0x55683c),.8)]],6)
	for i in 14: var a:=i*2.4; var u:=11+i*1.25; var o:=Vector3(x,y+u,z); var e:=o+Vector3(cos(a),.35,sin(a))*(9.5-i*.35); trave(g,o,e,.42-.02*i,k,5); chioma(e,3.6-.08*i,r2,[Color8(150,120,50),Color8(116,128,54),Color8(170,110,44)][i%3])
	var T:=muro(x,y,z-1.95,Vector2(0,-1)); g.sasso(T*Transform3D(Basis().scaled(Vector3(.75,1.5,.5)),Vector3(0,1.3,0)),SC,1,.1); for i in 5: P("luce",x,z).cono(T*Transform3D(Basis(),Vector3(-.9+i*.45,.25,.95+.1*(i%2))),.035,.0,.14,col(0xffb050),5); tondo(g,x-.9+i*.45,z-1.95-.95-.1*(i%2),y,y+.25,.045,.04,col(0xf0e6cc),6)
	lume(Vector3(x,y+1.5,z-3.4),9,2.6)
func jazzo(): # il recinto di pietra e la capanna del pastore
	var g:=P("mondo",-48,4337); var y:=2.2; tondo(g,-48.4,4337.5,y-.5,y+1.7,2.2,2.0,K[0],12,.05); g.cono(Transform3D(Basis(),Vector3(-48.4,y+1.7,4337.5)),2.5,.15,2.6,col(0x7a6a40),12); var T:=muro(-46.35,y,4336.6,Vector2(1,-.35).normalized()); st(g,T,0,.8,.0,.9,1.6,.2,SC); st(g,T,0,1.7,.06,1.3,.2,.2,LEG[0]); occupa(-48.4,4337.5,2.7)
	for i in 6: var a:=-.6+i*.5; var p:=Vector2(-44+cos(a)*5.2,4334+sin(a)*5.2); if i in [2,3]: trave(P("legno",p.x,p.y),Vector3(p.x,y,p.y),Vector3(p.x,y+1.2,p.y),.06,LEG[1])
	lanterna(T*Vector3(.8,1.7,.05),T.basis.z)
func _init():
	var t0:=Time.get_ticks_msec(); comincia("umbra",-62.0,4196.0,620,1090); no.seed=23; forme(); griglia()
	if OS.get_cmdline_user_args().has("griglia"): quit(); return
	K=[col(0x8f9484),col(0x7d8274),col(0xa0a494),col(0x6c7262)]
	mat_di.roccia=mat("terra","roccia_umbra",{grana=load("res://risorse/grana.tres"),rilievo=load("res://risorse/rilievo.tres"),mare=-40.0,scala=.3,forza=.9})
	carbonaia(); grotta(); fonti(); lago(); grande(); jazzo()
	for q in FA: faggio(q[0],qs(q[0]+1.2,q[1]),q[1],rng.randf_range(17,23),.52,4)
	var ku:=col(0x8f9484); uscita(0,4200.4,Vector2(0,-1),4.4,"Vieste",0,ku,col(0x6b4428),1.8); uscita(0,4412.2,Vector2(0,1),4.6,"Monte Sant'Angelo",9.8,ku,col(0x6b4428),1.8); uscita(-54,4298.8,Vector2(0,-1),3.6,"Calena",1.0,ku,col(0x6b4428),1.8)
	ripari(); pavimenti(); terreno(-104,104,4164,4452,1.8,mat_di.roccia,colore_suolo); prosegui()
	var PO:=[]; var giri:=0
	while PO.size()<370 and giri<9000: # il bosco: fitto lungo i sentieri, aperto sul lago
		giri+=1; var x:=rng.randf_range(-98,98); var z:=rng.randf_range(4170,4446); var d:float=fuori(x,z)[0]
		if d<1.5 or d>44 or su_uscita(x,z) or Vector2(x,z-4284).length()<18.5 or not fuori_mappa(x,z) and occ[_i(x,z)] or Vector2(x-39,z-4261).length()<11: continue
		if PO.any(func(p): return p.distance_to(Vector2(x,z))<(3.1 if d<14 else 4.4)): continue
		PO.append(Vector2(x,z)); faggio(x,_qt(x,z,1.4),z,rng.randf_range(14,24),rng.randf_range(.28,.6),3 if d<10 else 2)
	print("faggi ",PO.size())
	for i in 200: # agrifogli e felci basse sotto i faggi
		var x:=rng.randf_range(-70,70); var z:=rng.randf_range(4190,4425); var d:float=fuori(x,z)[0]
		if d<1.6 or d>20 or su_uscita(x,z) or Vector2(x,z-4284).length()<18 or not fuori_mappa(x,z) and occ[_i(x,z)]: continue
		chioma(Vector3(x,_qt(x,z,1.4)+.25,z),rng.randf_range(.4,1.0),rng,[Color8(48,84,50),Color8(66,98,48)][i%2])
	for i in 16: # tronchi caduti, col muschio
		var x:=rng.randf_range(-50,50); var z:=rng.randf_range(4205,4400); if fuori(x,z)[0]<3 or su_uscita(x,z,5) or Vector2(x,z-4284).length()<21: continue
		var a:=rng.randf()*TAU; var l:=rng.randf_range(3,6); var p:=Vector3(x,_qt(x,z,1.4)+.2,z); var q:=Vector3(x+cos(a)*l,_qt(x+cos(a)*l,z+sin(a)*l,1.4)+.3,z+sin(a)*l); if fuori(q.x,q.z)[0]>1.2: trave(P("mondo",x,z),p,q,.38,col(0x66704e),8)
	prato(-72,72,4186,4430,26000,func(x,z): var d:=ds(x,z); return [] if su_uscita(x,z,.1) or not fuori_mappa(x,z) and occ[_i(x,z)] or Vector2(x,z-4284).length()<16.5 or d>.2 and rng.randf()<.75 or d>-.4 and TI[_i(x,z)]!=TERRA else [.7,qs(x,z)+.02 if d>-.3 else _qt(x,z,1.6)],.0)
	fronde(.42,75,false); focare([[21,3.6,0,4217.4],[22,8.8,.3,4322.6]],[]); finisci(); print("ms ",Time.get_ticks_msec()-t0); quit()
