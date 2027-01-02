class_name Tiri extends Node3D
# Colpi a distanza ed effetti a terra: proiettili, massi, cerchi che scoppiano, anelli, cavalcate e onde
var g; var L:=[]; var PILE:={}; var galT:=1.2; var CAV:Mesh; var TORO:Mesh; var STO:Mesh; var ASTE:={}; var ONDA:Mesh; var palla:Mesh; var gal_detto:=false; var giro:=0
func pulisci():
	for s in L: s.n.queue_free(); if s.k=="cav" and is_instance_valid(s.r): s.r.queue_free()
	L=[]
static func tinta(e)->Array:
	if e==null: return ["acqua",Color(.2,.9,1.6)]
	if e is Nemico and e.colpo!="": return {acqua=["acqua",Color(.15,.8,1.5)],brace=["brace",Color(1.7,.5,.12)],pietra=["pietra",Color(1.5,.55,.18)]}[e.colpo]
	if e.tipo in ["pizzomunno","pietra","galeotto","cavaliere","rotari","orco","carceriere"]: return ["pietra",Color(1.5,.55,.18)]
	if e.tipo=="scazzamurill": return ["sedia",Color(1.7,.36,.3)]
	if e.tipo=="calcante": return ["brace",Color(1.1,.5,1.9)]
	return ["acqua",Color(.15,.8,1.5)] if e.tipo in ["leucasia","sirena","dama","frate","serpe","pescecane","tauro","prelato","uriano"] else ["acqua",Color(.75,1.5,.25)] if e.tipo in ["cavalletta","locusta"] else ["brace",Color(1.7,.24,.12)]
func _anello(disco:bool,c:Color)->MeshInstance3D:
	var m:=MeshInstance3D.new(); var s:=ShaderMaterial.new(); s.shader=load("res://shader/anello.gdshader"); s.set_shader_parameter("colore",Vector3(c.r,c.g,c.b)); s.set_shader_parameter("disco",1.0 if disco else 0.0)
	if disco: var q:=PlaneMesh.new(); q.size=Vector2(2,2); m.mesh=q
	else: var q:=CylinderMesh.new(); q.top_radius=1; q.bottom_radius=1; q.height=1; q.cap_top=false; q.cap_bottom=false; q.radial_segments=56; q.rings=0; m.mesh=q
	m.material_override=s; m.cast_shadow=0; add_child(m); return m
func suolo(x:float,z:float)->Vector3: return Vector3(x,g.T.quota(x,z),z)
func onda(p:Vector3,r:float,c:Color): var n:=_anello(false,c); n.position=suolo(p.x,p.z); L.append({k="onda",n=n,r=r,l=.45,e=null}); g.scuoti(.4); g.sfx("boom",1,0,n.position)
func pila(k:String)->Mesh:
	if PILE.has(k): return PILE[k]
	if k=="sedia": # cadono le sedie di chi dorme
		var s:=SurfaceTool.new(); s.append_from(Aria._sedia(),0,Transform3D(Basis(Vector3.RIGHT,.35).scaled(Vector3.ONE*2.3),Vector3(0,.1,0))); var ms:=StandardMaterial3D.new(); ms.vertex_color_use_as_albedo=true; ms.roughness=.9; s.set_material(ms); PILE[k]=s.commit(); return PILE[k]
	var q:=Geo.new(false,7); q.varia=.08; var C:Array={pietra=[0xe9e0cd,0xcdbf9f],acqua=[0x5fc4d0,0xf2fbff],brace=[0xd8562c,0x5a1a14]}[k]; var m:Material=load("res://materiali/roccia.tres")
	if k!="pietra": m=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.25 if k=="acqua" else .9; m.emission_enabled=true; m.emission=Color(.03,.2,.26) if k=="acqua" else Color(.7,.12,.02)
	for i in 6: var a:=i*1.26; q.cono(Transform3D(Basis.from_euler(Vector3(sin(a)*.32,a,-cos(a)*.32)),Vector3(cos(a)*.45,-.3,sin(a)*.45) if i<5 else Vector3(0,-.3,0)),.36 if i<5 else .5,.02,q.rng.randf_range(1.5,2.3) if i<5 else 2.9,Geo.col(C[i%2]),5)
	PILE[k]=q.mesh(m); return PILE[k]
