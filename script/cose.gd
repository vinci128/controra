class_name Cose extends Node3D
# Cio' che si trova e chi si incontra: oggetti a terra, pagine, oggetti chiave, lacrime perse, passaggi, gente (i dialoghi stanno in gente.gd)
var g; var ogg:=[]; var pag:=[]; var rel:=[]; var gen:=[]; var lam:=[]; var por:=[]; var cal:=[]; var gatte:=[]; var foll:Folletto; var tes:Node3D; var peso:Peso; var seg:Segni; var bab:Baborca; var fio:Fiordaliso; var uri:Uria; var persa:Node3D; var chi=null
var D:Dictionary:
	get: return Terreno.gioco()
const COLO={oil=Color(.95,.78,.28),tears=Color(.55,.86,1),frisella=Color(1,.78,.45),pepe=Color(1,.4,.28),sale=Color(1,1,1),pietra=Color(1,.55,.4)}
func S()->Dictionary: return g.S
func d2(x:float,z:float)->float: return Vector2(g.P.position.x-x,g.P.position.z-z).length()
# ---- modelli ----
func _mat(acc:=.35)->StandardMaterial3D:
	var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=.6; m.emission_enabled=true; m.emission=Color(.25*acc,.25*acc,.25*acc); return m
static func R(y,r,k)->Array: return [Vector3(0,y,0),Vector3(0,0,r),Vector3(r,0,0),Geo.col(k)]
func modello(k:String)->Mesh: return Modelli.mesh(k) # stanno in modelli.gd
func alone(c:Color,r:float,alto:=0.0)->Node3D:
	var n:=Node3D.new(); var m:=MeshInstance3D.new(); var p:=PlaneMesh.new(); p.size=Vector2.ONE*r*2; m.mesh=p; var t:=GradientTexture2D.new(); t.fill=1; t.fill_from=Vector2(.5,.5); t.fill_to=Vector2(1,.5); t.width=64; t.height=64; t.gradient=Gradient.new(); t.gradient.offsets=PackedFloat32Array([0,1]); t.gradient.colors=PackedColorArray([Color(c.r,c.g,c.b,.75),Color(c.r,c.g,c.b,0)])
	var s:=StandardMaterial3D.new(); s.shading_mode=0; s.transparency=1; s.blend_mode=1; s.albedo_texture=t; s.disable_fog=true; m.material_override=s; m.cast_shadow=0; m.position.y=.06; n.add_child(m)
	if alto>0:
		var c2:=MeshInstance3D.new(); var y:=CylinderMesh.new(); y.top_radius=.14; y.bottom_radius=.4; y.height=alto; y.cap_top=false; y.cap_bottom=false; y.radial_segments=14; y.rings=0; c2.mesh=y; var h:=ShaderMaterial.new(); h.shader=load("res://shader/raggio.gdshader"); h.set_shader_parameter("colore",c); h.set_shader_parameter("forza",.5); c2.material_override=h; c2.cast_shadow=0; c2.position.y=alto/2; n.add_child(c2)
	return n
func _posa(x:float,z:float)->Node3D:
	var n:=Node3D.new(); add_child(n); n.position=Vector3(x,g.T.quota(x,z),z); return n
static func icona(svg:String,k:=1.0)->Texture2D:
	var i:=Image.new()
	if i.load_svg_from_string(svg if svg.begins_with("<svg") else '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 32 32" stroke-linecap="round">%s</svg>'%svg,k)!=OK: return null
	i.generate_mipmaps(); return ImageTexture.create_from_image(i)
# ---- posa le cose della zona ----
func prepara():
	for n in get_children(): remove_child(n); n.queue_free()
	ogg=[]; cas=[]; pag=[]; rel=[]; gen=[]; lam=[]; por=[]; cal=[]; gatte=[]; foll=null; peso=null; tes=null; seg=null; bab=null; fio=null; uri=null; persa=null
	if g.S==null or g.vi: return # in sogno ci sono solo le cose del sogno
	for i in D.items.size():
		var q=D.items[i]
		if Terreno.zona_di(q[1])!=g.zona or S().items.has(i): continue
		var n:=_posa(q[0],q[1]); var m:=MeshInstance3D.new(); m.mesh=modello(q[2]); m.scale=Vector3.ONE*1.1; m.rotation.y=i*1.7; n.add_child(m); n.add_child(alone(COLO[q[2]],.8)); ogg.append({i=i,x=q[0],z=q[1],k=q[2],n=n,m=m})
	for p in D.pag:
		if Terreno.zona_di(p.z)!=g.zona: continue
		var n:=_posa(p.x,p.z); var m:=MeshInstance3D.new(); m.mesh=modello("libro"); m.material_override=_mat(1.2); m.scale=Vector3.ONE*1.1; m.position.y=2.45; m.cast_shadow=0; n.add_child(m); pag.append({p=p,n=n,m=m})
	for r in D.rel:
		if r.x==null or Terreno.zona_di(r.z)!=g.zona or g.ha(r.id): continue
		var n:=_posa(r.x,r.z); var s:=MeshInstance3D.new(); s.mesh=modello(r.id); s.position.y=.72; n.add_child(s); n.add_child(alone(Color(.4,.8,1),1.0,3.4)); rel.append({r=r,n=n,m=s})
	for q in D.lame: # piantata a terra, col manico in su
		if Terreno.zona_di(q.z)!=g.zona or S().lame.has(q.id) or q.has("dopo") and not S().boss.get(q.dopo,false): continue
		var n:=_posa(q.x,q.z); var o=Corpo.lama(q.id); var m:=MeshInstance3D.new(); m.mesh=o.mesh; m.rotation=Vector3(PI/2-.16,.6,0); m.position.y=o.punta-.18; n.add_child(m); n.add_child(alone(Color(1,.62,.25),1.0,3.4)); lam.append({q=q,n=n})
	for q in D.gente:
		if Terreno.zona_di(q.z)!=g.zona or not Gente.c_e(self,q.id): continue
		persona(q)
	for q in D.casse: if Terreno.zona_di(q.z)==g.zona: cassa(q)
	for q in D.gatte:
		if Terreno.zona_di(q.z)==g.zona and Gente.passi(self,"gatta_"+q.id)==0 and not g.ha("masciaro"): gatta(q)
	for q in D.gente:
		if q.id=="masciara" and Terreno.zona_di(q.z)==g.zona and not Gente.c_e(self,q.id): gatta(q)
	if Terreno.zona_di(D.folletto.z)==g.zona and Folletto.c_e(self): foll=Folletto.new(); add_child(foll); foll.crea(self)
	for q in D.porte: if Terreno.zona_di(q.z)==g.zona: porta(q)
	for q in D.calate: if Terreno.zona_di(q.da[1])==g.zona: calata(q)
	if g.zona=="terra": _teatrino()
	if g.zona=="monte": _quarantana()
	if g.zona=="tremiti": _berte()
	if g.zona=="vieste" and S().boss.get("pizzomunno",false): _gozzo()
	if g.zona=="segrete": bab=Baborca.new(); add_child(bab); bab.crea(self)
	uri=Uria.new(); add_child(uri); uri.crea(self)
	fio=Fiordaliso.new(); add_child(fio); fio.crea(self)
	seg=Segni.new(); add_child(seg); seg.crea(self); posa_tesoro(); aggiorna()
