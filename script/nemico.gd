class_name Nemico extends Attore
var d:Dictionary; var boss:=false; var hp:=1.0; var mx:=1.0; var ai:="idle"; var cd:=.5; var sg:=0.0; var sgt:=0.0; var rdy:=0.0; var side:=1.0; var show:=0.0; var num:=0.0; var inv:=0.0; var exec:=false; var mem:=[]; var gd:=0.0; var casa:Vector3; var yc:=0.0; var pt:=-1.0; var sc:=0.0
var modo:=""; var colpo:=""; var id:=-1; var capo:=false; var G:=0; var dk:=1.0; var tk:=1.0; var lit:=false; var f3:=false; var mini=null; var ph2:=false; var gal:=false; var balzo:=false; var sotto:=false; var tf=null; var avv:=-1; var zampe:Zampe
# Il viaggio si fa piu' duro e piu' generoso verso sud
func passo()->int: return mini(8,g.S.boss.keys().filter(func(k): return k!=tipo and g.S.boss[k]).size()) if d.has("cresce") and g.S else 0 # i boss crescono lungo la strada: uno scalino per ogni boss gia' caduto
func crescita()->float: return 1+.14*passo() # quanta vita in piu'; il danno sale meno, e si ferma prima
static func grado(z:float)->int: return 1 if z>3500 else 2 if z>2950 else 0 if z>=-800 and z<-200 else 1 if z<-800 or z>1600 or z<58 else 2 if z<128 else 3 if z<400 else 4 if z<1108 else 5
func nasci(gioco,tp:String,p:Vector3,y:float,cp:=false,i:=-1):
	d=Mosse.T[tp]; id=i; capo=cp; var bim:=tp=="scazzamurill"; if bim and gioco.ha("zucchetto"): figura="scalzo"
	var va:Dictionary={} if cp else Terreno.gioco().varianti.get(tp+"@"+Terreno.zona_di(p.z),{}); if va: figura=tp+"@"+Terreno.zona_di(p.z); colpo=va.get("tinta","")
	crea(gioco,tp,d.scale*(1.16 if cp else 1.0),"-" if bim else tp); if bim: Folletto.misure(self)
	boss=d.has("boss"); G=0 if boss else grado(p.z); var ng:float=g.S.ng if g.S else 0
	if tp!="pietra" and tp!="pizzomunno" and tp!="cavaliere" and boss==false: mat.set_shader_parameter("tinta",Color.WHITE)
	d=d.duplicate()
	if va: # la gente di un altro posto: numeri, mosse e portamento suoi
		d.merge(va.num,true); d.n=va.n; var to:Array=va.get("togli",[]); var L:=[]
		for k in d.atk.size(): if not float(k) in to: L.append(d.atk[k])
		d.atk=L+va.piu; if va.has("stile"): d.stile=d.get("stile",{}).merged(va.stile,true)
	if capo: d.stag=d.stag*1.4; d.heavy=1; mat.set_shader_parameter("tinta",Vector3(1.25,.66,.56))
	d.atk=(d.atk+([Mosse.FURIA] if capo else [])).filter(func(A): return (not A.has("g") or G>=A.g or capo or ng>0) and (not A.has("ng") or ng>0))
	mx=d.hp*(1+.09*G)*(1.8 if capo else 1.0)*(1+ng*.6)*crescita(); hp=mx; dk=(1+.06*G)*(1.15 if capo else 1.0)*(1+ng*.5)*(1+.03*mini(6,passo())); tk=(1+.4*G)*(3.0 if capo else 1.0)
	if tp=="doppio": _specchiati()
	casa=p; yc=y; metti(p,y); side=1.0 if randf()<.5 else -1.0; an.fermo=&"Idle"
	var q:Dictionary=d.get("stile",{}); modo=q.get("modo",""); scatti=q.get("scatti",0.0); acc=1.0/scatti if scatti>0 else 0.0 # la prima posa subito
	if q.has("passi"): an.passi=q.passi.map(func(k): return StringName(k))
	if q.has("tieni"): an.tieni=Vector3(q.tieni[0],q.tieni[1],q.tieni[2])
	if q.has("onda"): an.onda=Vector2(q.onda[0],q.onda[1])