func cerchio(e,x:float,z:float,w:float,dm:float,rg:=1.5):
	if not g.T.dentro(x,z): return
	var t:=tinta(e); var n:=Node3D.new(); add_child(n); n.position=suolo(x,z); var d:=_anello(true,t[1]); d.reparent(n,false); d.position=Vector3.UP*.12; d.scale=Vector3.ONE*rg; var pi:=MeshInstance3D.new(); pi.mesh=pila(t[0]); pi.rotation.y=randf()*6; n.add_child(pi); pi.visible=false; L.append({k="zona",n=n,d=d,pi=pi,w=w,w0=w,l=.75,dm=dm,rg=rg,e=e,c=t})
func effetto(e,f:Dictionary,dm:float):
	if f.t=="eco": g.sfx("bell",1,-4,e.position); cerchio(e,e.position.x+sin(e.yaw)*2.2,e.position.z+cos(e.yaw)*2.2,.85,dm*.8,2.3); return
	if f.t=="anello": var n:=_anello(false,tinta(e)[1]); n.position=suolo(e.position.x,e.position.z); var v:float=f.get("v",8.5); var l:float=f.get("max",14.0)/v; L.append({k="anello",n=n,g=.6,v=v,l=l,l0=l,dm=dm,e=e,preso=false}); g.sfx("boom",1,0,e.position); g.scuoti(.35); g.polvere(e.position,20,1.5); return
	for i in int(f.n): var a:=randf()*TAU; var r:float=randf_range(.9,1)*f.get("sp",0.0)*(.45+.55*(i%2)) if i else 0.0; cerchio(e,g.P.position.x+sin(a)*r,g.P.position.z+cos(a)*r,.95+i*f.get("passo",.09),dm*.85)
	g.sfx("charge")
func spara(e,h:Dictionary,dm:float):
	var o:Vector3=e.mid(1.55)+Vector3(sin(e.yaw),0,cos(e.yaw))*.8; var q:Vector3=(g.P.position+Vector3.UP*1.1-o).normalized(); var fan:=int(h.get("fan",1)); var giro:=h.has("giro"); var masso:=h.has("masso"); var fre:=h.has("freccia"); var lan:=h.has("lancia"); var asta:=fre or lan or h.has("scure"); var c:Color=tinta(e)[1]
	for i in fan:
		var n:=MeshInstance3D.new(); add_child(n); n.position=o; var r:=.55 if masso else .3
		if masso: n.mesh=_sasso(i)
		elif h.has("gioco"): n.mesh=Modelli.mesh("strummolo"); n.scale=Vector3.ONE*(1.5+.5*e.scala)
		elif asta: n.mesh=_asta("freccia" if fre else "lancia" if lan else "scure")
		else:
			if palla==null: var m:=SphereMesh.new(); m.radius=.2; m.height=.4; m.radial_segments=8; m.rings=4; palla=m
			n.mesh=palla; var m:=StandardMaterial3D.new(); m.shading_mode=0; m.albedo_color=Color(c.r*1.6+.6,c.g*1.6+.6,c.b*1.6+.6); m.disable_fog=true; n.material_override=m; n.cast_shadow=0
			if fan<6: var lu:=OmniLight3D.new(); lu.light_color=c.lerp(Color.WHITE,.2).clamp(); lu.light_energy=1.4; lu.omni_range=4.5; n.add_child(lu)
		var w:=(i/float(fan)*TAU+(int(e.hi)%2)*.31) if giro else (i-(fan-1)/2.0)*.3; var v:=q.rotated(Vector3.UP,w); if giro and i: v.y=0
		L.append({k="palla",n=n,v=v*(9.0 if giro else 13.0),l=3.0,dm=dm*.8,e=e,own=false,masso=masso,r=r+.45,c=c})
		if fre: L[-1].freccia=1; L[-1].torna=false; L[-1].v=v*16.0; n.look_at(o+v,Vector3.UP,true)
		elif lan: L[-1].v=v*19.0; L[-1].r=.7; n.look_at(o+v,Vector3.UP,true)
		elif asta: L[-1].gira=1
		elif h.has("gioco"): L[-1].gira=2
	g.sfx("swing",.5 if masso else 1.7,0,o)
