class_name Gioco extends Node3D
# Regole a 120 passi al secondo, disegno alla frequenza dello schermo
var P:Giocatore; var E:=[]; var boss=null; var mira=null; var now:=0.0; var ult:=-9.0
var I:={x=0.0,y=0.0,run=false,guard=false,heavy=false,buf="",bt=0.0,gT=-9.0,lastG=-9.0}
var cy:=0.0; var cp:=.24; var cf:=Vector3.ZERO; var cd:=5.0; var cam:Camera3D; var scossa:=0.0; var stop:=0.0; var lento:=0.0; var rosso:=0.0; var nero:=1.0; var neroT:=0.0
var L:Node3D; var hud; var schegge:Schegge; var lampi:Schegge; var tiri:=[]; var attese:=[]; var detti:={}; var vinto:=false; var pausa:=false; var pad:=false; var padT:=-9.0; var dgT:=0.0; var spT:=-1.0; var ld:=0.0; var cambT:=0.0
var nebbia:MeshInstance3D; var muro:StaticBody3D; var luceF:OmniLight3D; var luceP:OmniLight3D; var amb:Environment; var giorno:=0.0; var giornoT:=0.0; var mus:=[]; var brano:=0; var suoni:={}; var voci:=[]; var iv:=0; var azione_ora=null; var ddt:=0.0; var qual:=1; var soleN:DirectionalLight3D
const AZ={su=[KEY_W],giu=[KEY_S],sx=[KEY_A],dx=[KEY_D],light=["m1",JOY_BUTTON_RIGHT_SHOULDER],heavy=["m2","t5"],guard=[KEY_SHIFT,JOY_BUTTON_LEFT_SHOULDER],dodge=[KEY_SPACE,JOY_BUTTON_B],art=[KEY_F,JOY_BUTTON_Y],heal=[KEY_R,JOY_BUTTON_X],lock=[KEY_Q,JOY_BUTTON_RIGHT_STICK],cambia=[KEY_TAB,JOY_BUTTON_DPAD_RIGHT],act=[KEY_E,JOY_BUTTON_A],pausa=[KEY_ESCAPE,JOY_BUTTON_START]}
func _ready():
	process_mode=PROCESS_MODE_ALWAYS; Mosse.carica(); randomize()
	for k in AZ:
		if InputMap.has_action(k): InputMap.erase_action(k)
		InputMap.add_action(k,.4)
		for i in AZ[k].size():
			var q=AZ[k][i]; var e
			if q is String and q[0]=="m": e=InputEventMouseButton.new(); e.button_index=int(q[1])
			elif q is String: e=InputEventJoypadMotion.new(); e.axis=int(q[1]); e.axis_value=1
			elif i==0: e=InputEventKey.new(); e.physical_keycode=q
			else: e=InputEventJoypadButton.new(); e.button_index=q
			if not e is InputEventKey: e.device=-1
			InputMap.action_add_event(k,e)
	L=$Spiaggia; nebbia=L.get_node("Nebbia"); luceF=L.get_node("Focara/Luce"); amb=(L.get_node("Aria") as WorldEnvironment).environment; soleN=L.get_node("SoleNero")
	muro=StaticBody3D.new(); muro.collision_layer=0; muro.collision_mask=0; var s:=CollisionShape3D.new(); var b:=BoxShape3D.new(); b.size=Vector3(14,12,.8); s.shape=b; muro.add_child(s); add_child(muro); muro.position=nebbia.position
	cam=Camera3D.new(); cam.fov=62; cam.near=.08; cam.far=1400; add_child(cam); cam.make_current()
	schegge=Schegge.new(false); lampi=Schegge.new(true); add_child(schegge); add_child(lampi)
	luceP=OmniLight3D.new(); luceP.omni_range=9; luceP.light_energy=0; luceP.light_color=Color(1,.85,.55); add_child(luceP)
	for n in ["swing","hit","block","perfect","fury","hurt","stag","charge","heal","dodge","bell","boom","step","pick"]: suoni[n]=load("res://suoni/%s.wav"%n)
	for i in 14: var v:=AudioStreamPlayer.new(); add_child(v); voci.append(v)
	for n in ["musica4","musica7"]: var v:=AudioStreamPlayer.new(); v.stream=load("res://suoni/%s.ogg"%n); v.stream.loop=true; v.volume_db=-60; add_child(v); mus.append(v)
	P=Giocatore.new(); add_child(P); P.nasci(self); hud=load("res://script/hud.gd").new(); add_child(hud); hud.g=self
	qualita(1); rinasci(true); mus[0].play(); hud.banner("Spiaggia del Pizzomunno"); topo(true)
	poi(1.2,func(): msg("Clic sinistro: Colpo. Clic destro: Forte, tieni premuto per caricarlo. Spazio: schiva." if not pad else "RB: Colpo. RT: Forte, tieni premuto per caricarlo. B: schiva.",6))
	poi(8.5,func(): msg("Maiusc: guardia. Alzala un attimo prima del colpo per la parata perfetta. Q aggancia." if not pad else "LB: guardia. Alzala un attimo prima del colpo per la parata perfetta. R3 aggancia.",6))
