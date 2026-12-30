class_name Tiri extends Node3D
# Colpi a distanza ed effetti a terra: proiettili, massi, cerchi che scoppiano, anelli, cavalcate e onde
var g; var L:=[]; var PILE:={}; var galT:=1.2; var CAV:Mesh; var ONDA:Mesh; var palla:Mesh; var gal_detto:=false
func pulisci():
	for s in L: s.n.queue_free()
	L=[]
static func tinta(e)->Array:
	if e==null: return ["acqua",Color(.2,.9,1.6)]
	if e.tipo in ["pizzomunno","pietra","galeotto","cavaliere"]: return ["pietra",Color(1.5,.55,.18)]
	return ["acqua",Color(.15,.8,1.5)] if e.tipo in ["leucasia","sirena","dama","frate"] else ["brace",Color(1.7,.24,.12)]
func _anello(disco:bool,c:Color)->MeshInstance3D:
	var m:=MeshInstance3D.new(); var s:=ShaderMaterial.new(); s.shader=load("res://shader/anello.gdshader"); s.set_shader_parameter("colore",Vector3(c.r,c.g,c.b)); s.set_shader_parameter("disco",1.0 if disco else 0.0)
	if disco: var q:=PlaneMesh.new(); q.size=Vector2(2,2); m.mesh=q
	else: var q:=CylinderMesh.new(); q.top_radius=1; q.bottom_radius=1; q.height=1; q.cap_top=false; q.cap_bottom=false; q.radial_segments=56; q.rings=0; m.mesh=q
	m.material_override=s; m.cast_shadow=0; add_child(m); return m
func suolo(x:float,z:float)->Vector3: return Vector3(x,g.T.quota(x,z),z)
func onda(p:Vector3,r:float,c:Color): var n:=_anello(false,c); n.position=suolo(p.x,p.z); L.append({k="onda",n=n,r=r,l=.45,e=null}); g.scuoti(.4); g.sfx("boom",1,0,n.position)
func pila(k:String)->Mesh:
	if PILE.has(k): return PILE[k]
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
	var o:Vector3=e.mid(1.55)+Vector3(sin(e.yaw),0,cos(e.yaw))*.8; var q:Vector3=(g.P.position+Vector3.UP*1.1-o).normalized(); var fan:=int(h.get("fan",1)); var giro:=h.has("giro"); var masso:=h.has("masso"); var c:Color=tinta(e)[1]
	for i in fan:
		var n:=MeshInstance3D.new(); add_child(n); n.position=o; var r:=.55 if masso else .3
		if masso: n.mesh=_sasso(i)
		else:
			if palla==null: var m:=SphereMesh.new(); m.radius=.2; m.height=.4; m.radial_segments=8; m.rings=4; palla=m
			n.mesh=palla; var m:=StandardMaterial3D.new(); m.shading_mode=0; m.albedo_color=Color(c.r*1.6+.6,c.g*1.6+.6,c.b*1.6+.6); m.disable_fog=true; n.material_override=m; n.cast_shadow=0
			if fan<6: var lu:=OmniLight3D.new(); lu.light_color=c.lerp(Color.WHITE,.2).clamp(); lu.light_energy=1.4; lu.omni_range=4.5; n.add_child(lu)
		var w:=(i/float(fan)*TAU+(int(e.hi)%2)*.31) if giro else (i-(fan-1)/2.0)*.3; var v:=q.rotated(Vector3.UP,w); if giro and i: v.y=0
		L.append({k="palla",n=n,v=v*(9.0 if giro else 13.0),l=3.0,dm=dm*.8,e=e,own=false,masso=masso,r=r+.45,c=c})
	g.sfx("swing",.5 if masso else 1.7,0,o)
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
func corsia(x:float,z:float,a:float,lung:float,largo:float)->MeshInstance3D:
	var r:=MeshInstance3D.new(); var q:=PlaneMesh.new(); q.size=Vector2(largo,lung); r.mesh=q; var m:=StandardMaterial3D.new(); m.shading_mode=0; m.transparency=1; m.blend_mode=1; m.albedo_color=Color(.2,.75,1.2,0); m.disable_fog=true; m.cull_mode=2; r.material_override=m; r.cast_shadow=0; add_child(r); r.position=suolo(x,z)+Vector3.UP*.08; r.rotation.y=a; return r
func cavalcata(e,dm:float):
	var on:bool=e.tipo=="leucasia"; var C:=Vector2(0,1213) if on else Vector2(0,-402); var a:=randf()*TAU; var ux:=sin(a); var uz:=cos(a)
	for k in [-1,0,1]:
		var ox:float=g.P.position.x+uz*k*4.6-C.x; var oz:float=g.P.position.z-ux*k*4.6-C.y; var lat:=ox*uz-oz*ux
		if absf(lat)>12: continue
		var l:=sqrt(182-lat*lat); var x:=C.x+uz*lat; var z:=C.y-ux*lat; var n:=Node3D.new(); add_child(n); var m:=MeshInstance3D.new(); m.mesh=flutto() if on else cavallo(); n.add_child(m); n.visible=false; n.position=Vector3(x-ux*(l+2),g.T.quota(x,z),z-uz*(l+2)); n.rotation.y=a; var y:=n.position.y
		L.append({k="cav",n=n,m=m,y0=y,r=corsia(x,z,a,l*2,2.2),v=Vector3(ux*19,0,uz*19),w=.95+absi(k)*.22,l=(l*2+4)/19,dm=dm,e=e,rg=1.25,preso=false,on=on})
	g.sfx("charge"); g.scuoti(.25)