func _asta(k:String)->Mesh:
	if ASTE.has(k): return ASTE[k]
	var q:=Geo.new(false,2); var Le:=Geo.col(0x6b4a2c); var F:=Geo.col(0xc9ced2); var X:=func(z,rx,ry,c): return [Vector3(0,0,z),Vector3(rx,0,0),Vector3(0,ry,0),c]
	if k=="freccia": # la punta e' bagnata di veleno
		q.tubo([X.call(-.75,.022,.022,Le),X.call(.55,.022,.022,Le)],5); q.tubo([X.call(.5,.09,.02,Geo.col(0x5f8a3a)),X.call(.82,.002,.002,Geo.col(0x9fd45a))],4)
		for a in 3: var d:=Vector3(cos(a*2.1),sin(a*2.1),0)*.13; q.tri(Vector3(0,0,-.75),Vector3(0,0,-.42),d+Vector3(0,0,-.8),Geo.col(0xb3261e)); q.tri(Vector3(0,0,-.42),Vector3(0,0,-.75),d+Vector3(0,0,-.8),Geo.col(0xb3261e))
	elif k=="lancia": q.tubo([X.call(-1.1,.022,.022,Le),X.call(.8,.022,.022,Le)],6); q.tubo([X.call(.75,.03,.03,Geo.col(0xe0b04a)),X.call(.86,.09,.02,Geo.col(0xf0d890)),X.call(1.2,.002,.002,Geo.col(0xfff0c0))],4)
	else: q.tubo([X.call(-.35,.025,.025,Le),X.call(.35,.025,.025,Le)],5); q.scatola(Transform3D(Basis(),Vector3(0,.14,.26)),Vector3(.03,.26,.2),F)
	ASTE[k]=q.mesh(load("res://materiali/legno.tres")); return ASTE[k]
var _sassi:={}
func _sasso(i:int)->Mesh:
	if not _sassi.has(i): var q:=Geo.new(false,i+3); q.sasso(Transform3D(Basis().scaled(Vector3.ONE*.6),Vector3.ZERO),Geo.col(0xe6dcc6),1,.25,i); _sassi[i]=q.mesh(load("res://materiali/roccia.tres"))
	return _sassi[i]
# colpisce i proiettili in volo con la lama
func spezza(p:Vector3,r:float)->bool:
	var f:=false
	for s in L:
		if s.k=="palla" and not s.own and s.n.position.distance_to(p)<r: s.l=0; f=true; g.lampi.getta(s.n.position,10,Color(3,3,3),3,.4,6,.03)
	return f