func topo(si:bool): Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if si and not OS.has_environment("CONTRORA_PROVA") else Input.MOUSE_MODE_VISIBLE
func suolo(p:Vector3)->Vector3:
	var q:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*6,p+Vector3.DOWN*12,1); var r:=get_world_3d().direct_space_state.intersect_ray(q); return r.position if r else p
func poi(t:float,f:Callable): attese.append([t,f])
func rinasci(primo:=false):
	if primo: _rinasci()
	elif neroT<1: neroT=1; poi(.75,_rinasci)
func _rinasci():
	for e in E: e.queue_free()
	E=[]; for q in tiri: q.n.queue_free()
	tiri=[]; boss=null; mira=null; neroT=0; brano=0; vinto=false; giornoT=0
	for q in [["pietra","Marinaio3",.4],["pietra","Marinaio1",2.6],["pietra","Marinaio2",PI],["pizzomunno","Boss",0.0]]:
		var e:=Nemico.new(); add_child(e); e.nasci(self,q[0],(L.get_node(q[1]) as Node3D).position,q[2]); E.append(e)
	P.metti((L.get_node("Partenza") as Node3D).position,-.25); P.riempi(); P.libero(.01); P.inv=1; cy=P.yaw; cp=.2; cf=P.position+Vector3.UP*1.5; chiudi(false); nebbia.visible=true
func chiudi(si:bool): muro.collision_layer=2 if si else 0
func vicino(r:float,f=null):
	var b=null; var bd:=r
	for e in E:
		if e.st=="dead": continue
		var d:float=P.dist(e)-e.scala*.3
		if d<bd and (f==null or f.call(e,d)): b=e; bd=d
	return b
# --- effetti di scena
func sfx(n:String,p:=1.0,v:=0.0): var a:AudioStreamPlayer=voci[iv]; iv=(iv+1)%voci.size(); a.stream=suoni[n]; a.pitch_scale=p*randf_range(.96,1.04); a.volume_db=v; a.play()
func msg(t:String,d:=3.5): hud.messaggio(t,d)
func consiglio(k:String,t:String):
	if not detti.has(k): detti[k]=1; msg(t,5.5)
func fermo(t:float): stop=maxf(stop,t)
func scuoti(v:float): scossa=maxf(scossa,v)
func vibra(t:float,v:float):
	if pad:
		for j in Input.get_connected_joypads(): Input.start_joy_vibration(j,v*.6,v,t)
func polvere(p:Vector3,n:int,s:=1.0): schegge.getta(suolo(p)+Vector3.UP*.06,n,Color(.62,.47,.3),2.4*s,.7,5,.05*s,.6,.35*s)
func orma(a:Attore): 
	if a==P: sfx("step",1,-6)
	elif a.boss: sfx("step",.55,2); scuoti(.05)
	schegge.getta(a.position+Vector3.UP*.04,5 if a==P else 7,Color(.62,.47,.3),1.3 if a.sp<5 else 2.2,.5,5,.03*a.scala,.6,.12)
func lampo_luce(p:Vector3): luceP.position=p; luceP.light_energy=6
func _anello(disco:bool,c:Vector3)->MeshInstance3D:
	var m:=MeshInstance3D.new(); var s:=ShaderMaterial.new(); s.shader=load("res://shader/anello.gdshader"); s.set_shader_parameter("colore",c); s.set_shader_parameter("disco",1.0 if disco else 0.0)
	if disco: var q:=PlaneMesh.new(); q.size=Vector2(2,2); m.mesh=q
	else: var q:=CylinderMesh.new(); q.top_radius=1; q.bottom_radius=1; q.height=1; q.cap_top=false; q.cap_bottom=false; q.radial_segments=56; q.rings=0; m.mesh=q
	m.material_override=s; m.cast_shadow=0; add_child(m); return m
