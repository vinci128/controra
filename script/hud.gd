extends CanvasLayer
# Interfaccia durante il gioco: barre, ampolle, oggetto in mano, boss, avvisi
var g; var d:Control; var F:Font; var FB:Font; var FT:Font; var m:Label; var b:Label; var mT:=0.0; var bT:=0.0; var hpv:=1.0; var bv:=1.0; var vig:GradientTexture2D; var nome_boss:=""; var pag:Label; var pagT:=0.0; var rq:PanelContainer; var rqT:=0.0; var fps:Label
const CH:=Color(.97,.93,.85); const ORO:=Color(.9,.72,.4)
func _ready():
	layer=1; vig=GradientTexture2D.new(); vig.fill=1; vig.fill_from=Vector2(.5,.5); vig.fill_to=Vector2(1.05,1.05); vig.width=256; vig.height=256; vig.gradient=Gradient.new(); vig.gradient.offsets=PackedFloat32Array([.45,1]); vig.gradient.colors=PackedColorArray([Color(.02,0,.03,0),Color(.02,0,.03,.62)])
	F=load("res://font/alegreya-sans-latin-500-normal.woff2"); FB=load("res://font/alegreya-sans-latin-700-normal.woff2"); FT=load("res://font/grenze-gotisch-latin-700-normal.woff2")
	d=Control.new(); d.set_anchors_preset(15); d.mouse_filter=2; add_child(d); d.draw.connect(disegna)
	m=_l(F,25,Vector2(0,.2)); b=_l(FT,80,Vector2(0,.36)); b.anchor_left=0; b.anchor_right=1
	pag=_l(F,22,Vector2(0,0)); pag.anchor_left=.6; pag.anchor_right=1; pag.offset_right=-28; pag.offset_top=74; pag.horizontal_alignment=2
	rq=PanelContainer.new(); var s:=StyleBoxFlat.new(); s.bg_color=Color(.08,.04,.07,.92); s.border_color=Color(.5,.85,1); s.set_border_width_all(1); s.set_corner_radius_all(4); s.set_content_margin_all(16); rq.add_theme_stylebox_override("panel",s); rq.anchor_left=1; rq.anchor_right=1; rq.offset_left=-520; rq.offset_right=-28; rq.offset_top=150; rq.visible=false; add_child(rq)
	fps=_l(F,18,Vector2(0,0)); fps.modulate.a=1
func _l(f:Font,s:int,p:Vector2)->Label:
	var l:=Label.new(); l.add_theme_font_override("font",f); l.add_theme_font_size_override("font_size",s); l.add_theme_color_override("font_color",CH); l.add_theme_color_override("font_shadow_color",Color(0,0,0,.8)); l.add_theme_constant_override("shadow_offset_y",2); l.add_theme_constant_override("shadow_outline_size",6); l.horizontal_alignment=1; l.anchor_left=.18; l.anchor_right=.82; l.anchor_top=p.y; l.anchor_bottom=p.y; l.autowrap_mode=3; l.modulate.a=0; l.mouse_filter=2; add_child(l); return l
func messaggio(t:String,s:float): m.text=t; mT=s
func banner(t:String,s:=3.0): b.text=t; bT=s
func pagina(t:String): pag.text=Lingua.t("%s\n%s per leggere")%[t,g.lab("diario")]; pagT=6
func reliquia(r:Dictionary):
	for n in rq.get_children(): n.queue_free()
	var h:=HBoxContainer.new(); h.add_theme_constant_override("separation",16); rq.add_child(h); var i:=TextureRect.new(); i.texture=Icone.di(r.id) if r.has("id") else Cose.icona(r.svg); i.custom_minimum_size=Vector2(84,84); i.expand_mode=1; i.stretch_mode=5; i.size_flags_vertical=0; h.add_child(i); var v:=VBoxContainer.new(); v.size_flags_horizontal=3; h.add_child(v)
	for q in [[r.n,FB,24,Color(.75,.92,1)],[r.m,F,20,CH],[r.get("e",""),F,19,ORO]]:
		if not q[0]: continue
		var l:=Label.new(); l.text=q[0]; l.autowrap_mode=3; l.add_theme_font_override("font",q[1]); l.add_theme_font_size_override("font_size",q[2]); l.add_theme_color_override("font_color",q[3]); v.add_child(l)
	rq.size.y=0; rqT=9