# ---- cavalcata di spettri e onde: tre corsie annunciate a terra ----
func cavallo()->Mesh:
	if CAV: return CAV
	var q:=Geo.new(false,4); q.varia=.1; var N:=Geo.col(0x171522); var M:=Geo.col(0x221c2c); var F:=Geo.col(0x8fe6ff); var Z:=func(z,y,rx,ry,k): return [Vector3(0,y,z),Vector3(rx,0,0),Vector3(0,ry,0),k]
	q.tubo([Z.call(-1.05,1.42,.1,.14,N),Z.call(-.85,1.42,.3,.34,N),Z.call(-.3,1.35,.27,.33,N),Z.call(.35,1.36,.29,.36,N),Z.call(.72,1.45,.24,.34,N),Z.call(.85,1.5,.08,.14,N)],8,true,true,.05)
	q.tubo([[Vector3(0,1.5,.55),Vector3(.17,0,0),Vector3(0,.2,.2),N],[Vector3(0,1.95,.95),Vector3(.13,0,0),Vector3(0,.14,.14),N],[Vector3(0,2.25,1.15),Vector3(.11,0,0),Vector3(0,.12,.1),N],[Vector3(0,2.22,1.35),Vector3(.12,0,0),Vector3(0,.15,.04),N],[Vector3(0,2.02,1.7),Vector3(.075,0,0),Vector3(0,.09,.03),N],[Vector3(0,1.97,1.78),Vector3(.04,0,0),Vector3(0,.05,.0),N]],7)
	for i in 6: q.cono(Transform3D(Basis.from_euler(Vector3(-.9-.1*i,0,0)),Vector3(0,1.72+i*.1,.55+i*.1)),.07,.0,.5,F,4)
	for i in 4: q.cono(Transform3D(Basis.from_euler(Vector3(-1.9-.2*i,(i-1.5)*.15,0)),Vector3(0,1.45,-1.0)),.08,.0,.9,F,4)
	for s in [-1,1]:
		q.sasso(Transform3D(Basis().scaled(Vector3.ONE*.045),Vector3(s*.115,2.24,1.4)),Color(4,5,5),0,0)
		for z in [[.62,-.7,.5],[.5,.35,-.3],[-.75,.8,-.5],[-.85,-.2,.6]] if s>0 else [[.55,.2,-.4],[-.8,-.5,.5]]:
			var a:=Vector3(s*.17,1.25,z[0]); var b:=a+Vector3(0,-.6*cos(z[1]),-.6*sin(z[1])); var c:=b+Vector3(0,-.55*cos(z[2]),-.55*sin(z[2])); q.tubo([[a,Vector3(0,0,.12),Vector3(.1,0,0),N],[b,Vector3(0,0,.065),Vector3(.06,0,0),N],[c,Vector3(0,0,.05),Vector3(.045,0,0),F],[c+Vector3(0,-.08,.02),Vector3(0,0,.07),Vector3(.06,0,0),F]],6)
	q.tubo([[Vector3(0,1.6,-.1),Vector3(0,0,.3),Vector3(.38,0,0),M],[Vector3(0,2.1,-.1),Vector3(0,0,.2),Vector3(.27,0,0),M],[Vector3(0,2.55,-.05),Vector3(0,0,.16),Vector3(.26,0,0),M],[Vector3(0,2.68,-.05),Vector3(0,0,.1),Vector3(.1,0,0),M],[Vector3(0,2.85,-.03),Vector3(0,0,.17),Vector3(.15,0,0),M],[Vector3(0,3.08,-.08),Vector3(0,0,.05),Vector3(.05,0,0),M]],8)
	for s in [-1,1]: q.sasso(Transform3D(Basis().scaled(Vector3.ONE*.03),Vector3(s*.05,2.86,.13)),Color(4,5,5),0,0)
	q.tubo([[Vector3(.42,2.05,-.7),Vector3(.022,0,0),Vector3(0,.022,0),Geo.col(0x6b5745)],[Vector3(.42,1.95,1.9),Vector3(.022,0,0),Vector3(0,.022,0),Geo.col(0x6b5745)],[Vector3(.42,1.94,2.0),Vector3(.09,0,0),Vector3(0,.09,0),F],[Vector3(.42,1.9,2.55),Vector3(.002,0,0),Vector3(0,.002,0),F]],5); q.tubo([[Vector3(.24,2.45,-.02),Vector3(0,.08,0),Vector3(0,0,.08),M],[Vector3(.42,2.08,.3),Vector3(0,.05,0),Vector3(0,0,.05),M]].map(func(e): return [e[0],e[2],e[1],e[3]]),6)
	var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.7; m.emission_enabled=true; m.emission=Color(.02,.05,.08); m.rim_enabled=true; m.rim=.9; CAV=q.mesh(m); return CAV
# il toro di Gargano: basso, largo, con le corna in avanti
var MON:Mesh
func montoni()->Mesh: # il gregge nero: cinque montoni in corsa, uno davanti
	if MON: return MON
	var q:=Geo.new(false,8); q.varia=.08; var N:=[Geo.col(0x1c1822),Geo.col(0x2a2430),Geo.col(0x231d2a)]; var O:=Geo.col(0xc9b48a)
	for j in 5:
		var c:Vector3=[Vector3(0,0,1.3),Vector3(-.62,0,.35),Vector3(.62,0,.2),Vector3(-.4,0,-.95),Vector3(.45,0,-1.15)][j]; var su:=.1*(j%3)
		q.sasso(Transform3D(Basis().scaled(Vector3(.33,.32,.55)),c+Vector3(0,.72+su,0)),N[j%3],1,.14,j)
		for i in 12: var a:=i*2.4; var u:=-.9+1.8*(i+.5)/12; q.sasso(Transform3D(Basis().scaled(Vector3.ONE*.15),c+Vector3(cos(a)*.27*sqrt(1-u*u*.7),.74+su+sin(a)*.24*sqrt(1-u*u*.7),u*.5)),N[(i+j)%3],0,.2,i)
		for s in [-1,1]:
			for z in [-.3,.32]: var a:=c+Vector3(s*.16,.55+su,z); var b:=a+Vector3(0,-.5,(.25 if (z>0)==(j%2==0) else -.25)); q.tubo([[a,Vector3(.06,0,0),Vector3(0,0,.06),N[0]],[b,Vector3(.035,0,0),Vector3(0,0,.035),N[0]]],5)
			q.sasso(Transform3D(Basis().scaled(Vector3.ONE*.03),c+Vector3(s*.09,.98+su,.86)),Color(2.4,1.4,4),0,0); var L_:=[]
			for i in 6: var w:=i*.95; var r:=.17-.018*i; L_.append([c+Vector3(s*(.1+.035*i),1.06+su+sin(w+1.2)*r-.06,.68-cos(w+1.2)*r),Vector3(.05-.007*i,0,0),Vector3(0,.05-.007*i,0),O])
			q.tubo(L_,5)
		q.sasso(Transform3D(Basis().scaled(Vector3(.12,.14,.22)),c+Vector3(0,.95+su,.76)),N[0],1,.06,j)
	var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.8; m.rim_enabled=true; m.rim=.8; MON=q.mesh(m); return MON