func onda(p:Vector3,r:float,c:Color): var n:=_anello(false,Vector3(c.r,c.g,c.b)); n.position=p; tiri.append({k="onda",n=n,r=r,l=.45,e=null}); scuoti(.4); sfx("boom")
func cerchio(e,p:Vector3,w:float,dm:float,rg:=1.5):
	var q:=suolo(p); var n:=Node3D.new(); add_child(n); n.position=q; var d:=_anello(true,Vector3(1.5,.55,.18)); d.reparent(n); d.position=Vector3.UP*.12; d.scale=Vector3.ONE*rg; var pi:=MeshInstance3D.new(); var g:=Geo.new(false,randi()); g.varia=.08
	for i in 6: var a:=i*1.26; var c:=Geo.col([0xe9e0cd,0xcdbf9f][i%2]); g.cono(Transform3D(Basis.from_euler(Vector3(sin(a)*.32,a,-cos(a)*.32)),Vector3(cos(a)*.45,-.3,sin(a)*.45) if i<5 else Vector3(0,-.3,0)),.36 if i<5 else .5,.02,randf_range(1.5,2.3) if i<5 else 2.9,c,5)
	pi.mesh=g.mesh(load("res://materiali/roccia.tres")); n.add_child(pi); pi.visible=false; tiri.append({k="zona",n=n,d=d,pi=pi,w=w,w0=w,l=.75,dm=dm,rg=rg,e=e})
func effetto(e,f:Dictionary,dm:float):
	if f.t=="anello": var n:=_anello(false,Vector3(1.5,.55,.18)); n.position=suolo(e.position); var l:float=14.0/f.get("v",8.5); tiri.append({k="anello",n=n,g=.6,v=f.get("v",8.5),l=l,l0=l,dm=dm,e=e,preso=false}); sfx("boom"); scuoti(.35); polvere(e.position,20,1.5); return
	for i in f.n: var a:=randf()*TAU; var r:float=randf_range(.9,1)*f.sp*(.45+.55*(i%2)) if i else 0.0; cerchio(e,P.position+Vector3(sin(a),0,cos(a))*r,.95+i*.09,dm*.85)
	sfx("charge")
func masso(e,dm:float,fan:int):
	var o:Vector3=e.mid(1.55)+Vector3(sin(e.yaw),0,cos(e.yaw))*.8; var q:=(P.position+Vector3.UP*1.1-o).normalized()
	for i in fan:
		var g:=Geo.new(false,i+3); g.sasso(Transform3D(Basis().scaled(Vector3.ONE*.6),Vector3.ZERO),Geo.col(0xe6dcc6),1,.25,i); var n:=MeshInstance3D.new(); n.mesh=g.mesh(load("res://materiali/roccia.tres")); add_child(n); n.position=o; tiri.append({k="masso",n=n,v=q.rotated(Vector3.UP,(i-(fan-1)/2.0)*.3)*13,l=3.0,dm=dm*.8,e=e,own=false})
	sfx("swing",.5)