# cancelli di ferro che si aprono da una parte sola. verso: da dove si aprono verso l'altra parte
func porta(q):
	var n:=_posa(q.x,q.z); n.rotation.y=atan2(q.verso[0],q.verso[1]); var L:=[]; var l:float=q.l/2
	for s in [-1,1]:
		var c:=Node3D.new(); c.position.x=s*l; n.add_child(c); var m:=Geo.new(false,5); m.varia=.05; var k:=Geo.col(0x24211f); var ns:=int(l/.22)
		for i in ns+1: var x:float=-s*l*i/ns; m.scatola(Transform3D(Basis(),Vector3(x,1.25,0)),Vector3(.045,2.7,.045),k); m.cono(Transform3D(Basis(),Vector3(x,2.6,0)),.045,0,.22,k,4)
		for y in [.25,1.3,2.35]: m.scatola(Transform3D(Basis(),Vector3(-s*l/2,y,0)),Vector3(l,.07,.07),k)
		var i:=MeshInstance3D.new(); i.mesh=m.mesh(load("res://materiali/legno.tres")); c.add_child(i); L.append([c,s])
	for e in L: e[0].rotation.y=e[1]*1.75 if aperta(q,S()) else 0.0
	por.append({q=q,n=n,L=L})
# una porta con "mini" o "boss" la tiene chiusa quel nemico: cade lui, si apre lei
static func aperta(q,s)->bool: return s.porte.has(q.id) or q.has("npc") and s.boss.get("dama",false) or q.has("boss") and s.boss.get(q.boss,false) or q.has("mini") and (s.mini.has(q.mini) or s.boss.get("pizzomunno",false))
func apri_mini(t:String):
	for p in por: if p.q.get("mini","")==t: g.T.cancello(int(p.q.g),false); _gira(p); g.sfx("grind",.6,-2); g.msg(Lingua.t("La porta della spiaggia si apre."),5)
func apri_boss(t:String):
	for p in por: if p.q.get("boss","")==t: _gira(p)
# ---- le calate: scorciatoie che si aprono dal fondo e riportano in un passo vicino a una focara. da: il lato che apre, a: l'altro. Stato in S.porte
func calata(q):
	var ap:bool=S().porte.has(q.id); var c:={q=q,L=[],b=[]}
	for i in 2:
		var p:Array=q.a if i else q.da
		if q.tipo=="barca":
			var s:Array=q.scafo[i]; var n:=_scafo(s[0],s[1],s[2],s[3] if s.size()>3 else g.T.quota(p[0],p[1])-.3); n.visible=ap or i==0; c.b.append(n); continue
		var n:=_posa(p[0],p[1]); n.rotation.y=p[2]; n.position+=n.basis.z*float(q.get("muro",[0,0])[i]); var f:=Node3D.new(); n.add_child(f); var k:=Geo.new(false,4); k.varia=.08; var m:=Geo.new(false,5); m.varia=.06; var Q:=func(G,x,y,z,a,h,l,col): G.scatola(Transform3D(Basis(),Vector3(x,y,z)),Vector3(a,h,l),Geo.col(col))
		if q.tipo=="botola": # cornice di pietra a terra, buio sotto, due ante di tavole col ferro
			for s in [-1,1]: Q.call(k,s*.72,.06,0,.2,.16,1.64,0x8d8474); Q.call(k,0,.06,s*.72,1.24,.16,.2,0x8d8474)
			Q.call(k,0,.02,0,1.24,.03,1.24,0x0c0a09); for j in 3: Q.call(k,0,.045,-.35+j*.35,.5,.03,.06,0x5a4030)
			f.position=Vector3(0,.13,-.62); for j in 5: Q.call(m,-.5+j*.25,0,.62,.235,.05,1.22,0x6a4a30)
			for z in [.25,.98]: Q.call(m,0,.035,z,1.2,.03,.08,0x2a2624)
			m.tubo([[Vector3(0,.05,1.08),Vector3(.02,0,0),Vector3(0,.02,0),Geo.col(0x2a2624)],[Vector3(.1,.07,1.14),Vector3(.02,0,0),Vector3(0,.02,0),Geo.col(0x2a2624)],[Vector3(-.1,.07,1.14),Vector3(.02,0,0),Vector3(0,.02,0),Geo.col(0x2a2624)]],5); c.L.append([f,Vector3(-1.9,0,0)])
		else: # porta bassa nel muro: stipiti, architrave, anta di tavole
			for s in [-1,1]: Q.call(k,s*.78,1.1,.52,.26,2.2,.34,0xb8ab92)
			Q.call(k,0,2.32,.52,1.86,.28,.36,0xb8ab92); Q.call(k,0,1.1,.6,1.3,2.2,.04,0x0c0a09)
			f.position=Vector3(-.64,0,.5); for j in 5: Q.call(m,.13+j*.256,1.1,0,.245,2.16,.07,0x5f4028)
			for y in [.4,1.8]: Q.call(m,.64,y,-.045,1.2,.09,.03,0x2a2624)
			Q.call(m,1.08,1.05,-.07,.07,.2,.06,0x2a2624); c.L.append([f,Vector3(0,1.5,0)])
		var i1:=MeshInstance3D.new(); i1.mesh=k.mesh(load("res://materiali/legno.tres")); n.add_child(i1); var i2:=MeshInstance3D.new(); i2.mesh=m.mesh(load("res://materiali/legno.tres")); f.add_child(i2)
		if ap: f.rotation=c.L[-1][1]
	cal.append(c)