func toro()->Mesh:
	if TORO: return TORO
	var q:=Geo.new(false,6); q.varia=.08; var N:=Geo.col(0x3a2a22); var M:=Geo.col(0x4c382c); var O:=Geo.col(0xe6dcc2); var Z:=func(z,y,rx,ry,k): return [Vector3(0,y,z),Vector3(rx,0,0),Vector3(0,ry,0),k]
	q.tubo([Z.call(-1.25,1.25,.12,.2,N),Z.call(-1.0,1.25,.42,.45,N),Z.call(-.3,1.2,.44,.48,M),Z.call(.4,1.35,.5,.62,M),Z.call(.85,1.42,.42,.55,N),Z.call(1.15,1.3,.28,.36,N)],9,true,true,.04)
	q.tubo([Z.call(1.0,1.25,.24,.3,N),Z.call(1.35,1.12,.25,.28,N),Z.call(1.65,.95,.19,.2,M),Z.call(1.85,.85,.15,.14,Geo.col(0x8d7762))],8)
	for s in [-1,1]:
		q.tubo([[Vector3(s*.18,1.32,1.38),Vector3(0,.075,0),Vector3(0,0,.075),O],[Vector3(s*.5,1.36,1.45),Vector3(0,.065,0),Vector3(0,0,.065),O],[Vector3(s*.72,1.5,1.75),Vector3(0,.045,0),Vector3(0,0,.045),O],[Vector3(s*.68,1.66,2.1),Vector3(0,.005,0),Vector3(0,0,.005),O]],6)
		q.sasso(Transform3D(Basis().scaled(Vector3.ONE*.05),Vector3(s*.17,1.13,1.55)),Color(5,1.6,.5),0,0); q.sasso(Transform3D(Basis().scaled(Vector3(.14,.05,.08)),Vector3(s*.33,1.2,1.3)),N,0,.1)
		for z in [[.7,-.7,.5],[-.85,.7,-.4]] if s>0 else [[.6,.35,-.3],[-.95,-.4,.6]]:
			var a:=Vector3(s*.27,1.0,z[0]); var b:=a+Vector3(0,-.48*cos(z[1]),-.48*sin(z[1])); var c:=b+Vector3(0,-.46*cos(z[2]),-.46*sin(z[2])); q.tubo([[a,Vector3(0,0,.17),Vector3(.13,0,0),N],[b,Vector3(0,0,.085),Vector3(.08,0,0),N],[c,Vector3(0,0,.07),Vector3(.065,0,0),O]],6)
	q.tubo([[Vector3(0,1.5,-1.2),Vector3(.03,0,0),Vector3(0,.0,.03),N],[Vector3(0,1.2,-1.6),Vector3(.02,0,0),Vector3(0,0,.02),N],[Vector3(0,.8,-1.7),Vector3(.06,0,0),Vector3(0,0,.06),N]],4)
	var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.75; m.rim_enabled=true; m.rim=.8; TORO=q.mesh(m); return TORO
func flutto()->Mesh:
	if ONDA: return ONDA
	var q:=Geo.new(false,4); q.varia=.09; var A:=Geo.col(0x2f8fa6); var B:=Geo.col(0x5fc4d0); var S:=Geo.col(0xf2fbff); var P:=[]
	for i in 8: # un'onda che si arriccia: profilo portato lungo la cresta
		var x:=(i-3.5)*.44; var h:=2.1*sqrt(maxf(.05,1-pow(x/1.75,2))); var r:=[]
		for p in [[-1.1,0],[-.75,.45],[-.45,.85],[-.1,1.0],[.3,.97],[.62,.8],[.5,.68],[.2,.6],[.12,.3],[.5,0]]: r.append(Vector3(x,p[1]*h,p[0]*(.6+.4*h/2.1)))
		P.append(r)
	for i in 7:
		for j in 9: var k:Color=S if j in [3,4,5] else B if j<3 else A; q.tri(P[i][j],P[i][j+1],P[i+1][j],k); q.tri(P[i+1][j],P[i][j+1],P[i+1][j+1],k)
	var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.15; m.cull_mode=2; m.emission_enabled=true; m.emission=Color(.02,.1,.13); ONDA=q.mesh(m); return ONDA
