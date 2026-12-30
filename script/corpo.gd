class_name Corpo
# Corpi low poly con pelle vera: anelli attorno alle ossa dello scheletro, pesati alle giunture
static func C(h:int)->Color: return Geo.col(h)
static func W(sk:Skeleton3D,d:Dictionary)->Dictionary:
	var o:={}
	for k in d: o[sk.find_bone(k)]=float(d[k])
	return o
static func fai(sk:Skeleton3D,t:String)->Dictionary:
	var g:=Geo.new(true,hash(t)); var st:=t!="brigante"; var bo:=t=="pizzomunno"
	g.varia=.07 if st else .045
	var irr:=.035 if st else 0.0; var K:=1.22 if bo else 1.13 if st else 1.0
	var c:={cam=C(0xe6dfd0),gil=C(0x30201f),fas=C(0x9c1f1a),cal=C(0x2a2631),sti=C(0x19120f),pel=C(0xb27a58),cin=C(0x5a3a22)}
	if st: c={cam=C(0xe2d8c2),gil=C(0xd6cab0),fas=C(0xc4b592),cal=C(0xcdbf9f),sti=C(0xb8a888),pel=C(0xe9e0cd),cin=C(0xa89878)}
	if st and not bo:
		for k in c: c[k]=(c[k] as Color).lerp(C(0x9a968c),.25)
	var w:=func(d): return W(sk,d)
	var Y:=func(y,rx,rz,z,k,d): return [Vector3(0,y,z),Vector3(0,0,rz*K),Vector3(rx*K,0,0),k,w.call(d)]
	# busto
	g.tubo([Y.call(.83,.15,.115,-.02,c.cal,{pelvis=1}),Y.call(.93,.17,.125,-.03,c.cal,{pelvis=1}),Y.call(1.0,.158,.122,-.025,c.fas,{pelvis=.75,spine_01=.25}),
		Y.call(1.075,.152,.118,-.015,c.fas,{pelvis=.25,spine_01=.75}),Y.call(1.1,.15,.115,-.012,c.gil,{spine_01=1}),Y.call(1.18,.162,.12,-.01,c.gil,{spine_01=.4,spine_02=.6}),
		Y.call(1.29,.19,.132,-.012,c.gil,{spine_02=.5,spine_03=.5}),Y.call(1.39,.2,.13,-.025,c.gil,{spine_03=1}),Y.call(1.46,.165,.11,-.04,c.cam,{spine_03=1}),
		Y.call(1.505,.08,.075,-.025,c.pel,{spine_03=.6,neck_01=.4})],12,true,true,irr)
	g.tubo([Y.call(1.48,.062,.065,-.02,c.pel,{spine_03=.3,neck_01=.7}),Y.call(1.55,.054,.06,-.005,c.pel,{neck_01=1}),Y.call(1.6,.055,.062,.005,c.pel,{neck_01=.3,Head=.7})],8)
	# testa
	var H=w.call({Head=1}); var h:=func(y,rx,rz,z): return [Vector3(0,y,z),Vector3(0,0,rz),Vector3(rx,0,0),c.pel,H]
	var kt:=1.1 if st else 1.0
	g.tubo([h.call(1.565,.036*kt,.042*kt,.05),h.call(1.59,.058*kt,.07*kt,.035),h.call(1.635,.07*kt,.09*kt,.022),h.call(1.69,.077*kt,.098*kt,.012),h.call(1.745,.076*kt,.097*kt,.004),h.call(1.79,.06*kt,.08*kt,-.004),h.call(1.815,.03*kt,.04*kt,-.008)],10,true,true,irr*.5)
	var T:=func(x,y,z,rx=0.0,ry=0.0,rz=0.0): return Transform3D(Basis.from_euler(Vector3(rx,ry,rz)),Vector3(x,y,z))
	g.scatola(T.call(0,1.672,.117,-.32),Vector3(.026,.062,.036),c.pel,H,.55) # naso
	g.scatola(T.call(0,1.71,.1),Vector3(.115,.014,.03),(c.pel as Color).darkened(.12) if st else C(0x1d1210),H) # ciglia
	for s in [-1,1]:
		g.scatola(T.call(s*.032,1.69,.1),Vector3(.024,.013,.02),Color(0,0,0,0) if st else C(0x0e0a0c),H)
		g.scatola(T.call(s*.079,1.68,.0),Vector3(.018,.05,.03),c.pel,H)
	# braccia
	for s in [-1,1]:
		var L:="l" if s>0 else "r"
		var A:=func(x,r1,r2,k,d,z=-.07,y=1.44):
			var e:={}
			for q in d: e[q if q in ["spine_03"] else q+"_"+L]=d[q]
			return [Vector3(s*x,y,z),Vector3(0,r1*K,0),Vector3(0,0,r2*K)*s,k,w.call(e)]
		var gonf:=1.0 if st else 1.22
		g.tubo([A.call(.1,.085,.085,c.cam,{clavicle=.5,spine_03=.5},-.05,1.425),A.call(.17,.082,.085,c.cam,{clavicle=.55,upperarm=.45},-.066,1.44),A.call(.225,.075*gonf,.075*gonf,c.cam,{upperarm=1}),
			A.call(.32,.066*gonf,.066*gonf,c.cam,{upperarm=1}),A.call(.42,.056*gonf,.056*gonf,c.cam,{upperarm=.85,lowerarm=.15}),A.call(.47,.054*gonf,.055*gonf,c.cam,{upperarm=.5,lowerarm=.5}),
			A.call(.52,.056*gonf,.056*gonf,c.cam,{upperarm=.12,lowerarm=.88}),A.call(.6,.05*gonf*(1 if st else 1.12),.05*gonf*(1 if st else 1.12),c.cam,{lowerarm=1}),A.call(.645,.04,.04,c.cin,{lowerarm=1}),A.call(.7,.036,.036,c.cin,{lowerarm=1}),A.call(.725,.03,.029,c.pel,{lowerarm=.6,hand=.4})],8,true,true,irr)
		g.tubo([A.call(.715,.022,.028,c.pel,{lowerarm=.4,hand=.6}),A.call(.76,.02,.043,c.pel,{hand=1}),A.call(.81,.018,.046,c.pel,{hand=1}),A.call(.85,.013,.04,c.pel,{hand=1})],6)
		for f in ["index","middle","ring","pinky","thumb"]:
			var R:=[]; var n1:=sk.find_bone("%s_01_%s"%[f,L]); if n1<0: continue
			var p0:=sk.get_bone_global_rest(n1).origin; var pp:=p0; var dir:=Vector3(s,0,0)
			for j in 3:
				var b:=sk.find_bone("%s_0%d_%s"%[f,j+1,L]); var p:=sk.get_bone_global_rest(b).origin
				dir=sk.get_bone_global_rest(b).basis.y.normalized(); var u:=dir.cross(Vector3.UP).normalized(); var r:=(.0115-.0012*j)*(1.35 if st else 1.12)
				R.append([p,u.cross(dir)*r,u*r,c.pel,{b:1.0} if j==0 else {b:.5,sk.find_bone("%s_0%d_%s"%[f,j,L]):.5}]); pp=p
				if j==2: R.append([p+dir*.026,u.cross(dir)*r*.7,u*r*.7,c.pel,{b:1.0}])
			g.tubo(R,5)
		# gambe
		var G:=func(y,r1,r2,k,d,z=0.0,x=.09):
			var e:={}
			for q in d: e[q if q=="pelvis" else q+"_"+L]=d[q]
			return [Vector3(s*x,y,z),Vector3(0,0,r2*K),Vector3(r1*K,0,0),k,w.call(e)]
		g.tubo([G.call(.06,.043,.055,c.sti,{foot=1},-.03),G.call(.12,.044,.052,c.sti,{foot=.5,calf=.5},-.036),G.call(.2,.05,.056,c.sti,{calf=1},-.034),G.call(.33,.062,.068,c.sti,{calf=1},-.028),G.call(.43,.066,.07,c.sti,{calf=1},-.01),
			G.call(.445,.074,.078,c.sti,{calf=.9,thigh=.1},-.006),G.call(.47,.06,.066,c.cal,{calf=.75,thigh=.25}),G.call(.53,.064,.07,c.cal,{calf=.5,thigh=.5}),G.call(.59,.068,.075,c.cal,{calf=.15,thigh=.85}),
			G.call(.72,.081,.09,c.cal,{thigh=1}),G.call(.85,.092,.1,c.cal,{thigh=.9,pelvis=.1},-.01),G.call(.95,.09,.098,c.cal,{thigh=.35,pelvis=.65},-.02,.08)],8,true,true,irr)
		var F:=func(z,rx,h2,d): return [Vector3(s*.092,h2*.5,z),Vector3(rx,0,0),Vector3(0,h2*.5,0),c.sti,w.call(d)]
		g.tubo([F.call(-.1,.034,.075,{("foot_"+L):1}),F.call(-.05,.042,.1,{("foot_"+L):1}),F.call(.03,.045,.1,{("foot_"+L):1}),F.call(.1,.05,.068,{("foot_"+L):.5,("ball_"+L):.5}),F.call(.17,.042,.05,{("ball_"+L):1}),F.call(.2,.022,.034,{("ball_"+L):1})],8,true,true,0,.35)
	# falda della giacca o del gonnellino di pietra
	var falda:=func(k,lun,al):
		var R:=[]
		for j in 5:
			var u:float=j/4.0; R.append([Vector3(0,1.03-u*lun,-.025),Vector3(0,0,(.128+u*al)*K),Vector3((.165+u*al*.9)*K,0,0),k,{}])
		var P:=[]
		for a in R:
			var q:=[]
			for i in 14: var an:=TAU*(i+.5)/14; q.append(a[0]+a[1]*cos(an)+a[2]*sin(an))
			P.append(q)
		var ww:=func(p:Vector3,u:float):
			var l:=smoothstep(-.09,.09,p.x); return w.call({pelvis=1-u*.75,thigh_l=u*.75*l+.001,thigh_r=u*.75*(1-l)+.001})
		for j in 4:
			for i in 14:
				if i==13 or i==0 and j>0 and not st: continue # spacco davanti
				var e:=(i+1)%14; var a=P[j][i]; var b=P[j][e]; var d=P[j+1][i]; var f=P[j+1][e]; var u0:=j/4.0; var u1:=(j+1)/4.0
				for z in [[a,b,d,u0,u0,u1],[b,f,d,u0,u1,u1]]:
					g.tri(z[0],z[1],z[2],k,[ww.call(z[0],z[3]),ww.call(z[1],z[4]),ww.call(z[2],z[5])]); g.tri(z[0],z[2],z[1],k,[ww.call(z[0],z[3]),ww.call(z[2],z[5]),ww.call(z[1],z[4])])
	if t=="brigante":
		falda.call(C(0x2c1d1d),.34,.05)
		var neri:=C(0x171216)
		# cappello a pan di zucchero, col nastro e la penna
		var hh:=func(y,r,z,k,q=1.0): return [Vector3(0,y,z),Vector3(0,(-.05 if r>.12 else 0.0)*r,r*1.04),Vector3(r*q,0,0),k,H]
		g.tubo([hh.call(1.748,.1,-.004,neri),hh.call(1.742,.215,-.004,neri),hh.call(1.757,.218,-.004,neri),hh.call(1.768,.104,-.004,C(0xa3221c)),hh.call(1.8,.101,-.006,neri),hh.call(1.88,.085,-.014,neri),hh.call(1.925,.055,-.02,neri)],14)
		g.tubo([[Vector3(-.1,1.78,-.03),Vector3(0,0,.006),Vector3(.004,0,0),C(0xd8cbb0),H],[Vector3(-.13,1.9,-.08),Vector3(0,0,.024),Vector3(.004,0,0),C(0xc4b694),H],[Vector3(-.135,2.02,-.17),Vector3(0,0,.02),Vector3(.003,0,0),C(0xa3221c),H],[Vector3(-.12,2.08,-.24),Vector3(0,0,.003),Vector3(.002,0,0),C(0xa3221c),H]],4)
		# capelli, barba, baffi, fazzoletto
		g.tubo([[Vector3(0,1.59,-.055),Vector3(0,0,.045),Vector3(.062,0,0),neri,H],[Vector3(0,1.66,-.03),Vector3(0,0,.075),Vector3(.083,0,0),neri,H],[Vector3(0,1.75,-.02),Vector3(0,0,.085),Vector3(.082,0,0),neri,H]],9)
		g.scatola(T.call(0,1.578,.085,.25),Vector3(.075,.055,.05),neri,H,1.25); g.scatola(T.call(0,1.636,.112),Vector3(.075,.014,.022),neri,H)
		for s in [-1,1]: g.scatola(T.call(s*.062,1.61,.055,0,0,s*.1),Vector3(.02,.09,.05),neri,H)
		g.tubo([Y.call(1.455,.1,.105,-.02,C(0xa3221c),{spine_03=1}),Y.call(1.49,.088,.092,-.015,C(0xb52a22),{spine_03=.8,neck_01=.2}),Y.call(1.53,.066,.07,-.008,C(0xa3221c),{neck_01=1})],10)
		g.scatola(T.call(.0,1.41,.115,-.15,0,.785),Vector3(.1,.1,.02),C(0xb52a22),w.call({spine_03=1}))
		# bandoliera e fibbia
		for i in 9:
			var u:=i/8.0; g.scatola(T.call(lerpf(-.13,.13,u),lerpf(1.4,1.08,u),.108+.022*sin(u*PI),0,0,.72),Vector3(.045,.062,.014),C(0x6b4426),w.call({spine_03=1-u,spine_01=u+.001}))
			if i%2: g.scatola(T.call(lerpf(-.13,.13,u),lerpf(1.4,1.08,u),.12+.022*sin(u*PI),0,0,.72),Vector3(.014,.03,.014),C(0xd2a04a),w.call({spine_03=1-u,spine_01=u+.001}))
		g.scatola(T.call(-.05,1.045,.105),Vector3(.05,.05,.02),C(0xd2a04a),w.call({spine_01=1}))
	else:
		falda.call(c.cal,.3,.06)
		# rete da pesca: due fasci di corde che si incrociano sul busto
		var fune:=C(0x4d5a5c); var giri:=11 if bo else 8
		for e in [-1,1]:
			for i in giri:
				var a0:=TAU*i/giri; var R:=[]
				for j in 6:
					var u:=j/5.0; var y:=lerpf(1.43,1.02,u); var a:float=a0+e*u*1.25; var rx:float=lerpf(.196,.18,u)+.026*sin(u*PI); var rz:float=lerpf(.142,.142,u)+.016*sin(u*PI)
					R.append([Vector3(sin(a)*rx*K,y,cos(a)*rz*K-.02),Vector3(0,.0075,0),Vector3(cos(a),0,-sin(a))*.0075,fune,w.call({spine_03=1-u,spine_01=u+.001})])
				g.tubo(R,4)
			for i in 5: g.sasso(T.call(rngf(g,-.16,.16)*K,1.03,.12*K).scaled_local(Vector3.ONE*.024),C(0xb06a34),0,0,0,w.call({pelvis=1}))
		# denti di cane e alghe secche: il mare gli e' cresciuto addosso
		for i in (46 if bo else 20):
			var a:=g.rng.randf()*TAU; var y:=g.rng.randf_range(.95,1.42); var b:="spine_03" if y>1.25 else "spine_01"
			g.sasso(T.call(sin(a)*.18*K,y,cos(a)*.125*K-.02,a).scaled_local(Vector3.ONE*g.rng.randf_range(.012,.028)),[C(0xf4eee0),C(0x7f8f86),C(0xa9b3a6)][i%3],0,.2,i,w.call({b:1}))
		if bo: # barba e capelli di pietra, a ciocche
			for i in 13:
				var a:=lerpf(-1.25,1.25,i/12.0); var l:=.2-.09*absf(a); g.tubo([[Vector3(sin(a)*.068,1.625,.02+cos(a)*.075),Vector3(0,0,.018),Vector3(.018,0,0),c.gil,H],[Vector3(sin(a)*.06,1.625-l*.6,.045+cos(a)*.085),Vector3(0,0,.016),Vector3(.015,0,0),c.gil,H],[Vector3(sin(a)*.035,1.625-l,.06+cos(a)*.07),Vector3(0,0,.004),Vector3(.004,0,0),c.gil,H]].map(func(q): return [q[0],q[2],q[1],q[3],q[4]]),4)
			for i in 26:
				var a:=TAU*i/26.0; if cos(a)>.62: continue
				g.tubo([[Vector3(sin(a)*.05,1.815,cos(a)*.06-.01),Vector3(0,0,.02),Vector3(.02,0,0),c.cam,H],[Vector3(sin(a)*.095,1.73,cos(a)*.115-.015),Vector3(0,0,.02),Vector3(.02,0,0),c.cam,H],[Vector3(sin(a)*.1,1.6-.05*(i%3),cos(a)*.11-.03),Vector3(0,0,.006),Vector3(.006,0,0),c.cam,H]].map(func(q): return [q[0],q[2],q[1],q[3],q[4]]),4)
			for s in [-1,1]: # spallacci di roccia
				for i in 4: g.sasso(T.call(s*(.17+i*.03),1.5-i*.028,-.06,i,s*i).scaled_local(Vector3(.1,.05,.105)*(1-i*.1)),c.cam,1,.2,i+s*9,w.call({("upperarm_"+("l" if s>0 else "r")):.6,("clavicle_"+("l" if s>0 else "r")):.4}))
		else: # berretto da marinaio
			g.tubo([[Vector3(0,1.735,-.005),Vector3(0,0,.112),Vector3(.092,0,0),C(0x8f9c9a),H],[Vector3(0,1.775,-.01),Vector3(0,0,.115),Vector3(.095,0,0),C(0x7e8c8b),H],[Vector3(0,1.84,-.03),Vector3(0,0,.08),Vector3(.07,0,0),C(0x7e8c8b),H],[Vector3(.02,1.88,-.08),Vector3(0,0,.03),Vector3(.03,0,0),C(0x7e8c8b),H]],9,true,true,.05)
	var mat:=ShaderMaterial.new(); mat.shader=load("res://shader/personaggio.gdshader"); mat.set_shader_parameter("pietra",1.0 if st else 0.0); mat.set_shader_parameter("occhi",Color(.35,1.6,2.0) if bo else Color(1.7,.75,.25))
	var mi:=MeshInstance3D.new(); mi.name="Corpo"; mi.mesh=g.mesh(mat); sk.add_child(mi); mi.skin=sk.create_skin_from_rest_transforms(); mi.skeleton=NodePath("..")
	return {mesh=mi,mat=mat}
