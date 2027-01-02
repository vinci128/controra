class_name Modelli
# I modelli di tutto quello che si raccoglie: oggetti a terra, oggetti chiave, casse. Uno per chiave, fatti una volta sola.
# Ogni pezzo va nel Geo del suo materiale: o opaco, m metallo, v vetro, l luce propria. Gli oggetti chiave hanno il centro nell'origine, gli altri poggiano a terra.
static var fatti:={}; static var mate:={}
static func C(k:int)->Color: return Geo.col(k)
static func mat(k:String)->Material:
	if mate.has(k): return mate[k]
	var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.72; m.emission_enabled=true; m.emission=Color(.05,.05,.055)
	match k:
		"m": m.metallic=.72; m.roughness=.34; m.emission=Color(.07,.06,.05)
		"v": m.transparency=1; m.roughness=.08; m.metallic_specular=.9; m.emission=Color(.06,.07,.07); m.cull_mode=2
		"l": m.shading_mode=0
	mate[k]=m; return m
# un filo lungo i punti [posizione, raggio(, schiacciato)]: gli anelli seguono la curva
static func filo(q:Geo,L:Array,k:Color,lati:=7,a:=true,b:=true):
	var r:=[]; var n:=L.size(); var u:=Vector3.ZERO
	for i in n:
		var d:Vector3=(L[mini(i+1,n-1)][0]-L[maxi(i-1,0)][0]); d=d.normalized() if d.length()>1e-6 else Vector3.UP
		if i==0: u=d.cross(Vector3.UP if absf(d.y)<.9 else Vector3.RIGHT).normalized()
		else: u=(u-d*u.dot(d)).normalized()
		var w:=d.cross(u); r.append([L[i][0],u*L[i][1],w*(L[i][2] if L[i].size()>2 else L[i][1]),L[i][3] if L[i].size()>3 else k])
	q.tubo(r,lati,a,b)
static func cerchio(q:Geo,o:Vector3,B:Basis,R:float,r:float,k:Color,n:=20,da:=0.0,fino:=TAU,lati:=6,r2:=-1.0):
	var L:=[]; for i in n+1: var a:=lerpf(da,fino,float(i)/n); L.append([o+B*Vector3(cos(a)*R,sin(a)*R,0),r,r2 if r2>0 else r])
	filo(q,L,k,lati,fino-da<TAU-.01,fino-da<TAU-.01)
# tornito: profilo [y, raggio, colore]
static func tornio(q:Geo,L:Array,lati:=14,irr:=0.0,T:=Transform3D(),giu:=true,su:=true): q.tubo(L.map(func(e): return [T*Vector3(0,e[0],0),T.basis*Vector3(0,0,e[1]),T.basis*Vector3(e[1],0,0),C(e[2])]),lati,giu,su,irr)
static func palla(q:Geo,o:Vector3,s:Vector3,k:Color,irr:=.0,seme:=0,sudd:=1,B:=Basis()): q.sasso(Transform3D(B.scaled_local(s),o),k,sudd,irr,seme)
static func cubo(q:Geo,o:Vector3,s:Vector3,k:Color,B:=Basis(),ra:=1.0): q.scatola(Transform3D(B,o),s,k,{},ra)
static func mesh(k:String)->Mesh:
	if fatti.has(k): return fatti[k]
	var G:={}; for n in ["o","m","v","l"]: G[n]=Geo.new(false,3); G[n].varia=.07
	var M:ArrayMesh=null
	if k=="strummolo": M=ArrayMesh.new(); var T:=Transform3D(Basis(Vector3.BACK,.35).scaled(Vector3.ONE*1.35),Vector3(.09,-.26,0)); for s in [Strummolo.legno(),Strummolo.spago()]: var st:=SurfaceTool.new(); st.append_from(s,0,T); st.set_material(Strummolo._mat()); st.commit(M)
	else: _fai(k,G.o,G.m,G.v,G.l); for n in G: M=G[n].mesh(mat(n),M)
	fatti[k]=M; return M
