class_name Mosse
# Mosse e numeri: gli stessi della versione attuale di Controra.
# FIG: figura -> [clip, carica, colpo, seguito, fine] in secondi della clip
const FIG={
 "rise":[&"Sword_Regular_A",.18,.25,.43,.43],"diag":[&"Sword_Regular_A",.16,.25,.43,.43],"hback":[&"Sword_Regular_B",.15,.27,.5,.53],
 "over":[&"Sword_Attack",.30,.44,.62,1.2],"horiz":[&"Sword_Dash_RM",.17,.33,.55,1.3],"basso":[&"TreeChopping",.92,.13,.24,.4],
 "leap":[&"Sword_Regular_C",.45,.67,.95,1.7],"giro":[&"Sword_Regular_C",.36,.67,.95,1.5],"spin":[&"Sword_Regular_B",.15,.27,.5,.53],"thrust":[&"Sword_Dash_RM",.17,.33,.5,1.2],
 "calcio":[&"Shield_OneShot",.1,.2,.4,.83],"spalla":[&"Shield_Dash_RM",.02,.22,.5,1.05],"cast":[&"OverhandThrow",.25,.37,.6,1.3],
 "pianta":[&"Sword_Attack",.30,.45,.7,1.4],"canto":[&"Spell_Simple_Enter",.05,.3,.45,.5],"indietro":[&"Idle_Shield_Break",0.0,.12,.26,.3]}
static func Q(mn:float,mx:float,h:Array,dur:float,o:={})->Dictionary:
	var H:=[]
	for q in h:
		var d:={t=q[0],k=q[1],adv=q[2] if q.size()>2 else 0.0}
		if q.size()>3: d.merge(q[3])
		H.append(d)
	var a:={min=mn,max=mx,hits=H,dur=dur}; a.merge(o); a.chiavi=chiavi(H,dur,o.get("car",-1.0)); return a
# Il tempo della clip viene stirato: la carica arriva subito e resta leggibile, il colpo scatta all'istante giusto
static func chiavi(H:Array,dur:float,_c:=-1.0)->Array:
	var K:=[]; var pt:=0.0
	for i in H.size():
		var h=H[i]; var f=FIG[h.k]; var stacco:=.09 if h.t-pt<.3 else .13
		if i==0: K.append([0.0,f[0],maxf(0,f[1]-.14),true])
		K.append([maxf(pt+.05,h.t-stacco),f[0],f[1],false])
		if h.k=="basso": K.append([maxf(pt+.06,h.t-stacco*.75),f[0],.967,null]); K.append([h.t-stacco*.74,f[0],0.0,null])
		K.append([h.t,f[0],f[2],true]); pt=h.t+.17; K.append([pt,f[0],f[3],true])
	var u=FIG[H[-1].k]; K.append([maxf(dur,pt+.05),u[0],u[4]])
	return K
static func spallata(t:=.62,m:=.6): return Q(0,2.8,[[t,"calcio",.7,{m=m,rompi=1}]],t+.75,{rompi=1})
static func alle_spalle(t:=.55): return Q(0,3.4,[[t,"horiz",.2,{arc=3.4,m=.9}]],t+.8,{dietro=1})
static func COL(n:int,o:={}): var f:={t="cerchi",n=n}; f.merge(o); return {solo=1,fx=f}
static func RING(o:={}): var f:={t="anello"}; f.merge(o); return {fx=f}
static func piu(a:Dictionary,b:Dictionary): a.merge(b); return a
static var G:={}; static var T:={}
static func carica():
	if G: return
	G={l=[Q(0,9,[[.25,"diag",.8,{m=1.0,s=1.0}]],.78,{can=.4}),Q(0,9,[[.24,"hback",.8,{m=1.0,s=1.0}]],.76,{can=.39}),Q(0,9,[[.32,"giro",1.3,{m=1.35,s=1.4}]],.95,{can=.54})],
	 h=Q(0,9,[[.5,"over",1.1,{m=1.9,s=2.8}]],1.1,{can=.72,charge=.36}),
	 art=Q(0,9,[[.35,"thrust",5.0,{m=2.4,s=4.0}],[.75,"rise",.6,{m=2.6,s=4.0}]],1.25,{can=.95,art=1}),
	 exec=Q(0,9,[[.5,"leap",0.0,{m=1.0,s=1.0}]],1.45)}
	var A:={arc=1.7}; var G4:={arc=4.0}; var F:={finta=1}
	T.pietra={n="Marinaio di pietra",hp=105.0,dmg=19.0,scale=1.12,reach=2.9,spd=2.1,stag=95.0,cd=[.9,1.8],pref=2.6,para=.3,atk=[
	 Q(0,3.2,[[.85,"horiz",.7,A]],1.6),Q(0,3.2,[[.8,"diag",.6],[1.35,"hback",.6],[2.3,"over",1,{m=1.35}]],3.1),Q(2.8,6.5,[[1.05,"spalla",4,{m=.9,rompi=1}]],1.9),
	 spallata(.72),alle_spalle(.75),Q(0,7,[[1.1,"pianta",.3,{fx={t="cerchi",n=2,sp=2.0}}]],2.2),
	 Q(0,3.4,[[.7,"calcio",.6,{m=.5,rompi=1}],[1.7,"rise",.8,{m=1.2}]],2.4),Q(0,3,[[.34,"indietro",-2.2,F],[1.3,"over",4,{m=1.25}]],2.1),Q(2.6,6,[[.9,"thrust",3.4]],1.8)]}
	T.pizzomunno={n="Pizzomunno, che aspetta",boss=1,hp=660.0,dmg=22.0,scale=1.72,reach=4.0,spd=2.6,stag=275.0,cd=[.55,1.2],pref=3.5,heavy=1,atk=[
	 Q(0,4.6,[[.9,"horiz",1,A],[1.6,"hback",.9,A]],2.5),Q(0,4.4,[[.85,"diag",1],[1.4,"rise",.8],[2.5,"over",1.4,{m=1.35}]],3.3,{poi=.25}),
	 Q(4,11,[[1.1,"spalla",7,{rompi=1}]],2.1),Q(0,3.4,[[.7,"calcio",.8,{m=.5,rompi=1}],[1.55,"over",1,{m=1.2}]],2.4,{rompi=1}),alle_spalle(.7),
	 Q(0,15,[[1.1,"pianta",0,piu({m=.9},RING())]],2.2),Q(3,18,[[1.05,"canto",0,COL(4,{sp=3.6})]],2.4),
	 Q(6,20,[[1.15,"cast",0,{proj=1}]],2.1),Q(0,8,[[1.45,"leap",5,{arc=4.0,aoe=1,m=1.5}]],2.7,{fury=1}),
	 Q(0,4.8,[[.95,"spin",1.4,G4],[1.5,"spin",1.4,G4],[2.6,"over",1.6,{m=1.35,fx={t="cerchi",n=3,sp=2.4}}]],3.6,{p2=1}),
	 Q(4,18,[[.85,"canto",0,{solo=1,finta=1}],[2.4,"basso",1,{arc=1.7,m=1.25}]],3.4,{p2=1,tira=[.9,2.15,4.0]}),
	 Q(0,18,[[1.0,"pianta",0,piu({m=.9},RING())],[1.75,"pianta",0,piu({m=.9},RING({v=11.0}))],[2.9,"cast",0,{proj=1,fan=3}]],4.0,{p2=1})]}