# le berte di Diomede: volano basse, tutte insieme
func stormo()->Mesh:
	if STO: return STO
	var q:=Geo.new(false,8); q.varia=.08; var B:=Geo.col(0xe9e6dc); var S:=Geo.col(0x4c4a48); var rn:=RandomNumberGenerator.new(); rn.seed=4
	for i in 11:
		var o:=Vector3(rn.randf_range(-1.0,1.0),rn.randf_range(.5,2.1),rn.randf_range(-1.8,1.8)); var a:=rn.randf_range(-.5,.6)
		q.tubo([[o+Vector3(0,0,-.34),Vector3(.02,0,0),Vector3(0,.02,0),S],[o+Vector3(0,.02,-.1),Vector3(.075,0,0),Vector3(0,.07,0),B],[o+Vector3(0,.02,.14),Vector3(.06,0,0),Vector3(0,.06,0),B],[o+Vector3(0,.03,.26),Vector3(.045,0,0),Vector3(0,.045,0),S],[o+Vector3(0,.0,.4),Vector3(.004,0,0),Vector3(0,.004,0),Geo.col(0xd9a84a)]],6)
		for s in [-1,1]:
			var g1:=o+Vector3(s*.42,.1+a*.3,.02); var g2:=o+Vector3(s*.85,.05+a*.75,-.16)
			for f in [false,true]: # le ali si vedono da sopra e da sotto
				for t in [[o+Vector3(s*.05,.04,.12),g1+Vector3(0,0,.08),o+Vector3(s*.05,.03,-.12),B],[g1+Vector3(0,0,.08),g1+Vector3(0,0,-.13),o+Vector3(s*.05,.03,-.12),B],[g1+Vector3(0,0,.08),g2,g1+Vector3(0,0,-.13),S]]: q.tri(t[0],t[2] if f else t[1],t[1] if f else t[2],t[3])
	var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.8; m.emission_enabled=true; m.emission=Color(.06,.06,.07); STO=q.mesh(m); return STO
func corsia(x:float,z:float,a:float,lung:float,largo:float)->MeshInstance3D:
	var r:=MeshInstance3D.new(); var q:=PlaneMesh.new(); q.size=Vector2(largo,lung); r.mesh=q; var m:=StandardMaterial3D.new(); m.shading_mode=0; m.transparency=1; m.blend_mode=1; m.albedo_color=Color(.2,.75,1.2,0); m.disable_fog=true; m.cull_mode=2; r.material_override=m; r.cast_shadow=0; add_child(r); r.position=suolo(x,z)+Vector3.UP*.08; r.rotation.y=a; return r
func cavalcata(e,dm:float):
	var on:bool=e.tipo in ["leucasia","tauro"]; var gar:bool=e.tipo=="gargano"; var dio:bool=e.tipo=="diomede"; var sog:bool=e.tipo=="scazzamurill"; var mon:bool=e.tipo=="calcante" or sog and giro%3==1; if sog: dio=giro%3==2; giro+=1
	var C:=Vector2(g.vi.q.x,g.vi.q.zc) if g.vi else Sogno.C0 if sog else Vector2(0,5564) if e.tipo=="tauro" else Vector2(0,1213) if on else Vector2(6,2784) if gar else Vector2(0,3349) if dio else Vector2(0,-402); var a0:=randf()*TAU
	for i in 3: # tre corsie insieme; il toro invece carica tre volte, una dopo l'altra
		var k:=0 if gar else i-1; var a:=a0+(i*2.2 if gar else 0.0); var ux:=sin(a); var uz:=cos(a); var ox:float=g.P.position.x+uz*k*4.6-C.x; var oz:float=g.P.position.z-ux*k*4.6-C.y; var lat:=ox*uz-oz*ux
		if absf(lat)>12: continue
		var l:=sqrt(182-lat*lat); var x:=C.x+uz*lat; var z:=C.y-ux*lat; var n:=Node3D.new(); add_child(n); var m:=MeshInstance3D.new(); m.mesh=flutto() if on else toro() if gar else stormo() if dio else montoni() if mon else cavallo(); n.add_child(m); n.visible=false; n.position=Vector3(x-ux*(l+2),g.T.quota(x,z),z-uz*(l+2)); n.rotation.y=a; var y:=n.position.y
		L.append({k="cav",n=n,m=m,y0=y,r=corsia(x,z,a,l*2,2.2),v=Vector3(ux*19,0,uz*19),w=.95+absi(k)*.22+(i*.85 if gar else 0.0),l=(l*2+4)/19,dm=dm,e=e,rg=1.25,preso=false,on=on})
		if gar: L[-1].buio=1; L[-1].r.material_override.albedo_color=Color(1.3,.3,.08,0)
		if mon: L[-1].r.material_override.albedo_color=Color(.75,.3,1.3,0)
	if dio: g.sfx("v_berta"); g.poi(.4,g.sfx.bind("v_berta",1.2))
	g.sfx("charge"); g.scuoti(.25)