func _calata_qui(c):
	var q=c.q; var ap:bool=S().porte.has(q.id)
	for i in 2:
		var p:Array=q.a if i else q.da
		if d2(p[0],p[1])>1.9: continue
		if ap: var o:Array=q.da if i else q.a; return [q.t[i],g.passa.bind(o[0],o[1],o[2],q.n[i])]
		if i==0: return [{botola=Lingua.t("Togli il catenaccio"),porta=Lingua.t("Togli il catenaccio"),barca=Lingua.t("Sciogli la barca")}[q.tipo],_cala.bind(c)]
		if q.tipo!="barca": return [Lingua.t("Spingi la porta") if q.tipo=="porta" else Lingua.t("Solleva la botola"),g.msg.bind(Lingua.t("È chiusa dall'altra parte."),3.0)]
	return null
func _cala(c):
	S().porte.append(c.q.id); g.sfx("grind",.7,-3); for n in c.b: n.visible=true
	for e in c.L: create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(e[0],"rotation",e[1],1.3)
	g.msg(Lingua.t("La barca è libera. Adesso si va e si torna quando vuoi.") if c.q.tipo=="barca" else Lingua.t("Il catenaccio cede. Adesso si passa da tutte e due le parti."),5); g.salva()
func _gira(p): for e in p.L: var t:=create_tween(); t.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(e[0],"rotation:y",e[1]*1.75,1.6)
func apri(p):
	S().porte.append(p.q.id); g.T.cancello(int(p.q.g),false); g.sfx("grind",.55,-2); g.msg(Lingua.t("La chiave gira. Il cancello del Recinto è aperto.") if p.q.has("npc") else Lingua.t("Il cancello si apre. La strada torna alla focara."),5); g.salva()
	_gira(p)
# i pupi scappati dal teatro: battuti una volta, tornano appesi e non girano piu'
func pupi()->int: return S().npc.keys().filter(func(k): return str(k).begins_with("pupo_")).size()
func pupo(i:int):
	S().npc["pupo_%d"%i]=1; var n:=pupi(); g.sfx("grind",1.6,-8); g.msg(Lingua.t("Il filo risale. Resta un pupo di legno, leggero: lo porti con te. %s")%(Lingua.t("Ne mancano ancora.") if n<3 else Lingua.t("Sono tutti e tre: il puparo è a Largo Martellotta.")),6)
	if g.zona=="terra": g.quando_libero(.1,_rifai_teatrino)
func _rifai_teatrino(): if g.zona=="terra": _teatrino()
var tea:Node3D
# il carretto del teatro: boccascena, fondale dipinto, il ponte, e i pupi gia' ritrovati appesi al ferro
func _teatrino():
	if tea and is_instance_valid(tea): tea.queue_free()
	tea=_posa(15.2,21); tea.rotation.y=-PI/2; var q:=Geo.new(false,6); q.varia=.06; var b:=func(x,y,z,a,h,c,k): q.scatola(Transform3D(Basis(),Vector3(x,y,z)),Vector3(a,h,c),Geo.col(k))
	b.call(0,.62,0,2.9,.12,1.3,0x5a3c26); b.call(0,.86,.66,2.9,.42,.05,0x7a2430)
	for x in [-1.4,1.4]: b.call(x,1.9,.62,.14,2.5,.1,0x8a5a30); b.call(x,1.9,-.62,.1,2.5,.1,0x5a3c26); b.call(x*.93,1.9,.6,.2,2.1,.06,0x7a2430)
	b.call(0,3.12,.62,3.1,.42,.1,0x8a5a30); b.call(0,3.12,.68,2.7,.24,.04,0xd0a24a); b.call(0,3.05,0,2.9,.08,.12,0x3a2a20); b.call(0,3.3,-.45,2.9,.1,.5,0x5a3c26)
	b.call(0,1.95,-.6,2.75,2.2,.04,0x5a7a94); b.call(0,1.2,-.57,2.75,.7,.03,0x7a7a48); b.call(.7,1.75,-.56,.5,.8,.03,0xa89878); b.call(-.6,1.65,-.56,.8,.5,.03,0x94866c)
	for i in 4: b.call(.52+i*.12,2.2,-.55,.07,.12,.03,0xa89878)
	for x in [-1.0,1.0]: for z in [-.6,.6]: q.tubo([[Vector3(x,.42,z-.04),Vector3(.42,0,0),Vector3(0,.42,0),Geo.col(0x4a3020)],[Vector3(x,.42,z+.04),Vector3(.42,0,0),Vector3(0,.42,0),Geo.col(0x4a3020)]],12)
	var m:=MeshInstance3D.new(); m.mesh=q.mesh(_mat(.1)); tea.add_child(m)
	for i in mini(3,pupi()): var a:=Attore.new(); tea.add_child(a); a.crea(g,"paladino",.72,"-"); a.vis.top_level=false; a.position=Vector3(-.85+i*.85,1.05,.12); a.vis.transform=Transform3D(Basis().scaled(Vector3.ONE*.72),Vector3.ZERO); a.an.fermo=&"Idle"; a.an.passo(.01,0,0,false); a.set_process(false)