static func rngf(g:Geo,a:float,b:float)->float: return g.rng.randf_range(a,b)
static func arma(sk:Skeleton3D,t:String)->Dictionary:
	var at:=BoneAttachment3D.new(); at.bone_name="hand_r"; sk.add_child(at); at.name="Mano"
	var g:=Geo.new(false,5); g.varia=.03
	var Z:=func(z,a,b,k,y=0.0): return [Vector3(0,.085+y,z),Vector3(a,0,0),Vector3(0,b,0),k]
	var mat:=StandardMaterial3D.new(); mat.vertex_color_use_as_albedo=true; var pun:=1.25; var base:=.1
	if t=="brigante": # spada normanna
		g.tubo([Z.call(-.1,.014,.014,C(0x3a2220)),Z.call(.085,.013,.015,C(0x3a2220))],6); g.sasso(Transform3D(Basis().scaled(Vector3(.024,.03,.024)),Vector3(0,.085,-.115)),C(0xcf9c46),1,0)
		g.tubo([Z.call(.085,.012,.115,C(0xcf9c46)),Z.call(.098,.016,.12,C(0xe0b25c)),Z.call(.112,.012,.112,C(0xcf9c46))],4,true,true,0,0)
		var L:=C(0xcfd6da)
		g.tubo([Z.call(.11,.008,.034,L),Z.call(.8,.0065,.028,L),Z.call(1.12,.005,.022,L),Z.call(1.25,.0005,.001,L)],4,true,true,0,0)
		mat.metallic=.85; mat.roughness=.28
	else: # remo
		var l:=C(0x7d5f3d); var bo:=t=="pizzomunno"; pun=1.95 if bo else 1.7; base=.5
		g.varia=.1; g.tubo([Z.call(-.55,.016,.016,l),Z.call(.2,.021,.021,l),Z.call(1.05,.02,.02,l),Z.call(1.2,.018,.06,l),Z.call(1.4,.014,.105,l),Z.call(pun-.05,.012,.11,l),Z.call(pun,.008,.085,l)],6,true,true,.04)
		for z in [.0,.35,1.1]: g.tubo([Z.call(z,.026,.026,C(0x4d5a5c)),Z.call(z+.05,.026,.026,C(0x4d5a5c))],6)
		for i in 9: g.sasso(Transform3D(Basis().scaled(Vector3.ONE*g.rng.randf_range(.012,.022)),Vector3(.015*(1 if i%2 else -1),.085+g.rng.randf_range(-.08,.08),g.rng.randf_range(1.2,pun-.05))),C(0xe8e2d2),0,.2,i)
		mat.roughness=.85
	var mi:=MeshInstance3D.new(); mi.mesh=g.mesh(mat); at.add_child(mi); return {nodo=at,mat=mat,base=Vector3(0,.085,base),punta=Vector3(0,.085,pun)}
