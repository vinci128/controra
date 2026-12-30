extends CanvasLayer
var g; var d:Control; var F:Font; var FB:Font; var FT:Font; var m:Label; var b:Label; var mT:=0.0; var bT:=0.0; var pz:Control; var hpv:=1.0; var bv:=1.0; var bott:=[]; var vig:GradientTexture2D
func _ready():
	vig=GradientTexture2D.new(); vig.fill=1; vig.fill_from=Vector2(.5,.5); vig.fill_to=Vector2(1.05,1.05); vig.width=256; vig.height=256; vig.gradient=Gradient.new(); vig.gradient.offsets=PackedFloat32Array([.45,1]); vig.gradient.colors=PackedColorArray([Color(.02,0,.03,0),Color(.02,0,.03,.62)])
	F=load("res://font/alegreya-sans-latin-500-normal.woff2"); FB=load("res://font/alegreya-sans-latin-700-normal.woff2"); FT=load("res://font/grenze-gotisch-latin-700-normal.woff2")
	d=Control.new(); d.set_anchors_preset(15); d.mouse_filter=2; add_child(d); d.draw.connect(disegna)
	m=_l(F,25,Vector2(0,.76)); b=_l(FT,76,Vector2(0,.30))
	pz=ColorRect.new(); pz.color=Color(.06,.03,.07,.82); pz.set_anchors_preset(15); pz.visible=false; add_child(pz); var c:=CenterContainer.new(); c.set_anchors_preset(15); pz.add_child(c); var v:=VBoxContainer.new(); v.add_theme_constant_override("separation",12); c.add_child(v)
	var t:=Label.new(); t.text="Pausa"; t.add_theme_font_override("font",FT); t.add_theme_font_size_override("font_size",60); v.add_child(t)
	for q in [["Riprendi",func(): g.in_pausa(false)],["Ricomincia dalla focara",func(): g.in_pausa(false); g.rinasci()],["Qualità: alta",func(): g.qualita(1-g.qual); bott[2].text="Qualità: "+["media","alta"][g.qual]],["Schermo intero",func(): var w:=DisplayServer.window_get_mode()==3; DisplayServer.window_set_mode(0 if w else 3)],["Esci",func(): get_tree().quit()]]:
		var k:=Button.new(); k.text=q[0]; k.custom_minimum_size=Vector2(380,52); k.add_theme_font_override("font",F); k.add_theme_font_size_override("font_size",26); k.pressed.connect(q[1]); v.add_child(k); bott.append(k)
		for s in [["normal",Color(.18,.12,.18)],["hover",Color(.33,.16,.14)],["pressed",Color(.5,.2,.12)],["focus",Color(0,0,0,0)]]:
			var x:=StyleBoxFlat.new(); x.bg_color=s[1]; x.border_color=Color(.87,.66,.36) if s[0]=="focus" else Color(.4,.3,.33); x.set_border_width_all(2); x.set_corner_radius_all(4); k.add_theme_stylebox_override(s[0],x)
	var a:=Label.new(); a.text="WASD muovi · Spazio schiva (tieni: corri) · Clic sin. Colpo · Clic des. Forte\nMaiusc guardia · F Arte · R ampolla · Q aggancia · Tab cambia bersaglio · E focara\nController: RB, RT, LB, B, Y, X, R3, A"; a.horizontal_alignment=1; a.add_theme_font_override("font",F); a.add_theme_font_size_override("font_size",20); a.modulate.a=.75; v.add_child(a)
func _l(f:Font,s:int,p:Vector2)->Label:
	var l:=Label.new(); l.add_theme_font_override("font",f); l.add_theme_font_size_override("font_size",s); l.add_theme_color_override("font_color",Color(.97,.93,.85)); l.add_theme_color_override("font_shadow_color",Color(0,0,0,.8)); l.add_theme_constant_override("shadow_offset_y",2); l.add_theme_constant_override("shadow_outline_size",5); l.horizontal_alignment=1; l.anchor_left=.12; l.anchor_right=.88; l.anchor_top=p.y; l.anchor_bottom=p.y; l.autowrap_mode=3; l.modulate.a=0; add_child(l); return l