func passo_tiri(dt:float):
	for s in tiri:
		match s.k:
			"onda": s.l-=dt; var u:float=1-s.l/.45; s.n.scale=Vector3(s.r*(.3+.7*u),1.2*(1-u)+.05,s.r*(.3+.7*u)); s.n.material_override.set_shader_parameter("forza",1-u); s.n.position.y+=0
			"zona":
				if s.w>0:
					if s.e.st=="dead": s.l=0
					s.w-=dt; s.d.material_override.set_shader_parameter("u",1-s.w/s.w0)
					if s.w<=0:
						s.pi.visible=true; sfx("boom",1,-4); polvere(s.n.position,10,1.2); schegge.getta(s.n.position+Vector3.UP*.3,12,Color(.85,.8,.68),6,.9,14,.08)
						if Vector2(P.position.x-s.n.position.x,P.position.z-s.n.position.z).length()<s.rg: P.subisci(s.e,s.dm)
				else: s.l-=dt; s.d.material_override.set_shader_parameter("forza",maxf(0,s.l)); var y:=clampf((.75-s.l)/.07 if s.l>.4 else s.l/.4,.02,1); s.pi.scale=Vector3(s.rg/1.5,y,s.rg/1.5)
			"anello":
				s.l-=dt; s.g+=s.v*dt; var u:=clampf(s.l/s.l0,0,1); s.n.scale=Vector3(s.g,.5+1.0*u,s.g); s.n.material_override.set_shader_parameter("forza",.4+u); s.n.position.y=P.position.y+s.n.scale.y*.5-.05
				if randf()<.5: var a:=randf()*TAU; polvere(s.n.position+Vector3(sin(a),0,cos(a))*s.g,1,1.2)
				if not s.preso and absf(Vector2(P.position.x-s.n.position.x,P.position.z-s.n.position.z).length()-s.g)<.4:
					var inv:=P.inv>0 or P.st=="dodge"; P.subisci(s.e,s.dm,{src=s.n.position}); if not inv: s.preso=true
			"masso":
				s.l-=dt; s.n.position+=s.v*dt; s.n.rotate_x(dt*7); s.n.rotate_y(dt*3); var pos:Vector3=s.n.position
				if s.own:
					if pos.distance_to(s.e.mid(1.3))<1.5: s.l=0; s.e.ferisci(14,20,false,false)
				elif pos.distance_to(P.position+Vector3.UP*1.1)<1.0:
					var r=P.subisci(s.e,s.dm,{src=pos-s.v*.2,shot=s}); if r!="p" and P.st!="dodge": s.l=0
				if s.l>0 and pos.y<suolo(pos).y+.15: s.l=0
				if s.l<=0: schegge.getta(pos,18,Color(.85,.8,.68),5,.9,13,.09); sfx("boom",1.3,-6)
		if s.l<=0: s.n.queue_free()
	tiri=tiri.filter(func(s): return s.l>0)
# --- storia della zona
func fase2(e): e.mat.set_shader_parameter("crepe",1.0); onda(e.position,6,Color(.4,1.3,1.6)); e.bagliore(Color(.2,.7,.9),1.5); sfx("bell"); msg("Le catene tornano a tendersi: qualcuno, dal fondo, tira.",4.5)
func morte(): sfx("bell"); hud.banner("La controra ti ha preso",3.2); brano=0
func caduto(e):
	if mira==e: mira=vicino(12,func(x,_d): return x.ai!="idle")
	if e.boss: boss=null; lento=1.4; brano=0; vinto=true; chiudi(false); nebbia.visible=false; scuoti(.8); poi(2.2,func(): sfx("bell"); hud.banner("Aspetterà ancora",4.5); giornoT=1); poi(7.5,func(): msg("La campana ha suonato le due: la controra è passata. Riposa alla focara per affrontarlo di nuovo.",9))
func inizia_boss():
	for e in E: if e.boss: boss=e
	if boss==null or boss.st=="dead": boss=null; return
	hud.mT=0; attese=attese.filter(func(q): return q[0]>9.0); detti.inizio=1; boss.allerta(); boss.cd=1.3; mira=boss; chiudi(true); brano=1; sfx("bell"); hud.banner("Pizzomunno, che aspetta",2.6); msg("«Cristalda? No. Sono passi, e il mare non cammina.»",5)
func riposa(): P.set_st("rest"); P.an.azione([[0.0,&"Fixing_Kneeling",0.0],[1.6,&"Fixing_Kneeling",1.4]],.3); sfx("heal"); poi(.5,rinasci); poi(1.3,func(): msg("Riposi alla focara: vita e ampolle tornano piene, e tornano anche loro."))
func mondo():
	azione_ora=null
	if P.st=="dead": return
	var f:Vector3=luceF.position
	if boss==null and Vector2(P.position.x-f.x,P.position.z-f.z).length()<2.4 and P.st=="move": azione_ora=["Riposa alla focara",riposa]
	if boss==null and not vinto:
		var c:=(L.get_node("ArenaCentro") as Node3D).position
		if Vector2(P.position.x-c.x,P.position.z-c.z).length()<13.2: inizia_boss()
# --- comandi
func premi(b:String):
	match b:
		"guard": if not I.guard: I.gT=now; I.guard=true
		"heavy": I.heavy=true; I.buf=b; I.bt=now
		"lock": aggancia()
		"cambia": cambia(0)
		"act": if azione_ora: azione_ora[1].call()
		_: I.buf=b; I.bt=now