func queue_redraw(): d.queue_redraw()
# ---- la croce: tre oggetti e l'altra lama, ognuno sulla sua direzione ----
const CROCE=[["pepe",Vector2(0,-1)],["sale",Vector2(-1,0)],["pietra",Vector2(0,1)],["cambio",Vector2(1,0)]]
var lampo:={}; var vivo:=0.0; var ST:={}
const TROTTOLA:=Vector2(131.6,34.7)
func centro(S:Vector2)->Vector2: return Vector2(150,S.y*.42) if g.to.attivo() else Vector2(108,S.y-112) # coi comandi sullo schermo in basso sta la levetta
func tocco(k:String): lampo[k]=g.now; vivo=4
func _casella(c:Vector2,l:float,u:float,k:String): # fondo scuro, orlo d'oro che si accende quando si usa
	var b:=clampf(1-(g.now-lampo.get(k,-9.0))*2.2,0,1); var s:StyleBoxFlat=ST.get(k)
	if s==null: s=StyleBoxFlat.new(); s.set_corner_radius_all(10); s.set_border_width_all(2); s.anti_aliasing=true; ST[k]=s
	s.bg_color=Color(.07,.035,.06,.78*u).lerp(Color(.55,.36,.14,.9),b*.7); s.border_color=Color(ORO,(.35+.65*b)*u); d.draw_style_box(s,Rect2(c-Vector2.ONE*l/2,Vector2.ONE*l))
func _tasto(c:Vector2,k:String,u:float): # il tasto, solo con la tastiera: sul controller parla la forma
	if g.pad or g.to.attivo(): return
	var t:String=g.lab(k); var w:=F.get_string_size(t,0,-1,16).x+10; d.draw_rect(Rect2(c-Vector2(w/2,10),Vector2(w,20)),Color(.05,.02,.05,.85*u)); scritta(c+Vector2(-w/2,6),t,16,F,1,w,Color(CH,u))
func _croce(S:Vector2):
	var P=g.P; var o:=centro(S); var l:=56.0; var u:=lerpf(.62,1.0,clampf(vivo,0,1)); var fine:={pepe=P.pepe,sale=P.sale}
	for q in CROCE:
		var k:String=q[0]; var c:Vector2=o+q[1]*(l+5)*.98; var n:int=g.S.bag.get(k,0); var la:=k=="cambio"; var c_e:bool=n>0 if not la else g.S.w2!=""; _casella(c,l,u,k)
		var t:=Icone.di("lama_"+g.S.w2 if la else k) if c_e or not la else null
		if t: d.draw_texture_rect(t,Rect2(c-Vector2.ONE*(l/2-5),Vector2.ONE*(l-10)),false,Color(1,1,1,u) if c_e else Color(.35,.3,.34,u*.55))
		if not la: scritta(c+Vector2(-l/2,l/2-5),str(n),19,FB,2,l-5,Color(CH if n else Color(.6,.52,.52),u))
		var re:float=fine.get(k,0.0)-g.now # quanto dura ancora: l'orlo si consuma
		if re>0: d.draw_arc(c,l/2+1,-PI/2,-PI/2+TAU*re/45.0,40,Color(1,.45,.25) if k=="pepe" else Color(.9,.95,1),4,true)
		_tasto(c+q[1]*(l/2+4)+(Vector2(0,0) if q[1].x==0 else Vector2(0,-l/2-2)-Vector2(q[1].x*l/2,0)),k,u)
	for q in CROCE: var v:Vector2=q[1]; var w:=v.orthogonal(); d.draw_colored_polygon(PackedVector2Array([o+v*17,o+v*9+w*6,o+v*9-w*6]),Color(ORO,.75*u)) # la croce al centro
	if g.ha("strummolo"):
		var on:bool=g.ST.pronto(); var c:=o+Vector2(l*2.35,l*.62); _casella(c,l+6,u,"lancio"); d.draw_texture_rect(Icone.di("strummolo"),Rect2(c-Vector2.ONE*l*.44,Vector2.ONE*l*.88),false,Color(1,1,1,u) if on else Color(.5,.45,.45,.6*u))
		if P.st=="fila": d.draw_arc(c,l/2+4,-PI/2,-PI/2+TAU*minf(1,P.t/.6),36,ORO if P.t>.6 else CH,4,true)
		var t:String=g.lab("lancio")+("" if on else Lingua.t(": richiama")); scritta(c+Vector2(-60,l/2+20),t,17,F,1,120,Color(CH,u))
