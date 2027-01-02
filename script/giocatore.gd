class_name Giocatore extends Attore
var pepe:=0.0; var unto:=0.0; var sale:=0.0; var cosa:=""; var fresca:=-9.0; var gi:=0; var fatto:=false; var hp:=100.0; var reg:=0.0; var stm:=100.0; var std:=0.0; var fab:=100.0; var oil:=3; var oilc:=0.0; var inv:=0.0; var combo:=0; var combo_t:=0.0
var dd:=.36; var ds:=0.0; var da:=0.0; var rot:=false; var hl:=.42; var cr:=false; var sw:=-1; var ex=null; var exd:=false; var curato:=false; var ritmo:=0; var schT:=-9.0; var luceT:=-9.0; var schOk:=false; var scampo:=false; var mantello:Mantello
func lama(w:String): Corpo.cambia(arma,w)
func W()->Dictionary: return Terreno.gioco().armi[g.S.w]
func nasci(gioco): crea(gioco,"brigante",1.0,"normanna"); mantello=Mantello.new(); sk.add_child(mantello); mantello.prepara(sk); vesti()
func _unto(): # olio masciaro
	if g.ha("masciaro"): stm=g.fiato(); unto=g.now+10; g.lampi.getta(mid(),14,Color(.8,2.0,.5),2,.8,-2,.03)
# quello che ha addosso: si rifa' solo quando cambia
var vestito:=""
func vesti():
	var S=g.S if g.S else Salva.nuova(); var k:=Corpo.chiave(S)
	if k==vestito: return
	vestito=k; Corpo.vesti(sk,vis.get_node("Skeleton3D/Corpo"),S); mantello.veste(S)
func riempi(): hp=g.vita(); reg=0; stm=g.fiato(); oil=g.S.oil; oilc=0; fresca=-9.0; ritmo=0; scampo=false; fab=maxf(fab,100); lama(g.S.w); vesti()
func usa_fiato(n:float)->bool:
	if stm<=0: return false
	stm-=n; std=.55; return true
func levetta()->float: var c:float=g.cy; return atan2(g.I.y*sin(c)-g.I.x*cos(c),g.I.y*cos(c)+g.I.x*sin(c))
func forza()->float: return minf(1,Vector2(g.I.x,g.I.y).length())
func gira():
	var b=null
	if g.mira and dist(g.mira)<7: b=g.mira
	else:
		var base:=levetta() if forza()>.3 else yaw; b=g.vicino(4.2,func(e,_d): return absf(ang(base,verso(e)))<1.5)
	if b: yaw=verso(b)
	elif forza()>.3: yaw=levetta()
