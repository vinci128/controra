class_name Nemico extends Attore
var d:Dictionary; var boss:=false; var hp:=1.0; var mx:=1.0; var ai:="idle"; var cd:=.5; var sg:=0.0; var sgt:=0.0; var rdy:=0.0; var side:=1.0; var show:=0.0; var num:=0.0; var inv:=0.0; var exec:=false; var lit:=false; var mem:=[]; var gd:=0.0; var casa:Vector3; var yc:=0.0; var pt:=-1.0; var sc:=0.0
func nasci(gioco,tp:String,p:Vector3,y:float):
	d=Mosse.T[tp]; crea(gioco,tp,d.scale); boss=d.has("boss"); hp=d.hp; mx=hp; casa=p; yc=y; metti(p,y); side=1.0 if randf()<.5 else -1.0; an.fermo=&"Idle"
func allerta(): 
	if ai=="idle": ai="chase"; cd=maxf(cd,.5); an.fermo=&"Sword_Idle"; an.stacca(.3)
func libero(f:=.2): set_st("move"); an.az=null; an.stacca(f)
func ferisci(dm:float,s:float,big:bool,hv:bool):
	if st=="dead": return
	var P=g.P
	if st=="guard" and absf(ang(yaw,verso(P)))<1.5:
		if hv: barcolla(); cd=1.1; s*=1.6; g.sfx("stag")
		else: dm*=.15; s*=.4; g.sfx("block"); g.lampi.getta(mid(1.2)+Vector3(sin(yaw),0,cos(yaw))*.5,9,Color(3,1.6,.6),4,.4,8,.03); g.consiglio("para","Sta parando: spezza la guardia con un Forte, o passagli alle spalle.")
	hp-=dm; num=(num if show>0 else 0.0)+dm; show=3; bagliore(Color(1,.8,.6),.5); allerta()
	var m:=mid(1.15).lerp(P.mid(1.15),.25); g.lampi.getta(m,8 if not hv else 14,Color(3,1.9,.9),5 if not hv else 7,.3,8,.028); g.schegge.getta(m,7 if not hv else 16,Color(.72,.66,.54),4.2 if not hv else 6,.8,14,.06)
	an.scossa=.22 if not hv else .4; an.scdir=randf_range(-1,1)
	if P.reg>0: var q:=minf(P.reg,dm*.38); P.hp+=q; P.reg-=q
	if not (P.a and P.a.has("art")): P.fab=minf(300,P.fab+dm*.62)
	if P.oil<1:
		P.oilc+=dm*.5
		if P.oilc>=100: P.oilc=0; P.oil=1; g.sfx("heal"); g.msg("Un'ampolla si è riempita d'olio.")
	if hp<=0: muori(); return
	if st=="groggy": return
	if rdy>0 and big: ginocchio(); return
	stordisci(s)
	if st!="guard" and not boss and not (st=="atk" and t>a.hits[0].t-.3): barcolla(); cd=maxf(cd,.35); spingi(sin(P.verso(self))*.35,cos(P.verso(self))*.35)
func barcolla(): set_st("hit"); var c:StringName=[&"Hit_Chest",&"Hit_Head"][randi()%2]; an.azione([[0.0,c,.02,true],[.5,c,minf(.45,Pose.clip[c].l)]],.04)
func stordisci(v:float):
	if st=="groggy" or rdy>0: return
	sg+=v; sgt=4
	if sg>=d.stag: sg=d.stag; rdy=9; g.sfx("charge"); g.consiglio("pronto","La barra lampeggia: colpiscilo con un Forte caricato (tieni premuto) o un'Arte.")
func ginocchio():
	set_st("groggy"); sg=0; rdy=0; show=4; an.azione([[0.0,&"Hit_Knockback",.05,true],[.35,&"Hit_Knockback",.35],[.9,&"LayToIdle",.95],[4.2,&"LayToIdle",1.02],[4.6,&"LayToIdle",1.5]],.05); g.sfx("stag"); g.fermo(.14); g.scuoti(.5); g.schegge.getta(mid(1.3),30,Color(.8,.74,.62),7,1.1,12,.08); g.consiglio("gin","È in ginocchio: avvicinati e premi Colpo per il colpo fatale.")