func _process(dt):
	if g==null or g.P==null: return
	var gi:bool=g.modo=="gioco"; if g.modo!="pausa": mT-=dt; bT-=dt; pagT-=dt; rqT-=dt
	var ve:bool=gi or g.modo=="fuoco"; m.modulate.a=move_toward(m.modulate.a,1.0 if mT>0 and ve else 0.0,dt*4); b.modulate.a=move_toward(b.modulate.a,1.0 if bT>0 and ve else 0.0,dt*1.8); pag.modulate.a=move_toward(pag.modulate.a,1.0 if pagT>0 and gi else 0.0,dt*3); rq.visible=rqT>0 and gi; rq.size.y=0; fps.text=Lingua.t("%d fotogrammi al secondo")%Engine.get_frames_per_second() if Salva.O.fps else ""
	if g.S and gi:
		vivo=maxf(0,vivo-dt) if g.in_pace() else maxf(vivo,1.5)
		hpv+=(g.P.hp/g.vita()-hpv)*(1-exp(-dt*3))
		var bb=g.boss if g.boss else g.mini
		if bb: bv+=(bb.hp/bb.mx-bv)*(1-exp(-dt*3))
		else: bv=1
func barra(r:Rect2,u:float,c:Color,u2:=0.0,c2:=Color.WHITE): d.draw_rect(r.grow(2),Color(.05,.02,.05,.75)); d.draw_rect(Rect2(r.position,Vector2(r.size.x*clampf(u2,0,1),r.size.y)),c2); d.draw_rect(Rect2(r.position,Vector2(r.size.x*clampf(u,0,1),r.size.y)),c); d.draw_rect(Rect2(r.position,Vector2(r.size.x*clampf(u,0,1),r.size.y*.35)),c.lightened(.25))
func scritta(p:Vector2,t:String,s:int,f:Font,al:=0,w:=-1.0,c:=CH): t=Lingua.t(t); d.draw_string_outline(f,p,t,al,w,s,6,Color(0,0,0,.65)); d.draw_string(f,p,t,al,w,s,c)
func disegna():
	if g==null or g.P==null: return
	var S:=d.size; d.draw_texture_rect(vig,Rect2(Vector2.ZERO,S),false,Color(1,1,1,.86+.14*g.aria.respiro()))
	if g.modo=="gioco" and g.S: _gioco(S)
	if g.nero>0: _palpebre(S,g.nero)
