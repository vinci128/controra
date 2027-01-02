class_name Segni extends Node3D
# Quello che cambia un luogo per sempre: i tre ceri di Calena e i frati in fila, il campanaccio della foresta e il gregge che torna. I posti sono in `segni` di gioco.json
const FRATI=[[19.0,3646.6],[23.6,3643.9],[19.0,3650.6],[23.2,3653.0],[19.0,3654.6],[23.2,3657.0]] # nella chiesa nuova, verso l'altare
const PECORE=[[-41.2,4336.6,.4],[-45.6,4331.4,2.2],[-42.0,4329.6,-1.0],[-47.2,4333.6,1.2],[-43.4,4338.4,2.9],[-39.8,4333.4,-2.2],[-45.0,4336.4,.0]]
var C; var L:=[]; var fr:=[]; var pe:=[]
func S()->Dictionary: return C.S()
func crea(cose):
	C=cose
	for q in C.D.segni:
		if Terreno.zona_di(q.z)!=C.g.zona: continue
		if q.k=="cero": _cero(q)
		elif Gente.passi(C,q.id)==0: _campanaccio(q)
	if C.g.zona=="terra": _trullo(Gente.passi(C,"serraglia"))
	if C.g.zona=="calena" and Gente.otto(S()): _processione()
	if C.g.zona=="umbra" and Gente.campanaccio(C)==2: _gregge()
func _nodo(x:float,z:float,yaw:=0.0)->Node3D: var n:=Node3D.new(); add_child(n); n.position=Vector3(x,C.g.T.quota(x,z),z); n.rotation.y=yaw; return n
func _pezzo(n:Node3D,q:Geo,acc:=.1)->MeshInstance3D: var m:=MeshInstance3D.new(); m.mesh=q.mesh(C._mat(acc)); n.add_child(m); return m
static func _fiamma()->MeshInstance3D: # grande abbastanza da vedersi da lontano
	var q:=Geo.new(false,4); q.sasso(Transform3D(Basis().scaled(Vector3(.05,.12,.05)),Vector3(0,.1,0)),Color.WHITE,1,0); var s:=StandardMaterial3D.new(); s.shading_mode=0; s.albedo_color=Color(3.2,1.7,.55); var m:=MeshInstance3D.new(); m.mesh=q.mesh(s); m.cast_shadow=0; return m
func _cero(q): # il candelabro di ferro, col cero grosso
	var n:=_nodo(q.x,q.z); var o:=Geo.new(false,7); o.varia=.05; var K:=func(y,r,k): return [Vector3(0,y,0),Vector3(0,0,r),Vector3(r,0,0),Geo.col(k)]
	for i in 3: var a:=i*TAU/3; o.tubo([[Vector3(0,.32,0),Vector3(.022,0,0),Vector3(0,.022,0),Geo.col(0x2c2724)],[Vector3(cos(a)*.27,.0,sin(a)*.27),Vector3(.022,0,0),Vector3(0,.022,0),Geo.col(0x2c2724)]],5)
	o.tubo([K.call(.26,.025,0x2c2724),K.call(.6,.04,0x3a332e),K.call(.64,.025,0x2c2724),K.call(1.02,.025,0x2c2724),K.call(1.05,.16,0x3a332e),K.call(1.09,.17,0x2c2724),K.call(1.1,.07,0xe6d9b8),K.call(1.52,.062,0xefe4c4),K.call(1.53,.02,0xefe4c4)],10); _pezzo(n,o)
	var f:=_fiamma(); f.position.y=1.52; n.add_child(f); var al:Node3D=C.alone(Color(1,.75,.4),.9); n.add_child(al); var l:=OmniLight3D.new(); l.light_color=Color(1,.68,.34); l.omni_range=6; l.light_energy=1.6; l.position.y=1.8; n.add_child(l); var e:={q=q,n=n,f=f,l=l,al=al,y=1.52}; L.append(e); _acceso(e)
func _acceso(e): var v:bool=Gente.passi(C,e.q.id)>0; e.f.visible=v; e.l.visible=v; e.al.visible=not v
func _campanaccio(q):
	var n:=_nodo(q.x,q.z); var s:=MeshInstance3D.new(); s.mesh=C.modello(q.id); s.position.y=.72; n.add_child(s); n.add_child(C.alone(Color(1,.75,.4),1.0,3.4)); L.append({q=q,n=n})