# la Quarantana: la vedova di Carnevale, appesa tra due case del Rione Junno. Patata ai piedi e una penna sola rimasta
var qua:Node3D
func _quarantana():
	qua=_posa(0,2614.5); qua.rotation.y=PI; var q:=Geo.new(false,7); q.varia=.06; var N:=0x1d1a20; var C:=func(k): return Geo.col(k)
	var f:=func(u): return Vector3(lerpf(-4.4,4.4,u),5.0-.9*sin(u*PI),0)
	for i in 10: var a:=i/10.0; var e:=(i+1)/10.0; q.tubo([[f.call(a),Vector3(0,.018,0),Vector3(0,0,.018),C.call(0xb8a884)],[f.call(e),Vector3(0,.018,0),Vector3(0,0,.018),C.call(0xb8a884)]],5)
	q.tubo([R(4.1,.012,0xb8a884),R(3.86,.012,0xb8a884)],5); q.tubo([R(2.62,.34,N),R(3.0,.24,N),R(3.3,.13,0x2a2630),R(3.42,.17,N),R(3.52,.06,N)],10,true,true,.04); q.sasso(Transform3D(Basis().scaled(Vector3(.11,.13,.11)),Vector3(0,3.67,.075)),C.call(0xe4d4b4),1,.02,2); q.tubo([R(3.55,.14,N),R(3.7,.145,N),R(3.84,.06,N)],8)
	for s in [-1,1]: q.tubo([[Vector3(s*.14,3.4,0),Vector3(0,.05,0),Vector3(0,0,.05),C.call(N)],[Vector3(s*.42,3.2,.12),Vector3(0,.035,0),Vector3(0,0,.035),C.call(N)]],6); q.scatola(Transform3D(Basis(),Vector3(s*.04,3.69,.18)),Vector3(.026,.022,.02),C.call(0x140d0c)) 
	q.tubo([[Vector3(.44,2.8,.14),Vector3(.012,0,0),Vector3(0,0,.012),C.call(0x8a6a40)],[Vector3(.44,3.5,.14),Vector3(.012,0,0),Vector3(0,0,.012),C.call(0x8a6a40)]],5); q.sasso(Transform3D(Basis().scaled(Vector3(.07,.13,.07)),Vector3(.44,3.45,.14)),C.call(0xe8e0d0),1,.1,3); q.tubo([[Vector3(-.42,3.18,.14),Vector3(.004,0,0),Vector3(0,0,.004),C.call(0xe8e0d0)],[Vector3(-.42,2.7,.14),Vector3(.03,0,0),Vector3(0,0,.03),C.call(0x8a6a40)]],5)
	q.sasso(Transform3D(Basis().scaled(Vector3(.12,.1,.12)),Vector3(0,2.48,0)),C.call(0xa8845a),1,.08,4); for i in 6: q.sasso(Transform3D(Basis().scaled(Vector3.ONE*.012),Vector3(cos(i*1.05)*.12,2.49,sin(i*1.05)*.12)),C.call(0x2a1c14),0,0) # i sei buchi delle penne tolte
	q.scatola(Transform3D(Basis(Vector3.BACK,-.7),Vector3(.16,2.56,.04)),Vector3(.05,.3,.012),C.call(0xeee8dc))
	var m:=MeshInstance3D.new(); m.mesh=q.mesh(_mat(.15)); qua.add_child(m)
# le berte: girano in alto finche' Diomede sogna la guerra, poi si posano attorno alla tomba
var berte:Node3D
func _berte():
	berte=Node3D.new(); add_child(berte); var giu:bool=S().boss.get("diomede",false)
	for i in 3: var m:=MeshInstance3D.new(); m.mesh=g.X.stormo(); m.cast_shadow=0; berte.add_child(m); m.position=[Vector3(-5,20.5,3357),Vector3(5.6,20.5,3356),Vector3(.6,20.5,3352)][i] if giu else Vector3(0,38+i*4,3330-i*90); m.scale=Vector3(.9,.12,.9) if giu else Vector3.ONE*1.6; m.rotation.y=i*2.1; m.set_meta("o",m.position)
func gatta(q): var n:=Gatta.new(); add_child(n); n.crea(self,q); gatte.append(n)
func persona(q)->Dictionary:
		var a:=Attore.new(); add_child(a); a.crea(g,q.t,.98 if q.t in ["cristalda","biancal"] else .92 if q.t in ["mena","masciara"] else 1.1 if q.t.begins_with("baborca") else 1.0,"-"); a.metti(Vector3(q.x,0,q.z),q.yaw); a.an.fermo=&"Idle_FoldArms" if q.t=="mena" else &"Idle"
		if q.t=="rocco": _tamburello(a)
		gen.append({q=q,a=a}); return gen[-1]
# quello di cui parla lo scazzamurill, quando gli si rende lo zucchetto
func posa_tesoro():
	var q:Dictionary=D.tesoro
	if tes or Gente.passi(self,"folletto")!=3 or Terreno.zona_di(q.z)!=g.zona: return
	tes=_posa(q.x,q.z); var m:=MeshInstance3D.new(); m.mesh=modello("tesoro"); m.rotation=Vector3(.35,.4,.2); tes.add_child(m); tes.add_child(alone(Color(1,.8,.3),1.0,3.4))
func sveglia_peso(): peso=Peso.new(); add_child(peso); peso.siede(self)
func scava():
	tes.visible=false; tes=null; Gente.avanza(self,"folletto",5); g.sfx("pick"); g.polvere(g.P.position,16); S().tears+=int(D.tesoro.n); fiasca(); g.msg(Lingua.t("Un'olla piena, sepolta chissà da chi: %d lacrime e un'ampolla d'olio in più.")%int(D.tesoro.n),6); g.salva()