func prova_azione()->bool:
	var I=g.I
	if I.buf=="" or g.now-I.bt>.38: return false
	var b:String=I.buf; var h=a.hits if st=="atk" and not a.has("art") else null
	if not (st=="move" or st=="guard" or st=="fila" and b=="dodge" or (st=="atk" and (t>a.can or (b=="dodge" and h!=null and (t<h[0].t-.1 or t>h[-1].t+.06))))): return false
	if b=="dodge":
		if not usa_fiato(17): return false
		I.buf=""; var m:=forza()>.25; set_st("dodge"); schT=g.now; schOk=false; rot=m; dd=.5 if m and not g.mira else .4 if m else .36; ds=(8.3 if not g.mira else 9.0) if m else -7.8; da=levetta() if m else yaw; ds*=g.per("schiva")
		if rot: yaw=da; an.azione([[0.0,&"Roll",.04],[dd,&"Roll",.92],[dd+.2,&"Roll",1.1]],.05)
		else: an.azione([[0.0,&"Idle_Shield_Break",0.0,true],[.14,&"Idle_Shield_Break",.12,true],[.36,&"Idle_Shield_Break",.3]],.05)
		g.sfx("dodge"); g.polvere(position,8); return true
	if b=="lancio":
		I.buf=""
		if not g.ST.pronto() or not usa_fiato(13): return false
		set_st("fila"); cr=false; an.azione([[0.0,&"Pistol_Reload",.35],[.6,&"Pistol_Reload",.9],[60.0,&"Pistol_Reload",.95]],.12); return true
	if b=="heal":
		I.buf=""
		if oil<1: # finito l'olio si mangia
			if g.S.bag.get("frisella",0)>0: return _usa("frisella")
			g.msg(Lingua.t("Ampolle e friselle finite: colpisci i nemici per riempire un'ampolla.")); return false
		set_st("heal"); curato=false; an.azione([[0.0,&"Consume",.1],[.95,&"Consume",Pose.clip[&"Consume"].l*.85]],.15); return true
	if b in ["pepe","sale","pietra"]:
		I.buf=""; g.hud.tocco(b)
		if g.S.bag.get(b,0)<1: g.msg({pepe=Lingua.t("Niente peperoncino."),sale=Lingua.t("Niente sale grosso."),pietra=Lingua.t("Nessuna pietra della grotta.")}[b]+Lingua.t(" Si trovano per terra, e qualcuno li baratta.")); return false
		return _usa(b)
	if b=="cambio": # l'altra lama, al volo
		I.buf=""; g.hud.tocco(b)
		if g.S.w2=="" or not g.S.lame.has(g.S.w2): g.msg(Lingua.t("Hai una lama sola.")); return false
		set_st("cambio"); fatto=false; an.azione([[0.0,&"Sword_Regular_C",.0],[.16,&"Sword_Regular_C",.1],[.36,&"Sword_Idle",.1]],.08); g.sfx("dodge",1.5,-8); return true
	if b=="art":
		I.buf=""
		if fab<100: g.msg(Lingua.t("Arte non pronta: si carica colpendo.")); return false
		fab-=100; gira(); atk(Mosse.G[g.S.w]); inv={saracena=0.0,ceppo=0.0,falce=0.0,coltello=.7}.get(g.S.w,.3); return true
	if b=="light":
		var q=g.vicino(3.2,func(e,_d): return (e.st=="groggy" or (e.ai=="idle" and not e.boss and absf(ang(e.yaw,e.verso(self)))>1.9)) and absf(ang(yaw,verso(e)))<1.6)
		if q: I.buf=""; esegui(q); return true
	var ws:float=W().sp; var corsa:bool=b=="light" and st=="move" and I.run and sp>5.0
	if not usa_fiato(16.0 if corsa else 12.0*clampf(1.6-ws*.6,.8,1.1) if b=="light" else 21.0): return false
	I.buf=""; gira()
	if corsa: combo=0; atk(mossa("c"),ws); combo_t=g.now+1.4 # di corsa vale come primo Colpo della fila
	elif b=="light": combo=(combo+1)%fila() if g.now<combo_t else 0; atk(mossa("l")[combo],ws); combo_t=g.now+1.2
	else: atk(mossa("h"),ws)
	sw=-1; return true
func _usa(k:String)->bool: cosa=k; set_st("usa"); fatto=false; an.azione([[0.0,&"Consume",.2],[.62,&"Consume",Pose.clip[&"Consume"].l*.7]],.12); return true
# ogni lama ha i suoi Colpi (l), il suo Forte (h) e il suo attacco di corsa (c); chi non li ha usa quelli della normanna
func mossa(k:String): return Mosse.G.get(k+"_"+g.S.w,Mosse.G[k])
func fila()->int: return mossa("l").size()
func esegui(e):
	set_st("exec"); ex=e; exd=false; yaw=verso(e); e.exec=true; var d:float=1.25+e.scala*.35; var q:Vector3=e.position-Vector3(sin(yaw),0,cos(yaw))*d; if g.T.dentro(q.x,q.z): position.x=q.x; position.z=q.z
	inv=2
	an.azione(Mosse.EXEC.chiavi,.12)
	if e.st!="groggy": e.set_st("hit"); e.an.azione([[0.0,&"Hit_Chest",.05],[2.0,&"Hit_Chest",.12]],.1)
func colpisci(h):
	var any:=false; var ch:=1.55 if chg>=.4 else 1.0; var w:=W(); var r:float=w.reach*h.get("rm",1.0)
	if h.has("aoe"): g.X.onda(position+Vector3(sin(yaw),0,cos(yaw))*1.4,r*1.4,Color(.5,1.5,1.9)); g.polvere(position+Vector3(sin(yaw),0,cos(yaw))*1.4,26,1.6)
	for e in g.E:
		if e.st=="dead" or e.exec or e.inv>0: continue
		var d:float=dist(e)-e.scala*.35
		if d>r or (absf(ang(yaw,verso(e)))>h.get("arc",1.15) and d>.6): continue
		any=true; e.ferisci(w.dmg*g.danno()*(g.ingegno() if a.has("art") else 1.0)*h.m*ch*indole(d,e)*(1.35 if e.st=="groggy" else 1.0),7*h.s*w.stag*ch*g.per("stag")*(1.3 if ch>1 else 1.0),ch>1 or a.has("art"),h.s>2)
	if any:
		ritmo+=1; schT=-9.0; luceT=-9.0
		g.fermo(.085 if h.s>2 else .05); g.scuoti(.25 if h.s>2 else .08); g.sfx("hit"); g.vibra(.12,.5)
		fresca=-9.0
	elif g.X.spezza(mid(),r+.4): pass
	elif h.k=="over": g.polvere(position+Vector3(sin(yaw),0,cos(yaw))*1.9,12)