func _processione(): # sei frati che dormono in fila, e i ceri lasciati lungo la strada
	for i in FRATI.size():
		var a:=Attore.new(); add_child(a); a.crea(C.g,"converso",1.0+.03*(i%3),"-"); a.metti(Vector3(FRATI[i][0],0,FRATI[i][1]),PI+.12*(i%3-1)); a.an.fermo=&"Idle"; fr.append(a)
	var o:=Geo.new(false,3); o.varia=.04
	for i in 9: for s in [-1,1]:
		var z:=3661.5+i*1.55; var x:float=s*1.25; if absf(z-3667.3)<.9: continue
		var y:float=C.g.T.quota(x,z); var h:float=.3+.08*((i*3+s+4)%4); o.tubo([[Vector3(x,y-.02,z),Vector3(0,0,.05),Vector3(.05,0,0),Geo.col(0xe6d9b8)],[Vector3(x,y+h,z),Vector3(0,0,.04),Vector3(.04,0,0),Geo.col(0xefe4c4)]],7); var f:=_fiamma();  f.position=Vector3(x,y+h-.01,z); add_child(f)
	_pezzo(self,o)
	for z in [3663.0,3671.5]: var l:=OmniLight3D.new(); l.light_color=Color(1,.68,.34); l.omni_range=6; l.light_energy=1.0; l.position=Vector3(0,1.4,z); add_child(l)
func _pecora(k:int)->Node3D:
	var n:=Node3D.new(); var o:=Geo.new(false,k+2); o.varia=.05; var B:=[Geo.col(0xd9cfb8),Geo.col(0xc9bda2),Geo.col(0xe4dccb)]; var M:=Geo.col(0x4a3c32)
	o.sasso(Transform3D(Basis().scaled(Vector3(.27,.26,.42)),Vector3(0,.55,0)),B[k%3],1,.12,k)
	for i in 14: var a:=i*2.4; var u:=-.9+1.8*(i+.5)/14; o.sasso(Transform3D(Basis().scaled(Vector3.ONE*.12),Vector3(cos(a)*.21*sqrt(1-u*u*.7),.57+sin(a)*.19*sqrt(1-u*u*.7),u*.38)),B[(i+k)%3],0,.2,i)
	for x in [-.13,.13]: for z in [-.24,.24]: o.tubo([[Vector3(x,.42,z),Vector3(.045,0,0),Vector3(0,0,.045),M],[Vector3(x,0,z),Vector3(.03,0,0),Vector3(0,0,.03),M]],5)
	var m:=MeshInstance3D.new(); m.mesh=o.mesh(C._mat(.05)); n.add_child(m); var t:=Geo.new(false,9); t.varia=.04 # la testa a parte: dondola
	t.sasso(Transform3D(Basis().scaled(Vector3(.095,.11,.17)),Vector3(0,.0,.12)),M,1,.06,k); t.sasso(Transform3D(Basis().scaled(Vector3(.11,.08,.1)),Vector3(0,.08,.02)),B[k%3],0,.15,k)
	for s in [-1,1]: t.sasso(Transform3D(Basis(Vector3.BACK,s*-.5).scaled_local(Vector3(.09,.025,.045)),Vector3(s*.13,.05,.05)),M,0,.1,k)
	var h:=MeshInstance3D.new(); h.mesh=t.mesh(C._mat(.05)); h.position=Vector3(0,.72,.4); n.add_child(h); n.set_meta("testa",h); return n
func _gregge():
	for i in PECORE.size():
		var q=PECORE[i]; var n:=_pecora(i); add_child(n); n.position=Vector3(q[0],C.g.T.quota(q[0],q[1]),q[1]); n.rotation.y=q[2]; n.scale=Vector3.ONE*(1.0+.08*(i%3)); pe.append(n)
