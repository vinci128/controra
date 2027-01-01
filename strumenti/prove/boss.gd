extends "base.gd"
# tempo 100
# un boss (variante): si entra, la nebbia si chiude, fasi, morte, varco aperto, premio
const Q={cavaliere=[0,125,0],tarantata=[0,233,0],dama=[0,-416,0],leucasia=[0,1195.6,0],pizzomunno=[0,2220,0],gargano=[6,2764.5,0],diomede=[0,3334.4,0],scazzamurill=[0,5180,0],tauro=[0,5546,0]}
func prova():
	Engine.time_scale=2; var b:=variante; nuova("murgia"); var q=Q[b]; vai(q[0],q[1],0); G.S.lv.v=30; G.P.riempi(); G.S.npc.sogno=2; await sec(.3); G.I.x=0; G.I.y=1; G.cy=0; var i=await fino(func(): return G.boss!=null,10); G.I.y=0; ok(b+": entrando a piedi parte",i,G.P.position)
	if not i: return
	var v=G.VARCO[b][0]; ok("  nebbia chiusa",G.T.chiusi&(1<<v)!=0); await aspetta(1); var fasi:={}; var br:={}; var n:=0; G.mira=G.boss
	while G.boss and n<900:
		n+=1; G.P.inv=5; var e=G.boss; fasi[e.st]=1; br[G.brano]=1
		if n%8==0 and e.inv<=0 and e.st!="phase": e.ferisci(e.mx*.03,30,false,false)
		if e.hp<e.mx*.1: await foto(b)
		await fr(4)
	ok("  morto",G.S.boss.get(b,false),[fasi.keys(),"brani",br.keys(),n]); ok("  varco aperto",G.T.chiusi&(1<<v)==0)
	if b=="cavaliere": ok("  porta aperta",G.T.chiusi&(1<<2)==0)
	await sec(3); ok("  premio",b=="scazzamurill" or G.ha(G.REL_BOSS[b]),G.S.rel); print("  lacrime ",G.S.tears)
	if b in ["pizzomunno","leucasia","gargano","diomede","tauro"]: ok("  scena",await fino(func(): return G.modo=="scena",10)); G.M._fine_scena(); await libero(); ok("  poi",G.modo=="gioco",G.modo)