func muori():
	hp=0; set_st("dead"); exec=false; collision_layer=0; var L:float=Pose.clip[&"Death01"].l; an.azione([[0.0,&"Death01",0.0],[L*(1.0 if not boss else 1.5),&"Death01",L]],.1); g.schegge.getta(mid(),24,Color(.8,.74,.62),4,1.2,10,.07); g.caduto(self)
func scegli(dd:float,al:float):
	var P=g.P; var f:=absf(ang(yaw,al)); var gg:float=g.now-g.I.gT if g.I.guard else 0.0; var c:=[]
	for A in d.atk:
		if dd>=A.min and dd<=A.max and (not A.has("p2") or lit) and (f>1.5 if A.has("dietro") else f<.7): c.append(A)
	if c.is_empty(): return null
	if c.size()==1 and mem and c[0]==mem[0] and randf()<.7: cd=.3; return null
	var w:=[]; var tot:=0.0
	for A in c:
		var v:=1.0; var i:=-1
		for k in mem.size():
			if is_same(mem[k],A): i=k; break
		if i==0: v*=.03
		elif i>0: v*=.2+.16*i
		if A.has("rompi"): v*=5.0 if gg>.9 else .55
		if P.st=="heal" and dd>3 and A.max>4: v*=1.0 if A.has("fury") else 3.0
		if A.has("dietro"): v*=5
		if A.has("p2"): v*=1.3
		w.append(v); tot+=v
	var r:=randf()*tot
	for i in c.size():
		r-=w[i]
		if r<=0: return c[i]
	return c[0]
func attacca(A,vel:=1.0):
	mem.push_front(A); mem.resize(mini(mem.size(),4)); g.ult=g.now; atk(A,vel)
	if A.has("fury"): g.sfx("fury"); g.consiglio("furia","Bagliore rosso: solo la parata perfetta lo ferma. Oppure allontanati.")