# la gatta degli ulivi si fa riconoscere
func rivela(n:Gatta):
	n.sbuffo(); g.sfx("v_gatta",.8,-3,n.position); gatte.erase(n); n.queue_free(); Gente.avanza(self,"masciara",1)
	for q in D.gente:
		if q.id=="masciara": parla(persona(q))
func _tamburello(a:Attore):
	var at:=BoneAttachment3D.new(); at.bone_name="hand_l"; a.sk.add_child(at); var q:=Geo.new(false,2); q.varia=.05; var X:=func(x,r,k): return [Vector3(0,.12,x),Vector3(r,0,0),Vector3(0,r,0),Geo.col(k)]
	q.tubo([X.call(-.03,.19,0x8a4a2c),X.call(.0,.2,0x8a4a2c),X.call(.03,.19,0x8a4a2c),X.call(.032,.16,0xeadcc0)],16)
	for i in 8: q.sasso(Transform3D(Basis().scaled(Vector3(.03,.03,.012)),Vector3(cos(i*.785)*.2,.12+sin(i*.785)*.2,0)),Geo.col(0xe0b25c),0,0)
	var m:=MeshInstance3D.new(); m.mesh=q.mesh(_mat(0)); at.add_child(m)
func aggiorna():
	if persa: persa.queue_free(); persa=null
	var l=S().lost
	if l and Terreno.zona_di(l.z)==g.zona and not g.T.dentro(l.x,l.z): # i luoghi rifatti nella 2.6 e 2.7: le lacrime perse tornano a una focara
		var v=D.focare.filter(func(f): return Terreno.zona_di(f.z)==g.zona); v.sort_custom(func(a,b): return absf(a.z-l.z)<absf(b.z-l.z)); l.x=v[0].x; l.z=v[0].z-1.8
	if l and Terreno.zona_di(l.z)==g.zona:
		persa=_posa(l.x,l.z); var m:=MeshInstance3D.new(); m.mesh=modello("persa"); m.position.y=.9; persa.add_child(m); persa.add_child(alone(Color(1,.4,.3),1.0,2.2))
func disegna(dt:float):
	if g.S==null: return
	var T:float=g.now; var P=g.P
	for q in pag:
		q.n.visible=g.modo in ["gioco","fuoco","pausa"] and d2(q.p.x,q.p.z)<34
		if not q.n.visible: continue
		var nu:bool=q.p.has("id") and not S().letti.has(q.p.id); q.m.position.y=2.45+sin(T*2+q.p.x)*.07; q.m.rotation=Vector3(1.05,g.cy+PI+sin(T*.9+q.p.x)*.35,0); q.m.material_override.emission_energy_multiplier=1.0 if nu else .15; q.m.material_override.albedo_color=Color.WHITE if nu else Color(.6,.56,.54)
	for q in rel: q.m.position.y=.74+sin(T*2.2)*.06; q.m.rotation.y=T*.7
	if persa: persa.get_child(0).rotation.y=T*2
	if foll: foll.disegna(dt)
	if peso: peso.disegna(dt)
	if seg: seg.disegna(dt)
	if bab: bab.disegna(dt)
	if fio: fio.disegna(dt)
	if uri: uri.disegna(dt)
	for n in gatte: n.disegna(dt)
	if is_instance_valid(berte) and not S().boss.get("diomede",false):
		for i in berte.get_child_count(): var m=berte.get_child(i); var a:=T*(.22+.03*i)+i*2.0; m.position=m.get_meta("o")+Vector3(cos(a)*(16+i*3),sin(T*.7+i)*1.5,sin(a)*(16+i*3)); m.rotation=Vector3(0,-a,.25)
	for q in gen:
		var a:Attore=q.a; var d:=d2(q.q.x,q.q.z); a.vis.visible=d<60 or g.modo=="scena"
		if not a.vis.visible: continue
		a.yaw=lerp_angle(a.yaw,a.verso(P) if d<6 else float(q.q.yaw),1-exp(-dt*4)); a.disegna(dt,dt,1)
func regole(dt:float):
	if foll: foll.regole(dt)
	if peso: peso.regole(dt)
	if fio: fio.regole(dt)
	for n in gatte.duplicate(): n.regole(dt)
	for q in gen:
		var d:=d2(q.q.x,q.q.z)
		if d<.85 and d>.01: g.P.spingi((g.P.position.x-q.q.x)/d*(.85-d),(g.P.position.z-q.q.z)/d*(.85-d))