# cio' che ogni lama ha di suo, e l'ultimo Colpo della fila col tamburello
func indole(d:float,contro=null)->float:
	var k:=1.0
	match g.S.w:
		"fiocina": if d>1.8: k=1.3
		"falce": k=1+minf(.3,ritmo*.03)
		"michele": if g.now<luceT: k=1.5
		"lancia": if contro and (contro.boss or contro.capo or contro.mini!=null): k=1.2
		"coltello": if not a.has("art") and g.now-schT<1.3: k=1.7
	if g.ha("ferro") and g.now-fresca<4: k*=1.3
	if g.ha("tamburello") and combo==fila()-1 and not a.has("art") and not a.has("charge"): k*=1.25
	return k
func regole(dt:float):
	t+=dt*(asp if st=="atk" else 1.0); inv=maxf(0,inv-dt); std-=dt; var I=g.I
	if std<=0 and st!="atk": stm=minf(g.fiato(),stm+dt*(20 if I.guard else 46)*(1.15 if g.ha("remo") else 1.0)*g.per("regen"))
	reg=maxf(0,reg-dt*2.2); var m:=forza(); var tg:=0.0
	match st:
		"dead":
			if t>3.6: g.rinasci()
		"atk":
			if a.has("charge") and not rel:
				if t>=a.charge:
					t=a.charge; chg+=dt
					if chg>=.4 and not cr: cr=true; g.sfx("charge"); bagliore(Color(1.2,.6,.2)); g.lampi.getta((arma.nodo.global_transform*arma.punta),14,Color(3,1.7,.6),3,.4,0,.03)
					if not I.heavy or chg>1.1: rel=true
			else: cr=false
			an.ta=t; var q=g.vicino(8,func(e,_d): return absf(ang(yaw,verso(e)))<.6); avanza(dt,(dist(q)-(1+q.scala*.35) if q else 99.0) if not a.has("charge") or rel or not I.heavy else 0.0) # finche' si carica resta fermo
			while a and hi<a.hits.size() and t>=a.hits[hi].t-(.0 if sw==hi else .06):
				if sw!=hi:
					sw=hi
					if not a.hits[hi].has("finta"): g.sfx("swing")
				if t<a.hits[hi].t: break
				if a.hits[hi].has("finta"): g.sfx("dodge",1.2,-6); g.polvere(position,6) # solo un passo, non ferisce
				else: colpisci(a.hits[hi])
				hi+=1; sw=-1
			if t>=a.dur: libero()
			elif I.buf=="dodge" and prova_azione(): pass
			elif t>a.can and not prova_azione() and st=="atk" and (I.guard or m>.4 and t>a.can+.12): libero(.22)
		"move","guard":
			if not prova_azione():
				st="guard" if I.guard else "move"
				if m>.12:
					var corre:bool=I.run and stm>0 and not I.guard and m>.6; tg=1.9 if I.guard else 6.6 if corre else 3.9*maxf(.45,m)
					if corre: stm-=dt*11; std=.25
					var d:=levetta(); spingi(sin(d)*tg*dt,cos(d)*tg*dt)
					if g.mira and not corre: yaw+=ang(yaw,verso(g.mira))*(1-exp(-dt*14)); dirz=ang(yaw,d)
					else: yaw+=ang(yaw,d)*(1-exp(-dt*13)); dirz=ang(yaw,d)*.4
				elif g.mira: yaw+=ang(yaw,verso(g.mira))*(1-exp(-dt*12))
		"fila": # avvolge lo spago finche' si tiene premuto
			if I.buf=="dodge" and prova_azione(): pass
			else:
				var b=g.ST.bersaglio(); var d:=levetta(); std=.4
				if b: yaw+=ang(yaw,verso(b))*(1-exp(-dt*12))
				elif m>.3: yaw+=ang(yaw,d)*(1-exp(-dt*9))
				if m>.12: tg=1.9; spingi(sin(d)*tg*dt,cos(d)*tg*dt)
				dirz=ang(yaw,d) if m>.12 else 0.0
				if t>.6 and not cr: cr=true; g.sfx("step",1.7,-4); bagliore(Color(.9,.7,.35),.5); g.vibra(.06,.25)
				if not I.lancio and t>.14: gi=1 if t>.6 else 0; set_st("lancia"); fatto=false; an.azione([[0.0,&"Punch_Jab",.05],[.16,&"Punch_Jab",.24,true],[.42,&"Punch_Jab",.5]],.06)
		"lancia":
			if t>.13 and not fatto: fatto=true; g.ST.lancia(gi==1)
			if t>.42: libero()
			elif t>.24 and I.buf!="": libero(.1)
		"dodge":
			var u:=t/dd
			if u<1: var v:=ds*(1.0 if u<.7 else (1-u)/.3*.8+.2); spingi(sin(da)*v*dt,cos(da)*v*dt)
			if t>=dd: libero(.16)
		"heal":
			if t>.5 and not curato: curato=true; oil-=1; hp=minf(g.vita(),hp+g.vita()*(.52 if g.ha("conchiglia") else .42)*g.per("olio")); reg=0; _unto(); g.sfx("heal"); g.lampi.getta(mid(1.3),16,Color(2.2,1.7,.5),1.6,.7,-2,.03)
			if m>.2: tg=1.3; var d:=levetta(); spingi(sin(d)*tg*dt,cos(d)*tg*dt)
			if t>.95: libero()
		"usa":
			if t>.32 and not fatto: fatto=true; g.C.applica_uso(cosa)
			if m>.12: tg=1.8; var d:=levetta(); spingi(sin(d)*tg*dt,cos(d)*tg*dt)
			if t>.62: libero()
		"cambio":
			if t>.15 and not fatto: fatto=true; g.impugna(g.S.w2); fresca=g.now; g.sfx("pick",.8,-4); bagliore(Color(.9,.75,.4),.35); g.lampi.getta(arma.nodo.global_transform*arma.base.lerp(arma.punta,.5),8,Color(2.4,1.9,1),1.6,.3,0,.022)
			if m>.12: tg=2.6; var d:=levetta(); spingi(sin(d)*tg*dt,cos(d)*tg*dt); dirz=ang(yaw,d)
			if t>.32: libero(.14)
			elif fatto and I.buf!="" and I.buf!="cambio": libero(.1)
		"hit":
			if t>hl: libero(.2)
		"exec":
			if t>.5 and not exd:
				exd=true; g.fermo(.13); g.scuoti(.6); g.sfx("hit"); g.sfx("boom"); g.vibra(.3,1); ex.exec=false; fab=minf(300,fab+40); if g.ha("chiave"): hp=minf(g.vita(),hp+g.vita()*.12)
				reg=0; ex.ferisci(W().dmg*g.danno()*(6.5 if ex.boss else 7.0)*g.per("fatale"),0,false,true)
				if ex.st!="dead" and ex.st!="phase": ex.set_st("hit"); ex.an.azione([[0.0,&"Hit_Knockback",.05,true],[.5,&"Hit_Knockback",.5]],.05); ex.sg=0; ex.rdy=0; ex.cd=.8; ex.ai="chase"
			if t>1.45: libero()
		"rest":
			if t>1.6: libero(.4)
	sp+=(tg-sp)*(1-exp(-dt*12)); fisica(dt)