static func _fai(k:String,o:Geo,m:Geo,v:Geo,l:Geo):
	match k:
		# ---- a terra ----
		"oil": # ampolla di vetro con l'olio dentro, tappo di sughero e spago
			tornio(o,[[.02,.12,0xc98f1c],[.05,.165,0xd9a526],[.16,.168,0xe6b630],[.235,.105,0xefc84a]],14); tornio(v,[[0,.135,0xe8e6c0],[.03,.185,0xe8e6c0],[.1,.198,0xf2f0d0],[.19,.18,0xf2f0d0],[.27,.085,0xf2f0d0],[.37,.056,0xf2f0d0],[.39,.078,0xf8f6e0],[.42,.078,0xf8f6e0]],16)
			for i in v.c.size(): v.c[i].a=.15
			tornio(o,[[.385,.048,0x9a6a3c],[.47,.056,0xa87848],[.49,.05,0x8a5c32]],9,.05); for i in 3: cerchio(o,Vector3(0,.3+i*.018,0),Basis(Vector3.RIGHT,PI/2),.078-i*.007,.01,C(0xc9a864),14)
			filo(o,[[Vector3(.07,.31,.02),.009],[Vector3(.11,.25,.05),.008],[Vector3(.1,.17,.17),.007]],C(0xc9a864),5)
		"tears": # tre lacrime, di resina chiara
			for e in [[0,0,1.0,0],[.13,.06,.62,.35],[-.1,.1,.5,-.3]]:
				var T:=Transform3D(Basis(Vector3.BACK,-e[3]).scaled(Vector3.ONE*e[2]),Vector3(e[0],.02,e[1])); tornio(l,[[.02,.05,0x4fb4e6],[.07,.115,0x6fcaf2],[.15,.14,0x8fdcff],[.23,.105,0xa9e7ff],[.32,.05,0xc8f2ff],[.43,.004,0xf0fcff]],12,0,T); palla(l,T*Vector3(-.05,.19,.1),Vector3.ONE*.026*e[2],C(0xffffff),0,0,0)
		"frisella": # due meta' di grano duro, tostate: sotto lisce, sopra ruvide
			for j in 2:
				var B:=Basis(Vector3.RIGHT,-.5*j); var q:=Vector3(0,.055+j*.1,-.02*j); var L:=[]
				for i in 21: var a:=TAU*i/20; L.append([q+B*Vector3(cos(a)*.155,.008*sin(a*3+j),sin(a)*.155),.085+.007*sin(a*5),.046])
				filo(o,L,C(0xb9772f),9,false,false)
				for i in 46: # la mollica tostata, a grumi
					var a:=i*2.399; var r:=.1+.11*fposmod(i*.618,1); palla(o,q+B*Vector3(cos(a)*r,.046-.02*absf(r-.155)/.055,sin(a)*r),Vector3(.021,.013,.021)*(1+.35*sin(i*1.7)),C([0xe9c07c,0xd9a557,0xf2d59a,0xc78a3c][i%4]),.2,i,0)
		"pepe": # tre peperoncini col loro picciolo
			for e in [[0.0,.0,0xd2281c],[.13,.7,0xb81f18],[-.12,-.5,0xdc3a20]]:
				var B:=Basis.from_euler(Vector3(0,e[1],0)); var q:=Vector3(0,.065,e[0]); var L:=[]
				for u in [[-.21,.022],[-.185,.05],[-.14,.06],[-.05,.058],[.05,.046],[.14,.031],[.21,.016],[.26,.002]]: L.append([q+B*Vector3(u[0],u[0]*u[0]*.95,.02*sin(u[0]*9)),u[1]])
				filo(o,L,C(e[2]),9); filo(l,[[q+B*Vector3(-.12,.06,.03),.006],[q+B*Vector3(0,.056,.03),.008],[q+B*Vector3(.09,.05,.03),.003]],C(0xff9a80),4)
				tornio(o,[[0,.052,0x4f6a3a],[.022,.045,0x5f7d46],[.03,.014,0x5f7d46]],7,.1,Transform3D(B*Basis(Vector3.BACK,1.15),q+B*Vector3(-.185,.033,0))); filo(o,[[q+B*Vector3(-.21,.05,0),.013],[q+B*Vector3(-.27,.1,.01),.01],[q+B*Vector3(-.29,.16,.03),.012]],C(0x5f7d46),6)
		"sale": # sacchetto di iuta aperto, col sale grosso che trabocca
			tornio(o,[[0,.13,0xb9a47e],[.04,.19,0xc9b58e],[.13,.205,0xd2bf98],[.21,.175,0xcbb78f],[.25,.15,0xc4b088]],12,.06); tornio(o,[[.245,.165,0xd8c6a0],[.285,.185,0xdccba6],[.3,.165,0xd8c6a0],[.27,.13,0xa8946e]],12,.07,Transform3D(),false,false); cerchio(o,Vector3(0,.235,0),Basis(Vector3.RIGHT,PI/2),.163,.013,C(0x8a5a32),14); filo(o,[[Vector3(.1,.235,.13),.01],[Vector3(.13,.17,.19),.009],[Vector3(.1,.09,.215),.009]],C(0x8a5a32),5); tornio(o,[[.25,.15,0xf2f4f6],[.31,.1,0xfafcff],[.335,.03,0xffffff]],11,.08)
			for i in 30: var a:=i*2.4; var s:=i<17; var r:=.13*sqrt((i+1)/18.0) if s else .2+.05*fposmod(i*.618,1); var z:=.022+.009*(i%3); cubo(o,Vector3(cos(a)*r,(.335-r*r*3.4) if s else z*.5,sin(a)*r if s else absf(sin(a))*r+.02),Vector3.ONE*z*1.3,C([0xffffff,0xe6eef4,0xf6f2ec][i%3]),Basis.from_euler(Vector3(i*1.3,i*.7,i*2.1)))
		"pietra": # sasso della grotta, con la croce incisa e una gocciolina d'oro
			palla(o,Vector3(0,.14,0),Vector3(.21,.155,.17),C(0xb5b0a4),.16,3,2); palla(o,Vector3(-.17,.04,.1),Vector3(.05,.04,.045),C(0xa39d90),.2,5); var B:=Basis(Vector3.RIGHT,-.42)
			for e in [[0,0,.034,.19],[0,.035,.13,.034]]: cubo(o,Vector3(0,.165,.15)+B*Vector3(0,e[1],0),Vector3(e[2],e[3],.07),C(0x6a1c14),B); cubo(l,Vector3(0,.165,.15)+B*Vector3(0,e[1],.004),Vector3(e[2]*.45,e[3]*(.88 if e[3]>.1 else .45)+(.0 if e[3]>.1 else .0),.07) if e[3]>.1 else Vector3(.114,.0155,.078),C(0xe8b04a),B)
		"libro": # aperto, con le pagine che si incurvano e il segnalibro
			for s in [-1,1]:
				var B:=Basis(Vector3.BACK,s*.2); cubo(o,B*Vector3(s*.17,-.012,0),Vector3(.345,.022,.46),C(0x8a2620),B); for z in [-.2,.2]: cubo(m,B*Vector3(s*.315,-.01,z),Vector3(.055,.032,.055),C(0xc99a45),B)
				for j in 3: # mazzi di pagine, uno piu' corto dell'altro
					var P:=[]; var w:=.315-j*.016
					for i in 7: var u:=i/6.0; P.append([Vector3(s*u*w,.012+j*.013+.05*sin(pow(u,.6)*PI)*(1-j*.12)+u*.062,0),Vector3(0,.0075,0),Vector3(0,0,.205-j*.004),C([0xd8c9a2,0xe8dcba,0xf6eedb][j])])
					if s<0: P.reverse()
					o.tubo(P,4,true,true,0,1.0,.5)
				for i in 8: # righe scritte; la prima lettera e' rossa
					var z:=-.15+i*.042; var L:=[]; var fi:=.27 if i!=7 else .17
					for j in 5: var u:float=lerpf(.05 if i>1 or s>0 else .11,fi,j/4.0)/.283; L.append([Vector3(s*u*.283,.0465+.05*sin(pow(u,.6)*PI)*.76+u*.062,z),.0042,.0028])
					filo(o,L,C(0x5b4636),4)
			cubo(o,Vector3(-.075,.096,-.135),Vector3(.045,.012,.055),C(0xa8281c)); cubo(o,Vector3(0,-.01,0),Vector3(.05,.03,.46),C(0x6f1d18)); filo(o,[[Vector3(0,.03,.19),.004,.014],[Vector3(.005,.035,.24),.004,.014],[Vector3(.015,-.03,.28),.004,.014],[Vector3(.0,-.11,.275),.004,.014]],C(0xd0a24a),4)
		"tesoro": # olla di creta piena, mezza fuori dalla terra
			tornio(o,[[-.1,.1,0x8a4c2c],[.0,.17,0x9a5a38],[.1,.215,0xa8623c],[.2,.215,0xb26a42],[.29,.16,0xa8623c],[.33,.13,0x9a5836],[.37,.155,0xb8744a],[.4,.16,0xbd7a50],[.385,.12,0x4a2818]],16,.02); for y in [.13,.17]: cerchio(o,Vector3(0,y,0),Basis(Vector3.RIGHT,PI/2),.216,.008,C(0xe6d2a8),18)
			for s in [-1,1]: filo(o,[[Vector3(s*.15,.32,0),.02],[Vector3(s*.25,.31,0),.022],[Vector3(s*.27,.23,0),.022],[Vector3(s*.21,.17,0),.018]],C(0xa8623c),7)
			for i in 24: var a:=i*2.4; var su:=i<13; var r:=.022+.0095*i if su else .22+.05*fposmod(i*.618,1); var T:=Transform3D(Basis.from_euler(Vector3(.5*sin(a),a,.5*cos(a)) if su else Vector3(.1,a,.1)),Vector3(cos(a)*r,.41-r*.25 if su else .012,sin(a)*r)); tornio(m,[[-.006,.032,0xd8a02c],[-.004,.037,0xe8b43c],[.004,.037,0xf0c24a],[.006,.032,0xe0aa34]],12,0,T)
		"persa": # le lacrime lasciate cadendo: rosse, strette fra loro
			for e in [[0,0,1.0,0,0],[.12,.03,.6,.5,1],[-.11,.05,.66,-.45,2],[.02,-.12,.5,.2,3]]:
				var T:=Transform3D(Basis(Vector3.BACK,-e[3]).scaled(Vector3.ONE*e[2]),Vector3(e[0],-.2,e[1])); tornio(l,[[.0,.04,0xa01810],[.06,.11,0xc8281a],[.15,.135,0xe84a30],[.24,.095,0xff7850],[.33,.045,0xff9c70],[.44,.004,0xffd0a8]],11,0,T)
		"cassa": # tavole, montanti di ferro coi chiodi, serratura
			for y in 3:
				for e in [[0,.285,.98,.05],[0,-.285,.98,.05]]: cubo(o,Vector3(e[0],.1+y*.16,e[1]),Vector3(e[2],.152,e[3]),C([0x6a4526,0x7a5230,0x6f4a2a][y]))
				for s in [-1,1]: cubo(o,Vector3(s*.465,.1+y*.16,0),Vector3(.05,.152,.54),C([0x74502e,0x664224,0x7a5230][y]))
			cubo(o,Vector3(0,.035,0),Vector3(.95,.05,.56),C(0x4a3020)); cubo(o,Vector3(0,.3,0),Vector3(.88,.02,.52),C(0x1c1210))
			for x in [-.4,.4]:
				for s in [-1,1]: cubo(m,Vector3(x,.255,s*.315),Vector3(.075,.52,.016),C(0x4a403c)); for y in [.06,.18,.3,.42]: palla(m,Vector3(x,y,s*.326),Vector3.ONE*.015,C(0x7a706a),0,0,0)
			for s in [-1,1]: for z in [-.27,.27]: cubo(m,Vector3(s*.478,.03,z),Vector3(.075,.06,.1),C(0x4a403c)); 
			for s in [-1,1]: cerchio(m,Vector3(s*.51,.3,0),Basis(Vector3.UP,PI/2),.07,.012,C(0x5a504a),12)
			cubo(m,Vector3(0,.41,.318),Vector3(.15,.17,.022),C(0xc99a45)); cerchio(m,Vector3(0,.42,.33),Basis(),.026,.008,C(0x8a6424),10); cubo(o,Vector3(0,.39,.331),Vector3(.014,.05,.006),C(0x140d0a))
		"coperchio": # a botte
			for i in 7:
				var a:=PI*(i+.5)/7; var B:=Basis(Vector3.RIGHT,a-PI/2); cubo(o,Vector3(0,.02+sin(a)*.17,.28-cos(a)*.27),Vector3(1.0,.036,.135),C([0x7a5230,0x6a4526,0x74502e][i%3]),B)
				for x in [-.4,.4]: cubo(m,Vector3(x,.02+sin(a)*.188,.28-cos(a)*.29),Vector3(.08,.016,.145),C(0x4a403c),B); if i%2==0: palla(m,Vector3(x,.02+sin(a)*.2,.28-cos(a)*.305),Vector3.ONE*.015,C(0x7a706a),0,0,0)
			for s in [-1,1]: for i in 5: var w:=.5-i*.1; cubo(o,Vector3(s*.47,.03+i*.032,.28),Vector3(.045,.034,sqrt(maxf(.01,1-pow(i/5.0,2)))*.52),C([0x6a4526,0x74502e][i%2]))
			cubo(m,Vector3(0,.03,.575),Vector3(.075,.11,.018),C(0xc99a45))
		# ---- oggetti chiave ----
		"vitello": # accucciato, d'oro consumato dove ci poggiava la testa
			var D:=C(0xe2ac34); var D2:=C(0xc98e22); palla(m,Vector3(-.03,-.05,0),Vector3(.25,.13,.135),D,.04,2,2); palla(m,Vector3(-.2,-.06,0),Vector3(.13,.13,.14),D,.03,3); palla(m,Vector3(.13,-.01,0),Vector3(.12,.13,.11),D,.03,4); filo(m,[[Vector3(.14,.03,0),.085],[Vector3(.21,.12,.01),.07],[Vector3(.24,.17,.02),.06]],D,9); filo(m,[[Vector3(.19,.2,.02),.05],[Vector3(.25,.2,.025),.066],[Vector3(.33,.165,.04),.045],[Vector3(.37,.15,.045),.04],[Vector3(.385,.145,.047),.02]],D,9)
			for s in [-1,1]:
				filo(m,[[Vector3(.235,.245,.02+s*.035),.02],[Vector3(.235,.285,.02+s*.085),.016],[Vector3(.25,.34,.02+s*.085),.004]],C(0xf6d878),7); filo(m,[[Vector3(.21,.225,.02+s*.05),.014,.02],[Vector3(.19,.235,.02+s*.1),.01,.03],[Vector3(.175,.225,.02+s*.14),.003,.008]],D2,6); palla(o,Vector3(.29,.215,.03+s*.05),Vector3.ONE*.011,C(0x3a1c0c),0,0,0)
				filo(m,[[Vector3(.14,-.09,s*.09),.05],[Vector3(.27,-.125,s*.1),.034],[Vector3(.31,-.15,s*.1),.028],[Vector3(.2,-.16,s*.105),.024],[Vector3(.14,-.16,s*.105),.026]],D2,7); filo(m,[[Vector3(-.2,-.08,s*.1),.06],[Vector3(-.09,-.13,s*.145),.036],[Vector3(.0,-.16,s*.15),.024],[Vector3(.05,-.162,s*.15),.027]],D2,7)
			filo(m,[[Vector3(-.3,-.02,0),.016],[Vector3(-.35,-.08,.05),.013],[Vector3(-.3,-.15,.12),.012],[Vector3(-.24,-.16,.17),.022],[Vector3(-.19,-.165,.2),.004]],D2,6); cubo(m,Vector3(0,-.195,0),Vector3(.74,.03,.38),C(0xa87820)); cubo(m,Vector3(0,-.217,0),Vector3(.8,.02,.44),C(0x8a6018))
		"rosone": # uno spicchio di pietra: cerchio, colonnine e archetti
			var P:=C(0xe6d8b8); var c:=Vector3(0,-.3,0); cerchio(o,c,Basis(),.56,.045,P,12,PI*.27,PI*.73,6,.06); cerchio(o,c,Basis(),.46,.02,C(0xcdbd98),10,PI*.28,PI*.72,5,.04); cerchio(o,c,Basis(),.17,.035,P,8,PI*.2,PI*.8,6,.05)
			for i in 4:
				var a:=PI*(.3+i*.4/3); var d:=Vector3(cos(a),sin(a),0); filo(o,[[c+d*.19,.032],[c+d*.215,.02],[c+d*.38,.018],[c+d*.395,.032],[c+d*.43,.036]],P,8)
				if i<3: var b:=PI*(.3+(i+.5)*.4/3); var e:=Vector3(cos(b),sin(b),0); cerchio(o,c+e*.395,Basis(Vector3.BACK,b-PI/2),.05,.014,C(0xcdbd98),8,0,PI,5); 
			for s in [-1,1]: var a:float=PI/2+s*PI*.235; palla(o,c+Vector3(cos(a),sin(a),0)*.56,Vector3(.055,.06,.05),C(0xb7a680),.35,4+s)
			for i in 3: var a:=PI*(.367+i*.4/3); cubo(v,c+Vector3(cos(a),sin(a),0)*.3,Vector3(.085,.16,.008),[C(0x3a7ac0),C(0xc03a2a),C(0xe0a838)][i],Basis(Vector3.BACK,a-PI/2),1.35)
			for i in v.c.size(): v.c[i].a=.7
		"nastro": # largo, arrotolato su se stesso, coi capi tagliati a coda
			var L:=[]
			for i in 34: var u:=i/33.0; var a:=u*TAU*1.9; L.append([Vector3((.05+u*.17)*cos(a)+.05*sin(u*7),(u-.5)*.5+.04*sin(a*1.5),(.05+u*.17)*sin(a)),.005,.05+.008*sin(u*19)])
			for i in 34: L[i].append(C(0xc2201a if i%2 else 0xa81812))
			filo(o,L,C(0xc2201a),4); filo(o,[[Vector3(.1,-.23,.0),.005,.045],[Vector3(.2,-.27,.05),.005,.045],[Vector3(.3,-.24,.03),.005,.05],[Vector3(.37,-.3,.0),.005,.03]],C(0xd02a20),4)
		"batacchio": # di ferro, con l'occhiello e la palla lucida dove batteva
			cerchio(m,Vector3(0,.34,0),Basis(),.055,.019,C(0x5a524c),12); tornio(m,[[-.37,.02,0x6a625a],[-.34,.05,0x8a8078],[-.3,.055,0x9a8f84],[-.27,.04,0x6a625a],[-.22,.085,0x8a7f74],[-.15,.118,0xb0a290],[-.08,.11,0xa89a88],[-.02,.06,0x6a625a],[.03,.034,0x5a524c],[.2,.028,0x5a524c],[.27,.036,0x5a524c],[.3,.02,0x5a524c]],14); filo(o,[[Vector3(.0,.39,.01),.018],[Vector3(.06,.41,.03),.017],[Vector3(.1,.34,.05),.016],[Vector3(.12,.24,.04),.02],[Vector3(.14,.2,.04),.008]],C(0xc9ab74),6)
		"remo":
			var B:=Basis(Vector3.BACK,-.5); filo(o,[[B*Vector3(0,-.18,0),.022],[B*Vector3(0,.15,0),.024],[B*Vector3(0,.38,0),.022],[B*Vector3(0,.4,0),.03],[B*Vector3(0,.5,0),.027],[B*Vector3(0,.515,0),.015]],C(0x9a6e40),9)
			o.tubo([[-.16,.024,.022],[-.24,.055,.016],[-.38,.08,.011],[-.52,.076,.009],[-.555,.05,.007]].map(func(e): return [B*Vector3(0,e[0],0),B*Vector3(0,0,-e[2]),B*Vector3(-e[1],0,0),C(0xb08450)]),10); for e in [[-.44,0x2f6a8a],[-.48,0xe8e0cc]]: o.tubo([[e[0]+.016,.0815,.0125],[e[0]-.016,.0815,.0115]].map(func(x): return [B*Vector3(0,x[0],0),B*Vector3(0,0,-x[2]),B*Vector3(-x[1],0,0),C(e[1])]),10)
			for i in 5: cerchio(o,B*Vector3(0,.1+i*.018,0),B*Basis(Vector3.RIGHT,PI/2),.027,.009,C(0xd9c79a),10)
		"anello": # di catena grossa, aperto dallo strappo; ne pende uno intero
			cerchio(m,Vector3(0,.09,0),Basis(Vector3.UP,.3),.17,.036,C(0x7d7670),18,.9,TAU-.1,8); cerchio(m,Vector3(-.02,-.17,0),Basis(Vector3.UP,1.5),.13,.032,C(0x6a625c),18,0,TAU,8)
			for a in [.9,-.1]: palla(m,Vector3(0,.09,0)+Basis(Vector3.UP,.3)*Vector3(cos(a)*.17,sin(a)*.17,0),Vector3.ONE*.03,C(0xc9c0b4),.5,int(a*9),0)
			for i in 9: var a:=i*.66; palla(o,Vector3(0,.09,0)+Basis(Vector3.UP,.3)*Vector3(cos(a)*.18,sin(a)*.18,.026),Vector3.ONE*.02,C(0x8a4526),.4,i,0)
		"ala": # di cavalletta: membrana e nervature
			var b:=Vector3(-.36,-.16,0); var P:=[]; for i in 13: var u:=i/12.0; P.append([b+Vector3(u*.8,.22*pow(u,.55)+.18*sin(u*PI)*.55+.1*u,.03*sin(u*PI)),b+Vector3(u*.77,-.02-.1*sin(u*PI)+.27*u*u*u+.03*u,-.02*sin(u*PI))])
			for i in 12:
				var K:Color=C(0x9fc25a).lerp(C(0xd9c070),i/12.0); K.a=.62; for e in [[P[i][0],P[i+1][0],P[i][1]],[P[i][1],P[i+1][0],P[i+1][1]]]: v.tri(e[0],e[1],e[2],K)
			for e in [0,1]: filo(o,P.map(func(p): return [p[e],.011-.006*e]),C(0x5a6a26),5)
			for j in 5: var t:=(j+1)/6.0; filo(o,range(0,13,2).map(func(i): return [(P[i][0] as Vector3).lerp(P[i][1],t),.005]),C(0x6f7f30),4)
			for i in range(1,12): filo(o,[[P[i][0],.0045],[P[i][1]+Vector3(.03,0,0),.003]],C(0x6f7f30),4)
			palla(o,b+Vector3(-.01,0,0),Vector3(.045,.035,.03),C(0x4a5a20),.2,2)
		"chiave","recinto": # grossa, di prigione, col suo anello
			var B:=Basis(Vector3.BACK,.5); var K:=C(0x8a7a66); cerchio(m,B*Vector3(0,.25,0),B,.095,.022,K,16,0,TAU,7); for s in [-1,1]: palla(m,B*Vector3(s*.115,.25,0),Vector3.ONE*.028,K,0,0,0)
			filo(m,[[B*Vector3(0,.17,0),.034],[B*Vector3(0,.145,0),.045],[B*Vector3(0,.12,0),.026],[B*Vector3(0,.08,0),.036],[B*Vector3(0,.05,0),.022],[B*Vector3(0,-.33,0),.022],[B*Vector3(0,-.345,0),.014]],K,9)
			for e in [[.06,-.26,.1,.035],[.06,-.19,.1,.035],[.045,-.225,.05,.1],[.1,-.3,.03,.045],[.095,-.16,.03,.035]]: cubo(m,B*Vector3(e[0],e[1],0),Vector3(e[2],e[3],.022),C(0x9a8a74),B)
			cerchio(m,B*Vector3(.02,.37,0),B*Basis(Vector3.UP,1.1),.06,.008,C(0x5a504a),14)
		"corda": # matassa girata, tagliata di netto
			for j in 5:
				var L:=[]; for i in 25: var a:=i*TAU/24; L.append([Vector3(cos(a)*(.19-.006*j),(j-2)*.045+.008*sin(a*2+j),sin(a)*(.19-.006*j)),.026+.003*sin(i*PI)]); L[-1].append_array([.026,C([0xc9ab74,0xb8975e][i%2])])
				filo(o,L,C(0xc9ab74),7,false,false)
			for a in [.5,2.6,4.6]: cerchio(o,Vector3(cos(a)*.18,0,sin(a)*.18),Basis(Vector3.UP,-a),.05,.014,C(0x8a6a3c),12,0,TAU,5)
			filo(o,[[Vector3(.18,-.09,.06),.026],[Vector3(.27,-.13,.12),.026],[Vector3(.34,-.1,.06),.026],[Vector3(.4,-.05,.0),.026]],C(0xc9ab74),7); for i in 7: var a:=i*.9; filo(o,[[Vector3(.39,-.055,.0),.009],[Vector3(.45+.01*(i%3),-.03+.03*sin(a),.03*cos(a)),.003]],C(0xe2cd9c),4)
		"pinnacolo": # quello in cima ai trulli, bianco di calce
			tornio(o,[[-.36,.17,0xb9b2a2],[-.31,.18,0xcfc8b8],[-.28,.13,0xf0ece2],[-.2,.1,0xf6f2e8],[-.12,.085,0xf6f2e8],[-.1,.15,0xf0ece2],[-.065,.16,0xf8f5ec],[-.03,.145,0xf0ece2],[-.02,.07,0xe2dccc],[.01,.06,0xf0ece2]],18,.01); palla(o,Vector3(0,.12,0),Vector3.ONE*.125,C(0xfaf7f0),.02,1,2); tornio(o,[[.23,.05,0xe2dccc],[.25,.08,0xf6f2e8],[.27,.07,0xf6f2e8],[.28,.035,0xf0ece2],[.38,.006,0xfaf7f0]],14)
			filo(o,[[Vector3(-.17,-.33,.06),.004],[Vector3(-.12,-.27,.07),.005],[Vector3(-.1,-.2,.045),.003]],C(0x8f887a),4)
		"ferro": # da cartapestaio: manico di legno, punta rovente
			var B:=Basis(Vector3.BACK,-.75); tornio(o,[[.16,.026,0x7a5230],[.2,.036,0x8a5c36],[.3,.03,0x7a5230],[.38,.038,0x8a5c36],[.41,.02,0x6a4526]],11,0,Transform3D(B,Vector3.ZERO)); tornio(m,[[.14,.034,0xc99a45],[.17,.032,0xc99a45]],11,0,Transform3D(B,Vector3.ZERO)); filo(m,[[B*Vector3(0,.14,0),.016],[B*Vector3(0,-.16,0),.015]],C(0x5a5450),8)
			filo(l,[[B*Vector3(0,-.15,0),.016,.016,C(0x8a2a12)],[B*Vector3(0,-.2,0),.02,.03,C(0xc8401a)],[B*Vector3(.015,-.27,0),.018,.042,C(0xf06a24)],[B*Vector3(.05,-.33,0),.014,.036,C(0xff9a3c)],[B*Vector3(.09,-.365,0),.004,.012,C(0xffd070)]],C(0xff7a2c),9)
		"tamburello": # la pelle spaccata, i sonagli di latta
			var B:=Basis(Vector3.RIGHT,-.35); var L:=[]; for i in 29: var a:=i*TAU/28; L.append([B*Vector3(cos(a)*.27,sin(a)*.27,0),.011,.05])
			filo(o,L,C(0xa8703a),4,false,false); var n:=28; var F:=func(i:int,r:float)->Vector3: return B*Vector3(cos(i*TAU/n)*r,sin(i*TAU/n)*r,.045)
			for i in n: # manca uno spicchio: lo strappo va al centro
				if i in [4,5,6]: continue
				var z:float=.03 if i in [3,7] else 0.0; var a:Vector3=F.call(i,.262); var b:Vector3=F.call(i+1,.262); var c:Vector3=B*Vector3(-.03,-.035,.04); for e in [[a,b,c],[b,a,c]]: o.tri(e[0],e[1],e[2]-B*Vector3(0,0,z),C(0xe6d4ac if i%2 else 0xdcc79a))
			for i in 7:
				var a:=(i+.5)*TAU/7; var q:=B*Vector3(cos(a)*.275,sin(a)*.275,0); for z in [-.014,.014]: tornio(m,[[-.003,.036,0xd6b35a],[.004,.03,0xe8cc78],[.008,.01,0xe8cc78]],10,0,Transform3D(B*Basis(Vector3.RIGHT,PI/2),q+B*Vector3(0,0,z)))
			filo(o,[[F.call(21,.27),.006,.012],[F.call(21,.34)+Vector3(.03,0,0),.005,.014],[F.call(21,.42)+Vector3(-.02,0,.02),.004,.014]],C(0xc2201a),4)
		"tessera": # un pezzo del pavimento di Otranto: un pesce fatto di tesserine
			var D:=["..........","...bbbb...",".bbwwwwb.b","bwkwrwrwbb","bwwwwrwwbb",".bbwwwwb.b","...bbbb...",".........."]; palla(o,Vector3(0,0,-.05),Vector3(.33,.27,.05),C(0x9a8e78),.18,7,2); var K:={"."=[0xe6dcc4,0xd9ceb4,0xefe6d2],"b"=[0x2f4a5a,0x3a5a6a,0x283f4e],"w"=[0xd89a4a,0xc98838,0xe6ac5c],"k"=[0x1c1416,0x1c1416,0x1c1416],"r"=[0x9a2e20,0x8a2418,0xa83a28]}
			for j in 8: for i in 10:
				var q:=Vector2((i-4.5)*.056,(3.5-j)*.056); if q.length()>.285 or absf(q.y)>.2 and absf(q.x)>.17: continue
				cubo(o,Vector3(q.x,q.y,.005+.004*((i*3+j*5)%3)),Vector3(.05,.05,.035),C(K[D[j][i]][(i*7+j*3)%3]),Basis(Vector3.BACK,.07*sin(i*3.1+j*1.7)))
		"conchiglia": # a spirale, rosa dentro
			var L:=[]; var n:=54
			for i in n: var u:=i/(n-1.0); var a:=u*TAU*3.6; var r:=.012+.135*pow(u,1.9); L.append([Vector3(.3-.5*pow(u,1.25),cos(a)*r*.95,sin(a)*r*.95),.012+.118*pow(u,1.75),.012+.125*pow(u,1.75),C([0xf0e0cc,0xe6ccb0,0xd9b08e,0xe6ccb0][i/2%4])])
			filo(o,L,C(0xf0e0cc),10)
			for i in range(16,n,4): var q:Vector3=L[i][0]; var d:=Vector3(0,q.y,q.z).normalized(); filo(o,[[q+d*L[i][1]*.8,.026*i/n],[q+d*(L[i][1]*1.25+.01),.003]],C(0xf6ead8),5)
			var b:Vector3=L[-1][0]; var t:Vector3=(L[-1][0]-L[-2][0]).normalized(); filo(o,[[b-t*.01,.13,.135],[b+t*.03,.15,.165],[b+t*.035,.135,.15],[b+t*.005,.09,.1]],C(0xe89a88),12)
		"zucchetto": # di lana rossa, schiacciato da una parte
			tornio(o,[[-.13,.2,0x9a1a14],[-.1,.225,0xb02018],[-.05,.222,0x9a1a14],[-.04,.208,0xc42a20],[.03,.205,0xc42a20],[.1,.17,0xcc3024],[.155,.11,0xc42a20],[.185,.045,0xb8241a],[.19,.01,0xb8241a]],16,.018,Transform3D(Basis(Vector3.BACK,.16),Vector3.ZERO),false); tornio(o,[[-.125,.195,0x5a0e0a],[-.06,.19,0x4a0a08]],16,0,Transform3D(Basis(Vector3.BACK,.16),Vector3.ZERO),true,false)
			for i in 16: var a:=i*TAU/16; filo(o,[[Basis(Vector3.BACK,.16)*Vector3(cos(a)*.226,-.13,sin(a)*.226),.008],[Basis(Vector3.BACK,.16)*Vector3(cos(a)*.23,-.045,sin(a)*.23),.008]],C(0xc42a20),4)
			palla(o,Vector3(-.03,.205,0),Vector3.ONE*.04,C(0xd8382a),.35,3); filo(o,[[Vector3(.1,.09,.165),.005],[Vector3(.13,.03,.195),.005]],C(0x5a7ab0),4); filo(o,[[Vector3(.08,.04,.19),.005],[Vector3(.15,.075,.15),.005]],C(0x5a7ab0),4)
		"masciaro": # boccetta scura, olio verde, erbe legate al collo
			tornio(l,[[-.24,.1,0x2f6a1a],[-.2,.13,0x4a8a22],[-.08,.135,0x6fb82e],[-.02,.1,0x9ad848]],12); tornio(v,[[-.27,.12,0x2a3a24],[-.24,.155,0x2a3a24],[-.07,.16,0x34482c],[.03,.1,0x34482c],[.08,.05,0x34482c],[.18,.046,0x34482c],[.19,.066,0x3c5232],[.215,.066,0x3c5232]],16)
			for i in v.c.size(): v.c[i].a=.45
			tornio(o,[[.18,.04,0x8a5c32],[.27,.05,0xa87848],[.285,.04,0x8a5c32]],9,.05); for i in 3: cerchio(o,Vector3(0,.09+i*.016,0),Basis(Vector3.RIGHT,PI/2),.056,.009,C(0x7a2418),12)
			for i in 7: var a:=-.5+i*.17; filo(o,[[Vector3(.05,.11,.03),.005],[Vector3(.12+.02*sin(i),.05-.02*i,.06+a*.1),.006],[Vector3(.15+.03*cos(i*2.0),-.05-.014*i,.05+a*.2),.01,.016],[Vector3(.16+.03*cos(i*2.0),-.09-.014*i,.05+a*.22),.002]],C([0x5a7a3a,0x7a8a48,0x8a6a9a][i%3]),4)
		"freccia": # torna indietro su se stessa
			var L:=[[Vector3(-.16,-.36,0),.013],[Vector3(-.16,.05,0),.013]]; for i in 9: var a:=PI-i*PI/8; L.append([Vector3(cos(a)*.16,.12+sin(a)*.17,0),.013])
			L.append([Vector3(.16,.03,0),.013]); L.append([Vector3(.16,-.16,0),.013]); filo(o,L,C(0xa87c48),7); var q:=Vector3(.16,-.16,0)
			m.tubo([[0,.014,.012],[-.03,.055,.012],[-.1,.035,.01],[-.19,.001,.001]].map(func(e): return [q+Vector3(0,e[0],0),Vector3(0,0,-e[2]),Vector3(-e[1],0,0),C(0xc8ccd0)]),4); cerchio(o,q,Basis(Vector3.RIGHT,PI/2),.016,.008,C(0xd9c79a),8)
			for j in 3: var a:=j*TAU/3+.4; var d:=Vector3(cos(a),0,sin(a)); for i in 5: cubo(o,Vector3(-.16,-.33+i*.034,0)+d*.033,Vector3(.045-.004*i,.03,.006),C([0xe8e0d0,0xb8281c][j%2]),Basis(Vector3.UP,-a)*Basis(Vector3.BACK,.5))
		"occhio": # di cristallo, come quelli dei pupi
			palla(o,Vector3.ZERO,Vector3.ONE*.2,C(0xf4efe6),0,0,3); var B:=Basis(Vector3.RIGHT,PI/2); tornio(l,[[.172,.108,0x16344a],[.184,.098,0x2f7fb0],[.196,.07,0x58b4d8],[.203,.045,0x8adcf0]],20,0,Transform3D(B,Vector3.ZERO),false); tornio(l,[[.2,.046,0x07080c],[.209,.03,0x07080c]],16,0,Transform3D(B,Vector3.ZERO)); palla(l,Vector3(-.05,.06,.198),Vector3(.022,.022,.01),C(0xffffff),0,0,1)
			tornio(m,[[-.225,.06,0xb08a3c],[-.19,.1,0xc99a45],[-.15,.14,0xc99a45],[-.145,.12,0x8a6424]],16,0,Transform3D(B,Vector3.ZERO)); cerchio(m,Vector3(0,0,-.25),Basis(Vector3.UP,PI/2),.035,.009,C(0xc99a45),10)
			for i in 6: var a:=i*1.05+.3; filo(o,[[Vector3(cos(a)*.19,sin(a)*.19,.05),.003],[Vector3(cos(a+.15)*.165,sin(a+.15)*.165,.11),.0025],[Vector3(cos(a+.05)*.14,sin(a+.05)*.14,.144),.0015]],C(0xb03428),3)
		"bronzo": # lo scudo tondo di Diomede
			var B:=Basis(Vector3.RIGHT,PI/2-.25); tornio(m,[[-.03,.33,0x6f4a1e],[.0,.345,0xa87430],[.025,.33,0xc08a3c],[.02,.285,0x8f5f26],[.055,.26,0xb8823a],[.095,.17,0xc8924a],[.1,.15,0x8f5f26],[.115,.1,0xc8924a],[.15,.06,0xd8a458],[.165,.02,0xe6b868]],28,0,Transform3D(B,Vector3.ZERO))
			for i in 16: var a:=i*TAU/16; palla(m,B*Vector3(cos(a)*.31,.03,sin(a)*.31),Vector3.ONE*.014,C(0xe6b868),0,0,0)
			for i in 8: var a:=i*TAU/8; filo(m,[[B*Vector3(cos(a)*.13,.118,sin(a)*.13),.007],[B*Vector3(cos(a+.2)*.19,.1,sin(a+.2)*.19),.008],[B*Vector3(cos(a)*.25,.068,sin(a)*.25),.005]],C(0x5f8a72),5)
		"pelle": # il vello ripiegato, con le corna
			var n:=90; for i in n: var u:=(i+.5)/n; var a:=i*2.4; var r:=sqrt(1-pow(2*u-1,2)); palla(o,Vector3(cos(a)*r*.25,(2*u-1)*.15-.07,sin(a)*r*.18),Vector3.ONE*(.055+.014*sin(i*2.3)),C([0x1c1a20,0x26232b,0x15141a,0x302c36][i%4]),.25,i,0)
			palla(o,Vector3(0,.1,.06),Vector3(.1,.08,.12),C(0x26232b),.1,3); filo(o,[[Vector3(0,.12,.12),.07],[Vector3(0,.07,.22),.05],[Vector3(0,.03,.27),.035]],C(0x3a3440),8)
			for s in [-1,1]:
				var L:=[]; for i in 19: var u:=i/18.0; var a:=.6+u*5.4; var R:=.045+.085*(1-u*.72); L.append([Vector3(s*(.075+.05*u+R*.55*maxf(0,sin(a*.5))),.15+sin(a)*R,.06-cos(a)*R),.034*(1-u*.88),.034*(1-u*.88),C(0xcdb98e if i%2 else 0xa8946a)])
				filo(o,L,C(0xc9b68c),8); filo(o,[[Vector3(s*.05,.12,.1),.02],[Vector3(s*.13,.09,.12),.012,.026],[Vector3(s*.17,.06,.13),.003]],C(0x26232b),6)
				filo(o,[[Vector3(s*.16,-.15,.1),.035],[Vector3(s*.24,-.22,.14),.026],[Vector3(s*.27,-.28,.15),.022]],C(0x1c1a20),6); palla(o,Vector3(s*.275,-.3,.155),Vector3(.022,.02,.03),C(0x4a3c32),0,0,0)
		"serraglia": # la pietra che chiude il cono: tonda sotto, piatta sopra, una croce di calce
			for i in 3: o.tubo([[Vector3(0,-.12+i*.09,0),Vector3(0,0,.15+.035*i),Vector3(.15+.035*i,0,0),C(0x9a9284)],[Vector3(0,-.03+i*.09,0),Vector3(0,0,.17+.035*i),Vector3(.17+.035*i,0,0),C(0xaaa292)]],9)
			o.scatola(Transform3D(Basis(),Vector3(0,.155,0)),Vector3(.26,.012,.045),C(0xf2ede2)); o.scatola(Transform3D(Basis(),Vector3(0,.155,0)),Vector3(.045,.012,.26),C(0xf2ede2))
		"campanaccio": # di lamiera piegata, col collare di cuoio
			m.tubo([[-.24,.16,.115,0x8a5f30],[-.22,.155,.11,0xa8783e],[.0,.125,.085,0xb8864a],[.09,.1,.06,0xa8783e],[.11,.06,.03,0x8a5f30]].map(func(e): return [Vector3(0,e[0],0),Vector3(0,0,e[2]),Vector3(e[1],0,0),C(e[3])]),12,false,true,0,.55); o.tubo([[-.238,.15,.105,0x2a1c12],[-.05,.11,.075,0x1c120c]].map(func(e): return [Vector3(0,e[0],0),Vector3(0,0,e[2]),Vector3(e[1],0,0),C(e[3])]),12,true,false,0,.55)
			for s in [-1,1]: for y in [-.14,-.04,.05]: palla(m,Vector3(s*(.135-.13*(y+.14)),y,0),Vector3(.016,.016,.016),C(0xd8b070),0,0,0)
			filo(m,[[Vector3(0,-.18,0),.01],[Vector3(.02,-.27,.01),.012]],C(0x5a504a),6); palla(m,Vector3(.022,-.285,.01),Vector3.ONE*.032,C(0x6a5f56),.1,1); cerchio(m,Vector3(0,.13,0),Basis(),.045,.011,C(0x6a5f56),12)
			cerchio(o,Vector3(0,.3,0),Basis(Vector3.UP,PI/2),.15,.007,C(0x6a3c22),20,0,TAU,4,.03); cubo(m,Vector3(0,.44,.05),Vector3(.075,.05,.03),C(0xc99a45),Basis(Vector3.RIGHT,.4))
		_: palla(o,Vector3.ZERO,Vector3.ONE*.2,C(0xff00ff))