func lascia(b:String):
	if b=="guard": I.guard=false; I.lastG=now
	if b=="heavy": I.heavy=false
func aggancia():
	if mira: mira=null; return
	mira=vicino(17,func(e,_d): return absf(Attore.ang(cy,P.verso(e)))<1.3)
	if mira==null: mira=vicino(9)
func cambia(s:int):
	if mira==null: aggancia(); return
	var t:=Time.get_ticks_msec()/1000.0
	if t-cambT<.16: return
	var a0:=P.verso(mira); var b=null; var bk:=99.0
	for e in E:
		if e==mira or e.st=="dead" or P.dist(e)>18: continue
		var r:=Attore.ang(a0,P.verso(e)); if s and r*s>0: continue
		var k:=absf(r) if s else (-r if r<=0 else TAU-r)
		if k<bk: bk=k; b=e
	if b: mira=b; cambT=t; sfx("step")
func _input(e):
	var T:=Time.get_ticks_msec()/1000.0
	if e is InputEventJoypadButton or e is InputEventJoypadMotion and absf(e.axis_value)>.35: pad=true; padT=T
	elif T-padT<.15: return # lo stesso comando arrivato anche come tastiera (Steam)
	elif e is InputEventKey or e is InputEventMouseButton or e is InputEventMouseMotion and T-padT>1 and e.relative.length()>2: pad=false
	if e.is_echo(): return
	if e.is_action_pressed("pausa"): in_pausa(not pausa); get_viewport().set_input_as_handled(); return
	if pausa:
		if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_A,JOY_BUTTON_B]:
			get_viewport().set_input_as_handled(); var q=get_viewport().gui_get_focus_owner()
			if e.button_index==JOY_BUTTON_B: in_pausa(false)
			elif q is Button: q.pressed.emit()
		return
	if e is InputEventMouseMotion and not pad and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: guarda(e.relative.x*.0026,e.relative.y*.002)
	if e is InputEventMouseButton and e.pressed and mira and e.button_index in [4,5]: cambia(1 if e.button_index==5 else -1)
	for k in ["light","heavy","guard","art","heal","lock","cambia","act"]:
		if e.is_action_pressed(k): premi(k)
		elif e.is_action_released(k): lascia(k)
	if e.is_action_pressed("dodge"): premi("dodge"); spT=T
	if e.is_action_released("dodge"): spT=-1; I.run=false
func guarda(dx:float,dy:float): cy-=dx; cp=clampf(cp+dy,-.45,1.15)
func in_pausa(si:bool): pausa=si; hud.pausa(si); topo(not si); I.guard=false; I.heavy=false; I.run=false; I.buf=""
func _notification(w):
	if w==NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree() and hud and not OS.has_environment("CONTRORA_PROVA") and not pausa: in_pausa(true)
func leggi(dt:float):
	if OS.has_environment("CONTRORA_PROVA"): return
	var v:=Vector2(Input.get_axis("sx","dx"),Input.get_axis("giu","su")); var j:=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),-Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
	if j.length()>.16: v=j.normalized()*minf(1,(j.length()-.16)/.8)
	I.x=v.x; I.y=v.y; I.run=spT>0 and Time.get_ticks_msec()/1000.0-spT>.2
	var r:=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y)); if absf(r.x)<.16: r.x=0
	if absf(r.y)<.16: r.y=0
	if mira:
		if absf(r.x)<.35: ld=0
		elif ld==0 and absf(r.x)>.7: ld=1; cambia(int(signf(r.x)))
	else: ld=1; guarda(r.x*pow(absf(r.x),.4)*2.9*dt,r.y*pow(absf(r.y),.4)*1.9*dt)
# --- cicli
func _physics_process(dt:float):
	if pausa: return
	var k:=dt
	if lento>0: lento-=dt; k*=.28
	if stop>0: stop-=dt; k*=.04
	now+=k; ddt+=k; P.regole(k)
	for e in E: e.regole(k)
	passo_tiri(k); mondo()
	for q in attese: q[0]-=dt
	var pr:=attese.filter(func(q): return q[0]<=0); attese=attese.filter(func(q): return q[0]>0)
	for q in pr: q[1].call()