# ---- cosa si puo' fare qui ----
func azione():
	if g.vi: return g.vi.azione()
	var a=null; var s:=S(); var m:=2.6
	if g.boss==null:
		for q in pag:
			var d:=d2(q.p.x,q.p.z)
			if d<6: nuova_pagina(q.p)
			if d<m: m=d; a=[q.p.t,g.msg.bind(q.p.m,10.0)]
		for i in D.focare.size():
			var f=D.focare[i]
			if absf(f.z-g.P.position.z)<3 and d2(f.x,f.z)<2.3: a=[Lingua.t("Riposa alla focara") if s.seen[i] else Lingua.t("Accendi la focara"),g.riposa.bind(i)]
		for c in cunicoli():
			if d2(c[0],c[1])<2.4 and (c[2]=="" or s.boss.get(c[2],false)): a=[c[3],viaggia.bind(c)]
		if a==null and not g.ha("remo") and not s.boss.get("pizzomunno",false) and d2(33.6,-618.6)<2.4: a=[Lingua.t("Guarda la barca"),guarda_barca]
		if a==null and not s.boss.get("pizzomunno",false) and d2(54.6,-642.0)<2.2: a=[Lingua.t("Guarda il sandalo"),g.msg.bind(Lingua.t("Una barca di lago, a fondo piatto. Viene da Varano, e chi la spingeva dorme. Finché il gigante di Vieste tira le catene, da questa riva non si stacca niente."),8.0)]
		for q in por:
			if aperta(q.q,S()) or d2(q.q.x,q.q.z)>maxf(2.6,q.q.l*.5): continue
			if q.q.has("boss"): a=[Lingua.t("Spingi il cancello"),g.msg.bind(Lingua.t("È chiuso. Lo tiene il Cavaliere, finché sta in piedi."),3.5)]; continue
			if q.q.has("npc") and g.ha(q.q.id): a=[Lingua.t("Apri con la chiave di Mena"),apri.bind(q)]; continue
			if q.q.has("npc"): a=[Lingua.t("Spingi il cancello"),g.msg.bind(Lingua.t("È chiuso a chiave. La tiene Mena, quella che non dorme: sta a Largo Chiesa Madre, davanti alla chiesa."),6.0)]; continue
			if q.q.has("campane"): a=[Lingua.t("Spingi il cancello"),g.msg.bind(Lingua.t("Non si muove. Sul ferro ci sono tre campane incise: %s.")%[Lingua.t("sono tutte mute"),Lingua.t("una è consumata, come se qualcuno l'avesse toccata adesso"),Lingua.t("ne resta una")][mini(uri.suonate(),2)],5.0)]; continue
			if q.q.has("mini"): a=[Lingua.t("Spingi il cancello"),g.msg.bind(Lingua.t("È sbarrato. La chiave la tiene Dragut."),3.5)]; continue
			a=[Lingua.t("Apri il cancello"),apri.bind(q)] if (g.P.position.x-q.q.x)*q.q.verso[0]+(g.P.position.z-q.q.z)*q.q.verso[1]<0 else [Lingua.t("Spingi il cancello"),g.msg.bind(Lingua.t("È chiuso dall'altra parte."),3.0)]
		for q in cal: if a==null: a=_calata_qui(q)
		if not g.E.any(func(e): return e.ai=="chase" and e.st!="dead" and g.P.dist(e)<9):
			for q in gen:
				if d2(q.q.x,q.q.z)<2.5: a=[Lingua.t("Parla con ")+Lingua.con(q.q.n.split(",")[0]),parla.bind(q)]; break
			for n in gatte:
				if n.ferma and d2(n.position.x,n.position.z)<2.2: a=[Lingua.t("Accarezza la gatta"),rivela.bind(n)]
	if foll and foll.azione(): a=foll.azione()
	if peso and peso.azione(): a=peso.azione()
	if seg and seg.azione(): a=seg.azione()
	if bab and bab.azione(): a=bab.azione()
	if fio and fio.azione(): a=fio.azione()
	if uri and uri.azione(): a=uri.azione()
	if tes and d2(D.tesoro.x,D.tesoro.z)<1.8: a=[Lingua.t("Scava"),scava]
	for q in rel:
		if d2(q.r.x,q.r.z)<1.9: a=[Lingua.t("Raccogli l'oggetto"),prendi_rel.bind(q)]
	for q in cas:
		if d2(q.q.x,q.q.z)<1.8 and not q.ap: a=[Lingua.t("Apri la cassa"),apri_cassa.bind(q)]
	for q in lam:
		if d2(q.q.x,q.q.z)<1.9: a=[Lingua.t("Raccogli la lama"),_raccogli_lama.bind(q)]
	for q in ogg:
		if d2(q.x,q.z)<1.7: a=[Lingua.t("Prendi l'ampolla") if q.k=="oil" else Lingua.t("Raccogli le lacrime") if q.k=="tears" else Lingua.t("Raccogli: ")+D.usi[q.k].n.to_lower(),raccogli.bind(q)]
	if s.lost and persa and d2(s.lost.x,s.lost.z)<1.6: s.tears+=int(s.lost.n); g.msg(Lingua.t("Hai ripreso %d lacrime.")%int(s.lost.n)); s.lost=null; aggiorna(); g.sfx("pick")
	return a
func prendi_lama(id:String):
	if S().lame.has(id): return
	S().lame.append(id); mostra_lama(id); g.salva()
func mostra_lama(id:String): var A:Dictionary=D.armi[id]; g.sfx("pick"); g.hud.reliquia({n=A.n,m=A.m,e=Lingua.t("%s Si impugna dallo zaino o a una focara.")%A.x,svg=A.svg})
func _raccogli_lama(q): q.n.visible=false; lam.erase(q); prendi_lama(q.q.id)
# ---- casse: una cassapanca col coperchio, che resta aperta ----
var cas:=[]
func cassa(q):
	var ap:bool=S().casse.has(q.id); var n:=_posa(q.x,q.z); n.rotation.y=q.y; var m:=MeshInstance3D.new(); m.mesh=modello("cassa"); n.add_child(m); var c:=MeshInstance3D.new(); c.mesh=modello("coperchio"); c.position=Vector3(0,.5,-.27); n.add_child(c); var l=null
	if ap: c.rotation.x=-1.75
	else: l=alone(Color(1,.72,.34),.9,2.6); n.add_child(l)
	cas.append({q=q,n=n,c=c,l=l,ap=ap})
func apri_cassa(q):
	q.ap=true; S().casse.append(q.q.id); g.sfx("stag",.7,-8); if q.l: q.l.queue_free()
	var tw:=create_tween(); tw.tween_property(q.c,"rotation:x",-1.75,.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); g.lampi.getta(q.n.position+Vector3.UP*.7,18,Color(2.4,1.7,.6),1.8,.8,-1.4,.03); g.salva(); g.poi(.5,ricevi.bind(q.q.d))
func ricevi(d:Dictionary): # veste, ferro, lacrime, usi
	var L:=[]
	if d.has("lacrime"): S().tears+=int(d.lacrime); L.append(Lingua.t("%d lacrime d'ulivo.")%d.lacrime)
	if d.has("uso"): dai(d.uso,int(d.get("n",1))); L.append("%s ×%d."%[D.usi[d.uso].n,int(d.get("n",1))])
	if d.has("ferro"): S().ferro+=int(d.ferro); L.append(Lingua.t("Ferro battuto ×%d: a una focara tempra una lama.")%d.ferro)
	if L: g.msg(" ".join(L),6)
	if d.has("veste"): veste(d.veste)
	g.sfx("pick"); g.salva()