# lo scazzamurill cambia taglia: piccolo, enorme, e poi a meta'
func cresci(n:int):
	var s:float=d.taglie[n]; d.reach=d.portata[n]; d.pref=d.reach*.9; create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_method(func(v:float): scala=v; vis.scale=Vector3.ONE*v,scala,s,1.0); g.polvere(position,26,1.6); g.scuoti(.5)
# quello che ti sogna: le tue vesti, la tua lama, i tuoi Colpi
var man:Mantello
func _specchiati():
	Corpo.vesti(sk,vis.get_node("Skeleton3D/Corpo"),g.S); Corpo.cambia(arma,g.S.w); d.atk=Mosse.riflesse(g.S.w); d.reach=Terreno.gioco().armi[g.S.w].reach; man=Mantello.new(); sk.add_child(man); man.prepara(sk); man.veste(g.S)
# Calcante vede arrivare chi si ripete: tre Colpi, due Forti o due Arti di fila
var gia:=""; var gian:=0; var giaT:=-9.0
func previsto()->bool:
	var P=g.P; var k:String="a" if P.a.has("art") else "h" if P.a.has("charge") else "l"; gian=gian+1 if k==gia and g.now-giaT<3.5 else 1; gia=k; giaT=g.now
	if gian<(3 if k=="l" else 2): return false
	gian=0; g.consiglio("prevede",Lingua.t("«Questo l'ho già visto.» Se ripeti la stessa mossa si scansa: cambia.")); return true
# il verso: ogni specie ha il suo, i boss usano quello della loro gente, piu' grave
const VERSO={uriano=["galeotto",.8],stele=["pietra",.86],prelato=["frate",.66],pescecane=["elefante",.7],cavaliere=["pietra",.72],pizzomunno=["pietra",.6],leucasia=["sirena",.74],carceriere=["galeotto",.62],dragut=["schermidore",.74],rotari=["pietra",.66],orco=["bandista",.62],serpe=["sirena",.62],almissa=["pescatore",.72],cavalletta=["berta",1.6],locusta=["berta",.66],masnadiero=["galeotto",1.06],carbonaio=["pietra",.7],pellegrino=["frate",1.12],longobardo=["galeotto",.8],gargano=["bandista",.72],paladino=["schermidore",.8],decollato=["galeotto",.66],diomede=["schermidore",.6],doppio=["schermidore",.9],scazzamurill=["folletto",1.0],calcante=["frate",.7]}
const TRE=["leucasia","scazzamurill"] # tre fasi
func verso_suo(p:=1.0,v:=-8.0): var q:Array=VERSO.get(tipo,[tipo,1.0]); suona("v_"+q[0],p*q[1]*(.88 if capo else 1.25-.28*scala if tipo=="scazzamurill" else 1.0),v)
func visto(): if g.S and not g.S.best.has(tipo): g.S.best[tipo]=0
func sveglia(): visto(); verso_suo(); ai="chase"; cd=maxf(cd,.35); an.fermo=StringName(d.get("stile",{}).get("fermo","Sword_Idle")); an.stacca(.3)
func allerta():
	if ai!="idle": return
	sveglia()
	if not boss and not mini:
		for o in g.E:
			if o!=self and o.ai=="idle" and not o.boss and not o.mini and o.st!="dead" and dist(o)<6: o.sveglia()
