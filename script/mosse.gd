class_name Mosse
# Mosse: come ogni figura del gioco diventa un pezzo di animazione.
# FIG: figura -> [clip, carica, colpo, seguito, fine] in secondi della clip
const FIG={
 "rise":[&"Sword_Regular_A",.18,.25,.43,.43],"diag":[&"Sword_Regular_A",.16,.25,.43,.43],"hback":[&"Sword_Regular_B",.15,.27,.5,.53],
 "over":[&"Sword_Attack",.30,.44,.62,1.2],"horiz":[&"Sword_Dash_RM",.17,.33,.55,1.3],"basso":[&"TreeChopping",.92,.13,.24,.4],
 "leap":[&"Sword_Regular_C",.45,.67,.95,1.7],"giro":[&"Sword_Regular_C",.36,.67,.95,1.5],"spin":[&"Sword_Regular_B",.15,.27,.5,.53],"thrust":[&"Sword_Dash_RM",.17,.33,.5,1.2],
 "punta":[&"Punch_Cross",.11,.27,.44,.86],
 "calcio":[&"Shield_OneShot",.1,.2,.4,.83],"spalla":[&"Shield_Dash_RM",.02,.22,.5,1.05],"cast":[&"OverhandThrow",.25,.37,.6,1.3],
 "pianta":[&"Sword_Attack",.30,.45,.7,1.4],"canto":[&"Spell_Simple_Enter",.05,.3,.45,.5],"indietro":[&"Idle_Shield_Break",0.0,.12,.26,.3],
 # solo dei nemici: ogni specie ha i suoi
 "graffio":[&"Zombie_Scratch",.5,.74,.98,1.6],"falcia":[&"Farm_Harvest",.2,.55,.75,2.3],"gancio":[&"Melee_Hook",.13,.27,.42,.47],"pugno":[&"Punch_Jab",.05,.22,.4,.8],
 "scivola":[&"Slide_Start",.05,.4,.62,.83],"coda":[&"Slide_Start",.05,.4,.62,.83],"spinta":[&"Push",.1,.6,1.1,2.5],"affondo":[&"Sword_Regular_Combo",.42,.6,.78,1.05],"balestra":[&"Sword_Regular_Combo",1.42,1.6,1.8,2.1],
 "fuoco":[&"Pistol_Shoot",0.0,.1,.35,.6],"soffio":[&"Spell_Simple_Shoot",0.0,.12,.35,.5],"frusta":[&"OverhandThrow",.25,.37,.6,1.3],"testata":[&"Shield_Dash_RM",.02,.22,.5,1.05],"semina":[&"Farm_PlantSeed",.15,.7,1.3,2.6],
 "trottola":[&"Dance",.08,.17,.3,1.0],"salto":[&"NinjaJump_Start",.03,.9,.95,.97]}