func veste(id:String):
	if S().robe.has(id): return
	S().robe.append(id); var v:=Robe.di(id); g.M.nuove[id]=true; g.hud.reliquia({n=v.n,m=v.m,e=Robe.dillo(id)+Lingua.t(". Si mette dallo zaino."),svg=v.svg}); g.salva()
func prendi_rel(q): q.n.visible=false; rel.erase(q); trova(q.r.id)
func raccogli(q):
	S().items.append(q.i); q.n.visible=false; ogg.erase(q); g.sfx("pick")
	if q.k=="oil": fiasca(); g.msg(Lingua.t("Un'ampolla d'olio in più."))
	elif q.k=="tears": var n:=lacrime_a_terra(q.z); S().tears+=n; g.msg(Lingua.t("%d lacrime d'ulivo.")%n)
	else: dai(q.k); g.msg(D.usi[q.k].n+". "+D.usi[q.k].d,5)
	g.salva()
static func lacrime_a_terra(z:float)->int: return 220+110*Nemico.grado(z) # piu' generose verso sud
func nuova_pagina(p):
	if not p.has("id") or S().letti.has(p.id): return
	S().letti.append(p.id); g.sfx("pick"); g.hud.pagina(Lingua.t("Nuova pagina: %s")%p.n); g.M.pagU=p.id; g.salva()
func trova(id:String):
	if g.ha(id): return
	S().rel.append(id); mostra(id); g.salva()
	if id=="strummolo": g.poi(9.0,func(): g.msg(Lingua.t("Tieni premuto %s per avvolgere lo spago, lascia per lanciare. Premilo ancora e la trottola torna, passando in mezzo ai nemici.")%g.lab("lancio"),9))
func mostra(id:String): g.sfx("pick"); g.hud.reliquia(scheda(id))
func scheda(id:String)->Dictionary:
	for r in D.rel:
		if r.id==id: return r
	return {}
# ---- passaggi. [x, z, boss richiesto, testo, scena, arrivo] ----
func cunicoli()->Array:
	var p=D.punti; var b=S().boss; var F=D.focare[4]; var u=p.uscita
	return [[p.pes[0],p.pes[1],"dama",Lingua.t("Scendi nelle segrete"),"segrete",[p.su[0],p.su[1]+1.6,0.0,Lingua.t("Segrete del castello")]],
		[p.su[0],p.su[1],"",Lingua.t("Risali nel cortile"),"",[p.pes[0]+2,p.pes[1],PI/2,Lingua.t("Castello di Peschici")]],
		[p.giu[0],p.giu[1],"",Lingua.t("Sali all'abbazia di Calena"),"calena",[0.0,3613.6,0.0,"Calena"]],
		[34.6,2007.0,"",Lingua.t("Torna a Calena"),"",[-4.0,3786.6,PI,Lingua.t("Piana di Calena")]],
		[u[0],u[1],"pizzomunno",Lingua.t("Entra nella foresta"),"umbra",[0.0,4203.6,0.0,"Foresta Umbra"]],
		[0.0,2601.2,"",Lingua.t("Scendi nella foresta"),"umbra",[0.0,4406.4,PI,"Foresta Umbra"]],
		[33.6,-618.6,"" if g.ha("remo") else "pizzomunno",Lingua.t("Sali sulla barca per le Tremiti"),"tremiti",[0.0,3002.6,0.0,"San Nicola"]],
		[0.0,3000.9,"",Lingua.t("Sali sulla barca per Peschici"),"",[37.0,-616.6,.6,Lingua.t("Baia di Peschici")]],
		[-9.6,2784.0,"gargano",Lingua.t("Scendi nelle cripte, verso gli ulivi"),"uliveto",[0.0,-74.6,0.0,D.focare[0].n]],
		[0.0,-77.6,"",Lingua.t("Prendi la strada del monte"),"monte",[-7.8,2784.0,PI/2,Lingua.t("Grotta dell'Arcangelo")] if b.get("gargano",false) else [0.0,2602.8,0.0,"Monte Sant'Angelo"]],
		[0.0,266.0,"tarantata",Lingua.t("Prendi la strada del Salento"),"otranto",[0.0,918.6,0.0,"Otranto"]],
		[0.0,915.4,"",Lingua.t("Torna alla scogliera"),"",[0.0,262.5,PI,Lingua.t("Scogliera del trabucco")]],
		[13.2,2239.0,"pizzomunno",Lingua.t("Sali sulla barca per le Tremiti"),"tremiti",[0.0,3002.6,0.0,"San Nicola"]],
		[-6.4,3000.9,"pizzomunno",Lingua.t("Sali sulla barca per Vieste"),"",[10.8,2238.4,-PI/2,Lingua.t("Spiaggia del Pizzomunno")]],
		[0.0,3611.0,"",Lingua.t("Scendi nella cripta"),"",[p.giu[0],p.giu[1]-1.6,PI,Lingua.t("Cripta di Calena")] if b.get("dama",false) else [F.x,F.z-1.8,F.yaw,F.n]],
		[-4.0,3789.2,"",Lingua.t("Prendi la strada di Vieste"),"vieste",[37.6,2007.0,PI/2,"Vieste"]],
		[0.0,4201.4,"",Lingua.t("Prendi la strada di Vieste"),"vieste",[u[0]+1.6,u[1]-1.2,2.2,Lingua.t("Spiaggia del Pizzomunno")] if b.get("pizzomunno",false) else [37.6,2007.0,PI/2,"Vieste"]],
		[0.0,4409.0,"",Lingua.t("Prendi la strada del monte"),"monte",[0.0,2602.8,0.0,"Monte Sant'Angelo"]],
		[-54.0,4301.8,"",Lingua.t("Prendi il tratturo per Calena"),"",[46.8,3777.4,PI,Lingua.t("Colle di Sant'Elia")]],
		[47.0,3779.6,"",Lingua.t("Prendi il tratturo per la foresta"),"",[-53.8,4304.4,0.0,"Foresta Umbra"]],
		[12.4,3329.8,"diomede",Lingua.t("Scendi alle barche"),"tremiti",[0.0,3004.6,PI,Lingua.t("Marina di San Nicola")]],
		[54.6,-642.0,"pizzomunno",Lingua.t("Sali sul sandalo per il lago di Varano"),"uria",[0.0,5405.4,0.0,Lingua.t("Riva di Varano")]],
		[0.0,5403.4,"",Lingua.t("Torna alla baia di Peschici"),"",[52.4,-641.0,-1.2,Lingua.t("Baia di Peschici")]],
		[0.0,5580.0,"tauro",Lingua.t("Riavvolgi il filo"),"",[2.6,5411.0,1.2,Lingua.t("Casa di Nunzia")]]]