func libero(f:=.2): set_st("move"); an.az=null; an.stacca(f)
func ferisci(dm:float,s:float,big:bool,hv:bool,lieve:=false): # lieve: punge senza interrompere
	if st=="dead": return
	var P=g.P
	if st=="guard" and absf(ang(yaw,verso(P)))<1.5:
		if hv: barcolla(); cd=1.1; s*=1.6; suona("stag")
		elif P.a and P.st=="atk" and g.S.w=="ceppo": suona("block")
		else: dm*=.15; s*=.4; suona("block"); g.lampi.getta(mid(1.2)+Vector3(sin(yaw),0,cos(yaw))*.5,9,Color(3,1.6,.6),4,.4,8,.03); g.consiglio("para",Lingua.t("Sta parando: spezza la guardia con un Forte, o passagli alle spalle."))
	if not boss and g.grado_di(tipo)==4: dm*=1.05
	hp-=dm; num=(num if show>0 else 0.0)+dm; show=3; bagliore(Color(1,.8,.6),.5); allerta()
	var m:=mid(1.15).lerp(P.mid(1.15),.25); var sch:Color=Color(.72,.66,.54) if Corpo.B[tipo].has("pietra") else Color(.5,.36,.22) if tipo in ["contadino","galeotto","pellegrino"] else Color(.3,.02,.02) if tipo in ["schermidore","tarantata"] else Color(.25,.45,.5) if tipo in ["sirena","leucasia","pescatore"] else Color(.5,.45,.4)
	g.lampi.getta(m,8 if not hv else 14,Color(3,1.9,.9),5 if not hv else 7,.3,8,.028); g.schegge.getta(m,7 if not hv else 16,sch,4.2 if not hv else 6,.8,14,.06)
	an.scossa=.22 if not hv else .4; an.scdir=randf_range(-1,1)
	if P.reg>0: var q:=minf(P.reg,dm*g.recupero()); P.hp+=q; P.reg-=q
	if not (P.a and P.a.has("art")): P.fab=minf(300,P.fab+dm*.62*(1.15 if g.ha("nastro") else 1.0)*g.per("arte"))
	if P.oil<1:
		P.oilc+=dm*.5
		if P.oilc>=100: P.oilc=0; P.oil=1; g.sfx("heal"); g.msg(Lingua.t("Un'ampolla si è riempita d'olio."))
	if hp<=0: muori(); return
	if st=="groggy" or st=="phase": return
	if rdy>0 and big: ginocchio(); return
	stordisci(s)
	if not lieve and st!="guard" and not boss and (not d.has("heavy") or hv) and not (st=="atk" and (t>a.hits[0].t-.3 or a.has("fury"))): barcolla(); cd=maxf(cd,.35); spingi(sin(P.verso(self))*.35,cos(P.verso(self))*.35)
func barcolla(): set_st("hit"); var c:StringName=[&"Hit_Chest",&"Hit_Head"][randi()%2]; an.azione([[0.0,c,.02,true],[.5,c,minf(.45,Pose.clip[c].l)]],.04)
func stordisci(v:float):
	if st=="groggy" or rdy>0: return
	sg+=v; sgt=4
	if sg>=d.stag: sg=d.stag; rdy=9; suona("charge"); g.consiglio("pronto",Lingua.t("La barra lampeggia: colpiscilo con un Forte caricato (tieni premuto) o un'Arte."))
func ginocchio():
	set_st("groggy"); sg=0; rdy=0; show=4; an.azione([[0.0,&"Hit_Knockback",.05,true],[.35,&"Hit_Knockback",.35],[.9,&"LayToIdle",.95],[4.2,&"LayToIdle",1.02],[4.6,&"LayToIdle",1.5]],.05); suona("stag"); g.fermo(.14); g.scuoti(.5); g.lampi.getta(mid(1.3),20,Color(3,2.6,1.6),7,.6,9,.03); g.consiglio("gin",Lingua.t("È in ginocchio: avvicinati e premi Colpo per il colpo fatale."))
func emergi():
	if sotto: sotto=false; vis.visible=true