# nella galleria di Calena la cavalcata passa a intervalli: il centro e' suo, nelle nicchie si e' al sicuro
func galleria(dt:float):
	var z0:=-1101.5; var z1:=-1031.0; var z:float=g.P.position.z
	if g.zona!="segrete" or g.P.st in ["dead","rest"] or z<z0 or z>z1: galT=1.2; return
	galT-=dt; if galT>0: return
	galT=8.6; if not gal_detto: gal_detto=true; g.msg(Lingua.t("La terra trema: riparati in una nicchia!"),4)
	for k in 2:
		var n:=Node3D.new(); add_child(n); var m:=MeshInstance3D.new(); m.mesh=cavallo(); n.add_child(m); n.visible=false; n.rotation.y=PI; n.position=Vector3(0,-9,z1+2+k*3.6); var r:=corsia(0,(z0+z1)/2,0,(z1-z0) if k==0 else .01,3.2)
		L.append({k="cav",n=n,m=m,y0=-9.0,r=r,v=Vector3(0,0,-17),w=2.3,l=(z1+2+k*3.6-z0)/17,dm=34.0,e=null,rg=1.9,preso=false,on=false})
	g.sfx("charge"); g.sfx("boom"); g.scuoti(.45)
func _via(s,x:float,z:float): # colpo da un effetto a terra
	return g.P.subisci(s.e,s.dm,{src=Vector3(x,0,z)})
# come nella leggenda: chi la schiva se la ritrova alle spalle, ma sulla strada del ritorno puo' esserci Gargano
func _freccia(s,pos:Vector3):
	if s.v.length()>.1: s.n.look_at(pos+s.v,Vector3.UP,true)
	if s.own: return
	var fuori:bool=not g.T.dentro(pos.x,pos.z)
	if not s.torna and (s.l<2.1 or fuori or pos.y<g.T.quota(pos.x,pos.z)+.2):
		s.torna=true; s.l=2.4; s.v=(g.P.position+Vector3.UP*1.1-pos).normalized()*14.0; g.sfx("perfect",.6,-8,pos); g.lampi.getta(pos,10,Color(1.4,3,.8),2,.4,0,.03); g.consiglio("freccia",Lingua.t("La freccia torna indietro. Parala, o fatti trovare con Gargano in mezzo."))
	elif s.torna and fuori and s.l<2.1: s.l=0
	elif s.torna and s.e.st!="dead" and Vector2(pos.x-s.e.position.x,pos.z-s.e.position.z).length()<.95: s.l=0; s.e.ferisci(s.e.mx*.03,45,false,false); g.sfx("hit",1,0,pos)