func guarda_barca(): # il remo ce l'ha Pizzomunno
	g.sfx("v_berta",.9,-14); g.msg(Lingua.t("La barca c'è, il remo no: se l'è preso il gigante che aspetta a Vieste. Dal largo, dove stanno le Tremiti, piange un neonato. Poi un altro."),9)
# il gozzo sulla spiaggia del Pizzomunno, dalla parte del mare
func _gozzo():
	_scafo(15.6,2239,.4,g.T.quota(12.5,2239)-.25)
func _scafo(x:float,z:float,r:float,y:float)->Node3D:
	var n:=Node3D.new(); add_child(n); n.position=Vector3(x,y,z); n.rotation=Vector3(0,r,.12); n.scale=Vector3.ONE*1.15; var q:=Geo.new(false,8); q.varia=.05; var V:=[]; var B:=Geo.col(0xe8e0cc); var L:=Geo.col(0x5a4030)
	var F:=func(a,b,c,d,k): q.tri(a,b,d,k); q.tri(b,c,d,k)
	for i in 9: var u:=i/8.0*2-1; var w:=.85*sqrt(maxf(.02,1-pow(absf(u),2.6))); var su:=.72+.35*u*u; V.append([Vector3(0,.12*u*u,u*2.1),Vector3(w*.62,.3+.1*u*u,u*2.2),Vector3(w,su,u*2.35),Vector3(-w*.62,.3+.1*u*u,u*2.2),Vector3(-w,su,u*2.35)])
	for i in 8:
		for l in [[0,1],[1,2],[0,3],[3,4]]: var k:=Geo.col(0x2f6a8a) if l[1] in [2,4] else B; var fu:bool=l[1]<3; F.call(V[i][l[0]],V[i+1][l[0]],V[i+1][l[1]],V[i][l[1]],k if fu else L); F.call(V[i][l[1]],V[i+1][l[1]],V[i+1][l[0]],V[i][l[0]],L if fu else k)
	for u in [-.8,.5]: q.scatola(Transform3D(Basis(),Vector3(0,.55,u)),Vector3(1.35,.06,.32),L)
	q.tubo([[Vector3(.5,.7,-1.6),Vector3(.035,0,0),Vector3(0,.035,0),L],[Vector3(.25,.8,1.7),Vector3(.035,0,0),Vector3(0,.035,0),L]],6); q.scatola(Transform3D(Basis(),Vector3(.55,.69,-1.9)),Vector3(.2,.04,.7),B) # il remo
	var m:=MeshInstance3D.new(); m.mesh=q.mesh(_mat(.1)); n.add_child(m); return n
func viaggia(c):
	var A=c[5]; g.mira=null
	if c[4]!="" and not S().scene.has(c[4]): g.scena(c[4],g.passa.bind(A[0],A[1],A[2],A[3]))
	else: g.passa(A[0],A[1],A[2],A[3])
# ---- zaino ----
func dai(k:String,n:=1): S().bag[k]=S().bag.get(k,0)+n
func fiasca(): S().oil+=1; g.P.oil+=1
func borsa()->Array: return D.usi.keys().filter(func(k): return S().bag.get(k,0)>0)
func applica_uso(k:String):
	var P=g.P
	if S().bag.get(k,0)<1: return
	S().bag[k]-=1
	match k:
		"frisella": P.hp=minf(g.vita(),P.hp+g.vita()*.34); g.sfx("heal"); g.lampi.getta(P.mid(),12,Color(2.2,1.7,.6),2,.7,-2,.03)
		"pepe": P.pepe=g.now+45; g.sfx("fury"); g.lampi.getta(P.mid(),18,Color(3,.5,.2),3,.8,-3,.03)
		"pietra":
			g.X.onda(P.position,6.5,Color(1.6,1.2,.6)); P.bagliore(Color(1.2,.9,.5),1.0); g.sfx("bell"); g.lampi.getta(P.mid(1.6),26,Color(3,2.2,1),6,.7,2,.035)
			for e in g.E:
				if e.st=="dead" or e.exec or e.inv>0 or P.dist(e)>6.8: continue
				e.stordisci(48)
				if not e.boss and e.st!="groggy": e.barcolla(); e.cd=maxf(e.cd,1.2)
		"sale": P.sale=g.now+45; g.sfx("charge"); g.lampi.getta(P.mid(),18,Color(2.5,2.5,2.5),3,.8,3,.03)
	g.salva()
# ---- gente ----
func parla(q):
	chi=q.a
	if q.a.tipo!="mena": q.a.an.fermo=&"Idle_Talking"; q.a.an.stacca(.3)
	var d:Dictionary=Gente.dice(self,q.q.id); d.n=q.q.n; g.mira=null; g.P.vis.visible=false; g.M.dialogo(d)
func saluta():
	if is_instance_valid(chi) and chi and not chi.has_meta("seduto"): chi.an.fermo=&"Idle_FoldArms" if chi.tipo=="mena" else &"Idle"; chi.an.stacca(.4)
	chi=null; g.torna(); g.salva()
func lacrime(n:int): S().tears+=n; g.msg(Lingua.t("%d lacrime.")%n)