func muori():
	emergi()
	if tipo=="tarantata" and not ph2: # si rialza, e le zampe escono
		ph2=true; lit=true; mx=d.hp2*(1+g.S.ng*.6)*crescita(); hp=mx; inv=3; exec=false; set_st("phase"); sg=0; rdy=0; g.brano="-"; g.sfx("bell"); g.scuoti(.8); g.lento=.7; an.azione([[0.0,&"Death01",.2],[1.1,&"Death01",2.3],[1.6,&"LayToIdle",.2],[2.8,&"LayToIdle",1.53]],.1)
		g.poi(1.6,func(): if st!="dead" and g.boss==self: zampe=Zampe.new(); add_child(zampe); zampe.prepara(self); g.tarantata2(self)); return
	verso_suo(.78,-6); hp=0; set_st("dead"); exec=false; var L:float=Pose.clip[&"Death01"].l; an.azione([[0.0,&"Death01",0.0],[L*(1.0 if not boss else 1.5),&"Death01",L]],.1); g.lampi.getta(mid(),24,Color(1.2,1.0,.7),3,1.2,-1.5,.03); g.caduto(self)
func scegli(dd:float,al:float):
	var P=g.P; var f:=absf(ang(yaw,al)); var gg:float=g.now-g.I.gT if g.I.guard else 0.0; var c:=[]
	for A in d.atk:
		if dd>=A.min and dd<=A.max and (not A.has("p2") or lit) and (not A.has("p3") or f3) and not (A.has("p1") and lit or A.has("s2") and f3) and (f>1.5 if A.has("dietro") else f<.7): c.append(A)
	if c.is_empty(): return null
	if c.size()==1 and mem and is_same(c[0],mem[0]) and randf()<.7: cd=.3; return null
	if gal:
		for A in c: if A.hits[0].has("cav"): return A
	var w:=[]; var tot:=0.0
	for A in c:
		var v:float=A.get("peso",1.0); var i:=-1
		for k in mem.size():
			if is_same(mem[k],A): i=k; break
		if i==0: v*=.03
		elif i>0: v*=.2+.16*i
		if A.has("rompi"): v*=5.0 if gg>.9 else .55
		if P.st=="heal" and dd>3 and A.max>4: v*=1.0 if A.has("fury") else 3.0
		if A.has("dietro"): v*=5
		if A.has("p3"): v*=1.7
		elif A.has("p2"): v*=1.3
		w.append(v); tot+=v
	var r:=randf()*tot
	for i in c.size():
		r-=w[i]
		if r<=0: return c[i]
	return c[0]
func attacca(A,vel:=1.0):
	mem.push_front(A); mem.resize(mini(mem.size(),4)); g.ult=g.now; tf=null; avv=-1; atk(A,vel)
	if A.has("fury") or randf()<(.35 if boss else .5): verso_suo(randf_range(1.0,1.15),-10)
	if A.hits[0].has("cav"): gal=false
	if A.has("fury"): suona("fury"); g.consiglio("furia",Lingua.t("Bagliore rosso: solo la parata perfetta lo ferma. Oppure allontanati."))
# cio' che succede durante la mossa: il canto che tira, il tuffo che sparisce e riemerge
func durante(A,dd:float,al:float,dt:float):
	var P=g.P
	if A.has("tira") and t>A.tira[0] and t<A.tira[1]:
		if dd>2 and P.st!="dodge" and P.st!="dead": P.spingi(-sin(al)*A.tira[2]*dt,-cos(al)*A.tira[2]*dt)
		if randf()<dt*40: g.lampi.getta(P.mid(randf_range(.1,1.3)),1,Color(.6,2,2.6),2,.5,0,.03,.3,1.0)
	if A.has("tuffo"):
		var giu:bool=t>A.tuffo[0] and t<A.tuffo[1]
		if giu:
			if not sotto: sotto=true; vis.visible=false; g.lampi.getta(mid(.4),36,Color(.6,1.5,1.8),6,.8,9,.05,.8,.5); suona("boom")
			inv=.12
			if tf==null and t>A.tuffo[1]-.8: tf=P.position; g.X.cerchio(self,P.position.x,P.position.z,.8/asp,d.dmg*1.2*dk,2.4)
		elif sotto:
			if tf and g.T.dentro(tf.x,tf.z): position=Vector3(tf.x,g.T.quota(tf.x,tf.z),tf.z); p0=position
			emergi(); g.lampi.getta(position+Vector3.UP*.6,40,Color(.7,1.7,2),7,.9,9,.05,1.0,.5)