func passo(dt:float):
	var P=g.P; galleria(dt)
	for s in L:
		var pos:Vector3=s.n.position
		match s.k:
			"onda": s.l-=dt; var u:float=1-s.l/.45; s.n.scale=Vector3(s.r*(.3+.7*u),1.2*(1-u)+.05,s.r*(.3+.7*u)); s.n.material_override.set_shader_parameter("forza",1-u)
			"zona":
				if s.w>0:
					if s.e.st=="dead": s.l=0
					if s.c[0]=="sedia" and s.w<.5: s.pi.visible=true; s.pi.position.y=s.w*26
					s.w-=dt; s.d.material_override.set_shader_parameter("u",1-s.w/s.w0)
					if s.w<=0:
						s.pi.visible=true; s.pi.position.y=0; g.sfx("boom",1,-4,pos); g.polvere(pos,10,1.2); var c:Color=s.c[1]
						if s.c[0]=="pietra": g.schegge.getta(pos+Vector3.UP*.3,12,Color(.85,.8,.68),6,.9,14,.08)
						else: g.lampi.getta(pos+Vector3.UP*.3,18,Color(c.r*2+.3,c.g*2+.3,c.b*2+.3),6,.7,10,.04,.8,.5)
						if Vector2(P.position.x-pos.x,P.position.z-pos.z).length()<s.rg: _via(s,s.e.position.x,s.e.position.z)
				else: s.l-=dt; s.d.material_override.set_shader_parameter("forza",maxf(0,s.l)); var y:=clampf((.75-s.l)/.07 if s.l>.4 else s.l/.4,.02,1); s.pi.scale=Vector3(s.rg/1.5,y,s.rg/1.5) if s.c[0]!="sedia" else Vector3.ONE*clampf(s.l/.25,.02,1)
			"anello":
				s.l-=dt; s.g+=s.v*dt; var u:=clampf(s.l/s.l0,0,1); s.n.scale=Vector3(s.g,.5+1.0*u,s.g); s.n.material_override.set_shader_parameter("forza",.4+u); s.n.position.y=P.position.y+s.n.scale.y*.5-.05
				if randf()<.3: var a:=randf()*TAU; g.polvere(pos+Vector3(sin(a),0,cos(a))*s.g,1,1.2)
				if not s.preso and absf(Vector2(P.position.x-pos.x,P.position.z-pos.z).length()-s.g)<.4:
					var inv:bool=P.inv>0 or P.st=="dodge"; _via(s,pos.x,pos.z); if not inv: s.preso=true
			"palla":
				s.l-=dt; s.n.position+=s.v*dt; pos=s.n.position
				if s.has("freccia"): _freccia(s,pos)
				elif s.has("gira"): if s.gira==1: s.n.rotate_x(dt*15)
				else: s.n.rotate_y(dt*26)
				if s.masso: s.n.rotate_x(dt*7); s.n.rotate_y(dt*3)
				elif randf()<.3: g.lampi.getta(pos,1,Color(s.c.r*1.5,s.c.g*1.5,s.c.b*1.5),.8,.35,0,.03)
				if s.own:
					if pos.distance_to(s.e.mid(1.3))<1.4: s.l=0; s.e.ferisci((s.e.mx*.04 if s.has("freccia") else 14*g.danno())*(2.0 if g.ha("freccia") else 1.0),75.0 if s.has("freccia") else 20.0,false,false)
				elif pos.distance_to(P.position+Vector3.UP*1.1)<s.r:
					var r=P.subisci(s.e,s.dm,{src=pos-s.v*.2,shot=s}); if r!="p" and P.st!="dodge": s.l=0
				if s.l>0 and pos.y<g.T.quota(pos.x,pos.z)+.12 and not (s.has("freccia") and s.l>2.1) and g.T.dentro(pos.x,pos.z): s.l=0
				if g.zona=="segrete" and not g.T.dentro(pos.x,pos.z): s.l=0
				if s.l<=0:
					if s.masso: g.schegge.getta(pos,18,Color(.85,.8,.68),5,.9,13,.09); g.sfx("boom",1.3,-6,pos)
					else: g.lampi.getta(pos,8,Color(s.c.r*2,s.c.g*2,s.c.b*2),3,.4,5,.03)
			"cav":
				if s.e!=null and s.e.st=="dead": s.l=0
				s.r.material_override.albedo_color.a=0.0 if s.has("buio") and s.w>1.0 else .28+.2*sin(s.w*22) if s.w>0 else minf(.3,s.l*.3)
				if s.w>0:
					s.w-=dt; if s.w<=0: s.n.visible=true; g.sfx("boom",1,0,pos)
				else:
					s.l-=dt; s.n.position+=s.v*dt; s.n.position.y=s.y0+(0.0 if s.on else absf(sin(s.l*13))*.3); s.m.rotation.x=0.0 if s.on else sin(s.l*13)*.09; pos=s.n.position
					if randf()<.4: g.lampi.getta(pos+Vector3.UP*randf_range(.1,1.6),1,Color(.8,2.2,2.8),1.5,.5,0,.035,.3,.5)
					if not s.preso and Vector2(pos.x-P.position.x,pos.z-P.position.z).length()<s.rg:
						var inv:bool=P.inv>0 or P.st=="dodge"; _via(s,pos.x-s.v.x*.1,pos.z-s.v.z*.1); if not inv: s.preso=true
				if s.l<=0: s.r.queue_free()
		if s.l<=0: s.n.queue_free()
	L=L.filter(func(s): return s.l>0)