# nella galleria di Calena la cavalcata passa a intervalli: il centro e' suo, nelle nicchie si e' al sicuro
func galleria(dt:float):
	var z0:=-1101.5; var z1:=-1031.0; var z:float=g.P.position.z
	if g.zona!="segrete" or g.P.st in ["dead","rest"] or z<z0 or z>z1: galT=1.2; return
	galT-=dt; if galT>0: return
	galT=8.6; if not gal_detto: gal_detto=true; g.msg("La terra trema: riparati in una nicchia!",4)
	for k in 2:
		var n:=Node3D.new(); add_child(n); var m:=MeshInstance3D.new(); m.mesh=cavallo(); n.add_child(m); n.visible=false; n.rotation.y=PI; n.position=Vector3(0,-9,z1+2+k*3.6); var r:=corsia(0,(z0+z1)/2,0,(z1-z0) if k==0 else .01,3.2)
		L.append({k="cav",n=n,m=m,y0=-9.0,r=r,v=Vector3(0,0,-17),w=2.3,l=(z1+2+k*3.6-z0)/17,dm=34.0,e=null,rg=1.9,preso=false,on=false})
	g.sfx("charge"); g.sfx("boom"); g.scuoti(.45)
func _via(s,x:float,z:float): # colpo da un effetto a terra
	return g.P.subisci(s.e,s.dm,{src=Vector3(x,0,z)})
func passo(dt:float):
	var P=g.P; galleria(dt)
	for s in L:
		var pos:Vector3=s.n.position
		match s.k:
			"onda": s.l-=dt; var u:float=1-s.l/.45; s.n.scale=Vector3(s.r*(.3+.7*u),1.2*(1-u)+.05,s.r*(.3+.7*u)); s.n.material_override.set_shader_parameter("forza",1-u)
			"zona":
				if s.w>0:
					if s.e.st=="dead": s.l=0
					s.w-=dt; s.d.material_override.set_shader_parameter("u",1-s.w/s.w0)
					if s.w<=0:
						s.pi.visible=true; g.sfx("boom",1,-4,pos); g.polvere(pos,10,1.2); var c:Color=s.c[1]
						if s.c[0]=="pietra": g.schegge.getta(pos+Vector3.UP*.3,12,Color(.85,.8,.68),6,.9,14,.08)
						else: g.lampi.getta(pos+Vector3.UP*.3,18,Color(c.r*2+.3,c.g*2+.3,c.b*2+.3),6,.7,10,.04,.8,.5)
						if Vector2(P.position.x-pos.x,P.position.z-pos.z).length()<s.rg: _via(s,s.e.position.x,s.e.position.z)
				else: s.l-=dt; s.d.material_override.set_shader_parameter("forza",maxf(0,s.l)); var y:=clampf((.75-s.l)/.07 if s.l>.4 else s.l/.4,.02,1); s.pi.scale=Vector3(s.rg/1.5,y,s.rg/1.5)
			"anello":
				s.l-=dt; s.g+=s.v*dt; var u:=clampf(s.l/s.l0,0,1); s.n.scale=Vector3(s.g,.5+1.0*u,s.g); s.n.material_override.set_shader_parameter("forza",.4+u); s.n.position.y=P.position.y+s.n.scale.y*.5-.05
				if randf()<.3: var a:=randf()*TAU; g.polvere(pos+Vector3(sin(a),0,cos(a))*s.g,1,1.2)
				if not s.preso and absf(Vector2(P.position.x-pos.x,P.position.z-pos.z).length()-s.g)<.4:
					var inv:bool=P.inv>0 or P.st=="dodge"; _via(s,pos.x,pos.z); if not inv: s.preso=true
			"palla":
				s.l-=dt; s.n.position+=s.v*dt; pos=s.n.position
				if s.masso: s.n.rotate_x(dt*7); s.n.rotate_y(dt*3)
				elif randf()<.3: g.lampi.getta(pos,1,Color(s.c.r*1.5,s.c.g*1.5,s.c.b*1.5),.8,.35,0,.03)
				if s.own:
					if pos.distance_to(s.e.mid(1.3))<1.4: s.l=0; s.e.ferisci(14*g.danno(),20,false,false)
				elif pos.distance_to(P.position+Vector3.UP*1.1)<s.r:
					var r=P.subisci(s.e,s.dm,{src=pos-s.v*.2,shot=s}); if r!="p" and P.st!="dodge": s.l=0
				if s.l>0 and pos.y<g.T.quota(pos.x,pos.z)+.12 and g.T.dentro(pos.x,pos.z): s.l=0
				if g.zona=="segrete" and not g.T.dentro(pos.x,pos.z): s.l=0
				if s.l<=0:
					if s.masso: g.schegge.getta(pos,18,Color(.85,.8,.68),5,.9,13,.09); g.sfx("boom",1.3,-6,pos)
					else: g.lampi.getta(pos,8,Color(s.c.r*2,s.c.g*2,s.c.b*2),3,.4,5,.03)
			"cav":
				if s.e!=null and s.e.st=="dead": s.l=0
				s.r.material_override.albedo_color.a=.28+.2*sin(s.w*22) if s.w>0 else minf(.3,s.l*.3)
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