# le palpebre: si chiudono e si riaprono a ogni cambio. Da chiuse resta il rosso del sole che passa attraverso
func _palpebre(S:Vector2,u:float):
	var q:=smoothstep(0.0,1.0,u); var n:=28; var N:=15
	for k in N: # dai veli rossi, piu' chiusi, alla palpebra scura
		var e:=float(k)/(N-1); var a:float=1.0 if k==N-1 else .05+.16*e; var ap:float=(1-q)*lerpf(.66,.95,e)*S.y; var co:=Color(.30,.05,.03).lerp(Color(.035,.008,.012),e)
		for s in [-1,1]:
			var P:=PackedVector2Array([Vector2(0,0 if s<0 else S.y)])
			for i in n+1: var x:=float(i)/n; var c:=x*2-1; P.append(Vector2(x*S.x,clampf(S.y/2+s*(ap*(1-c*c*.72)-1.5),-2,S.y+2)))
			P.append(Vector2(S.x,0 if s<0 else S.y))
			if (P[1+n/2].y>0) if s<0 else (P[1+n/2].y<S.y): d.draw_polygon(_dritto(P,s,S),PackedColorArray([Color(co,a*minf(1,q*3))]))
			elif q>.02: # il centro e' ancora aperto: si vedono solo gli angoli
				for l in 2:
					var A:=PackedVector2Array(); for i in n+1: if (i<=n/2)==(l==0) and ((P[1+i].y>1) if s<0 else (P[1+i].y<S.y-1)): A.append(P[1+i])
					if A.size()<2: continue
					A.append(Vector2(A[-1].x,0 if s<0 else S.y)); A.append(Vector2(A[0].x,0 if s<0 else S.y)); d.draw_polygon(A,PackedColorArray([Color(co,a*minf(1,q*3))]))
	if q>.97: d.draw_rect(Rect2(Vector2.ZERO,S),Color(.030,.007,.012,(q-.97)/.03))
static func _dritto(P:PackedVector2Array,s:int,S:Vector2)->PackedVector2Array: # niente punti sul bordo dello schermo, o il poligono si annoda
	var o:=PackedVector2Array([Vector2(-4,-6 if s<0 else S.y+6)])
	for i in range(1,P.size()-1): o.append(P[i])
	o.append(Vector2(S.x+4,-6 if s<0 else S.y+6)); return o