# quanto si piega e si torce il busto: [avanti in carica, avanti nel colpo, torsione in carica, torsione nel colpo]
const BUSTO={"falcia":[0.0,.05,-1.0,1.0],"testata":[-.45,.95,0.0,0.0],"frusta":[-.3,.35,-.7,.5],"gancio":[0.0,.1,-.6,.5],"graffio":[-.2,.3,0.0,0.0],"spinta":[-.25,.2,0.0,0.0],"coda":[.15,.3,0.0,0.0]}
const LANCIA=[-.22,.3,-.85,.35] # le punte dei nemici: busto di fianco e arma tirata indietro, poi dentro. Chi gioca resta svelto
const GIRA=["spin","trottola","coda"] # il corpo fa un giro intero
const LUNGO={"salto":.6,"scivola":.5,"testata":.35} # quanto dura lo spostamento, in secondi
const VUOTI=["cast","canto","indietro","soffio","fuoco","semina"] # gesti che non colpiscono col corpo
# Il tempo della clip viene stirato: la carica arriva subito e resta leggibile, il colpo scatta all'istante giusto
static func chiavi(H:Array,dur:float,_c:=-1.0)->Array:
	var K:=[]; var pt:=0.0
	for i in H.size():
		var h=H[i]; var f=FIG[h.k]; var stacco:=.09 if h.t-pt<.3 else .13
		if i==0: K.append([0.0,f[0],maxf(0,f[1]-.14),true])
		if h.k=="salto": # si stacca, vola e atterra: due clip
			K.append([maxf(pt+.02,h.t-.6),f[0],f[1],false]); K.append([h.t-.38,f[0],.4,null]); K.append([h.t-.07,f[0],.93,null]); K.append([h.t,&"NinjaJump_Land",.12,true]); pt=h.t+.17; K.append([pt,&"NinjaJump_Land",.4,true]); continue
		K.append([maxf(pt+.05,h.t-stacco),f[0],f[1],false])
		if h.k=="basso": K.append([maxf(pt+.06,h.t-stacco*.75),f[0],.967,null]); K.append([h.t-stacco*.74,f[0],0.0,null])
		K.append([h.t,f[0],f[2],true]); pt=h.t+.17; K.append([pt,f[0],f[3],true])
	var u=[&"NinjaJump_Land",0,0,0,1.0] if H[-1].k=="salto" else FIG[H[-1].k]; K.append([maxf(dur,pt+.05),u[0],u[4]])
	return K
static var G:={}; static var T:={}; static var FURIA:={}; static var BALZO:={}; static var EXEC:={}
static func pronta(A:Dictionary)->Dictionary:
	for h in A.hits:
		if not h.has("adv"): h.adv=0.0
	A.chiavi=chiavi(A.hits,A.dur); return A
# numeri e mosse vengono da dati/gioco.json, gli stessi della versione in Three.js
static func carica():
	if G: return
	var D:=Terreno.gioco(); G=D.pa; T=D.et
	G.l[2].hits[0].k="giro"
	for A in G.l: pronta(A)
	for k in G:
		if k!="l": for A in (G[k] if G[k] is Array else [G[k]]): pronta(A)
	for n in T:
		for A in T[n].atk: pronta(A)
	for n in D.varianti:
		for A in D.varianti[n].piu: pronta(A)
	FURIA=pronta({min=0.0,max=6.0,fury=1,hits=[{t=1.1,k="affondo",adv=3.6,m=1.5},{t=1.75,k="spin",adv=.8,arc=1.6}],dur=2.5})
	BALZO=pronta({min=0.0,max=9.0,hits=[{t=.34,k="indietro",adv=-3.0,finta=1}],dur=.62}); EXEC=pronta({hits=[{t=.5,k="leap"}],dur=1.45})
# i Colpi, il Forte, la corsa e l'Arte di una lama, rallentati quanto basta a leggerli: li usa il doppio
static func riflesse(w:String)->Array:
	var o:=[]; var fai:=func(F:Array,k:float,mk:float,z:Dictionary): 
		var H:=[]; var t0:=.2; var fine:=0.0
		for A in F:
			for h in A.hits: var n:Dictionary=h.duplicate(); n.t=t0+h.t/k; n.m=h.get("m",1.0)*mk; H.append(n)
			fine=t0+A.dur/k; t0+=A.can/k
		o.append(pronta({hits=H,dur=fine+.1}.merged(z)))
	var l:Array=G.get("l_"+w,G.l); fai.call(l.slice(0,2),.72,1.0,{min=0.0,max=3.4}); fai.call(l.slice(0,mini(4,l.size())),.72,1.0,{min=0.0,max=3.2})
	fai.call([G.get("h_"+w,G.h)],.62,.75,{min=0.0,max=3.8,poi=.3}); fai.call([G.get("c_"+w,G.c)],.7,.9,{min=2.8,max=7.0}); fai.call([G[w]],.62,.55,{min=0.0,max=6.0,fury=1,peso=.7}); return o