# il trullo di mastro Cataldo a Largo Martellotta: senza la serraglia si ferma a meta'; 2 finito, 3 un mucchio di pietre
const TRULLO=Vector2(-12.8,14.6)
func _trullo(k:int):
	var n:=_nodo(TRULLO.x,TRULLO.y,.9); var o:=Geo.new(false,12); o.varia=.07; var W:=Geo.col(0xe9e2d2); var P_:=Geo.col(0x8f887a); var N:=Geo.col(0x1a1412); var G_:=[Geo.col(0x5f584b),Geo.col(0x504a3f),Geo.col(0x6d6557)]; var r:=RandomNumberGenerator.new(); r.seed=8
	var giro:=func(y0:float,y1:float,ra:float,rb:float,c:Color,apre:=.0): # un filare di conci, aperto sulla porta (verso +z)
		for i in 22:
			var a:=(i+.5)*TAU/22; if absf(wrapf(a,-PI,PI))<apre: continue
			var m:=(ra+rb)/2; o.scatola(Transform3D(Basis(Vector3.UP,a),Vector3(sin(a)*(m-.2),(y0+y1)/2,cos(a)*(m-.2))),Vector3(TAU*m/22*1.06,y1-y0,.42),c if c==W else G_[(i+int(y0*9))%3])
	if k<3: for i in 5: giro.call(i*.34-.1,i*.34+.25,2.0,2.0,W,.34)
	if k==2: # finito: cono di chiancarelle, pinnacolo bianco, il segno di calce, il lume acceso
		giro.call(1.6,1.94,2.0,2.0,W); for i in 14: var y:=1.94+i*.17; var ra:=2.16*(1-i/15.0)+.1; o.tubo([[Vector3(0,y,0),Vector3(0,0,ra),Vector3(ra,0,0),G_[i%3]],[Vector3(0,y+.18,0),Vector3(0,0,ra-.1),Vector3(ra-.1,0,0),G_[i%3]]],18,true,true,.03)
		o.tubo([[Vector3(0,4.3,0),Vector3(0,0,.3),Vector3(.3,0,0),W],[Vector3(0,4.55,0),Vector3(0,0,.16),Vector3(.16,0,0),W]],10); o.sasso(Transform3D(Basis().scaled(Vector3.ONE*.24),Vector3(0,4.75,0)),W,2,0)
		var F:=Transform3D(Basis(Vector3.RIGHT,-.72),Vector3(0,2.95,1.42)); for i in 14: var a:=i*TAU/14; o.scatola(F*Transform3D(Basis(Vector3.BACK,a),Vector3(cos(a),sin(a),0)*.36),Vector3(.05,.17,.02),W)
		o.scatola(F,Vector3(.05,.72,.02),W); o.scatola(F,Vector3(.72,.05,.02),W); o.scatola(Transform3D(Basis(),Vector3(0,.8,1.72)),Vector3(1.0,1.75,.1),Geo.col(0x5a3a26)); var l:=OmniLight3D.new(); l.light_color=Color(1,.68,.34); l.omni_range=6; l.light_energy=1.5; l.position=Vector3(.9,1.8,2.4); n.add_child(l)
	else: # le pietre aspettano in cerchio, o stanno per terra dove sono cadute
		for i in (46 if k<3 else 150): var a:=r.randf()*TAU; var q:=r.randf_range(2.1,2.5) if k<3 else sqrt(r.randf())*2.3; var s:=r.randf_range(.16,.34); var y:=.06 if k<3 else maxf(.05,(1.1-q*.48)*r.randf_range(.5,1.0)); if k<3 and absf(wrapf(a,-PI,PI))<.5: continue
		else: o.scatola(Transform3D(Basis.from_euler(Vector3(r.randf_range(-.4,.4),a,r.randf_range(-.4,.4))),Vector3(sin(a)*q,y,cos(a)*q)),Vector3(s*1.6,s*.6,s),G_[i%3] if k<3 or i%4 else W)
		if k<3: o.scatola(Transform3D(Basis(),Vector3(0,.02,0)),Vector3(2.6,.06,2.6),P_); o.sasso(Transform3D(Basis().scaled(Vector3.ONE*.24),Vector3(.9,.2,.3)),W,2,0)
	_pezzo(n,o,.06)
func azione():
	for e in L:
		if C.d2(e.q.x,e.q.z)>2.0 or Gente.passi(C,e.q.id)>0: continue
		return [Lingua.t("Accendi il cero"),accendi.bind(e)] if e.q.k=="cero" else [Lingua.t("Raccogli ")+e.q.act,prendi.bind(e)]
	return null
func accendi(e):
	Gente.avanza(C,e.q.id,1); _acceso(e); C.g.sfx("pick",.8); C.g.lampi.getta(e.n.position+Vector3(0,1.7,0),18,Color(3,1.7,.6),1.4,.8,-1.5,.03); C.g.salva(); var n:=Gente.ceri(C)
	if n<3: C.g.msg(Lingua.t("Il cero prende subito. %s")%(Lingua.t("Ne mancano due.") if n==1 else Lingua.t("Ne manca uno.")),5); return
	if not S().porte.has("torre"): S().porte.append("torre") # la porta che si apre un giorno solo
	C.g.sfx("bell",.8,-6); C.g.salva(); C.g.quando_libero(1.6,Gente.vicenda.bind(C,"otto",Gente.dopo_otto.bind(C)))
func prendi(e): e.n.visible=false; L.erase(e); Gente.avanza(C,e.q.id,1); C.g.sfx("bell" if e.q.id=="campanaccio" else "grind",.62,-6); C.g.hud.reliquia({n=e.q.n,m=e.q.m,e=e.q.e,svg=e.q.svg,id=e.q.id}); C.g.salva()
func disegna(dt:float):
	var T:float=C.g.now
	for e in L:
		if e.q.k=="cero": e.f.scale=Vector3(1,1+.16*sin(T*11+e.q.x)+.08*sin(T*17),1); e.l.light_energy=1.6+.25*sin(T*9+e.q.z)
		else: e.n.get_child(0).position.y=.74+sin(T*2.2)*.06; e.n.get_child(0).rotation.y=T*.7
	for a in fr:
		a.vis.visible=C.d2(a.position.x,a.position.z)<60 or C.g.modo=="scena"
		if a.vis.visible: a.disegna(dt,dt,1)
	for i in pe.size(): pe[i].get_meta("testa").rotation.x=.35+.25*sin(T*.6+i*1.9)
