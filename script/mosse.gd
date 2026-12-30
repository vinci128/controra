class_name Mosse
# Mosse: come ogni figura del gioco diventa un pezzo di animazione.
# FIG: figura -> [clip, carica, colpo, seguito, fine] in secondi della clip
const FIG={
 "rise":[&"Sword_Regular_A",.18,.25,.43,.43],"diag":[&"Sword_Regular_A",.16,.25,.43,.43],"hback":[&"Sword_Regular_B",.15,.27,.5,.53],
 "over":[&"Sword_Attack",.30,.44,.62,1.2],"horiz":[&"Sword_Dash_RM",.17,.33,.55,1.3],"basso":[&"TreeChopping",.92,.13,.24,.4],
 "leap":[&"Sword_Regular_C",.45,.67,.95,1.7],"giro":[&"Sword_Regular_C",.36,.67,.95,1.5],"spin":[&"Sword_Regular_B",.15,.27,.5,.53],"thrust":[&"Sword_Dash_RM",.17,.33,.5,1.2],
 "calcio":[&"Shield_OneShot",.1,.2,.4,.83],"spalla":[&"Shield_Dash_RM",.02,.22,.5,1.05],"cast":[&"OverhandThrow",.25,.37,.6,1.3],
 "pianta":[&"Sword_Attack",.30,.45,.7,1.4],"canto":[&"Spell_Simple_Enter",.05,.3,.45,.5],"indietro":[&"Idle_Shield_Break",0.0,.12,.26,.3]}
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
	FURIA=pronta({min=0.0,max=6.0,fury=1,hits=[{t=1.1,k="thrust",adv=3.6,m=1.5},{t=1.75,k="horiz",adv=.8,arc=1.6}],dur=2.5})
	BALZO=pronta({min=0.0,max=9.0,hits=[{t=.34,k="indietro",adv=-3.0,finta=1}],dur=.62}); EXEC=pronta({hits=[{t=.5,k="leap"}],dur=1.45})