func regole(dt:float):
	var P=g.P
	if st=="dead":
		t+=dt; mat.set_shader_parameter("svanisci",smoothstep(1.9 if not boss else 3.0,3.4 if not boss else 6.0,t)); sp=0; fisica(dt); return
	var dd:=dist(P); show-=dt; inv=maxf(0,inv-dt); sgt-=dt
	if sgt<0 and rdy<=0: sg=maxf(0,sg-dt*d.stag*.09)
	if rdy>0: rdy-=dt; if rdy<=0: rdy=0; sg=d.stag*.55
	var al:=verso(P); var vel:=1.1 if lit else 1.0; t+=dt*(asp if st=="atk" else 1.0); var v:=0.0; var ma:=al
	if boss and not lit and hp<mx*.5 and st=="move" and ai=="chase": lit=true; set_st("phase"); inv=1.4; an.azione([[0.0,&"Spell_Simple_Enter",0.0,true],[.5,&"Spell_Simple_Enter",.4],[1.1,&"Spell_Simple_Enter",.5]],.2); g.fase2(self)
	if exec: pass
	elif st=="phase":
		if t>1.1: libero(.3); cd=.2
	elif st=="groggy":
		if t>4.6: libero(.3)
	elif st=="hit":
		if t>.5: libero()
	elif st=="guard":
		gd-=dt; yaw+=clampf(ang(yaw,al),-dt*3.2,dt*3.2); v=d.spd*.3; ma=al+side*PI/2
		if gd<=0 or P.st=="dead": libero(.12); cd=.1
	elif st=="atk":
		an.ta=t; var A=a; var h=A.hits[hi] if hi<A.hits.size() else null
		if A.has("tira") and t>A.tira[0] and t<A.tira[1]:
			if dd>2 and P.st!="dodge" and P.st!="dead": P.spingi(-sin(al)*A.tira[2]*dt,-cos(al)*A.tira[2]*dt)
			if randf()<dt*40: g.lampi.getta(P.mid(randf_range(.1,1.3)),1,Color(.6,2,2.6),2,.5,0,.03,.3,1.0)
		if h and t<h.t-.16: var k:=dt*(4.2 if hi else 5.5); yaw+=clampf(ang(yaw,al),-k,k)
		avanza(dt,dd-(.9+scala*.55))
		while hi<A.hits.size() and t>=A.hits[hi].t:
			h=A.hits[hi]; hi+=1; var dm:float=d.dmg*h.get("m",1.0)
			if h.has("finta"): continue
			if h.has("fx"):
				g.effetto(self,h.fx,dm)
				if h.has("solo"): continue
			if h.has("proj"): g.masso(self,dm,h.get("fan",1)); continue
			g.sfx("swing",.6 if boss else .85); var r:float=d.reach*(1.3 if h.has("aoe") else 1.0)
			if h.has("aoe"): g.onda(position,r,Color(1.6,.35,.15) if A.has("fury") else Color(1.2,.8,.5)); g.polvere(position,24,1.4)
			elif h.k in ["over","pianta"]: g.polvere(position+Vector3(sin(yaw),0,cos(yaw))*r*.6,14 if boss else 7); g.scuoti(.25 if boss else .1)
			if dd-.3<r and absf(ang(yaw,al))<h.get("arc",1.0):
				var o:={fury=A.has("fury")}
				if h.has("rompi"): o.rompi=1
				P.subisci(self,dm,o)
			if st!="atk": break
		if st=="atk" and t>=A.dur:
			libero(.25); cd=randf_range(d.cd[0],d.cd[1])/vel; side=1.0 if randf()<.5 else -1.0
			if A.has("poi") and randf()<A.poi and dd<6 and P.st!="hit": cd=0
	else:
		cd-=dt
		if ai=="idle":
			if not boss and P.st!="dead" and dd<(12.0 if absf(ang(yaw,al))<1.1 else 6.0 if P.sp>5 else 2.6): allerta()
		elif ai=="home":
			var q:=Vector2(casa.x-position.x,casa.z-position.z)
			if q.length()<.6: ai="idle"; yaw=yc; hp=mx; an.fermo=&"Idle"; an.stacca(.3)
			else: ma=atan2(q.x,q.y); yaw+=ang(yaw,ma)*minf(1,dt*6); v=d.spd
		elif P.st=="dead": cd=1
		else:
			if not boss and Vector2(P.position.x-casa.x,P.position.z-casa.z).length()>24: ai="home"
			yaw+=clampf(ang(yaw,al),-dt*6,dt*6); var occ:=0
			for o in g.E: if o!=self and o.st=="atk": occ+=1
			if d.has("para") and dd<4 and P.st!="hit" and randf()<dt*d.para*(3.0 if P.st=="atk" else 1.0): set_st("guard"); gd=randf_range(.9,1.7)
			elif cd<=0 and P.st!="hit" and (boss or occ<2 and g.now-g.ult>.45):
				var A=scegli(dd,al)
				if A: attacca(A,vel)
				elif mem.size()>1: mem.resize(1)
			if st=="move":
				var pr:float=d.pref
				if dd>pr+.3 or cd<=0 and dd>pr-.6: v=d.spd*((1.7 if boss else 1.25) if dd>7 else 1.0)*vel
				elif dd<pr*.6: v=d.spd*.6; ma=al+PI
				else: v=d.spd*.38; ma=al+side*PI/2
	if v>0:
		spingi(sin(ma)*v*dt,cos(ma)*v*dt)
		if is_on_wall(): sc+=dt; if sc>.7: side*=-1; sc=0
	dirz=ang(yaw,ma)
	for o in g.E:
		if o!=self and o.st!="dead":
			var q:=dist(o); var mn:float=.5*(o.scala+scala)
			if q<mn and q>.01: spingi((position.x-o.position.x)/q*(mn-q)*.5,(position.z-o.position.z)/q*(mn-q)*.5)
	var mn:=.4+.42*scala
	if dd<mn and P.st!="dodge" and dd>.01: P.spingi((P.position.x-position.x)/dd*(mn-dd),(P.position.z-position.z)/dd*(mn-dd))
	sp+=(v-sp)*(1-exp(-dt*10)); fisica(dt)