func _gioco(S:Vector2):
	var P=g.P; var V:float=g.vita(); var FI:float=g.fiato(); var lv:=minf(480,240+V*.6); var lf:=minf(420,190+FI*.6)
	if g.rosso>0:
		for i in 10: d.draw_rect(Rect2(Vector2.ONE*i*9,S-Vector2.ONE*i*18),Color(.62,.04,.02,g.rosso*.42*(1-i/10.0)),false,18)
	barra(Rect2(28,26,lv,16),P.hp/V,Color(.68,.13,.1),maxf(hpv,(P.hp+P.reg)/V),Color(.85,.6,.35)); barra(Rect2(28,49,lf,9),P.stm/FI,Color(.62,.62,.28))
	for i in 3: barra(Rect2(28+i*66,66,60,7),(P.fab-i*100)/100,Color(.75,.95,1) if P.fab>=(i+1)*100 else Color(.4,.7,.82))
	var no:int=g.S.oil
	for i in no: # ampolle d'olio, e in fondo le friselle
		var o:=Vector2(42+(i%10)*31,104+(i/10)*38); var pi:bool=i<P.oil; var t:=Icone.di("oil")
		if t: d.draw_texture_rect(t,Rect2(o-Vector2(19,19),Vector2(38,38)),false,Color.WHITE if pi else Color(.24,.2,.24,.75))
		else: d.draw_circle(o,10,Color(.88,.7,.22) if pi else Color(.25,.2,.22))
	var fr:int=g.S.bag.get("frisella",0)
	if fr>0: var o:=Vector2(42+(((no-1)%10)+1)*31+8,104+((no-1)/10)*38); d.draw_texture_rect(Icone.di("frisella"),Rect2(o-Vector2(18,18),Vector2(36,36)),false,Color.WHITE if P.oil<1 else Color(.8,.76,.74,.8)); scritta(o+Vector2(14,12),str(fr),18,FB)
	var y:=134+((no-1)/10)*38; _croce(S)
	var at:=[]
	if P.unto>g.now: at.append(Lingua.t("Olio masciaro %d s")%ceili(P.unto-g.now))
	if g.S.npc.get("peso",0)==1: at.append(Lingua.t("Peso sul petto: meno fiato"))
	if at: scritta(Vector2(28,y+16),"   ".join(at),20,F,0,-1,ORO)
	scritta(Vector2(S.x-328,44),str(g.S.tears),30,FB,2,262); d.draw_circle(Vector2(S.x-44,37),7,Color(.6,.88,1)); d.draw_colored_polygon(PackedVector2Array([Vector2(S.x-51,34),Vector2(S.x-44,18),Vector2(S.x-37,34)]),Color(.6,.88,1))
	for e in g.E:
		if e==g.boss or e==g.mini or e.st=="dead" or (e.show<=0 and g.mira!=e): continue
		var q:Vector3=e.mid(1.95)
		if g.cam.is_position_behind(q): continue
		var p:Vector2=g.su_schermo(q); barra(Rect2(p-Vector2(42,0),Vector2(84,6)),e.hp/e.mx,Color(.75,.18,.12)); barra(Rect2(p+Vector2(-42,10),Vector2(84,3)),1.0 if e.rdy>0 else e.sg/e.d.stag,Color(1,.95,.8) if e.rdy>0 and fmod(g.now,.24)<.12 else Color(.9,.7,.3))
		if e.show>0 and e.num>0: scritta(p+Vector2(50,8),str(int(e.num)),20,FB)
	if g.mira and g.mira.st!="dead":
		var q:Vector3=g.mira.mid(1.2)
		if not g.cam.is_position_behind(q): var p:Vector2=g.su_schermo(q); d.draw_circle(p,6,Color(0,0,0,.5)); d.draw_circle(p,4,Color(1,.92,.75))
	if Salva.O.avvisi: _avvisi(S)
	if g.boss or g.mini:
		var e=g.boss if g.boss else g.mini; var w:=minf(760,S.x*.62)*(1.0 if g.boss else .72); var x:=(S.x-w)/2; var yy:=S.y-74; scritta(Vector2(x,yy-12),nome_boss if g.boss else e.d.n,30,FT); barra(Rect2(x,yy,w,13),e.hp/e.mx,Color(.68,.13,.1),bv,Color(.85,.6,.35)); barra(Rect2(x,yy+20,w,5),1.0 if e.rdy>0 else e.sg/e.d.stag,Color(1,.97,.85) if e.rdy>0 and fmod(g.now,.24)<.12 else Color(.9,.7,.3))
		if e.show>0 and e.num>0: scritta(Vector2(x,yy-12),str(int(e.num)),26,FB,2,w)
	if g.azione_ora: 
		var t:="%s  (%s)"%[g.azione_ora[0],g.lab("act")]; var w:=FB.get_string_size(t,0,-1,24).x+48; var r:=Rect2((S.x-w)/2,S.y*.74,w,46); d.draw_rect(r,Color(.08,.04,.07,.85)); d.draw_rect(r,ORO,false,1.5); scritta(r.position+Vector2(0,31),t,24,FB,1,w)
# chi sta per colpire da fuori vista: una freccia rossa dalla sua parte
func fuori(e)->bool:
	var q:Vector3=e.mid(1.1); return g.cam.is_position_behind(q) or not Rect2(Vector2.ZERO,d.size).grow(-20).has_point(g.su_schermo(q))
func minaccia(e)->bool: return e.st=="atk" and e.a!=null and e.hi<e.a.hits.size() and g.P.dist(e)<10 and fuori(e)
func _avvisi(S:Vector2):
	for e in g.E:
		if not minaccia(e): continue
		var r:=Attore.ang(g.cy,g.P.verso(e)); var v:=Vector2(sin(r) if g.vi else -sin(r),-cos(r)); var p:=S/2+v*S.y*.3; var l:=v.orthogonal(); var u:=clampf(1-(e.a.hits[e.hi].t-e.t)*1.2,.45,1); var k:=1+.25*u
		for q in [[1.3,Color(.04,.01,.03,u*.85)],[1.12,Color(1,.86,.7,u)],[.9,Color(1,.16,.06,u)]]: var m:float=q[0]*k; d.draw_colored_polygon(PackedVector2Array([p+v*30*m,p+l*30*m-v*12*m,p-v*3*m,p-l*30*m-v*12*m]),q[1])
