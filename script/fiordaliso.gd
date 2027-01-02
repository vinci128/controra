class_name Fiordaliso extends Node3D
# Rosetta e Fiordaliso, da un racconto di Peschici, detto con parole nostre: le tre fonti stregate della Foresta Umbra, il capretto da portare alla baia, il pescecane, e chi c'era dentro
# npc.fiordaliso: 0 alla terza fonte, 1 segue chi gioca, 2 ha chiamato dal mare e il pescecane e' uscito, 3 liberati, 4 Rosetta ha ringraziato
# Le fonti (marmo e acqua) le costruisce strumenti/costruisci_umbra.gd; qui ci sono l'acqua da bere e quello che fa: `acque` di gioco.json, somma in Robe.eff, figura in Corpo
const MARE=Vector2(37.5,-611); const RIVA=Vector2(40.5,-607)
var C; var g; var cap:Capretto; var chiama:=false; var L:=[]
func p()->int: return Gente.passi(C,"fiordaliso")
func crea(cose):
	C=cose; g=C.g
	if g.zona=="umbra":
		for q in C.D.acque: var n:Node3D=C.alone(Color(.5,.85,1),.8); add_child(n); n.position=Vector3(q.x,g.T.quota(q.x,q.z),q.z); L.append(q)
	if p()==0 and g.zona=="umbra": var q:Dictionary=C.D.acque[2]; _capretto(q.x+q.dx,q.z+q.dz,2.2)
	elif p()==1 and not g.zona in ["sogno"]: _capretto(g.P.position.x-sin(g.P.yaw)*1.6,g.P.position.z-cos(g.P.yaw)*1.6,g.P.yaw)
	elif p()==2 and g.zona=="peschici": _capretto(RIVA.x,RIVA.y,-2.4)
func _capretto(x:float,z:float,y:float): cap=Capretto.new(); add_child(cap); cap.crea(C,x,z,y)
# ---- l'acqua ----
func bevi(q):
	g.sfx("heal",1.3,-4); Robe.bevuta=q.id; g.bevT=g.now+float(q.dura); g.P.vesti(); g.polvere(g.P.position,10); g.lampi.getta(g.P.mid(),20,Color(.6,1.6,2),2,.9,-1,.03); g.msg(q.m,8)
func passa_acqua(): Robe.bevuta=""; g.P.vesti(); g.P.hp=minf(g.P.hp,g.vita()); g.P.stm=minf(g.P.stm,g.fiato()); g.msg(Lingua.t("L'acqua stregata è passata."),3)
# ---- cosa si puo' fare ----
func azione():
	if not g.in_pace() or chiama: return null
	if cap and p()==0 and cap.lontano(g.P)<2.0: return [Lingua.t("Parla col capretto"),parla]
	for q in L: if C.d2(q.x,q.z)<1.7: return [Lingua.t("Bevi"),bevi.bind(q)] if C.d2(q.x,q.z)<1.7 and Robe.bevuta!=q.id else null
	return null
func parla():
	C.chi=cap; g.mira=null; g.P.vis.visible=false; cap.bela()
	g.M.dialogo({n=Lingua.t("Il capretto"),r=[Lingua.t("Non ridere. Il cartello l'ho letto. Avevo sete, e ho bevuto lo stesso."),Lingua.t("Mi chiamo Fiordaliso. Mia sorella Rosetta mi legava con questa cordicella, perché non mi perdessi. Poi qualcuno l'ha spinta da un balcone, sul mare, e l'ha presa un pescecane."),Lingua.t("Non è morta. Quando sto vicino all'acqua la sento. Ma da solo non ci arrivo: qui sparano, e io sono un capretto. Portami alla baia di Peschici.")],
		s=func(): return [[Lingua.t("Prendi la cordicella."),prendi],[Lingua.t("Adesso no."),C.saluta]]})
func prendi(): C.S().npc.fiordaliso=1; C.saluta(); g.sfx("pick"); g.msg(Lingua.t("Fiordaliso ti viene dietro. Ti seguirà anche da una focara all'altra, fino alla baia di Peschici."),7)
# ---- alla baia ----
func chiamata():
	chiama=true; cap.bela(1.3); g.msg(Lingua.t("Fiordaliso si pianta sulle zampe e grida verso il largo: «Rosetta! Sono qui, sulla rena!»"),5.5)
	g.poi(5.6,func(): g.sfx("v_sirena",.8,-10); g.msg(Lingua.t("Dal fondo, piano, una voce: «E io sono qui sotto, al buio, con due creature in braccio.»"),6))
	g.poi(10.5,func(): g.scuoti(.5); g.sfx("boom"); C.S().npc.fiordaliso=2; chiama=false; g.salva(); var e=g.nasce_mini("pescecane"); if e: e.allerta(); g.X.onda(e.position,6,Color(.5,1,1.3)); g.lampi.getta(e.mid(.6),40,Color(.6,1.5,1.8),7,.9,9,.05,.9,.5))
func liberati(): # cade il pescecane
	C.S().npc.fiordaliso=3; g.salva(); g.quando_libero(6.5,Gente.vicenda.bind(C,"rosetta",g.hud.banner.bind(Lingua.t("Rosetta e Fiordaliso"),4)))
func regole(dt:float):
	if Robe.bevuta!="" and g.now>g.bevT: passa_acqua()
	if cap==null: return
	if p()==1 and not chiama:
		cap.segui(dt,g.P.position,1.9 if g.in_pace() else 6.0)
		if g.zona=="peschici" and C.d2(MARE.x,MARE.y)<6.5 and g.in_pace() and g.modo=="gioco" and g.P.st!="dead": chiamata()
	else: cap.vel=0.0
func disegna(dt:float): if cap: cap.disegna(dt,g.P if p()!=1 or cap.vel<.1 else null)