func messaggio(t:String,s:float): m.text=t; mT=s
func banner(t:String,s:=3.0): b.text=t; bT=s
func pausa(si:bool): pz.visible=si; if si: bott[0].grab_focus()
func queue_redraw(): d.queue_redraw()
func _process(dt): mT-=dt; bT-=dt; m.modulate.a=move_toward(m.modulate.a,1.0 if mT>0 else 0.0,dt*4); b.modulate.a=move_toward(b.modulate.a,1.0 if bT>0 else 0.0,dt*1.8); if g: hpv+=(g.P.hp/100-hpv)*(1-exp(-dt*3)); if g.boss: bv+=(g.boss.hp/g.boss.mx-bv)*(1-exp(-dt*3))
func barra(r:Rect2,u:float,c:Color,u2:=0.0,c2:=Color.WHITE): d.draw_rect(r.grow(2),Color(.05,.02,.05,.75)); d.draw_rect(Rect2(r.position,Vector2(r.size.x*clampf(u2,0,1),r.size.y)),c2); d.draw_rect(Rect2(r.position,Vector2(r.size.x*clampf(u,0,1),r.size.y)),c); d.draw_rect(Rect2(r.position,Vector2(r.size.x*clampf(u,0,1),r.size.y*.35)),c.lightened(.25))
func scritta(p:Vector2,t:String,s:int,f:Font,al:=0,w:=-1.0,c:=Color(.97,.93,.85)): d.draw_string_outline(f,p,t,al,w,s,6,Color(0,0,0,.65)); d.draw_string(f,p,t,al,w,s,c)
func disegna():
	if g==null: return
	var P=g.P; var S:=d.size
	d.draw_texture_rect(vig,Rect2(Vector2.ZERO,S),false)
	if g.rosso>0:
		for i in 10: d.draw_rect(Rect2(Vector2.ONE*i*9,S-Vector2.ONE*i*18),Color(.62,.04,.02,g.rosso*.42*(1-i/10.0)),false,18)
	barra(Rect2(28,26,300,16),P.hp/100,Color(.68,.13,.1),maxf(hpv,(P.hp+P.reg)/100),Color(.85,.6,.35)); barra(Rect2(28,49,250,9),P.stm/100,Color(.62,.62,.28))
	for i in 3: barra(Rect2(28+i*66,66,60,7),(P.fab-i*100)/100,Color(.4,.8,.92))
	for i in 3: # ampolle d'olio
		var o:=Vector2(42+i*32,102); var pi:bool=i<P.oil; d.draw_circle(o,11,Color(.05,.02,.05,.8)); d.draw_circle(o,9,Color(.88,.7,.22) if pi else Color(.25,.2,.22)); d.draw_rect(Rect2(o+Vector2(-3,-17),Vector2(6,9)),Color(.9,.82,.6) if pi else Color(.35,.3,.3))
		if pi: d.draw_circle(o+Vector2(-3,-3),2.5,Color(1,.95,.7))
	for e in g.E:
		if e.boss or e.st=="dead" or (e.show<=0 and g.mira!=e): continue
		var q:Vector3=e.mid(1.95)
		if g.cam.is_position_behind(q): continue
		var p:Vector2=g.cam.unproject_position(q); barra(Rect2(p-Vector2(42,0),Vector2(84,6)),e.hp/e.mx,Color(.75,.18,.12)); barra(Rect2(p+Vector2(-42,10),Vector2(84,3)),1.0 if e.rdy>0 else e.sg/e.d.stag,Color(1,.95,.8) if e.rdy>0 and fmod(g.now,.24)<.12 else Color(.9,.7,.3))
		if e.show>0 and e.num>0: scritta(p+Vector2(50,8),str(int(e.num)),20,FB)
	if g.mira and g.mira.st!="dead":
		var q:Vector3=g.mira.mid(1.2); if not g.cam.is_position_behind(q): var p:Vector2=g.cam.unproject_position(q); d.draw_circle(p,6,Color(0,0,0,.5)); d.draw_circle(p,4,Color(1,.92,.75))
	if g.boss:
		var e=g.boss; var w:=minf(760,S.x*.62); var x:=(S.x-w)/2; var y:=S.y-74; scritta(Vector2(x,y-12),e.d.n,30,FT); barra(Rect2(x,y,w,13),e.hp/e.mx,Color(.68,.13,.1),bv,Color(.85,.6,.35)); d.draw_line(Vector2(x+w/2,y-1),Vector2(x+w/2,y+14),Color(.95,.85,.6,.8),2); barra(Rect2(x,y+20,w,5),1.0 if e.rdy>0 else e.sg/e.d.stag,Color(1,.97,.85) if e.rdy>0 and fmod(g.now,.24)<.12 else Color(.9,.7,.3))
		if e.show>0 and e.num>0: scritta(Vector2(x,y-12),str(int(e.num)),26,FB,2,w)
	if g.azione_ora: scritta(Vector2(0,S.y*.68),g.azione_ora[0]+("  (A)" if g.pad else "  (E)"),26,FB,1,S.x)
	if g.nero>0: d.draw_rect(Rect2(Vector2.ZERO,S),Color(.02,.01,.03,g.nero))