func reagisci(dd:float,dt:float)->bool:
	var P=g.P; var nuovo:bool=P.st=="atk" and (pt<0 or P.t<pt); pt=P.t if P.st=="atk" else -1.0
	if d.has("prevede") and nuovo and previsto() and dd<5: atk(Mosse.BALZO,1.25); balzo=true; g.lampi.getta(mid(1.4),10,Color(1.4,.9,2.2),2,.5,0,.03); return true
	if d.has("scarta") and nuovo and dd<3.4 and randf()<d.scarta: atk(Mosse.BALZO,1.15); balzo=true; return true
	if d.has("para") and (G>=d.get("paraG",0) or capo) and dd<4 and P.st!="hit" and randf()<dt*d.para*(3.0 if P.st=="atk" else 1.0): set_st("guard"); gd=randf_range(.9,1.7); return true
	return false
func regole(dt:float):
	var P=g.P
	if st=="dead":
		t+=dt; sp=0; p0=position
		if t<7: mat.set_shader_parameter("svanisci",smoothstep(1.9 if not boss else 3.0,3.4 if not boss else 6.0,t))
		return
	var dd:=dist(P)
	if dd>60 and ai=="idle": p0=position; return
	show-=dt; inv=maxf(0,inv-dt); sgt-=dt
	if sgt<0 and rdy<=0: sg=maxf(0,sg-dt*d.stag*.09)
	if rdy>0:
		rdy-=dt
		if rdy<=0: rdy=0; sg=d.stag*.55
	var al:=verso(P); var vel:=(1.1 if ph2 else 1.0)*(1.16 if f3 else 1.1 if lit else 1.0); t+=dt*(asp if st=="atk" else 1.0); var v:=0.0; var ma:=al
	if boss and st=="move" and g.boss==self:
		if not lit and tipo!="tarantata" and hp<mx*(.68 if tipo in TRE else .5): lit=true; set_st("phase"); inv=1.4; an.azione([[0.0,&"Spell_Simple_Enter",0.0,true],[.5,&"Spell_Simple_Enter",.4],[1.1,&"Spell_Simple_Enter",.5]],.2); gal=tipo in ["dama","leucasia","gargano","diomede","tauro"]; g.fase2(self)
		elif tipo in TRE and lit and not f3 and hp<mx*.34: f3=true; set_st("phase"); inv=1.6; an.azione([[0.0,&"Spell_Simple_Enter",0.0,true],[.5,&"Spell_Simple_Enter",.4],[1.1,&"Spell_Simple_Enter",.5]],.2); gal=tipo=="scazzamurill"; g.fase3(self)
	if mini and st=="move" and ai=="chase" and not lit and hp<mx*.5: # a meta' cambia passo; il morto di Almissa fa il morto
		lit=true; set_st("phase"); inv=1.4; g.msg(d.f2,4.5); g.sfx("bell",.8,-6); bagliore(Tiri.tinta(self)[1],1.2)
		if tipo=="locusta": g.poi(1.0,g.sciame.bind(self))
		if tipo=="doppio": hp=minf(mx,hp+mx*.15); suona("heal")
		if tipo=="almissa": inv=3.0; an.azione([[0.0,&"Death01",0.0],[Pose.clip[&"Death01"].l,&"Death01",Pose.clip[&"Death01"].l]],.1)
		else: an.azione([[0.0,&"Spell_Simple_Enter",0.0,true],[.5,&"Spell_Simple_Enter",.4],[1.1,&"Spell_Simple_Enter",.5]],.2)
	if exec: pass
	elif st=="phase":
		if t>(2.8 if tipo in ["tarantata","almissa"] else 1.1):
			libero(.3); cd=.2
			if tipo=="almissa":
				for A in d.atk: if A.has("finto"): attacca(A)
	elif st=="groggy":
		if t>4.6: libero(.3)
	elif st=="hit":
		if t>.5: libero()
	elif st=="guard":
		gd-=dt; yaw+=clampf(ang(yaw,al),-dt*3.2,dt*3.2); v=d.spd*.3; ma=al+side*PI/2
		if gd<=0 or P.st=="dead": libero(.12); cd=.1
	elif st=="atk":
		an.ta=t; var A=a; var h=A.hits[hi] if hi<A.hits.size() else null; durante(A,dd,al,dt)
		if h and h.k=="punta" and avv!=hi and t>h.t-.42: avv=hi; g.lampi.getta(vis.global_transform*sk.transform*sk.get_bone_global_pose(im)*(arma.punta as Vector3) if arma else mid(1.4),7,Color(4,3,1.5),1.2,.3,0,.035) # il ferro luccica: e' il momento di prepararsi
		if h and hi==0 and h.k=="punta" and t>h.t-.55 and t<h.t-.3: spingi(-sin(yaw)*dt*1.1,-cos(yaw)*dt*1.1) # un passo indietro prima di affondare
		if h and t<h.t-.16: var k:=dt*(4.2 if hi else 5.5); yaw+=clampf(ang(yaw,al),-k,k)
		avanza(dt,dd-(.9+scala*.55))
		while hi<A.hits.size() and t>=A.hits[hi].t:
			h=A.hits[hi]; hi+=1; var dm:float=d.dmg*h.get("m",1.0)*dk*(1.1 if ph2 else 1.0)
			if h.has("finta"): continue
			if h.has("cav"): g.X.cavalcata(self,dm); continue
			if h.has("fx"):
				g.X.effetto(self,h.fx,dm)
				if h.has("solo"): continue
			if h.has("proj"): g.X.spara(self,h,dm); continue
			suona("swing",.6 if scala>1.25 else .85); var r:float=d.reach*(1.3 if h.has("aoe") else h.get("rm",1.0))
			if h.has("aoe"): g.X.onda(position,r,Color(1.6,.35,.15) if A.has("fury") else Color(1.2,.8,.5)); g.polvere(position,24,1.4)
			elif h.k in ["over","pianta","salto"]: g.polvere(position+Vector3(sin(yaw),0,cos(yaw))*r*.6,14 if boss else 7); g.scuoti(.25 if boss else .1)
			if dd-.3<r and absf(ang(yaw,al))<h.get("arc",1.0):
				var o:={fury=A.has("fury")}
				if h.has("rompi"): o.rompi=1
				var h0:float=P.hp; P.subisci(self,dm,o)
				if h.has("olio") and P.hp<h0 and P.oil>0: P.oil-=1; hp=minf(mx,hp+mx*.06); g.sfx("heal",.7); g.lampi.getta(P.mid(.9),14,Color(2.4,1.8,.5),3,.7,2,.03); g.msg(Lingua.t("La Serpe ti ha bevuto un'ampolla."))
			if st!="atk": break
		if st=="atk" and t>=A.dur:
			emergi(); libero(.25); cd=randf_range(d.cd[0],d.cd[1])/vel*(.8 if f3 else 1.0)/(1+.12*mini(2,g.S.ng)); side=1.0 if randf()<.5 else -1.0
			if balzo: balzo=false; cd=randf_range(.05,.5)
			elif A.has("poi") and randf()<A.poi and dd<6 and P.st!="hit": cd=0
	else:
		cd-=dt
		if ai=="idle":
			if mini: # aspetta che si entri nel suo posto
				if P.st!="dead" and Vector2(P.position.x-casa.x,P.position.z-casa.z).length()<mini.r and absf(P.position.y-position.y)<3: allerta()
			elif not boss and P.st!="dead" and dd<(12.0 if absf(ang(yaw,al))<1.1 else 6.0 if P.sp>5 else 2.6)*(.6 if g.ha("zucchetto") else 1.0)*g.per("vista") and absf(P.position.y-position.y)<3.5 and (g.zona!="terra" or P.position.z<118 or position.z>118): allerta()
		elif ai=="home":
			var q:=Vector2(casa.x-position.x,casa.z-position.z)
			if q.length()<.6 or sc>6: ai="idle"; yaw=yc; hp=mx; sc=0; metti(casa,yc); an.fermo=&"Idle"; an.stacca(.3)
			else: ma=atan2(q.x,q.y); yaw+=ang(yaw,ma)*minf(1,dt*6); v=d.spd
		elif P.st=="dead": cd=1
		else:
			if not boss and g.vi==null and Vector2(P.position.x-casa.x,P.position.z-casa.z).length()>(mini.r+9 if mini else 32.0): ai="home"; sc=0; lit=lit and mini==null
			yaw+=clampf(ang(yaw,al),-dt*6,dt*6); var occ:=0
			for o in g.E: if o!=self and o.st=="atk": occ+=1
			if reagisci(dd,dt): pass
			elif cd<=0 and P.st!="hit" and (boss or occ<2 and g.now-g.ult>.45):
				var A=scegli(dd,al)
				if A: attacca(A,vel)
				elif mem.size()>1: mem.resize(1)
			if st=="move":
				var pr:float=d.pref
				if dd>pr+.3 or cd<=0 and dd>pr-.6: v=d.spd*((1.7 if boss else 1.25) if dd>7 else 1.0)*vel
				elif dd<pr*.6: v=d.spd*.6; ma=al+PI
				elif modo=="dritto": v=d.spd*.2 if dd>pr*.8 else 0.0 # non gira intorno: sta li' e aspetta
				elif modo=="largo": v=d.spd*.7; ma=al+side*PI*.55
				elif modo=="scherma": v=d.spd*.5; ma=al+(side*PI*.35 if sin(g.now*2.4+casa.x)>0 else side*PI*.8) # avanti e indietro
				else: v=d.spd*.38; ma=al+side*PI/2
	if v>0:
		spingi(sin(ma)*v*dt,cos(ma)*v*dt)
		if bloccato: # si scosta di lato per aggirare l'ostacolo
			sc+=dt; var s:=ma+side*1.5; spingi(sin(s)*v*dt,cos(s)*v*dt)
			if sc>1 and ai!="home": side*=-1; sc=0
	dirz=ang(yaw,ma)
	for o in g.E:
		if o!=self and o.st!="dead":
			var q:=dist(o); var mn:float=.5*(o.scala+scala)
			if q<mn and q>.01: spingi((position.x-o.position.x)/q*(mn-q)*.5,(position.z-o.position.z)/q*(mn-q)*.5)
	var mn:=.4+.42*scala
	if dd<mn and P.st!="dodge" and dd>.01 and not sotto: P.spingi((P.position.x-position.x)/dd*(mn-dd),(P.position.z-position.z)/dd*(mn-dd))
	sp+=(v-sp)*(1-exp(-dt*10)); fisica(dt)
func disegna(dt:float,gdt:float,f:float):
	var c:float=(g.cam.global_position-position).length_squared()
	if c>75*75 or st=="dead" and t>7: vis.visible=false; return
	vis.visible=not sotto
	var tocca:=salta<=0 # lontano e fermo: si anima un fotogramma ogni tanto (il primo sempre, o resterebbe con le braccia aperte)
	super(dt,gdt,f)
	if tocca: salta=0 if ai!="idle" or c<196 else 2 if c<900 else 5
	if zampe: zampe.passo(gdt)
	if man: man.passo(gdt,Vector3(-1.6,.4,-2.2))