func libero(f:=.18): set_st("guard" if g.I.guard else "move"); an.az=null; an.stacca(f); sw=-1
func subisci(e,dm:float,o:={}):
	if st in ["dead","exec","rest"] or g.modo!="gioco": return ""
	var s:Vector3=o.src if o.has("src") else e.position; var al:=atan2(s.x-position.x,s.z-position.z); var I=g.I; var fury:bool=o.get("fury",false)
	if st=="dodge" and t<dd*.8 and not fury and not schOk and g.ha("ala"): schOk=true; fab=minf(300,fab+16); bagliore(Color(.5,1.1,.7),.6); g.sfx("perfect",1.5,-12)
	if inv>0 or (st=="dodge" and t<dd*.8 and not fury): return ""
	if sale>g.now: dm*=.7
	if g.ha("bronzo"): dm*=.88
	dm*=g.per("subiti")
	var gu:bool=I.guard and (st=="guard" or st=="move") and absf(ang(yaw,al))<1.9; var pt:=mid(1.25)+Vector3(sin(al),0,cos(al))*.6
	if gu and g.now-I.gT<g.finestra()*(.55 if I.gT-I.lastG<.22 else 1.0):
		g.sfx("perfect"); g.fermo(.09); g.scuoti(.22); g.vibra(.15,.8); g.lampi.getta(pt,26,Color(4,3,1.4),8,.35,6,.035); g.lampi.getta(pt,8,Color(.8,2.4,3),4,.5,2,.04); g.lampo_luce(pt); bagliore(Color(.35,.6,1),.7); yaw=al; fab=minf(300,fab+9); stm=minf(g.fiato(),stm+8); I.gT=g.now-.02
		an.azione([[0.0,&"Sword_Block",.3,true],[.12,&"Sword_Block",.55,true],[.3,&"Sword_Block",.45]],.03); g.poi(.3,func(): if st in ["move","guard"]: an.az=null; an.stacca(.12))
		if g.ha("corda"):
			g.X.onda(position,3.6,Color(1.4,1.2,.6))
			for n in g.E:
				if n!=e and n.st!="dead" and not n.exec and n.inv<=0 and dist(n)<3.8:
					n.stordisci(18)
					if not n.boss and not n.d.has("heavy") and n.st!="groggy": n.barcolla(); n.cd=maxf(n.cd,.6)
		luceT=g.now+3.0
		if g.S.w=="michele": g.lampi.getta(arma.nodo.global_transform*arma.punta,16,Color(4,3,1.2),3,.5,-1,.03)
		if o.has("shot"):
			o.shot.own=true; o.shot.v*=-1.6; o.shot.l=2.0
			if o.shot.has("freccia"): o.shot.v=(o.shot.e.mid(1.3)-o.shot.n.position).normalized()*21 # la freccia sa da chi tornare
		elif e:
			var last:bool=e.a!=null and e.hi>=e.a.hits.size()
			e.stordisci(52.0 if fury else 21.0*(1.15 if e.boss else 1.0)); e.show=2
			if e.st=="atk" and not e.boss and (last or not e.d.has("heavy")): e.set_st("hit"); e.an.azione([[0.0,&"Hit_Chest",.05,true],[.5,&"Hit_Chest",.4]],.05); e.cd=.7
			else: e.an.scossa=.25
		return "p"
	if gu and not fury:
		var v:=dm*.5; hp-=v; reg=minf(g.vita()-hp,reg+v); stm-=dm*.85*(.7 if g.ha("occhio") else 1.0)*g.per("guardia")+(42.0 if o.has("rompi") else 0.0); std=.8; g.sfx("block"); g.scuoti(.15); g.vibra(.1,.4); spingi(-sin(al)*.35,-cos(al)*.35); g.lampi.getta(pt,10,Color(3,1.4,.4),4,.4,8,.03); an.scossa=.35; an.scdir=PI/2
		if stm<=0: stm=0; set_st("hit"); hl=1.05; an.azione([[0.0,&"Idle_Shield_Break",0.0,true],[.5,&"Idle_Shield_Break",.3],[1.05,&"Idle_Shield_Break",.35]],.05); g.msg(Lingua.t("Guardia spezzata"))
	else:
		ritmo=0; var forte:=dm>28; hp-=dm; reg=0; g.sfx("hurt"); g.fermo(.07); g.scuoti(.5); g.vibra(.2,.9); yaw=al; set_st("hit"); hl=.42; inv=.35; bagliore(Color(1,.12,.06),.8); g.schegge.getta(mid(),12,Color(.35,.01,.01),4,.5,9,.035); spingi(-sin(al)*.7,-cos(al)*.7); g.rosso=.9
		var c:StringName=&"Hit_Knockback" if forte else [&"Hit_Chest",&"Hit_Head"][randi()%2]; an.azione([[0.0,c,.02,true],[.42,c,minf(.45,Pose.clip[c].l)]],.04)
	if hp<=0 and not scampo and g.ha("pinnacolo"): scampo=true; hp=1; inv=1.5; bagliore(Color(1.2,1,.6),1.2); g.sfx("bell"); g.msg(Lingua.t("Il pinnacolo ha retto al posto tuo. Fino al prossimo riposo non reggerà più."),5)
	if hp<=0: hp=0; set_st("dead"); an.azione([[0.0,&"Death01",0.0],[Pose.clip[&"Death01"].l*.9,&"Death01",Pose.clip[&"Death01"].l]],.1); g.morte()
	return ""