func _process(dt:float):
	if pausa: hud.queue_redraw(); return
	dt=minf(dt,.05); leggi(dt); var f:=Engine.get_physics_interpolation_fraction(); var g:=ddt; ddt=0
	P.disegna(dt,g,f); P.mantello.passo(g,Vector3(-1.6,.4,-2.2)*(1+.5*sin(now*.7)))
	for e in E:
		if e.st!="dead" or e.t<7: e.disegna(dt,g,f)
		elif e.vis.visible: e.vis.visible=false
	schegge.passo(g); lampi.passo(g); luceP.light_energy*=exp(-dt*14); luceF.light_energy=2.4+sin(now*11)*.25+sin(now*17.3)*.25
	if randf()<dt*7: lampi.getta(luceF.position+Vector3(randf_range(-.3,.3),0,randf_range(-.3,.3)),1,Color(3,1.1,.25),.6,1.8,-1.6,.016,1.0)
	scossa=maxf(0,scossa-dt*1.6); rosso=maxf(.35 if P.hp<25 and P.st!="dead" else 0.0,rosso-dt*2); nero=move_toward(nero,neroT,dt*1.6); nebbia.material_override.set_shader_parameter("forza",.75 if boss else 1.0)
	for i in 2: mus[i].volume_db=move_toward(mus[i].volume_db,-9.0 if i==brano and P.st!="dead" else -60.0,dt*(40 if i==brano else 22)); if i==brano and not mus[i].playing: mus[i].play()
	if mus[1].volume_db<-58 and mus[1].playing and brano==0: mus[1].stop()
	giorno=move_toward(giorno,giornoT,dt*.35)
	if giorno!=giornoT or giorno>0 or soleN.light_energy!=2.0: luce_giorno(giorno)
	telecamera(dt); hud.queue_redraw()
func luce_giorno(u:float):
	amb.sky.sky_material.set_shader_parameter("giorno",u); load("res://materiali/mare.tres").set_shader_parameter("giorno",u); soleN.light_energy=lerpf(2.0,1.75,u); amb.tonemap_exposure=lerpf(.95,.72,u); soleN.light_color=Color(1,.74,.5).lerp(Color(1,.95,.86),u); amb.fog_light_color=Color(.24,.08,.07).lerp(Color(.62,.74,.84),u); amb.volumetric_fog_albedo=Color(.95,.72,.62).lerp(Color(.8,.9,1),u)
func telecamera(dt:float):
	var p:=P.vis.global_position
	if mira:
		if mira.st=="dead" or P.dist(mira)>22: mira=null
		else: cy+=Attore.ang(cy,P.verso(mira)+.25)*(1-exp(-dt*7)); cp+=((.13 if mira.boss else .27)-cp)*(1-exp(-dt*4))
	var gr:bool=mira!=null and mira.boss; cf=cf.lerp(p+Vector3.UP*(1.9 if gr else 1.5),1-exp(-dt*11)); var want:=4.7+(1.5 if gr else 0.0)
	if P.st=="exec": want*=.7
	var d:=Vector3(-sin(cy)*cos(cp),sin(cp),-cos(cy)*cos(cp)); var q:=PhysicsShapeQueryParameters3D.new(); var sf:=SphereShape3D.new(); sf.radius=.22; q.shape=sf; q.collision_mask=1; q.transform.origin=cf; q.motion=d*want
	var r:=get_world_3d().direct_space_state.cast_motion(q); var ok:float=maxf(.9,want*r[0]) if r else want; cd+=(ok-cd)*(1-exp(-dt*(20.0 if ok<cd else 5.0))); var s:=scossa*.12
	cam.position=cf+d*cd+Vector3(randf_range(-s,s),randf_range(-s,s),0); cam.look_at(cf+Vector3.UP*.1); cam.fov=lerpf(cam.fov,68.0 if P.sp>5.6 else 62.0,1-exp(-dt*4))
func qualita(q:int):
	qual=q; var v:=get_viewport(); v.msaa_3d=[Viewport.MSAA_2X,Viewport.MSAA_4X][q]; amb.volumetric_fog_enabled=q>0; amb.ssao_enabled=true; v.scaling_3d_scale=.8 if q==0 else 1.0
	RenderingServer.directional_shadow_atlas_set_size([2048,4096][q],true); RenderingServer.directional_soft_shadow_filter_set_quality([2,3][q])
